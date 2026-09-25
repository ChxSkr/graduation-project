# 项目长期备忘 — Graduation_Project_Workspace

> ⚠️ 须 ≤ 14KB（超限会被截断）。跨层流程/构建命令/ArkTS 约束全集/冒烟规范/收尾清单见 skill `campus-life-fullstack-module`；
> 模块实现细节见 `log/开发日志_*.md`（按会话号检索）。本文件只留契约与坑，新增内容优先改写既有行。

## 项目与规范
「校园智慧生活平台」毕设：`MyApplication`(HarmonyOS NEXT API24，学生端+教师端) / `campus-backend`(Spring Boot 3.2.5) / `admin-web`(Vue3)。
- **必维护 `开发日志.md`**：追加 `### 会话 #编号 | 日期 时间`（目标/步骤/文件变更/验证/下一步）。
  ⚠️ **有并行会话会撞号** → 写入前重新 `grep -n "^### 会话"` 取「最大编号+1」并核对时间递增。
- 日志 >500 行或 50KB → 归档 `log/开发日志_<日期>[_#起-止].md`（只读），新建并在顶部写归档索引+累计统计。
- 输出偏好：结构化、低冗余、命令式；报告带表格与 `file:line` 证据。

## ArkTS / 前端高危约束
- 严格模式：禁对象字面量作类型（先定义 interface）、禁 `any`/`unknown`/元组；`.map()` 不返回字面量，改 for 显式声明类型。
  给联合类型字段赋值别用 `string` 变量直赋，用返回联合的私有方法消歧（如 `toRecordType(raw: string): 'a' | 'b'`）。
- **Row 内等宽子项必须 `.layoutWeight(1)`**，禁 `.width('100%')`（横向溢出把第 2 项起挤出屏）；Column 纵向堆叠用 `.width('100%')` 才对。
  排查法：筛「`@Builder` 根级修饰链含 `.width('100%')` 且同文件被调用 ≥2 次」，须用 `git show HEAD` 旧版脚本自检（否则误判）。
  全工程仅 `CardPage.QuickFunctionItem:655` 命中（已修）；`SchedulePage.DayColumn` 带 layoutWeight、权重优先，非缺陷。
- 图标只用 `IconConstants` + `Image().fillColor()`；禁 `$r('app.media.*')`、禁 emoji（Bootstrap Icons，MIT）。
  新增：官方 SVG path 原样，根标签改 `<svg xmlns="…" width="16" height="16" fill="#000000" viewBox="0 0 16 16">`（去 `class`；`currentColor`→`#000000`），
  放 `common/src/main/resources/base/media/ic_<name>.svg` + `IconConstants` 加常量；**必须重建并在 HAP 内校验已入包**。
  ⚠️ svg 自带 `fill="#000000"` → **不加 `.fillColor()` 一律渲染纯黑**；改色必须补 fillColor，只换色常量无效。
  ⚠️ #020 emoji→图标映射只看形状未看语义：#046 已修 `SQUARE`→二维码付款（改 `QRCODE`）；**另 3 处待修** —
  `CLOSE`→挂失(`HeroCampusCard:174`)、`CALENDAR`→发布时间(`LostFoundDetailPage:344`)、`IDEA`→水电缴费(`CardPage:678`)。
- ⚠️ **ArkUI 8 位 hex 是 `#AARRGGBB`（透明度在前）**，非 `#RRGGBBAA`（#045 有截图实证）。`'#RRGGBB' + '22'` 拼透明度全错
  （`#007AFF22`→全透明；`#34C75922`→错误瓜子色；`#FF95001A`→不透明深红糖）。**别用字符串拼半透明色**，
  用 `withAlpha(hex, a)` 规范化。**6 处待收口**：`CalendarPage:311`、`CardPage:992`、`TodayCourseCard:72`、`HomePage:400`、
  `TeacherHomePage:276` 等（清单见归档 #045）。**例外**：`'rgba(...)'` 函数式写法正确。
- ⚠️ 白色/近白元素落在白卡片上**必须补 `border`/`shadow`**（#044）。写死 `'#FFFFFF'` 在深色模式也是纯白；
  主题自适应必须走 `this.isDarkMode ? … : …`（静态常量不随主题切换）。色板另有 `ORANGE_BRIGHT='#FFA940'`。
