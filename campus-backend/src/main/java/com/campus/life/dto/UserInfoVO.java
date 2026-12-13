package com.campus.life.dto;

import com.campus.life.common.IdentityUser;
import com.campus.life.common.UserType;
import lombok.Data;

/**
 * 用户信息 VO（对外响应，不含密码）
 */
@Data
public class UserInfoVO {

    private Long id;

    /** 学号（仅学生有值，兼容既有前端展示） */
    private String studentId;

    /** 登录账号：学生学号 / 教师工号 / 管理员账号 */
    private String account;

    private String name;
    private String college;
    private String major;
    private String grade;
    private String title;

    /** 是否辅导员：0-否 1-是（仅教师有效） */
    private Integer isCounselor;

    private String avatar;
    private String phone;
    private String email;

    /** 角色：STUDENT-学生 TEACHER-教师 ADMIN-管理员 */
    private String role;

    /** 用户类型（与 role 同值，语义化命名） */
    private String userType;

    /** 账号状态：0-禁用 1-正常（管理后台启禁用按钮依赖此字段） */
    private Integer status;

    /** 首次登录需修改密码：0-否 1-是 */
    private Integer mustChangePwd;

    /** 创建时间 */
    private java.time.LocalDateTime createTime;

    public static UserInfoVO of(IdentityUser user) {
        if (user == null) {
            return null;
        }
        UserInfoVO vo = new UserInfoVO();
        vo.id = user.getId();
        vo.studentId = user.getStudentId();
        vo.account = user.getAccount();
        vo.name = user.getName();
        vo.college = user.getCollege();
        vo.major = user.getMajor();
        vo.grade = user.getGrade();
        vo.title = user.getTitle();
        vo.isCounselor = user.getIsCounselor();
        vo.avatar = user.getAvatar();
        vo.phone = user.getPhone();
        vo.email = user.getEmail();
        String code = UserType.codeOf(user.getUserType());
        vo.role = code;
        vo.userType = code;
        vo.status = user.getStatus();
        vo.mustChangePwd = user.getMustChangePwd();
        vo.createTime = user.getCreateTime();
        return vo;
    }
}
