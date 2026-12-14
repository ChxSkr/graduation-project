package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.PaymentCreateRequest;
import com.campus.life.dto.PaymentVO;
import com.campus.life.entity.Payment;
import com.campus.life.entity.StudentPayment;
import com.campus.life.entity.TeacherPayment;
import com.campus.life.mapper.StudentPaymentMapper;
import com.campus.life.mapper.TeacherPaymentMapper;
import com.campus.life.service.IdentityService;
import com.campus.life.service.PaymentService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 缴费服务实现
 * 按当前登录用户类型在 student_payment / teacher_payment 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentServiceImpl implements PaymentService {

    private final StudentPaymentMapper studentMapper;
    private final TeacherPaymentMapper teacherMapper;
    private final IdentityService identityService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PaymentVO createPayment(Long userId, PaymentCreateRequest request) {
        if (request.getAmount() == null || request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessException(ResultCode.PAYMENT_AMOUNT_INVALID);
        }

        IdentityUser user = identityService.findById(userId, null);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        Payment payment = newRecord();
        payment.setUserId(userId);
        payment.setType(request.getType());
        payment.setTitle(request.getTitle());
        payment.setAmount(request.getAmount());
        payment.setPeriod(request.getPeriod());
        payment.setStatus("pending");
        insertPayment(payment);

        log.info("创建缴费记录 | userId={} | paymentId={} | amount={}", userId, payment.getId(), payment.getAmount());
        return convertToVO(payment);
    }

    @Override
    public List<PaymentVO> getMyPayments(Long userId, String type) {
        List<Payment> payments = selectByUserId(userId, currentType(), type);
        return payments.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PaymentVO completePayment(Long paymentId) {
        Payment payment = selectById(paymentId, currentType());
        if (payment == null) {
            throw new BusinessException(ResultCode.PAYMENT_NOT_EXIST);
        }
        if ("completed".equals(payment.getStatus())) {
            throw new BusinessException(ResultCode.PAYMENT_ALREADY_COMPLETED);
        }

        payment.setStatus("completed");
        payment.setPayTime(LocalDateTime.now());
        updatePayment(payment);

        log.info("缴费完成 | paymentId={} | userId={} | amount={}", paymentId, payment.getUserId(), payment.getAmount());
        return convertToVO(payment);
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private Payment newRecord() {
        return currentType() == UserType.TEACHER ? new TeacherPayment() : new StudentPayment();
    }

    private void insertPayment(Payment payment) {
        if (payment instanceof TeacherPayment) {
            teacherMapper.insert((TeacherPayment) payment);
        } else {
            studentMapper.insert((StudentPayment) payment);
        }
    }

    private void updatePayment(Payment payment) {
        if (payment instanceof TeacherPayment) {
            teacherMapper.updateById((TeacherPayment) payment);
        } else {
            studentMapper.updateById((StudentPayment) payment);
        }
    }

    private Payment selectById(Long paymentId, UserType type) {
        if (type == UserType.TEACHER) {
            return teacherMapper.selectById(paymentId);
        }
        return studentMapper.selectById(paymentId);
    }

    private List<Payment> selectByUserId(Long userId, UserType type, String paymentType) {
        if (type == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherPayment> wrapper = new LambdaQueryWrapper<>();
            wrapper.eq(TeacherPayment::getUserId, userId);
            if (StringUtils.hasText(paymentType)) {
                wrapper.eq(TeacherPayment::getType, paymentType);
            }
            wrapper.orderByDesc(TeacherPayment::getCreateTime);
            return new ArrayList<>(teacherMapper.selectList(wrapper));
        }
        LambdaQueryWrapper<StudentPayment> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(StudentPayment::getUserId, userId);
        if (StringUtils.hasText(paymentType)) {
            wrapper.eq(StudentPayment::getType, paymentType);
        }
        wrapper.orderByDesc(StudentPayment::getCreateTime);
        return new ArrayList<>(studentMapper.selectList(wrapper));
    }

    private PaymentVO convertToVO(Payment payment) {
        PaymentVO vo = new PaymentVO();
        vo.setId(payment.getId());
        vo.setCreateTime(payment.getCreateTime());
        vo.setUpdateTime(payment.getUpdateTime());
        vo.setUserId(payment.getUserId());
        vo.setType(payment.getType());
        vo.setTitle(payment.getTitle());
        vo.setAmount(payment.getAmount());
        vo.setPeriod(payment.getPeriod());
        vo.setStatus(payment.getStatus());
        vo.setPayTime(payment.getPayTime());
        IdentityUser user = identityService.findById(payment.getUserId(), null);
        if (user != null) {
            vo.setUserName(user.getName());
        }
        return vo;
    }
}
