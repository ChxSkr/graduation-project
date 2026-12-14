# 智慧校园 APP 功能模块与实现状态（代码核对版）

> **核对时间**：2026-12-11
> **核对范围**：`campus-backend`（Spring Boot）、`admin-web`（Vue 3）、`MyApplication`（HarmonyOS ArkTS）
> **核对方法**：逐个 controller → service → 实体/表 → 管理后台视图/路由 → App 页面/API 调用，以「页面上点得到 + 实际发出 HTTP 请求 + 后端落到数据库」为准；无对应代码的条目一律标为未实现。
> **结论速览**：实际实现集中在「认证 / 校园卡（不含 NFC）/ 课表与调课 / 资讯 / 社团与校园广场 / 失物招领 / 请假（辅导员审批）/ 作业（教师侧）/ 班级 / 个人中心 / AI 助手」；**成绩、考试、校历、学分、选课、图书馆业务、考勤、消息中心**在 App 端为硬编码演示页或空入口，其中部分后端接口已具备但 App 未接入；**第二课堂、校内地图、评论收藏、推送设置、登录设备、意见反馈**无任何代码（仅数据库历史建表）。

## 状态图例（全文统一）

| 状态 | 判定口径 |
|------|---------|
| **已联调** | 页面可用，数据来自后端接口并落库；或纯本地静态页/本地持久化设置（已在说明中标注「本地」） |
| **演示数据** | 页面可进入、可交互，但内容为前端硬编码或本地生成，不请求后端（后端即便有接口也未接入） |
| **未实现** | 无页面入口，或仅有 `showToast('功能开发中')` 占位，或后端无接口/仅有历史建表 |

## 总览

| 端 | 核对功能点 | 已联调 | 演示数据 | 未实现 |
|----|-----------|--------|---------|--------|
| 学生端 App | 120 | 53 | 18 | 49 |
| 教师端 App | 26 | 13 | 1 | 12 |
| 管理后台 Web | 46 | 32 | 0 | 14 |
| **合计** | **192** | **98** | **19** | **75** |

后端接口实况：**26 个 Controller / 125 个接口**（详见第四节）；代码中通过实体映射的数据表 **45 张**（详见第五节）。

---

# 一、学生端 App 功能模块

## 1. 认证与启动

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 欢迎页 | 已联调 | `features/auth/.../WelcomePage`，纯本地页面 |
| 登录（学生 / 教师身份切换） | 已联调 | `POST /api/auth/login`；JWT + 角色返回 |
| 首次登录强制改密 | 已联调 | 后端返回 `mustChangePassword`，`ChangeFirstPasswordPage` → `PUT /api/user/password` |

## 2. 首页

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 用户问候与身份信息 | 已联调 | `GET /api/user/info` |
| 校园卡余额卡片 | 已联调 | `GET /api/card/info` |
| 今日课程 | 已联调 | `GET /api/course/listByDay` |
| 资讯 / 公告预览 | 已联调 | `GET /api/news/latest`（校园 / 通知两类） |
| 快捷入口（校园卡、课表、成绩、图书馆、学习、消息、社团、更多） | 已联调 | 8 个入口均可跳转；其中成绩 / 图书馆 / 消息为演示页或未接后端（见对应模块） |

## 3. 虚拟校园卡

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 卡面 | 余额与卡号展示 | 已联调 | `GET /api/card/info` |
| 卡管理 | 激活 | 已联调 | `POST /api/card/activate` |
| 卡管理 | 挂失 / 解挂 | 已联调 | `PUT /api/card/toggleLost` |
| 充值 | 在线充值（微信/支付宝/银行卡） | 已联调 | `POST /api/card/recharge`；三渠道仅作为入参标签写入流水描述，**未接真实支付网关** |
| 充值 | 充值记录 | 已联调 | `GET /api/card/records?type=recharge` |
| 消费 | 消费记录（全部/充值/消费筛选 + 按月分组） | 已联调 | `GET /api/card/records` |
| 消费 | 月度收支统计 | 已联调 | `GET /api/card/monthlySummary` |
| 支付 | 二维码付款码 | 演示数据 | 本地拼串 `CAMPUS-PAY|卡号|时间戳` 后用 `QRCode` 渲染，无后端付款码令牌、无扫码扣费链路 |
| 支付 | NFC 刷卡 | 未实现 | 点击提示「NFC 刷卡功能开发中」，无 NFC API / 终端对接 |
| 余额 | 余额预警 | 演示数据 | 阈值存本地 Preferences + 页面横幅，**不推送** |
| 缴费 | 水电费缴纳 | 已联调 | `POST /api/payments` + `POST /api/payments/{id}/complete`；水费 / 电费自填金额，无公摊明细、无真实支付 |
| 消费 | 消费趋势图 / 占比饼图 | 未实现 | 仅三个统计数字，无图表 |
| 消费 | 账单导出 | 未实现 | 无入口 |
| 支付 | 食堂 / 超市 / 门禁消费扣款 | 未实现 | 后端有 `POST /api/card/consume`，但 App 无任何调用入口 |

