package com.campus.life.mapper;

import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Map;

/**
 * 管理后台业务统计 Mapper
 * <p>
 * 业务表已按角色拆为 student_* / teacher_* 双份，故所有聚合先 UNION ALL 合并双侧再统计；
 * 统一返回 Map（列别名用 camelCase，与返回键一一对应），避免为每个统计项单独建 VO。
 * 所有查询均带 deleted = 0，与 MyBatis-Plus 逻辑删除语义保持一致。
 */
public interface AdminStatsMapper {

    /**
     * 校园卡资金汇总：充值额 / 消费额 / 交易笔数
     */
    @Select("""
            SELECT COALESCE(SUM(CASE WHEN t.type = 'recharge' THEN t.amount ELSE 0 END), 0) AS rechargeAmount,
                   COALESCE(SUM(CASE WHEN t.type = 'consume' THEN t.amount ELSE 0 END), 0)  AS consumeAmount,
                   COUNT(*)                                                                AS txnCount
            FROM (
                SELECT type, amount FROM student_card_record WHERE deleted = 0
                UNION ALL
                SELECT type, amount FROM teacher_card_record WHERE deleted = 0
            ) t
            """)
    Map<String, Object> cardSummary();

    /**
     * 校园卡收支月度趋势（仅返回有数据的月份，按 label 升序；零填充在 Service 完成）
     */
    @Select("""
            SELECT t.label,
                   COALESCE(SUM(CASE WHEN t.type = 'recharge' THEN t.amount ELSE 0 END), 0) AS recharge,
                   COALESCE(SUM(CASE WHEN t.type = 'consume' THEN t.amount ELSE 0 END), 0)  AS consume
            FROM (
                SELECT DATE_FORMAT(record_time, '%Y-%m') AS label, type, amount
                FROM student_card_record WHERE deleted = 0 AND record_time IS NOT NULL
                UNION ALL
                SELECT DATE_FORMAT(record_time, '%Y-%m') AS label, type, amount
                FROM teacher_card_record WHERE deleted = 0 AND record_time IS NOT NULL
            ) t
            GROUP BY t.label
            ORDER BY t.label
            """)
    List<Map<String, Object>> cardMonthlyTrend();

    /**
     * 图书借阅汇总：总数 / 在借 / 逾期 / 已归还
     */
    @Select("""
            SELECT COUNT(*)                                                          AS total,
                   COALESCE(SUM(CASE WHEN t.status = 'borrowing' THEN 1 ELSE 0 END), 0) AS borrowing,
                   COALESCE(SUM(CASE WHEN t.status = 'overdue'   THEN 1 ELSE 0 END), 0) AS overdue,
                   COALESCE(SUM(CASE WHEN t.status = 'returned'  THEN 1 ELSE 0 END), 0) AS returned
            FROM (
                SELECT status FROM student_borrow_record WHERE deleted = 0
                UNION ALL
                SELECT status FROM teacher_borrow_record WHERE deleted = 0
            ) t
            """)
    Map<String, Object> borrowSummary();

    /**
     * 图书借阅排行（按被借次数降序）
     */
    @Select("""
            SELECT b.title AS `name`, COUNT(*) AS `value`
            FROM (
                SELECT book_id FROM student_borrow_record WHERE deleted = 0
                UNION ALL
                SELECT book_id FROM teacher_borrow_record WHERE deleted = 0
            ) t
            JOIN book b ON b.id = t.book_id
            GROUP BY t.book_id, b.title
            ORDER BY `value` DESC
            LIMIT #{limit}
            """)
    List<Map<String, Object>> topBorrowedBooks(@Param("limit") int limit);

    /**
     * 缴费汇总：应收总额 / 已缴金额 / 已缴笔数 / 待缴笔数
     */
    @Select("""
            SELECT COALESCE(SUM(t.amount), 0)                                                     AS totalAmount,
                   COALESCE(SUM(CASE WHEN t.status = 'paid'    THEN t.amount ELSE 0 END), 0)       AS paidAmount,
                   COALESCE(SUM(CASE WHEN t.status = 'paid'    THEN 1 ELSE 0 END), 0)             AS paidCount,
                   COALESCE(SUM(CASE WHEN t.status = 'pending' THEN 1 ELSE 0 END), 0)             AS pendingCount
            FROM (
                SELECT amount, status FROM student_payment WHERE deleted = 0
                UNION ALL
                SELECT amount, status FROM teacher_payment WHERE deleted = 0
            ) t
            """)
    Map<String, Object> paymentSummary();

