# 用户表完全隔离拆分 —— 后端与前端同步改造实施计划

> Status: APPROVED
> Source: 用户请求（承接《功能模块new.md》数据库拆分决策 + split_users_v3.sql）
> Mode: --deliberate（命中高风险信号：鉴权 / 数据迁移 / 不可逆删表）
> Iterations: 2 / 3
> Author: developer
> Last updated: 2026-09-20

## Requirements summary

`split_users_v3.sql` 已将 `sys_user` 拆为 `student` / `teacher` / `admin`，并把 27 张业务表按角色拆为 `student_*` / `teacher_*`。本计划负责把这一库结构变更在 **campus-backend（后端）**、**MyApplication（HarmonyOS App）**、**admin-web（管理后台）** 三端同步落地，使之编译通过、功能不回归，并交付一份可逐条执行的待办清单。

前置状态：`split_users_v3.sql` 已生成但**尚未执行**；所有后端实体当前仍指向旧表名（如 `@TableName("campus_card")`）。

## Acceptance criteria

- AC-1 后端 `mvn clean package -DskipTests` 成功，代码中不再存在对已删除表（`sys_user`/`campus_card`/`course`/`payment`/`message`/…）的引用。
- AC-2 学生账号 `2021001001/123456` 登录成功，Token 载荷含 `userType=STUDENT`；`GET /user/info`、`GET /card/info`、`GET /course/listByDay` 返回 200。
- AC-3 教师账号 `t001/123456` 登录成功，Token 载荷含 `userType=TEACHER`；其可用接口返回 200。
- AC-4 管理员 `admin/123456` 登录成功；`GET /admin/users/stats` 返回 student=2 / teacher=1 / admin=1（合计 4）。
- AC-5 三张身份表账号互不串（student 表无 `t001`，teacher 表无 `2021001001`）。
- AC-6 App `hvigor assembleHap` BUILD SUCCESSFUL；admin-web `vite build` 成功。
- AC-7 迁移后逐表行数与旧库一致（见「Verification steps」的行数基线）。

## RALPLAN-DR

### Principles

- P1 外科手术式：只改与拆分直接相关的文件，不顺带重构或"优化"邻近代码（遵循 baseline）。
- P2 最小代码：业务表代码用「共享抽象基类 + 双 `@TableName` 子类」复用逻辑，避免机械复制出两套 ~28 个 Service。
- P3 不假设：登录账号字段语义、`message.sender_type`、跨角色外键（`approver_id`/`teacher_id`）归属全部显式定义，不留隐式约定。
- P4 可验证：每个阶段给出可执行命令与二值判据，禁止"跑一下看看"。

### Decision drivers

- D1 **答辩可解释性**：毕业设计需结构清晰，避免"动态表名"这类黑盒（决定否决 Option C）。
- D2 **改动可控 / 回滚成本**：删表不可逆，须先备份、分阶段、可回退。
- D3 **维护成本**：学生/教师业务逻辑高度同构，复制成两套后每处改动都要改两遍。

### Viable options

**Option A：全量显式双套**
- 思路：对每个受影响实体建 `StudentXxx` + `TeacherXxx` 两套实体、Mapper、Service、Controller。
- 改动文件：`entity/` ×24、`mapper/` ×24、`service/impl/` ×~28、`controller/` 按角色分流。
- Pros：与 DB 表一一对应，逐文件简单直白，答辩"一眼看懂"。
- Cons：代码量约翻倍；同构逻辑双份，后续每处改动需同步两遍（违反 P2）。

**Option B：共享抽象基类 + 双 `@TableName` 子类 + 单一服务按 `userType` 派发**（favored）
- 思路：`abstract CampusCardBase`（字段）→ `StudentCampusCard extends CampusCardBase @TableName("student_campus_card")`、`TeacherCampusCard extends CampusCardBase @TableName("teacher_campus_card")`；各有独立 Mapper；Service 保留单份逻辑，注入两个 Mapper，按 `UserContext.getUserType()` 选表。
- 改动文件：`entity/`（14 基类 + 24 子类）、`mapper/` ×24、`service/impl/` 保留原 14 个（内部按类型派发）。
- Pros：逻辑单份（P2）；与拆分库表一一对应；无隐式魔法。
- Cons：MyBatis-Plus 泛型基类/继承映射有写法门槛；Service 需多注入一个 Mapper。

