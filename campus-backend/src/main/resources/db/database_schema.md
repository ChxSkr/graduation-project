# 智慧校园 APP 数据库表结构说明

> **数据库**：`campus_life`
> **字符集**：utf8mb4
> **总表数**：39 张
> **生成时间**：2026-07-14

---

## 目录

- [一、用户与个人中心（3 张）](#一用户与个人中心3-张)
- [二、虚拟校园卡（3 张）](#二虚拟校园卡3-张)
- [三、教务系统（5 张）](#三教务系统5-张)
- [四、校园资讯（5 张）](#四校园资讯5-张)
- [五、图书馆系统（5 张）](#五图书馆系统5-张)
- [六、学习管理（7 张）](#六学习管理7-张)
- [七、校园社交（8 张）](#七校园社交8-张)
- [八、消息通知（2 张）](#八消息通知2-张)
- [九、失物招领（1 张）](#九失物招领1-张)
- [十、管理后台（1 张）](#十管理后台1-张)

---

## 一、用户与个人中心（3 张）

### 1. sys_user（用户表）

存储系统所有用户信息，学生/教师/管理员统一存储，通过 `role` 字段区分角色。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| student_id | varchar(20) | NO | 学号 |
| employee_id | varchar(20) | YES | 工号（教师专用） |
| password | varchar(100) | NO | 密码（BCrypt 加密） |
| name | varchar(50) | NO | 姓名 |
| college | varchar(100) | YES | 学院 |
| major | varchar(100) | YES | 专业 |
| title | varchar(50) | YES | 职称（教师专用） |
| grade | varchar(20) | YES | 年级 |
| avatar | varchar(255) | YES | 头像URL |
| phone | varchar(20) | YES | 手机号 |
| email | varchar(100) | YES | 邮箱 |
| role | varchar(20) | NO | 角色：STUDENT/TEACHER/ADMIN |
| status | tinyint | NO | 账号状态：0-禁用 1-正常 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：2 条

---

### 2. login_device（登录设备记录）

记录用户登录过的设备信息，支持查看登录设备并远程下线。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| device_name | varchar(100) | YES | 设备名称 |
| device_type | varchar(20) | YES | 设备类型 |
| login_ip | varchar(50) | YES | 登录IP |
| login_time | datetime | NO | 登录时间 |
| status | tinyint | NO | 状态：0-已下线 1-在线 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 3. feedback（意见反馈）

用户提交的问题反馈与改进建议，支持回复与状态流转。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 提交人ID |
| type | varchar(20) | NO | 类型：bug/suggestion/other |
| content | text | NO | 反馈内容 |
| contact | varchar(50) | YES | 联系方式 |
| status | varchar(20) | NO | 状态：pending/processing/resolved |
| reply | text | YES | 回复内容 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

## 二、虚拟校园卡（3 张）

### 4. campus_card（校园卡）

用户的虚拟校园卡信息，支持余额查询、充值、挂失等操作。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| card_no | varchar(30) | NO | 卡号 |
| balance | decimal(10,2) | NO | 余额 |
| user_name | varchar(50) | NO | 持卡人姓名 |
| status | varchar(10) | NO | 状态：inactive未激活/normal正常/frozen冻结/lost挂失 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：2 条

---

### 5. card_record（校园卡消费记录）

记录校园卡的充值与消费明细，正数为充值，负数为消费。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| card_id | bigint | NO | 校园卡ID |
| user_id | bigint | NO | 用户ID |
| amount | decimal(10,2) | NO | 金额（正为充值，负为消费） |
| type | varchar(10) | NO | 类型：recharge/consume |
| location | varchar(100) | YES | 地点 |
| description | varchar(255) | YES | 描述 |
| record_time | datetime | NO | 记录时间 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |

**数据量**：7 条

---

### 6. payment（缴费记录）

通用缴费记录表，支持学费、住宿费、教材费、水电费等多种缴费类型。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| payment_no | varchar(50) | YES | 缴费单号 |
| type | varchar(30) | NO | 类型：water-水费 electricity-电费 union-党费 other-其他 |
| title | varchar(255) | NO | 缴费标题 |
| description | varchar(255) | YES | 缴费描述 |
| amount | decimal(10,2) | NO | 缴费金额 |
| period | varchar(30) | NO | 缴费周期 |
| payment_method | varchar(20) | YES | 支付方式：wechat-微信 alipay-支付宝 bank-银行卡 campus_card-校园卡 |
| status | varchar(20) | NO | 状态：pending-待缴费 completed-已缴费 failed-缴费失败 |
| pay_time | datetime | YES | 支付时间 |
| transaction_id | varchar(100) | YES | 第三方交易号 |
| remark | varchar(500) | YES | 备注 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：7 条

---

## 三、教务系统（5 张）

### 7. course（课程表）

学生的个人课表，按周/节次排课，用于课表展示与课程提醒。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| name | varchar(100) | NO | 课程名称 |
| teacher | varchar(50) | YES | 授课教师 |
| classroom | varchar(100) | YES | 教室 |
| day_of_week | int | NO | 星期几：1-7 |
| start_section | int | NO | 开始节次：1-12 |
| end_section | int | NO | 结束节次：1-12 |
| week_start | int | NO | 起始周 |
| week_end | int | NO | 结束周 |
| color | varchar(20) | YES | 课程卡片颜色 |
| credit | decimal(3,1) | YES | 学分 |
| remark | varchar(255) | YES | 备注 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：7 条

---

### 8. grade（成绩）

学生各学期课程成绩，含绩点、排名、挂科/补考状态。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 学生ID |
| course_name | varchar(100) | NO | 课程名称 |
| course_code | varchar(30) | YES | 课程代码 |
| semester | varchar(20) | NO | 学期：如 2025-2026-1 |
| score | decimal(5,2) | YES | 成绩 |
| gpa | decimal(3,2) | YES | 绩点 |
| credit | decimal(3,1) | YES | 学分 |
| rank | int | YES | 班级排名 |
| status | varchar(20) | NO | 状态：normal/failed/makeup |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 9. exam（考试安排）

期末考试、补考、等级考试的安排信息。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| course_name | varchar(100) | NO | 课程名称 |
| exam_type | varchar(20) | NO | 类型：final/makeup/grade |
| exam_time | datetime | NO | 考试时间 |
| duration | int | YES | 时长（分钟） |
| location | varchar(100) | YES | 考场 |
| semester | varchar(20) | NO | 学期 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 10. exam_seat（考试座位）

学生与考试的座位分配关系。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| exam_id | bigint | NO | 考试ID |
| user_id | bigint | NO | 学生ID |
| seat_no | varchar(20) | YES | 座位号 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 11. classroom（教室）

教室基础信息，支持教室占用查询与空闲自习室查找。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| name | varchar(50) | NO | 教室名称 |
| building | varchar(50) | YES | 楼栋 |
| floor | int | YES | 楼层 |
| capacity | int | YES | 容量 |
| type | varchar(20) | YES | 类型：lecture/lab/computer |
| status | tinyint | NO | 状态：0-占用 1-空闲 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

## 四、校园资讯（5 张）

### 12. news_category（资讯分类）

资讯分类字典，如校园新闻、通知公告、学术活动、就业信息。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| code | varchar(30) | NO | 分类编码：campus/notice/academic/job |
| name | varchar(50) | NO | 分类名称 |
| sort | int | NO | 排序 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |

**数据量**：4 条

---

### 13. news（资讯）

校园资讯文章，含标题、摘要、正文、封面、阅读量、上下架状态。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| title | varchar(200) | NO | 标题 |
| summary | varchar(500) | YES | 摘要 |
| content | text | YES | 正文 |
| category_code | varchar(30) | NO | 分类编码 |
| cover_image | varchar(255) | YES | 封面图URL |
| author | varchar(50) | YES | 作者 |
| views | int | NO | 阅读量 |
| status | tinyint | NO | 状态：0-下架 1-上架 |
| publish_time | datetime | NO | 发布时间 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：5 条

---

### 14. news_comment（资讯评论）

用户对资讯的评论，支持父子回复结构与点赞。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| news_id | bigint | NO | 资讯ID |
| user_id | bigint | NO | 评论人ID |
| content | text | NO | 评论内容 |
| parent_id | bigint | YES | 父评论ID（用于回复） |
| like_count | int | NO | 点赞数 |
| status | tinyint | NO | 状态：0-隐藏 1-正常 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 15. news_favorite（资讯收藏）

用户与资讯的收藏关系。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| news_id | bigint | NO | 资讯ID |
| user_id | bigint | NO | 用户ID |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 16. school_calendar（校历）

学年校历事件，标注节假日、开学放假、考试周等关键时间节点。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| title | varchar(100) | NO | 事件标题 |
| description | varchar(500) | YES | 描述 |
| event_type | varchar(20) | NO | 类型：holiday/exam/enroll/activity |
| start_date | date | NO | 开始日期 |
| end_date | date | NO | 结束日期 |
| academic_year | varchar(20) | YES | 学年 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

## 五、图书馆系统（5 张）

### 17. book（图书）

图书馆馆藏图书信息，含ISBN、作者、馆藏位置、可借数量。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| isbn | varchar(20) | YES | ISBN |
| title | varchar(200) | NO | 书名 |
| author | varchar(100) | YES | 作者 |
| publisher | varchar(100) | YES | 出版社 |
| category | varchar(50) | YES | 分类号 |
| location | varchar(100) | YES | 馆藏位置 |
| total_count | int | NO | 总数量 |
| available_count | int | NO | 可借数量 |
| summary | text | YES | 简介 |
| cover_image | varchar(255) | YES | 封面URL |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 18. borrow_record（借阅记录）

图书借阅记录，含借阅、应还、归还时间，支持续借与逾期状态。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| book_id | bigint | NO | 图书ID |
| user_id | bigint | NO | 借阅人ID |
| borrow_time | datetime | NO | 借阅时间 |
| due_time | datetime | NO | 应还时间 |
| return_time | datetime | YES | 实际归还时间 |
| status | varchar(20) | NO | 状态：borrowing-借阅中 returned-已归还 overdue-已逾期 |
| renew_count | int | NO | 续借次数 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：5 条

---

### 19. library_seat（图书馆座位）

图书馆座位基础信息，按楼层区域划分。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| seat_no | varchar(20) | NO | 座位号 |
| floor | int | NO | 楼层 |
| area | varchar(50) | YES | 区域 |
| status | varchar(20) | NO | 状态：available/occupied/maintenance |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 20. seat_reservation（座位预约）

图书馆座位预约记录，按时段预约，含签到、签退、违约状态。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| seat_id | bigint | NO | 座位ID |
| user_id | bigint | NO | 用户ID |
| reserve_date | date | NO | 预约日期 |
| start_time | time | NO | 开始时间 |
| end_time | time | NO | 结束时间 |
| status | varchar(20) | NO | 状态：reserved/checked_in/checked_out/canceled/violation |
| deleted | tinyint | NO | 逻辑删除 |
| check_in_time | datetime | YES | 签到时间 |
| check_out_time | datetime | YES | 签退时间 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

## 六、学习管理（7 张）

### 21. study_course（学习课程）

教师创建的线上教学课程，区别于教务系统的 course 表。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| teacher_id | bigint | NO | 教师ID |
| name | varchar(100) | NO | 课程名称 |
| description | text | YES | 课程简介 |
| syllabus | text | YES | 教学大纲 |
| cover_image | varchar(255) | YES | 封面URL |
| semester | varchar(20) | YES | 学期 |
| status | tinyint | NO | 状态：0-关闭 1-开放 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 22. study_course_member（学习课程成员）

学生与学习课程的选课关系。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| course_id | bigint | NO | 课程ID |
| user_id | bigint | NO | 学生ID |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 23. course_material（课程资料）

课程配套的课件、讲义、参考资料，含下载次数统计。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| course_id | bigint | NO | 课程ID |
| title | varchar(100) | NO | 资料标题 |
| file_url | varchar(255) | NO | 文件URL |
| file_type | varchar(20) | YES | 文件类型 |
| file_size | bigint | YES | 文件大小（字节） |
| download_count | int | NO | 下载次数 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 24. homework（作业）

教师布置的作业任务，含提交格式、截止时间、总分。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| course_id | bigint | NO | 课程ID |
| teacher_id | bigint | NO | 发布教师ID |
| title | varchar(100) | NO | 作业标题 |
| description | text | YES | 作业描述 |
| submit_format | varchar(50) | YES | 提交格式：text-文字 image-图片 file-文件 |
| start_time | datetime | NO | 发布时间 |
| deadline | datetime | NO | 截止时间 |
| total_score | decimal(5,2) | YES | 总分 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：5 条

---

### 25. homework_submission（作业提交）

学生提交的作业，含文字内容、文件、得分、教师评语。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| homework_id | bigint | NO | 作业ID |
| user_id | bigint | NO | 学生ID |
| content | text | YES | 文字内容 |
| file_url | varchar(255) | YES | 文件URL |
| submit_time | datetime | YES | 提交时间 |
| score | decimal(5,2) | YES | 得分 |
| comment | text | YES | 教师评语 |
| status | varchar(20) | NO | 状态：pending-待批改 submitted-已提交 graded-已批改 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：5 条

---

### 26. attendance（考勤记录）

学生课堂考勤记录，支持GPS定位、二维码、手势多种签到方式。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| course_id | bigint | NO | 课程ID |
| user_id | bigint | NO | 学生ID |
| attend_date | date | NO | 考勤日期 |
| status | varchar(20) | NO | 状态：present/late/absent/leave |
| deleted | tinyint | NO | 逻辑删除 |
| sign_method | varchar(20) | YES | 签到方式：gps/qrcode/gesture |
| sign_time | datetime | YES | 签到时间 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 27. leave_application（请假申请）

学生在线请假申请，含请假类型、时间、原因、证明材料与审批流程。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 申请人ID |
| course_id | bigint | YES | 课程ID |
| leave_type | varchar(20) | NO | 请假类型：sick-病假 personal-事假 official-因公 |
| start_time | datetime | NO | 开始时间 |
| end_time | datetime | NO | 结束时间 |
| reason | text | NO | 请假原因 |
| proof_url | varchar(255) | YES | 证明材料URL |
| status | varchar(20) | NO | 状态：pending-待审批 approved-已通过 rejected-已驳回 |
| approver_id | bigint | YES | 审批人ID |
| approve_time | datetime | YES | 审批时间 |
| deleted | tinyint | NO | 逻辑删除：0-未删 1-已删 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：3 条

---

## 七、校园社交（8 张）

### 28. club（社团）

全校社团信息，含类别、社长、指导教师、成员数。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| name | varchar(100) | NO | 社团名称 |
| category | varchar(50) | YES | 社团类别 |
| description | text | YES | 社团简介 |
| logo | varchar(255) | YES | 社团Logo |
| leader_id | bigint | YES | 社长ID |
| teacher_id | bigint | YES | 指导教师ID |
| member_count | int | NO | 成员数 |
| status | tinyint | NO | 状态：0-停用 1-正常 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 29. club_member（社团成员）

社团成员关系表，含加入申请审核与角色（社长/成员）。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| club_id | bigint | NO | 社团ID |
| user_id | bigint | NO | 用户ID |
| role | varchar(20) | NO | 角色：leader/member |
| status | varchar(20) | NO | 状态：pending/approved/rejected |
| deleted | tinyint | NO | 逻辑删除 |
| join_time | datetime | YES | 加入时间 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 30. activity（活动）

社团或官方发布的校园活动，含人数上限、第二课堂学分。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| title | varchar(100) | NO | 活动标题 |
| description | text | YES | 活动描述 |
| organizer_id | bigint | NO | 组织者ID |
| organizer_type | varchar(20) | NO | 组织者类型：club/official |
| location | varchar(200) | YES | 活动地点 |
| start_time | datetime | NO | 开始时间 |
| end_time | datetime | NO | 结束时间 |
| max_participants | int | YES | 人数上限 |
| current_participants | int | NO | 已报名人数 |
| credit | decimal(3,1) | YES | 第二课堂学分 |
| cover_image | varchar(255) | YES | 封面URL |
| status | varchar(20) | NO | 状态：pending/approved/ongoing/ended/canceled |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 31. activity_registration（活动报名）

活动报名记录，含签到状态，报名后生成电子门票。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| activity_id | bigint | NO | 活动ID |
| user_id | bigint | NO | 报名人ID |
| status | varchar(20) | NO | 状态：registered/checked_in/canceled |
| deleted | tinyint | NO | 逻辑删除 |
| check_in_time | datetime | YES | 签到时间 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 32. second_class_credit（第二课堂学分）

学生第二课堂学分记录，含二课分、素质拓展分、劳动教育分。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| credit_type | varchar(30) | NO | 类型：second_class/quality/labor |
| amount | decimal(5,2) | NO | 学分值 |
| source | varchar(100) | YES | 来源（活动名称等） |
| activity_id | bigint | YES | 关联活动ID |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 33. post（校园广场动态）

学生发布的校园生活动态，支持图文、视频、话题。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 发布人ID |
| content | text | NO | 内容 |
| images | text | YES | 图片URL，逗号分隔 |
| video_url | varchar(255) | YES | 视频URL |
| topic | varchar(100) | YES | 话题 |
| like_count | int | NO | 点赞数 |
| comment_count | int | NO | 评论数 |
| status | tinyint | NO | 状态：0-隐藏 1-正常 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

### 34. post_comment（动态评论）

校园广场动态的评论，支持父子回复结构。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| post_id | bigint | NO | 动态ID |
| user_id | bigint | NO | 评论人ID |
| content | text | NO | 评论内容 |
| parent_id | bigint | YES | 父评论ID |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 35. post_like（动态点赞）

用户与动态的点赞关系。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| post_id | bigint | NO | 动态ID |
| user_id | bigint | NO | 用户ID |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

## 八、消息通知（2 张）

### 36. message（消息）

统一消息中心，支持系统、业务、评论、点赞、私信等多种消息类型。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 接收人ID |
| sender_id | bigint | YES | 发送人ID（系统消息为空） |
| type | varchar(30) | NO | 类型：system/business/comment/like/private |
| title | varchar(100) | YES | 标题 |
| content | text | NO | 内容 |
| ref_type | varchar(30) | YES | 关联类型 |
| ref_id | bigint | YES | 关联ID |
| is_read | tinyint | NO | 是否已读：0-未读 1-已读 |
| deleted | tinyint | NO | 逻辑删除 |
| read_time | datetime | YES | 阅读时间 |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

### 37. message_setting（消息推送设置）

用户自定义的消息推送偏好，含按类型开关与免打扰时段。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 用户ID |
| msg_type | varchar(30) | NO | 消息类型 |
| push_enabled | tinyint | NO | 是否推送：0-关 1-开 |
| dnd_start | time | YES | 免打扰开始时间 |
| dnd_end | time | YES | 免打扰结束时间 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：0 条

---

## 九、失物招领（1 张）

### 38. lost_found（失物招领）

校园失物招领信息，支持丢失发布与拾获发布，含分类与图片。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | NO | 发布人ID |
| type | varchar(10) | NO | 类型：lost/found |
| title | varchar(100) | NO | 标题 |
| description | text | YES | 描述 |
| location | varchar(200) | YES | 地点 |
| contact | varchar(50) | YES | 联系方式 |
| category | varchar(30) | YES | 分类：证件/电子产品/钥匙/书籍/其他 |
| images | text | YES | 图片URL，逗号分隔 |
| status | varchar(10) | NO | 状态：active/completed |
| event_time | datetime | YES | 事件发生时间 |
| publish_time | datetime | NO | 发布时间 |
| deleted | tinyint | NO | 逻辑删除 |
| create_time | datetime | NO | 创建时间 |
| update_time | datetime | NO | 更新时间 |

**数据量**：4 条

---

## 十、管理后台（1 张）

### 39. operation_log（操作日志）

管理后台操作审计日志，记录操作人、模块、方法、参数、结果、耗时。

| 字段名 | 类型 | 可空 | 注释 |
|--------|------|------|------|
| id | bigint | NO | 主键ID |
| user_id | bigint | YES | 操作人ID |
| username | varchar(50) | YES | 操作人账号 |
| module | varchar(50) | YES | 模块 |
| operation | varchar(100) | YES | 操作描述 |
| method | varchar(200) | YES | 请求方法 |
| params | text | YES | 请求参数 |
| ip | varchar(50) | YES | IP地址 |
| result | tinyint | YES | 结果：0-失败 1-成功 |
| error_msg | text | YES | 错误信息 |
| cost_time | bigint | YES | 耗时（毫秒） |
| create_time | datetime | NO | 创建时间 |

**数据量**：0 条

---

## 附录：数据库统计

| 统计项 | 数值 |
|--------|------|
| 总表数 | 39 |
| 有数据的表 | 11 |
| 空表 | 28 |
| 总记录数 | 61 |

### 各模块表分布

| 模块 | 表数 | 表名 |
|------|------|------|
| 用户与个人中心 | 3 | sys_user, login_device, feedback |
| 虚拟校园卡 | 3 | campus_card, card_record, payment |
| 教务系统 | 5 | course, grade, exam, exam_seat, classroom |
| 校园资讯 | 5 | news_category, news, news_comment, news_favorite, school_calendar |
| 图书馆系统 | 5 | book, borrow_record, library_seat, seat_reservation |
| 学习管理 | 7 | study_course, study_course_member, course_material, homework, homework_submission, attendance, leave_application |
| 校园社交 | 8 | club, club_member, activity, activity_registration, second_class_credit, post, post_comment, post_like |
| 消息通知 | 2 | message, message_setting |
| 失物招领 | 1 | lost_found |
| 管理后台 | 1 | operation_log |
