# 项目长期备忘 — Graduation_Project_Workspace

## 项目身份

「校园智慧生活平台」毕业设计，三子系统：`MyApplication`（HarmonyOS NEXT 学生端 App）、
`campus-backend`（Spring Boot 3.2.5 后端）、`admin-web`（Vue 3 管理后台）。
详见 `README.md` 与 `.workbuddy/memory/2026-09-20.md`。

## 用户约定的工作规范

1. **必须维护 `开发日志.md`**：每次执行任务后按固定结构追加 `### 会话 #编号 | 日期 时间` 记录
   （任务目标 / 执行步骤 / 文件变更 / 测试验证 / 下一步建议）。
   会话开始前先读日志确定下一个编号；编号连续、不重复、不跳号；会话结束前必须写入。
2. **日志轮转**：`开发日志.md` 超过 500 行或 50KB 时，重命名为 `开发日志_<日期>.md` 归档到
   `/log` 文件夹，新建空白日志并在顶部写归档索引与继承的累计统计；归档文件只读。
3. 输出偏好：结构化、低冗余，命令式简洁指令；报告带表格与 `file:line` 级证据。

## 代码约定（务必遵守，否则会构建失败）

- **ArkTS 严格模式**：禁止对象字面量直接作类型（须先定义 interface）、禁止 `any/unknown`、
  禁止元组类型、`.map()` 不要返回对象字面量（改 for 循环显式声明类型变量）。
- `@Builder` 方法**不能**接收 `() => void` 回调参数来传 UI 内容，只能直接传值参数。
- 注册在 `main_pages.json` 的页面必须带 `@Entry`；Tab 页同样需要（虽会提示 export 警告）。
- 页面真实实现放 `features/*/src/main/ets/pages/`，`entry/src/main/ets/pages/` 只放同名路由壳。
- 跨模块引用走包名 `@campus/common` / `@campus/feature-xxx`，禁止跨模块相对路径。
- 图标只能用 `common` 的 `IconConstants` 常量（Resource）经 `Image().fillColor()` 着色，
  禁止在业务模块写 `$r('app.media.*')`，禁止再用 emoji 当图标。
- 深色模式：必须用 `@StorageLink('darkMode')` + 颜色辅助方法，不要直接引用静态颜色常量
  （历史 bug：静态常量导致切深色不生效）。
- iOS 风格卡片：圆角 12px、渐变主视觉唯一（一个页面只有一个视觉锚点）。
- 数据库实体与表结构不一致时用 `@TableField` 显式映射；所有表带 `deleted` 逻辑删除列。

## 环境速查

- 前端构建：`DEVECO_SDK_HOME="D:\develop Application\huawei\DevEco Studio\sdk"`，
  用 DevEco 内置 node 执行 `tools\hvigor\bin\hvigorw.js --mode project -p product=default
  assembleApp -p buildMode=debug --no-daemon`。
- 后端运行：需 JDK 21（系统默认 1.8 不够）。MySQL root 密码 123456。
- 模拟器：`hdc` 连 127.0.0.1:5555；真机/模拟器需把 `ApiConfig.ets` 的 `BASE_URL` 改为后端局域网 IP。
- 后端构建（JDK 21 无 mvn 时）：`tools/jdk-21.0.9/bin/java -classpath <maven>/boot/plexus-classworlds-*.jar
  -Dclassworlds.conf=<maven>/bin/m2.conf -Dmaven.home=<maven> -Dmaven.multiModuleProjectDirectory=<项目>
  org.codehaus.plexus.classworlds.launcher.Launcher clean package -DskipTests`；路径须用 `C:/` 风格，
  sandbox 环境注意 unset `SERVER__PORT` 与代理变量。

## 重要决策记录

- **用户表完全隔离拆分（user-table-split-refactor）已执行又整体回滚**（2026-09-20，会话 #010）：
  现状 = 单 `sys_user` 表（39 表结构，role=STUDENT/TEACHER/ADMIN）+ 原单表实体/Mapper/Service。
  `db/split_users_v3.sql` 仅存档未执行；回滚备份在 `db-backup/backup_before_split.sql`。
  若重启拆分，先 mysqldump 全量备份并分阶段 git 提交快照。

## 沙箱/工具链环境陷阱（2026-09-20 会话 #016 实测，复用前必读）

- **Bash 工具 PATH 被污染**：默认 `ls`/`dirname` 全部 command not found。
  每条 Bash 命令开头必须先 `export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"`。
- **PowerShell 工具在本机不可用**：无回显、写文件不落盘、Stop-Process 不生效。进程操作改走
  `MSYS_NO_PATHCONV=1 cmd.exe /c "taskkill /PID <pid> /F"`（直接 `taskkill /PID` 会被 MSYS 路径转换破坏）。
