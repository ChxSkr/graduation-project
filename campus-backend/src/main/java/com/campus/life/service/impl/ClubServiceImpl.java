package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ClubDetailVO;
import com.campus.life.dto.ClubJoinVO;
import com.campus.life.dto.ClubVO;
import com.campus.life.dto.JoinRequestVO;
import com.campus.life.dto.MyClubBundleVO;
import com.campus.life.dto.PresidedClubVO;
import com.campus.life.dto.TeacherOptionVO;
import com.campus.life.entity.Club;
import com.campus.life.entity.ClubMember;
import com.campus.life.entity.StudentClubMember;
import com.campus.life.entity.TeacherClubMember;
import com.campus.life.mapper.ClubMapper;
import com.campus.life.mapper.StudentClubMemberMapper;
import com.campus.life.mapper.TeacherClubMemberMapper;
import com.campus.life.service.ClubCreationService;
import com.campus.life.service.ClubService;
import com.campus.life.service.IdentityService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * 社团服务实现
 * <p>
 * club 为全局表；社团成员分 student_* / teacher_* 两套表：
 * 加入申请只面向学生（写入 student_club_member），读取成员状态时两套表都查。
 * <p>
 * 成员状态口径：pending-待社长审核 / approved-已加入 / rejected-社长驳回 / left-已退出。
 * 退出与驳回只改 status、不做逻辑删除：uk_club_user(club_id, user_id) 不含 deleted，
 * 一旦逻辑删除该行，同一用户将永远无法通过唯一键再次申请该社团。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ClubServiceImpl extends ServiceImpl<ClubMapper, Club> implements ClubService {

    private final StudentClubMemberMapper studentMemberMapper;
    private final TeacherClubMemberMapper teacherMemberMapper;
    private final IdentityService identityService;
    private final ClubCreationService clubCreationService;

    /** 社团成员数量上限 */
    private static final int MAX_CLUB_MEMBERS = 500;

    /** 社团状态：1-正常（已成立） */
    private static final int CLUB_STATUS_ON = 1;

    private static final String MEMBER_PENDING = "pending";
    private static final String MEMBER_APPROVED = "approved";
    private static final String MEMBER_REJECTED = "rejected";
    private static final String MEMBER_LEFT = "left";

    private static final String ROLE_PRESIDENT = "president";
    private static final String ROLE_MEMBER = "member";

    // MARK: - 浏览

    @Override
    public List<ClubVO> getClubList(String keyword, String category) {
        LambdaQueryWrapper<Club> wrapper = new LambdaQueryWrapper<Club>()
                .eq(Club::getStatus, CLUB_STATUS_ON);
        if (StringUtils.hasText(keyword)) {
            wrapper.like(Club::getName, keyword.trim());
        }
        if (StringUtils.hasText(category)) {
            wrapper.eq(Club::getCategory, category.trim());
        }
        wrapper.orderByDesc(Club::getCreateTime);
        return list(wrapper).stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    public List<ClubVO> listAllForAdmin(String keyword, Integer status) {
        LambdaQueryWrapper<Club> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            wrapper.like(Club::getName, keyword.trim());
        }
        if (status != null) {
            wrapper.eq(Club::getStatus, status);
        }
        wrapper.orderByDesc(Club::getCreateTime);
        return list(wrapper).stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    public ClubDetailVO getClubDetail(Long userId, Long clubId) {
        Club club = getById(clubId);
        if (club == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_EXIST);
        }
        ClubDetailVO vo = new ClubDetailVO();
        vo.setId(club.getId());
        vo.setName(club.getName());
        vo.setLogo(club.getLogo());
        vo.setCategory(club.getCategory());
        vo.setDescription(club.getDescription());
        vo.setStatus(club.getStatus());
        vo.setMemberCount(club.getMembers());
        vo.setPresidentId(club.getPresidentId());
        vo.setTeacherId(club.getTeacherId());

        IdentityUser president = identityService.findById(club.getPresidentId(), UserType.STUDENT);
        if (president != null) {
            vo.setPresidentName(president.getName());
        }
        IdentityUser teacher = identityService.findById(club.getTeacherId(), UserType.TEACHER);
        if (teacher != null) {
            vo.setTeacherName(teacher.getName());
        }

        ClubMember member = findMember(clubId, userId);
        vo.setJoinedStatus(member == null ? null : member.getStatus());
        return vo;
    }

    @Override
    public List<TeacherOptionVO> searchTeachers(String keyword) {
        return identityService.listTeachersByKeyword(keyword).stream()
                .map(user -> new TeacherOptionVO(user.getId(), user.getAccount(), user.getName(),
                        user.getCollege(), user.getTitle()))
                .collect(Collectors.toList());
    }

    // MARK: - 加入 / 退出

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void applyJoin(Long userId, Long clubId) {
        if (UserContext.getUserTypeEnum() != UserType.STUDENT) {
            throw new BusinessException(ResultCode.NOT_STUDENT);
        }
        Club club = getById(clubId);
        if (club == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_EXIST);
        }
        if (club.getStatus() == null || club.getStatus() != CLUB_STATUS_ON) {
            throw new BusinessException(ResultCode.CLUB_NOT_APPROVED);
        }

        StudentClubMember existing = findStudentMember(clubId, userId);
        if (existing != null) {
            if (MEMBER_APPROVED.equals(existing.getStatus())) {
                throw new BusinessException(ResultCode.CLUB_ALREADY_JOINED);
            }
            if (MEMBER_PENDING.equals(existing.getStatus())) {
                throw new BusinessException(ResultCode.CLUB_JOIN_PENDING);
            }
        }

        if (club.getMembers() != null && club.getMembers() >= MAX_CLUB_MEMBERS) {
            throw new BusinessException(ResultCode.CLUB_MEMBER_LIMIT);
        }

        if (existing != null) {
            // 曾被驳回或已退出：复用原行改回待审核，避免撞 uk_club_user 唯一键
            existing.setStatus(MEMBER_PENDING);
            existing.setJoinTime(null);
            studentMemberMapper.updateById(existing);
        } else {
            StudentClubMember member = new StudentClubMember();
            member.setClubId(clubId);
            member.setUserId(userId);
            member.setRole(ROLE_MEMBER);
            member.setStatus(MEMBER_PENDING);
            studentMemberMapper.insert(member);
        }

        log.info("提交加入社团申请 | userId={} | clubId={}", userId, clubId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void leaveClub(Long userId, Long clubId) {
        Club club = getById(clubId);
        if (club == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_EXIST);
        }
        if (Objects.equals(club.getPresidentId(), userId)) {
            throw new BusinessException(ResultCode.CLUB_PRESIDENT_CANNOT_QUIT);
        }

        ClubMember member = findMember(clubId, userId);
        if (member == null || !MEMBER_APPROVED.equals(member.getStatus())) {
            throw new BusinessException(ResultCode.CLUB_NOT_MEMBER);
        }

        member.setStatus(MEMBER_LEFT);
        updateMember(member);

        club.setMembers(Math.max(0, (club.getMembers() == null ? 0 : club.getMembers()) - 1));
        updateById(club);

        log.info("退出社团 | userId={} | clubId={}", userId, clubId);
    }

    // MARK: - 我的社团 / 社长审批

    @Override
    public MyClubBundleVO getMyClubBundle(Long userId) {
        MyClubBundleVO bundle = new MyClubBundleVO();
        bundle.setCreations(clubCreationService.listMine(userId));
        bundle.setJoined(listMyJoins(userId));
        bundle.setPresided(listMyPresided(userId));
        return bundle;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void reviewJoinRequest(Long presidentId, Long clubId, Long applicantUserId,
                                  boolean approved, String remark) {
        Club club = getById(clubId);
        if (club == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_EXIST);
        }
        if (!Objects.equals(club.getPresidentId(), presidentId)) {
            throw new BusinessException(ResultCode.CLUB_NOT_PRESIDENT);
        }

        StudentClubMember member = findStudentMember(clubId, applicantUserId);
        if (member == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_MEMBER);
        }
        if (!MEMBER_PENDING.equals(member.getStatus())) {
            throw new BusinessException(ResultCode.CLUB_REQUEST_ALREADY_REVIEWED);
        }

        if (approved) {
            member.setStatus(MEMBER_APPROVED);
            member.setJoinTime(LocalDateTime.now());
            club.setMembers((club.getMembers() == null ? 0 : club.getMembers()) + 1);
            updateById(club);
        } else {
            member.setStatus(MEMBER_REJECTED);
        }
        studentMemberMapper.updateById(member);

        // 成员表未设审核备注列，备注仅记录到服务端日志
        log.info("社长审批加入申请 | presidentId={} | clubId={} | applicantUserId={} | approved={} | remark={}",
                presidentId, clubId, applicantUserId, approved, remark);
    }

    // MARK: - 成员查询与写入

    /**
     * 查询当前用户在两套成员表中的记录（学生表优先），无记录返回 null
     */
    private ClubMember findMember(Long clubId, Long userId) {
        StudentClubMember student = findStudentMember(clubId, userId);
        if (student != null) {
            return student;
        }
        return findTeacherMember(clubId, userId);
    }

    private StudentClubMember findStudentMember(Long clubId, Long userId) {
        if (clubId == null || userId == null) {
            return null;
        }
        return studentMemberMapper.selectOne(new LambdaQueryWrapper<StudentClubMember>()
                .eq(StudentClubMember::getClubId, clubId)
                .eq(StudentClubMember::getUserId, userId)
                .last("LIMIT 1"));
    }

    private TeacherClubMember findTeacherMember(Long clubId, Long userId) {
        if (clubId == null || userId == null) {
            return null;
        }
        return teacherMemberMapper.selectOne(new LambdaQueryWrapper<TeacherClubMember>()
                .eq(TeacherClubMember::getClubId, clubId)
                .eq(TeacherClubMember::getUserId, userId)
                .last("LIMIT 1"));
    }

    private void updateMember(ClubMember member) {
        if (member instanceof TeacherClubMember) {
            teacherMemberMapper.updateById((TeacherClubMember) member);
        } else {
            studentMemberMapper.updateById((StudentClubMember) member);
        }
    }

    private List<ClubJoinVO> listMyJoins(Long userId) {
        List<StudentClubMember> members = studentMemberMapper.selectList(new LambdaQueryWrapper<StudentClubMember>()
                .eq(StudentClubMember::getUserId, userId)
                .orderByDesc(StudentClubMember::getCreateTime));
        List<ClubJoinVO> result = new ArrayList<>();
        for (StudentClubMember member : members) {
            ClubJoinVO vo = new ClubJoinVO();
            vo.setId(member.getId());
            vo.setClubId(member.getClubId());
            vo.setRole(member.getRole());
            vo.setStatus(member.getStatus());
            vo.setApplyTime(member.getCreateTime());
            vo.setJoinTime(member.getJoinTime());
            Club club = getById(member.getClubId());
            if (club != null) {
                vo.setClubName(club.getName());
                vo.setClubCategory(club.getCategory());
            }
            result.add(vo);
        }
        return result;
    }

    private List<PresidedClubVO> listMyPresided(Long userId) {
        List<Club> clubs = list(new LambdaQueryWrapper<Club>()
                .eq(Club::getPresidentId, userId)
                .orderByDesc(Club::getCreateTime));
        List<PresidedClubVO> result = new ArrayList<>();
        for (Club club : clubs) {
            PresidedClubVO vo = new PresidedClubVO();
            vo.setClubId(club.getId());
            vo.setClubName(club.getName());
            vo.setCategory(club.getCategory());
            vo.setMemberCount(club.getMembers());
            vo.setPendingMembers(listPendingMembers(club.getId()));
            result.add(vo);
        }
        return result;
    }

    private List<JoinRequestVO> listPendingMembers(Long clubId) {
        List<StudentClubMember> members = studentMemberMapper.selectList(new LambdaQueryWrapper<StudentClubMember>()
                .eq(StudentClubMember::getClubId, clubId)
                .eq(StudentClubMember::getStatus, MEMBER_PENDING)
                .orderByAsc(StudentClubMember::getCreateTime));
        List<JoinRequestVO> result = new ArrayList<>();
        for (StudentClubMember member : members) {
            JoinRequestVO vo = new JoinRequestVO();
            vo.setUserId(member.getUserId());
            vo.setApplyTime(member.getCreateTime());
            IdentityUser user = identityService.findById(member.getUserId(), UserType.STUDENT);
            if (user != null) {
                vo.setUserName(user.getName());
                vo.setStudentId(user.getStudentId());
                vo.setCollege(user.getCollege());
            }
            result.add(vo);
        }
        return result;
    }

    private ClubVO convertToVO(Club club) {
        ClubVO vo = new ClubVO();
        vo.setId(club.getId());
        vo.setCreateTime(club.getCreateTime());
        vo.setUpdateTime(club.getUpdateTime());
        vo.setName(club.getName());
        vo.setLogo(club.getLogo());
        vo.setCategory(club.getCategory());
        vo.setDescription(club.getDescription());
        vo.setPresidentId(club.getPresidentId());
        vo.setMembers(club.getMembers());
        vo.setStatus(club.getStatus());
        vo.setMemberCount(club.getMembers());
        vo.setTeacherId(club.getTeacherId());

        IdentityUser president = identityService.findById(club.getPresidentId(), UserType.STUDENT);
        if (president != null) {
            vo.setPresidentName(president.getName());
        }
        IdentityUser teacher = identityService.findById(club.getTeacherId(), UserType.TEACHER);
        if (teacher != null) {
            vo.setTeacherName(teacher.getName());
        }
        return vo;
    }
}
