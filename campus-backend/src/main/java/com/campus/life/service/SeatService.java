package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.SeatQueryRequest;
import com.campus.life.dto.SeatReservationRequest;
import com.campus.life.dto.SeatReservationVO;
import com.campus.life.entity.LibrarySeat;
import com.campus.life.entity.SeatReservation;

import java.util.List;

/**
 * 座位服务接口
 */
public interface SeatService extends IService<SeatReservation> {

    /**
     * 查询可用座位
     */
    List<LibrarySeat> querySeats(SeatQueryRequest request);

    /**
     * 预约座位
     */
    SeatReservationVO reserveSeat(Long userId, SeatReservationRequest request);

    /**
     * 取消预约
     */
    void cancelReservation(Long userId, Long reservationId);

    /**
     * 获取我的预约记录
     */
    List<SeatReservationVO> getMyReservations(Long userId);
}