package com.campus.life.service;

import com.campus.life.dto.PaymentCreateRequest;
import com.campus.life.dto.PaymentVO;

import java.util.List;

public interface PaymentService {

    PaymentVO createPayment(Long userId, PaymentCreateRequest request);

    List<PaymentVO> getMyPayments(Long userId, String type);

    PaymentVO completePayment(Long paymentId);
}
