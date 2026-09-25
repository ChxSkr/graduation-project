package com.campus.life.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.UserType;
import com.campus.life.entity.Student;
import com.campus.life.entity.Teacher;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 身份服务
 * 统一封装 student / teacher / admin 三张身份表的读写，
 * 供认证、个人中心与管理后台复用。
 */
public interface IdentityService {

    /**
     * 按登录账号查找用户；typeHint 为空时按 学生 → 教师 → 管理员 顺序查找
     */
    IdentityUser findByAccount(String account, UserType typeHint);

    /**
     * 按主键查找用户；typeHint 为空时按 学生 → 教师 → 管理员 顺序查找
     */
    IdentityUser findById(Long id, UserType typeHint);

    /**
     * 按主键查找用户，找不到抛出业务异常
     */
    IdentityUser getRequired(Long id, UserType typeHint);

    /**
     * 判断指定类型的身份表中账号是否已存在
     */
    boolean existsAccount(String account, UserType type);

    /**
     * 创建学生账号
     */
    IdentityUser createStudent(Student student);

    /**
     * 创建教师账号
     */
    IdentityUser createTeacher(Teacher teacher);

    /**
     * 更新个人资料（仅写入非空字段）
     */
    void updateProfile(IdentityUser user);

    /**
     * 更新密码（可同时重置首次登录改密标记）
     */
    void updatePassword(Long id, UserType type, String encodedPassword, boolean mustChangePwd);

    /**
     * 更新账号状态
     */
    void updateStatus(Long id, UserType type, Integer status);

    /**
     * 按主键批量更新同一身份表内的账号状态
     */
    void updateStatusBatch(List<Long> ids, UserType type, Integer status);

    /**
     * 逻辑删除账号（deleted 置 1，保留数据可追溯）
     */
    void deleteUser(Long id, UserType type);

    /**
     * 分页查询用户（typeFilter 为空时跨三表合并分页）
     *
     * @param statusFilter  状态筛选：0-禁用 1-正常；为空表示不筛选
     * @param collegeFilter 学院筛选，仅对学生的 college 字段生效；为空表示不筛选
     * @param majorFilter   专业筛选，仅对学生的 major 字段生效；为空表示不筛选
     */
    IPage<IdentityUser> pageUsers(long current, long size, String keyword, UserType typeFilter, Integer statusFilter,
                                  String collegeFilter, String majorFilter);

    /**
     * 按条件查询用户全量列表（不分页，供导出使用）；筛选口径与 pageUsers 一致
     */
    List<IdentityUser> listUsers(String keyword, UserType typeFilter, Integer statusFilter,
                                 String collegeFilter, String majorFilter);

    /**
     * 按「年级 + 专业」列出学生（管理员导入课表时按班级定位目标学生）
     * grade / major 任一为空时该条件不参与筛选
     */
    List<IdentityUser> listStudentsByClass(String grade, String major);

    /**
     * 按姓名精确匹配教师（管理员导入课表时按授课教师姓名匹配教师身份）
     */
    List<IdentityUser> listTeachersByName(String name);

    /**
     * 按关键字模糊匹配教师（姓名/工号），最多返回 20 条
     * 供学生创建社团时搜索并选择指导教师
     */
    List<IdentityUser> listTeachersByKeyword(String keyword);

    /**
     * 指定类型身份表的用户数；type 为空时返回三表总数
     */
    long count(UserType type);

    /**
     * 待修改初始密码的用户数（三表合计）
     */
    long countMustChangePwd();

    /**
     * 已禁用账号数（三表合计）
     */
    long countDisabled();

    /**
     * 指定时间之后新增用户数（三表合计）
     */
    long countCreatedAfter(LocalDateTime time);
}
