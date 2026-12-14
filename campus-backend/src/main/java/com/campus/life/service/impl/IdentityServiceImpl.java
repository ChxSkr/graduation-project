package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.core.toolkit.support.SFunction;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.entity.Admin;
import com.campus.life.entity.Student;
import com.campus.life.entity.Teacher;
import com.campus.life.mapper.AdminMapper;
import com.campus.life.mapper.StudentMapper;
import com.campus.life.mapper.TeacherMapper;
import com.campus.life.service.IdentityService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 身份服务实现：按 UserType 在三张身份表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class IdentityServiceImpl implements IdentityService {

    private final StudentMapper studentMapper;
    private final TeacherMapper teacherMapper;
    private final AdminMapper adminMapper;

    @Override
    public IdentityUser findByAccount(String account, UserType typeHint) {
        if (!StringUtils.hasText(account)) {
            return null;
        }
        String key = account.trim();
        if (typeHint != null) {
            return findByAccountInType(key, typeHint);
        }
        IdentityUser user = findByAccountInType(key, UserType.STUDENT);
        if (user == null) {
            user = findByAccountInType(key, UserType.TEACHER);
        }
        if (user == null) {
            user = findByAccountInType(key, UserType.ADMIN);
        }
        return user;
    }

    private IdentityUser findByAccountInType(String account, UserType type) {
        switch (type) {
            case STUDENT:
                Student student = studentMapper.selectOne(new LambdaQueryWrapper<Student>()
                        .eq(Student::getStudentId, account).last("LIMIT 1"));
                return student == null ? null : toIdentity(student);
            case TEACHER:
                Teacher teacher = teacherMapper.selectOne(new LambdaQueryWrapper<Teacher>()
                        .eq(Teacher::getEmployeeId, account).last("LIMIT 1"));
                return teacher == null ? null : toIdentity(teacher);
            case ADMIN:
                Admin admin = adminMapper.selectOne(new LambdaQueryWrapper<Admin>()
                        .eq(Admin::getAccount, account).last("LIMIT 1"));
                return admin == null ? null : toIdentity(admin);
            default:
                return null;
        }
    }

    @Override
    public IdentityUser findById(Long id, UserType typeHint) {
        if (id == null) {
            return null;
        }
        if (typeHint != null) {
            return findByIdInType(id, typeHint);
        }
        IdentityUser user = findByIdInType(id, UserType.STUDENT);
        if (user == null) {
            user = findByIdInType(id, UserType.TEACHER);
        }
        if (user == null) {
            user = findByIdInType(id, UserType.ADMIN);
        }
        return user;
    }

    private IdentityUser findByIdInType(Long id, UserType type) {
        switch (type) {
            case STUDENT:
                Student student = studentMapper.selectById(id);
                return student == null ? null : toIdentity(student);
            case TEACHER:
                Teacher teacher = teacherMapper.selectById(id);
                return teacher == null ? null : toIdentity(teacher);
            case ADMIN:
                Admin admin = adminMapper.selectById(id);
                return admin == null ? null : toIdentity(admin);
            default:
                return null;
        }
    }

    @Override
    public IdentityUser getRequired(Long id, UserType typeHint) {
        IdentityUser user = findById(id, typeHint);
        if (user == null) {
            throw new BusinessException(ResultCode.USER_NOT_EXIST);
        }
        return user;
    }

    @Override
    public boolean existsAccount(String account, UserType type) {
        return findByAccountInType(account.trim(), type) != null;
    }

    @Override
    public IdentityUser createStudent(Student student) {
        studentMapper.insert(student);
        return toIdentity(student);
    }

    @Override
    public IdentityUser createTeacher(Teacher teacher) {
        teacherMapper.insert(teacher);
        return toIdentity(teacher);
    }

    @Override
    public void updateProfile(IdentityUser user) {
        if (user == null || user.getId() == null || user.getUserType() == null) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "缺少身份信息");
        }
        switch (user.getUserType()) {
            case STUDENT: {
                Student student = new Student();
                student.setId(user.getId());
                student.setName(user.getName());
                student.setCollege(user.getCollege());
                student.setMajor(user.getMajor());
                student.setGrade(user.getGrade());
                student.setAvatar(user.getAvatar());
                student.setPhone(user.getPhone());
                student.setEmail(user.getEmail());
                studentMapper.updateById(student);
                break;
            }
            case TEACHER: {
                Teacher teacher = new Teacher();
                teacher.setId(user.getId());
                teacher.setName(user.getName());
                teacher.setCollege(user.getCollege());
                teacher.setTitle(user.getTitle());
                teacher.setIsCounselor(user.getIsCounselor());
                teacher.setAvatar(user.getAvatar());
                teacher.setPhone(user.getPhone());
                teacher.setEmail(user.getEmail());
                teacherMapper.updateById(teacher);
                break;
            }
            case ADMIN: {
                Admin admin = new Admin();
                admin.setId(user.getId());
                admin.setName(user.getName());
                admin.setAvatar(user.getAvatar());
                admin.setPhone(user.getPhone());
                admin.setEmail(user.getEmail());
                adminMapper.updateById(admin);
                break;
            }
            default:
                break;
        }
    }

    @Override
    public void updatePassword(Long id, UserType type, String encodedPassword, boolean mustChangePwd) {
        switch (type) {
            case STUDENT: {
                Student student = new Student();
                student.setId(id);
                student.setPassword(encodedPassword);
                student.setMustChangePwd(mustChangePwd ? 1 : 0);
                studentMapper.updateById(student);
                break;
            }
            case TEACHER: {
                Teacher teacher = new Teacher();
                teacher.setId(id);
                teacher.setPassword(encodedPassword);
                teacher.setMustChangePwd(mustChangePwd ? 1 : 0);
                teacherMapper.updateById(teacher);
                break;
            }
            case ADMIN: {
                Admin admin = new Admin();
                admin.setId(id);
                admin.setPassword(encodedPassword);
                admin.setMustChangePwd(mustChangePwd ? 1 : 0);
                adminMapper.updateById(admin);
                break;
            }
            default:
                break;
        }
    }

    @Override
    public void updateStatus(Long id, UserType type, Integer status) {
        switch (type) {
            case STUDENT: {
                Student student = new Student();
                student.setId(id);
                student.setStatus(status);
                studentMapper.updateById(student);
                break;
            }
            case TEACHER: {
                Teacher teacher = new Teacher();
                teacher.setId(id);
                teacher.setStatus(status);
                teacherMapper.updateById(teacher);
                break;
            }
            case ADMIN: {
                Admin admin = new Admin();
                admin.setId(id);
                admin.setStatus(status);
                adminMapper.updateById(admin);
                break;
            }
            default:
                break;
        }
    }

    @Override
    public void updateStatusBatch(List<Long> ids, UserType type, Integer status) {
        if (ids == null || ids.isEmpty() || type == null) {
            return;
        }
        // 三张身份表主键各自自增会撞号，批量操作由调用方保证 ids 同属 type 指定的表
        for (Long id : ids) {
            updateStatus(id, type, status);
        }
    }

    @Override
    public void deleteUser(Long id, UserType type) {
        if (id == null || type == null) {
            return;
        }
        // BaseEntity.deleted 标注 @TableLogic，deleteById 实际执行逻辑删除
        switch (type) {
            case STUDENT:
                studentMapper.deleteById(id);
                break;
            case TEACHER:
                teacherMapper.deleteById(id);
                break;
            case ADMIN:
                adminMapper.deleteById(id);
                break;
            default:
                break;
        }
    }

    @Override
    public IPage<IdentityUser> pageUsers(long current, long size, String keyword, UserType typeFilter,
                                        Integer statusFilter, String collegeFilter, String majorFilter) {
        List<IdentityUser> all = collectUsers(keyword, typeFilter, statusFilter, collegeFilter, majorFilter);
        long total = all.size();
        int from = (int) Math.min(Math.max((current - 1) * size, 0), total);
        int to = (int) Math.min(from + size, total);
        List<IdentityUser> records = new ArrayList<>(all.subList(from, to));
        Page<IdentityUser> page = new Page<>(current, size, total);
        page.setRecords(records);
        return page;
    }

    @Override
    public List<IdentityUser> listUsers(String keyword, UserType typeFilter, Integer statusFilter,
                                        String collegeFilter, String majorFilter) {
        return collectUsers(keyword, typeFilter, statusFilter, collegeFilter, majorFilter);
    }

    /**
     * 跨三张身份表按条件收集用户，统一按主键倒序（新账号在前）
     * collegeFilter / majorFilter 仅作用于学生表（教师、管理员无专业维度）
     */
    private List<IdentityUser> collectUsers(String keyword, UserType typeFilter, Integer statusFilter,
                                           String collegeFilter, String majorFilter) {
        List<IdentityUser> all = new ArrayList<>();
        if (typeFilter == null || typeFilter == UserType.STUDENT) {
            LambdaQueryWrapper<Student> wrapper = keywordWrapper(new LambdaQueryWrapper<Student>(), keyword,
                    Student::getStudentId, Student::getName);
            if (statusFilter != null) {
                wrapper.eq(Student::getStatus, statusFilter);
            }
            if (StringUtils.hasText(collegeFilter)) {
                wrapper.eq(Student::getCollege, collegeFilter.trim());
            }
            if (StringUtils.hasText(majorFilter)) {
                wrapper.eq(Student::getMajor, majorFilter.trim());
            }
            for (Student student : studentMapper.selectList(wrapper)) {
                all.add(toIdentity(student));
            }
        }
        if (typeFilter == null || typeFilter == UserType.TEACHER) {
            LambdaQueryWrapper<Teacher> wrapper = keywordWrapper(new LambdaQueryWrapper<Teacher>(), keyword,
                    Teacher::getEmployeeId, Teacher::getName);
            if (statusFilter != null) {
                wrapper.eq(Teacher::getStatus, statusFilter);
            }
            for (Teacher teacher : teacherMapper.selectList(wrapper)) {
                all.add(toIdentity(teacher));
            }
        }
        if (typeFilter == null || typeFilter == UserType.ADMIN) {
            LambdaQueryWrapper<Admin> wrapper = keywordWrapper(new LambdaQueryWrapper<Admin>(), keyword,
                    Admin::getAccount, Admin::getName);
            if (statusFilter != null) {
                wrapper.eq(Admin::getStatus, statusFilter);
            }
            for (Admin admin : adminMapper.selectList(wrapper)) {
                all.add(toIdentity(admin));
            }
        }
        all.sort((a, b) -> Long.compare(b.getId(), a.getId()));
        return all;
    }

    private <T> LambdaQueryWrapper<T> keywordWrapper(LambdaQueryWrapper<T> wrapper, String keyword,
                                                     SFunction<T, ?> accountColumn,
                                                     SFunction<T, ?> nameColumn) {
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(accountColumn, keyword).or().like(nameColumn, keyword));
        }
        return wrapper;
    }

    @Override
    public List<IdentityUser> listStudentsByClass(String grade, String major) {
        LambdaQueryWrapper<Student> wrapper = new LambdaQueryWrapper<Student>()
                .eq(StringUtils.hasText(grade), Student::getGrade, grade)
                .eq(StringUtils.hasText(major), Student::getMajor, major)
                .orderByAsc(Student::getStudentId);
        return studentMapper.selectList(wrapper).stream()
                .map(this::toIdentity)
                .collect(Collectors.toList());
    }

    @Override
    public List<IdentityUser> listTeachersByName(String name) {
        if (!StringUtils.hasText(name)) {
            return new ArrayList<>();
        }
        return teacherMapper.selectList(new LambdaQueryWrapper<Teacher>()
                        .eq(Teacher::getName, name.trim()))
                .stream()
                .map(this::toIdentity)
                .collect(Collectors.toList());
    }

    @Override
    public List<IdentityUser> listTeachersByKeyword(String keyword) {
        LambdaQueryWrapper<Teacher> wrapper = new LambdaQueryWrapper<Teacher>()
                .eq(Teacher::getStatus, 1);
        if (StringUtils.hasText(keyword)) {
            String key = keyword.trim();
            wrapper.and(w -> w.like(Teacher::getName, key).or().like(Teacher::getEmployeeId, key));
        }
        wrapper.orderByAsc(Teacher::getEmployeeId).last("LIMIT 20");
        return teacherMapper.selectList(wrapper).stream()
                .map(this::toIdentity)
                .collect(Collectors.toList());
    }

    @Override
    public long count(UserType type) {
        if (type == null) {
            return count(UserType.STUDENT) + count(UserType.TEACHER) + count(UserType.ADMIN);
        }
        switch (type) {
            case STUDENT:
                return studentMapper.selectCount(null);
            case TEACHER:
                return teacherMapper.selectCount(null);
            case ADMIN:
                return adminMapper.selectCount(null);
            default:
                return 0L;
        }
    }

    @Override
    public long countMustChangePwd() {
        return studentMapper.selectCount(new LambdaQueryWrapper<Student>().eq(Student::getMustChangePwd, 1))
                + teacherMapper.selectCount(new LambdaQueryWrapper<Teacher>().eq(Teacher::getMustChangePwd, 1))
                + adminMapper.selectCount(new LambdaQueryWrapper<Admin>().eq(Admin::getMustChangePwd, 1));
    }

    @Override
    public long countDisabled() {
        return studentMapper.selectCount(new LambdaQueryWrapper<Student>().eq(Student::getStatus, 0))
                + teacherMapper.selectCount(new LambdaQueryWrapper<Teacher>().eq(Teacher::getStatus, 0))
                + adminMapper.selectCount(new LambdaQueryWrapper<Admin>().eq(Admin::getStatus, 0));
    }

    @Override
    public long countCreatedAfter(LocalDateTime time) {
        return studentMapper.selectCount(new LambdaQueryWrapper<Student>().ge(Student::getCreateTime, time))
                + teacherMapper.selectCount(new LambdaQueryWrapper<Teacher>().ge(Teacher::getCreateTime, time))
                + adminMapper.selectCount(new LambdaQueryWrapper<Admin>().ge(Admin::getCreateTime, time));
    }

    private IdentityUser toIdentity(Student student) {
        IdentityUser user = new IdentityUser();
        user.setId(student.getId());
        user.setUserType(UserType.STUDENT);
        user.setAccount(student.getStudentId());
        user.setStudentId(student.getStudentId());
        user.setName(student.getName());
        user.setCollege(student.getCollege());
        user.setMajor(student.getMajor());
        user.setGrade(student.getGrade());
        user.setAvatar(student.getAvatar());
        user.setPhone(student.getPhone());
        user.setEmail(student.getEmail());
        user.setStatus(student.getStatus());
        user.setMustChangePwd(student.getMustChangePwd());
        user.setCreateTime(student.getCreateTime());
        user.setPasswordHash(student.getPassword());
        return user;
    }

    private IdentityUser toIdentity(Teacher teacher) {
        IdentityUser user = new IdentityUser();
        user.setId(teacher.getId());
        user.setUserType(UserType.TEACHER);
        user.setAccount(teacher.getEmployeeId());
        user.setName(teacher.getName());
        user.setCollege(teacher.getCollege());
        user.setTitle(teacher.getTitle());
        user.setIsCounselor(teacher.getIsCounselor());
        user.setAvatar(teacher.getAvatar());
        user.setPhone(teacher.getPhone());
        user.setEmail(teacher.getEmail());
        user.setStatus(teacher.getStatus());
        user.setMustChangePwd(teacher.getMustChangePwd());
        user.setCreateTime(teacher.getCreateTime());
        user.setPasswordHash(teacher.getPassword());
        return user;
    }

    private IdentityUser toIdentity(Admin admin) {
        IdentityUser user = new IdentityUser();
        user.setId(admin.getId());
        user.setUserType(UserType.ADMIN);
        user.setAccount(admin.getAccount());
        user.setName(admin.getName());
        user.setAvatar(admin.getAvatar());
        user.setPhone(admin.getPhone());
        user.setEmail(admin.getEmail());
        user.setStatus(admin.getStatus());
        user.setMustChangePwd(admin.getMustChangePwd());
        user.setCreateTime(admin.getCreateTime());
        user.setPasswordHash(admin.getPassword());
        return user;
    }
}
