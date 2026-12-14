# 智慧校园 APP · E-R 图（依据实际运行数据库重新生成）

本目录由 **2026-10-16** 从本机正在运行的 MySQL `campus_life` 库**反向导出**后渲染生成，
数据来源是 `mysqldump --no-data` + `information_schema`，**不是**仓库里的 `database_schema.md`。

---

## ⚠️ 重要：数据库结构已与仓库文档不一致

`campus-backend/src/main/resources/db/database_schema.md`（2026-08-10，记载 **39 张表**）**已经过期**。
后续迁移脚本 `split_users_v3.sql`（2026-09-20）执行了一次大重构：

| 变化 | 说明 |
|------|------|
| `sys_user` 被删除 | 拆分为 `student` / `teacher` / `admin` 三张**完全隔离**的身份表 |
| 业务表按角色一分为二 | 原 `campus_card` → `student_campus_card` + `teacher_campus_card`，其余同类 |
| 全局主数据保留 | `news`、`book`、`exam`、`club`、`activity`、`classroom`、`library_seat` 等不拆分 |
| 新增班级与工作流 | `class_info`、`club_creation_request`、`course_change_request`、`admin_operation_log` |
| 新增匿名动态 | `post_anonymous_v6.sql` 为 `student_post` / `teacher_post` 增加 `anonymous` 字段 |

因此本目录的 E-R 图是 **62 张表**的版本，与之前基于 39 张表文档绘制的版本完全不同，请以后者为准。

**判断依据（非推测）**：`post_anonymous_v6.sql` 中明确 `ALTER TABLE student_post / teacher_post`，
且本机数据库中 `student_post`、`student`（120 行）等表均真实存在 —— 说明该迁移已实际执行。

---

## 目录内容

| 文件 | 用途 | 建议放置位置 |
|------|------|--------------|
| `00-概念E-R图.png / .svg` | **概念层总体 E-R 图**（中文实体名，角色已合并为逻辑实体） | 论文正文「系统设计 / 数据库设计」 |
| `01~11-*.png / .svg` | **分模块物理 E-R 图**，覆盖全部 62 张表 | 论文各功能模块章节或附录 |
| `99-完整物理模型.svg` | 62 张表全景图（仅主键/外键） | 附录（**仅 SVG，需放大平移查看**） |
| `*.mmd` | Mermaid 源码，可重新编辑与渲染 | 随源码归档 |
| `表清单.md` | 62 张表的分组清单（表名 / 中文说明 / 行数） | 附录 |

### 分模块图一览

| 文件 | 实体数 | 关系数 | 覆盖内容 |
|------|-------:|-------:|----------|
| `00-概念E-R图` | 19 | 28 | 总体概念模型（角色合并） |
| `01-身份与班级` | 4 | 1 | student / teacher / admin / class_info |
| `02-个人中心` | 6 | 4 | 登录设备、意见反馈（学生/教师各一套） |
| `03-校园卡与缴费` | 9 | 8 | 校园卡、消费流水、缴费记录 |
| `04-教务与调课` | 10 | 8 | 课表、成绩、考试与座位、教室、调课申请 |
| `05-资讯与校历` | 10 | 11 | 资讯分类、资讯、评论、收藏、校历 |
| `06-图书馆` | 9 | 8 | 图书、借阅记录、座位、座位预约 |
| `07-学习管理` | 10 | 13 | 线上课程、课程资料、作业与提交、考勤、请假 |
| `08-社团与活动` | 11 | 17 | 社团、社团创建申请、成员、活动、报名、二课学分 |
| `09-校园广场` | 9 | 12 | 动态、评论、点赞（含匿名发布） |
| `10-消息与失物招领` | 9 | 6 | 消息、推送设置、失物招领 |
| `11-管理后台` | 4 | 1 | admin、操作日志 |
| `99-完整物理模型` | 62 | 90 | 全部表与全部关系 |

> 分模块图中均以 `student` / `teacher`（必要时含 `admin`）作为上下文实体，便于看清外键归属。

---

## 实现进度说明（建表 ≠ 已实现）

