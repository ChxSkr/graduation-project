package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.ClubCreationApplyRequest;
import com.campus.life.dto.ClubCreationReviewRequest;
import com.campus.life.dto.ClubCreationVO;
import com.campus.life.dto.ClubDetailVO;
import com.campus.life.dto.ClubVO;
import com.campus.life.dto.MyClubBundleVO;
import com.campus.life.dto.TeacherOptionVO;
import com.campus.life.service.ClubCreationService;
import com.campus.life.service.ClubService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 社团控制器
 * 路径前缀：/clubs
 * 提供社团浏览、社团创建申请、加入申请与社长审批等功能。
 * 说明：社团成立必须经管理员审核，故不再提供「直接创建社团」接口。
 */
@RestController
@RequestMapping("/clubs")
@RequiredArgsConstructor
public class ClubController {

    private final ClubService clubService;
    private final ClubCreationService clubCreationService;

    /**
     * 社团列表（仅已成立社团）
     * GET /api/clubs?keyword=&category=
     */
    @GetMapping
    public Result<List<ClubVO>> getClubList(@RequestParam(required = false) String keyword,
                                            @RequestParam(required = false) String category) {
        return Result.success(clubService.getClubList(keyword, category));
    }

    /**
     * 社团详情（含当前用户的成员状态）
     * GET /api/clubs/{id}
     */
    @GetMapping("/{id}")
    public Result<ClubDetailVO> getClubDetail(@PathVariable Long id) {
        return Result.success(clubService.getClubDetail(UserContext.getUserId(), id));
    }

    /**
     * 搜索指导教师（创建社团时选择指导老师）
     * GET /api/clubs/teachers?keyword=张
     */
    @GetMapping("/teachers")
    public Result<List<TeacherOptionVO>> searchTeachers(@RequestParam(required = false) String keyword) {
        return Result.success(clubService.searchTeachers(keyword));
    }

    /**
     * 提交社团创建申请
     * POST /api/clubs/creation/apply
     */
    @PostMapping("/creation/apply")
    public Result<ClubCreationVO> applyCreation(@Valid @RequestBody ClubCreationApplyRequest request) {
        return Result.success(clubCreationService.apply(UserContext.getUserId(), request), "已提交，等待管理员审核");
    }

    /**
     * 我提交的社团创建申请
     * GET /api/clubs/creation/my
     */
    @GetMapping("/creation/my")
    public Result<List<ClubCreationVO>> myCreations() {
        return Result.success(clubCreationService.listMine(UserContext.getUserId()));
    }

    /**
     * 提交加入社团申请（待社长审核）
     * POST /api/clubs/{id}/join
     */
    @PostMapping("/{id}/join")
    public Result<Void> applyJoin(@PathVariable Long id) {
        clubService.applyJoin(UserContext.getUserId(), id);
        return Result.success(null, "加入申请已提交，请等待社长审核");
    }

    /**
     * 我的社团：我提交的创建申请 / 我提交的加入申请 / 我任社长的社团（含待审加入申请）
     * GET /api/clubs/my
     */
    @GetMapping("/my")
    public Result<MyClubBundleVO> myClubs() {
        return Result.success(clubService.getMyClubBundle(UserContext.getUserId()));
    }

    /**
     * 社长审批加入申请
     * PUT /api/clubs/{clubId}/join-request/{userId}/review
     */
    @PutMapping("/{clubId}/join-request/{userId}/review")
    public Result<Void> reviewJoinRequest(@PathVariable Long clubId,
                                          @PathVariable Long userId,
                                          @Valid @RequestBody ClubCreationReviewRequest request) {
        clubService.reviewJoinRequest(UserContext.getUserId(), clubId, userId,
                request.getApproved(), request.getRemark());
        return Result.success(null, request.getApproved() ? "已通过该加入申请" : "已驳回该加入申请");
    }

    /**
     * 退出社团
     * DELETE /api/clubs/{id}/leave
     */
    @DeleteMapping("/{id}/leave")
    public Result<Void> leaveClub(@PathVariable Long id) {
        clubService.leaveClub(UserContext.getUserId(), id);
        return Result.success(null, "退出社团成功");
    }
}