**Option C：动态表名拦截器（DynamicTableNameInnerInterceptor）** —— rejected
- 思路：不改实体，拦截器按 `UserContext.userType` 把逻辑表名 `campus_card` 替换为 `student_campus_card` / `teacher_campus_card`。
- Pros：实体/服务近乎零改动。
- Cons：隐式替换，SQL 审计与调试不透明；拦截器依赖 ThreadLocal，异步/事务边界易踩坑；答辩难以解释（违反 D1）。**invalidation rationale**：以牺牲可解释性与可调试性换取少量改动，与 D1（答辩导向）直接冲突，故否决。

## Implementation steps

> 说明：以下按「阶段 → 可勾选待办」组织，每条尽量 cite 到具体文件/行。

### 阶段 0：数据前置（不可逆，最先做）

- [ ] 0.1 备份当前库：`mysqldump -u root -p123456 campus_life > db/backup_before_split.sql`。
- [ ] 0.2 复核 `db/split_users_v3.sql` 的删表段与迁移段一致性（迁移先于 DROP）。
- [ ] 0.3 执行 `db/split_users_v3.sql`；用 `information_schema` 校验新表数=59、旧表已删。
- [ ] 0.4 记录行数基线（见 Verification）作为 AC-7 依据。

### 阶段 1：后端认证层（身份三表）

- [ ] 1.1 `entity/SysUser.java` → 拆为 `entity/Student.java`、`entity/Teacher.java`、`entity/Admin.java`（`@TableName` 分别 `student`/`teacher`/`admin`；`Student` 含 `studentId`，`Teacher` 含 `employeeId/title`，`Admin` 含 `account`）。
- [ ] 1.2 `mapper/SysUserMapper.java` → `StudentMapper` / `TeacherMapper` / `AdminMapper`。
- [ ] 1.3 `utils/UserContext.java:9-41` 增加 `USER_TYPE` ThreadLocal（`setUserType/getUserType/clear`）。
- [ ] 1.4 `utils/JwtUtils.java:45-59` `generateToken(...)` 增加 `userType` claim；解析端读取。
- [ ] 1.5 `interceptor/JwtInterceptor.java:54-65` 解析并把 `userType` 写入 `UserContext`。
- [ ] 1.6 `dto/LoginRequest.java:13-14` 字段 `studentId` → `account`（标签"学号/工号/账号"）；`dto/LoginResponse.java`、`dto/UserInfoVO.java`（`UserInfoVO.java:13-49`）增加 `userType`（可保留 `studentId` 供学生展示）。
- [ ] 1.7 `service/impl/SysUserServiceImpl.java:42-60` 登录改为「按 `account` 依次在 student→teacher→admin 查（或按可选 `userType` 定向）」，命中即校验密码/状态并签发含 `userType` 的 Token。
- [ ] 1.8 用户自助能力（`getCurrentUserInfo`/`updateCurrentUserInfo`/`changePassword`，`SysUserServiceImpl.java:62-122`）改为按 `UserContext.getUserType()` 选择对应实体与 Mapper 操作。
- [ ] 1.9 `controller/AuthController.java:31-34`、`controller/UserController.java:27-49` 适配新 DTO 字段（路径不变）。

### 阶段 2：后端业务层（拆分表映射）

- [ ] 2.1 按 Option B 为 14 个受影响实体改造 `@TableName`：
  - 双套：`CampusCard`(14)、`CardRecord`(20)、`Payment`(15)、`BorrowRecord`(15)、`SeatReservation`(16)、`ClubMember`(14)、`ActivityRegistration`(12)、`LostFound`(14)、`Message`(12)、`Course`(14)
  - 仅学生：`Attendance`(14)、`HomeworkSubmission`(15)、`LeaveApplication`(14)
  - 仅教师：`Homework`(14)
- [ ] 2.2 `Message` 实体增加 `senderType` 字段（对应 `student_message.sender_type`）。
- [ ] 2.3 `service/impl/CampusCardServiceImpl.java`、`CourseServiceImpl`、`PaymentServiceImpl`、`BookServiceImpl`、`SeatServiceImpl`、`LostFoundServiceImpl`、`ClubServiceImpl`、`ActivityServiceImpl`、`MessageServiceImpl`、`LeaveServiceImpl`、`HomeworkServiceImpl`、`AttendanceServiceImpl`：注入对应 student/teacher Mapper，按 `UserContext.getUserType()` 派发。
- [ ] 2.4 修正 6 处"按 userId 取用户名"的跨表查询（拆表后需先判类型）：
  - `ActivityServiceImpl.java:39-46,96-104`、`PaymentServiceImpl.java:100-102`、`MessageServiceImpl.java:99-102`、`ClubServiceImpl.java:38-56,95-103`、`LeaveServiceImpl.java:64-65`。
