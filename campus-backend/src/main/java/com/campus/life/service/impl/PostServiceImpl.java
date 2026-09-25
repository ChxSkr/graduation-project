package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.AdminPostCommentVO;
import com.campus.life.dto.AdminPostVO;
import com.campus.life.dto.PostCommentRequest;
import com.campus.life.dto.PostCommentVO;
import com.campus.life.dto.PostCreateRequest;
import com.campus.life.dto.PostVO;
import com.campus.life.entity.Post;
import com.campus.life.entity.PostComment;
import com.campus.life.entity.PostLike;
import com.campus.life.entity.Student;
import com.campus.life.entity.StudentPost;
import com.campus.life.entity.StudentPostComment;
import com.campus.life.entity.StudentPostLike;
import com.campus.life.entity.Teacher;
import com.campus.life.entity.TeacherPost;
import com.campus.life.entity.TeacherPostComment;
import com.campus.life.entity.TeacherPostLike;
import com.campus.life.mapper.StudentMapper;
import com.campus.life.mapper.StudentPostCommentMapper;
import com.campus.life.mapper.StudentPostLikeMapper;
import com.campus.life.mapper.StudentPostMapper;
import com.campus.life.mapper.TeacherMapper;
import com.campus.life.mapper.TeacherPostCommentMapper;
import com.campus.life.mapper.TeacherPostLikeMapper;
import com.campus.life.mapper.TeacherPostMapper;
import com.campus.life.service.FileStorageService;
import com.campus.life.service.PostService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 校园广场动态服务实现
 *
 * <p>按当前登录用户类型在 student_* / teacher_* 两套表之间派发；
 * 列表接口批量补全「作者昵称/头像」与「当前用户点赞状态」，避免 N+1 查询。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PostServiceImpl implements PostService {

    /** 动态状态：1-正常 */
    private static final int STATUS_NORMAL = 1;

    /** 匿名标记：1-匿名 */
    private static final Integer ANONYMOUS_YES = 1;

    /** 匿名动态对普通用户展示的统一昵称（真实姓名只在管理端可见） */
    private static final String ANONYMOUS_NICKNAME = "匿名用户";

    /** 前端「全部」话题的两种写法 */
    private static final String TOPIC_ALL = "全部";
    private static final String TOPIC_ALL_EN = "all";

    private final StudentPostMapper studentPostMapper;
    private final TeacherPostMapper teacherPostMapper;
    private final StudentPostCommentMapper studentCommentMapper;
    private final TeacherPostCommentMapper teacherCommentMapper;
    private final StudentPostLikeMapper studentLikeMapper;
    private final TeacherPostLikeMapper teacherLikeMapper;
    private final StudentMapper studentMapper;
    private final TeacherMapper teacherMapper;
    private final FileStorageService fileStorageService;

    // MARK: - 查询

    @Override
    public Page<PostVO> list(Long current, Long size, String topic, String keyword) {
        long cur = current == null || current < 1 ? 1L : current;
        long sz = size == null || size < 1 ? 10L : size;

        if (currentType() == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherPost> wrapper = new LambdaQueryWrapper<TeacherPost>()
                    .eq(TeacherPost::getStatus, STATUS_NORMAL);
            applyTopicFilter(wrapper, topic, TeacherPost::getTopic);
            applyKeywordFilter(wrapper, keyword, TeacherPost::getContent, TeacherPost::getTopic);
            wrapper.orderByDesc(TeacherPost::getCreateTime);
            Page<TeacherPost> page = teacherPostMapper.selectPage(new Page<>(cur, sz), wrapper);
            return buildPage(page, page.getRecords(), UserType.TEACHER);
        }

        LambdaQueryWrapper<StudentPost> wrapper = new LambdaQueryWrapper<StudentPost>()
                .eq(StudentPost::getStatus, STATUS_NORMAL);
        applyTopicFilter(wrapper, topic, StudentPost::getTopic);
        applyKeywordFilter(wrapper, keyword, StudentPost::getContent, StudentPost::getTopic);
        wrapper.orderByDesc(StudentPost::getCreateTime);
        Page<StudentPost> page = studentPostMapper.selectPage(new Page<>(cur, sz), wrapper);
        return buildPage(page, page.getRecords(), UserType.STUDENT);
    }

    @Override
    public Page<PostVO> myList(Long current, Long size) {
        long cur = current == null || current < 1 ? 1L : current;
        long sz = size == null || size < 1 ? 10L : size;
        Long userId = requireLogin();

        if (currentType() == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherPost> wrapper = new LambdaQueryWrapper<TeacherPost>()
                    .eq(TeacherPost::getUserId, userId)
                    .eq(TeacherPost::getStatus, STATUS_NORMAL)
                    .orderByDesc(TeacherPost::getCreateTime);
            Page<TeacherPost> page = teacherPostMapper.selectPage(new Page<>(cur, sz), wrapper);
            return buildPage(page, page.getRecords(), UserType.TEACHER);
        }

        LambdaQueryWrapper<StudentPost> wrapper = new LambdaQueryWrapper<StudentPost>()
                .eq(StudentPost::getUserId, userId)
                .eq(StudentPost::getStatus, STATUS_NORMAL)
                .orderByDesc(StudentPost::getCreateTime);
        Page<StudentPost> page = studentPostMapper.selectPage(new Page<>(cur, sz), wrapper);
        return buildPage(page, page.getRecords(), UserType.STUDENT);
    }

    // MARK: - 发布 / 删除

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PostVO publish(PostCreateRequest request) {
        Long userId = requireLogin();
        String content = request.getContent() == null ? "" : request.getContent().trim();
        if (content.isEmpty()) {
            throw new BusinessException(ResultCode.POST_CONTENT_EMPTY);
        }

        UserType type = currentType();
        Post post = newPostRecord();
        post.setUserId(userId);
        post.setContent(content);

        String topic = request.getTopic() == null ? "" : request.getTopic().trim();
        post.setTopic(topic.isEmpty() ? null : topic);

        // 匿名发布：不传 / false 一律落 0（实名），避免 null 与 0 并存导致筛选条件漏行
        post.setAnonymous(Boolean.TRUE.equals(request.getAnonymous()) ? 1 : 0);

        if (!CollectionUtils.isEmpty(request.getImages())) {
            String images = request.getImages().stream()
                    .filter(StringUtils::hasText)
                    .map(String::trim)
                    .collect(Collectors.joining(","));
            post.setImages(images.isEmpty() ? null : images);
        }

        post.setLikeCount(0);
        post.setCommentCount(0);
        post.setStatus(STATUS_NORMAL);
        insertPost(post);

        log.info("发布校园动态 | userType={} | userId={} | postId={}", type, userId, post.getId());
        List<PostVO> vos = toPostVOList(Collections.singletonList(post), type);
        return vos.isEmpty() ? new PostVO() : vos.get(0);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        UserType type = currentType();
        Long userId = requireLogin();
        Post post = selectPostById(id, type);
        if (post == null) {
            throw new BusinessException(ResultCode.POST_NOT_EXIST);
        }
        if (!userId.equals(post.getUserId())) {
            throw new BusinessException(ResultCode.POST_NO_PERMISSION);
        }

        // 两张表都没有 deleted 列，删除即物理删除；评论与点赞一并清理，避免脏数据
        deletePostRow(id, type);
        deleteCommentsByPost(id, type);
        deleteLikesByPost(id, type);
        log.info("删除校园动态 | userType={} | userId={} | postId={}", type, userId, id);
    }

    // MARK: - 点赞

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PostVO toggleLike(Long id) {
        UserType type = currentType();
        Long userId = requireLogin();
        Post post = selectPostById(id, type);
        if (post == null) {
            throw new BusinessException(ResultCode.POST_NOT_EXIST);
        }

        int likeCount = post.getLikeCount() == null ? 0 : post.getLikeCount();
        PostLike existing = selectLike(id, userId, type);
        if (existing != null) {
            deleteLikeRow(existing, type);
            likeCount = Math.max(0, likeCount - 1);
        } else {
            insertLike(newLikeRecord(id, userId), type);
            likeCount = likeCount + 1;
        }

        post.setLikeCount(likeCount);
        updatePost(post);

        List<PostVO> vos = toPostVOList(Collections.singletonList(post), type);
        return vos.isEmpty() ? new PostVO() : vos.get(0);
    }

    // MARK: - 评论

    @Override
    public List<PostCommentVO> listComments(Long postId) {
        UserType type = currentType();
        Post post = selectPostById(postId, type);
        if (post == null) {
            throw new BusinessException(ResultCode.POST_NOT_EXIST);
        }
        Long userId = UserContext.getUserId();

        if (type == UserType.TEACHER) {
            List<TeacherPostComment> rows = teacherCommentMapper.selectList(
                    new LambdaQueryWrapper<TeacherPostComment>()
                            .eq(TeacherPostComment::getPostId, postId)
                            .orderByAsc(TeacherPostComment::getCreateTime));
            return toCommentVOList(rows, type, userId);
        }

        List<StudentPostComment> rows = studentCommentMapper.selectList(
                new LambdaQueryWrapper<StudentPostComment>()
                        .eq(StudentPostComment::getPostId, postId)
                        .orderByAsc(StudentPostComment::getCreateTime));
        return toCommentVOList(rows, type, userId);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public PostCommentVO addComment(Long postId, PostCommentRequest request) {
        UserType type = currentType();
        Long userId = requireLogin();
        Post post = selectPostById(postId, type);
        if (post == null) {
            throw new BusinessException(ResultCode.POST_NOT_EXIST);
        }

        PostComment comment = newCommentRecord();
        comment.setPostId(postId);
        comment.setUserId(userId);
        comment.setContent(request.getContent().trim());
        comment.setParentId(request.getParentId());
        insertComment(comment, type);

        int commentCount = post.getCommentCount() == null ? 0 : post.getCommentCount();
        post.setCommentCount(commentCount + 1);
        updatePost(post);

        List<PostCommentVO> vos = toCommentVOList(Collections.singletonList(comment), type, userId);
        return vos.isEmpty() ? new PostCommentVO() : vos.get(0);
    }

    // MARK: - 图片

    @Override
    public String uploadImage(MultipartFile file) {
        return fileStorageService.savePostImage(file, currentType(), UserContext.getUserId());
    }

    // MARK: - 列表组装

    private <T> void applyTopicFilter(LambdaQueryWrapper<T> wrapper,
                                     String topic,
                                     com.baomidou.mybatisplus.core.toolkit.support.SFunction<T, String> topicColumn) {
        if (!StringUtils.hasText(topic)) {
            return;
        }
        String value = topic.trim();
        if (TOPIC_ALL.equals(value) || TOPIC_ALL_EN.equalsIgnoreCase(value)) {
            return;
        }
        wrapper.eq(topicColumn, value);
    }

    /**
     * 关键词模糊匹配：命中「动态内容」或「话题」任一列即可。
     * 与 applyTopicFilter 一致，空关键词直接跳过，不影响原有查询结果。
     */
    private <T> void applyKeywordFilter(LambdaQueryWrapper<T> wrapper,
                                        String keyword,
                                        com.baomidou.mybatisplus.core.toolkit.support.SFunction<T, String> contentColumn,
                                        com.baomidou.mybatisplus.core.toolkit.support.SFunction<T, String> topicColumn) {
        if (!StringUtils.hasText(keyword)) {
            return;
        }
        String value = keyword.trim();
        if (value.isEmpty()) {
            return;
        }
        wrapper.and(w -> w.like(contentColumn, value).or().like(topicColumn, value));
    }

    private Page<PostVO> buildPage(Page<?> source, List<? extends Post> records, UserType type) {
        Page<PostVO> result = new Page<>(source.getCurrent(), source.getSize());
        result.setTotal(source.getTotal());
        result.setRecords(toPostVOList(records, type));
        return result;
    }

    private List<PostVO> toPostVOList(List<? extends Post> posts, UserType type) {
        List<PostVO> list = new ArrayList<>();
        if (CollectionUtils.isEmpty(posts)) {
            return list;
        }

        Long currentUserId = UserContext.getUserId();

        // 1. 批量取作者昵称 / 头像，避免逐条查询
        Set<Long> authorIds = new HashSet<>();
        List<Long> postIds = new ArrayList<>();
        for (Post post : posts) {
            if (post.getUserId() != null) {
                authorIds.add(post.getUserId());
            }
            postIds.add(post.getId());
        }
        Map<Long, String> nicknameMap = new HashMap<>();
        Map<Long, String> avatarMap = new HashMap<>();
        loadAuthorInfo(new ArrayList<>(authorIds), type, nicknameMap, avatarMap);

        // 2. 批量取当前用户的点赞集合
        Set<Long> likedPostIds = loadLikedPostIds(postIds, currentUserId, type);

        for (Post post : posts) {
            PostVO vo = new PostVO();
            boolean anonymous = ANONYMOUS_YES.equals(post.getAnonymous());
            boolean mine = currentUserId != null && currentUserId.equals(post.getUserId());

            vo.setId(post.getId());
            vo.setUserType(type.name());
            vo.setAnonymous(anonymous);
            vo.setMine(mine);
            // 匿名动态一律隐藏作者身份（对本人和他人一致，避免「本人视图泄露」这种边界）；
            // 本人仍能通过 mine=true 看到删除入口，从而识别并管理自己发的匿名帖。
            if (anonymous) {
                vo.setUserId(null);
                vo.setNickname(ANONYMOUS_NICKNAME);
                vo.setAvatar("");
            } else {
                vo.setUserId(post.getUserId());
                vo.setNickname(nicknameMap.getOrDefault(post.getUserId(), ""));
                vo.setAvatar(avatarMap.getOrDefault(post.getUserId(), ""));
            }
            vo.setContent(post.getContent());
            vo.setImages(splitImages(post.getImages()));
            vo.setVideoUrl(post.getVideoUrl());
            vo.setTopic(post.getTopic());
            vo.setLikeCount(post.getLikeCount() == null ? 0 : post.getLikeCount());
            vo.setCommentCount(post.getCommentCount() == null ? 0 : post.getCommentCount());
            vo.setLiked(likedPostIds.contains(post.getId()));
            vo.setCreateTime(post.getCreateTime());
            list.add(vo);
        }
        return list;
    }

    private List<PostCommentVO> toCommentVOList(List<? extends PostComment> comments,
                                                UserType type,
                                                Long currentUserId) {
        List<PostCommentVO> list = new ArrayList<>();
        if (CollectionUtils.isEmpty(comments)) {
            return list;
        }

        Set<Long> authorIds = new HashSet<>();
        for (PostComment comment : comments) {
            if (comment.getUserId() != null) {
                authorIds.add(comment.getUserId());
            }
        }
        Map<Long, String> nicknameMap = new HashMap<>();
        Map<Long, String> avatarMap = new HashMap<>();
        loadAuthorInfo(new ArrayList<>(authorIds), type, nicknameMap, avatarMap);

        for (PostComment comment : comments) {
            PostCommentVO vo = new PostCommentVO();
            vo.setId(comment.getId());
            vo.setPostId(comment.getPostId());
            vo.setUserId(comment.getUserId());
            vo.setUserType(type.name());
            vo.setNickname(nicknameMap.getOrDefault(comment.getUserId(), ""));
            vo.setAvatar(avatarMap.getOrDefault(comment.getUserId(), ""));
            vo.setContent(comment.getContent());
            vo.setParentId(comment.getParentId());
            vo.setMine(currentUserId != null && currentUserId.equals(comment.getUserId()));
            vo.setCreateTime(comment.getCreateTime());
            list.add(vo);
        }
        return list;
    }

    private void loadAuthorInfo(List<Long> authorIds,
                                UserType type,
                                Map<Long, String> nicknameMap,
                                Map<Long, String> avatarMap) {
        if (CollectionUtils.isEmpty(authorIds)) {
            return;
        }
        if (type == UserType.TEACHER) {
            List<Teacher> teachers = teacherMapper.selectBatchIds(authorIds);
            for (Teacher teacher : teachers) {
                nicknameMap.put(teacher.getId(), teacher.getName());
                avatarMap.put(teacher.getId(), teacher.getAvatar());
            }
        } else {
            List<Student> students = studentMapper.selectBatchIds(authorIds);
            for (Student student : students) {
                nicknameMap.put(student.getId(), student.getName());
                avatarMap.put(student.getId(), student.getAvatar());
            }
        }
    }

    private Set<Long> loadLikedPostIds(List<Long> postIds, Long userId, UserType type) {
        Set<Long> liked = new HashSet<>();
        if (userId == null || CollectionUtils.isEmpty(postIds)) {
            return liked;
        }
        if (type == UserType.TEACHER) {
            List<TeacherPostLike> rows = teacherLikeMapper.selectList(
                    new LambdaQueryWrapper<TeacherPostLike>()
                            .eq(TeacherPostLike::getUserId, userId)
                            .in(TeacherPostLike::getPostId, postIds));
            for (TeacherPostLike row : rows) {
                liked.add(row.getPostId());
            }
        } else {
            List<StudentPostLike> rows = studentLikeMapper.selectList(
                    new LambdaQueryWrapper<StudentPostLike>()
                            .eq(StudentPostLike::getUserId, userId)
                            .in(StudentPostLike::getPostId, postIds));
            for (StudentPostLike row : rows) {
                liked.add(row.getPostId());
            }
        }
        return liked;
    }

    private List<String> splitImages(String images) {
        List<String> result = new ArrayList<>();
        if (!StringUtils.hasText(images)) {
            return result;
        }
        String[] parts = images.split(",");
        for (String part : parts) {
            String value = part.trim();
            if (!value.isEmpty()) {
                result.add(value);
            }
        }
        return result;
    }

    // MARK: - 双表派发基础方法

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private Long requireLogin() {
        Long userId = UserContext.getUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED, "未登录");
        }
        return userId;
    }

    private Post newPostRecord() {
        return currentType() == UserType.TEACHER ? new TeacherPost() : new StudentPost();
    }

    private PostComment newCommentRecord() {
        return currentType() == UserType.TEACHER ? new TeacherPostComment() : new StudentPostComment();
    }

    private PostLike newLikeRecord(Long postId, Long userId) {
        PostLike like = currentType() == UserType.TEACHER ? new TeacherPostLike() : new StudentPostLike();
        like.setPostId(postId);
        like.setUserId(userId);
        return like;
    }

    private Post selectPostById(Long id, UserType type) {
        if (id == null) {
            return null;
        }
        return type == UserType.TEACHER ? teacherPostMapper.selectById(id) : studentPostMapper.selectById(id);
    }

    private void insertPost(Post post) {
        if (post instanceof TeacherPost) {
            teacherPostMapper.insert((TeacherPost) post);
        } else {
            studentPostMapper.insert((StudentPost) post);
        }
    }

    private void updatePost(Post post) {
        if (post instanceof TeacherPost) {
            teacherPostMapper.updateById((TeacherPost) post);
        } else {
            studentPostMapper.updateById((StudentPost) post);
        }
    }

    private void deletePostRow(Long id, UserType type) {
        if (type == UserType.TEACHER) {
            teacherPostMapper.deleteById(id);
        } else {
            studentPostMapper.deleteById(id);
        }
    }

    private void insertComment(PostComment comment, UserType type) {
        if (comment instanceof TeacherPostComment) {
            teacherCommentMapper.insert((TeacherPostComment) comment);
        } else {
            studentCommentMapper.insert((StudentPostComment) comment);
        }
    }

    private void deleteCommentsByPost(Long postId, UserType type) {
        if (type == UserType.TEACHER) {
            teacherCommentMapper.delete(new LambdaQueryWrapper<TeacherPostComment>()
                    .eq(TeacherPostComment::getPostId, postId));
        } else {
            studentCommentMapper.delete(new LambdaQueryWrapper<StudentPostComment>()
                    .eq(StudentPostComment::getPostId, postId));
        }
    }

    private PostLike selectLike(Long postId, Long userId, UserType type) {
        if (type == UserType.TEACHER) {
            List<TeacherPostLike> rows = teacherLikeMapper.selectList(new LambdaQueryWrapper<TeacherPostLike>()
                    .eq(TeacherPostLike::getPostId, postId)
                    .eq(TeacherPostLike::getUserId, userId));
            return rows.isEmpty() ? null : rows.get(0);
        }
        List<StudentPostLike> rows = studentLikeMapper.selectList(new LambdaQueryWrapper<StudentPostLike>()
                .eq(StudentPostLike::getPostId, postId)
                .eq(StudentPostLike::getUserId, userId));
        return rows.isEmpty() ? null : rows.get(0);
    }

    private void insertLike(PostLike like, UserType type) {
        if (like instanceof TeacherPostLike) {
            teacherLikeMapper.insert((TeacherPostLike) like);
        } else {
            studentLikeMapper.insert((StudentPostLike) like);
        }
    }

    private void deleteLikeRow(PostLike like, UserType type) {
        if (type == UserType.TEACHER) {
            teacherLikeMapper.deleteById(like.getId());
        } else {
            studentLikeMapper.deleteById(like.getId());
        }
    }

    private void deleteLikesByPost(Long postId, UserType type) {
        if (type == UserType.TEACHER) {
            teacherLikeMapper.delete(new LambdaQueryWrapper<TeacherPostLike>()
                    .eq(TeacherPostLike::getPostId, postId));
        } else {
            studentLikeMapper.delete(new LambdaQueryWrapper<StudentPostLike>()
                    .eq(StudentPostLike::getPostId, postId));
        }
    }

    // MARK: - 管理端（不做匿名脱敏，展示真实作者）

    @Override
    public Page<AdminPostVO> adminList(Long current, Long size, String keyword, Integer anonymous, UserType type) {
        long cur = current == null || current < 1 ? 1L : current;
        long sz = size == null || size < 1 ? 10L : size;
        UserType target = type == UserType.TEACHER ? UserType.TEACHER : UserType.STUDENT;

        if (target == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherPost> wrapper = new LambdaQueryWrapper<>();
            // 管理员要看全部动态，故不像前台那样过滤 status
            if (anonymous != null) {
                wrapper.eq(TeacherPost::getAnonymous, anonymous);
            }
            applyKeywordFilter(wrapper, keyword, TeacherPost::getContent, TeacherPost::getTopic);
            wrapper.orderByDesc(TeacherPost::getCreateTime);
            Page<TeacherPost> page = teacherPostMapper.selectPage(new Page<>(cur, sz), wrapper);
            return buildAdminPage(page, page.getRecords(), UserType.TEACHER);
        }

        LambdaQueryWrapper<StudentPost> wrapper = new LambdaQueryWrapper<>();
        if (anonymous != null) {
            wrapper.eq(StudentPost::getAnonymous, anonymous);
        }
        applyKeywordFilter(wrapper, keyword, StudentPost::getContent, StudentPost::getTopic);
        wrapper.orderByDesc(StudentPost::getCreateTime);
        Page<StudentPost> page = studentPostMapper.selectPage(new Page<>(cur, sz), wrapper);
        return buildAdminPage(page, page.getRecords(), UserType.STUDENT);
    }

    @Override
    public AdminPostVO adminDetail(Long id, UserType type) {
        UserType target = type == UserType.TEACHER ? UserType.TEACHER : UserType.STUDENT;
        Post post = selectPostById(id, target);
        if (post == null) {
            throw new BusinessException(ResultCode.POST_NOT_EXIST);
        }
        List<AdminPostVO> vos = toAdminVOList(Collections.singletonList(post), target);
        AdminPostVO vo = vos.isEmpty() ? new AdminPostVO() : vos.get(0);
        vo.setComments(selectAdminComments(id, target));
        return vo;
    }

    private Page<AdminPostVO> buildAdminPage(Page<?> source, List<? extends Post> records, UserType type) {
        Page<AdminPostVO> result = new Page<>(source.getCurrent(), source.getSize());
        result.setTotal(source.getTotal());
        result.setRecords(toAdminVOList(records, type));
        return result;
    }

    private List<AdminPostVO> toAdminVOList(List<? extends Post> posts, UserType type) {
        List<AdminPostVO> list = new ArrayList<>();
        if (CollectionUtils.isEmpty(posts)) {
            return list;
        }
        Set<Long> authorIds = new HashSet<>();
        for (Post post : posts) {
            if (post.getUserId() != null) {
                authorIds.add(post.getUserId());
            }
        }
        List<Long> ids = new ArrayList<>(authorIds);
        Map<Long, String> nicknameMap = new HashMap<>();
        Map<Long, String> avatarMap = new HashMap<>();
        loadAuthorInfo(ids, type, nicknameMap, avatarMap);
        Map<Long, String> accountMap = loadAuthorAccount(ids, type);

        for (Post post : posts) {
            AdminPostVO vo = new AdminPostVO();
            vo.setId(post.getId());
            vo.setUserId(post.getUserId());
            vo.setUserType(type.name());
            vo.setAuthorAccount(accountMap.getOrDefault(post.getUserId(), ""));
            vo.setAuthorName(nicknameMap.getOrDefault(post.getUserId(), ""));
            vo.setAuthorAvatar(avatarMap.getOrDefault(post.getUserId(), ""));
            vo.setAnonymous(ANONYMOUS_YES.equals(post.getAnonymous()));
            vo.setContent(post.getContent());
            vo.setImages(splitImages(post.getImages()));
            vo.setTopic(post.getTopic());
            vo.setLikeCount(post.getLikeCount() == null ? 0 : post.getLikeCount());
            vo.setCommentCount(post.getCommentCount() == null ? 0 : post.getCommentCount());
            vo.setStatus(post.getStatus());
            vo.setCreateTime(post.getCreateTime());
            list.add(vo);
        }
        return list;
    }

    /** 管理端评论列表（时间正序，含真实作者；仅供详情接口使用） */
    private List<AdminPostCommentVO> selectAdminComments(Long postId, UserType type) {
        List<? extends PostComment> rows;
        if (type == UserType.TEACHER) {
            rows = teacherCommentMapper.selectList(new LambdaQueryWrapper<TeacherPostComment>()
                    .eq(TeacherPostComment::getPostId, postId)
                    .orderByAsc(TeacherPostComment::getCreateTime));
        } else {
            rows = studentCommentMapper.selectList(new LambdaQueryWrapper<StudentPostComment>()
                    .eq(StudentPostComment::getPostId, postId)
                    .orderByAsc(StudentPostComment::getCreateTime));
        }
        return toAdminCommentList(rows, type);
    }

    private List<AdminPostCommentVO> toAdminCommentList(List<? extends PostComment> comments, UserType type) {
        List<AdminPostCommentVO> list = new ArrayList<>();
        if (CollectionUtils.isEmpty(comments)) {
            return list;
        }
        Set<Long> authorIds = new HashSet<>();
        for (PostComment comment : comments) {
            if (comment.getUserId() != null) {
                authorIds.add(comment.getUserId());
            }
        }
        List<Long> ids = new ArrayList<>(authorIds);
        Map<Long, String> nicknameMap = new HashMap<>();
        Map<Long, String> avatarMap = new HashMap<>();
        loadAuthorInfo(ids, type, nicknameMap, avatarMap);
        Map<Long, String> accountMap = loadAuthorAccount(ids, type);

        for (PostComment comment : comments) {
            AdminPostCommentVO vo = new AdminPostCommentVO();
            vo.setId(comment.getId());
            vo.setUserId(comment.getUserId());
            vo.setUserType(type.name());
            vo.setAuthorAccount(accountMap.getOrDefault(comment.getUserId(), ""));
            vo.setAuthorName(nicknameMap.getOrDefault(comment.getUserId(), ""));
            vo.setAuthorAvatar(avatarMap.getOrDefault(comment.getUserId(), ""));
            vo.setContent(comment.getContent());
            vo.setCreateTime(comment.getCreateTime());
            list.add(vo);
        }
        return list;
    }

    /** 批量取作者账号：学生取学号、教师取工号，供管理员定位到人 */
    private Map<Long, String> loadAuthorAccount(List<Long> authorIds, UserType type) {
        Map<Long, String> map = new HashMap<>();
        if (CollectionUtils.isEmpty(authorIds)) {
            return map;
        }
        if (type == UserType.TEACHER) {
            List<Teacher> teachers = teacherMapper.selectBatchIds(authorIds);
            for (Teacher teacher : teachers) {
                map.put(teacher.getId(), teacher.getEmployeeId());
            }
        } else {
            List<Student> students = studentMapper.selectBatchIds(authorIds);
            for (Student student : students) {
                map.put(student.getId(), student.getStudentId());
            }
        }
        return map;
    }
}