- **curl 必须 `--noproxy '*'`**：沙箱注入 `http_proxy/https_proxy=127.0.0.1:45016`，
  否则本地请求被代理转发，报 "upstream connect failed / 目标计算机积极拒绝"。
- **启动后端 MUST `unset SERVER__PORT`**：沙箱注入 `SERVER__PORT=39528`，经 Spring relaxed binding
  覆盖 `server.port`，表现为「端口 39528 已被占用」启动失败。
- **长驻服务须 `run_in_background=true`**：Bash 工具内 `nohup ... &` 起的进程会随命令结束被回收；
  前端 dev（:5174）与后端（:8080）已分别由用户/工具常驻，PID 会变，用 `netstat -ano | grep :8080` 现查。
- **重建 jar 前先停后端**：旧 `target/campus-life.jar` 被运行进程占用会导致 `maven clean` 失败
  （Failed to delete campus-life.jar）。顺序：停进程 → clean package → 重启。
- 可复用构建脚本：`tools/build-backend.sh`（unset SERVER__PORT/代理 + JDK21 引导 classworlds 跑 Maven 离线构建）。
- MySQL 客户端：`/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe`（root/123456，库 `campus_life`）。

## 关于 DB 现状的更正（覆盖上文 #010 记录）

上文「用户表完全隔离拆分已整体回滚、现状=单 sys_user 表」**已过期**。
实际现状：会话 #015（2026-09-20 15:10）已重新落地拆分，`campus_life` = 59 表，
身份表为 `student`(2) / `teacher`(1) / `admin`(1)，`sys_user` 已不存在；
业务表按角色拆为 `student_*` / `teacher_*`。三表主键各自自增存在撞号，管理端接口须始终带 `userType` 消歧。

## admin-web 现状（会话 #017 后，2026-09-20 18:45）

结构：`src/{api,router,stores,layout,views,utils}`，4 个页面 —— Login / Dashboard / UserManage / NewsManage。
技术：Vue 3 + Vite 5 + Element Plus 2.14.5（**无 echarts 等图表库**，图表一律用零依赖 SVG/CSS 手写）。

管理端可用接口（前缀 `/api/admin`，全部经 `AdminGuard` 校验管理员）：
- 用户：`GET /users`(keyword/userType/status)、`GET /users/export`(CSV+BOM)、`GET /users/{id}`、
  `PUT /users/{id}`(编辑资料，不含账号/密码)、`DELETE /users/{id}`(逻辑删除)、
  `PUT /users/batch/status`(必带 userType)、`PUT /users/{id}/password`、`PUT /users/{id}/status`、
  `POST /users/import`、`GET /users/stats`
- 统计：`GET /stats/business`（校园卡/借阅/缴费/失物/活动/请假/座位/资源 + 近 6 月零填充趋势 + 借阅排行）
- 公告：`GET /news`、`GET /news/categories`、`GET /news/{id}`、`POST /news`、`PUT /news/{id}`、
  `PUT /news/{id}/status`、`DELETE /news/{id}`

## 后端关键约定（新增，务必遵守）

- **`/news/**` 在 `WebMvcConfig` 中已全局免鉴权**（公开浏览）。任何公告写接口都必须挂 `/admin/news/**`，
  绝不能直接扩展 `/news/**`。
- 统计/聚合查询跨拆分表时必须 UNION ALL 合并 `student_*` + `teacher_*`，且一律带 `deleted = 0`
  （逻辑删除语义，与 MyBatis-Plus 及 App 端列表保持一致）。
- `mapper/AdminStatsMapper.java` 用 `@Select` 返回 `Map`，**列别名必须写 camelCase**
  （避免受 `map-underscore-to-camel-case: true` 影响）；聚合列名为 MySQL 关键字时用反引号（如 `` `value` ``）。
- 管理员校统一走 `service/AdminGuard.java`（`@Component`），不要再各自实现 checkAdmin。
- `LocalDateTime` 经 Jackson 默认以 ISO（`2026-07-14T13:04:10`）返回；前端在 `src/utils/format.js`
  的 `formatTime()` 里做展示层格式化。**不要改后端全局序列化**，会波及 App 端解析。
- `admin_operation_log` 表已存在（admin_id/username/module/operation/method/params/ip/result/error_msg/cost_time/create_time，0 行）
  但无实体与接口；若要做「操作日志」可直接复用该表，无需建表。

## 操作日志（会话 #018 已落地，2026-09-20 19:05）

- 复用 `admin_operation_log`，**未建表**。注意该表**没有 deleted 列**，`AdminOperationLog` 实体
  不继承 `BaseEntity`（否则会带上 @TableLogic 报错），删除按时间清理而非软删。