- [ ] 2.5 修正跨角色外键：`LeaveServiceImpl` 审批人读 `teacher`；`AttendanceServiceImpl.java:52` `setTeacherId(course.getUserId())` 语义确认（课表 `user_id` 归属）。
- [ ] 2.6 全局检索确认无遗留旧表名/旧实体引用（`grep -r "sys_user\|campus_card\|@TableName(\"course\")" src/main/java`）。

### 阶段 3：后端管理后台

- [ ] 3.1 `controller/AdminController.java:32-77` 四个接口改造：`importUsers` 支持角色参数；`pageUsers` 跨三表（或按 `role` 参数定向）；`resetPassword`/`updateStatus` 按 `userType` 定位表。
- [ ] 3.2 `service/impl/SysUserServiceImpl.java:124-263` 的 `importUsers`/`resetPassword`/`pageUsers`/`updateStatus`/`getUserStats` 重写以三表为单位；`getUserStats` 计数改为三表分别 count。
- [ ] 3.3 `dto/UserImportItem.java`、`UserImportRequest.java`、`UserStatsVO.java` 增补 `userType/role` 语义。

### 阶段 4：App（MyApplication）

- [ ] 4.1 `common/.../models/User.ets:1-11` 增加 `userType?: string`、`account?: string`（保留 `studentId` 兼容展示）。
- [ ] 4.2 `common/.../network/api/AuthApi.ets:10-19` 登录参数 `studentId` → `account`（与后端字段同步）。
- [ ] 4.3 `features/auth/.../LoginPage.ets:21-55,310-311` 变量与 placeholder 泛化（"请输入学号/工号/账号"）。
- [ ] 4.4 AppStorage key `studentId` 引用点确认与泛化：`entry/.../Index.ets:40-42`、`features/settings/.../SettingsPage.ets:16,149`、`features/profile/.../ProfilePage.ets:17`、`AccountBindPage.ets:15,65,211`、`EditProfilePage.ets:17,76,296`。
- [ ] 4.5 `common/.../services/mock/MockUser.ets:4-8` 与 `MockDataInitializer` 适配。
- [ ] 4.6 确认各业务 API（`CardApi/CourseApi/PaymentApi/LostFoundApi/NewsApi/UserApi`）路径未变、无需改动（仅当后端路径调整时才动）。

### 阶段 5：管理后台（admin-web）

- [ ] 5.1 `src/api/admin.js:8-10` 登录参数 `studentId` → `account`；导入接口按需带 `userType`。
- [ ] 5.2 `src/stores/auth.js:26-29` 管理员判定保持 `role==='ADMIN'`（确认拆分后 admin 登录仍返回 `role=ADMIN`）。
- [ ] 5.3 `src/views/UserManageView.vue:24-68,216-251` 账号列文案、角色筛选、导入格式（支持学生/教师）适配。
- [ ] 5.4 `src/views/DashboardView.vue`、`LoginView.vue` 文案与字段核对。

### 阶段 6：构建与联调

- [ ] 6.1 后端 `mvn clean package -DskipTests`。
- [ ] 6.2 App `hvigorw assembleHap`（DEVECO_SDK_HOME 指向 DevEco 自带 sdk）。
- [ ] 6.3 admin-web `npm run build`。
- [ ] 6.4 接口级联调（AC-2~AC-5）+ 数据核对（AC-7）。

## Workspace setup

- 实施前运行 `git status --short` 与 `git branch --show-current`。**当前分支为 `develop`，且工作区已有大量未提交改动**（前序会话的图标、文档、脚本等）——这些改动与本计划无关。
- **要求**：先提交或 stash 现有改动，再为本计划单独开分支，避免混淆。推荐：
  - `git add -A && git commit -m "chore: 前序图标/文档改动归档"`（或 `git stash push -u`）
  - `git worktree add -b codex/user-table-split-refactor ../Graduation_Project_Workspace-split`（或 `git checkout -b codex/user-table-split-refactor`）