- `HttpClient.request` 默认 `Content-Type: application/json`，multipart 等靠 `RequestOptions.headers` 覆盖。
  静态资源用 `Image` 加载**无法带 Token** → 免鉴权路径必须进拦截器白名单。
- `spring.jackson.default-property-inclusion: non_null` → 空值字段不下发，App 读可选字段要 `|| ''` 兜底。

## 数据库 `campus_life`（61 表）
- 身份三表隔离：`student`(**120**) / `teacher`(**21**) / `admin`(1: `admin`)，**`sys_user` 已不存在**；业务表拆 `student_*`/`teacher_*`；
  唯一索引 `uk_student_id`/`uk_employee_id`/`uk_account`。**三表主键各自自增会撞号 → 涉 id 接口必须带 `userType` 消歧。**
- 学号 = `2021`+专业码(3)+序号(3) 共 10 位；专业码 001 软工/002 计科/003 人工智能/004 数据科学与大数据/005 网络工程/006 信息安全/007 物联网工程/008 数字媒体技术；工号 `t001` 起顺延。
- `class_info`（#038）：`student.class_id` 归属、`teacher_course.class_id` 授课班（旧 `class_name` 兜底）。
  **`class_name` 不建唯一索引**（逻辑删除占名），唯一性由 `existsClassName()` 保证；⚠️ 删除测试班级要**物理删除**。
- 8 个班（#040）：id `1/2/6/7/8/9/10/11` = `37/19/14/14/12/12/6/6` 人，共 120，**未分班 0**。
- `teacher` 表**无 `subject`**；实体字段不一致用 `@TableField`；业务表带 `deleted`。

## 后端：鉴权与约定
- `SysUserServiceImpl#login:63`：`UserType.from`→`IdentityService.findByAccount`（STUDENT→TEACHER→ADMIN）→ BCrypt →
  `status==0` 判禁用 → JWT → `LoginResponse{token,tokenPrefix,expiresIn(秒),userInfo,mustChangePassword}`。
  错误码 1001 用户不存在 / 1002 密码错 / 1003 禁用 / 1013 非管理员 / 401 未授权。
- JWT：claims `userId/account/name/userType`，HS256，7 天，prefix `"Bearer "`；`JwtInterceptor` 写 `UserContext`(ThreadLocal)。
- 放行：`/auth/**`、`/public/**`、`/news/**`、`/lostFound/list`、`/lostFound/detail/**`、`/uploads/**`、`/error`、`/favicon.ico`。
  拦截器只管「已登录」；管理员校验统一 `service/AdminGuard`；`mustChangePwd=1` → App 跳 `ChangeFirstPasswordPage`。
  **`/news/**` 全局免鉴权 → 公告写接口必须挂 `/admin/news/**`。**
- App：`AuthApi.ets`(`skipAuth:true`)；Token 存 `ApiConfig`→`PreferencesUtil`；401 自动 clearToken。
  管理端：`LoginView.vue` 复用 `/auth/login` + 自校验 `role==='ADMIN'`；守卫 `router/index.js:51`；401 登出 `api/request.js:31`。
- **`userInfo` 主键字段名是 `id`，不是 `userId`**；无自助注册，账号由管理员导入。
- **身份选择性登录接口已具备、产品未启用**（`LoginRequest.userType` 可选但前后端都不传）→ 跨表同账号时学生按顺序遮蔽管理员。
- 跨拆分表统计须 UNION ALL 合并 `student_*`+`teacher_*` 且 `deleted=0`；`AdminStatsMapper` 返回 `Map` 时**列别名必须 camelCase**，关键字列名加反引号。
- `LocalDateTime` 经 Jackson 以 ISO 返回，前端 `utils/format.js#formatTime()` 格式化；**不要改后端全局序列化**。
- 逻辑删除字段置 null **不能用 `updateById`**（跳过 null），须 `LambdaUpdateWrapper.set(Col, null)`。
- 操作日志复用 `admin_operation_log`（**无 deleted → 不继承 `BaseEntity`**），AOP `@AdminOperation` 打 Controller 写方法
  （业务异常被转 HTTP 200+非 2xx code，只有切面能判成败）；落库前 password/secret/token/credential 脱敏 `***` 并截断 1000 字符。
  依赖 `aspectjweaver:1.9.22.1`，**勿加** `spring-boot-starter-aop`。

