package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.ClassMemberVO;
import com.campus.life.dto.ClassSaveRequest;
import com.campus.life.dto.ClassVO;
import com.campus.life.entity.ClassInfo;
import com.campus.life.entity.Student;
import com.campus.life.entity.TeacherCourse;
import com.campus.life.mapper.ClassInfoMapper;
import com.campus.life.mapper.StudentMapper;
import com.campus.life.mapper.TeacherCourseMapper;
import com.campus.life.service.ClassService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 班级服务实现
 *
 * 学生维度：student.class_id → class_info；
 * 教师维度：teacher_course.class_id → class_info（兼容历史数据以 class_name 文本匹配兜底）。
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ClassServiceImpl implements ClassService {

    private final ClassInfoMapper classInfoMapper;
    private final StudentMapper studentMapper;
    private final TeacherCourseMapper teacherCourseMapper;

    // ================================================================ 学生视角

    @Override
    public ClassVO getMyClass() {
        Student student = requireCurrentStudent();
        ClassInfo info = resolveStudentClass(student);
        return fillDetail(ClassVO.of(info));
    }

    @Override
    public List<ClassMemberVO> listMyClassmates() {
        Student student = requireCurrentStudent();
        ClassInfo info = resolveStudentClass(student);
        return buildMembers(info, true, student.getId());
    }

    // ================================================================ 教师视角

    @Override
    public List<ClassVO> listMyTeachingClasses() {
        Long teacherId = requireCurrentTeacher();
        List<TeacherCourse> rows = teacherCourseMapper.selectList(new LambdaQueryWrapper<TeacherCourse>()
                .eq(TeacherCourse::getUserId, teacherId));
        if (rows.isEmpty()) {
            return new ArrayList<>();
        }

        Map<Long, ClassInfo> byId = new HashMap<>();
        Map<String, ClassInfo> byName = new HashMap<>();
        for (ClassInfo info : listAllClassEntities()) {
            byId.put(info.getId(), info);
            byName.put(info.getClassName(), info);
        }
        Map<Long, ClassInfo> ordered = new LinkedHashMap<>();
        Map<Long, Set<String>> courseNames = new HashMap<>();
        for (TeacherCourse row : rows) {
            ClassInfo info = matchClass(row, byId, byName);
            if (info == null) {
                continue;
            }
            ordered.putIfAbsent(info.getId(), info);
            courseNames.computeIfAbsent(info.getId(), key -> new LinkedHashSet<>()).add(row.getName());
        }

        Map<Long, Integer> studentCounts = studentCountByClass(ordered.keySet());
        List<ClassVO> list = new ArrayList<>();
        for (ClassInfo info : ordered.values()) {
            ClassVO vo = ClassVO.of(info);
            vo.setStudentCount(studentCounts.getOrDefault(info.getId(), 0));
            Set<String> names = courseNames.get(info.getId());
            vo.setCourseCount(names == null ? 0 : names.size());
            list.add(vo);
        }
        return list;
    }

    @Override
    public List<ClassMemberVO> listClassStudents(Long classId) {
        ClassInfo info = requireClass(classId);
        Long selfId = UserContext.getUserId();
        UserType type = UserContext.getUserTypeEnum();

        if (type == UserType.STUDENT) {
            Student me = studentMapper.selectById(selfId);
            if (me == null || !classId.equals(me.getClassId())) {
                throw new BusinessException(ResultCode.CLASS_NOT_MINE);
            }
            return buildMembers(info, true, selfId);
        }
        if (type == UserType.TEACHER) {
            if (!teacherTeaches(selfId, info)) {
                throw new BusinessException(ResultCode.CLASS_NOT_TEACHING);
            }
            return buildMembers(info, false, selfId);
        }
        // 管理员不受限
        return buildMembers(info, false, selfId);
    }

    // ================================================================ 管理端

    @Override
    public IPage<ClassVO> pageClasses(long current, long size, String keyword, String grade, String major) {
        LambdaQueryWrapper<ClassInfo> wrapper = new LambdaQueryWrapper<>();
        if (StringUtils.hasText(keyword)) {
            String kw = keyword.trim();
            wrapper.and(w -> w.like(ClassInfo::getClassName, kw)
                    .or().like(ClassInfo::getMajor, kw)
                    .or().like(ClassInfo::getGrade, kw)
                    .or().like(ClassInfo::getCounselor, kw));
        }
        if (StringUtils.hasText(grade)) {
            wrapper.eq(ClassInfo::getGrade, grade.trim());
        }
        if (StringUtils.hasText(major)) {
            wrapper.eq(ClassInfo::getMajor, major.trim());
        }
        wrapper.orderByDesc(ClassInfo::getId);

        Page<ClassInfo> page = classInfoMapper.selectPage(new Page<>(current, size), wrapper);
        IPage<ClassVO> voPage = page.convert(ClassVO::of);
        List<ClassVO> records = voPage.getRecords();
        if (records.isEmpty()) {
            return voPage;
        }
        List<Long> ids = records.stream().map(ClassVO::getId).collect(Collectors.toList());
        Map<Long, Integer> studentCounts = studentCountByClass(ids);
        Map<Long, Integer> courseCounts = courseCountByClass(ids);
        for (ClassVO vo : records) {
            vo.setStudentCount(studentCounts.getOrDefault(vo.getId(), 0));
            vo.setCourseCount(courseCounts.getOrDefault(vo.getId(), 0));
        }
        return voPage;
    }

    @Override
    public List<ClassVO> listAllClasses() {
        List<ClassInfo> all = classInfoMapper.selectList(new LambdaQueryWrapper<ClassInfo>()
                .orderByDesc(ClassInfo::getGrade)
                .orderByAsc(ClassInfo::getMajor)
                .orderByAsc(ClassInfo::getClassName));
        List<ClassVO> list = new ArrayList<>();
        for (ClassInfo info : all) {
            list.add(ClassVO.of(info));
        }
        if (list.isEmpty()) {
            return list;
        }
        List<Long> ids = list.stream().map(ClassVO::getId).collect(Collectors.toList());
        Map<Long, Integer> studentCounts = studentCountByClass(ids);
        for (ClassVO vo : list) {
            vo.setStudentCount(studentCounts.getOrDefault(vo.getId(), 0));
        }
        return list;
    }

    @Override
    public ClassVO getClassDetail(Long id) {
        return fillDetail(ClassVO.of(requireClass(id)));
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClassVO createClass(ClassSaveRequest request) {
        String className = request.getClassName().trim();
        if (existsClassName(className, null)) {
            throw new BusinessException(ResultCode.CLASS_NAME_EXISTS);
        }
        ClassInfo info = new ClassInfo();
        applyRequest(request, className, info);
        classInfoMapper.insert(info);
        log.info("新增班级 | id={} | className={}", info.getId(), className);
        return getClassDetail(info.getId());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public ClassVO updateClass(Long id, ClassSaveRequest request) {
        ClassInfo exist = requireClass(id);
        String className = request.getClassName().trim();
        boolean renamed = !className.equals(exist.getClassName());
        if (renamed && existsClassName(className, id)) {
            throw new BusinessException(ResultCode.CLASS_NAME_EXISTS);
        }

        ClassInfo update = new ClassInfo();
        update.setId(id);
        applyRequest(request, className, update);
        classInfoMapper.updateById(update);

        // 教师课表的 class_name 是冗余文本，班级改名后同步刷新，避免文本兜底匹配失效
        if (renamed) {
            int rows = teacherCourseMapper.update(null, new LambdaUpdateWrapper<TeacherCourse>()
                    .eq(TeacherCourse::getClassId, id)
                    .set(TeacherCourse::getClassName, className));
            log.info("班级改名同步教师课表 | id={} | newClassName={} | rows={}", id, className, rows);
        }
        return getClassDetail(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteClass(Long id) {
        requireClass(id);
        long studentCount = countStudents(id);
        if (studentCount > 0) {
            throw new BusinessException(ResultCode.CLASS_HAS_STUDENT,
                    "该班级下仍有 " + studentCount + " 名学生，请先移出学生后再删除");
        }
        // 解除教师课表与该班级的关联，避免留下悬空外键
        teacherCourseMapper.update(null, new LambdaUpdateWrapper<TeacherCourse>()
                .eq(TeacherCourse::getClassId, id)
                .set(TeacherCourse::getClassId, null));
        classInfoMapper.deleteById(id);
        log.info("删除班级 | id={}", id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public int assignStudents(Long classId, List<Long> studentIds) {
        ClassInfo info = requireClass(classId);
        Set<Long> distinctIds = new LinkedHashSet<>(studentIds);
        List<Student> students = studentMapper.selectBatchIds(distinctIds);
        if (students.size() != distinctIds.size()) {
            throw new BusinessException(ResultCode.NOT_FOUND, "部分学生不存在，请刷新后重试");
        }

        List<String> mismatched = new ArrayList<>();
        for (Student student : students) {
            if (!Objects.equals(student.getGrade(), info.getGrade())
                    || !Objects.equals(student.getMajor(), info.getMajor())) {
                mismatched.add(student.getName() + "（" + nullSafe(student.getGrade())
                        + " / " + nullSafe(student.getMajor()) + "）");
            }
        }
        if (!mismatched.isEmpty()) {
            throw new BusinessException("以下学生的年级/专业与班级「" + info.getClassName()
                    + "」不一致，无法分班：" + String.join("、", mismatched));
        }

        int updated = 0;
        for (Student student : students) {
            if (classId.equals(student.getClassId())) {
                continue;
            }
            Student patch = new Student();
            patch.setId(student.getId());
            patch.setClassId(classId);
            updated += studentMapper.updateById(patch);
        }
        log.info("学生分班 | classId={} | className={} | updated={}", classId, info.getClassName(), updated);
        return updated;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void removeStudent(Long classId, Long studentId) {
        requireClass(classId);
        Student student = studentMapper.selectById(studentId);
        if (student == null || !classId.equals(student.getClassId())) {
            throw new BusinessException(ResultCode.NOT_FOUND, "该学生不属于此班级");
        }
        // class_id 置 null 需显式 set，updateById 会跳过 null 字段
        studentMapper.update(null, new LambdaUpdateWrapper<Student>()
                .eq(Student::getId, studentId)
                .eq(Student::getClassId, classId)
                .set(Student::getClassId, null));
        log.info("学生移出班级 | classId={} | studentId={}", classId, studentId);
    }

    @Override
    public List<ClassMemberVO> listAssignCandidates(Long classId, String keyword) {
        ClassInfo info = requireClass(classId);
        // 候选取「同年级同专业」且尚未在本班的学生（含已分到其他班的，便于管理员调班）
        LambdaQueryWrapper<Student> wrapper = new LambdaQueryWrapper<Student>()
                .eq(Student::getGrade, info.getGrade())
                .eq(Student::getMajor, info.getMajor())
                .and(w -> w.isNull(Student::getClassId).or().ne(Student::getClassId, classId));
        if (StringUtils.hasText(keyword)) {
            String kw = keyword.trim();
            wrapper.and(w -> w.like(Student::getName, kw).or().like(Student::getStudentId, kw));
        }
        wrapper.orderByAsc(Student::getStudentId);

        Map<Long, ClassInfo> byId = new HashMap<>();
        for (ClassInfo entity : listAllClassEntities()) {
            byId.put(entity.getId(), entity);
        }
        List<Student> students = studentMapper.selectList(wrapper);
        List<ClassMemberVO> list = new ArrayList<>();
        for (Student student : students) {
            ClassMemberVO vo = ClassMemberVO.of(student, false);
            vo.setIsSelf(false);
            ClassInfo current = student.getClassId() == null ? null : byId.get(student.getClassId());
            vo.setClassName(current == null ? null : current.getClassName());
            list.add(vo);
        }
        return list;
    }

    // ================================================================ 私有工具

    private void applyRequest(ClassSaveRequest request, String className, ClassInfo target) {
        target.setClassName(className);
        target.setGrade(request.getGrade().trim());
        target.setMajor(request.getMajor().trim());
        target.setCollege(trimToNull(request.getCollege()));
        target.setCounselor(trimToNull(request.getCounselor()));
        target.setCounselorId(request.getCounselorId());
        target.setRemark(trimToNull(request.getRemark()));
    }

    private ClassVO fillDetail(ClassVO vo) {
        if (vo == null) {
            return null;
        }
        vo.setStudentCount(Math.toIntExact(countStudents(vo.getId())));
        Map<Long, Integer> counts = courseCountByClass(List.of(vo.getId()));
        vo.setCourseCount(counts.getOrDefault(vo.getId(), 0));
        return vo;
    }

    private List<ClassMemberVO> buildMembers(ClassInfo info, boolean maskSensitive, Long selfId) {
        List<Student> students = studentMapper.selectList(new LambdaQueryWrapper<Student>()
                .eq(Student::getClassId, info.getId())
                .orderByAsc(Student::getStudentId));
        List<ClassMemberVO> list = new ArrayList<>();
        for (Student student : students) {
            ClassMemberVO vo = ClassMemberVO.of(student, maskSensitive);
            vo.setClassName(info.getClassName());
            vo.setIsSelf(selfId != null && selfId.equals(student.getId()));
            list.add(vo);
        }
        return list;
    }

    private Student requireCurrentStudent() {
        if (UserContext.getUserTypeEnum() != UserType.STUDENT) {
            throw new BusinessException(ResultCode.NOT_STUDENT);
        }
        Student student = studentMapper.selectById(UserContext.getUserId());
        if (student == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }
        return student;
    }

    private Long requireCurrentTeacher() {
        if (UserContext.getUserTypeEnum() != UserType.TEACHER) {
            throw new BusinessException(ResultCode.NOT_TEACHER);
        }
        Long teacherId = UserContext.getUserId();
        if (teacherId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED);
        }
        return teacherId;
    }

    private ClassInfo requireClass(Long id) {
        if (id == null) {
            throw new BusinessException(ResultCode.CLASS_NOT_EXIST);
        }
        ClassInfo info = classInfoMapper.selectById(id);
        if (info == null) {
            throw new BusinessException(ResultCode.CLASS_NOT_EXIST);
        }
        return info;
    }

    private ClassInfo resolveStudentClass(Student student) {
        ClassInfo info = student.getClassId() == null ? null : classInfoMapper.selectById(student.getClassId());
        if (info == null) {
            throw new BusinessException(ResultCode.CLASS_NOT_ASSIGNED);
        }
        return info;
    }

    private boolean existsClassName(String className, Long excludeId) {
        LambdaQueryWrapper<ClassInfo> wrapper = new LambdaQueryWrapper<ClassInfo>()
                .eq(ClassInfo::getClassName, className);
        if (excludeId != null) {
            wrapper.ne(ClassInfo::getId, excludeId);
        }
        return classInfoMapper.selectCount(wrapper) > 0;
    }

    private boolean teacherTeaches(Long teacherId, ClassInfo info) {
        long byId = teacherCourseMapper.selectCount(new LambdaQueryWrapper<TeacherCourse>()
                .eq(TeacherCourse::getUserId, teacherId)
                .eq(TeacherCourse::getClassId, info.getId()));
        if (byId > 0) {
            return true;
        }
        // 历史数据可能只有 class_name 文本
        long byName = teacherCourseMapper.selectCount(new LambdaQueryWrapper<TeacherCourse>()
                .eq(TeacherCourse::getUserId, teacherId)
                .eq(TeacherCourse::getClassName, info.getClassName()));
        return byName > 0;
    }

    private long countStudents(Long classId) {
        return studentMapper.selectCount(new LambdaQueryWrapper<Student>().eq(Student::getClassId, classId));
    }

    private Map<Long, Integer> studentCountByClass(Collection<Long> classIds) {
        Map<Long, Integer> result = new HashMap<>();
        if (classIds == null || classIds.isEmpty()) {
            return result;
        }
        List<Student> rows = studentMapper.selectList(new LambdaQueryWrapper<Student>()
                .select(Student::getId, Student::getClassId)
                .in(Student::getClassId, classIds));
        for (Student row : rows) {
            result.merge(row.getClassId(), 1, Integer::sum);
        }
        return result;
    }

    private Map<Long, Integer> courseCountByClass(Collection<Long> classIds) {
        Map<Long, Integer> result = new HashMap<>();
        if (classIds == null || classIds.isEmpty()) {
            return result;
        }
        List<TeacherCourse> rows = teacherCourseMapper.selectList(new LambdaQueryWrapper<TeacherCourse>()
                .select(TeacherCourse::getId, TeacherCourse::getClassId, TeacherCourse::getName)
                .in(TeacherCourse::getClassId, classIds));
        Map<Long, Set<String>> names = new HashMap<>();
        for (TeacherCourse row : rows) {
            names.computeIfAbsent(row.getClassId(), key -> new LinkedHashSet<>()).add(row.getName());
        }
        for (Map.Entry<Long, Set<String>> entry : names.entrySet()) {
            result.put(entry.getKey(), entry.getValue().size());
        }
        return result;
    }

    /** 全量班级（班级数量有限，一次性载入后在内存中建立 id / 名称索引） */
    private List<ClassInfo> listAllClassEntities() {
        return classInfoMapper.selectList(new LambdaQueryWrapper<>());
    }

    private ClassInfo matchClass(TeacherCourse row, Map<Long, ClassInfo> byId, Map<String, ClassInfo> byName) {
        if (row.getClassId() != null) {
            ClassInfo info = byId.get(row.getClassId());
            if (info != null) {
                return info;
            }
        }
        return StringUtils.hasText(row.getClassName()) ? byName.get(row.getClassName().trim()) : null;
    }

    private String trimToNull(String value) {
        if (!StringUtils.hasText(value)) {
            return null;
        }
        return value.trim();
    }

    private String nullSafe(String value) {
        return value == null ? "未填写" : value;
    }
}