数据库结构**领先于**后端实现。排除迁移脚本后，扫描 `campus-backend/src/main` 下全部
`.java / .xml / .yml`（257 个文件），有 **17 张表从未被代码引用**：

| 领域 | 未被任何代码引用的表 |
|------|----------------------|
| 学习管理 | `teacher_study_course`、`student_study_course_member`、`teacher_course_material` |
| 教务 | `student_grade`、`student_exam_seat` |
| 个人中心 | `student_login_device`、`teacher_login_device`、`student_feedback`、`teacher_feedback` |
| 资讯互动 | `student_news_comment`、`student_news_favorite`、`teacher_news_comment`、`teacher_news_favorite` |
| 消息设置 | `student_message_setting`、`teacher_message_setting` |
| 其他 | `student_second_class_credit`、`school_calendar` |

也就是说这些表**只建了结构、尚无接口**（`grep -ri study` 在整个后端零命中，整套线上课程功能未落地）。
撰写论文时需要区分「已实现」与「仅完成数据库设计」，避免功能描述与实际代码不符。
其余 45 张表均有对应的 `@TableName` 实体或 Mapper。

---

## 模型设计要点（写论文可直接引用）

1. **三层结构**：3 张身份表 + 10 张全局主数据表 + 42 张按角色拆分的业务表
   （学生 25 张 / 教师 21 张，另含 2 张工作流表与 1 张日志表）。
2. **无物理外键约束**：DDL 中**没有任何 `FOREIGN KEY`**，关联全部由 `*_id` 字段在业务层
   （MyBatis-Plus + Service）维护。图中的连线是**逻辑外键**，不是数据库约束。
3. **多态关联**：`student_message` / `teacher_message` 的 `sender_id` 配合 `sender_type`，
   `ref_id` 配合 `ref_type` 指向不同业务对象，因此无法画出固定外键。
4. **自关联**：`student_news_comment` / `teacher_news_comment` / `student_post_comment` /
   `teacher_post_comment` 通过 `parent_id` 实现父子回复。
5. **共享主数据**：`exam`、`book`、`library_seat`、`club`、`activity`、`classroom`、
   `news` 等被两侧角色的业务表共同引用，是唯一没有拆分的部分。
6. **审批流**：`club_creation_request`（学生申请 → 教师拟任指导 → 管理员审核 → 生成 `club`）、
   `course_change_request`（教师申请 → 管理员审批）。

---

## 如何重新渲染

本目录的 PNG/SVG 使用 `mermaid-cli` + 本机 Chrome 渲染。重新生成步骤：

```bash
# 1. 装依赖（只需一次；node_modules 放在临时目录，不污染仓库）
cd "$TEMP/er-render"
export PUPPETEER_SKIP_DOWNLOAD=1
npm i @mermaid-js/mermaid-cli@11

# 2. 渲染（puppeteer-config.json 指向本机 Chrome；puppeteer 自带的 Chromium 未下载）
./node_modules/.bin/mmdc -i "<某个>.mmd" -o "<某个>.png" \
    -p puppeteer-config.json -c mermaid-config.json -b white -s 2
# 输出 SVG 时去掉 -s 2
```

数据库结构若再次变更，重新导出 schema 并重跑生成脚本即可：

```bash
mysql.exe -uroot --default-character-set=utf8mb4 --no-data --skip-comments --compact campus_life > schema_dump.sql
```

---

## 已知限制

- **`99-完整物理模型` 只有 SVG**：62 张表在 Mermaid 的 E-R 布局下会被摊平成
  约 22500 × 1721 的超宽画布（`layoutDirection` 对该图类型无效，实测 TB/LR/RL/BT 输出完全一致）。
  它适合在浏览器/SVG 编辑器中放大平移查看，不适合直接排版进 Word。
  **论文排版请使用 `01~11` 分模块图或 `00` 概念图。**
- 概念图（`00`）为了可读性，把 `student_*` / `teacher_*` 合并为同一逻辑实体，
  实体属性列中标注了对应的物理字段名（如 `学号 PK "student_id"`）。
- 行数取自 `information_schema.TABLES.TABLE_ROWS`，InnoDB 估算值，仅用于判断表是否已启用。
