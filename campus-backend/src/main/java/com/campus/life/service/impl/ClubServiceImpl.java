package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ClubCreateRequest;
import com.campus.life.dto.ClubVO;
import com.campus.life.entity.Club;
import com.campus.life.entity.ClubMember;
import com.campus.life.entity.StudentClubMember;
import com.campus.life.entity.TeacherClubMember;
import com.campus.life.mapper.ClubMapper;
import com.campus.life.mapper.StudentClubMemberMapper;
import com.campus.life.mapper.TeacherClubMemberMapper;
import com.campus.life.service.ClubService;
import com.campus.life.service.IdentityService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 社团服务实现
 * Club 为全局表；社团成员按当前登录用户类型在 student_* / teacher_* 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ClubServiceImpl extends ServiceImpl<ClubMapper, Club> implements ClubService {

    private final StudentClubMemberMapper studentMemberMapper;
    private final TeacherClubMemberMapper teacherMemberMapper;
    private final IdentityService identityService;

    private static final int MAX_CLUB_MEMBERS = 500;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClubVO createClub(Long userId, ClubCreateRequest request) {
        IdentityUser user = identityService.findById(userId, null);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        Club club = new Club();
        club.setName(request.getName());
        club.setCategory(request.getCategory());
        club.setDescription(request.getDescription());
        club.setPresidentId(userId);
        club.setPresidentName(user.getName());
        club.setMembers(1);
        club.setStatus("active");
        save(club);

        ClubMember member = newMember();
        member.setClubId(club.getId());
        member.setUserId(userId);
        member.setUserName(user.getName());
        member.setRole("president");
        member.setJoinDate(LocalDate.now());
        member.setStatus("active");
        insertMember(member);

        log.info("创建社团成功 | userId={} | clubId={}", userId, club.getId());
        return convertToVO(club);
    }

    @Override
    public List<ClubVO> getClubList() {
        LambdaQueryWrapper<Club> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Club::getStatus, "active");
        wrapper.orderByDesc(Club::getCreateTime);
        List<Club> clubs = list(wrapper);
        return clubs.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClubVO joinClub(Long userId, Long clubId) {
        Club club = getById(clubId);
        if (club == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_EXIST);
        }

        if (countActiveMember(clubId, userId) > 0) {
            throw new BusinessException(ResultCode.CLUB_ALREADY_JOINED);
        }

        if (club.getMembers() >= MAX_CLUB_MEMBERS) {
            throw new BusinessException(ResultCode.CLUB_MEMBER_LIMIT);
        }

        IdentityUser user = identityService.findById(userId, null);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        ClubMember member = newMember();
        member.setClubId(clubId);
        member.setUserId(userId);
        member.setUserName(user.getName());
        member.setRole("member");
        member.setJoinDate(LocalDate.now());
        member.setStatus("active");
        insertMember(member);

        club.setMembers(club.getMembers() + 1);
        updateById(club);

        log.info("加入社团成功 | userId={} | clubId={}", userId, clubId);
        return convertToVO(club);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void leaveClub(Long userId, Long clubId) {
        ClubMember member = selectActiveMember(clubId, userId);
        if (member == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_MEMBER);
        }

        member.setStatus("inactive");
        updateMember(member);

        Club club = getById(clubId);
        if (club != null) {
            club.setMembers(Math.max(0, club.getMembers() - 1));
            updateById(club);
        }

        log.info("退出社团 | userId={} | clubId={}", userId, clubId);
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private ClubMember newMember() {
        return currentType() == UserType.TEACHER ? new TeacherClubMember() : new StudentClubMember();
    }

    private void insertMember(ClubMember member) {
        if (member instanceof TeacherClubMember) {
            teacherMemberMapper.insert((TeacherClubMember) member);
        } else {
            studentMemberMapper.insert((StudentClubMember) member);
        }
    }

    private void updateMember(ClubMember member) {
        if (member instanceof TeacherClubMember) {
            teacherMemberMapper.updateById((TeacherClubMember) member);
        } else {
            studentMemberMapper.updateById((StudentClubMember) member);
        }
    }

    private long countActiveMember(Long clubId, Long userId) {
        if (currentType() == UserType.TEACHER) {
            return teacherMemberMapper.selectCount(new LambdaQueryWrapper<TeacherClubMember>()
                    .eq(TeacherClubMember::getClubId, clubId)
                    .eq(TeacherClubMember::getUserId, userId)
                    .eq(TeacherClubMember::getStatus, "active"));
        }
        return studentMemberMapper.selectCount(new LambdaQueryWrapper<StudentClubMember>()
                .eq(StudentClubMember::getClubId, clubId)
                .eq(StudentClubMember::getUserId, userId)
                .eq(StudentClubMember::getStatus, "active"));
    }

    private ClubMember selectActiveMember(Long clubId, Long userId) {
        if (currentType() == UserType.TEACHER) {
            return teacherMemberMapper.selectOne(new LambdaQueryWrapper<TeacherClubMember>()
                    .eq(TeacherClubMember::getClubId, clubId)
                    .eq(TeacherClubMember::getUserId, userId)
                    .eq(TeacherClubMember::getStatus, "active"));
        }
        return studentMemberMapper.selectOne(new LambdaQueryWrapper<StudentClubMember>()
                .eq(StudentClubMember::getClubId, clubId)
                .eq(StudentClubMember::getUserId, userId)
                .eq(StudentClubMember::getStatus, "active"));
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
        vo.setPresidentName(club.getPresidentName());
        vo.setMemberCount(club.getMembers());
        return vo;
    }
}
