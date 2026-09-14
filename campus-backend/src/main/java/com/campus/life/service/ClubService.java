package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.ClubCreateRequest;
import com.campus.life.dto.ClubVO;
import com.campus.life.entity.Club;

import java.util.List;

public interface ClubService extends IService<Club> {

    ClubVO createClub(Long userId, ClubCreateRequest request);

    List<ClubVO> getClubList();

    ClubVO joinClub(Long userId, Long clubId);

    void leaveClub(Long userId, Long clubId);
}