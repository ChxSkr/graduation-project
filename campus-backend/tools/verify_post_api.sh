#!/usr/bin/env bash
# ---------------------------------------------------------------------------
# 校园广场动态模块接口冒烟测试
#
# 用法：先启动后端（默认 http://localhost:8080/api），然后
#   bash campus-backend/tools/verify_post_api.sh
#
# 覆盖：发布（含话题/配图）、分页列表、话题筛选、我的动态、点赞切换、
# 评论增查、配图上传，以及负例（未登录 / 空内容 / 超长内容 / 超量图片 /
# 跨身份越权 / 删除他人动态 / 非图片 / 超限图片）。
#
# 副作用与复位：脚本会真实写入动态/评论/点赞与图片文件，
# 运行结束前按记录的 ID 物理回滚（两张 post 表均无 deleted 列，删除即物理删除）。
# ---------------------------------------------------------------------------
set -u
export PATH="/usr/bin:/bin:/c/Windows/System32:/c/Windows:$PATH"

BASE="${BASE:-http://localhost:8080/api}"
STUDENT1="${STUDENT1:-2021001001}"
STUDENT2="${STUDENT2:-2021001002}"
TEACHER1="${TEACHER1:-t001}"
PASSWORD="${PASSWORD:-123456}"
MYSQL="${MYSQL:-/c/Program Files/MySQL/MySQL Server 8.0/bin/mysql.exe}"
DB="${DB:-campus_life}"
PROJ="$(cd "$(dirname "$0")/../.." && pwd)"

OK=0
NG=0
TMP_DIR=$(mktemp -d)
CREATED_IDS=""
UPLOADED_URLS=""
TH="Authorization: Bearer"

cleanup() {
  local id url
  for id in $CREATED_IDS; do
    "$MYSQL" -uroot -p123456 -N "$DB" -e "
      DELETE FROM student_post_comment WHERE post_id=$id;
      DELETE FROM student_post_like    WHERE post_id=$id;
      DELETE FROM student_post         WHERE id=$id;
      DELETE FROM teacher_post_comment WHERE post_id=$id;
      DELETE FROM teacher_post_like    WHERE post_id=$id;
      DELETE FROM teacher_post         WHERE id=$id;
    " >/dev/null 2>&1
  done
  for url in $UPLOADED_URLS; do
    [ -n "$url" ] && find "$PROJ" -path "*uploads/post/$(basename "$url")" -delete 2>/dev/null
  done
  rm -rf "$TMP_DIR" 2>/dev/null
}
trap cleanup EXIT

login() {
  curl -s --noproxy '*' -X POST "$BASE/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"account\":\"$1\",\"password\":\"$2\"}" \
    | sed -n 's/.*"token":"\([^"]*\)".*/\1/p'
}

assert() { # $1=label $2=期望业务码 $3=响应体
  local label="$1" want="$2" json="$3" got
  got=$(echo "$json" | sed -n 's/.*"code":\([0-9]*\).*/\1/p' | head -1)
  if [ "$got" = "$want" ]; then
    OK=$((OK + 1)); printf '  [PASS] %-38s code=%s\n' "$label" "$got"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-38s want=%s got=%s\n         %s\n' \
      "$label" "$want" "$got" "$(echo "$json" | head -c 240)"
  fi
}

assert_http() { # $1=label $2=期望 http $3=实际 http
  local label="$1" want="$2" got="$3"
  if [ "$got" = "$want" ]; then
    OK=$((OK + 1)); printf '  [PASS] %-38s http=%s\n' "$label" "$got"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-38s want=%s got=%s\n' "$label" "$want" "$got"
  fi
}

# 断言字段值：$1=label $2=响应体 $3=期望（固定字符串匹配，避免正则元字符误解析）
assert_has() {
  local label="$1" json="$2" want="$3"
  if echo "$json" | grep -qF -- "$want"; then
    OK=$((OK + 1)); printf '  [PASS] %-38s 含 %s\n' "$label" "$want"
  else
    NG=$((NG + 1)); printf '  [FAIL] %-38s 未含 %s\n         %s\n' "$label" "$want" "$(echo "$json" | head -c 240)"
  fi
}

