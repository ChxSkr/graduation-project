# 校园智慧生活 APP 后端 API 文档

## 概述

基于 **Spring Boot 3.2.5 + MyBatis-Plus + MySQL + JWT** 的 RESTful API，为 HarmonyOS NEXT 前端提供后端服务。

- **Base URL**: http://localhost:8080/api
- **Content-Type**: pplication/json; charset=utf-8
- **日期格式**: yyyy-MM-dd HH:mm:ss (Asia/Shanghai)
- **序列化**: Jackson (null 值不返回)

---

## 认证机制

| 项目 | 说明 |
|------|------|
| 认证方式 | JWT (HMAC-SHA) |
| Token 前缀 | Bearer  |
| 请求头 | Authorization: Bearer <token> |
| 默认有效期 | 7 天 (604800000 ms) |
| 公开接口 | /auth/**, /public/**, /news/**, /lostFound/list, /lostFound/detail/** |

---

## 通用响应格式

### 成功响应

`json
{
  "code": 200,
  "message": "操作成功",
  "data": { ... },
  "timestamp": 1720900000000
}
`

### 分页响应 (data 为 PageResult)

`json
{
  "code": 200,
  "message": "操作成功",
  "data": {
    "records": [ ... ],
    "total": 100,
    "current": 1,
    "size": 10,
    "pages": 10
  },
  "timestamp": 1720900000000
}
`

### 错误响应

`json
{
  "code": 400,
  "message": "请求参数错误",
  "data": null,
  "timestamp": 1720900000000
}
`

---

## 错误码

| 错误码 | HTTP状态 | 说明 |
|--------|----------|------|
| 200 | 200 | 操作成功 |
| 201 | 201 | 创建成功 |
| 204 | 204 | 无内容 |
| 400 | 400 | 请求参数错误 |
| 401 | 401 | 未登录或登录已过期 |
| 403 | 403 | 无权限访问 |
| 404 | 404 | 资源不存在 |
| 405 | 405 | 请求方法不允许 |
| 500 | 500 | 业务处理失败 / 服务器内部错误 |
| 1001 | 401 | 用户不存在 |
| 1002 | 401 | 密码错误 |
| 1003 | 403 | 账号已被禁用 |
| 1004 | 400 | 学号已存在 |
| 1005 | 404 | 校园卡不存在 |
| 1006 | 400 | 校园卡已挂失 |
| 1007 | 400 | 校园卡已冻结 |
| 1008 | 400 | 余额不足 |
| 1009 | 404 | 课程不存在 |
| 1010 | 404 | 资讯不存在 |
| 1011 | 404 | 失物招领信息不存在 |
| 1012 | 400 | 校园卡未激活，请先激活 |
| 1013 | 403 | 无管理员权限 |
| 1014 | 400 | 导入数据不能为空 |
| 1015 | 404 | 调课申请不存在 |
| 1016 | 400 | 该课程已有待审批的调课申请 |
| 1017 | 400 | 调课申请已审批，不可重复操作 |
| 1018 | 400 | 调课内容与原课表一致 |
| 1019 | 403 | 仅教师可提交调课申请 |
| 1020 | 400 | 请选择头像图片 |
| 1021 | 400 | 头像仅支持 JPG / PNG / GIF / WEBP / BMP 格式 |
| 1022 | 400 | 头像文件不能超过 2MB |
| 1023 | 500 | 头像保存失败，请稍后重试 |
| 1024 | 400 | 上传文件过大，请压缩后重试（multipart 解析阶段超限，头像/动态配图共用） |
| 2001 | 404 | 班级不存在 |
| 2002 | 400 | 班级名称已存在 |
| 2003 | 400 | 当前账号尚未分配班级 |
| 2004 | 403 | 仅教师可执行此操作 |
| 2005 | 403 | 仅学生可执行此操作 |
| 2006 | 403 | 您未任教该班级 |
| 2007 | 403 | 无权查看其他班级信息 |
| 2008 | 400 | 该班级下仍有学生，请先移出学生后再删除 |
| 3001 | 404 | 动态不存在或已被删除 |
| 3002 | 403 | 无权操作他人动态 |
| 3003 | 400 | 动态内容不能为空 |
| 3004 | 400 | 请选择要上传的图片 |
| 3005 | 400 | 图片仅支持 JPG / PNG / GIF / WEBP / BMP 格式 |
| 3006 | 400 | 单张图片不能超过 5MB |
| 3007 | 500 | 图片保存失败，请稍后重试 |
| 1705 | 404 | 社团创建申请不存在 |
| 1706 | 400 | 已有待审核的社团创建申请，请勿重复提交 |
| 1707 | 400 | 社团名称已存在 |
| 1708 | 400 | 已提交加入申请，请等待社长审核 |
| 1709 | 403 | 仅社长可执行此操作 |
| 1710 | 400 | 申请已处理，不可重复操作 |
| 1711 | 400 | 该社团尚未成立，暂不可加入 |
| 1712 | 404 | 所选指导教师不存在 |
| 1713 | 400 | 社长不可退出自己的社团 |
| 1714 | 403 | 仅学生可申请创建社团 |

---

## API 接口

---

### 一、认证模块 — /auth

所有接口无需登录。

#### 1.1 登录

`
POST /auth/login
`

**请求体**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| studentId | String | 是 | 学号 |
| password | String | 是 | 密码 (6-32位) |

**响应 data** — LoginResponse:

| 字段 | 类型 | 说明 |
|------|------|------|
| token | String | JWT token |
| tokenPrefix | String | token 前缀 ("Bearer ") |
| expiresIn | Long | 有效期 (毫秒) |
| userInfo | UserInfoVO | 用户信息 |

**UserInfoVO**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 用户ID |
| studentId | String | 学号 |
| name | String | 姓名 |
| college | String | 学院 |
| major | String | 专业 |
| grade | String | 年级 |
| avatar | String | 头像URL |
| phone | String | 手机号 |
| email | String | 邮箱 |

**示例**:

`ash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"studentId":"2021001001","password":"123456"}'
`

---

#### 1.2 注册

`
POST /auth/register
`

**请求体**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| studentId | String | 是 | 学号 |
| password | String | 是 | 密码 (6-32位) |
| name | String | 是 | 姓名 |
| college | String | 否 | 学院 |
| major | String | 否 | 专业 |
| grade | String | 否 | 年级 |
| phone | String | 否 | 手机号 |
| email | String | 否 | 邮箱 |

**响应 data**: UserInfoVO

---

### 二、用户模块 — /user

所有接口需要登录。

#### 2.1 获取当前用户信息

`
GET /user/info
`

**请求头**: Authorization: Bearer <token>

**响应 data**: UserInfoVO

---

#### 2.2 修改用户信息

`
PUT /user/info
`

**请求头**: Authorization: Bearer <token>

**请求体**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| name | String | 否 | 姓名 |
| college | String | 否 | 学院 |
| major | String | 否 | 专业 |
| grade | String | 否 | 年级 |
| avatar | String | 否 | 头像URL |
| phone | String | 否 | 手机号 |
| email | String | 否 | 邮箱 |

**响应 data**: UserInfoVO

---

#### 2.3 上传头像

`
POST /user/avatar
`

**请求头**: Authorization: Bearer <token>

**Content-Type**: `multipart/form-data`

**表单字段**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| file | File | 是 | 头像图片，支持 jpg / jpeg / png / gif / webp / bmp，单文件不超过 2MB |

**响应 data**: UserInfoVO（`avatar` 已更新为新地址）

**说明**:

- **上传成功即落库**，无需再调用 `PUT /user/info` 提交 `avatar`；旧头像文件会被服务端自动清理。
- 返回与存储的均为**相对地址**（形如 `/uploads/avatar/av_s1_202609230058051d1e.png`），
  客户端需自行拼接服务器地址（App 侧用 `ApiConfig.buildFileUrl()`），因此更换服务器 IP 后历史头像依然可用。
- 文件名由服务端生成（`av_<身份首字母><主键>_<时间戳><随机>.扩展名`），不使用客户端上传的原始文件名；
  扩展名走白名单校验，请求携带的 `Content-Type` 不作信任。
- 头像静态资源通过 `GET /uploads/avatar/{文件名}` 访问，**无需鉴权**（ArkUI `Image` 组件无法携带 Token）。
- 存储目录由 `file.upload.avatar-dir` 配置（默认 `./uploads/avatar`，相对后端启动目录）。

**错误码**: 1020 未选择文件 / 1021 格式不支持 / 1022 超过 2MB / 1023 保存失败

---

#### 2.4 修改密码

`
PUT /user/password
`

**请求体**:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| oldPassword | String | 是 | 原密码 |
| newPassword | String | 是 | 新密码 (6-32位) |

---

### 三、课程模块 — /course

所有接口需要登录，课程数据按 userId 隔离。

#### 3.1 获取所有课程

`
GET /course/list
`

**响应 data**: List<Course>

**Course 实体**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| userId | Long | 用户ID |
| name | String | 课程名称 |
| teacher | String | 授课教师 |
| classroom | String | 教室 |
| dayOfWeek | Integer | 星期几 (1-7) |
| startSection | Integer | 开始节次 (1-12) |
| endSection | Integer | 结束节次 (1-12) |
| weekStart | Integer | 起始周 (1-30) |
| weekEnd | Integer | 结束周 (1-30) |
| color | String | 课程卡片颜色 (如 "#1890FF") |
| credit | BigDecimal | 学分 |
| remark | String | 备注 |
| createTime | DateTime | 创建时间 |
| updateTime | DateTime | 更新时间 |

---

#### 3.2 按天查询课程

`
GET /course/listByDay?dayOfWeek=1&week=5
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| dayOfWeek | Integer | 是 | — | 星期几 (1-7) |
| week | Integer | 否 | 1 | 第几周 (1-30) |

**响应 data**: List<Course>

---

#### 3.3 按周查询课程

`
GET /course/listByWeek?week=5
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| week | Integer | 否 | 1 | 第几周 (1-30) |

**响应 data**: List<Course>

---

#### 3.4 获取课程详情

`
GET /course/{id}
`

**路径参数**: id — 课程ID

**响应 data**: Course

---

#### 3.5 提交调课申请（教师）

`
POST /course/change/apply
`

课表由系统管理员按班级统一导入，学生只读；教师如需调整上课时间 / 上课地点，须提交调课申请，由管理员审批。

> 说明：原「新增 / 修改 / 删除课程」接口已移除，不再允许学生或教师直接修改课表。

**请求体**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| courseId | Long | 是 | — | 授课课表ID（teacher_course.id） |
| newDayOfWeek | Integer | 否 | 1-7 | 新星期几（不填沿用原值） |
| newStartSection | Integer | 否 | 1-12 | 新开始节次（不填沿用原值） |
| newEndSection | Integer | 否 | 1-12 | 新结束节次（不填沿用原值） |
| newClassroom | String | 否 | max 100 | 新教室（不填沿用原值） |
| reason | String | 是 | max 255 | 调课理由 |

**响应 data**: CourseChangeVO

---

#### 3.6 我的调课申请（教师）

`
GET /course/change/my
`

**响应 data**: List<CourseChangeVO>

**CourseChangeVO 字段**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 申请ID |
| teacherId | Long | 申请教师ID |
| teacherName | String | 申请教师姓名 |
| courseId | Long | 授课课表ID |
| courseName | String | 课程名称 |
| oldDayOfWeek | Integer | 原星期几 (1-7) |
| oldStartSection | Integer | 原开始节次 |
| oldEndSection | Integer | 原结束节次 |
| oldClassroom | String | 原教室 |
| newDayOfWeek | Integer | 新星期几 (1-7) |
| newStartSection | Integer | 新开始节次 |
| newEndSection | Integer | 新结束节次 |
| newClassroom | String | 新教室 |
| reason | String | 调课理由 |
| status | String | pending-待审批 / approved-已通过 / rejected-已驳回 |
| approverId | Long | 审批管理员ID |
| approverName | String | 审批管理员姓名 |
| reviewRemark | String | 审批备注 |
| createTime | DateTime | 提交时间 |
| updateTime | DateTime | 更新时间 |

---

### 四、班级模块 — /class

所有接口需要登录。班级是学生与教师的共同组织维度：

- 学生通过 `student.class_id` 归属班级；
- 教师通过 `teacher_course.class_id`（历史数据以 `class_name` 文本兜底）关联所授班级。

**可见范围与脱敏规则**（由后端统一裁定，前端无需判断）：

| 登录身份 | 可查看的班级学生名单 | 联系方式 |
|----------|----------------------|----------|
| 学生 | 仅本班 | 手机号、邮箱脱敏（`138****8888` / `z***@campus.edu.cn`） |
| 教师 | 仅本人所授班级 | 完整 |
| 管理员 | 不受限 | 完整 |

#### 4.1 我的班级（学生）

`
GET /class/my
`

**响应 data**: ClassVO；当前账号未分班时返回错误码 `2003`。

**ClassVO 字段**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 班级ID |
| className | String | 班级名称，如 2021级软件工程 |
| grade | String | 年级 |
| major | String | 专业 |
| college | String | 所属学院 |
| counselor | String | 辅导员姓名 |
| remark | String | 备注 |
| studentCount | Integer | 班级人数 |
| courseCount | Integer | 班级课表课程门数（去重） |
| createTime | DateTime | 创建时间 |

---

#### 4.2 同班同学（学生）

`
GET /class/my/students
`

**响应 data**: List&lt;ClassMemberVO&gt;（含本人，本人 `isSelf = true`）

**ClassMemberVO 字段**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 学生主键 |
| studentId | String | 学号 |
| name | String | 姓名 |
| college / major / grade | String | 学院 / 专业 / 年级 |
| avatar | String | 头像 URL |
| className | String | 当前所属班级名称 |
| phone | String | 手机号（学生视角脱敏） |
| email | String | 邮箱（学生视角脱敏） |
| isSelf | Boolean | 是否为当前登录用户本人 |

---

#### 4.3 我的教学班级（教师）

`
GET /class/teacher/mine
`

**响应 data**: List&lt;ClassVO&gt;，`courseCount` 为该教师在本班的任教课程门数；非教师调用返回 `2004`。

---

#### 4.4 班级学生名单

`
GET /class/{id}/students
`

**路径参数**: id — 班级ID

**响应 data**: List&lt;ClassMemberVO&gt;

学生越权查看他班返回 `2007`，教师查看未任教班级返回 `2006`。

---

### 四·附、班级管理（管理端）— /admin/class

所有接口需登录且为管理员角色（AdminGuard 校验；学生调用返回 `1013`）。写操作记入操作日志（模块「班级管理」）。

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/admin/class?current=1&size=10&keyword=&grade=&major=` | 分页查询班级（keyword 匹配班级名/专业/年级/辅导员） |
| GET | `/admin/class/all` | 全部班级（不分页，供下拉） |
| GET | `/admin/class/{id}` | 班级详情 |
| POST | `/admin/class` | 新增班级 |
| PUT | `/admin/class/{id}` | 编辑班级（改名会同步刷新教师课表中的冗余班名） |
| DELETE | `/admin/class/{id}` | 删除班级（逻辑删除；班内仍有学生返回 `2008`） |
| GET | `/admin/class/{id}/students` | 班级学生名单（联系方式完整） |
| GET | `/admin/class/{id}/candidates?keyword=` | 可分班候选：同年级同专业且尚未在本班的学生 |
| POST | `/admin/class/{id}/students` | 批量分班，body `{studentIds:[...]}`；已在其他班的学生会被移入本班 |
| DELETE | `/admin/class/{id}/students/{studentId}` | 将学生移出班级（`class_id` 置空） |

**ClassSaveRequest 字段**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| className | String | 是 | max 100 | 班级名称（全局唯一，服务层校验） |
| grade | String | 是 | max 50 | 年级，如 2021级 |
| major | String | 是 | max 100 | 专业 |
| college | String | 否 | max 100 | 所属学院 |
| counselor | String | 否 | max 50 | 辅导员姓名 |
| remark | String | 否 | max 255 | 备注 |

> 说明：分班时后端会校验学生的「年级 + 专业」与班级一致，不一致直接拒绝（返回 500 + 明细）。
> `class_name` 不建唯一索引：班级为逻辑删除，若建唯一索引则删名会被已删行长期占用，导致同名班级无法重建。

---

### 五、校园卡模块 — /card

所有接口需要登录，数据按当前用户隔离。

#### 4.1 获取校园卡信息

`
GET /card/info
`

**响应 data** — CampusCard:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| userId | Long | 用户ID |
| cardNo | String | 卡号 |
| balance | BigDecimal | 余额 |
| userName | String | 持卡人姓名 |
| status | String | 状态: normal / frozen / lost |
| createTime | DateTime | 创建时间 |
| updateTime | DateTime | 更新时间 |

---

#### 4.2 充值

`
POST /card/recharge
`

**请求体**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| amount | BigDecimal | 是 | 0.01 ~ 10000 | 充值金额 |
| channel | String | 否 | — | 充值方式 (默认 "微信") |
| description | String | 否 | — | 描述 |

**响应 data**: CampusCard (更新后)

---

#### 4.3 消费

`
POST /card/consume
`

**请求体**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| amount | BigDecimal | 是 | >= 0.01 | 消费金额 |
| location | String | 是 | — | 消费地点 |
| description | String | 否 | — | 描述 |

**响应 data**: CampusCard (更新后)

---

#### 4.4 挂失 / 解挂

`
PUT /card/toggleLost
`

切换校园卡挂失状态 (normal ↔ lost)。

**响应 data**: CampusCard

---

#### 4.5 消费记录

`
GET /card/records?type=all
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| type | String | 否 | all | all / recharge / consume |

**响应 data** — List<CardRecord>:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| cardId | Long | 校园卡ID |
| userId | Long | 用户ID |
| amount | BigDecimal | 金额 (正=充值, 负=消费) |
| type | String | recharge / consume |
| location | String | 地点 |
| description | String | 描述 |
| recordTime | DateTime | 记录时间 |
| createTime | DateTime | 创建时间 |

---

#### 4.6 月度统计

`
GET /card/monthlySummary
`

**响应 data** — List<MonthlySummaryVO>:

| 字段 | 类型 | 说明 |
|------|------|------|
| month | String | 月份 |
| totalRecharge | BigDecimal | 当月充值总额 |
| totalConsume | BigDecimal | 当月消费总额 |

---

### 六、资讯模块 — /news

所有接口公开访问 (无需登录)。

#### 5.1 分页查询资讯

`
GET /news/page?current=1&size=10&categoryCode=all&keyword=
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| current | Long | 否 | 1 | 当前页码 |
| size | Long | 否 | 10 | 每页条数 |
| categoryCode | String | 否 | all | 分类编码 (all=全部) |
| keyword | String | 否 | — | 搜索关键词 |

**响应 data**: PageResult<News>

**News 实体**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| title | String | 标题 |
| summary | String | 摘要 |
| content | String | 正文 |
| categoryCode | String | 分类编码 |
| coverImage | String | 封面图URL |
| author | String | 作者 |
| views | Integer | 阅读量 |
| status | Integer | 0=下架 / 1=上架 |
| publishTime | DateTime | 发布时间 |
| createTime | DateTime | 创建时间 |
| updateTime | DateTime | 更新时间 |

---

#### 5.2 获取所有分类

`
GET /news/categories
`

**响应 data** — List<NewsCategory>:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| code | String | 分类编码 |
| name | String | 分类名称 |
| sort | Integer | 排序 |
| createTime | DateTime | 创建时间 |

---

#### 5.3 获取资讯详情

`
GET /news/{id}
`

**路径参数**: id — 资讯ID

**响应 data**: News

---

#### 5.4 获取最新资讯

`
GET /news/latest?categoryCode=campus&limit=5
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| categoryCode | String | 否 | — | 分类编码 (不传=全部) |
| limit | Integer | 否 | 5 | 返回条数 |

**响应 data**: List<News>

---

### 七、失物招领模块 — /lostFound

- /lostFound/list 和 /lostFound/detail/{id} 公开访问
- 其余接口需要登录

#### 6.1 分页查询列表 (公开)

`
GET /lostFound/list?type=lost&category=all&keyword=&current=1&size=10
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| current | Long | 否 | 1 | 当前页码 |
| size | Long | 否 | 10 | 每页条数 |
| type | String | 否 | all | lost (丢失) / found (拾到) / all |
| category | String | 否 | all | 分类 (证件/电子产品/其他...) |
| keyword | String | 否 | — | 搜索关键词 |

**响应 data**: PageResult<LostFound>

**LostFound 实体**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 主键 |
| userId | Long | 发布人ID |
| type | String | lost / found |
| title | String | 标题 |
| description | String | 描述 |
| location | String | 地点 |
| contact | String | 联系方式 |
| category | String | 分类 |
| images | String | 图片URL (逗号分隔) |
| status | String | active / completed |
| eventTime | DateTime | 事件发生时间 |
| publishTime | DateTime | 发布时间 |
| createTime | DateTime | 创建时间 |
| updateTime | DateTime | 更新时间 |

---

#### 6.2 我的发布列表 (需登录)

`
GET /lostFound/my?type=all&current=1&size=10
`

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| current | Long | 否 | 1 | 当前页码 |
| size | Long | 否 | 10 | 每页条数 |
| type | String | 否 | all | lost / found / all |

**响应 data**: PageResult<LostFound>

---

#### 6.3 获取详情 (公开)

`
GET /lostFound/detail/{id}
`

**路径参数**: id — 信息ID

**响应 data**: LostFound

---

#### 6.4 发布信息 (需登录)

`
POST /lostFound/publish
`

**请求体**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| type | String | 是 | — | lost / found |
| title | String | 是 | max 100 | 标题 |
| description | String | 是 | — | 描述 |
| location | String | 是 | — | 地点 |
| contact | String | 是 | — | 联系方式 |
| category | String | 否 | — | 分类 |
| images | List\<String\> | 否 | — | 图片URL数组 |
| eventTime | DateTime | 否 | — | 事件发生时间 (ISO字符串) |

**响应 data**: LostFound

---

#### 6.5 标记为已完成 (需登录)

`
PUT /lostFound/complete/{id}
`

**路径参数**: id — 信息ID

**响应 data**: LostFound (status = completed)

---

#### 6.6 删除 (需登录)

`
DELETE /lostFound/{id}
`

**路径参数**: id — 信息ID

---

### 八、社团模块 — /clubs

**说明**：社团成立必须经管理员审核（不再提供直接创建社团接口），加入社团需经社长审核。

- `club.status`：1-正常（已成立）/ 0-停用
- 创建申请 `status` / 审核状态：pending-待审核 / approved-已通过 / rejected-已驳回
- 社团成员状态：pending-待社长审核 / approved-已加入 / rejected-已驳回 / left-已退出
- 加入申请复用 `student_club_member` 表（仅限学生）；被驳回或退出后再次申请会把原记录改回 pending，不做逻辑删除

#### 8.1 社团列表

`
GET /clubs?keyword=&category=
`

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | String | 否 | 社团名称模糊搜索 |
| category | String | 否 | 分类精确匹配 |

**响应 data**: List\<ClubVO\>（仅返回 status=1 的社团，按创建时间倒序）

**ClubVO 字段**：id / name / logo / category / description / presidentId / presidentName / teacherId / teacherName / members / memberCount / status / createTime

#### 8.2 社团详情

`
GET /clubs/{id}
`

**响应 data**: ClubDetailVO —— 在社团信息之外附带 `joinedStatus`（当前登录用户在该社团的成员状态：pending/approved/rejected/left，未加入时不返回该字段）

#### 8.3 搜索指导教师

`
GET /clubs/teachers?keyword=张
`

**响应 data**: List\<TeacherOptionVO\> —— `{ id, employeeId, name, college, title }`，按姓名或工号模糊匹配，最多 20 条，不含手机号/邮箱

#### 8.4 提交社团创建申请（仅学生）

`
POST /clubs/creation/apply
`

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| clubName | String | 是 | 拟成立社团名称 |
| category | String | 否 | 社团分类 |
| description | String | 否 | 社团简介 |
| logo | String | 否 | Logo地址 |
| teacherId | Long | 是 | 指导教师ID（须为存在的教师） |
| reason | String | 否 | 申请理由 |

**响应 data**: ClubCreationVO（status = pending）

#### 8.5 我的创建申请

`
GET /clubs/creation/my
`

**响应 data**: List\<ClubCreationVO\>（含 reviewerName / reviewRemark / createdClubId）

#### 8.6 提交加入申请（仅学生）

`
POST /clubs/{id}/join
`

**响应 data**: null —— 提交后状态为 pending，等待社长审核

#### 8.7 我的社团（聚合）

`
GET /clubs/my
`

**响应 data**: MyClubBundleVO

```json
{
  "creations": [ { "id": 1, "clubName": "机器人社", "status": "pending", "teacherName": "王教授" } ],
  "joined": [ { "clubId": 1, "clubName": "计算机协会", "status": "approved", "applyTime": "2026-09-25T10:00:00" } ],
  "presided": [ { "clubId": 6, "clubName": "机器人社", "memberCount": 1, "pendingMembers": [ { "userId": 2, "userName": "李四", "studentId": "2021001002" } ] } ]
}
```

#### 8.8 社长审批加入申请

`
PUT /clubs/{clubId}/join-request/{userId}/review
`

**路径参数**：clubId — 社团ID；userId — 申请学生的用户ID

**请求体**：`{ "approved": true, "remark": "同意加入" }`（remark 选填；成员表未设审核备注列，备注仅记录服务端日志）

**校验**：仅该社团社长（club.leader_id）可审批；申请状态必须为 pending

#### 8.9 退出社团

`
DELETE /clubs/{id}/leave
`

**校验**：社长不可退出自己的社团；退出后成员状态置为 left（不删除记录，便于重新申请）

---

### 八·附、社团管理（管理端）— /admin/club

需管理员登录态（`AdminGuard` 校验）。

#### 8A.1 社团列表（查看已有社团）

`
GET /admin/club/list?keyword=&status=
`

| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | String | 否 | 社团名称模糊搜索 |
| status | Integer | 否 | 1-正常 / 0-停用；缺省返回全部（与学生端 `/clubs` 只返回 status=1 不同） |

**响应 data**: List\<ClubVO\>（含 `presidentName` / `teacherName`，按创建时间倒序）

#### 8A.2 创建申请列表

`
GET /admin/club/creation/list?status=pending
`

**响应 data**: List\<ClubCreationVO\>（含 applicantName / teacherName / reason / reviewerName）

#### 8A.3 审核创建申请

`
PUT /admin/club/creation/{id}/review
`

**请求体**：`{ "approved": true, "remark": "同意成立" }`

**审核通过后的行为**（同一事务）：再次校验社团名未被占用 → 写入 `club`（`leader_id` = 申请人、`teacher_id` = 指导教师、`member_count` = 1、`status` = 1）→ 写入申请人的社长成员行（`student_club_member`：role=president、status=approved）→ 申请行置 approved 并回填 `created_club_id`。

**驳回**：仅将申请置为 rejected，不写入社团。

> 该接口标注 `@AdminOperation(module = "社团管理", desc = "审批社团创建申请")`，会写入操作日志。

---

---

## 九、校园广场动态模块 — /post

全部接口**均需登录**（不在 `JwtInterceptor` 白名单内）：动态按当前登录用户身份在 `student_post` / `teacher_post` 两套表之间派发，必须携带 Token 才能确定查询范围。

> **身份隔离说明**：与失物招领、校园卡一致，学生只能看到并操作 `student_post`（及其评论/点赞），教师只能看到并操作 `teacher_post`。
> 因此「教师点赞学生动态」会因该 id 在教师表中不存在而返回 `3001`，属预期行为。

> **软删除说明**：`student_post` / `teacher_post` 及其评论、点赞表**均无 `deleted` 列**，故不继承 `BaseEntity`，删除为物理删除；删除动态时会在同一事务内级联清理该动态的评论与点赞。

---

#### 9.1 分页查询动态列表

```
GET /post/list?current=1&size=10&topic=全部
```

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| current | Long | 否 | 1 | 当前页码 |
| size | Long | 否 | 10 | 每页条数 |
| topic | String | 否 | — | 话题筛选；传「全部」/`all`/不传均表示不筛选 |
| keyword | String | 否 | — | 关键词，对「动态内容」与「话题」做模糊匹配；不传表示不筛选 |

> `topic` 与 `keyword` 可同时使用，SQL 为 `topic = ? AND (content LIKE ? OR topic LIKE ?)`，不会互相串味。

**响应 data**: `PageResult<PostVO>`

**PostVO**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 动态ID |
| userId | Long | 作者ID；**匿名动态不下发该字段** |
| userType | String | 作者身份：STUDENT / TEACHER |
| nickname | String | 作者昵称（跨 student / teacher 表补全）；**匿名动态固定为「匿名用户」** |
| avatar | String | 作者头像（相对地址，前端拼域名）；**匿名动态为空字符串** |
| content | String | 动态内容 |
| images | Array\<String\> | 配图相对地址数组（实体里是逗号分隔字符串，接口还原为数组） |
| videoUrl | String | 视频地址（预留） |
| topic | String | 话题 |
| likeCount | Integer | 点赞数 |
| commentCount | Integer | 评论数 |
| liked | Boolean | 当前登录用户是否已点赞 |
| mine | Boolean | 是否当前登录用户自己发布 |
| anonymous | Boolean | 是否匿名发布 |
| createTime | DateTime | 发布时间（ISO 格式） |

> 列表内部批量补全作者昵称/头像与当前用户点赞集合，避免 N+1 查询。

> **匿名脱敏说明**：`anonymous=1` 的动态在**本模块所有出口**都隐藏作者身份（`userId` 不下发、`nickname` 固定「匿名用户」、`avatar` 置空），
> 对本人与他人的表现一致，避免「本人视图泄露身份」这类边界问题；本人仍可凭 `mine=true` 看到删除入口，从而管理自己发的匿名帖。
> 真实作者仅在管理端接口（见「九·附」）可见，用于内容治理。

---

#### 9.2 我的动态

```
GET /post/my?current=1&size=10
```

**响应 data**: `PageResult<PostVO>`（仅当前登录用户发布，按发布时间倒序）

---

#### 9.3 发布动态

```
POST /post/publish
```

**请求体**:

| 字段 | 类型 | 必填 | 约束 | 说明 |
|------|------|------|------|------|
| content | String | 是 | ≤ 500 字 | 动态内容 |
| topic | String | 否 | ≤ 50 字 | 话题；不传表示无话题。客户端应去掉前导 `#`（话题筛选为等值匹配） |
| images | Array\<String\> | 否 | ≤ 9 项 | 配图地址（由 9.4 上传接口返回） |
| anonymous | Boolean | 否 | — | 是否匿名发布；不传或 `false` 均落库为实名（0） |

**响应 data**: `PostVO`（含 `nickname` / `userType` / `likeCount=0` / `commentCount=0`）

**错误码**: 3003 内容为空 / 400 参数校验失败

---

#### 9.4 上传动态配图

```
POST /post/image     Content-Type: multipart/form-data，文件字段名 file
```

**响应 data**: `String` —— 相对地址，如 `/uploads/post/ps_s1_2026092521010123ab.jpg`

拿到地址后放进 `PostCreateRequest.images` 再调用 9.3 发布。静态资源经 `/api/uploads/post/**` 免鉴权访问（`Image` 组件无法携带 Token）。

**错误码**: 3004 未选择文件 / 3005 格式不支持 / 3006 超过 5MB / 1024 multipart 超限

---

#### 9.5 删除动态

```
DELETE /post/{id}
```

仅可删除**本人**发布的动态，同一事务内级联删除该动态的评论与点赞。

**错误码**: 3001 动态不存在 / 3002 无权操作他人动态

---

#### 9.6 点赞 / 取消点赞

```
POST /post/{id}/like
```

幂等切换：已点赞则取消，未点赞则点赞，并同步维护 `like_count`。**请求体可为空**。

**响应 data**: `PostVO`（`liked` 与 `likeCount` 为更新后的值）

**错误码**: 3001 动态不存在

---

#### 9.7 评论列表

```
GET /post/{id}/comments
```

**响应 data**: `Array<PostCommentVO>`（按时间正序）

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 评论ID |
| postId | Long | 动态ID |
| userId | Long | 评论人ID |
| userType | String | 评论人身份 |
| nickname | String | 评论人昵称 |
| avatar | String | 评论人头像（相对地址） |
| content | String | 评论内容 |
| parentId | Long | 父评论ID（为空表示一级评论） |
| mine | Boolean | 是否当前登录用户自己发布 |
| createTime | DateTime | 评论时间 |

---

#### 9.8 发表评论

```
POST /post/{id}/comments
```

**请求体**: `{ "content": "一起复习吧", "parentId": null }`（content ≤ 200 字）

**响应 data**: `PostCommentVO`

同一事务内将动态 `comment_count` 加 1。

**错误码**: 3001 动态不存在 / 400 参数校验失败

---

#### 9.9 接口一览

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/post/list` | 动态列表（分页 + 话题筛选 + 关键词搜索） |
| GET | `/post/my` | 我的动态 |
| POST | `/post/publish` | 发布动态（支持匿名） |
| POST | `/post/image` | 上传动态配图 |
| DELETE | `/post/{id}` | 删除本人动态 |
| POST | `/post/{id}/like` | 点赞 / 取消点赞 |
| GET | `/post/{id}/comments` | 评论列表 |
| POST | `/post/{id}/comments` | 发表评论 |

**冒烟测试**: `bash campus-backend/tools/verify_post_api.sh`（59 条断言，含未登录 / 空内容 / 超长内容 / 超量图片 / 跨身份越权 / 删除他人动态 / 非图片 / 超限图片等负例，结束自动回滚测试数据）

---

## 九·附、校园广场管理（管理端）— /admin/post

需登录**且为管理员**（`AdminGuard` 校验，非管理员返回 `1013`）。

> **身份参数必填**：动态分存 `student_post` / `teacher_post`，两表主键各自自增会撞号（同一个 `id` 在两表中可能是两条不同动态），
> 因此列表与详情都必须带 `userType`（`STUDENT` / `TEACHER`）；缺失或非法值按 `STUDENT` 处理。

> **本模块不做匿名脱敏**：匿名动态在此展示真实作者（姓名 + 学号/工号），这是「匿名发布」可被治理的前提。
> 本模块**只读**，不提供增删改接口，避免管理员误改用户内容。

#### 9附.1 分页查询动态列表

```
GET /admin/post/list?current=1&size=10&userType=STUDENT&keyword=&anonymous=
```

**请求参数**:

| 参数 | 类型 | 必填 | 默认值 | 说明 |
|------|------|------|--------|------|
| current | Long | 否 | 1 | 当前页码 |
| size | Long | 否 | 10 | 每页条数 |
| userType | String | 是 | STUDENT | 动态归属表：STUDENT / TEACHER |
| keyword | String | 否 | — | 关键词，匹配「动态内容」或「话题」 |
| anonymous | Integer | 否 | — | 匿名筛选：`1` 只看匿名，`0` 只看实名，不传为全部 |

> 与前台 `/post/list` 的差异：**不过滤 `status`**（管理员需看到被隐藏的动态），且不按当前登录身份派发表。

**响应 data**: `PageResult<AdminPostVO>`

**AdminPostVO**（列表不返回 `comments`）:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 动态ID |
| userId | Long | 作者主键（学生ID / 教师ID） |
| userType | String | 作者身份：STUDENT / TEACHER |
| authorAccount | String | 作者账号：学号 / 工号 |
| authorName | String | 作者真实姓名 |
| authorAvatar | String | 作者头像（相对地址） |
| anonymous | Boolean | 发布时是否匿名 |
| content | String | 动态内容 |
| images | Array\<String\> | 配图相对地址数组 |
| topic | String | 话题 |
| likeCount / commentCount | Integer | 点赞数 / 评论数 |
| status | Integer | 状态：0-隐藏 1-正常 |
| createTime | DateTime | 发布时间（ISO 格式） |
| comments | Array\<AdminPostCommentVO\> | 评论列表；**仅详情接口填充** |

#### 9附.2 动态详情

```
GET /admin/post/{id}?userType=STUDENT
```

**响应 data**: `AdminPostVO`（含 `comments`，每条评论为 `AdminPostCommentVO`）

**AdminPostCommentVO**:

| 字段 | 类型 | 说明 |
|------|------|------|
| id | Long | 评论ID |
| userId | Long | 评论人主键 |
| userType | String | 评论人身份 |
| authorAccount | String | 评论人账号：学号 / 工号 |
| authorName | String | 评论人真实姓名 |
| authorAvatar | String | 评论人头像（相对地址） |
| content | String | 评论内容 |
| createTime | DateTime | 评论时间（ISO 格式） |

**错误**:

| 场景 | code |
|------|------|
| 动态不存在（或 `userType` 指定的表中不存在该 id） | 3001 |
| 非管理员访问 | 1013 |
| 未登录 | 401 |

#### 9附.3 接口一览

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | `/admin/post/list` | 动态列表（分页 + 关键词 + 匿名筛选 + 身份切换） |
| GET | `/admin/post/{id}` | 动态详情（含配图与评论，展示真实作者） |

---

## 测试账号

| 学号 | 密码 | 姓名 |
|------|------|------|
| 2021001001 | 123456 | 张三 |
| 2021001002 | 123456 | 李四 |

---

## 项目结构

`
campus-backend/
├── pom.xml
└── src/main/
    ├── java/com/campus/life/
    │   ├── CampusLifeApplication.java    # 启动类
    │   ├── common/                       # 通用基础设施
    │   │   ├── Result.java               # 统一响应包装
    │   │   ├── ResultCode.java           # 状态码枚举
    │   │   ├── PageResult.java           # 分页响应
    │   │   ├── BusinessException.java    # 业务异常
    │   │   └── GlobalExceptionHandler.java # 全局异常处理
    │   ├── config/                       # 配置
    │   │   ├── WebMvcConfig.java         # 拦截器 + CORS
    │   │   ├── MybatisPlusConfig.java    # 分页插件 + 自动填充
    │   │   └── PasswordEncoderConfig.java # BCrypt
    │   ├── interceptor/
    │   │   └── JwtInterceptor.java       # JWT 认证拦截器
    │   ├── utils/
    │   │   ├── JwtUtils.java             # JWT 生成/解析
    │   │   └── UserContext.java          # ThreadLocal 用户上下文
    │   ├── entity/                       # 数据实体 (7张表)
    │   ├── mapper/                       # MyBatis-Plus Mapper
    │   ├── dto/                          # 请求/响应 DTO
    │   ├── service/                      # 业务接口 + 实现
    │   └── controller/                   # 6 个 Controller
    └── resources/
        ├── application.yml               # 主配置
        ├── application-dev.yml           # 开发环境数据源
        └── db/init.sql                   # 数据库初始化脚本
`

## 数据库表

| 表名 | 说明 |
|------|------|
| sys_user | 用户表 |
| course | 课程表 |
| course_change_request | 调课申请表 |
| campus_card | 校园卡表 |
| card_record | 校园卡消费记录表 |
| news | 资讯表 |
| news_category | 资讯分类表 |
| lost_found | 失物招领表 |
| club | 社团表（status：1-正常/0-停用） |
| student_club_member / teacher_club_member | 社团成员表（status：pending/approved/rejected/left） |
| club_creation_request | 社团创建申请表 |
| activity | 活动表 |

## 请假模块

> 流程：学生提交 → 系统按 `student.class_id → class_info.counselor_id` 定位辅导员，并按 `student_course.course_ref_id → teacher_course.user_id` 定位课程授课教师；辅导员审批，课程教师只读取同步副本。迁移脚本：`db/leave_counselor_v8.sql`。

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | `/leave/apply` | 学生提交请假。响应 `LeaveVO` 含 `counselorId`、`courseTeacherId`、`status=pending` |
| GET | `/leave/my` | 学生查询自己的请假记录（含最终审批结果） |
| GET | `/leave/counselor/list?status=` | 辅导员待办/已办列表；非辅导员返回 `仅辅导员可执行此操作` |
| GET | `/leave/teacher/list?status=` | 课程教师只读同步副本，按 `course_teacher_id` 过滤，不提供审批入口 |
| PUT | `/leave/{id}/review` | 辅导员审批本人班级的请假；非本人班级返回 `无权审批该请假申请` |

`status` 可选：`pending` / `approved` / `rejected`，缺省全部。

## 技术栈

| 类别 | 选型 | 版本 |
|------|------|------|
| 框架 | Spring Boot | 3.2.5 |
| 语言 | Java | 17 |
| ORM | MyBatis-Plus | 3.5.5 |
| 数据库 | MySQL | 8.0+ |
| 数据源 | Druid | 1.2.22 |
| 认证 | JWT (jjwt) | 0.12.5 |
| 密码加密 | BCrypt | — |
| 工具 | Hutool / Lombok | 5.8.27 |
| 构建 | Maven | 3.8+ |