## 既有模块契约（实现细节见对应归档会话）
- **admin-web**（#017+）：5 页；Vue3+Vite5+Element Plus 2.14.5，**无图表库 → 图表零依赖 SVG/CSS 手写**；前缀 `/api/admin` 均经 `AdminGuard`；
  `batch/status` 必带 userType、`export` CSV+BOM、公告写接口挂 `/admin/news/**`、日志删除须 `?before`|`?all` 二选一；样式 scoped 各 view 重复定义。
- **校园卡**（#047）：`/card` 的 info/activate/recharge/consume/toggleLost/records/monthlySummary；服务层按 `UserContext.getUserTypeEnum()` 双表派发。
  ⚠️ **`/card/records` 返回 `recordTime`(ISO)，前端模型字段是 `time`** → 统一由 `CardApi.ets#listRecords()` 归一化，
  **调用方一律走它，勿直接解析该接口**；列表分组**禁止 `continue` 丢弃无时间记录**（缺失归「未知月份」排最后）；
  `monthlySummary` 只产出有记录的月份，概览标题须显示实际月份。
- **课表**（#031~#035）：`CourseController` 只读；`/admin/course/import` 按 `grade`+`major` 精确等值匹配，粘贴 **11 列无表头**
  `课程名称,授课教师,教室,星期,开始节次,结束节次,起始周,结束周,学分,颜色,备注`（**加表头即报错**）；覆盖=软删且清空该班全部课表。
  ⚠️ 待修：调课审批按「课程名+教师+原时间+原教室」模糊同步学生课表 → 跨班组误同步。
- **班级**（#038）：`/class/my|/my/students|/teacher/mine|/{id}/students` + 管理端 `/admin/class` CRUD/分班/候选；鉴权在服务层裁定
  （学生看他班拒+脱敏、教师仅所授班、管理员不受限）；错误码 2003 未分班 / 2004 非教师 / 2005 非学生 / 2006 未任教该班 / 2007 越权 / 2008 班内有学生不可删；
  **班级改名必须同步刷新 `teacher_course.class_name`**。
- **用户导入**（#036）：`/admin/users/import` body `{userType, users[]}`，粘贴 **6 列无表头** `账号,密码,姓名,学院,专业,年级`（**加表头报错**）；
  副作用 `mustChangePwd=1`/`status=1`/自动开卡；⚠️ 逻辑删除仍占 `uk_student_id` → 同学号无法重导；**导入后必须分班**否则返 2003；
  BCrypt ≈ **110ms/人**，大批量按专业拆请求。
- **头像**（#042）：`POST /user/avatar`(multipart 字段 `file`) 落盘→写库→清旧文件；白名单 jpg/jpeg/png/gif/webp/bmp ≤2MB、**文件名服务端生成**；
  `avatar` 存相对地址（App 用 `ApiConfig.buildFileUrl()`）；`file.upload.avatar-dir` 默认 `./uploads/avatar`（相对启动目录）；
  `WebMvcConfig` 须映射 `/uploads/avatar/**`（location 以 `/` 结尾）并进白名单；错误码 1020~1023；`GlobalExceptionHandler` 须补
  `MaxUploadSizeExceededException`→1022、`NoResourceFoundException`→404。

## 批量导入事前验证法（#033，可复用；#047 亦用①复现前端分组逻辑）
① **复刻前端逻辑**：Node 抄一份页面 parse/分组代码原样跑，逐字段比对（规则必须看源码）；② **事务干跑**：
`TEMPORARY TABLE` 装载→复刻 Service 逻辑→`SELECT` 核对→`ROLLBACK`（⚠️ 临时表须显式 `COLLATE utf8mb4_0900_ai_ci`；
同一 SQL 内不能引用两次(`ERROR 1137`)，需先 `SELECT COUNT(*) INTO @var`）；③ 选空目标做真实 E2E。

