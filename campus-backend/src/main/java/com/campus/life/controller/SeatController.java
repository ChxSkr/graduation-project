package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.SeatQueryRequest;
import com.campus.life.dto.SeatReservationRequest;
import com.campus.life.dto.SeatReservationVO;
import com.campus.life.entity.LibrarySeat;
import com.campus.life.service.SeatService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 座位控制器
 * 路径前缀：/seats
 */
@RestController
@RequestMapping("/seats")
@RequiredArgsConstructor
public class SeatController {

    private final SeatService seatService;

    /**
     * 查询可用座位
     * GET /api/seats/query?floor=1&date=2024-01-15
     */
    @GetMapping("/query")
    public Result<List<LibrarySeat>> querySeats(@Valid SeatQueryRequest request) {
        return Result.success(seatService.querySeats(request));
    }

    /**
     * 预约座位
     * POST /api/seats/reserve
     */
    @PostMapping("/reserve")
    public Result<SeatReservationVO> reserveSeat(@Valid @RequestBody SeatReservationRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(seatService.reserveSeat(userId, request), "预约成功");
    }

    /**
     * 取消预约
     * DELETE /api/seats/reserve/{id}
     */
    @DeleteMapping("/reserve/{id}")
    public Result<Void> cancelReservation(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        seatService.cancelReservation(userId, id);
        return Result.success(null, "取消成功");
    }

    /**
     * 查询我的预约
     * GET /api/seats/my/reservations
     */
    @GetMapping("/my/reservations")
    public Result<List<SeatReservationVO>> getMyReservations() {
        Long userId = UserContext.getUserId();
        return Result.success(seatService.getMyReservations(userId));
    }
}