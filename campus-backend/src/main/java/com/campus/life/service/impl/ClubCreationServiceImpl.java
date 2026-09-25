package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ClubCreationApplyRequest;
import com.campus.life.dto.ClubCreationVO;
import com.campus.life.entity.Club;
import com.campus.life.entity.ClubCreationRequest;
import com.campus.life.entity.StudentClubMember;
import com.campus.life.mapper.ClubCreationRequestMapper;
import com.campus.life.mapper.ClubMapper;
import com.campus.life.mapper.StudentClubMemberMapper;
import com.campus.life.service.ClubCreationService;
import com.campus.life.service.IdentityService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 社团创建申请服务实现
 * 与调课申请（CourseChangeServiceImpl）保持同一套「提交-待审-审批」结构。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ClubCreationServiceImpl extends ServiceImpl<ClubCreationRequestMapper, ClubCreationRequest>
        implements ClubCreationService {

    private final ClubMapper clubMapper;
    private final StudentClubMemberMapper studentMemberMapper;
    private final IdentityService identityService;

    private static final String STATUS_PENDING = "pending";
    private static final String STATUS_APPROVED = "approved";
    private static final String STATUS_REJECTED = "rejected";

    /** 社团状态：1-正常（已成立） */
    private static final int CLUB_STATUS_ON = 1;

    private static final String ROLE_PRESIDENT = "president";

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClubCreationVO apply(Long userId, ClubCreationApplyRequest request) {
        if (UserContext.getUserTypeEnum() != UserType.STUDENT) {
            throw new BusinessException(ResultCode.CLUB_CREATE_ONLY_STUDENT);
        }

        IdentityUser teacher = identityService.findById(request.getTeacherId(), UserType.TEACHER);
        if (teacher == null) {
            throw new BusinessException(ResultCode.CLUB_TEACHER_NOT_EXIST);
        }

        String clubName = request.getClubName().trim();
        if (nameTaken(clubName, null)) {
            throw new BusinessException(ResultCode.CLUB_NAME_EXISTS);
        }

        long pending = count(new LambdaQueryWrapper<ClubCreationRequest>()
                .eq(ClubCreationRequest::getApplicantId, userId)
                .eq(ClubCreationRequest::getStatus, STATUS_PENDING));
        if (pending > 0) {
            throw new BusinessException(ResultCode.CLUB_CREATE_PENDING_EXISTS);
        }

        ClubCreationRequest entity = new ClubCreationRequest();
        entity.setApplicantId(userId);
        entity.setClubName(clubName);
        entity.setCategory(StringUtils.hasText(request.getCategory()) ? request.getCategory().trim() : null);
        entity.setDescription(request.getDescription());
        entity.setLogo(request.getLogo());
        entity.setTeacherId(teacher.getId());
        entity.setTeacherName(teacher.getName());
        entity.setReason(StringUtils.hasText(request.getReason()) ? request.getReason().trim() : null);
        entity.setStatus(STATUS_PENDING);
        save(entity);

        log.info("提交社团创建申请 | userId={} | requestId={} | clubName={}", userId, entity.getId(), clubName);
        return toVO(entity);
    }

    @Override
    public List<ClubCreationVO> listMine(Long userId) {
        return list(new LambdaQueryWrapper<ClubCreationRequest>()
                .eq(ClubCreationRequest::getApplicantId, userId)
                .orderByDesc(ClubCreationRequest::getCreateTime))
                .stream()
                .map(this::toVO)
                .collect(Collectors.toList());
    }

    @Override
    public List<ClubCreationVO> listAll(String status) {
        LambdaQueryWrapper<ClubCreationRequest> wrapper =
                new LambdaQueryWrapper<ClubCreationRequest>()
                        .orderByDesc(ClubCreationRequest::getCreateTime);
        if (StringUtils.hasText(status)) {
            wrapper.eq(ClubCreationRequest::getStatus, status.trim());
        }
        return list(wrapper).stream().map(this::toVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void review(Long adminId, Long id, boolean approved, String remark) {
        ClubCreationRequest request = getById(id);
        if (request == null) {
            throw new BusinessException(ResultCode.CLUB_CREATE_REQUEST_NOT_EXIST);
        }
        if (!STATUS_PENDING.equals(request.getStatus())) {
            throw new BusinessException(ResultCode.CLUB_REQUEST_ALREADY_REVIEWED);
        }

        if (approved) {
            // 提交到审批之间社团名可能已被占用，通过前必须再校验一次
            if (nameTaken(request.getClubName(), null)) {
                throw new BusinessException(ResultCode.CLUB_NAME_EXISTS);
            }

            Club club = new Club();
            club.setName(request.getClubName());
            club.setCategory(request.getCategory());
            club.setDescription(request.getDescription());
            club.setLogo(request.getLogo());
            club.setPresidentId(request.getApplicantId());
            club.setTeacherId(request.getTeacherId());
            club.setMembers(1);
            club.setStatus(CLUB_STATUS_ON);
            clubMapper.insert(club);

            // 申请人自动成为社长成员行，否则「我的社团」查不到其管理的社团
            StudentClubMember member = new StudentClubMember();
            member.setClubId(club.getId());
            member.setUserId(request.getApplicantId());
            member.setRole(ROLE_PRESIDENT);
            member.setStatus(STATUS_APPROVED);
            member.setJoinTime(LocalDateTime.now());
            studentMemberMapper.insert(member);

            request.setCreatedClubId(club.getId());
            request.setStatus(STATUS_APPROVED);
            log.info("社团创建申请通过 | adminId={} | requestId={} | clubId={}", adminId, id, club.getId());
        } else {
            request.setStatus(STATUS_REJECTED);
            log.info("社团创建申请驳回 | adminId={} | requestId={}", adminId, id);
        }

        request.setReviewerId(adminId);
        request.setReviewRemark(remark);
        updateById(request);
    }

    /**
     * 社团名称是否已被占用；excludeId 用于排除自身（当前无重命名场景，保留扩展位）
     */
    private boolean nameTaken(String clubName, Long excludeId) {
        LambdaQueryWrapper<Club> wrapper = new LambdaQueryWrapper<Club>()
                .eq(Club::getName, clubName);
        if (excludeId != null) {
            wrapper.ne(Club::getId, excludeId);
        }
        return clubMapper.selectCount(wrapper) > 0;
    }

    private ClubCreationVO toVO(ClubCreationRequest request) {
        ClubCreationVO vo = new ClubCreationVO();
        vo.setId(request.getId());
        vo.setApplicantId(request.getApplicantId());
        vo.setClubName(request.getClubName());
        vo.setCategory(request.getCategory());
        vo.setDescription(request.getDescription());
        vo.setLogo(request.getLogo());
        vo.setTeacherId(request.getTeacherId());
        vo.setTeacherName(request.getTeacherName());
        vo.setReason(request.getReason());
        vo.setStatus(request.getStatus());
        vo.setReviewerId(request.getReviewerId());
        vo.setReviewRemark(request.getReviewRemark());
        vo.setCreatedClubId(request.getCreatedClubId());
        vo.setCreateTime(request.getCreateTime());
        vo.setUpdateTime(request.getUpdateTime());

        IdentityUser applicant = identityService.findById(request.getApplicantId(), UserType.STUDENT);
        if (applicant != null) {
            vo.setApplicantName(applicant.getName());
        }
        IdentityUser reviewer = identityService.findById(request.getReviewerId(), UserType.ADMIN);
        if (reviewer != null) {
            vo.setReviewerName(reviewer.getName());
        }
        return vo;
    }
}
