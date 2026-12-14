-- =====================================================================
-- 演示补数据脚本（2026-12-11，中期答辩录制用）
-- 库：campus_life    账号：root/123456
-- 说明：仅新增「公告 / 广场动态 / 广场评论」，并把历史待审批调课单驳回；
--       不改任何业务代码与表结构。文末附清理语句，录完可直接执行。
-- 执行：mysql --host=127.0.0.1 --user=root --database=campus_life --default-character-set=utf8mb4 < demo_seed_20261211.sql
-- =====================================================================

-- 1) 公告：补 4 条已上架（原有 1 条已上架，合计 5 条）
INSERT INTO news (title, summary, content, category_code, cover_image, author, views, status, publish_time)
VALUES
('关于2026年寒假放假及返校安排的通知',
 '寒假自2026年1月12日开始，2月28日返校报到，3月2日正式上课。',
 '各学院、各部门：\n根据学校教学计划，2026年寒假安排如下：\n一、放假时间：2026年1月12日至2月27日。\n二、返校报到：2月28日至3月1日，学生凭校园卡返校住宿。\n三、正式上课：3月2日（第1教学周）。\n请同学们合理安排行程，离校前关闭宿舍水电，注意旅途安全。',
 'notice', NULL, '系统管理员', 0, 1, '2026-12-11 08:30:00'),
('第15教学周教学检查与期末考试安排说明',
 '第15周开展课堂教学检查，第17周起进入期末考试周，考试安排以教务系统为准。',
 '各教学单位：\n第15教学周（12月7日至12月11日）开展期中教学检查，重点检查课堂到课率与教学进度。\n期末考试周自第17周开始，具体场次与考场以教务系统发布为准。\n请任课教师按时提交课程考核方案，学生按班级课表参加考试。',
 'academic', NULL, '系统管理员', 0, 1, '2026-12-10 15:00:00'),
('2026年校园文化艺术节闭幕式圆满举行',
 '历时两周的校园文化艺术节在校大学生活动中心闭幕，共吸引3000余名师生参与。',
 '12月9日晚，2026年校园文化艺术节闭幕式在校大学生活动中心举行。\n本届艺术节共设置合唱、舞蹈、摄影、书法等12个展演单元，参与师生3000余人次。\n闭幕式上，校合唱团与各学院代表队带来了精彩演出，现场颁发了优秀组织奖与最佳表演奖。',
 'campus', NULL, '系统管理员', 0, 1, '2026-12-09 19:20:00'),
('2026届毕业生冬季双选会岗位信息发布',
 '12月18日冬季双选会将在体育馆举行，首批86家企业、1200余个岗位已发布。',
 '2026届毕业生冬季双选会定于12月18日9:00—15:00在体育馆举行。\n首批参会企业86家，提供软件开发、数据分析、智能制造等岗位1200余个。\n请毕业生提前在就业信息网投递简历，携带校园卡与学生证入场。',
 'job', NULL, '系统管理员', 0, 1, '2026-12-08 10:00:00');

-- 2) 校园广场：补 3 条动态（含 1 条匿名、2 条图文），合计 5 条
INSERT INTO student_post (user_id, content, images, video_url, topic, anonymous, like_count, comment_count, status, create_time)
VALUES
(8, '图书馆三楼靠窗的位置下午三点光线最好，带着电脑来写课程设计效率翻倍。',
 'http://10.0.2.2:8080/api/uploads/post/demo_lib_window.jpg,http://10.0.2.2:8080/api/uploads/post/demo_track_sunset.jpg',
 NULL, '学习打卡', 0, 6, 2, 1, '2026-12-11 14:20:00'),
(10, '今天在食堂二楼吃到新出的麻辣香锅，味道不错，就是排队有点久。',
 NULL, NULL, '校园生活', 1, 12, 1, 1, '2026-12-11 13:05:00'),
(13, '晚上八点操场夜跑五公里打卡，今天人特别多。',
 'http://10.0.2.2:8080/api/uploads/post/demo_track_sunset.jpg',
 NULL, '运动日常', 0, 4, 0, 1, '2026-12-10 20:15:00');

-- 3) 广场评论：与上面 comment_count 对齐
INSERT INTO student_post_comment (post_id, user_id, content, create_time)
SELECT p.id, 13, '同感，靠窗的位置基本抢不到', '2026-12-11 14:35:00'
  FROM student_post p WHERE p.content LIKE '图书馆三楼靠窗的位置%' LIMIT 1;
INSERT INTO student_post_comment (post_id, user_id, content, create_time)
SELECT p.id, 21, '明天下午一起去占座', '2026-12-11 14:41:00'
  FROM student_post p WHERE p.content LIKE '图书馆三楼靠窗的位置%' LIMIT 1;
INSERT INTO student_post_comment (post_id, user_id, content, create_time)
SELECT p.id, 6, '我排了二十分钟，确实值', '2026-12-11 13:22:00'
  FROM student_post p WHERE p.content LIKE '今天在食堂二楼吃到%' LIMIT 1;

-- 4) 调课：驳回「编译原理」历史待审批单（避免审批镜头点错）
UPDATE course_change_request
   SET status = 'rejected',
       approver_id = 1,
       review_remark = '历史申请，管理员驳回',
       update_time = NOW()
 WHERE id = 1 AND status = 'pending';

-- =====================================================================
-- 清理（录完或需要复位时执行；只删本次新增内容）
-- =====================================================================
-- DELETE FROM news WHERE title IN (
--   '关于2026年寒假放假及返校安排的通知',
--   '第15教学周教学检查与期末考试安排说明',
--   '2026年校园文化艺术节闭幕式圆满举行',
--   '2026届毕业生冬季双选会岗位信息发布');
-- DELETE c FROM student_post_comment c JOIN student_post p ON c.post_id = p.id
--   WHERE p.content LIKE '图书馆三楼靠窗的位置%' OR p.content LIKE '今天在食堂二楼吃到%';
-- DELETE FROM student_post WHERE content LIKE '图书馆三楼靠窗的位置%'
--    OR content LIKE '今天在食堂二楼吃到%' OR content LIKE '晚上八点操场夜跑五公里%';
-- DELETE FROM student_post_like WHERE post_id NOT IN (SELECT id FROM student_post);
-- UPDATE course_change_request SET status='pending', approver_id=NULL, review_remark=NULL WHERE id = 1;
-- 图片文件：campus-backend/uploads/post/demo_lib_window.jpg、demo_track_sunset.jpg 可直接删除
