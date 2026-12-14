# 项目长期备忘 — Graduation_Project_Workspace

> ⚠️ ≤14KB（超限截断）。流程/构建/ArkTS 约束/冒烟/收尾清单见 skill `campus-life-fullstack-module`；
> 实现细节见 `log/开发日志_*.md`。只留契约与坑，新增优先改写既有行。

## 项目与规范
「校园智慧生活平台」毕设：`MyApplication`(HarmonyOS NEXT API24) / `campus-backend`(Spring Boot 3.2.5) / `admin-web`(Vue3)。
- **必维护 `开发日志.md`**：追加 `### 会话 #编号 | 日期 时间`。⚠️ 并行会话会撞号 → 写前 `grep -n "^### 会话"` 取最大+1。
  >500 行或 50KB → 归档 `log/开发日志_<日期>[_#起-止].md`（只读），顶部写索引+统计。
- 输出偏好：结构化、低冗余、命令式；报告带 `file:line` 证据。

## ArkTS / 前端高危约束
- 严格模式：禁对象字面量作类型（先定义 interface）、禁 `any`/`unknown`/元组；`.map()` 不返回字面量，改 for 显式声明。
  联合类型别用 `string` 变量直赋，用返回联合的私有方法消歧（如 `toRecordType(raw)`）。
- ⚠️ **`ForEach` key 必须含「会变化的展示字段」**：ArkUI **只按 key diff，key 不变即复用组件、不再执行 itemGenerator** → `@State`
  换新数组也不重绘（#063 根因）。含状态流转的项写 `id+'#'+count+'#'+(flag?'1':'0')`；**待扫同类**：`MessagePage:296`、
  `MyClubPage:442/460`、`LeaveApprovalPage:200`、CardPage 挂失态。
- **Row 内等宽子项必须 `.layoutWeight(1)`**，禁 `.width('100%')`（把第 2 项起挤出屏）；Column 纵向堆叠才用 `.width('100%')`。
  ⚠️ 反之**唯一/固定尺寸子项禁 `layoutWeight(1)`**（独占整行，叠 `aspectRatio(1)` 撑成整屏方块）→ 用 `.width/height(vp)`。未验证：
  `.width('100%')`+`.margin({left:16,right:16})` 疑右溢 32vp（全工程 40+ 处）。
- 图标只用 `IconConstants` + `Image().fillColor()`；禁 `$r('app.media.*')`、禁 emoji（Bootstrap Icons，MIT）。新增语义流程见 skill。
  ⚠️ svg 自带 `fill="#000000"` → **不加 `.fillColor()` 一律渲染纯黑**。⚠️ #046 遗留语义错配 **3 处待修**：
  `CLOSE`→挂失(`HeroCampusCard:174`)、`CALENDAR`→发布时间(`LostFoundDetailPage:344`)、`IDEA`→水电缴费(`CardPage:678`)。
- ⚠️ **ArkUI 8 位 hex 是 `#AARRGGBB`（透明度在前）**，非 `#RRGGBBAA`（#045 实证）；`'#RRGGBB'+'22'` 全错。
  **别拼字符串半透明色**，用 `withAlpha(hex,a)`；`'rgba(...)'` 写法正确。**6 处待收口**（#045）。
- ⚠️ 白色/近白元素落在白卡片上**必须补 `border`/`shadow`**（#044）。写死 `'#FFFFFF'` 深色模式也纯白；主题走
  `this.isDarkMode ? … : …`（静态常量不随主题切换）。
  ⚠️ `Navigation()` **必须显式 `.mode(NavigationMode.Stack)`**：默认 `Auto` 在 ≥600vp（折叠屏/平板）自动分栏 →
  左侧 240vp + 右侧 `NavDestination` 区永久空白（#071）。跳转走 `@ohos.router`，`AppRouter` 是死代码。
- `HttpClient.request` 默认 `Content-Type: application/json`，multipart 靠 `RequestOptions.headers` 覆盖。静态资源用 `Image` 加载
  **无法带 Token** → 免鉴权路径必须进拦截器白名单。
- `spring.jackson.default-property-inclusion: non_null` → 空值字段不下发，App 读可选字段要 `|| ''` 兜底。

## 数据库 `campus_life`（61 表）
- 身份三表隔离：`student`(**120**) / `teacher`(**21**) / `admin`(1)，**`sys_user` 已不存在**；业务表拆 `student_*`/`teacher_*`；唯一索引
  `uk_student_id`/`uk_employee_id`/`uk_account`。**三表主键各自自增会撞号 → 涉 id 接口必须带 `userType` 消歧。**
