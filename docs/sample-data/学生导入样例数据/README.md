# 学生导入样例数据

配合「管理员批量导入用户」功能使用的学生数据，**已实际导入 `campus_life` 库**。

接口：`POST /api/admin/users/import` ｜ 管理后台页面：**用户管理 → 批量导入**

---

## 一、文件清单

| 文件 | 用途 |
|---|---|
| `学生导入_2021软件工程_18人.csv` | **后台粘贴框直接可用的 6 列格式**（账号,密码,姓名,学院,专业,年级） |
| `user-import-payload.json` | 直连接口的完整版请求体（**额外含 `phone`/`email`**，UI 粘贴格式不支持这两项） |
| `backfill_phone_email.sql` | 补全 `phone`/`email` 的 18 条 `UPDATE`（因粘贴格式无此两列，导入后单独回填） |
| `README.md` | 本文件 |

---

## 二、数据概况

- **目标班级**：`2021级` / `软件工程` / `计算机与软件工程学院`
- **人数**：18 人，学号 `2021001003` ~ `2021001020`（**续用库中已有的 `2021001xxx` 学号段**，与 `2021001001` 张三 / `2021001002` 李四 不冲突）
- **初始密码**：`123456`（后端导入固定置 `must_change_pwd=1` → **首次登录强制改密**）
- **附带**：导入即自动开通校园卡（`student_campus_card`，`status=inactive`、余额 0，需在校园卡页面主动激活）

导入后该班级共 **19 人**（18 名新学生 + 张三）。

---

## 三、CSV 列格式（严格 6 列，**无表头**）

```
账号/学号/工号,密码,姓名,学院,专业,年级
```

| 序号 | 字段 | 必填 | 说明 |
|---|---|---|---|
| 0 | 账号 | 是 | 学生填学号 |
| 1 | 密码 | 是 | **6-32 位**（前端会先校验长度） |
| 2 | 姓名 | 是 | |
| 3 | 学院 | 否 | |
| 4 | 专业 | 否 | |
| 5 | 年级 | 否 | |

分隔符支持英文逗号 `,`、中文逗号 `，`、制表符（可直接从 Excel 复制）。

> ⚠️ **不要加表头行**。前端 `parseImport()` 不做表头识别，表头行会因「字段不足」被跳过并报错。

---

## 四、使用方式

### 方式 A：管理后台粘贴

1. 管理员登录（`admin`）。
2. 进入 **用户管理 → 批量导入**，导入角色选 **学生**。
3. 把 CSV 文件**全文复制粘贴**进文本框 → **解析预览** → **导入**。

### 方式 B：直接调接口

```bash
TOKEN=$(curl --noproxy '*' -s -X POST http://localhost:8080/api/auth/login \
  -H 'Content-Type: application/json' \
  -d '{"account":"admin","password":"<管理员密码>"}' | python -c "import sys,json;print(json.load(sys.stdin)['data']['token'])")

curl --noproxy '*' -s -X POST http://localhost:8080/api/admin/users/import \
  -H 'Content-Type: application/json' -H "Authorization: Bearer $TOKEN" \
  --data-binary @user-import-payload.json
```

---

## 五、本次实际导入结果（已核验）

```
POST /api/admin/users/import → code=200
total=18  successCount=18  failCount=0  errors=[]
```

| 核验项 | 结果 |
|---|---|
| `student` 表 | 2 → **20** 行；18 名新学生 `id=6~23` |
| 班级人数 | `2021级/软件工程` = **19 人** |
| `must_change_pwd` | 18 人全为 **1**（首登强制改密） |
| `student_campus_card` | 2 → **20** 张，新增 18 张 `status=inactive`、余额 0，卡号 `62280000000000000006` 起 |
| 登录链路 | `2021001003`/`123456` → `code=200`、`mustChangePassword=true`、`userType=STUDENT`、学院/专业/年级正确 |
| 错误口令 | 错误密码 → `code=1002`（PASSWORD_ERROR） |
| 管理端列表 | `GET /admin/users?userType=STUDENT` → `total=20` |
| 用户统计 | `GET /admin/users/stats` → `studentCount=20`、`pendingChangePwdCount=18`、`todayNewCount=18` |
| 审计日志 | `admin_operation_log` 落 1 行：`模块=用户管理`、`操作=批量导入用户`、`result=1`、`1536ms` |
| 手机/邮箱回填 | 18 人全部补齐（`13800000003`~`13800000020`、`<学号>@campus.edu.cn`） |

---

## 六、注意事项

- **弱口令**：初始密码统一为 `123456`，仅适用于本地开发/演示；交付前应改为随机初始密码或强制改密策略更严。
- **`must_change_pwd=1`**：这 18 个账号首次登录会被强制跳转改密页，属**预期行为**。
- **校园卡为 `inactive`**：新卡未激活、余额 0，需登录后进校园卡页面激活才能充值/消费。
- **`phone`/`email` 需单独回填**：后台粘贴框只有 6 列，不含这两项；本次已用 `backfill_phone_email.sql` 统一补齐，使库中数据与 `user-import-payload.json` 完全一致。
- **数据不一致（历史遗留）**：现有学生 **张三**（`2021001001`）的 `college` 存的是 `软件工程`（疑似早期录入把专业填成了学院），与本批 18 人的 `计算机与软件工程学院` 不一致。班级匹配只用 `grade + major`，**不影响功能**；如需统一可在用户管理页编辑。同理 **李四** 的 `college` 为 `计算机科学与技术学院`。
- **导入是逐行容错的**：单行失败不会中断整批，失败原因会出现在返回的 `data.errors` 数组里（例如「学号已存在」）。
- **删除是逻辑删除**：`student` 表带 `deleted` 列，管理端删除只是置 `deleted=1`，学号唯一索引仍会占用 → 同学号无法重复导入。

---

## 七、后续可直接联动

该班级人数已具备演示规模，可继续导入 `课表导入样例数据/课表导入_2021软件工程_干净版.csv`
（`grade=2021级`、`major=软件工程`、勾选覆盖）→ 预期生成学生课表 **9 门 × 19 人 = 171 行**，
教师课表 **9 行**（`王老师`）。注意覆盖模式会**软删**该班级学生原有全部课表。
