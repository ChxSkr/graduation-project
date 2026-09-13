package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.ClubCreateRequest;
import com.campus.life.dto.ClubVO;
import com.campus.life.service.ClubService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 社团控制器
 * 路径前缀：/clubs
 * 提供社团的创建、查询、加入、退出等功能
 */
@RestController
@RequestMapping("/clubs")
@RequiredArgsConstructor
public class ClubController {

    private final ClubService clubService;

    /**
     * 创建社团
     * POST /api/clubs
     */
    @PostMapping
    public Result<ClubVO> createClub(@Valid @RequestBody ClubCreateRequest request) {
        Long userId = UserContext.getUserId();
        return Result.success(clubService.createClub(userId, request), "创建社团成功");
    }

    /**
     * 查询社团列表
     * GET /api/clubs
     */
    @GetMapping
    public Result<List<ClubVO>> getClubList() {
        return Result.success(clubService.getClubList());
    }

    /**
     * 加入社团
     * POST /api/clubs/{id}/join
     */
    @PostMapping("/{id}/join")
    public Result<ClubVO> joinClub(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        return Result.success(clubService.joinClub(userId, id), "加入社团成功");
    }

    /**
     * 退出社团
     * DELETE /api/clubs/{id}/leave
     */
    @DeleteMapping("/{id}/leave")
    public Result<Void> leaveClub(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        clubService.leaveClub(userId, id);
        return Result.success(null, "退出社团成功");
    }
}