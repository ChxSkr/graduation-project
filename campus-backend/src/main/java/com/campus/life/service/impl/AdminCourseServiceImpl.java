package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.dto.CourseImportItem;
import com.campus.life.dto.CourseImportRequest;
import com.campus.life.dto.CourseImportResultVO;
import com.campus.life.entity.ClassInfo;
import com.campus.life.entity.Course;
import com.campus.life.entity.StudentCourse;
import com.campus.life.entity.TeacherCourse;
import com.campus.life.mapper.ClassInfoMapper;
import com.campus.life.mapper.StudentCourseMapper;
import com.campus.life.mapper.TeacherCourseMapper;
import com.campus.life.service.AdminCourseService;
import com.campus.life.service.IdentityService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * 管理员课表服务实现
 * 课表由管理员按班级统一导入：为学生生成学生课表，并按授课教师姓名生成教师课表。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class AdminCourseServiceImpl implements AdminCourseService {

    private static final String DEFAULT_COLOR = "#1890FF";

    private final StudentCourseMapper studentCourseMapper;
    private final TeacherCourseMapper teacherCourseMapper;
    private final ClassInfoMapper classInfoMapper;
    private final IdentityService identityService;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public CourseImportResultVO importCourses(CourseImportRequest request) {
        String grade = request.getGrade().trim();
        String major = request.getMajor().trim();
        List<CourseImportItem> courses = request.getCourses();
        String className = StringUtils.hasText(request.getClassName())
                ? request.getClassName().trim() : grade + major;
        boolean overwrite = request.getOverwrite() == null || request.getOverwrite();

        CourseImportResultVO result = new CourseImportResultVO();
        result.setCourseCount(courses.size());

        List<IdentityUser> students = identityService.listStudentsByClass(grade, major);
        result.setStudentCount(students.size());
        if (students.isEmpty()) {
            result.getMessages().add("未找到「" + grade + major + "」的学生，本次仅生成教师课表");
        }

        // 解析目标班级（若管理员已建立对应班级，则写入教师课表的 class_id，与班级模块建立权威关联）
        ClassInfo targetClass = classInfoMapper.selectOne(new LambdaQueryWrapper<ClassInfo>()
                .eq(ClassInfo::getGrade, grade)
                .eq(ClassInfo::getMajor, major)
                .orderByAsc(ClassInfo::getId)
                .last("LIMIT 1"));
        if (targetClass == null) {
            result.getMessages().add("未找到「" + grade + major + "」对应的班级，教师课表仅记录班级名称");
        }

        // 解析课程中出现的授课教师（按姓名精确匹配）
        Map<String, IdentityUser> teacherMap = new LinkedHashMap<>();
        Map<String, List<CourseImportItem>> teacherCourses = new LinkedHashMap<>();
        for (CourseImportItem item : courses) {
            validateItem(item);
            if (!StringUtils.hasText(item.getTeacher())) {
                continue;
            }
            String teacherName = item.getTeacher().trim();
            teacherCourses.computeIfAbsent(teacherName, k -> new ArrayList<>()).add(item);
            if (teacherMap.containsKey(teacherName)) {
                continue;
            }
            List<IdentityUser> matched = identityService.listTeachersByName(teacherName);
            if (matched.isEmpty()) {
                result.getMessages().add("教师「" + teacherName + "」不存在，未生成其教师课表");
                continue;
            }
            if (matched.size() > 1) {
                result.getMessages().add("教师「" + teacherName + "」存在重名，已按工号 "
                        + matched.get(0).getAccount() + " 处理");
            }
            teacherMap.put(teacherName, matched.get(0));
        }
        result.setTeacherCount(teacherMap.size());

        // 覆盖模式：先清理目标班级原有课表（教师课表仅清理本班级）
        if (overwrite) {
            if (!students.isEmpty()) {
                List<Long> studentIds = students.stream().map(IdentityUser::getId).collect(Collectors.toList());
                int removed = studentCourseMapper.delete(new LambdaQueryWrapper<StudentCourse>()
                        .in(StudentCourse::getUserId, studentIds));
                log.info("导入课表覆盖学生课表 | class={} | removedRows={}", className, removed);
            }
            if (!teacherMap.isEmpty()) {
                List<Long> teacherIds = teacherMap.values().stream()
                        .map(IdentityUser::getId).collect(Collectors.toList());
                int removed = teacherCourseMapper.delete(new LambdaQueryWrapper<TeacherCourse>()
                        .in(TeacherCourse::getUserId, teacherIds)
                        .eq(TeacherCourse::getClassName, className));
                log.info("导入课表覆盖教师课表 | class={} | removedRows={}", className, removed);
            }
        }

        // 先生成教师课表，记录课程项对应的 teacher_course.id，供学生课表建立精确引用
        Map<Integer, Long> courseRefIds = new LinkedHashMap<>();
        int teacherCourseCount = 0;
        for (int i = 0; i < courses.size(); i++) {
            CourseImportItem item = courses.get(i);
            String teacherName = item.getTeacher() == null ? null : item.getTeacher().trim();
            IdentityUser teacher = teacherName == null ? null : teacherMap.get(teacherName);
            if (teacher == null) {
                continue;
            }
            TeacherCourse entity = new TeacherCourse();
            applyCommon(item, entity);
            entity.setUserId(teacher.getId());
            entity.setClassName(className);
            entity.setClassId(targetClass == null ? null : targetClass.getId());
            teacherCourseMapper.insert(entity);
            courseRefIds.put(i, entity.getId());
            teacherCourseCount++;
        }
        result.setTeacherCourseCount(teacherCourseCount);

        // 生成学生课表，并写入 course_ref_id（请假时据此精确同步授课教师）
        int studentCourseCount = 0;
        for (IdentityUser student : students) {
            for (int i = 0; i < courses.size(); i++) {
                CourseImportItem item = courses.get(i);
                StudentCourse entity = new StudentCourse();
                applyCommon(item, entity);
                entity.setUserId(student.getId());
                entity.setTeacher(item.getTeacher() == null ? null : item.getTeacher().trim());
                entity.setCredit(item.getCredit() == null ? BigDecimal.ZERO : item.getCredit());
                entity.setCourseRefId(courseRefIds.get(i));
                studentCourseMapper.insert(entity);
                studentCourseCount++;
            }
        }
        result.setStudentCourseCount(studentCourseCount);

        log.info("导入课表完成 | class={} | students={} | studentCourseRows={} | teacherCourseRows={}",
                className, students.size(), studentCourseCount, teacherCourseCount);
        return result;
    }

    @Override
    public List<Course> listClassCourses(String grade, String major) {
        List<IdentityUser> students = identityService.listStudentsByClass(grade, major);
        if (students.isEmpty()) {
            return new ArrayList<>();
        }
        List<Long> studentIds = students.stream().map(IdentityUser::getId).collect(Collectors.toList());
        List<StudentCourse> rows = studentCourseMapper.selectList(new LambdaQueryWrapper<StudentCourse>()
                .in(StudentCourse::getUserId, studentIds)
                .orderByAsc(StudentCourse::getDayOfWeek)
                .orderByAsc(StudentCourse::getStartSection));

        // 同班级学生课表内容一致，按课程维度去重展示
        Map<String, Course> distinct = new LinkedHashMap<>();
        for (StudentCourse row : rows) {
            String key = String.join("|",
                    nullSafe(row.getName()), nullSafe(row.getTeacher()), nullSafe(row.getClassroom()),
                    String.valueOf(row.getDayOfWeek()), String.valueOf(row.getStartSection()),
                    String.valueOf(row.getEndSection()), String.valueOf(row.getWeekStart()),
                    String.valueOf(row.getWeekEnd()));
            distinct.putIfAbsent(key, row);
        }
        return new ArrayList<>(distinct.values());
    }

    private void applyCommon(CourseImportItem item, Course entity) {
        entity.setName(item.getName().trim());
        entity.setClassroom(item.getClassroom() == null ? null : item.getClassroom().trim());
        entity.setDayOfWeek(item.getDayOfWeek());
        entity.setStartSection(item.getStartSection());
        entity.setEndSection(item.getEndSection());
        entity.setWeekStart(item.getWeekStart());
        entity.setWeekEnd(item.getWeekEnd());
        entity.setColor(StringUtils.hasText(item.getColor()) ? item.getColor().trim() : DEFAULT_COLOR);
        entity.setRemark(item.getRemark());
    }

    private void validateItem(CourseImportItem item) {
        if (item.getStartSection() > item.getEndSection()) {
            throw new BusinessException("课程「" + item.getName() + "」开始节次不能大于结束节次");
        }
        if (item.getWeekStart() > item.getWeekEnd()) {
            throw new BusinessException("课程「" + item.getName() + "」起始周不能大于结束周");
        }
    }

    private String nullSafe(String value) {
        return value == null ? "" : value;
    }
}
