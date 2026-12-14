package com.campus.life.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.dto.ClassMemberVO;
import com.campus.life.dto.ClassSaveRequest;
import com.campus.life.dto.ClassVO;

import java.util.List;

/**
 * 班级服务
 *
 * 班级是独立实体（class_info）：
 * - 学生通过 student.class_id 归属班级，可查看本班信息与同班同学；
 * - 教师通过 teacher_course.class_id 关联所授班级，可查看所教班级及其学生名单；
 * - 管理员可维护班级、调整学生分班。
 *
 * 班级学生名单的可见范围与联系方式脱敏由本服务统一按当前登录身份裁定：
 * 学生仅可见本班且手机号/邮箱脱敏；教师仅可见所授班级（联系方式完整）；管理员不受限。
 */
public interface ClassService {

    // ---------------------------------------------------------------- 学生视角

    /**
     * 当前学生所在班级（含班级人数）；未分班时抛 CLASS_NOT_ASSIGNED
     */
    ClassVO getMyClass();

    /**
     * 当前学生的同班同学（含本人，手机号/邮箱脱敏）
     */
    List<ClassMemberVO> listMyClassmates();

    // ---------------------------------------------------------------- 教师视角

    /**
     * 当前教师所授班级列表（含班级人数与本人任教课程门数）
     */
    List<ClassVO> listMyTeachingClasses();

    /**
     * 指定班级的学生名单
     * 学生限本班（脱敏）、教师限所授班级、管理员不受限
     */
    List<ClassMemberVO> listClassStudents(Long classId);

    // ---------------------------------------------------------------- 管理端

    /**
     * 分页查询班级
     */
    IPage<ClassVO> pageClasses(long current, long size, String keyword, String grade, String major);

    /**
     * 全班班级列表（不分页，供下拉选择）
     */
    List<ClassVO> listAllClasses();

    /**
     * 班级详情
     */
    ClassVO getClassDetail(Long id);

    /**
     * 新增班级（班级名称全局唯一）
     */
    ClassVO createClass(ClassSaveRequest request);

    /**
     * 编辑班级
     */
    ClassVO updateClass(Long id, ClassSaveRequest request);

    /**
     * 删除班级（逻辑删除，班内仍有学生时拒绝）
     */
    void deleteClass(Long id);

    /**
     * 将一批学生纳入指定班级（已在其他班级的学生会被移动过来）
     *
     * @return 实际更新条数
     */
    int assignStudents(Long classId, List<Long> studentIds);

    /**
     * 将学生移出指定班级（class_id 置空）
     */
    void removeStudent(Long classId, Long studentId);

    /**
     * 可分班学生候选：与班级同「年级 + 专业」且当前未分班或已在本班的学生
     */
    List<ClassMemberVO> listAssignCandidates(Long classId, String keyword);
}
