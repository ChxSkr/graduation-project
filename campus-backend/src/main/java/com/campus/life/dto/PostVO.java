package com.campus.life.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 校园广场动态响应 VO
 *
 * <p>相比实体额外补全了作者昵称/头像（跨 student / teacher 表查询）与
 * 当前用户的点赞状态，避免前端二次请求。
 */
@Data
@NoArgsConstructor
public class PostVO {

    private Long id;

    private Long userId;

    /** 作者身份：STUDENT / TEACHER */
    private String userType;

    /** 作者昵称 */
    private String nickname;

    /** 作者头像（相对地址，前端拼域名） */
    private String avatar;

    private String content;

    /** 图片URL列表（实体里是逗号分隔字符串，这里还原为数组） */
    private List<String> images = new ArrayList<>();

    private String videoUrl;

    private String topic;

    private Integer likeCount;

    private Integer commentCount;

    /** 当前登录用户是否已点赞 */
    private Boolean liked = false;

    /** 是否当前登录用户自己发布 */
    private Boolean mine = false;

    /**
     * 是否匿名发布。
     * 匿名时 userId 不下发、nickname 统一为「匿名用户」、avatar 为空字符串，
     * 对本人与他人都一致脱敏；本人仍可通过 {@code mine=true} 看到删除入口。
     */
    private Boolean anonymous = false;

    private LocalDateTime createTime;
}
