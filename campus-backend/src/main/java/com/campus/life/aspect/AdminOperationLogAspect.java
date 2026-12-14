package com.campus.life.aspect;

import com.campus.life.annotation.AdminOperation;
import com.campus.life.common.Result;
import com.campus.life.entity.AdminOperationLog;
import com.campus.life.mapper.AdminOperationLogMapper;
import com.campus.life.utils.UserContext;
import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.aspectj.lang.reflect.MethodSignature;
import org.springframework.stereotype.Component;
import org.springframework.util.StringUtils;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;
import org.springframework.web.multipart.MultipartFile;

import java.io.InputStream;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Pattern;

/**
 * 管理操作日志切面
 * <p>
 * 拦截标注 {@link AdminOperation} 的方法，在**业务方法返回或抛异常之后**落库一条审计记录。
 * 设计要点：
 * <ul>
 *   <li>成败判定以「方法是否抛异常 / 返回的 Result.code 是否 2xx」为准 —— 业务异常虽被
 *       GlobalExceptionHandler 转成 HTTP 200 + 非 2xx code，但异常本身仍会经过本切面，故可准确识别；</li>
 *   <li>参数、IP 等采集全部包裹在 try/catch 内，**日志写入失败绝不影响业务流程**；</li>
 *   <li>密码/令牌等敏感字段在序列化后统一脱敏，避免审计日志泄露明文口令。</li>
 * </ul>
 */
@Slf4j
@Aspect
@Component
@RequiredArgsConstructor
public class AdminOperationLogAspect {

    /** 参数最大留存长度，超出截断（params 列为 text，防个别请求体过大） */
    private static final int MAX_PARAM_LENGTH = 1000;
    /** 失败原因最大留存长度 */
    private static final int MAX_ERROR_LENGTH = 500;
    /** 客户端 IP 列长度上限 varchar(50) */
    private static final int MAX_IP_LENGTH = 50;

    /** 敏感字段脱敏：键名含 password / secret / token / credential 的字符串值统一替换 */
    private static final Pattern SENSITIVE_JSON = Pattern.compile(
            "\"(\\w*(?:[Pp]assword|secret|token|credential)\\w*)\"\\s*:\\s*\"[^\"]*\"");
    private static final String SENSITIVE_MASK = "\"$1\":\"***\"";

    private final AdminOperationLogMapper operationLogMapper;
    private final ObjectMapper objectMapper;

    @Around("@annotation(adminOperation)")
    public Object around(ProceedingJoinPoint joinPoint, AdminOperation adminOperation) throws Throwable {
        long start = System.currentTimeMillis();
        Object returnValue = null;
        Throwable error = null;
        try {
            returnValue = joinPoint.proceed();
            return returnValue;
        } catch (Throwable throwable) {
            error = throwable;
            throw throwable;
        } finally {
            try {
                saveLog(joinPoint, adminOperation, returnValue, error, System.currentTimeMillis() - start);
            } catch (Exception e) {
                // 审计日志自身失败不得影响业务，仅告警
                log.warn("管理操作日志写入失败 | 操作={} | 原因={}", adminOperation.desc(), e.getMessage());
            }
        }
    }

    private void saveLog(ProceedingJoinPoint joinPoint, AdminOperation adminOperation,
                         Object returnValue, Throwable error, long costTime) {
        Integer resultFlag;
        String errorMsg = null;
        if (error != null) {
            resultFlag = 0;
            errorMsg = error.getMessage() != null ? error.getMessage() : error.getClass().getSimpleName();
        } else if (returnValue instanceof Result<?> result && result.getCode() != null
                && result.getCode() != 200 && result.getCode() != 201) {
            // 业务层未抛异常但返回非成功码
            resultFlag = 0;
            errorMsg = result.getMessage();
        } else {
            resultFlag = 1;
        }

        AdminOperationLog entity = new AdminOperationLog();
        entity.setAdminId(UserContext.getUserId());
        entity.setUsername(truncate(UserContext.getAccount(), 50));
        entity.setModule(truncate(adminOperation.module(), 50));
        entity.setOperation(truncate(adminOperation.desc(), 100));
        entity.setMethod(truncate(methodSignature(joinPoint), 200));
        entity.setParams(serializeArgs(joinPoint.getArgs()));
        entity.setIp(currentIp());
        entity.setResult(resultFlag);
        entity.setErrorMsg(truncate(errorMsg, MAX_ERROR_LENGTH));
        entity.setCostTime(costTime);
        entity.setCreateTime(LocalDateTime.now());
        operationLogMapper.insert(entity);
    }

    private static String methodSignature(ProceedingJoinPoint joinPoint) {
        MethodSignature signature = (MethodSignature) joinPoint.getSignature();
        return signature.getDeclaringType().getSimpleName() + "." + signature.getName();
    }

    /**
     * 序列化请求参数：过滤 Servlet/文件流等无法序列化的入参，脱敏后截断
     */
    private String serializeArgs(Object[] args) {
        if (args == null || args.length == 0) {
            return null;
        }
        List<Object> serializable = new ArrayList<>();
        for (Object arg : args) {
            if (arg != null && !isIgnorable(arg)) {
                serializable.add(arg);
            }
        }
        if (serializable.isEmpty()) {
            return null;
        }
        try {
            Object payload = serializable.size() == 1 ? serializable.get(0) : serializable;
            String json = objectMapper.writeValueAsString(payload);
            return truncate(SENSITIVE_JSON.matcher(json).replaceAll(SENSITIVE_MASK), MAX_PARAM_LENGTH);
        } catch (Exception e) {
            // 序列化失败时降级为 toString，保证仍有可追溯信息
            return truncate(String.valueOf(serializable), MAX_PARAM_LENGTH);
        }
    }

    private static boolean isIgnorable(Object arg) {
        return arg instanceof ServletRequest || arg instanceof ServletResponse
                || arg instanceof MultipartFile || arg instanceof InputStream;
    }

    /**
     * 获取真实客户端 IP（兼容反向代理场景）
     */
    private static String currentIp() {
        try {
            if (!(RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes)) {
                return null;
            }
            HttpServletRequest request = attributes.getRequest();
            String ip = request.getHeader("X-Forwarded-For");
            if (StringUtils.hasText(ip) && !"unknown".equalsIgnoreCase(ip)) {
                int comma = ip.indexOf(',');
                return truncate(comma > 0 ? ip.substring(0, comma).trim() : ip.trim(), MAX_IP_LENGTH);
            }
            ip = request.getHeader("X-Real-IP");
            if (StringUtils.hasText(ip) && !"unknown".equalsIgnoreCase(ip)) {
                return truncate(ip.trim(), MAX_IP_LENGTH);
            }
            return truncate(request.getRemoteAddr(), MAX_IP_LENGTH);
        } catch (Exception e) {
            return null;
        }
    }

    private static String truncate(String value, int maxLength) {
        if (value == null) {
            return null;
        }
        return value.length() <= maxLength ? value : value.substring(0, maxLength);
    }
}
