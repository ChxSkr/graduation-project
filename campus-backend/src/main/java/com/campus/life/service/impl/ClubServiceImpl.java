package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.ClubCreateRequest;
import com.campus.life.dto.ClubVO;
import com.campus.life.entity.Club;
import com.campus.life.entity.ClubMember;
import com.campus.life.entity.SysUser;
import com.campus.life.mapper.ClubMapper;
import com.campus.life.mapper.ClubMemberMapper;
import com.campus.life.mapper.SysUserMapper;
import com.campus.life.service.ClubService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class ClubServiceImpl extends ServiceImpl<ClubMapper, Club> implements ClubService {

    private final ClubMemberMapper clubMemberMapper;
    private final SysUserMapper sysUserMapper;

    private static final int MAX_CLUB_MEMBERS = 500;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClubVO createClub(Long userId, ClubCreateRequest request) {
        SysUser user = sysUserMapper.selectById(userId);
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

        ClubMember member = new ClubMember();
        member.setClubId(club.getId());
        member.setUserId(userId);
        member.setUserName(user.getName());
        member.setRole("president");
        member.setJoinDate(LocalDate.now());
        member.setStatus("active");
        clubMemberMapper.insert(member);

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

        Long count = clubMemberMapper.selectCount(new LambdaQueryWrapper<ClubMember>()
                .eq(ClubMember::getClubId, clubId)
                .eq(ClubMember::getUserId, userId)
                .eq(ClubMember::getStatus, "active"));
        if (count > 0) {
            throw new BusinessException(ResultCode.CLUB_ALREADY_JOINED);
        }

        if (club.getMembers() >= MAX_CLUB_MEMBERS) {
            throw new BusinessException(ResultCode.CLUB_MEMBER_LIMIT);
        }

        SysUser user = sysUserMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }

        ClubMember member = new ClubMember();
        member.setClubId(clubId);
        member.setUserId(userId);
        member.setUserName(user.getName());
        member.setRole("member");
        member.setJoinDate(LocalDate.now());
        member.setStatus("active");
        clubMemberMapper.insert(member);

        club.setMembers(club.getMembers() + 1);
        updateById(club);

        log.info("加入社团成功 | userId={} | clubId={}", userId, clubId);
        return convertToVO(club);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void leaveClub(Long userId, Long clubId) {
        ClubMember member = clubMemberMapper.selectOne(new LambdaQueryWrapper<ClubMember>()
                .eq(ClubMember::getClubId, clubId)
                .eq(ClubMember::getUserId, userId)
                .eq(ClubMember::getStatus, "active"));
        if (member == null) {
            throw new BusinessException(ResultCode.CLUB_NOT_MEMBER);
        }

        member.setStatus("inactive");
        clubMemberMapper.updateById(member);

        Club club = getById(clubId);
        if (club != null) {
            club.setMembers(Math.max(0, club.getMembers() - 1));
            updateById(club);
        }

        log.info("退出社团 | userId={} | clubId={}", userId, clubId);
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