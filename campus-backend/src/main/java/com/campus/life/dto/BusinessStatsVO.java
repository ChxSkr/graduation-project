package com.campus.life.dto;

import lombok.Data;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

/**
 * 管理后台业务数据统计 VO
 * 覆盖校园卡、图书借阅、缴费、失物招领、活动、请假、座位预约与资源内容量。
 */
@Data
public class BusinessStatsVO {

    // ---------- 校园卡 ----------
    /** 累计充值金额 */
    private BigDecimal cardRechargeAmount = BigDecimal.ZERO;
    /** 累计消费金额（正数表示消费总额，原始流水为负值） */
    private BigDecimal cardConsumeAmount = BigDecimal.ZERO;
    /** 交易流水总笔数 */
    private Long cardTxnCount = 0L;
    /** 近 6 个月收支趋势（已零填充） */
    private List<CardTrendPoint> cardTrend = new ArrayList<>();

    // ---------- 图书借阅 ----------
    private Long borrowTotal = 0L;
    private Long borrowBorrowing = 0L;
    private Long borrowOverdue = 0L;
    private Long borrowReturned = 0L;
    /** 借阅排行 Top N */
    private List<StatItem> topBooks = new ArrayList<>();

    // ---------- 缴费 ----------
    /** 应收总额 */
    private BigDecimal paymentTotalAmount = BigDecimal.ZERO;
    /** 已缴总额 */
    private BigDecimal paymentPaidAmount = BigDecimal.ZERO;
    private Long paymentPaidCount = 0L;
    private Long paymentPendingCount = 0L;
    /** 按缴费类型分布 */
    private List<StatItem> paymentByType = new ArrayList<>();

    // ---------- 失物招领 ----------
    private Long lostFoundLostCount = 0L;
    private Long lostFoundFoundCount = 0L;
    private Long lostFoundCompletedCount = 0L;
    private Long lostFoundActiveCount = 0L;

    // ---------- 活动 ----------
    private Long activityCount = 0L;
    private Long activityRegistrationCount = 0L;
    private Long activityCheckedInCount = 0L;

    // ---------- 请假 ----------
    private Long leaveTotal = 0L;
    private Long leavePendingCount = 0L;
    private Long leaveApprovedCount = 0L;
    private Long leaveRejectedCount = 0L;

    // ---------- 资源与内容 ----------
    private Long courseCount = 0L;
    private Long bookTotalCount = 0L;
    private Long bookAvailableCount = 0L;
    private Long clubCount = 0L;
    private Long seatReservationCount = 0L;
    private Long attendanceCount = 0L;
    private Long newsTotal = 0L;
    private Long newsPublished = 0L;

    /**
     * 校园卡月度收支趋势点
     */
    @Data
    public static class CardTrendPoint {
        /** 月份标签，格式 yyyy-MM */
        private String label;
        private BigDecimal recharge = BigDecimal.ZERO;
        private BigDecimal consume = BigDecimal.ZERO;

        public CardTrendPoint() {
        }

        public CardTrendPoint(String label) {
            this.label = label;
        }
    }

    /**
     * 通用统计条目（名称 + 数量，可选金额）
     */
    @Data
    public static class StatItem {
        private String name;
        private Long count;
        private BigDecimal amount;

        public StatItem() {
        }

        public StatItem(String name, Long count) {
            this.name = name;
            this.count = count;
        }

        public StatItem(String name, Long count, BigDecimal amount) {
            this.name = name;
            this.count = count;
            this.amount = amount;
        }
    }
}
