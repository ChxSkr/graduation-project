package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.PaymentCreateRequest;
import com.campus.life.dto.PaymentVO;
import com.campus.life.service.PaymentService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 缴费控制器
 * 路径前缀：/payments
 * 提供缴费记录的创建、查询、完成缴费等功能
 */
@RestController
@RequestMapping("/payments")
@RequiredArgsConstructor
public class PaymentController {

    private final PaymentService paymentService;

    /**
     * 创建缴费记录
     * POST /api/payments
     */
    @PostMapping
    public Result<PaymentVO> createPayment(@Valid @RequestBody PaymentCreateRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(paymentService.createPayment(userId, request), "创建缴费记录成功");
    }

    /**
     * 查询我的缴费记录
     * GET /api/payments?type=water
     */
    @GetMapping
    public Result<List<PaymentVO>> getMyPayments(@RequestParam(required = false) String type) {
        Long userId = UserContext.getUserId();
        return Result.success(paymentService.getMyPayments(userId, type));
    }

    /**
     * 完成缴费
     * POST /api/payments/{id}/complete
     */
    @PostMapping("/{id}/complete")
    public Result<PaymentVO> completePayment(@PathVariable Long id) {
        return Result.success(paymentService.completePayment(id), "缴费完成");
    }
}