## 4. 教务与课表

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 课表 | 周课表（周切换、今日高亮） | 已联调 | `GET /api/course/listByWeek`；数据来自 `student_course` / `teacher_course`（管理员导入），**非学校教务系统对接** |
| 课表 | 课程详情（教师、教室、学分） | 已联调 | `GET /api/course/{id}` |
| 课表 | 调课申请（仅教师） | 已联调 | `POST /api/course/change/apply` |
| 课表 | 我的调课记录 | 已联调 | `GET /api/course/change/my` |
| 课表 | 教室占用 / 空闲自习室查询 | 未实现 | 无接口、无页面（`classroom` 表无实体无代码） |
| 课表 | 课前推送提醒 | 未实现 | 无推送通道 |
| 成绩 | 各学期成绩列表 | 演示数据 | `academics/GradePage` 硬编码 2 个学期 13 条成绩；**无成绩接口**（`student_grade` 表有表无代码） |
| 成绩 | GPA / 加权平均分 | 演示数据 | 页面内对上述硬编码数据计算 |
| 成绩 | 专业排名 / 成绩趋势 / 挂科预警 | 未实现 | 无 |
| 学分 | 学分统计 / 毕业要求 / 学分推荐 | 未实现 | 无 |
| 选课 | 课程浏览 / 正选 / 退课 / 冲突检测 | 未实现 | 无 |
| 考试 | 考试安排 | 演示数据 | `ExamPage` 硬编码 6 条 |
| 考试 | 考场与座位号 | 演示数据 | 同上（座位号为硬编码字段） |
| 校历 | 学年校历与重要节点 | 演示数据 | `CalendarPage` 硬编码「2024-2025 第二学期」时间线；`school_calendar` 表无代码 |
| 考试 | 考前提醒 | 未实现 | 无 |

## 5. 校园资讯

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 公告 | 分页列表 / 分类 / 关键词搜索 | 已联调 | `GET /api/news/page`、`GET /api/news/categories` |
| 公告 | 资讯详情 | 已联调 | `GET /api/news/{id}` |
| 公告 | 首页最新资讯 | 已联调 | `GET /api/news/latest` |
| 活动 | 校园活动列表（与资讯同页分段） | 演示数据 | `ActivityList.ets` 硬编码 6 条；后端 `/api/activities` 已具备但 App 未调用 |
| 活动 | 活动报名 / 取消报名 | 未实现 | App 无入口（后端接口存在） |
| 公告 | 置顶 / 重要标记 | 未实现 | `news` 表无置顶字段 |
| 公告 | 附件下载 | 未实现 | `news` 表无附件字段 |
| 互动 | 评论 / 点赞 | 未实现 | 详情页点击提示「评论功能开发中」 |
| 互动 | 分享到第三方 | 未实现 | 提示「分享功能开发中」 |
| 互动 | 收藏 | 未实现 | 无（`student_news_favorite` 有表无代码） |
| 公示 | 处分公示 / 申诉通道 | 未实现 | 无 |
| 地图 | 校园 2D/3D 地图、建筑导览、食堂排队等实时信息 | 未实现 | 无 |

## 6. 图书馆

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 首页 | 8 个功能入口（检索/借阅/座位/导览/文献/新书/到期/统计） | 演示数据 | `LibraryPage` 入口点击提示「功能开发中」，页面本身为静态壳 |
| 阅读服务 | 新书推荐 | 演示数据 | 硬编码 5 本书 |
| 借阅 | 到期提醒 | 演示数据 | 硬编码 3 条 |
| 图书查询 | 馆藏检索 / 图书详情 | 未实现 | App 未接入；后端 `GET /api/books`、`/api/books/{id}` 已实现 |
| 借阅 | 借书 / 还书 / 我的借阅 | 未实现 | App 未接入；后端 `POST /api/books/{id}/borrow`、`POST /api/books/{id}/return`、`GET /api/books/my/borrows` 已实现 |
| 借阅 | 续借 / 预约已借出图书 | 未实现 | 后端亦无对应接口 |
| 座位 | 座位查询 / 在线预约 / 取消 | 未实现 | App 未接入；后端 `GET /api/seats/query`、`POST /api/seats/reserve`、`DELETE /api/seats/reserve/{id}`、`GET /api/seats/my/reservations` 已实现 |
| 座位 | 扫码签到 / 签退 / 违规记录 | 未实现 | 后端亦无 |
| 导览 | 楼层导览 | 未实现 | 仅入口占位 |
| 阅读服务 | 电子资源 / 读书活动 | 未实现 | 无 |

## 7. 学习管理

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 课程 | 我的课程（按课表聚合、教学进度） | 已联调 | `GET /api/course/list` 聚合展示 |
| 作业 | 作业列表（教师，按课程） | 已联调 | `GET /api/homework/course/{courseId}` |
| 作业 | 布置作业（教师） | 已联调 | `POST /api/homework` |
| 作业 | 学生在线提交 | 未实现 | App 无入口；后端 `POST /api/homework/{id}/submit` 已实现 |
| 作业 | 批改 / 评语 / 作业统计 | 未实现 | 后端无批改接口 |
| 作业 | 截止提醒 | 未实现 | 无推送 |
| 考勤 | 打卡签到（GPS / 二维码 / 手势） | 未实现 | App 无入口；后端 `POST /api/attendance/check-in` 仅校验 GPS 是否带定位，二维码/手势无实现 |
| 考勤 | 个人考勤记录 | 未实现 | App 无入口；后端 `GET /api/attendance/my` 已实现 |
| 请假 | 请假申请（学生） | 已联调 | `POST /api/leave/apply` + `GET /api/leave/my` |
| 请假 | 请假审批（辅导员，教师端入口） | 已联调 | `GET /api/leave/counselor/list` + `PUT /api/leave/{id}/review`（仅 `is_counselor=1` 可审批） |
| 请假 | 审批结果同步（课程教师只读，教师端入口） | 已联调 | `GET /api/leave/teacher/list` |
| 课程 | 课程公告 / 教学大纲 / 课程资料下载 | 未实现 | 无 |
| 互动 | 讨论区 | 未实现 | 学习页「讨论区」跳转校园广场，非课程讨论区 |
| 互动 | 随堂测验 / 课后练习 | 未实现 | 入口提示「功能开发中」 |
| 互动 | 答疑 | 未实现 | 入口提示「功能开发中」 |
| 统计 | 学习时长 / 资料访问统计 | 未实现 | 无 |

