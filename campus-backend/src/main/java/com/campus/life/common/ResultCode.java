package com.campus.life.common;

import lombok.AllArgsConstructor;
import lombok.Getter;

/**
 * 系统状态码
 */
@Getter
@AllArgsConstructor
public enum ResultCode {

    SUCCESS(200, "操作成功"),
    CREATED(201, "创建成功"),
    NO_CONTENT(204, "无内容"),

    BAD_REQUEST(400, "请求参数错误"),
    UNAUTHORIZED(401, "未登录或登录已过期"),
    FORBIDDEN(403, "无权限访问"),
    NOT_FOUND(404, "资源不存在"),
    METHOD_NOT_ALLOWED(405, "请求方法不允许"),

    BUSINESS_ERROR(500, "业务处理失败"),
    SERVER_ERROR(500, "服务器内部错误"),

    // 业务相关错误码（1xxx）
    USER_NOT_EXIST(1001, "用户不存在"),
    PASSWORD_ERROR(1002, "密码错误"),
    USER_DISABLED(1003, "账号已被禁用"),
    STUDENT_ID_EXISTS(1004, "学号已存在"),
    CARD_NOT_EXIST(1005, "校园卡不存在"),
    CARD_LOST(1006, "校园卡已挂失"),
    CARD_FROZEN(1007, "校园卡已冻结"),
    BALANCE_NOT_ENOUGH(1008, "余额不足"),
    COURSE_NOT_EXIST(1009, "课程不存在"),
    NEWS_NOT_EXIST(1010, "资讯不存在"),
    LOST_FOUND_NOT_EXIST(1011, "失物招领信息不存在"),
    CARD_NOT_ACTIVATED(1012, "校园卡未激活，请先激活"),
    NOT_ADMIN(1013, "无管理员权限"),
    IMPORT_FILE_EMPTY(1014, "导入数据不能为空"),

    BOOK_NOT_EXIST(1101, "图书不存在"),
    BOOK_NO_STOCK(1102, "图书库存不足"),
    BOOK_ALREADY_BORROWED(1103, "已借阅该书尚未归还"),
    BORROW_RECORD_NOT_EXIST(1104, "借阅记录不存在"),
    NOT_BORROWER(1105, "非本人借阅记录"),

    SEAT_NOT_EXIST(1201, "座位不存在"),
    SEAT_ALREADY_BOOKED(1202, "该时段座位已被预约"),
    RESERVATION_NOT_EXIST(1203, "预约记录不存在"),
    NOT_RESERVATION_OWNER(1204, "非本人预约记录"),
    RESERVATION_ALREADY_CANCELLED(1205, "预约已取消"),

    ATTENDANCE_ALREADY_CHECKED(1301, "今日已打卡，请勿重复签到"),
    ATTENDANCE_LOCATION_INVALID(1302, "不在考勤范围内，定位校验失败"),
    ATTENDANCE_NOT_EXIST(1303, "考勤记录不存在"),

    HOMEWORK_NOT_EXIST(1401, "作业不存在"),
    HOMEWORK_DEADLINE_PASSED(1402, "作业已过截止时间，无法提交"),
    HOMEWORK_ALREADY_SUBMITTED(1403, "作业已提交，请勿重复提交"),
    HOMEWORK_SUBMISSION_NOT_EXIST(1404, "作业提交记录不存在"),

    LEAVE_NOT_EXIST(1501, "请假申请不存在"),
    LEAVE_TIME_CONFLICT(1502, "请假时间与已有申请冲突"),
    LEAVE_ALREADY_REVIEWED(1503, "请假申请已审批，不可重复操作"),

    ACTIVITY_NOT_EXIST(1601, "活动不存在"),
    ACTIVITY_FULL(1602, "活动报名人数已满"),
    ACTIVITY_ALREADY_REGISTERED(1603, "已报名该活动"),
    ACTIVITY_REGISTRATION_CLOSED(1604, "活动报名已截止"),
    ACTIVITY_NOT_REGISTERED(1605, "未报名该活动"),

    CLUB_NOT_EXIST(1701, "社团不存在"),
    CLUB_ALREADY_JOINED(1702, "已加入该社团"),
    CLUB_MEMBER_LIMIT(1703, "社团成员数量已达上限"),
    CLUB_NOT_MEMBER(1704, "非社团成员"),

    MESSAGE_NOT_EXIST(1801, "消息不存在"),
    MESSAGE_NOT_OWNER(1802, "非本人消息，无权操作"),

    PAYMENT_NOT_EXIST(1901, "缴费记录不存在"),
    PAYMENT_AMOUNT_INVALID(1902, "缴费金额不合法"),
    PAYMENT_ALREADY_COMPLETED(1903, "缴费已完成");

    private final Integer code;
    private final String message;
}