- 本计划涉及**不可逆删表**，务必先完成阶段 0.1 的 `mysqldump` 备份。
- 不要把本计划的改动混入现有未提交改动。

## Risks & mitigations

| Risk | Mitigation |
|---|---|
| R1 `split_users_v3.sql` DROP 旧表不可逆 | 阶段 0.1 先 `mysqldump` 全库备份；迁移前再次核对 INSERT 段 |
| R2 登录账号歧义（学号 / 工号 / 管理账号跨表同名） | 显式定义查找顺序 student→teacher→admin；如需强约束，App/后台登录请求可带 `userType` |
| R3 拆表后"按 userId 取用户名"跨表失败（6 处） | 阶段 2.4 改为按 `userType`/`sender_type` 路由；或建统一视图/查询方法 |
| R4 `message.sender_type` 迁移值判定错误 | 迁移 SQL 用 `CASE` 依 `sys_user.role` 计算；阶段 6 抽样核对 |
| R5 App 多处 `studentId`/AppStorage key 漏改导致展示错乱 | 阶段 4.4 用 `grep -rn "studentId" MyApplication` 全量清单逐条核销 |
| R6 管理后台三表分页/统计性能 | 当前数据量极小（4 用户）可接受；如增长改为 `UNION ALL` + 索引 |
| R7 MyBatis-Plus 继承映射（Option B）字段未生效 | 阶段 2.1 后立即对每个子类做一次 `selectById` 冒烟（集成测试） |
| R8 工作区混合未提交改动 | Workspace setup 先隔离现有改动 |

## Verification steps

- AC-1：`cd campus-backend && mvn clean package -DskipTests` → exit 0；`grep -rn "sys_user\|@TableName(\"campus_card\")" src/main/java` → 0 命中。
- AC-2：`curl -s -X POST localhost:8080/api/auth/login -H 'Content-Type: application/json' -d '{"account":"2021001001","password":"123456"}'` → 200 且 `userInfo.userType=="STUDENT"`；携 Token 访问 `/user/info`、`/card/info`、`/course/listByDay` → 200。
- AC-3：同上，`{"account":"t001","password":"123456"}` → 200 且 `userType=="TEACHER"`。
- AC-4：admin 登录后 `GET /admin/users/stats` → `studentCount=2, teacherCount=1, adminCount=1`。
- AC-5：`SELECT student_id FROM student; SELECT employee_id FROM teacher; SELECT account FROM admin;` 三表账号无交集。
- AC-6：`hvigorw assembleHap` → BUILD SUCCESSFUL；`cd admin-web && npm run build` → 成功。
- AC-7 行数基线（拆分前 → 迁移后目标）：
  - 身份：sys_user 4 → student 2 / teacher 1 / admin 1
  - 学生侧：campus_card 3 / card_record 7→ / payment 7 / course 7 / borrow_record 5 / seat_reservation 5 / club_member 6 / activity_registration 6 / lost_found 4 / message 7 / attendance 9 / homework_submission 5 / leave_application 3
  - 教师侧：teacher_homework 5 / teacher_study_course（原 study_course 归属教师）
  - 全局不动：news 5 / news_category 4 / book 10 / library_seat 18 / club 5 / activity 5 / exam / classroom
  - 判定：`SELECT COUNT(*)` 逐表与旧值一致，`teacher_*` 中与"仅教师"无关的表预期为 0（符合预期，非缺陷）。

## Pre-mortem (deliberate only)

1. **Scenario**：执行 split 后发现某张 `student_*` 表行数少于旧表（漏迁部分行）。
   **Trigger**：`INSERT … SELECT` 的 `WHERE user_id IN (SELECT id FROM sys_user WHERE role='STUDENT')` 在旧表已删后执行，或子查询与插入目标同事务时序错误。
   **Mitigation**：阶段 0.2 强制"迁移段必须整体先于 DROP 段"；阶段 0.4 立即逐表比对行数，差异>0 则回滚重来（而非手改）。

2. **Scenario**：某学生登录后 Token 无 `userType`，导致业务接口取不到表、抛 NPE/500。
   **Trigger**：`JwtUtils.generateToken` 改了签名但旧调用点未同步，或 `JwtInterceptor` 未写入 `UserContext`。
   **Mitigation**：阶段 1.3-1.5 一并提交；阶段 6 对三个角色各跑一次登录+受保护接口冒烟。

