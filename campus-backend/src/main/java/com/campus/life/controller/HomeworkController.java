package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.HomeworkCreateRequest;
import com.campus.life.dto.HomeworkSubmitRequest;
import com.campus.life.dto.HomeworkVO;
import com.campus.life.entity.HomeworkSubmission;
import com.campus.life.service.HomeworkService;
import com.campus.life.utils.UserContext;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 作业控制器
 * 路径前缀：/homework
 */
@RestController
@RequestMapping("/homework")
@RequiredArgsConstructor
public class HomeworkController {

    private final HomeworkService homeworkService;

    /**
     * 创建作业（教师）
     * POST /api/homework
     */
    @PostMapping
    public Result<HomeworkVO> createHomework(@Valid @RequestBody HomeworkCreateRequest request) {
        Long teacherId = UserContext.getUserId();
        return Result.success(homeworkService.createHomework(teacherId, request), "创建成功");
    }

    /**
     * 查询课程作业列表
     * GET /api/homework/course/{courseId}
     */
    @GetMapping("/course/{courseId}")
    public Result<List<HomeworkVO>> getCourseHomeworks(@PathVariable Long courseId) {
        return Result.success(homeworkService.getCourseHomeworks(courseId));
    }

    /**
     * 提交作业
     * POST /api/homework/{id}/submit
     */
    @PostMapping("/{id}/submit")
    public Result<HomeworkSubmission> submitHomework(@PathVariable Long id,
                                                    @Valid @RequestBody HomeworkSubmitRequest request) {
        Long userId = UserContext.getUserId();
        request.setHomeworkId(id);
        return Result.success(homeworkService.submitHomework(userId, request), "提交成功");
    }

    /**
     * 查询我的提交记录
     * GET /api/homework/my/submissions
     */
    @GetMapping("/my/submissions")
    public Result<List<HomeworkSubmission>> getMySubmissions() {
        Long userId = UserContext.getUserId();
        return Result.success(homeworkService.getMySubmissions(userId));
    }
}