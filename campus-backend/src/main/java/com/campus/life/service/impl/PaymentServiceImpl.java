package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.PaymentCreateRequest;
import com.campus.life.dto.PaymentVO;
import com.campus.life.entity.Payment;
import com.campus.life.entity.SysUser;
import com.campus.life.mapper.PaymentMapper;
import com.campus.life.mapper.SysUserMapper;
import com.campus.life.service.PaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentServiceImpl extends ServiceImpl<PaymentMapper, Payment> implements PaymentService {

    private final SysUserMapper sysUserMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PaymentVO createPayment(Long userId, PaymentCreateRequest request) {
        if (request.getAmount() == null || request.getAmount().compareTo(BigDecimal.ZERO) <= 0) {
            throw new BusinessException(ResultCode.PAYMENT_AMOUNT_INVALID);
        }

        SysUser user = sysUserMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        Payment payment = new Payment();
        payment.setUserId(userId);
        payment.setType(request.getType());
        payment.setTitle(request.getTitle());
        payment.setAmount(request.getAmount());
        payment.setPeriod(request.getPeriod());
        payment.setStatus("pending");
        save(payment);

        log.info("创建缴费记录 | userId={} | paymentId={} | amount={}", userId, payment.getId(), payment.getAmount());
        return convertToVO(payment);
    }

    @Override
    public List<PaymentVO> getMyPayments(Long userId, String type) {
        LambdaQueryWrapper<Payment> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Payment::getUserId, userId);
        if (StringUtils.hasText(type)) {
            wrapper.eq(Payment::getType, type);
        }
        wrapper.orderByDesc(Payment::getCreateTime);
        List<Payment> payments = list(wrapper);
        return payments.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PaymentVO completePayment(Long paymentId) {
        Payment payment = getById(paymentId);
        if (payment == null) {
            throw new BusinessException(ResultCode.PAYMENT_NOT_EXIST);
        }
        if ("completed".equals(payment.getStatus())) {
            throw new BusinessException(ResultCode.PAYMENT_ALREADY_COMPLETED);
        }

        payment.setStatus("completed");
        payment.setPayTime(LocalDateTime.now());
        updateById(payment);

        log.info("缴费完成 | paymentId={} | userId={} | amount={}", paymentId, payment.getUserId(), payment.getAmount());
        return convertToVO(payment);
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
        SysUser user = sysUserMapper.selectById(payment.getUserId());
        if (user != null) {
            vo.setUserName(user.getName());
        }
        return vo;
    }
}