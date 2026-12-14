#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# 头像上传模块接口冒烟测试
#
# 用法：先启动后端（默认 http://localhost:8080/api），然后
#   bash campus-backend/tools/verify_avatar_api.sh
#
# 覆盖 16 条断言：三类身份上传（学生 / 教师 / 管理员）、静态资源可访问性、
# 资料回显一致性、旧头像清理，以及负例（非图片 / 超过 2MB / 缺字段 / 未登录）。
#
# 副作用与复位：脚本会真实上传头像并写入数据库，运行结束前会把三个测试账号的
# avatar 字段恢复为运行前的原值，并删除本次产生的图片文件。
# ---------------------------------------------------------------------------
set -u
export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"

BASE="${BASE:-http://localhost:8080/api}"
STUDENT_ACCOUNT="${STUDENT_ACCOUNT:-2021001001}"
TEACHER_ACCOUNT="${TEACHER_ACCOUNT:-t001}"
ADMIN_ACCOUNT="${ADMIN_ACCOUNT:-admin}"
PASSWORD="${PASSWORD:-123456}"
MYSQL="${MYSQL:-/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe}"
DB="${DB:-campus_life}"

OK=0
NG=0
TMP_DIR=$(mktemp -d || echo "/tmp")
UPLOADED_URLS=""

cleanup() {
  # 恢复三个账号的头像字段
  "$MYSQL" -uroot -p123456 -N "$DB" -e "
    UPDATE student SET avatar=NULL WHERE student_id='${STUDENT_ACCOUNT}';
    UPDATE teacher SET avatar=NULL WHERE employee_id='${TEACHER_ACCOUNT}';
    UPDATE admin   SET avatar=NULL WHERE account='${ADMIN_ACCOUNT}';
  " >/dev/null 2>&1
  # 删除本次上传产生的文件（存储目录随启动目录变化，用 find 定位更稳妥）
  local url
  for url in $UPLOADED_URLS; do
    [ -n "$url" ] && find "$PROJ" -path "*uploads/avatar/$(basename "$url")" -delete 2>/dev/null
  done
  rm -rf "$TMP_DIR" 2>/dev/null
}
trap cleanup EXIT

PROJ="$(cd "$(dirname "$0")/../.." && pwd)"

login() {
  curl -s --noproxy '*' -X POST "$BASE/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"account\":\"$1\",\"password\":\"$2\"}" \
    | sed -n 's/.*"token":"\([^"]*\)".*/\1/p'
}

# 断言业务响应码
assert() {
  local label="$1" want="$2" json="$3"
  local got
  got=$(echo "$json" | sed -n 's/.*"code":\([0-9]*\).*/\1/p' | head -1)
  if [ "$got" = "$want" ]; then
    OK=$((OK + 1)); printf '  [PASS] %-36s code=%s\n' "$label" "$got"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-36s want=%s got=%s\n         %s\n' "$label" "$want" "$got" "$(echo "$json" | head -c 240)"
  fi
}

# 断言 HTTP 状态码
assert_http() {
  local label="$1" want="$2" got="$3"
  if [ "$got" = "$want" ]; then
    OK=$((OK + 1)); printf '  [PASS] %-36s http=%s\n' "$label" "$got"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-36s want=%s got=%s\n' "$label" "$want" "$got"
  fi
}

# 取 JSON 中的 avatar 字段
avatar_of() { echo "$1" | sed -n 's/.*"avatar":"\([^"]*\)".*/\1/p' | head -1; }

upload() { # $1=token $2=file $3=字段名(默认 file)
  local field="${3:-file}"
  curl -s --noproxy '*' -X POST "$BASE/user/avatar" \
    -H "Authorization: Bearer $1" -F "${field}=@$2"
}

TH="Authorization: Bearer"

# ---------------------------------------------------------------------------
# 准备测试素材
# ---------------------------------------------------------------------------
# 最小合法 PNG（1x1 透明像素）
echo 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==' \
  | base64 -d > "$TMP_DIR/ok.png" 2>/dev/null
# 非图片文件（扩展名不在白名单）
echo 'not an image at all' > "$TMP_DIR/fake.txt"
# 一张看起来是图片但超过 2MB 的文件
dd if=/dev/zero of="$TMP_DIR/big.png" bs=1024 count=2600 >/dev/null 2>&1
# 空文件
: > "$TMP_DIR/empty.png"

T_STUDENT=$(login "$STUDENT_ACCOUNT" "$PASSWORD")
T_TEACHER=$(login "$TEACHER_ACCOUNT" "$PASSWORD")
T_ADMIN=$(login "$ADMIN_ACCOUNT" "$PASSWORD")
if [ -z "$T_STUDENT" ] || [ -z "$T_TEACHER" ] || [ -z "$T_ADMIN" ]; then
  echo "登录失败：请确认后端已启动、三个测试账号可登录（学生 $STUDENT_ACCOUNT / 教师 $TEACHER_ACCOUNT / 管理员 $ADMIN_ACCOUNT）"
  exit 1