- 学号 = `2021`+专业码(3)+序号(3)；工号 `t001` 起顺延。
- `class_info`（#038）：`student.class_id` 归属、`teacher_course.class_id` 授课班（旧 `class_name` 兜底）。**`class_name` 不建唯一索引**
  （逻辑删除占名），唯一性由 `existsClassName()` 保证；⚠️ 删测试班级要**物理删除**。
- `teacher` 表**无 `subject`**；字段不一致用 `@TableField`；业务表带 `deleted`（`*_post*` 六表例外）。

## 后端：鉴权与约定
- `SysUserServiceImpl#login:63`：`UserType.from`→`IdentityService.findByAccount`(STUDENT→TEACHER→ADMIN)→BCrypt→`status==0`禁用→JWT→
  `LoginResponse{token,tokenPrefix,expiresIn(秒),userInfo,mustChangePassword}`。码 1001 不存在/1002 密码错/1003 禁用/1013 非管理员/401 未授权。
- JWT：claims `userId/account/name/userType`，HS256，7 天，prefix `"Bearer "`；`JwtInterceptor` 写 `UserContext`(ThreadLocal)。
- 放行：`/auth/**`、`/public/**`、`/news/**`、`/lostFound/list`、`/lostFound/detail/**`、`/uploads/**`、`/error`、`/favicon.ico`；拦截器只管
  「已登录」，管理员校验统一 `service/AdminGuard`；`mustChangePwd=1` → App 跳 `ChangeFirstPasswordPage`。**`/news/**` 全局免鉴权 → 公告写接口必挂 `/admin/news/**`。**
- App 侧 `AuthApi.ets`(`skipAuth:true`)，Token 存 `ApiConfig`→`PreferencesUtil`，401 自动 clearToken。管理端 `LoginView.vue` 复用 `/auth/login`+自校验
  `role==='ADMIN'`；守卫 `router/index.js:51`，401 登出 `api/request.js:31`。
- **`userInfo` 主键字段名是 `id`，不是 `userId`**。无自助注册，账号由管理员导入。**身份选择性登录接口已具备但未启用**（`userType` 前后端都不传）。
- 跨拆分表统计须 UNION ALL 合并 `student_*`+`teacher_*` 且 `deleted=0`；`AdminStatsMapper` 返 `Map` 时**列别名必须 camelCase**，关键字列加反引号。
- `LocalDateTime` 经 Jackson 以 ISO 返回；**不要改后端全局序列化**。逻辑删除置 null **不能用 `updateById`**（跳过 null），须 `LambdaUpdateWrapper.set(Col, null)`。
- 操作日志复用 `admin_operation_log`（**无 deleted → 不继承 `BaseEntity`**），AOP `@AdminOperation` 打 Controller 写方法（业务异常被转 HTTP 200+
  非 2xx code，切面才能判成败）；落库前 password/secret/token/credential 脱敏 `***` 截断 1000 字符。依赖 `aspectjweaver:1.9.22.1`，**勿加** aop starter。

## 既有模块契约（细节见对应归档会话）
- **admin-web**（#017+）：Vue3+Vite5+Element Plus 2.14.5，**无图表库 → 图表零依赖 SVG/CSS 手写**；前缀 `/api/admin` 均经 `AdminGuard`；
  `batch/status` 必带 userType、`export` CSV+BOM。
- **校园卡**（#047）：`/card` 的 info/activate/recharge/consume/toggleLost/records/monthlySummary；按 `getUserTypeEnum()` 双表派发。
  ⚠️ **`/card/records` 返回 `recordTime`(ISO)，前端模型字段是 `time`** → 由 `CardApi#listRecords()` 归一化，**调用方勿直接解析**；
  分组**禁 `continue` 丢无时间记录**（归「未知月份」）；`monthlySummary` 只产出有记录月份。
- **课表**（#031~#035）：`CourseController` 只读；`/admin/course/import` 按 `grade`+`major` 等值匹配，粘贴 **11 列无表头**（**加表头报错**，列序见 #033）；
  覆盖=软删并清空该班课表。⚠️ 待修：调课审批按「课程名+教师+原时间+原教室」模糊同步 → 跨班组误同步。
- **班级**（#038）：`/class/my|/my/students|/teacher/mine|/{id}/students` + 管理端 `/admin/class` CRUD/分班/候选；鉴权在服务层裁定（学生看他班拒+
  脱敏、教师仅所授班）；码 2003 未分班 / 2004~2008 身份与越权 / 班内有学生不可删；**班级改名须同步刷 `teacher_course.class_name`**。
