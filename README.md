# 校园智慧生活平台（Graduation Project）

#### 介绍

面向高校师生的「校园智慧生活」一体化平台，包含三个子系统：

- **学生端 App**（`MyApplication`）：基于 HarmonyOS NEXT（API 24）的 ArkTS 多模块应用，覆盖校园卡、课表、资讯、失物招领、校园生活、教务学习等场景。
- **后端服务**（`campus-backend`）：基于 Spring Boot 3 + MyBatis-Plus + MySQL + JWT 的 RESTful API 服务，统一响应、JWT 鉴权、角色权限（学生/教师/管理员）。
- **管理后台**（`admin-web`）：基于 Vue 3 + Element Plus 的 Web 管理端，支持管理员登录、用户批量导入、重置密码、启用/禁用账号与数据统计。

账号由管理员统一开通，学生首次登录须强制修改初始密码。

#### 软件架构

```
┌─────────────────┐      ┌──────────────────┐      ┌─────────────────┐
│  学生端 App       │      │   管理后台 admin-web │      │  教师/其他端      │
│  HarmonyOS NEXT │      │   Vue 3 + Element │      │  （预留）         │
│  ArkTS 多模块    │      │   Plus            │      │                 │
└────────┬────────┘      └────────┬─────────┘      └────────┬────────┘
         │        HTTP / JSON（RESTful API）                │
         └────────────────────────┬─────────────────────────┘
                                  ▼
                     ┌─────────────────────────┐
                     │   campus-backend 后端服务  │
                     │  Spring Boot 3 + MyBatis-│
                     │  Plus + JWT（/api）        │
                     └────────────┬────────────┘
                                  ▼
                     ┌─────────────────────────┐
                     │   MySQL 8（campus_life）  │
                     └─────────────────────────┘
```

- 后端统一前缀 `/api`，非公开接口通过 `Authorization: Bearer <token>` 鉴权；
- 角色体系：`STUDENT` / `TEACHER` / `ADMIN`，管理端接口由 `ADMIN` 角色独占；
- 可选中间件（`docker-compose.yml`）：Redis 缓存、MinIO 对象存储，RocketMQ / Elasticsearch 预留二期。

#### 目录结构

```
Graduation_Project_Workspace/
├── MyApplication/                    # 学生端 App（HarmonyOS NEXT，多模块 HAR）
│   ├── common/                       # 公共模块：组件 / 常量 / 网络 / 路由 / 模型
│   ├── features/                     # 业务模块：auth / home / news / schedule / card /
│   │                                 #   lostfound / profile / settings / academics / campus / class
│   └── entry/                        # HAP 入口：EntryAbility + 主框架页 + 路由壳
├── campus-backend/                   # 后端服务（Spring Boot 3 + MyBatis-Plus + JWT）
│   └── src/main/
│       ├── java/com/campus/life/     # common / config / interceptor / controller / service
│       │                             #   / mapper / entity / dto / utils
│       └── resources/db/init.sql     # 数据库初始化脚本（建库建表 + 种子数据）
├── admin-web/                        # 管理后台（Vue 3 + Vite + Element Plus）
│   └── src/                          # api / router / stores / layout / views
├── docs/                             # 文档中心（详见下表）
│   ├── design/                       # 架构设计稿（HTML）+ 功能模块说明（功能模块new.md）
│   ├── guides/                       # 开发指南（HTML）、项目文件夹结构说明
│   ├── reports/                      # 中期答辩 PPT / 演示录制脚本 / 演示视频
│   ├── archive/                      # 历史归档：操作记录.txt
│   ├── sample-data/                  # 师生、课表、学生导入样例数据（CSV / JSON / SQL）
│   ├── data-flow/ er-diagram/        # 数据流图、E-R 图（SVG / PNG / mmd）
│   ├── function-structure/           # 功能结构图
│   ├── 模块流程图/                     # 分模块流程图
│   └── _shared/                      # HTML 文档共用资源（mermaid / 字体）
├── uploads/avatar/                   # 运行时产物：用户头像文件（已 gitignore，可通过 file.upload.avatar-dir 改路径）
├── docker-compose.yml                # MySQL / Redis / MinIO 等编排（RocketMQ / ES 二期预留）
├── docker/mysql-init/                # 容器初始化 SQL（首次启动导入 campus_life 全量结构与数据）
├── db-backup/                        # 数据库恢复用 SQL 备份（运维资产，保留）
├── tools/                            # 本地工具链（JDK / Maven）与重置、校验脚本
├── 启动后端.bat                        # 后端一键启动入口（以 %~dp0 作为仓库根，须留在根目录）
├── log/                              # 开发日志轮转归档（只读）
└── 开发日志.md / README.md / README.en.md
```

#### 技术栈

| 子系统 | 技术选型 |
|--------|---------|
| 学生端 App | HarmonyOS NEXT（API 24 / 6.1.1）、ArkTS、多模块 HAR 分层架构 |
| 后端服务 | Spring Boot 3.2.5、Java 17、MyBatis-Plus 3.5.5、MySQL 8、Druid、JWT（jjwt 0.12.5）、BCrypt |
| 管理后台 | Vue 3、Vite 5、vue-router 4、Element Plus 2.7 |

#### 功能模块

