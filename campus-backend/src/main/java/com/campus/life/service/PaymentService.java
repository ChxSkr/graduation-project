package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.PaymentCreateRequest;
import com.campus.life.dto.PaymentVO;
import com.campus.life.entity.Payment;

import java.util.List;

public interface PaymentService extends IService<Payment> {

    PaymentVO createPayment(Long userId, PaymentCreateRequest request);

    List<PaymentVO> getMyPayments(Long userId, String type);

    PaymentVO completePayment(Long paymentId);
}