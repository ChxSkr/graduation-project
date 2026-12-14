package com.campus.life.controller;

import com.campus.life.common.PageResult;
import com.campus.life.common.Result;
import com.campus.life.dto.PostCommentRequest;
import com.campus.life.dto.PostCommentVO;
import com.campus.life.dto.PostCreateRequest;
import com.campus.life.dto.PostVO;
import com.campus.life.service.PostService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 校园广场动态 Controller
 * 路径前缀：/post
 *
 * <p>全部接口均需登录（不在 JwtInterceptor 白名单内）：动态按当前登录用户身份
 * 在学生 / 教师两套动态表之间派发，因此必须携带 Token 才能确定查询范围。
 */
@RestController
@RequestMapping("/post")
@RequiredArgsConstructor
public class PostController {

    private final PostService postService;

    /**
     * 动态列表（分页 + 话题筛选 + 关键词搜索）
     * GET /api/post/list?current=1&size=10&topic=全部&keyword=食堂
     */
    @GetMapping("/list")
    public Result<PageResult<PostVO>> list(@RequestParam(required = false, defaultValue = "1") Long current,
                                          @RequestParam(required = false, defaultValue = "10") Long size,
                                          @RequestParam(required = false) String topic,
                                          @RequestParam(required = false) String keyword) {
        return Result.success(PageResult.of(postService.list(current, size, topic, keyword)));
    }

    /**
     * 我的动态
     * GET /api/post/my?current=1&size=10
     */
    @GetMapping("/my")
    public Result<PageResult<PostVO>> my(@RequestParam(required = false, defaultValue = "1") Long current,
                                        @RequestParam(required = false, defaultValue = "10") Long size) {
        return Result.success(PageResult.of(postService.myList(current, size)));
    }

    /**
     * 发布动态
     * POST /api/post/publish
     */
    @PostMapping("/publish")
    public Result<PostVO> publish(@Valid @RequestBody PostCreateRequest request) {
        return Result.success(postService.publish(request), "发布成功");
    }

    /**
     * 上传动态配图
     * POST /api/post/image  （Content-Type: multipart/form-data，文件字段名 file）
     *
     * 返回相对地址，前端把地址放进 PostCreateRequest.images 再调用发布接口。
     */
    @PostMapping("/image")
    public Result<String> uploadImage(@RequestParam(value = "file", required = false) MultipartFile file) {
        return Result.success(postService.uploadImage(file), "上传成功");
    }

    /**
     * 删除自己的动态
     * DELETE /api/post/{id}
     */
    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        postService.delete(id);
        return Result.success(null, "删除成功");
    }

    /**
     * 点赞 / 取消点赞
     * POST /api/post/{id}/like
     */
    @PostMapping("/{id}/like")
    public Result<PostVO> toggleLike(@PathVariable Long id) {
        return Result.success(postService.toggleLike(id), "操作成功");
    }

    /**
     * 评论列表
     * GET /api/post/{id}/comments
     */
    @GetMapping("/{id}/comments")
    public Result<List<PostCommentVO>> listComments(@PathVariable Long id) {
        return Result.success(postService.listComments(id));
    }

    /**
     * 发表评论
     * POST /api/post/{id}/comments
     */
    @PostMapping("/{id}/comments")
    public Result<PostCommentVO> addComment(@PathVariable Long id,
                                            @Valid @RequestBody PostCommentRequest request) {
        return Result.success(postService.addComment(id, request), "评论成功");
    }
}