# 取 JSON 首个 id 字段值（`"id":` 不会误匹配 `"userId":`）
id_of() { echo "$1" | sed -n 's/.*"id":\([0-9]*\).*/\1/p' | head -1; }

# 取 total 字段
total_of() { echo "$1" | sed -n 's/.*"total":\([0-9]*\).*/\1/p' | head -1; }

publish() { # $1=token $2=body
  curl -s --noproxy '*' -X POST "$BASE/post/publish" \
    -H "$TH $1" -H "Content-Type: application/json" -d "$2"
}

upload_post_image() { # $1=token $2=file
  curl -s --noproxy '*' -X POST "$BASE/post/image" -H "$TH $1" -F "file=@$2"
}

# ---------------------------------------------------------------------------
# 测试素材
# ---------------------------------------------------------------------------
# 最小合法 PNG（1x1 透明像素）
echo 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==' \
  | base64 -d > "$TMP_DIR/ok.png" 2>/dev/null
# 非图片（扩展名不在白名单）
echo 'not an image at all' > "$TMP_DIR/fake.txt"
# 6MB：超过业务层 5MB 上限（multipart 上限 10MB，因此会走到业务校验）
dd if=/dev/zero of="$TMP_DIR/post_big.png" bs=1024 count=6144 >/dev/null 2>&1
# 501 字内容（超过 500 上限）
LONG_CONTENT=$(head -c 501 /dev/zero | tr '\0' 'a')

echo "=========================================="
echo " 校园广场动态模块接口冒烟测试"
echo " BASE=$BASE"
echo "=========================================="

T_S1=$(login "$STUDENT1" "$PASSWORD")
T_S2=$(login "$STUDENT2" "$PASSWORD")
T_T1=$(login "$TEACHER1" "$PASSWORD")
if [ -z "$T_S1" ] || [ -z "$T_S2" ] || [ -z "$T_T1" ]; then
  echo "登录失败，请确认后端已启动且测试账号密码为 123456"
  echo "  student1=${T_S1:+ok} student2=${T_S2:+ok} teacher1=${T_T1:+ok}"
  exit 1
fi
echo "登录成功：$STUDENT1 / $STUDENT2 / $TEACHER1"

echo ""
echo "=== 1. 鉴权 ==="
assert_http "未登录访问动态列表被拦截" 401 \
  "$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "$BASE/post/list")"
assert_http "未登录发布被拦截" 401 \
  "$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' -X POST "$BASE/post/publish" \
     -H "Content-Type: application/json" -d '{"content":"x"}')"

echo ""
echo "=== 2. 发布 ==="
R=$(publish "$T_S1" '{"content":"冒烟测试动态A：图书馆复习中"}')
assert "学生发布动态（无话题）" 200 "$R"
assert_has "响应身份为学生" "$R" '"userType":"STUDENT"'
assert_has "回显作者昵称" "$R" '"nickname":"张三"'
assert_has "点赞数初始为 0" "$R" '"likeCount":0'
ID_A=$(id_of "$R"); CREATED_IDS="$CREATED_IDS $ID_A"

R=$(publish "$T_S1" '{"content":"冒烟测试动态B：二食堂麻辣香锅","topic":"美食分享","images":["/uploads/post/demo1.jpg","/uploads/post/demo2.jpg"]}')
assert "学生发布动态（话题+配图）" 200 "$R"
assert_has "回显话题" "$R" '"topic":"美食分享"'
assert_has "配图还原为数组" "$R" '"/uploads/post/demo1.jpg"'
ID_B=$(id_of "$R"); CREATED_IDS="$CREATED_IDS $ID_B"

echo ""
echo "=== 3. 发布负例 ==="
assert "空内容被拒" 400 "$(publish "$T_S1" '{"content":"   "}')"
assert "超过 500 字被拒" 400 "$(publish "$T_S1" "{\"content\":\"$LONG_CONTENT\"}")"
assert "超过 9 张图被拒" 400 "$(publish "$T_S1" '{"content":"图太多","images":["1","2","3","4","5","6","7","8","9","10"]}')"