## 8. 校园社交

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 社团 | 社团列表 / 关键词 / 分类筛选 | 已联调 | `GET /api/clubs` |
| 社团 | 社团详情（简介、社长、指导教师、成员数） | 已联调 | `GET /api/clubs/{id}`；无成员名单 |
| 社团 | 申请加入 / 退出社团 | 已联调 | `POST /api/clubs/{id}/join`、`DELETE /api/clubs/{id}/leave`；加入申请由**社长**审批 |
| 社团 | 我的社团 / 社长审批入社申请 | 已联调 | `GET /api/clubs/my`、`PUT /api/clubs/{clubId}/join-request/{userId}/review` |
| 社团 | 创建社团申请（含指导教师搜索） | 已联调 | `POST /api/clubs/creation/apply`、`GET /api/clubs/teachers`、`GET /api/clubs/creation/my` |
| 社团 | 社团成员名单 / 社团活动动态 | 未实现 | 详情页不返回成员列表 |
| 广场 | 动态列表 / 关键词搜索 / 话题筛选 | 已联调 | `GET /api/post/list` |
| 广场 | 发布动态（≤500 字、≤3 图、话题、可选匿名） | 已联调 | `POST /api/post/publish`、`POST /api/post/image` |
| 广场 | 点赞 / 取消点赞 | 已联调 | `POST /api/post/{id}/like` |
| 广场 | 评论列表 / 发表评论 | 已联调 | `GET|POST /api/post/{id}/comments` |
| 广场 | 删除自己的动态 | 已联调 | `DELETE /api/post/{id}` |
| 广场 | 短视频 / 转发 / 私信 | 未实现 | 无 |
| 活动 | 活动发布 / 报名 / 电子门票 / 签到 / 回顾 | 未实现 | 后端 `/api/activities` 仅创建/列表/报名/取消；App 活动列表为演示数据；无门票与签到 |
| 第二课堂 | 学分查询 / 明细 / 自动发放 / 毕业要求 | 未实现 | 无（`student_second_class_credit` 有表无代码） |
| 失物招领 | 列表 / 分类 / 详情 | 已联调 | `GET /api/lostFound/list`、`GET /api/lostFound/detail/{id}` |
| 失物招领 | 发布寻物 / 招领（文字） | 已联调 | `POST /api/lostFound/publish` |
| 失物招领 | 我的发布 / 标记完成 / 删除 | 已联调 | `GET /api/lostFound/my`、`PUT /api/lostFound/complete/{id}`、`DELETE /api/lostFound/{id}` |
| 失物招领 | 发布图片上传 | 未实现 | 提示「图片上传功能开发中」 |
| 失物招领 | 线上认领确认流程 | 未实现 | 「联系」仅 toast 展示联系方式，认领靠线下 |

## 9. 消息通知

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 消息 | 消息列表（7 条） | 演示数据 | `MessagePage.initMockData()` 硬编码 |
| 消息 | 分类筛选（全部/系统/评论） | 演示数据 | 仅对硬编码数据过滤 |
| 消息 | 已读 / 未读切换 | 演示数据 | 仅本地状态 |
| 消息 | 全部已读 | 未实现 | App 未接 `PUT /api/messages/read-all` |
| 消息 | 删除消息 | 未实现 | App 未接 `DELETE /api/messages/{id}` |
| 设置 | 免打扰 / 分类推送开关 | 未实现 | 无接口、无表实体；设置页「通知开关」仅本地开关 |
| 互动 | 私信 | 未实现 | 无 |

> 后端 `GET /api/messages`、`PUT /api/messages/{id}/read`、`PUT /api/messages/read-all`、`DELETE /api/messages/{id}` 已实现，仅缺 App 接入。

## 10. 个人中心与设置

| 功能分类 | 功能点 | 状态 | 实现依据 / 说明 |
|---------|--------|------|----------------|
| 个人信息 | 资料展示（姓名/学号/学院/专业/年级） | 已联调 | `GET /api/user/info` |
| 个人信息 | 编辑资料 | 已联调 | `PUT /api/user/info` |
| 个人信息 | 头像上传（相册选图 → 服务端存储） | 已联调 | `POST /api/user/avatar` |
| 账号安全 | 修改密码 | 已联调 | `PUT /api/user/password` |
| 设置 | 深色模式（本地） | 已联调 | AppStorage + Preferences，无需接口 |
| 设置 | 通知开关 | 演示数据 | 仅本地开关，无推送与后端设置 |
| 设置 | 服务器地址切换（本地） | 已联调 | 本地保存并重设 `ApiConfig.BASE_URL` |
| 账号安全 | 手机绑定 | 演示数据 | 仅脱敏展示，点击提示「更换手机号功能开发中」 |
| 账号安全 | 邮箱 / 微信绑定 | 未实现 | 均提示开发中 |
| 账号安全 | 登录设备 / 远程下线 | 未实现 | 无（`student_login_device` 有表无代码） |
| 设置 | 隐私设置 | 未实现 | 无 |
| 设置 | 清除缓存（本地） | 已联调 | 清理本地缓存目录 |
| 帮助 | 使用帮助 | 演示数据 | 仅 toast |
| 帮助 | 意见反馈 | 未实现 | 提示「意见反馈功能开发中」（`student_feedback` 有表无代码） |
| 帮助 | 关于我们 | 演示数据 | 仅 toast 显示版本号 |
| 账号 | 退出登录 | 已联调 | 清理 Token / 本地用户态 |