| 端 | 模块 | 说明 |
|----|------|------|
| App | 认证 | 欢迎页 / 登录 / 首次登录强制改密 |
| App | 首页 | 校园卡概览 / 今日课程 / 快捷入口 / 资讯预览 |
| App | 校园卡 | 卡面余额 / 充值 / 消费记录 / 挂失 |
| App | 课表 | 周课表 / 课程详情 / 调课申请（教师） |
| App | 班级 | 我的班级 / 同班同学（脱敏） / 我的教学班级 / 班级学生名单 |
| App | 校园资讯 | 资讯列表 / 分类 / 详情 / 校园活动（与资讯同页分段切换） |
| App | 失物招领 | 列表 / 详情 / 发布 / 我的发布 |
| App | 校园生活 | 社团 / 校园广场（动态发布（可选匿名）/ 内容与话题搜索 / 点赞 / 评论 / 删除） / 消息 |
| App | 教务学习 | 成绩 / 考试 / 图书馆 / 校历 |
| App | 个人中心 | 资料展示 / 编辑资料 / 头像上传（相册选图，服务端存储） |
| App | 设置 | 通用设置 / 账号绑定 |
| 管理后台 | 用户管理 | 分页列表 / 搜索 / 批量导入 / 重置密码 / 启用禁用 |
| 管理后台 | 课表管理 | 按班级导入课表 / 班级课表查询 / 调课审批 |
| 管理后台 | 班级管理 | 班级增删改查 / 学生名单 / 学生分班与移出 |
| 管理后台 | 校园广场 | 动态分页列表（关键词 / 匿名筛选 / 学生教师切换）/ 动态详情（含配图与评论，展示匿名帖的真实作者） |
| 管理后台 | 仪表盘 | 用户统计总览（总数 / 角色分布 / 今日新增） |

#### 安装教程

**1. 数据库初始化**

```bash
mysql -u root -p < campus-backend/src/main/resources/db/init.sql
```

脚本自动创建 `campus_life` 库与全部数据表，并写入种子数据（测试用户、管理员、课程、校园卡、资讯、失物招领等）。

> 增量脚本：班级模块的建表与回填见 `campus-backend/src/main/resources/db/class_module_v5.sql`
> （新建 `class_info`，为 `student` / `teacher_course` 增加 `class_id` 并由既有 `grade`+`major`、`class_name` 回填），
> 在已有库上执行：`mysql -u root -p campus_life < campus-backend/src/main/resources/db/class_module_v5.sql`。

**2. 启动后端服务**

```bash
cd campus-backend
mvn spring-boot:run
# 或打包运行：mvn clean package -DskipTests && java -jar target/campus-life.jar
```

服务默认监听 `http://localhost:8080/api`。如需修改数据库连接，编辑 `src/main/resources/application-dev.yml`。

> **头像存储**：上传的头像写入 `file.upload.avatar-dir`（默认 `./uploads/avatar`，相对后端启动目录），
> 通过 `GET /api/uploads/avatar/{文件名}` 无鉴权访问。生产部署建议用绝对路径覆盖该配置，并把目录挂为独立数据卷。
>
> **接口冒烟**：`bash campus-backend/tools/verify_avatar_api.sh`（头像上传 17 条断言，含负例与数据自复位）。

**3. 启动管理后台**

```bash
cd admin-web
npm install
npm run dev        # http://localhost:5174（/api 已代理至 8080）
```

**4. 运行学生端 App**

用 DevEco Studio 打开 `MyApplication/`，连接模拟器/真机后运行；命令行构建：

```bash
hvigorw assembleHap -p product=default --no-daemon
```

真机调试需将后端地址改为局域网 IP（`common/src/main/ets/network/ApiConfig.ets` 中的 `BASE_URL`）。

#### 使用说明

1. 学生账号由管理员在管理后台批量导入，或使用种子数据账号登录；
2. 管理员账号（种子数据）：`admin` / `123456`，首次登录后建议立即修改密码；
3. 学生/教师首次登录须强制修改初始密码后方可进入主界面；
4. 管理后台功能：用户批量导入（CSV 粘贴）、重置密码、启用/禁用账号、按班级导入课表、调课审批、班级管理（分班/名单）、数据统计概览；
5. 班级：学生可在「我的 - 校园服务 - 我的班级」查看本班信息与同班同学（联系方式脱敏）；教师可在「我的 - 教学服务 - 我的教学班级」查看所教班级及学生名单。

#### 默认账号

| 账号 | 密码 | 角色 | 说明 |
|------|------|------|------|
| admin | 123456 | 管理员 | 管理后台登录账号 |
| 2021001001 | 123456 | 学生 | 张三（种子数据，2021级软件工程） |
| 2021001002 | 123456 | 学生 | 李四（种子数据，2021级计算机科学与技术） |
| t001 | 123456 | 教师 | 王老师（种子数据，任教 2021级软件工程 / 2021级计科1班） |

#### 参与贡献

1. Fork 本仓库
2. 新建 Feat_xxx 分支
3. 提交代码
4. 新建 Pull Request

#### 说明

- App 图标使用 [Bootstrap Icons](https://icons.getbootstrap.com/)（MIT License），矢量图标资源位于 `MyApplication/common/src/main/resources/base/media/ic_*.svg`；
- 详细开发记录见 [开发日志.md](开发日志.md) 与 `log/` 归档；架构设计见 [docs/design/campus-app-architecture-design.html](docs/design/campus-app-architecture-design.html)，开发指南见 [docs/guides/harmonyos-campus-app-guide.html](docs/guides/harmonyos-campus-app-guide.html)，目录逐层说明见 [docs/guides/项目文件夹结构.md](docs/guides/项目文件夹结构.md)。