echo ""
echo "=== 4. 列表与话题筛选 ==="
R=$(curl -s --noproxy '*' "$BASE/post/list?current=1&size=50" -H "$TH $T_S1")
assert "查询动态列表" 200 "$R"
assert_has "列表含刚发布的动态A" "$R" '冒烟测试动态A'
TOTAL_ALL=$(total_of "$R")
if [ "${TOTAL_ALL:-0}" -ge 2 ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=%s\n' "列表总数不少于 2" "$TOTAL_ALL"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want>=2 got=%s\n' "列表总数不少于 2" "$TOTAL_ALL"
fi

R=$(curl -s --noproxy '*' -G "$BASE/post/list" -H "$TH $T_S1" \
      --data-urlencode "topic=美食分享")
assert "按话题筛选（美食分享）" 200 "$R"
assert_has "筛选结果含动态B" "$R" '冒烟测试动态B'
TOTAL_TOPIC=$(total_of "$R")
if [ "${TOTAL_TOPIC:-0}" -ge 1 ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=%s\n' "话题筛选命中" "$TOTAL_TOPIC"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want>=1 got=%s\n' "话题筛选命中" "$TOTAL_TOPIC"
fi

R=$(curl -s --noproxy '*' -G "$BASE/post/list" -H "$TH $T_S1" \
      --data-urlencode "topic=不存在的话题XYZ")
assert "按不存在话题筛选" 200 "$R"
if [ "$(total_of "$R")" = "0" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=0\n' "不存在话题返回空列表"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want=0 got=%s\n' "不存在话题返回空列表" "$(total_of "$R")"
fi

R=$(curl -s --noproxy '*' -G "$BASE/post/list" -H "$TH $T_S1" \
      --data-urlencode "topic=全部")
assert "话题「全部」不筛选" 200 "$R"
if [ "$(total_of "$R")" = "$TOTAL_ALL" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=%s\n' "「全部」与不带话题一致" "$TOTAL_ALL"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want=%s got=%s\n' "「全部」与不带话题一致" "$TOTAL_ALL" "$(total_of "$R")"
fi

echo ""
echo "=== 5. 我的动态 ==="
R=$(curl -s --noproxy '*' "$BASE/post/my?current=1&size=50" -H "$TH $T_S1")
assert "查询我的动态" 200 "$R"
assert_has "我的动态含动态A" "$R" '冒烟测试动态A'
assert_has "全部标记为本人发布" "$R" '"mine":true'
if [ "$(total_of "$R")" -ge 2 ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=%s\n' "我的动态总数不少于 2" "$(total_of "$R")"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want>=2 got=%s\n' "我的动态总数不少于 2" "$(total_of "$R")"
fi

echo ""
echo "=== 6. 点赞切换 ==="
R=$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/like" -H "$TH $T_S1")
assert "点赞成功" 200 "$R"
assert_has "点赞后 liked=true" "$R" '"liked":true'
assert_has "点赞后 likeCount=1" "$R" '"likeCount":1'

R=$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/like" -H "$TH $T_S1")
assert "取消点赞成功" 200 "$R"
assert_has "取消后 liked=false" "$R" '"liked":false'
assert_has "取消后 likeCount=0" "$R" '"likeCount":0'

assert "点赞不存在的动态被拒" 3001 \
  "$(curl -s --noproxy '*' -X POST "$BASE/post/99999999/like" -H "$TH $T_S1")"

echo ""
echo "=== 7. 评论 ==="
R=$(curl -s --noproxy '*' "$BASE/post/$ID_A/comments" -H "$TH $T_S1")
assert "查询评论列表（初始为空）" 200 "$R"
assert_has "初始评论为空数组" "$R" '"data":[]'

R=$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/comments" \
      -H "$TH $T_S1" -H "Content-Type: application/json" \
      -d '{"content":"一起复习吧，我也在准备期末"}')
assert "发表评论" 200 "$R"
assert_has "评论回显昵称" "$R" '"nickname":"张三"'
assert_has "评论标记为本人" "$R" '"mine":true'

R=$(curl -s --noproxy '*' "$BASE/post/$ID_A/comments" -H "$TH $T_S2")
assert "另一学生查询同一动态评论" 200 "$R"
assert_has "评论列表含新评论" "$R" '一起复习吧'
assert_has "他人评论 mine=false" "$R" '"mine":false'

assert "空评论被拒" 400 \
  "$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/comments" \
     -H "$TH $T_S1" -H "Content-Type: application/json" -d '{"content":""}')"

R=$(curl -s --noproxy '*' "$BASE/post/list?current=1&size=50" -H "$TH $T_S1")
assert_has "列表回显评论数已累加" "$R" '"commentCount":1'

echo ""
echo "=== 8. 身份隔离（教师视角） ==="
R=$(curl -s --noproxy '*' "$BASE/post/list?current=1&size=50" -H "$TH $T_T1")
assert "教师查询教师动态表" 200 "$R"
if [ "$(total_of "$R")" = "0" ]; then
  OK=$((OK + 1)); printf '  [PASS] %-38s total=0\n' "教师列表看不到学生动态"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s want=0 got=%s\n' "教师列表看不到学生动态" "$(total_of "$R")"
fi
assert "教师点赞学生动态被拒" 3001 \
  "$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/like" -H "$TH $T_T1")"
assert "教师评论学生动态被拒" 3001 \
  "$(curl -s --noproxy '*' -X POST "$BASE/post/$ID_A/comments" -H "$TH $T_T1" \
     -H "Content-Type: application/json" -d '{"content":"越权"}')"
assert "教师删除学生动态被拒" 3001 \
  "$(curl -s --noproxy '*' -X DELETE "$BASE/post/$ID_A" -H "$TH $T_T1")"

echo ""
echo "=== 9. 删除与越权 ==="
R=$(publish "$T_S2" '{"content":"冒烟测试动态C：李四发布"}')
assert "学生2发布动态" 200 "$R"
ID_C=$(id_of "$R"); CREATED_IDS="$CREATED_IDS $ID_C"

assert "学生1删除他人动态被拒" 3002 \
  "$(curl -s --noproxy '*' -X DELETE "$BASE/post/$ID_C" -H "$TH $T_S1")"
assert "本人删除自己的动态" 200 \
  "$(curl -s --noproxy '*' -X DELETE "$BASE/post/$ID_C" -H "$TH $T_S2")"
assert "删除后再次删除被拒" 3001 \
  "$(curl -s --noproxy '*' -X DELETE "$BASE/post/$ID_C" -H "$TH $T_S2")"
# 已物理删除，无需再回滚
CREATED_IDS=$(echo "$CREATED_IDS" | sed "s/ $ID_C//")

echo ""
echo "=== 10. 配图上传 ==="
R=$(upload_post_image "$T_S1" "$TMP_DIR/ok.png")
assert "上传合法 PNG" 200 "$R"
URL=$(echo "$R" | sed -n 's/.*"data":"\([^"]*\)".*/\1/p' | head -1)
assert_has "返回动态配图相对地址" "$R" '/uploads/post/'
UPLOADED_URLS="$UPLOADED_URLS $URL"

if [ -n "$URL" ]; then
  assert_http "上传的图片可通过静态映射访问" 200 \
    "$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "$BASE$URL")"
else
  NG=$((NG + 1)); printf '  [FAIL] %-38s 未取得图片地址\n' "上传的图片可通过静态映射访问"
fi

assert "非图片扩展名被拒" 3005 "$(upload_post_image "$T_S1" "$TMP_DIR/fake.txt")"
assert "超过 5MB 被拒（业务层）" 3006 "$(upload_post_image "$T_S1" "$TMP_DIR/post_big.png")"
assert "缺少 file 字段被拒" 3004 \
  "$(curl -s --noproxy '*' -X POST "$BASE/post/image" -H "$TH $T_S1" -F "other=1")"
assert_http "未登录上传被拦截" 401 \
  "$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' -X POST "$BASE/post/image" -F "file=@$TMP_DIR/ok.png")"

echo ""
echo "=========================================="
printf ' 结果：PASS=%s  FAIL=%s\n' "$OK" "$NG"
echo "=========================================="
[ "$NG" -eq 0 ] || exit 1