3. **Scenario**：`Option B` 的抽象基类字段未被 MyBatis-Plus 识别，`selectById` 返回字段全 null。
   **Trigger**：基类字段未加 `@TableField` 或继承链注解继承失效。
   **Mitigation**：阶段 2.1 完成后对每个子类做 `selectById` 冒烟断言；不通过则退回 Option A（每表独立实体），避免带病推进。

## Expanded test plan (deliberate only)

- **Unit**：`UserContext`/`JwtUtils` 的 `userType` 读写往返；登录按 `account` 的查找顺序（命中/未命中/密码错/禁用）。
- **Integration**：三角色登录 → 受保护接口；管理后台 `pageUsers`（跨三表分页）、`getUserStats`（计数）、`importUsers`（按角色落表）、`resetPassword`（按类型定位）。
- **E2E**：App 端登录三种账号各一次、进入首页/校园卡/课表；admin-web 登录 → 仪表盘 → 用户管理列表 → 导入 → 重置。
- **Observability**：登录日志打印 `userId+userType`；`getUserStats` 结果与 `information_schema.tables.table_rows` 交叉核对；启动日志确认无 `Table 'xxx' doesn't exist`。

## ADR

- **Decision**：身份层拆为 `Student`/`Teacher`/`Admin` 三套（实体+Mapper+Service），业务层采用「共享抽象基类 + 双 `@TableName` 子类 + 单一 Service 按 `userType` 派发」（Option B）。
- **Drivers**：D1 答辩可解释性（否决动态表名）、D3 维护成本（否决全量双套）、D2 改动可控（分阶段+备份）。
- **Alternatives considered**：Option A（全量显式双套）——rejected，违反 P2/维护成本；Option C（动态表名拦截器）——rejected，隐式且答辩不友好。
- **Why chosen**：在"库表已完全隔离"的既定前提下，Option B 既与库表一一对应（可解释），又保持业务逻辑单份（可维护），改动集中在实体 `@TableName` 与 Service 的 Mapper 派发。
- **Consequences**：正面——逻辑不重复、结构清晰；负面——引入泛型基类写法门槛，Service 需多注入一个 Mapper，跨表查询点需显式判类型。
- **Follow-ups**：登录账号跨表歧义若实际发生，再引入显式 `userType` 入参；管理后台三表分页若性能吃紧，改为 `UNION ALL` 视图；`init.sql` 与 `upgrade_v2.sql` 可合并为单一建库脚本（另行处理）。

## Review trail

- Planner draft v1：按"每张表独立双套实体+服务"设计，改动面最大（~28 个新 Service）。
- Architect challenge v1：steelman——全量双套最贴合"彻底隔离"直觉、答辩零解释成本；tension——「隔离彻底性 vs 维护成本」，Planner 取舍依据是对齐 DB 即可、代码不必再复制逻辑；据此把 favored 从 Option A 改为 Option B。
- Critic verdict v1：REVISE——Implementation steps 对"6 处跨表取用户名"未给具体迁移动作；AC 缺少"账号不串"独立性判据。
- Planner draft v2：新增 2.4/2.5 跨表查询改造条目、AC-5 独立性判据、R3/R4/R5 风险与验证；补充 Pre-mortem 与 Expanded test plan（deliberate 要求）。
- Architect challenge v2：新增 tradeoff——"泛型基类可解释性 vs 逐表直白"，要求以冒烟测试兜底（R7/Pre-mortem#3）。
- Critic verdict v2：APPROVED（含下述保留意见）。
- Final iterations: 2 / 3

### Critic reservations

- Option B 的 MyBatis-Plus 泛型基类继承映射，在 `club_member`（双套）与 `course`（学生课表 + 教师课表字段**不同**：教师版多 `class_name`、少 `teacher/credit`）上不能共用同一基类字段集——`Course` 一拆二后字段并非超集关系，2.1 中将其列入"双套同基类"可能不成立，需对 `Course` 单独走 Option A（两张独立实体）。计划正文未显式标注这一例外。
- `AttendanceServiceImpl.java:52` 的 `setTeacherId(course.getUserId())` 依赖"课表 `user_id` 即教师"，但拆分后 `student_course.user_id` 语义变为学生、`teacher_course` 才是教师授课——该行语义在拆分后**必须重新界定**，计划仅列"语义确认"，未给判定结论，属未决项。