- 采用 **AOP 切面 + `@AdminOperation(module, desc)`**（`aspect/AdminOperationLogAspect`），
  注解打在 **Controller 写方法**上（现存 12 处）。选 AOP 的关键原因：业务异常被
  `GlobalExceptionHandler` 转成 HTTP 200 + 非 2xx code，但异常在到达处理器前仍穿过代理，
  **只有切面能准确判定成功/失败**；拦截器会把业务失败误记成成功。
- 参数落库前对 password/secret/token/credential 键**脱敏为 `***`**，并截断 1000 字符；
  采集与写库全程 try/catch，日志失败绝不影响业务。
- 查询/清理接口：`GET /api/admin/logs`（keyword/module/result/startTime/endTime）、
  `GET /api/admin/logs/modules`、`DELETE /api/admin/logs?before=...` 或 `?all=true`（必须二选一，否则 400）。
  清理动作本身也会被记录，审计链不断。
- 新增依赖 `org.aspectj:aspectjweaver:1.9.22.1`（本地 m2 已缓存，离线可构建；
  spring-aop 随 spring-context 传递引入，**不要**加 spring-boot-starter-aop，该版本本地未缓存）。

## 进程操作铁律（会话 #017 误杀事故的教训）

停止 8080 后端时，**禁止**用 `netstat | awk '{print $NF}'` 直接取 PID —— [::]:8080 行与
0.0.0.0:8080 行可能给出不同 PID，且极易误杀同机的前端 dev（node）。正确做法：
先 `netstat -ano | grep LISTENING | grep :8080` 看全部行，再用
`cmd.exe /c "tasklist /FI \"PID eq <PID>\" /FO CSV /NH"` **确认进程名是 java.exe** 后再 taskkill。

## 版本控制约定（会话 #019 起，2026-09-20 19:19）

- 开发主干 = 本地 `develop`，推送目标 = 远端 **`gitee`**
  （`https://gitee.com/C-HaoXuan/graduation_-project_-workspace`，账号凭据已由 Windows 凭据管理器缓存，
  推送免交互）。`origin` 指向 GitHub（`ChxSkr/graduation-project`），当前不是推送目标。
- `codex/user-table-split-refactor` 已废弃（与 develop 同点、远端无此分支），可 `git branch -d` 删除。
- 推送前必查远端分支：`git ls-remote --heads gitee`（只应有 `develop` / `master`）。
- `.gitignore` 必须覆盖 `tools/jdk*/`、`tools/apache-maven-*/`（工具链发行版不入库；
  **注意实际目录名是 `apache-maven-3.9.6`，`tools/maven*/` 匹配不到**）。
- 提交粒度=按模块；后端「拆分重构」与「管理端功能」在同一批改动中**互相引用**
  （`SysUserServiceImpl`→`AdminGuard`、`AdminController`→`IdentityService`），
  按语义拆分会导致中间 commit 不可独立编译，仅 HEAD 可构建。
- **未处理风险**：`campus-backend/src/main/resources/application.yml`（数据库口令）、
  `reset_pwd.sql`、`db-backup/backup_before_split.sql`（含 BCrypt 密码哈希）均已在版本库中并推送至远端；
  仓库若为公开，须转私有或改用环境变量注入并清理历史。
- **两个 `master` 不是一回事，勿混淆**：
  - 本地 `master`(03acc94) 是 develop 的**祖先**（rev-list `0 / 11`），合并只会 fast-forward；
  - `gitee/master` 曾是**分叉**（共同祖先 `ff9a443`，独有提交 `2 / 8`），
    于 **会话 #021 合并解决**（`e76e7a4` 并入 develop），并于 **会话 #022 快进同步**
    （`git push gitee develop:master`）→ 现 **gitee 的 develop 与 master 同为 `0afea8a`，完全同点、无分叉**。
  - 本地 `master` 追踪 `origin/master`（GitHub），与 `gitee/master` 是不同分支；现状约定
    **以 `develop` 作为唯一开发与推送分支**，本地 master 不参与 gitee 同步。
- 曾经的唯一冲突文件是 `操作记录.txt`（modify/delete：gitee 网页删除 vs 本地修改）。
  用户**决定保留并继续维护**该文件，故取 develop 版本，**不要**把它加入 .gitignore。
  它（537 行）与 `开发日志.md` 职责重叠，属历史遗留。
- **禁止在 gitee 网页端直接编辑/删除文件** —— 曾因此产生分叉冲突，一律走本地提交后推送。
- **`操作记录.txt` 与 `开发日志.md` 均属跟踪文件**，修改后应随代码一并提交，
  且执行 `git merge` 前必须让工作区干净（先提交未落盘的日志/记忆）。
- **分析远端分支前 MUST 先 `git fetch --prune`** —— 本地 remote-tracking ref 会过期
  （曾缓存 gitee/master=2510a85，实际已是 b6f17ab），否则拓扑判断全错。
- 诊断合并冲突用 `git merge-tree --write-tree --name-only <A> <B>`：无副作用，不动工作区即可列出冲突清单。
