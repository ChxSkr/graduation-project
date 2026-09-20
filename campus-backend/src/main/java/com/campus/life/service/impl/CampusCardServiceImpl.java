package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ConsumeRequest;
import com.campus.life.dto.MonthlySummaryVO;
import com.campus.life.dto.RechargeRequest;
import com.campus.life.entity.CampusCard;
import com.campus.life.entity.CardRecord;
import com.campus.life.entity.StudentCampusCard;
import com.campus.life.entity.StudentCardRecord;
import com.campus.life.entity.TeacherCampusCard;
import com.campus.life.entity.TeacherCardRecord;
import com.campus.life.mapper.StudentCampusCardMapper;
import com.campus.life.mapper.StudentCardRecordMapper;
import com.campus.life.mapper.TeacherCampusCardMapper;
import com.campus.life.mapper.TeacherCardRecordMapper;
import com.campus.life.service.CampusCardService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 校园卡服务实现
 * 按当前登录用户类型在 student_* / teacher_* 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CampusCardServiceImpl implements CampusCardService {

    private final StudentCampusCardMapper studentCardMapper;
    private final TeacherCampusCardMapper teacherCardMapper;
    private final StudentCardRecordMapper studentRecordMapper;
    private final TeacherCardRecordMapper teacherRecordMapper;

    @Override
    public CampusCard getCurrentCard() {
        Long userId = UserContext.getUserId();
        CampusCard card = selectCard(userId, currentType());
        if (card == null) {
            // 兜底：老用户无卡时自动开户（初始状态为未激活），避免报"卡不存在"
            card = createCardForUser(userId, UserContext.getName(), currentType());
        }
        return card;
    }

    @Override
    public CampusCard createCardForUser(Long userId, String userName, UserType userType) {
        UserType type = userType == null ? UserType.STUDENT : userType;
        String name = StringUtils.hasText(userName) ? userName : (type == UserType.TEACHER ? "教师" : "学生");
        String cardNo = generateCardNo(userId);
        CampusCard card;
        if (type == UserType.TEACHER) {
            TeacherCampusCard teacherCard = new TeacherCampusCard();
            teacherCard.setUserId(userId);
            teacherCard.setCardNo(cardNo);
            teacherCard.setBalance(BigDecimal.ZERO);
            teacherCard.setUserName(name);
            teacherCard.setStatus("inactive");
            teacherCardMapper.insert(teacherCard);
            card = teacherCard;
        } else {
            StudentCampusCard studentCard = new StudentCampusCard();
            studentCard.setUserId(userId);
            studentCard.setCardNo(cardNo);
            studentCard.setBalance(BigDecimal.ZERO);
            studentCard.setUserName(name);
            studentCard.setStatus("inactive");
            studentCardMapper.insert(studentCard);
            card = studentCard;
        }
        log.info("校园卡开户成功 | userId={} | userType={} | cardNo={} | status=inactive",
                userId, type, card.getCardNo());
        return card;
    }

    @Override
    public CampusCard activate() {
        CampusCard card = getCurrentCard();
        if ("normal".equals(card.getStatus())) {
            return card; // 已激活，幂等返回
        }
        if ("inactive".equals(card.getStatus())) {
            card.setStatus("normal");
            updateCard(card);
            log.info("校园卡激活成功 | userId={} | cardNo={}", card.getUserId(), card.getCardNo());
            return card;
        }
        throw new BusinessException("当前卡片状态不允许激活");
    }

    /**
     * 生成校园卡卡号（20 位，基于用户 ID，保证唯一）
     */
    private String generateCardNo(Long userId) {
        return String.format("6228%016d", userId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CampusCard recharge(RechargeRequest request) {
        CampusCard card = getCurrentCard();
        if ("inactive".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_NOT_ACTIVATED);
        }
        if ("lost".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_LOST, "卡片已挂失，无法充值");
        }
        if ("frozen".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_FROZEN, "卡片已冻结，无法充值");
        }
        card.setBalance(card.getBalance().add(request.getAmount()));
        updateCard(card);

        CardRecord record = newRecord(card);
        record.setCardId(card.getId());
        record.setUserId(card.getUserId());
        record.setAmount(request.getAmount());
        record.setType("recharge");
        record.setLocation("线上充值");
        record.setDescription(StringUtils.hasText(request.getDescription()) ? request.getDescription() : request.getChannel() + "充值");
        record.setRecordTime(LocalDateTime.now());
        insertRecord(record);

        log.info("充值成功 | userId={} | amount={} | balance={}", card.getUserId(), request.getAmount(), card.getBalance());
        return card;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CampusCard consume(ConsumeRequest request) {
        CampusCard card = getCurrentCard();
        if ("inactive".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_NOT_ACTIVATED);
        }
        if ("lost".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_LOST, "卡片已挂失，无法消费");
        }
        if ("frozen".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_FROZEN, "卡片已冻结，无法消费");
        }
        if (card.getBalance().compareTo(request.getAmount()) < 0) {
            throw new BusinessException(ResultCode.BALANCE_NOT_ENOUGH);
        }
        card.setBalance(card.getBalance().subtract(request.getAmount()));
        updateCard(card);

        CardRecord record = newRecord(card);
        record.setCardId(card.getId());
        record.setUserId(card.getUserId());
        record.setAmount(request.getAmount().negate());
        record.setType("consume");
        record.setLocation(request.getLocation());
        record.setDescription(request.getDescription());
        record.setRecordTime(LocalDateTime.now());
        insertRecord(record);

        log.info("消费成功 | userId={} | amount={} | balance={}", card.getUserId(), request.getAmount(), card.getBalance());
        return card;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CampusCard toggleLostStatus() {
        CampusCard card = getCurrentCard();
        if ("inactive".equals(card.getStatus())) {
            throw new BusinessException(ResultCode.CARD_NOT_ACTIVATED);
        }
        if ("normal".equals(card.getStatus())) {
            card.setStatus("lost");
        } else if ("lost".equals(card.getStatus())) {
            card.setStatus("normal");
        } else {
            throw new BusinessException("当前卡片状态不允许此操作");
        }
        updateCard(card);
        return card;
    }

    @Override
    public List<CardRecord> listRecords(String type) {
        Long userId = UserContext.getUserId();
        List<CardRecord> records = selectRecords(userId, currentType());
        if (StringUtils.hasText(type) && !"all".equals(type)) {
            List<CardRecord> filtered = new ArrayList<>();
            for (CardRecord record : records) {
                if (type.equals(record.getType())) {
                    filtered.add(record);
                }
            }
            return filtered;
        }
        return records;
    }

    @Override
    public List<MonthlySummaryVO> getMonthlySummary() {
        Long userId = UserContext.getUserId();
        List<CardRecord> records = selectRecords(userId, currentType());

        DateTimeFormatter fmt = DateTimeFormatter.ofPattern("yyyy-MM");
        Map<String, MonthlySummaryVO> map = new LinkedHashMap<>();
        for (CardRecord r : records) {
            String month = r.getRecordTime().format(fmt);
            MonthlySummaryVO vo = map.computeIfAbsent(month, k -> {
                MonthlySummaryVO s = new MonthlySummaryVO();
                s.setMonth(k);
                s.setTotalRecharge(BigDecimal.ZERO);
                s.setTotalConsume(BigDecimal.ZERO);
                return s;
            });
            if ("recharge".equals(r.getType())) {
                vo.setTotalRecharge(vo.getTotalRecharge().add(r.getAmount()));
            } else {
                vo.setTotalConsume(vo.getTotalConsume().add(r.getAmount().abs()));
            }
        }
        return new ArrayList<>(map.values());
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private CampusCard selectCard(Long userId, UserType type) {
        if (type == UserType.TEACHER) {
            return teacherCardMapper.selectOne(new LambdaQueryWrapper<TeacherCampusCard>()
                    .eq(TeacherCampusCard::getUserId, userId));
        }
        return studentCardMapper.selectOne(new LambdaQueryWrapper<StudentCampusCard>()
                .eq(StudentCampusCard::getUserId, userId));
    }

    private void updateCard(CampusCard card) {
        if (card instanceof TeacherCampusCard) {
            teacherCardMapper.updateById((TeacherCampusCard) card);
        } else {
            studentCardMapper.updateById((StudentCampusCard) card);
        }
    }

    private CardRecord newRecord(CampusCard card) {
        return card instanceof TeacherCampusCard ? new TeacherCardRecord() : new StudentCardRecord();
    }

    private void insertRecord(CardRecord record) {
        if (record instanceof TeacherCardRecord) {
            teacherRecordMapper.insert((TeacherCardRecord) record);
        } else {
            studentRecordMapper.insert((StudentCardRecord) record);
        }
    }

    private List<CardRecord> selectRecords(Long userId, UserType type) {
        if (type == UserType.TEACHER) {
            List<TeacherCardRecord> list = teacherRecordMapper.selectList(new LambdaQueryWrapper<TeacherCardRecord>()
                    .eq(TeacherCardRecord::getUserId, userId)
                    .orderByDesc(TeacherCardRecord::getRecordTime));
            return new ArrayList<>(list);
        }
        List<StudentCardRecord> list = studentRecordMapper.selectList(new LambdaQueryWrapper<StudentCardRecord>()
                .eq(StudentCardRecord::getUserId, userId)
                .orderByDesc(StudentCardRecord::getRecordTime));
        return new ArrayList<>(list);
    }
}