## 11. AI 校园助手（旧文档未收录，已实现）

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 自然语言对话 | 已联调 | `POST /api/ai/chat`；后端对接智谱 GLM（`glm-4-flash`），需环境变量 `GLM_API_KEY`，未配置则不可用 |
| 真实数据查询（Function Calling） | 已联调 | 8 个工具：今日课程、本周课程、校园卡汇总、失物搜索、活动列表、图书搜索、空闲座位、未读消息数 |
| 历史会话 / 置顶 / 删除 | 已联调 | `GET /api/ai/conversations`、`GET /api/ai/conversations/{id}/messages`、`PUT /api/ai/conversations/{id}/pin`、`DELETE /api/ai/conversations/{id}` |

---

# 二、教师端 App 功能模块

教师端复用学生端部分页面，通过 `userType=TEACHER` 在服务端切换数据表（`teacher_*`）。

| 模块 | 功能点 | 状态 | 实现依据 / 说明 |
|------|--------|------|----------------|
| 工作台 | 今日授课 | 已联调 | `GET /api/course/listByDay` |
| 工作台 | 待审批请假数 | 已联调 | `GET /api/leave/teacher/list?status=pending` |
| 工作台 | 快捷入口（我的课表 / 作业管理 / 请假审批） | 已联调 | 切换底部 Tab |
| 工作台 | 成绩导入 | 未实现 | 提示「成绩导入功能待开放」 |
| 课表 | 授课课表 / 课程详情 | 已联调 | `GET /api/course/listByWeek`、`GET /api/course/{id}` |
| 课表 | 调课申请 / 调课记录 | 已联调 | `POST /api/course/change/apply`、`GET /api/course/change/my` |
| 课表 | 教室占用查询 | 未实现 | 无 |
| 作业 | 按课程查看作业 / 布置作业 | 已联调 | 同学生端第 7 节 |
| 作业 | 批改作业 / 作业统计 / 优秀作业 | 未实现 | 后端无批改接口 |
| 请假 | 辅导员审批（本人所带班级） | 已联调 | `is_counselor=1` 时可见「请假审批」 |
| 请假 | 课程教师只读查看同步副本 | 已联调 | 普通教师仅见只读副本，无审批按钮 |
| 班级 | 我的教学班级 | 已联调 | `GET /api/class/teacher/mine` |
| 班级 | 班级学生名单 | 已联调 | `GET /api/class/{id}/students` |
| 成绩 | 成绩录入 / 审核 / 分析 / 成绩单打印 | 未实现 | 无接口、无页面 |
| 考勤 | 发起打卡 / 考勤统计 / 请假以外的考勤审批 | 未实现 | 后端 `AttendanceController` 仅有学生签到与个人记录，无教师端接口 |
| 互动 | 讨论区管理 / 发布测验 / 答疑管理 | 未实现 | 无 |
| 评价 | 评教结果 / 教学督导 | 未实现 | 无 |
| 资讯 | 发布公告 / 校历 / 处分公示 / 评论审核 | 未实现 | 教师端 App 无资讯管理；发布公告由管理后台承担 |
| 活动 | 发布活动 / 活动审核 / 报名管理 | 未实现 | 无 |
| 学分 | 第二课堂学分认定 / 发放 / 统计 | 未实现 | 无 |
| 社团 | 指导社团 / 活动审批 | 未实现 | 无 |
| 校园卡 | 余额 / 充值 / 记录 / 挂失 / 水电缴费 | 已联调 | 与学生端共用 `CardPage`，服务端走 `teacher_*` 表 |
| 图书馆 | 借阅 / 座位 / 教学参考书 / 文献传递 | 未实现 | App 未接入；后端借还、座位接口已具备，教师专属功能无 |
| 个人中心 | 资料 / 编辑 / 头像 / 改密 / 账号绑定 / 设置 | 已联调 | `TeacherProfilePage` + `/api/user/*` |
| 消息 | 消息中心 | 演示数据 | 与学生端同一个硬编码 `MessagePage` |
| AI | 校园助手 | 已联调 | 同学生端 |

---

# 三、管理后台（Web 端）

技术：Vue 3 + Vite + Element Plus；登录复用 `POST /api/auth/login` 并校验 `ADMIN` 角色；接口前缀 `/api/admin/*`。

## 1. 仪表盘

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 账号统计卡片（用户总数 / 学生 / 教师 / 今日新增） | 已联调 | `GET /api/admin/users/stats` |
| 角色分布（学生 / 教师 / 管理员占比） | 已联调 | 同上 |
| 待首次改密 / 已禁用账号告警 | 已联调 | 同上（`pendingChangePwdCount`、`disabledCount`） |
| 校园卡累计充值 / 消费 / 净流入 | 已联调 | `GET /api/admin/stats/business` |
| 校园卡近 6 个月收支趋势 | 已联调 | 同上（SVG 手绘柱状图） |
| 业务看板（图书借阅、缴费、失物招领、活动、请假、资源） | 已联调 | 同上（`BusinessStatsVO` 六个统计分组） |