    /**
     * 缴费类型分布（用于看板明细）
     */
    @Select("""
            SELECT t.type AS `name`, COUNT(*) AS `value`, COALESCE(SUM(t.amount), 0) AS amount
            FROM (
                SELECT type, amount FROM student_payment WHERE deleted = 0
                UNION ALL
                SELECT type, amount FROM teacher_payment WHERE deleted = 0
            ) t
            GROUP BY t.type
            ORDER BY `value` DESC
            """)
    List<Map<String, Object>> paymentByType();

    /**
     * 失物招领汇总：寻物 / 招领 / 已完结 / 进行中
     */
    @Select("""
            SELECT COALESCE(SUM(CASE WHEN t.type = 'lost'  THEN 1 ELSE 0 END), 0)  AS lostCount,
                   COALESCE(SUM(CASE WHEN t.type = 'found' THEN 1 ELSE 0 END), 0)  AS foundCount,
                   COALESCE(SUM(CASE WHEN t.status = 'completed' THEN 1 ELSE 0 END), 0) AS completedCount,
                   COALESCE(SUM(CASE WHEN t.status = 'active'    THEN 1 ELSE 0 END), 0) AS activeCount
            FROM (
                SELECT type, status FROM student_lost_found WHERE deleted = 0
                UNION ALL
                SELECT type, status FROM teacher_lost_found WHERE deleted = 0
            ) t
            """)
    Map<String, Object> lostFoundSummary();

    /**
     * 活动与报名汇总
     */
    @Select("""
            SELECT (SELECT COUNT(*) FROM activity WHERE deleted = 0) AS activityCount,
                   (SELECT COUNT(*) FROM (
                        SELECT id FROM student_activity_registration WHERE deleted = 0
                        UNION ALL
                        SELECT id FROM teacher_activity_registration WHERE deleted = 0
                   ) r) AS registrationCount,
                   (SELECT COUNT(*) FROM (
                        SELECT status FROM student_activity_registration WHERE deleted = 0
                        UNION ALL
                        SELECT status FROM teacher_activity_registration WHERE deleted = 0
                   ) c WHERE c.status = 'checked_in') AS checkedInCount
            """)
    Map<String, Object> activitySummary();

    /**
     * 请假汇总：待审 / 已通过 / 已驳回
     */
    @Select("""
            SELECT COALESCE(SUM(CASE WHEN status = 'pending'  THEN 1 ELSE 0 END), 0) AS pendingCount,
                   COALESCE(SUM(CASE WHEN status = 'approved' THEN 1 ELSE 0 END), 0) AS approvedCount,
                   COALESCE(SUM(CASE WHEN status = 'rejected' THEN 1 ELSE 0 END), 0) AS rejectedCount,
                   COUNT(*) AS total
            FROM student_leave_application WHERE deleted = 0
            """)
    Map<String, Object> leaveSummary();

    /**
     * 资源与内容汇总：课程 / 图书 / 社团 / 座位预约 / 公告
     */
    @Select("""
            SELECT (SELECT COUNT(*) FROM student_course WHERE deleted = 0)
                 + (SELECT COUNT(*) FROM teacher_course WHERE deleted = 0)          AS courseCount,
                   (SELECT COALESCE(SUM(total_count), 0) FROM book WHERE deleted = 0)     AS bookTotalCount,
                   (SELECT COALESCE(SUM(available_count), 0) FROM book WHERE deleted = 0) AS bookAvailableCount,
                   (SELECT COUNT(*) FROM club WHERE deleted = 0)                          AS clubCount,
                   (SELECT COUNT(*) FROM student_seat_reservation WHERE deleted = 0)
                 + (SELECT COUNT(*) FROM teacher_seat_reservation WHERE deleted = 0)     AS seatReservationCount,
                   (SELECT COUNT(*) FROM news WHERE deleted = 0)                          AS newsTotal,
                   (SELECT COUNT(*) FROM news WHERE deleted = 0 AND status = 1)           AS newsPublished,
                   (SELECT COUNT(*) FROM student_attendance WHERE deleted = 0)            AS attendanceCount
            """)
    Map<String, Object> resourceSummary();
}
