package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.CourseRequest;
import com.campus.life.entity.Course;
import com.campus.life.entity.StudentCourse;
import com.campus.life.entity.TeacherCourse;
import com.campus.life.mapper.StudentCourseMapper;
import com.campus.life.mapper.TeacherCourseMapper;
import com.campus.life.service.CourseService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

/**
 * 课程服务实现
 * 按当前登录用户类型在 student_course / teacher_course 两套课表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class CourseServiceImpl implements CourseService {

    private final StudentCourseMapper studentCourseMapper;
    private final TeacherCourseMapper teacherCourseMapper;

    @Override
    public List<Course> listCurrentUserCourses() {
        Long userId = UserContext.getUserId();
        if (isTeacher()) {
            List<TeacherCourse> list = teacherCourseMapper.selectList(new LambdaQueryWrapper<TeacherCourse>()
                    .eq(TeacherCourse::getUserId, userId)
                    .orderByAsc(TeacherCourse::getDayOfWeek)
                    .orderByAsc(TeacherCourse::getStartSection));
            return new ArrayList<>(list);
        }
        List<StudentCourse> list = studentCourseMapper.selectList(new LambdaQueryWrapper<StudentCourse>()
                .eq(StudentCourse::getUserId, userId)
                .orderByAsc(StudentCourse::getDayOfWeek)
                .orderByAsc(StudentCourse::getStartSection));
        return new ArrayList<>(list);
    }

    @Override
    public List<Course> listCoursesByDay(Integer dayOfWeek, Integer week) {
        Long userId = UserContext.getUserId();
        if (isTeacher()) {
            List<TeacherCourse> list = teacherCourseMapper.selectList(new LambdaQueryWrapper<TeacherCourse>()
                    .eq(TeacherCourse::getUserId, userId)
                    .eq(TeacherCourse::getDayOfWeek, dayOfWeek)
                    .le(TeacherCourse::getWeekStart, week)
                    .ge(TeacherCourse::getWeekEnd, week)
                    .orderByAsc(TeacherCourse::getStartSection));
            return new ArrayList<>(list);
        }
        List<StudentCourse> list = studentCourseMapper.selectList(new LambdaQueryWrapper<StudentCourse>()
                .eq(StudentCourse::getUserId, userId)
                .eq(StudentCourse::getDayOfWeek, dayOfWeek)
                .le(StudentCourse::getWeekStart, week)
                .ge(StudentCourse::getWeekEnd, week)
                .orderByAsc(StudentCourse::getStartSection));
        return new ArrayList<>(list);
    }

    @Override
    public List<Course> listCoursesByWeek(Integer week) {
        Long userId = UserContext.getUserId();
        if (isTeacher()) {
            List<TeacherCourse> list = teacherCourseMapper.selectList(new LambdaQueryWrapper<TeacherCourse>()
                    .eq(TeacherCourse::getUserId, userId)
                    .le(TeacherCourse::getWeekStart, week)
                    .ge(TeacherCourse::getWeekEnd, week)
                    .orderByAsc(TeacherCourse::getDayOfWeek)
                    .orderByAsc(TeacherCourse::getStartSection));
            return new ArrayList<>(list);
        }
        List<StudentCourse> list = studentCourseMapper.selectList(new LambdaQueryWrapper<StudentCourse>()
                .eq(StudentCourse::getUserId, userId)
                .le(StudentCourse::getWeekStart, week)
                .ge(StudentCourse::getWeekEnd, week)
                .orderByAsc(StudentCourse::getDayOfWeek)
                .orderByAsc(StudentCourse::getStartSection));
        return new ArrayList<>(list);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Course addCourse(CourseRequest request) {
        validateSectionRange(request);
        Long userId = UserContext.getUserId();
        if (isTeacher()) {
            TeacherCourse course = new TeacherCourse();
            BeanUtils.copyProperties(request, course);
            course.setUserId(userId);
            teacherCourseMapper.insert(course);
            log.info("新增教师课程 | teacherId={} | courseId={} | name={}", userId, course.getId(), course.getName());
            return course;
        }
        StudentCourse course = new StudentCourse();
        BeanUtils.copyProperties(request, course);
        course.setUserId(userId);
        studentCourseMapper.insert(course);
        log.info("新增学生课程 | userId={} | courseId={} | name={}", userId, course.getId(), course.getName());
        return course;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public Course updateCourse(Long id, CourseRequest request) {
        Course course = getOwnedCourse(id);
        validateSectionRange(request);
        BeanUtils.copyProperties(request, course);
        updateCourseEntity(course);
        return course;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteCourse(Long id) {
        Course course = getOwnedCourse(id);
        if (course instanceof TeacherCourse) {
            teacherCourseMapper.deleteById(course.getId());
        } else {
            studentCourseMapper.deleteById(course.getId());
        }
        log.info("删除课程 | userId={} | courseId={}", UserContext.getUserId(), id);
    }

    @Override
    public Course getCourseDetail(Long id) {
        return getOwnedCourse(id);
    }

    /**
     * 校验节次范围
     */
    private void validateSectionRange(CourseRequest request) {
        if (request.getStartSection() > request.getEndSection()) {
            throw new BusinessException("开始节次不能大于结束节次");
        }
        if (request.getWeekStart() > request.getWeekEnd()) {
            throw new BusinessException("起始周不能大于结束周");
        }
    }

    /**
     * 获取当前用户拥有的课程
     */
    private Course getOwnedCourse(Long id) {
        Course course = isTeacher() ? teacherCourseMapper.selectById(id) : studentCourseMapper.selectById(id);
        if (course == null) {
            throw new BusinessException(ResultCode.COURSE_NOT_EXIST);
        }
        if (!course.getUserId().equals(UserContext.getUserId())) {
            throw new BusinessException(ResultCode.FORBIDDEN, "无权操作此课程");
        }
        return course;
    }

    private void updateCourseEntity(Course course) {
        if (course instanceof TeacherCourse) {
            teacherCourseMapper.updateById((TeacherCourse) course);
        } else {
            studentCourseMapper.updateById((StudentCourse) course);
        }
    }

    private boolean isTeacher() {
        return UserContext.getUserTypeEnum() == UserType.TEACHER;
    }
}