## 2. 用户管理

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 分页列表 + 关键词 / 角色 / 状态 / 学院 / 专业筛选 | 已联调 | `GET /api/admin/users` |
| 用户详情 | 已联调 | `GET /api/admin/users/{id}?userType=` |
| 编辑用户资料（含辅导员标记） | 已联调 | `PUT /api/admin/users/{id}` |
| 逻辑删除 | 已联调 | `DELETE /api/admin/users/{id}` |
| 重置密码（重置后须首次改密） | 已联调 | `PUT /api/admin/users/{id}/password` |
| 启用 / 禁用 | 已联调 | `PUT /api/admin/users/{id}/status` |
| 批量启用 / 禁用 | 已联调 | `PUT /api/admin/users/batch/status` |
| CSV 导出 | 已联调 | `GET /api/admin/users/export` |
| 批量导入（CSV 粘贴 → 解析预览 → 导入） | 已联调 | `POST /api/admin/users/import` |
| 单个新增用户 | 未实现 | 无界面（仅批量导入） |
| 角色管理 / 权限配置 | 未实现 | 无 |
| 数据字典 | 未实现 | 无 |

## 3. 公告管理

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 分页 + 分类 / 关键词 / 状态筛选 | 已联调 | `GET /api/admin/news` |
| 新增 / 编辑 / 预览 | 已联调 | `POST /api/admin/news`、`PUT /api/admin/news/{id}`（富文本编辑器） |
| 上架 / 下架 | 已联调 | `PUT /api/admin/news/{id}/status` |
| 删除 | 已联调 | `DELETE /api/admin/news/{id}` |
| 置顶 / 重要标记 | 未实现 | 表与接口均无 |
| 评论审核 / 回复 | 未实现 | 无 |
| 阅读量 / 发布量统计报表 | 未实现 | 仅列表明细，无统计接口 |

## 4. 课表管理

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 按班级导入课表（粘贴 CSV → 解析预览 → 导入） | 已联调 | `POST /api/admin/course/import`；先写教师课表再写学生课表并回填 `course_ref_id` |
| 班级课表查询 | 已联调 | `GET /api/admin/course/list` |
| 调课审批（通过 / 驳回） | 已联调 | `GET /api/admin/course/change/list`、`PUT /api/admin/course/change/{id}/review` |

## 5. 班级管理

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 班级增删改查 + 搜索 | 已联调 | `/api/admin/class` 系列（含 `GET /all`） |
| 班级学生名单 | 已联调 | `GET /api/admin/class/{id}/students` |
| 学生分班（候选人搜索 / 批量分配 / 移出） | 已联调 | `GET /{id}/candidates`、`POST /{id}/students`、`DELETE /{id}/students/{studentId}` |

## 6. 社团管理

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 社团列表查询 | 已联调 | `GET /api/admin/club/list`（只读） |
| 社团创建申请审核（通过 / 驳回） | 已联调 | `GET /api/admin/club/creation/list`、`PUT /api/admin/club/creation/{id}/review` |
| 社团信息编辑 / 成员管理 | 未实现 | 无 |
| 活动审核 | 未实现 | 管理后台无活动模块 |

## 7. 校园广场

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 动态分页（关键词 / 匿名筛选 / 学生·教师切换） | 已联调 | `GET /api/admin/post/list` |
| 动态详情（配图 + 评论，匿名帖显示真实作者） | 已联调 | `GET /api/admin/post/{id}` |
| 动态 / 评论删除（内容治理） | 未实现 | 仅有查询接口 |

## 8. 操作日志

| 功能点 | 状态 | 实现依据 / 说明 |
|--------|------|----------------|
| 分页 + 关键词 / 模块 / 结果 / 时间范围筛选 | 已联调 | `GET /api/admin/logs`、`GET /api/admin/logs/modules`；日志由 `@AdminOperation` + AOP 切面写入 |
| 日志详情（参数、错误、耗时） | 已联调 | 列表行内详情抽屉 |
| 清理日志（按时间 / 全部，仅内置 `admin` 账号可操作） | 已联调 | `DELETE /api/admin/logs`；前端以 `account === 'admin'` 判定 |

## 9. 管理后台未覆盖的业务

| 功能点 | 状态 | 说明 |
|--------|------|------|
| 图书馆（图书 / 借阅 / 座位）管理 | 未实现 | 后端仅有学生/教师侧接口，无管理端 |
| 缴费 / 校园卡流水管理 | 未实现 | 仅仪表盘聚合展示 |
| 成绩 / 考试 / 校历维护 | 未实现 | 无接口 |
| 消息 / 通知群发 | 未实现 | 无 |
| 舆情评论审核 | 未实现 | 无 |

---

# 四、后端接口清单（26 个 Controller / 125 个接口）

> 统一前缀 `/api`；除 `/auth/login`、`/news/**` 外均需 `Authorization: Bearer <token>`。