- **用户导入**（#036）：`/admin/users/import` body `{userType, users[]}`，粘贴 **6 列无表头** `账号,密码,姓名,学院,专业,年级`（**加表头报错**）；
  副作用 `mustChangePwd=1`/`status=1`/自动开卡；⚠️ 逻辑删除仍占 `uk_student_id` → 同学号无法重导；**导入后必须分班**否则返 2003。
- **头像**（#042）：`POST /user/avatar`(multipart 字段 `file`) 落盘→写库→清旧文件；白名单 jpg/jpeg/png/gif/webp/bmp ≤2MB、**文件名服务端生成**；
  `avatar` 存相对地址（`file.upload.avatar-dir` 默认 `./uploads/avatar`）；映射 `/uploads/avatar/**` 并进白名单；码 1020~1023、缺资源 404。
  ⚠️ **multipart 上限必须高于所有业务上限**（现 10MB/12MB），否则业务校验不可达、错误码被 multipart 层吞成通用码（超限统一返 **1024**）。
- **校园广场**（#061~#065）：`/post` 的 list(**`topic`+`keyword`**)/my/publish(**`anonymous`**)/image/DELETE `{id}`/`{id}/like`/`{id}/comments`；**全部需登录**，
  按 `getUserTypeEnum()` 派发 `student_post`/`teacher_post`（学生只见学生动态；跨身份返 3001 属预期）。⚠️ **`*_post*` 六表无 `deleted` → 实体禁继承
  `BaseEntity`**，删除=物理删且级联清评论/点赞。码 3001 不存在/3002 非本人/3003 空内容/3004~3007 图片；配图 `POST /post/image`（`file`，≤5MB）→
  `/uploads/post/**`；冒烟 `tools/verify_post_api.sh`（59 断言）。App 侧 `PostApi.ets` 归一化（id→string、ISO→空格时间、相对地址→全 URL），
  **调用方勿直接解析 `/post/*`**；`SquarePage` 是 Tab 子组件**拿不到 `onPageShow`** → 刷新靠 `postRefreshTick`(`@StorageLink @Watch`)+ForEach key 含可变字段；
  搜索=顶栏横条+覆盖层展开盖满（`animateTo`+`transition`，底层不销毁）+ 无词看历史（`post_search_history`）；话题**自由填写**去前导 `#`。
  ⚠️ 底部栏**实为 `SegmentedTabBar`**（`GlassTabBar` 死代码）：**62vp**+`bottomAvoidHeight` → 底留白走计算式（`fabBottom()`/`listBottom()`/`actionBottom()`）；
  改其 `margin.bottom` 须同步 Square/Schedule 的 `TAB_BAR_OCCUPY`(=58+该值；#083 压 FAB、#084 修、#086 下移 8vp)；
  Tab 形态顶栏须避让状态栏，外层 `Stack` 高同步 `56+statusBarHeight`。匿名帖**一律脱敏**（userId 不下发、nickname「匿名用户」、avatar 空，本人一致，靠 `mine` 留删除入口）；
  真实作者**仅**管理端 `/admin/post/*?userType=`（**必带 userType**、**不过滤 status**、只读）→ admin-web `/posts`。
- **请假**（#142）：学生提交 → 辅导员审批 → 课程教师只读同步。辅导员复用 `teacher.is_counselor=1`，班级绑定 `class_info.counselor_id`；
  按 `student.class_id` 定位辅导员、按 `student_course.course_ref_id → teacher_course.user_id` 定位课程教师（管理员导课表时需回填 `courseRefId`）。
  接口 `/leave/counselor/list`（辅导员待办）、`/leave/teacher/list`（教师只读副本）、`/leave/{id}/review`（仅辅导员本人）；迁移 `leave_counselor_v8.sql`。
  ⚠️ 非辅导员越权当前返 `code=500`（待改 403/独立业务码）；admin-web 暂无辅导员标记与班级辅导员配置 UI。

## 环境铁律（skill 未覆盖的本机坑）
- ⚠️ **`slidep`（内置 PPT 引擎）不可用**：`node_modules/@tencent/slidep` 缺失、npmjs 404 → **PPT 走 python-pptx**
  （`…/vendor/python/envs/default` 已装）+ **Office16 `POWERPNT.EXE` 经 `pywin32` 导出 PNG 目视复核**（无 LibreOffice）。
- **Bash PATH 被污染**：命令开头先 `export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"`。
- ⚠️ **`PowerShell` 工具与 `cmd.exe /c` 本机均不可用**（工具报 `sandbox-center … decisionRecord missing`；从 Bash 调 `powershell.exe` 被拦）
  → 一律 Git Bash 直调 exe / Python。⚠️ Git Bash 吞 `/PID` → `MSYS_NO_PATHCONV=1 taskkill.exe "/PID" $pid "/F"`。
  写文件用 Write/Edit；Node 脚本勿用 `/tmp`。
- **curl 必须 `--noproxy '*'`**；**启动后端前 MUST `unset SERVER__PORT`**（注入 39528 覆盖 `server.port`）；中文 query 用 `-G --data-urlencode`。
  :5174/:8080 常驻；长驻服务用 `run_in_background=true`。
- **后端常由 IDEA 直接运行**（`jcmd … VM.command_line` 见 `CampusLifeApplication`）→ **改后端代码必须重启**；
  重建 jar 前先停 8080（否则 `Unable to rename campus-life.jar`）；启 jar 时 cwd 须为 `campus-backend`（`./uploads` 才正确）。
- 前端产物 **unsigned hap（无 signingConfigs）→ 装不了真机**；验新代码入包须解包 HAP 数 `ets/modules.abc` 符号
  （UTF-8 计数；⚠️ abc **字符串池去重**，别用出现次数判断文件数）。⚠️ 改 ArkTS 后**增量编译偶发 `00308018`，原样重跑即过**。
- 构建命令与签名前置见 skill；**skill 未覆盖**：`DEVECO_SDK_HOME` 若指向 `OpenHarmony/SDK`（最高 23）报 `00303312`；`hvigorw` 不在
  非交互 shell PATH，须绝对路径 `"D:/develop Application/huawei/DevEco Studio/tools/hvigor/bin/hvigorw"`（cwd=`MyApplication`，实测 40s）。
- **判断后端是否含新代码**：`tools/jdk-21.0.9/bin/jcmd.exe <pid> VM.class_hierarchy <全类名>`（比探 HTTP 可靠，未映射路径也返 401）。
- 口令：`admin`/`123456`（弱口令，交付前改）；MySQL root/123456；客户端 `/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe`（库
  `campus_life`，中文乱码加 `-N`）。真机改 `ApiConfig.ets#BASE_URL`（现 `http://172.16.3.238:8080/api`）。
- 测试账号：`2021001001`/`123456`（张三 id=1）、教师 `t001`/`123456`。**全工程从未实机走查**，布局/配色结论属静态推断。

## 版本控制（#019 起）
- 主干/唯一推送分支 = 本地 `develop` → **`gitee`**（`gitee.com/C-HaoXuan/graduation_-project_-workspace`，凭据已缓存）；`origin`(GitHub `ChxSkr/…`) **不是**推送目标；远端分析 `git fetch --prune`。
- **禁止在 gitee 网页端编辑/删除文件**（曾致分叉）；`操作记录.txt`、`开发日志.md` 属跟踪文件，**不要**加 .gitignore；`git merge` 前工作区须干净；
  `.gitignore` 须覆盖 `tools/jdk*/`、`tools/apache-maven-*/`、`uploads/`。
- **未处理风险**：`application.yml`（DB 口令 + JWT 密钥）、`reset_pwd.sql`、`db-backup/*.sql`（BCrypt 哈希）已推远端 → 公开前须转私有或改环境变量注入并清理历史。

## 学期 / 周次口径（#039 收口）
- **唯一口径 `DateUtil.getSemesterStartDate()`**：春 3-1、秋 9-1 开学，1 月顺延上一年秋季；`getCurrentWeek()`/`getWeekDatesByWeek()` 共用，上限 20。
  ⚠️ 曾硬编码 `2026-03-01` → 秋季恒返第 20 周、`/course/listByWeek?week=20` 返 0 条、**课表页空白**；改周次务必连带验 `listByWeek`。
- 仍写死：`CalendarPage.ets` 的 `semesterStart='2025-02-24'`。`StudyPage`「待办事项」仍是 mock。
- 批量导入事前验证法（#033）：① Node 复刻前端 parse/分组比对 ② `TEMPORARY TABLE` 复刻 Service 逻辑→`SELECT` 核对→`ROLLBACK`
  （⚠️ 临时表须显式 `COLLATE utf8mb4_0900_ai_ci`；同一 SQL 不可引用两次，先 `SELECT … INTO @var`）③ 选空目标做真实 E2E。