## 环境铁律（skill 未覆盖的本机坑）
- **Bash PATH 被污染**：命令开头先 `export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"`。
- **PowerShell 工具本机不可用**；`cmd.exe /c` 被安全策略拦截 → Git Bash 直调 exe：`/c/Windows/System32/taskkill.exe /PID <pid> /F`。
  写文件用 Write/Edit；Node 脚本内别用 `/tmp`（Git Bash 的 `/tmp` 与 Node 看到的不是同一路径）→ 用脚本同目录。
- **curl 必须 `--noproxy '*'`**；**启动后端前 MUST `unset SERVER__PORT`**（注入 39528 覆盖 `server.port`）；中文 query 用 `-G --data-urlencode`。
  :5174/:8080 常驻，长驻服务用 `run_in_background=true`，PID 现查 `netstat -ano | grep :8080`。
- **后端常由 IDEA 直接运行**（`jcmd … VM.command_line` 见 `com.campus.life.CampusLifeApplication`、classpath 指 `target/classes`）
  → **改后端代码必须重启才生效**；kill 前先确认是 java 进程；重建 jar 前必须先停 8080（否则 `Unable to rename campus-life.jar`）。
- 前端产物 **unsigned hap（无 signingConfigs）→ 装不了真机**；验证新代码真编译：查 `entry/build/default/cache/.../debug/**/XxxPage.ts`。
- **判断后端是否含新代码**：`tools/jdk-21.0.9/bin/jcmd.exe <pid> VM.class_hierarchy <全类名>`（比探 HTTP 可靠，未映射路径也被拦截器返 401）。
- 口令：`admin`/`123456`（弱口令，交付前改）；MySQL root/123456；客户端 `/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe`
  （库 `campus_life`，中文乱码加 `-N`）。真机改 `ApiConfig.ets#BASE_URL`（现 `http://172.16.241.153:8080/api`）。
- 学生测试账号 `2021001001`/`123456`（张三，id=1）。**全工程从未实机走查**，布局/配色结论均属静态推断，需截图实证。

## 版本控制（#019 起）
- 主干 = 本地 `develop`，推送目标 = **`gitee`**（`gitee.com/C-HaoXuan/graduation_-project_-workspace`，凭据已缓存）；
  `origin` 指 GitHub(`ChxSkr/graduation-project`)，**不是**推送目标。**以 develop 为唯一开发/推送分支**。
- 分析远端前 `git fetch --prune`；推送前 `git ls-remote --heads gitee`；冲突诊断 `git merge-tree --write-tree --name-only <A> <B>`。
- **禁止在 gitee 网页端编辑/删除文件**（曾致分叉）；`操作记录.txt`、`开发日志.md` 属跟踪文件，**不要**加 .gitignore；
  `git merge` 前工作区须干净；`.gitignore` 须覆盖 `tools/jdk*/`、`tools/apache-maven-*/`、`uploads/`。
- **未处理风险**：`application.yml`（DB 口令 + JWT 明文密钥）、`reset_pwd.sql`、`db-backup/backup_before_split.sql`（BCrypt 哈希）已推远端
  → 公开前须转私有或改环境变量注入并清理历史。未跟踪：`4.2301132003-陈浩轩-开题报告.docx`、`tools/kaiti_mapping.py`。

## 页面 → 代码索引
个人中心 `features/profile/.../pages/{Profile,TeacherProfile,EditProfile}Page.ets`（头像 `common/.../utils/AvatarUtil.ets`）；校园卡 `CardPage.ets`(+`RechargePage`/`RecordPage`/`viewmodel/CardViewModel.ets`/`network/api/CardApi.ets`)；首页 `HomePage.ets`（卡面 `components/HeroCampusCard.ets`）；学习 `academics/.../StudyPage.ets`。

## 学期 / 周次口径（#039 收口）
- **唯一口径 `DateUtil.getSemesterStartDate()`**：春季 3-1、秋季 9-1 开学，1 月顺延上一年秋季；`getCurrentWeek()` 与 `getWeekDatesByWeek()` 共用，周次上限 20。
  ⚠️ 曾硬编码学期起点 `2026-03-01` → 秋季恒返第 20 周，`/course/listByWeek?week=20` 返 0 条、**课表页空白**；改周次务必连带验证 `listByWeek`。
- 仍写死：`CalendarPage.ets` 的 `semesterStart='2025-02-24'`。`StudyPage`「待办事项」仍是 mock。