| Controller | 接口 |
|-----------|------|
| AuthController | `POST /auth/login` |
| UserController | `GET /user/info`、`PUT /user/info`、`POST /user/avatar`、`PUT /user/password` |
| CampusCardController | `GET /card/info`、`POST /card/activate`、`POST /card/recharge`、`POST /card/consume`、`PUT /card/toggleLost`、`GET /card/records`、`GET /card/monthlySummary` |
| PaymentController | `POST /payments`、`GET /payments`、`POST /payments/{id}/complete` |
| CourseController | `GET /course/list`、`GET /course/listByDay`、`GET /course/listByWeek`、`GET /course/{id}` |
| CourseChangeController | `POST /course/change/apply`、`GET /course/change/my` |
| ClassController | `GET /class/my`、`GET /class/my/students`、`GET /class/teacher/mine`、`GET /class/{id}/students` |
| NewsController | `GET /news/page`、`GET /news/categories`、`GET /news/{id}`、`GET /news/latest` |
| BookController | `GET /books`、`GET /books/{id}`、`POST /books/{id}/borrow`、`POST /books/{id}/return`、`GET /books/my/borrows` |
| SeatController | `GET /seats/query`、`POST /seats/reserve`、`DELETE /seats/reserve/{id}`、`GET /seats/my/reservations` |
| HomeworkController | `POST /homework`、`GET /homework/course/{courseId}`、`POST /homework/{id}/submit`、`GET /homework/my/submissions` |
| AttendanceController | `POST /attendance/check-in`、`GET /attendance/my` |
| LeaveController | `POST /leave/apply`、`GET /leave/my`、`PUT /leave/{id}/review`、`GET /leave/counselor/list`、`GET /leave/teacher/list` |
| LostFoundController | `GET /lostFound/list`、`GET /lostFound/my`、`GET /lostFound/detail/{id}`、`POST /lostFound/publish`、`PUT /lostFound/complete/{id}`、`DELETE /lostFound/{id}` |
| ClubController | `GET /clubs`、`GET /clubs/{id}`、`GET /clubs/teachers`、`POST /clubs/creation/apply`、`GET /clubs/creation/my`、`POST /clubs/{id}/join`、`GET /clubs/my`、`PUT /clubs/{clubId}/join-request/{userId}/review`、`DELETE /clubs/{id}/leave` |
| ActivityController | `POST /activities`、`GET /activities`、`POST /activities/{id}/register`、`DELETE /activities/{id}/register` |
| PostController | `GET /post/list`、`GET /post/my`、`POST /post/publish`、`POST /post/image`、`DELETE /post/{id}`、`POST /post/{id}/like`、`GET /post/{id}/comments`、`POST /post/{id}/comments` |
| MessageController | `GET /messages`、`PUT /messages/{id}/read`、`PUT /messages/read-all`、`DELETE /messages/{id}` |
| AiChatController | `POST /ai/chat`、`GET /ai/conversations`、`GET /ai/conversations/{id}/messages`、`PUT /ai/conversations/{id}/pin`、`DELETE /ai/conversations/{id}` |
| AdminController | `GET /admin/users`、`GET /admin/users/export`、`GET /admin/users/{id}`、`PUT /admin/users/{id}`、`DELETE /admin/users/{id}`、`POST /admin/users/import`、`PUT /admin/users/{id}/password`、`PUT /admin/users/{id}/status`、`PUT /admin/users/batch/status`、`GET /admin/users/stats`、`GET /admin/stats/business` |
| AdminCourseController | `POST /admin/course/import`、`GET /admin/course/list`、`GET /admin/course/change/list`、`PUT /admin/course/change/{id}/review` |
| AdminClassController | `GET /admin/class`、`GET /admin/class/all`、`GET /admin/class/{id}`、`POST /admin/class`、`PUT /admin/class/{id}`、`DELETE /admin/class/{id}`、`GET /admin/class/{id}/students`、`GET /admin/class/{id}/candidates`、`POST /admin/class/{id}/students`、`DELETE /admin/class/{id}/students/{studentId}` |
| AdminNewsController | `GET /admin/news`、`GET /admin/news/categories`、`GET /admin/news/{id}`、`POST /admin/news`、`PUT /admin/news/{id}`、`PUT /admin/news/{id}/status`、`DELETE /admin/news/{id}` |
| AdminClubController | `GET /admin/club/list`、`GET /admin/club/creation/list`、`PUT /admin/club/creation/{id}/review` |
| AdminPostController | `GET /admin/post/list`、`GET /admin/post/{id}` |
| AdminLogController | `GET /admin/logs`、`GET /admin/logs/modules`、`DELETE /admin/logs` |

---

# 五、数据层实况

## 1. 代码实际使用的表（45 张，均有实体映射）

| 分组 | 表 |
|------|-----|
| 身份 | `student`、`teacher`、`admin` |
| 校园卡与缴费 | `student_campus_card`、`teacher_campus_card`、`student_card_record`、`teacher_card_record`、`student_payment`、`teacher_payment` |
| 教务 | `student_course`、`teacher_course`、`course_change_request`、`class_info` |
| 资讯 | `news`、`news_category` |
| 图书馆 | `book`、`student_borrow_record`、`teacher_borrow_record`、`library_seat`、`student_seat_reservation`、`teacher_seat_reservation` |
| 学习 | `teacher_homework`、`student_homework_submission`、`student_attendance`、`student_leave_application` |
| 社交 | `club`、`club_creation_request`、`student_club_member`、`teacher_club_member`、`activity`、`student_activity_registration`、`teacher_activity_registration` |
| 广场与失物 | `student_post`、`teacher_post`、`student_post_comment`、`teacher_post_comment`、`student_post_like`、`teacher_post_like`、`student_lost_found`、`teacher_lost_found` |
| 消息 | `student_message`、`teacher_message` |
| AI | `chat_conversation`、`chat_message` |
| 审计 | `admin_operation_log` |

## 2. 有表但无任何后端代码（旧文档据此写成"已实现"，实际未实现）

