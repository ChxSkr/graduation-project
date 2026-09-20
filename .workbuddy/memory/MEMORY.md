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
