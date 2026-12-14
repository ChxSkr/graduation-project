package com.campus.life.dto;

import com.campus.life.entity.Student;
import lombok.Data;

/**
 * 班级成员 VO（学生视角 / 教师视角的班级名单）
 *
 * 隐私约定：maskSensitive = true 时对手机号、邮箱做脱敏，
 * 用于「同班同学」列表；教师与管理员查看班级名单时返回完整联系方式。
 */
@Data
public class ClassMemberVO {

    /** 学生主键（student.id） */
    private Long id;

    /** 学号 */
    private String studentId;

    private String name;
    private String college;
    private String major;
    private String grade;
    private String avatar;

    /** 当前所属班级名称（分班候选场景用于提示学生将被从哪里移出） */
    private String className;

    /** 手机号（脱敏时形如 138****8888） */
    private String phone;

    /** 邮箱（脱敏时形如 z***@example.com） */
    private String email;

    /** 是否为当前登录用户本人 */
    private Boolean isSelf;

    public static ClassMemberVO of(Student student, boolean maskSensitive) {
        if (student == null) {
            return null;
        }
        ClassMemberVO vo = new ClassMemberVO();
        vo.id = student.getId();
        vo.studentId = student.getStudentId();
        vo.name = student.getName();
        vo.college = student.getCollege();
        vo.major = student.getMajor();
        vo.grade = student.getGrade();
        vo.avatar = student.getAvatar();
        vo.phone = maskSensitive ? maskPhone(student.getPhone()) : student.getPhone();
        vo.email = maskSensitive ? maskEmail(student.getEmail()) : student.getEmail();
        vo.isSelf = false;
        return vo;
    }

    /** 手机号脱敏：保留前 3 位与后 4 位 */
    private static String maskPhone(String phone) {
        if (phone == null || phone.length() < 7) {
            return phone;
        }
        return phone.substring(0, 3) + "****" + phone.substring(phone.length() - 4);
    }

    /** 邮箱脱敏：保留首字符与域名 */
    private static String maskEmail(String email) {
        if (email == null) {
            return null;
        }
        int at = email.indexOf('@');
        if (at <= 1) {
            return email;
        }
        return email.charAt(0) + "***" + email.substring(at);
    }
}
