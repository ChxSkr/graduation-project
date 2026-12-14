package com.campus.life.dto;

import com.campus.life.entity.ClassInfo;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 班级信息 VO（对外响应）
 * 除班级基础信息外，附带学生人数与课表课程数（按需填充，未统计时为空）。
 */
@Data
public class ClassVO {

    private Long id;

    /** 班级名称，如 2021级软件工程1班 */
    private String className;

    /** 年级 */
    private String grade;

    /** 专业 */
    private String major;

    /** 所属学院 */
    private String college;

    /** 辅导员姓名（兼容历史数据） */
    private String counselor;

    /** 辅导员教师ID（teacher.id） */
    private Long counselorId;

    /** 备注 */
    private String remark;

    /** 班级学生人数（未统计时为 null） */
    private Integer studentCount;

    /** 班级课表课程数（教师视角，去重后的课程门数；未统计时为 null） */
    private Integer courseCount;

    private LocalDateTime createTime;

    public static ClassVO of(ClassInfo info) {
        if (info == null) {
            return null;
        }
        ClassVO vo = new ClassVO();
        vo.id = info.getId();
        vo.className = info.getClassName();
        vo.grade = info.getGrade();
        vo.major = info.getMajor();
        vo.college = info.getCollege();
        vo.counselor = info.getCounselor();
        vo.counselorId = info.getCounselorId();
        vo.remark = info.getRemark();
        vo.createTime = info.getCreateTime();
        return vo;
    }
}
