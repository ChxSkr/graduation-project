package com.campus.life.dto;

import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * 管理端校园广场动态 VO
 *
 * <p>与面向学生/教师的 {@link PostVO} 差异：**不做匿名脱敏**。
 * 匿名动态对普通用户隐藏作者身份，但管理员必须能看到真实作者，
 * 否则无法对匿名内容做治理，因此此处额外下发作者账号（学号 / 工号）与真实姓名。
 *
 * <p>动态存于 student_post / teacher_post 两套表且主键各自自增会撞号，
 * 故 {@code userType} 必须由调用方指明。
 */
@Data
@NoArgsConstructor
public class AdminPostVO {

    private Long id;

    /** 作者主键（学生ID / 教师ID） */
    private Long userId;

    /** 作者身份：STUDENT / TEACHER */
    private String userType;

    /** 作者账号：学号 / 工号 */
    private String authorAccount;

    /** 作者真实姓名 */
    private String authorName;

    /** 作者头像（相对地址） */
    private String authorAvatar;

    /** 发布时是否匿名 */
    private Boolean anonymous = false;

    private String content;

    /** 图片URL列表（实体里是逗号分隔字符串，这里还原为数组） */
    private List<String> images = new ArrayList<>();

    private String topic;

    private Integer likeCount;

    private Integer commentCount;

    /** 状态：0-隐藏 1-正常 */
    private Integer status;

    private LocalDateTime createTime;

    /** 评论列表；仅详情接口填充，列表接口为 null */
    private List<AdminPostCommentVO> comments;
}
