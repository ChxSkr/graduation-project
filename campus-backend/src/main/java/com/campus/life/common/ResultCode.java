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
    COURSE_CHANGE_NOT_EXIST(1015, "调课申请不存在"),
    COURSE_CHANGE_PENDING_EXISTS(1016, "该课程已有待审批的调课申请"),
    COURSE_CHANGE_ALREADY_REVIEWED(1017, "调课申请已审批，不可重复操作"),
    COURSE_CHANGE_NO_DIFF(1018, "调课内容与原课表一致"),
    COURSE_CHANGE_NOT_TEACHER(1019, "仅教师可提交调课申请"),
    AVATAR_EMPTY(1020, "请选择头像图片"),
    AVATAR_TYPE_UNSUPPORTED(1021, "头像仅支持 JPG / PNG / GIF / WEBP / BMP 格式"),
    AVATAR_TOO_LARGE(1022, "头像文件不能超过 2MB"),
    AVATAR_SAVE_FAILED(1023, "头像保存失败，请稍后重试"),
    /** multipart 解析阶段超限（早于业务层校验），头像/动态配图共用 */
    UPLOAD_TOO_LARGE(1024, "上传文件过大，请压缩后重试"),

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
    CLUB_CREATE_REQUEST_NOT_EXIST(1705, "社团创建申请不存在"),
    CLUB_CREATE_PENDING_EXISTS(1706, "已有待审核的社团创建申请，请勿重复提交"),
    CLUB_NAME_EXISTS(1707, "社团名称已存在"),
    CLUB_JOIN_PENDING(1708, "已提交加入申请，请等待社长审核"),
    CLUB_NOT_PRESIDENT(1709, "仅社长可执行此操作"),
    CLUB_REQUEST_ALREADY_REVIEWED(1710, "申请已处理，不可重复操作"),
    CLUB_NOT_APPROVED(1711, "该社团尚未成立，暂不可加入"),
    CLUB_TEACHER_NOT_EXIST(1712, "所选指导教师不存在"),
    CLUB_PRESIDENT_CANNOT_QUIT(1713, "社长不可退出自己的社团"),
    CLUB_CREATE_ONLY_STUDENT(1714, "仅学生可申请创建社团"),

    MESSAGE_NOT_EXIST(1801, "消息不存在"),
    MESSAGE_NOT_OWNER(1802, "非本人消息，无权操作"),

    PAYMENT_NOT_EXIST(1901, "缴费记录不存在"),
    PAYMENT_AMOUNT_INVALID(1902, "缴费金额不合法"),
    PAYMENT_ALREADY_COMPLETED(1903, "缴费已完成"),

    // 班级模块（2xxx）
    CLASS_NOT_EXIST(2001, "班级不存在"),
    CLASS_NAME_EXISTS(2002, "班级名称已存在"),
    CLASS_NOT_ASSIGNED(2003, "当前账号尚未分配班级"),
    NOT_TEACHER(2004, "仅教师可执行此操作"),
    NOT_STUDENT(2005, "仅学生可执行此操作"),
    CLASS_NOT_TEACHING(2006, "您未任教该班级"),
    CLASS_NOT_MINE(2007, "无权查看其他班级信息"),
    CLASS_HAS_STUDENT(2008, "该班级下仍有学生，请先移出学生后再删除"),

    // 校园广场模块（3xxx）
    POST_NOT_EXIST(3001, "动态不存在或已被删除"),
    POST_NO_PERMISSION(3002, "无权操作他人动态"),
    POST_CONTENT_EMPTY(3003, "动态内容不能为空"),
    POST_IMAGE_EMPTY(3004, "请选择要上传的图片"),
    POST_IMAGE_TYPE_UNSUPPORTED(3005, "图片仅支持 JPG / PNG / GIF / WEBP / BMP 格式"),
    POST_IMAGE_TOO_LARGE(3006, "单张图片不能超过 5MB"),
    POST_IMAGE_SAVE_FAILED(3007, "图片保存失败，请稍后重试"),

    // AI 校园助手模块（4xxx）
    AI_NOT_CONFIGURED(4001, "AI 助手未配置，请先设置模型 API Key"),
    AI_SERVICE_ERROR(4002, "AI 服务调用失败，请稍后重试"),
    AI_CONVERSATION_NOT_EXIST(4003, "会话不存在");

    private final Integer code;
    private final String message;
}
