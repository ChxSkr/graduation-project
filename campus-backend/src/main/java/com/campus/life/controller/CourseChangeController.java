package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.CourseChangeApplyRequest;
import com.campus.life.dto.CourseChangeVO;
import com.campus.life.service.CourseChangeService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 调课申请 Controller（教师端）
 * 路径前缀：/course/change
 * 说明：课表由管理员统一导入，教师无权直接修改课表，只能提交「更改上课时间 / 上课地点」的申请。
 */
@RestController
@RequestMapping("/course/change")
@RequiredArgsConstructor
public class CourseChangeController {

    private final CourseChangeService courseChangeService;

    /**
     * 提交调课申请
     * POST /api/course/change/apply
     */
    @PostMapping("/apply")
    public Result<CourseChangeVO> apply(@Valid @RequestBody CourseChangeApplyRequest request) {
        CourseChangeVO vo = courseChangeService.apply(UserContext.getUserId(), request);
        return Result.success(vo, "申请已提交，待管理员审批");
    }

    /**
     * 我的调课申请
     * GET /api/course/change/my
     */
    @GetMapping("/my")
    public Result<List<CourseChangeVO>> my() {
        return Result.success(courseChangeService.listMine(UserContext.getUserId()));
    }
}
