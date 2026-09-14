package com.campus.life.dto;

import com.campus.life.entity.SysUser;
import lombok.Data;

/**
 * 用户信息 VO（对外响应，不含密码）
 */
@Data
public class UserInfoVO {

    private Long id;
    private String studentId;
    private String name;
    private String college;
    private String major;
    private String grade;
    private String avatar;
    private String phone;
    private String email;

    /** 角色：student-学生 admin-管理员 */
    private String role;

    /** 首次登录需修改密码：0-否 1-是 */
    private Integer mustChangePwd;

    /** 创建时间 */
    private java.time.LocalDateTime createTime;

    public static UserInfoVO of(SysUser user) {
        if (user == null) {
            return null;
        }
        UserInfoVO vo = new UserInfoVO();
        vo.id = user.getId();
        vo.studentId = user.getStudentId();
        vo.name = user.getName();
        vo.college = user.getCollege();
        vo.major = user.getMajor();
        vo.grade = user.getGrade();
        vo.avatar = user.getAvatar();
        vo.phone = user.getPhone();
        vo.email = user.getEmail();
        vo.role = user.getRole();
        vo.mustChangePwd = user.getMustChangePwd();
        vo.createTime = user.getCreateTime();
        return vo;
    }
}
