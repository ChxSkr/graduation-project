package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.SeatQueryRequest;
import com.campus.life.dto.SeatReservationRequest;
import com.campus.life.dto.SeatReservationVO;
import com.campus.life.entity.LibrarySeat;
import com.campus.life.entity.SeatReservation;
import com.campus.life.entity.StudentSeatReservation;
import com.campus.life.entity.TeacherSeatReservation;
import com.campus.life.mapper.LibrarySeatMapper;
import com.campus.life.mapper.StudentSeatReservationMapper;
import com.campus.life.mapper.TeacherSeatReservationMapper;
import com.campus.life.service.SeatService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 座位服务实现
 * 个人预约数据按用户类型在 student_ / teacher_ 两套表之间派发；
 * 座位占用情况是全局资源，查询时需合并两张表
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SeatServiceImpl implements SeatService {

    private final LibrarySeatMapper librarySeatMapper;
    private final StudentSeatReservationMapper studentMapper;
    private final TeacherSeatReservationMapper teacherMapper;

    @Override
    public List<LibrarySeat> querySeats(SeatQueryRequest request) {
        List<LibrarySeat> seats = librarySeatMapper.selectList(new LambdaQueryWrapper<LibrarySeat>()
                .eq(LibrarySeat::getFloor, request.getFloor())
                .orderByAsc(LibrarySeat::getSeatNo));

        Set<Long> bookedSeatIds = selectBookedSeatIds(request.getDate());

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

        Long conflictCount = countConflicts(request);
        if (conflictCount > 0) {
            throw new BusinessException(ResultCode.SEAT_ALREADY_BOOKED);
        }

        SeatReservation reservation = newRecord();
        reservation.setUserId(userId);
        reservation.setSeatId(seat.getId());
        reservation.setDate(request.getDate());
        reservation.setStartTime(request.getStartTime());
        reservation.setEndTime(request.getEndTime());
        reservation.setStatus("reserved");
        insertReservation(reservation);

        log.info("预约成功 | userId={} | seatId={} | reservationId={}", userId, seat.getId(), reservation.getId());
        return convertToVO(reservation, seat);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void cancelReservation(Long userId, Long reservationId) {
        SeatReservation reservation = selectById(reservationId, currentType());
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
        updateReservation(reservation);

        log.info("取消预约 | userId={} | reservationId={}", userId, reservationId);
    }

    @Override
    public List<SeatReservationVO> getMyReservations(Long userId) {
        List<SeatReservation> reservations = selectByUserId(userId, currentType());
        return reservations.stream().map(r -> {
            LibrarySeat seat = librarySeatMapper.selectById(r.getSeatId());
            return convertToVO(r, seat);
        }).collect(Collectors.toList());
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private SeatReservation newRecord() {
        return currentType() == UserType.TEACHER ? new TeacherSeatReservation() : new StudentSeatReservation();
    }

    private void insertReservation(SeatReservation reservation) {
        if (reservation instanceof TeacherSeatReservation) {
            teacherMapper.insert((TeacherSeatReservation) reservation);
        } else {
            studentMapper.insert((StudentSeatReservation) reservation);
        }
    }

    private void updateReservation(SeatReservation reservation) {
        if (reservation instanceof TeacherSeatReservation) {
            teacherMapper.updateById((TeacherSeatReservation) reservation);
        } else {
            studentMapper.updateById((StudentSeatReservation) reservation);
        }
    }

    private SeatReservation selectById(Long reservationId, UserType type) {
        if (type == UserType.TEACHER) {
            return teacherMapper.selectById(reservationId);
        }
        return studentMapper.selectById(reservationId);
    }

    private List<SeatReservation> selectByUserId(Long userId, UserType type) {
        if (type == UserType.TEACHER) {
            List<TeacherSeatReservation> list = teacherMapper.selectList(new LambdaQueryWrapper<TeacherSeatReservation>()
                    .eq(TeacherSeatReservation::getUserId, userId)
                    .orderByDesc(TeacherSeatReservation::getDate)
                    .orderByDesc(TeacherSeatReservation::getStartTime));
            return new ArrayList<>(list);
        }
        List<StudentSeatReservation> list = studentMapper.selectList(new LambdaQueryWrapper<StudentSeatReservation>()
                .eq(StudentSeatReservation::getUserId, userId)
                .orderByDesc(StudentSeatReservation::getDate)
                .orderByDesc(StudentSeatReservation::getStartTime));
        return new ArrayList<>(list);
    }

    private Set<Long> selectBookedSeatIds(LocalDate date) {
        Set<Long> bookedSeatIds = new HashSet<>();
        studentMapper.selectList(new LambdaQueryWrapper<StudentSeatReservation>()
                        .eq(StudentSeatReservation::getDate, date)
                        .in(StudentSeatReservation::getStatus, "reserved", "checkedIn"))
                .forEach(r -> bookedSeatIds.add(r.getSeatId()));
        teacherMapper.selectList(new LambdaQueryWrapper<TeacherSeatReservation>()
                        .eq(TeacherSeatReservation::getDate, date)
                        .in(TeacherSeatReservation::getStatus, "reserved", "checkedIn"))
                .forEach(r -> bookedSeatIds.add(r.getSeatId()));
        return bookedSeatIds;
    }

    private Long countConflicts(SeatReservationRequest request) {
        Long studentCount = studentMapper.selectCount(new LambdaQueryWrapper<StudentSeatReservation>()
                .eq(StudentSeatReservation::getSeatId, request.getSeatId())
                .eq(StudentSeatReservation::getDate, request.getDate())
                .in(StudentSeatReservation::getStatus, "reserved", "checkedIn")
                .lt(StudentSeatReservation::getStartTime, request.getEndTime())
                .gt(StudentSeatReservation::getEndTime, request.getStartTime()));
        Long teacherCount = teacherMapper.selectCount(new LambdaQueryWrapper<TeacherSeatReservation>()
                .eq(TeacherSeatReservation::getSeatId, request.getSeatId())
                .eq(TeacherSeatReservation::getDate, request.getDate())
                .in(TeacherSeatReservation::getStatus, "reserved", "checkedIn")
                .lt(TeacherSeatReservation::getStartTime, request.getEndTime())
                .gt(TeacherSeatReservation::getEndTime, request.getStartTime()));
        return studentCount + teacherCount;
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