`student_grade`、`teacher_grade`、`student_exam_seat`、`student_news_comment`、`teacher_news_comment`、`student_news_favorite`、`teacher_news_favorite`、`student_message_setting`、`teacher_message_setting`、`student_second_class_credit`、`teacher_second_class_credit`、`student_login_device`、`teacher_login_device`、`student_feedback`、`teacher_feedback`、`teacher_study_course`、`student_study_course_member`、`teacher_course_material`、`course_catalog`、`school_calendar`、`exam`、`classroom` 等迁移脚本遗留表。

---

# 六、相对旧版《功能模块new.md》的差异清单（改前 → 改后）

## A. 描述夸大 / 与代码不符（需要改正）

| # | 旧版描述 | 实际实现（改后） |
|---|---------|-----------------|
| 1 | 虚拟卡支持 NFC 刷卡支付（食堂/超市/门禁） | **未实现**，点击仅 toast「NFC 刷卡功能开发中」 |
| 2 | 二维码支付支持扫码枪/摄像头扫码扣费 | **演示数据**，本地拼串生成付款码图片，无令牌/无扣费接口 |
| 3 | 在线充值支持微信、支付宝、银行卡多渠道 | 渠道仅为前端标签并写入流水描述，**无第三方支付网关**（接口本身已联调） |
| 4 | 消费记录支持按日/周/月查看 + 时间筛选 | 实际仅「全部/充值/消费」类型筛选 + 按月分组，**无时间区间筛选** |
| 5 | 消费分析含趋势图、占比饼图 | **未实现**，仅本月充值/消费/余额 3 个数字 |
| 6 | 账单导出（报销/存档） | **未实现** |
| 7 | 余额低于阈值推送提醒 | **演示数据**，本地阈值 + 页面横幅，无推送 |
| 8 | 水电费缴纳含公摊费用明细 | 仅水费/电费自填金额，调用 `/payments` 后立即 complete，**无明细、无真实支付** |
| 9 | 对接学校教务系统 API | **无任何外部教务对接**，课表由管理员按班级导入到本库 |
| 10 | 教室查询 / 空闲自习室 | **未实现**（无接口无页面） |
| 11 | 课前课程提醒推送 | **未实现** |
| 12 | 成绩查询、GPA、专业排名、趋势、挂科预警 | 成绩页为**硬编码 2 学期 13 条**演示数据；无成绩接口；无排名/趋势/预警 |
| 13 | 学分统计、毕业要求、学分推荐 | **未实现** |
| 14 | 选课系统（浏览/正选/补选/退课/冲突检测） | **未实现** |
| 15 | 考试安排、考场、座位号、考试提醒 | 考试页**硬编码 6 条**（含座位号）；**无提醒** |
| 16 | 校历查询、重要节点标记 | 校历页**硬编码**「2024-2025 第二学期」7 个节点 |
| 17 | 公告附件下载 | **未实现**（`news` 无附件字段） |
| 18 | 重要公告置顶标红 | **未实现**（无置顶字段） |
| 19 | 处分公示查询、申诉通道 | **未实现** |
| 20 | 校园 2D/3D 地图、建筑导览、食堂排队/浴室状态 | **未实现** |
| 21 | 资讯评论、点赞、分享、收藏 | 评论/分享仅 toast「开发中」，**收藏无** |
| 22 | 图书馆馆藏检索、详情、扫码查书 | App **未接入**（页面入口全部 toast「功能开发中」）；后端检索/详情已具备 |
| 23 | 借阅记录、续借、预约借书、逾期提醒 | 借阅记录后端已有、App 未接；**续借/预约无接口**；无提醒 |
| 24 | 座位查询、在线选座、签到签退、违规记录 | 后端查询/预约/取消/我的预约已有、App 未接；**签到签退与违规无** |
| 25 | 图书馆楼层导览、电子资源、新书推荐、读书活动 | 仅「新书推荐/到期提醒」为**硬编码**，其余**未实现** |
| 26 | 学习管理含课程首页、课程资料 | 课程卡片来自真实课表；**公告/大纲/资料未实现**（「资料」入口跳图书馆页） |
| 27 | 打卡支持 GPS / 二维码 / 手势签到 | 后端仅校验 GPS 是否带定位，**二维码/手势无逻辑**；App **无入口** |
| 28 | 考勤记录查看 | 后端 `GET /attendance/my` 已有，**App 未接** |
| 29 | 作业在线提交、作业反馈、截止提醒 | 教师布置/列表已联调；学生提交**仅后端接口无入口**；**无批改接口**；无提醒 |
| 30 | 小组讨论、课堂测验、答疑、学习时长统计 | 全部**未实现**；「讨论区」实为跳转校园广场 |
| 31 | 社团认证由管理员审核 | 入社申请实际由**社长**审批；管理员只审核**社团创建申请** |
| 32 | 社团主页含成员列表 | 仅简介/社长/指导教师/成员数，**无成员名单** |
| 33 | 活动发布、报名、电子门票、签到、回顾 | 后端有创建/列表/报名/取消；App 活动列表为**硬编码**；**无门票/签到/回顾**；管理后台无活动模块 |
| 34 | 第二课堂学分查询/明细/兑换/毕业要求 | **全部未实现** |
| 35 | 失物招领支持图片上传、线上认领确认 | 文字发布可用；**图片上传未实现**；「联系」仅 toast，认领线下完成 |
| 36 | 校园广场支持图文/短视频、转发、私信 | 图文（≤3 图）+ 话题 + 搜索 + 点赞 + 评论 + 删除已联调；**短视频/转发/私信未实现** |
| 37 | 消息中心含分类、已读未读、删除、免打扰、推送开关 | App 消息页为**7 条硬编码**；后端列表/已读/删除已有但未接；**免打扰/推送设置无** |
| 38 | 实名认证、手机绑定、登录设备、隐私设置、意见反馈 | 资料/编辑/头像/改密已联调；手机号仅展示；邮箱/微信/登录设备/隐私/**意见反馈**均**未实现** |
| 39 | 教师端 8 大模块齐备 | 教师端实际仅：工作台、课表、作业（布置/列表）、请假审批、教学班级、个人中心、AI；成绩、考勤发起、批改、测验答疑、评教督导、资讯发布、活动审核、学分认定**均未实现** |
| 40 | 管理后台含系统管理（用户/角色/操作日志/数据字典）+ 数据统计 | 实际 8 个页面：仪表盘、用户、公告、课表、班级、社团、广场、操作日志；**无角色管理、无数据字典**；统计仅账号+校园卡+业务 Top |
| 41 | 技术栈 Spring Boot + MyBatis Plus + MySQL + **Redis** | 代码**无 Redis 依赖与使用**（仅 `docker-compose.yml` 预留）；无 MinIO SDK / MQ / ES |
| 42 | 第三方对接：教务、图书馆、支付、短信推送、NFC | **全部无**；唯一外部依赖是智谱 GLM（AI 助手，需 `GLM_API_KEY`） |
| 43 | 认证方式 JWT + 拦截器 | 与代码一致（`JwtUtils` + `JwtInterceptor` + 角色校验），保留 |

## B. 已完成但旧文档未写（需要补上）

| # | 旧版缺失 | 实际实现 |
|---|---------|---------|
| 1 | 教师工作台 | 今日授课、待审批请假数、快捷入口 |
| 2 | 班级模块 | 学生「我的班级/同班同学（脱敏）」、教师「我的教学班级/班级学生名单」 |
| 3 | 请假完整链路 | 学生申请 → **辅导员审批** → 课程教师只读同步副本（含 `is_counselor` 判定） |
| 4 | 调课审批 | 教师申请、管理员审批、通过后同步教师/学生课表 |
| 5 | 社团创建申请 | 学生申请（含指导教师搜索）→ 管理员审核通过即成立社团 |
| 6 | 广场匿名发布 | 支持匿名，学生/教师端脱敏、管理后台可见真实作者 |
| 7 | 广场图片上传 | 最多 3 张，服务端存储（≤5MB/张） |
| 8 | 头像上传 | 相册选图 → `POST /user/avatar` → 服务端文件存储 |
| 9 | AI 校园助手 | GLM 对话 + 8 个真实数据查询工具 + 会话历史/置顶/删除 |
| 10 | 操作日志审计 | `@AdminOperation` AOP 自动记录，后台可筛选、看详情、清理 |
| 11 | 用户批量导入/CSV 导出/批量启停 | 后台已联调 |
| 12 | 仪表盘校园卡收支与月度趋势 | 真实聚合 SQL |
| 13 | 课程表导入（按班级）与班级课表查询 | 后台已联调 |

## C. 状态口径调整说明

- 旧文档按「设计愿景」罗列功能，未区分实现程度；新版只保留**代码中可验证**的功能点，并将原文档中无任何代码支撑的条目统一标为「未实现」，不再以「规划/可支持」措辞出现。
- 后端已实现但 App 未接入的条目（图书馆借还/座位、消息中心、考勤、作业提交、活动报名），统一在「说明」列注明后端接口，避免误判为「后端缺失」。

---

# 七、技术架构（与代码一致）

| 层 | 实际情况 |
|----|---------|
| App | HarmonyOS NEXT（API 24）、ArkTS / ArkUI、多 HAR 模块（`common` + `features/*` + `entry`）；`@ohos.router` 页面路由；`Preferences` 本地持久化 |
| 管理后台 | Vue 3 + Vite 5 + vue-router 4 + Element Plus 2.7；`/api` 由 Vite 代理到 8080 |
| 后端 | Spring Boot 3.2.5 / Java 17 / MyBatis-Plus 3.5.5 / MySQL 8 / Druid / JWT（jjwt 0.12.5）+ 自定义拦截器 / BCrypt / AspectJ（操作日志） |
| 数据库 | `campus_life`，学生/教师/管理员**三表物理隔离**（`student` / `teacher` / `admin`），业务表按 `student_*` / `teacher_*` 成对拆分，共用主数据表（`news`、`book`、`club`、`activity`、`class_info` 等） |
| 中间件 | 仅 MySQL 实际使用；`docker-compose.yml` 中的 Redis / MinIO 为预留，代码未接入 |
| 外部服务 | 仅智谱 GLM（`ai.glm.api-key=${GLM_API_KEY}`，默认空） |

---

# 八、建议补齐顺序（按答辩演示价值排序）

1. **消息中心接后端**：`/messages` 四个接口已就绪，替换 `MessagePage` 硬编码即可（工作量最小、观感提升最大）。
2. **图书馆 App 接入**：`/books` 与 `/seats` 已就绪，补 3 个页面即可覆盖"馆藏检索 + 借还 + 座位预约"。
3. **成绩/考试/校历落库**：表已存在，需补实体 + Controller + App 换数据源，消除"演示数据"标签。
4. **学生作业提交 + 教师批改**：提交接口已有，补批改接口与两端页面。
5. **活动模块联通**：App 活动列表改调 `/activities`，管理后台补活动审核。
6. 其余（NFC、支付网关、地图、第二课堂、推送）涉及外部能力，建议在论文中明确为"二期规划"，不写入已实现功能。
