package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.SeatQueryRequest;
import com.campus.life.dto.SeatReservationRequest;
import com.campus.life.dto.SeatReservationVO;
import com.campus.life.entity.LibrarySeat;
import com.campus.life.entity.SeatReservation;
import com.campus.life.mapper.LibrarySeatMapper;
import com.campus.life.mapper.SeatReservationMapper;
import com.campus.life.service.SeatService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 座位服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SeatServiceImpl extends ServiceImpl<SeatReservationMapper, SeatReservation> implements SeatService {

    private final LibrarySeatMapper librarySeatMapper;

    @Override
    public List<LibrarySeat> querySeats(SeatQueryRequest request) {
        List<LibrarySeat> seats = librarySeatMapper.selectList(new LambdaQueryWrapper<LibrarySeat>()
                .eq(LibrarySeat::getFloor, request.getFloor())
                .orderByAsc(LibrarySeat::getSeatNo));

        Set<Long> bookedSeatIds = baseMapper.selectList(new LambdaQueryWrapper<SeatReservation>()
                .eq(SeatReservation::getDate, request.getDate())
                .in(SeatReservation::getStatus, "reserved", "checkedIn"))
                .stream()
                .map(SeatReservation::getSeatId)
                .collect(Collectors.toSet());

        return seats.stream()
                .filter(s -> !bookedSeatIds.contains(s.getId()))
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public SeatReservationVO reserveSeat(Long userId, SeatReservationRequest request) {
        LibrarySeat seat = librarySeatMapper.selectById(request.getSeatId());
        if (seat == null) {
            throw new BusinessException(ResultCode.SEAT_NOT_EXIST);
        }

        Long conflictCount = baseMapper.selectCount(new LambdaQueryWrapper<SeatReservation>()
                .eq(SeatReservation::getSeatId, request.getSeatId())
                .eq(SeatReservation::getDate, request.getDate())
                .in(SeatReservation::getStatus, "reserved", "checkedIn")
                .lt(SeatReservation::getStartTime, request.getEndTime())
                .gt(SeatReservation::getEndTime, request.getStartTime()));
        if (conflictCount > 0) {
            throw new BusinessException(ResultCode.SEAT_ALREADY_BOOKED);
        }

        SeatReservation reservation = new SeatReservation();
        reservation.setUserId(userId);
        reservation.setSeatId(seat.getId());
        reservation.setDate(request.getDate());
        reservation.setStartTime(request.getStartTime());
        reservation.setEndTime(request.getEndTime());
        reservation.setStatus("reserved");
        save(reservation);

        log.info("预约成功 | userId={} | seatId={} | reservationId={}", userId, seat.getId(), reservation.getId());
        return convertToVO(reservation, seat);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void cancelReservation(Long userId, Long reservationId) {
        SeatReservation reservation = getById(reservationId);
        if (reservation == null) {
            throw new BusinessException(ResultCode.RESERVATION_NOT_EXIST);
        }
        if (!reservation.getUserId().equals(userId)) {
            throw new BusinessException(ResultCode.NOT_RESERVATION_OWNER);
        }
        if ("cancelled".equals(reservation.getStatus())) {
            throw new BusinessException(ResultCode.RESERVATION_ALREADY_CANCELLED);
        }

        reservation.setStatus("cancelled");
        updateById(reservation);

        log.info("取消预约 | userId={} | reservationId={}", userId, reservationId);
    }

    @Override
    public List<SeatReservationVO> getMyReservations(Long userId) {
        List<SeatReservation> reservations = list(new LambdaQueryWrapper<SeatReservation>()
                .eq(SeatReservation::getUserId, userId)
                .orderByDesc(SeatReservation::getDate)
                .orderByDesc(SeatReservation::getStartTime));
        return reservations.stream().map(r -> {
            LibrarySeat seat = librarySeatMapper.selectById(r.getSeatId());
            return convertToVO(r, seat);
        }).collect(Collectors.toList());
    }

    private SeatReservationVO convertToVO(SeatReservation reservation, LibrarySeat seat) {
        SeatReservationVO vo = new SeatReservationVO();
        vo.setId(reservation.getId());
        vo.setCreateTime(reservation.getCreateTime());
        vo.setUpdateTime(reservation.getUpdateTime());
        vo.setUserId(reservation.getUserId());
        vo.setSeatId(reservation.getSeatId());
        vo.setDate(reservation.getDate());
        vo.setStartTime(reservation.getStartTime());
        vo.setEndTime(reservation.getEndTime());
        vo.setStatus(reservation.getStatus());
        if (seat != null) {
            vo.setSeatNo(seat.getSeatNo());
            vo.setAreaName(seat.getArea());
        }
        return vo;
    }
}