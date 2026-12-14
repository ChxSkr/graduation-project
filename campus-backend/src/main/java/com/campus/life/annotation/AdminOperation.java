package com.campus.life.annotation;

import java.lang.annotation.Documented;
import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/**
 * 管理操作日志标记
 * <p>
 * 标注在管理端 Controller 的写操作方法上，由 {@code AdminOperationLogAspect} 统一记录：
 * 操作人、模块、操作描述、请求参数（敏感字段自动脱敏）、IP、结果、耗时。
 * <p>
 * 仅标注「会产生业务影响」的操作（新增/修改/删除/导入/导出等）；
 * 纯查询接口不记录，避免日志被读操作淹没。
 */
@Documented
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface AdminOperation {

    /** 所属模块，如「用户管理」「公告管理」 */
    String module();

    /** 操作描述，如「批量导入用户」 */
    String desc();
}