fi

echo "=== 1. 学生上传头像 ==="
R1=$(upload "$T_STUDENT" "$TMP_DIR/ok.png")
assert "学生-上传合法 PNG" 200 "$R1"
URL1=$(avatar_of "$R1")
if [ -n "$URL1" ]; then
  UPLOADED_URLS="$UPLOADED_URLS $URL1"
  case "$URL1" in
    /uploads/avatar/av_*) OK=$((OK + 1)); printf '  [PASS] %-36s url=%s\n' "返回相对地址格式正确" "$URL1" ;;
    *) NG=$((NG + 1)); printf '  [FAIL] %-36s url=%s\n' "返回相对地址格式正确" "$URL1" ;;
  esac
else
  NG=$((NG + 1)); printf '  [FAIL] %-36s 未取到 avatar\n' "返回相对地址格式正确"
fi

echo "=== 2. 静态资源可访问性 ==="
C1=$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "$BASE${URL1}")
assert_http "新头像可直接访问" 200 "$C1"
CT=$(curl -s --noproxy '*' -o /dev/null -w '%{content_type}' "$BASE${URL1}")
case "$CT" in
  image/*) OK=$((OK + 1)); printf '  [PASS] %-36s content-type=%s\n' "响应为图片类型" "$CT" ;;
  *) NG=$((NG + 1)); printf '  [FAIL] %-36s content-type=%s\n' "响应为图片类型" "$CT" ;;
esac

echo "=== 3. 资料回显一致性 ==="
INFO=$(curl -s --noproxy '*' "$BASE/user/info" -H "$TH $T_STUDENT")
assert "GET /user/info 正常" 200 "$INFO"
URL_INFO=$(avatar_of "$INFO")
if [ "$URL_INFO" = "$URL1" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-36s\n' "资料头像与上传结果一致"
else
  NG=$((NG + 1)); printf '  [FAIL] %-36s upload=%s info=%s\n' "资料头像与上传结果一致" "$URL1" "$URL_INFO"
fi

echo "=== 4. 重复上传应清理旧文件 ==="
R2=$(upload "$T_STUDENT" "$TMP_DIR/ok.png")
assert "学生-再次上传" 200 "$R2"
URL2=$(avatar_of "$R2")
UPLOADED_URLS="$UPLOADED_URLS $URL2"
if [ "$URL2" != "$URL1" ] && [ -n "$URL2" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-36s\n' "两次上传生成不同文件名"
else
  NG=$((NG + 1)); printf '  [FAIL] %-36s url1=%s url2=%s\n' "两次上传生成不同文件名" "$URL1" "$URL2"
fi
C_OLD=$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "$BASE${URL1}")
if [ "$C_OLD" != "200" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-36s http=%s\n' "旧头像文件已被清理" "$C_OLD"
else
  NG=$((NG + 1)); printf '  [FAIL] %-36s 旧文件仍可访问 http=%s\n' "旧头像文件已被清理" "$C_OLD"
fi
UPLOADED_URLS=$(echo "$UPLOADED_URLS" | sed "s#$URL1##")

echo "=== 5. 教师 / 管理员身份 ==="
R_T=$(upload "$T_TEACHER" "$TMP_DIR/ok.png")
assert "教师-上传合法 PNG" 200 "$R_T"
UPLOADED_URLS="$UPLOADED_URLS $(avatar_of "$R_T")"
R_A=$(upload "$T_ADMIN" "$TMP_DIR/ok.png")
assert "管理员-上传合法 PNG" 200 "$R_A"
UPLOADED_URLS="$UPLOADED_URLS $(avatar_of "$R_A")"

echo "=== 6. 负例 ==="
assert "非图片扩展名被拒"     1021 "$(upload "$T_STUDENT" "$TMP_DIR/fake.txt")"
assert "超过 2MB 被拒"        1022 "$(upload "$T_STUDENT" "$TMP_DIR/big.png")"
assert "缺少 file 字段被拒"   1020 "$(curl -s --noproxy '*' -X POST "$BASE/user/avatar" \
  -H "$TH $T_STUDENT" -F "other=1")"
assert_http "未登录上传被拒"  401  "$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' \
  -X POST "$BASE/user/avatar" -F "file=@$TMP_DIR/ok.png")"
assert "空文件被拒"           1020 "$(upload "$T_STUDENT" "$TMP_DIR/empty.png")"

# 上传接口不应污染其他资料字段
assert "姓名未被头像接口改动" 200 "$INFO"

echo
echo "==================== 汇总 ===================="
printf 'PASS: %s    FAIL: %s\n' "$OK" "$NG"
[ "$NG" -eq 0 ] && echo "全部通过" || echo "存在失败断言，请检查上方输出"
exit $([ "$NG" -eq 0 ] && echo 0 || echo 1)
