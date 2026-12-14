package com.campus.life.service;

import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.UserType;
import com.campus.life.dto.AdminPostVO;
import com.campus.life.dto.PostCommentRequest;
import com.campus.life.dto.PostCommentVO;
import com.campus.life.dto.PostCreateRequest;
import com.campus.life.dto.PostVO;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 校园广场动态服务
 *
 * <p>与失物招领一致，按当前登录用户身份在 student_post / teacher_post
 * 两套表之间派发：学生只能看到并操作学生动态，教师只能看到并操作教师动态。
 */
public interface PostService {

    /**
     * 分页查询动态列表
     *
     * @param topic   话题筛选；为空 / "全部" / "all" 表示不筛选
     * @param keyword 关键词，对动态内容与话题做模糊匹配；为空表示不筛选
     */
    Page<PostVO> list(Long current, Long size, String topic, String keyword);

    /** 当前登录用户发布的动态 */
    Page<PostVO> myList(Long current, Long size);

    /** 发布动态 */
    PostVO publish(PostCreateRequest request);

    /** 删除自己的动态（含评论与点赞级联清理） */
    void delete(Long id);

    /** 点赞 / 取消点赞（幂等切换），返回更新后的动态 */
    PostVO toggleLike(Long id);

    /** 动态的评论列表（按时间正序） */
    List<PostCommentVO> listComments(Long postId);

    /** 发表评论 */
    PostCommentVO addComment(Long postId, PostCommentRequest request);

    /**
     * 上传动态配图
     *
     * @return 可直接对外访问的相对地址，如 /uploads/post/ps_s1_20260925210101a1b2.jpg
     */
    String uploadImage(MultipartFile file);

    // MARK: - 管理端

    /**
     * 管理端：动态分页列表
     *
     * <p>与 {@link #list} 不同：不过滤 {@code status}（管理员需看到被隐藏的动态）、
     * 不按当前登录身份派发表，并**不做匿名脱敏**（下发真实作者账号与姓名）。
     *
     * @param keyword   关键词，匹配内容 / 话题；为空不筛选
     * @param anonymous 匿名筛选：1-只看匿名，0-只看实名，null-全部
     * @param type      动态归属表：STUDENT / TEACHER（两表主键会撞号，必须显式指定）
     */
    Page<AdminPostVO> adminList(Long current, Long size, String keyword, Integer anonymous, UserType type);

    /** 管理端：动态详情（含配图与评论，展示真实作者） */
    AdminPostVO adminDetail(Long id, UserType type);
}
