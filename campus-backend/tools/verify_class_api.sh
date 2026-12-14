#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# 班级模块接口冒烟测试
#
# 用法：先启动后端（默认 http://localhost:8080/api），然后
#   bash campus-backend/tools/verify_class_api.sh
#
# 覆盖 25 条断言：学生视角 / 教师视角 / 管理端 CRUD / 分班与移出 / 权限与错误码。
# 脚本会在数据库里临时建一个「2021级软件工程2班」用于分班往返测试，结束时自动删除；
# 分班测试会把 2 名学生临时移入该班，随后移出并复位到 1 班，运行后数据与运行前一致。
# ---------------------------------------------------------------------------
set -u
export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"

BASE="${BASE:-http://localhost:8080/api}"
STUDENT_ACCOUNT="${STUDENT_ACCOUNT:-2021001001}"
TEACHER_ACCOUNT="${TEACHER_ACCOUNT:-t001}"
ADMIN_ACCOUNT="${ADMIN_ACCOUNT:-admin}"
PASSWORD="${PASSWORD:-123456}"

OK=0
NG=0

login() {
  curl -s --noproxy '*' -X POST "$BASE/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"account\":\"$1\",\"password\":\"$2\"}" \
    | sed -n 's/.*"token":"\([^"]*\)".*/\1/p'
}

assert() {
  local label="$1" want="$2" json="$3"
  local got
  got=$(echo "$json" | sed -n 's/.*"code":\([0-9]*\).*/\1/p' | head -1)
  if [ "$got" = "$want" ]; then
    OK=$((OK + 1)); printf '  [PASS] %-34s code=%s\n' "$label" "$got"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-34s want=%s got=%s\n        %s\n' "$label" "$want" "$got" "$(echo "$json" | head -c 300)"
  fi
}

get()  { curl -s --noproxy '*' -X GET    "$BASE$3" -H "Authorization: Bearer $2" ${4:+--get --data-urlencode "$4"}; }
post() { curl -s --noproxy '*' -X POST   "$BASE$3" -H "Authorization: Bearer $2" -H "Content-Type: application/json" -d "$4"; }
put()  { curl -s --noproxy '*' -X PUT    "$BASE$3" -H "Authorization: Bearer $2" -H "Content-Type: application/json" -d "$4"; }
del()  { curl -s --noproxy '*' -X DELETE "$BASE$3" -H "Authorization: Bearer $2"; }

T_STUDENT=$(login "$STUDENT_ACCOUNT" "$PASSWORD")
T_TEACHER=$(login "$TEACHER_ACCOUNT" "$PASSWORD")
T_ADMIN=$(login "$ADMIN_ACCOUNT" "$PASSWORD")
if [ -z "$T_STUDENT" ] || [ -z "$T_TEACHER" ] || [ -z "$T_ADMIN" ]; then
  echo "登录失败：请确认后端已启动、三个测试账号可登录（学生 $STUDENT_ACCOUNT / 教师 $TEACHER_ACCOUNT / 管理员 $ADMIN_ACCOUNT）"
  exit 1
fi

echo "=== 1. 学生视角 ==="
assert "学生-我的班级"       200  "$(get x "$T_STUDENT" "/class/my")"
assert "学生-同班同学(脱敏)" 200  "$(get x "$T_STUDENT" "/class/my/students")"
assert "学生-越权看他班名单" 2007 "$(get x "$T_STUDENT" "/class/2/students")"
assert "学生-访问管理端"     1013 "$(get x "$T_STUDENT" "/admin/class")"

echo "=== 2. 教师视角 ==="
assert "教师-所教班级"       200  "$(get x "$T_TEACHER" "/class/teacher/mine")"
assert "教师-班级1学生名单"  200  "$(get x "$T_TEACHER" "/class/1/students")"
assert "教师-调用学生接口"   2005 "$(get x "$T_TEACHER" "/class/my")"

echo "=== 3. 管理端：查询 ==="
assert "管理员-分页列表"     200 "$(get x "$T_ADMIN" "/admin/class?current=1&size=10")"
assert "管理员-全部班级"     200 "$(get x "$T_ADMIN" "/admin/class/all")"
assert "管理员-班级详情"     200 "$(get x "$T_ADMIN" "/admin/class/1")"
assert "管理员-关键字搜索"   200 "$(get x "$T_ADMIN" "/admin/class" "keyword=软件工程")"
assert "管理员-候选(中文关键字)" 200 "$(get x "$T_ADMIN" "/admin/class/1/candidates" "keyword=张")"

echo "=== 4. 管理端：增删改 ==="
NEW=$(post x "$T_ADMIN" "/admin/class" '{"className":"2021级软件工程2班","grade":"2021级","major":"软件工程","college":"计算机与软件工程学院","counselor":"陈老师","remark":"冒烟测试班级"}')
assert "管理员-新增班级" 200 "$NEW"
CID=$(echo "$NEW" | sed -n 's/.*"id":\([0-9]*\).*/\1/p' | head -1)
echo "        临时班级ID=$CID"
assert "管理员-重名新增"       2002 "$(post x "$T_ADMIN" "/admin/class" '{"className":"2021级软件工程2班","grade":"2021级","major":"软件工程"}')"
assert "管理员-参数校验失败"   400  "$(post x "$T_ADMIN" "/admin/class" '{"className":"","grade":"2021级","major":"软件工程"}')"
assert "管理员-编辑班级"       200  "$(put x "$T_ADMIN" "/admin/class/$CID" '{"className":"2021级软件工程2班","grade":"2021级","major":"软件工程","college":"计算机与软件工程学院","counselor":"陈老师","remark":"已改名"}')"
assert "管理员-删除非空班级"   2008 "$(del x "$T_ADMIN" "/admin/class/1")"

echo "=== 5. 管理端：分班 / 移出 ==="
assert "管理员-分班候选"       200 "$(get x "$T_ADMIN" "/admin/class/$CID/candidates")"
assert "管理员-跨年级分班被拒" 500 "$(post x "$T_ADMIN" "/admin/class/$CID/students" '{"studentIds":[2]}')"
assert "管理员-分班2人"         200 "$(post x "$T_ADMIN" "/admin/class/$CID/students" '{"studentIds":[22,23]}')"
echo "        1班人数=$(get x "$T_ADMIN" "/admin/class/1" | sed -n 's/.*"studentCount":\([0-9]*\).*/\1/p' | head -1)  新班人数=$(get x "$T_ADMIN" "/admin/class/$CID" | sed -n 's/.*"studentCount":\([0-9]*\).*/\1/p' | head -1)"
assert "管理员-移出他班学生被拒" 404 "$(del x "$T_ADMIN" "/admin/class/1/students/22")"
assert "管理员-移出本班学生"      200 "$(del x "$T_ADMIN" "/admin/class/$CID/students/22")"
assert "管理员-仍有学生不可删"    2008 "$(del x "$T_ADMIN" "/admin/class/$CID")"
assert "管理员-移出最后一人"      200 "$(del x "$T_ADMIN" "/admin/class/$CID/students/23")"
assert "管理员-清空后可删除"      200 "$(del x "$T_ADMIN" "/admin/class/$CID")"

echo
echo "==== 结果：PASS=$OK  FAIL=$NG ===="
echo "提示：分班测试会临时移出学生 22 / 23，请确认其已复位到 1 班（必要时 UPDATE student SET class_id = 1 WHERE id IN (22,23)）。"
[ "$NG" -eq 0 ]
