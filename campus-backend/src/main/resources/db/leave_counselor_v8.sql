-- 请假模块改造：辅导员审批 + 课程教师只读同步
-- 可重复执行；执行前建议备份 campus_life 库
-- 同时修正历史表 student_leave_application 与实体字段不一致的问题

DROP PROCEDURE IF EXISTS campus_leave_v8;
DELIMITER //
CREATE PROCEDURE campus_leave_v8()
BEGIN
  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'teacher' AND COLUMN_NAME = 'is_counselor') THEN
    ALTER TABLE teacher ADD COLUMN is_counselor TINYINT NOT NULL DEFAULT 0 COMMENT '是否辅导员：0-否 1-是' AFTER title;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'class_info' AND COLUMN_NAME = 'counselor_id') THEN
    ALTER TABLE class_info ADD COLUMN counselor_id BIGINT NULL COMMENT '辅导员教师ID（teacher.id）' AFTER counselor;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_course' AND COLUMN_NAME = 'course_ref_id') THEN
    ALTER TABLE student_course ADD COLUMN course_ref_id BIGINT NULL COMMENT '对应授课课表ID（teacher_course.id）' AFTER id;
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'leave_type')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'type') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN leave_type type VARCHAR(20) NOT NULL COMMENT '请假类型：personal/sick/official';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'start_time')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'start_date') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN start_time start_date DATE NOT NULL COMMENT '开始日期';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'end_time')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'end_date') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN end_time end_date DATE NOT NULL COMMENT '结束日期';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'proof_url')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'attachment') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN proof_url attachment VARCHAR(255) NULL COMMENT '证明材料URL';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'approve_remark')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'review_remark') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN approve_remark review_remark VARCHAR(255) NULL COMMENT '审批备注';
  END IF;

  IF EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'approver_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'teacher_id') THEN
    ALTER TABLE student_leave_application CHANGE COLUMN approver_id teacher_id BIGINT NULL COMMENT '审批教师ID（辅导员）';
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'duration') THEN
    ALTER TABLE student_leave_application ADD COLUMN duration INT NULL COMMENT '请假天数' AFTER end_date;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'counselor_id') THEN
    ALTER TABLE student_leave_application ADD COLUMN counselor_id BIGINT NULL COMMENT '辅导员教师ID（teacher.id）' AFTER teacher_id;
  END IF;

  IF NOT EXISTS (SELECT 1 FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'student_leave_application' AND COLUMN_NAME = 'course_teacher_id') THEN
    ALTER TABLE student_leave_application ADD COLUMN course_teacher_id BIGINT NULL COMMENT '课程授课教师ID（teacher.id）' AFTER counselor_id;
  END IF;
END//
DELIMITER ;

CALL campus_leave_v8();
DROP PROCEDURE campus_leave_v8;

-- 回填辅导员：按班级已有辅导员姓名匹配教师，并标记教师为辅导员
UPDATE class_info ci
  JOIN teacher t ON t.name = ci.counselor AND t.deleted = 0
SET ci.counselor_id = t.id,
    t.is_counselor = 1
WHERE ci.counselor_id IS NULL
  AND ci.counselor IS NOT NULL
  AND ci.counselor <> '';

-- 回填课程引用：学生课表与教师课表按课程维度匹配
UPDATE student_course sc
  JOIN teacher_course tc
    ON tc.name = sc.name
   AND tc.classroom <=> sc.classroom
   AND tc.day_of_week = sc.day_of_week
   AND tc.start_section = sc.start_section
   AND tc.end_section = sc.end_section
   AND tc.week_start = sc.week_start
   AND tc.week_end = sc.week_end
SET sc.course_ref_id = tc.id
WHERE sc.course_ref_id IS NULL;

-- 回填请假单字段
UPDATE student_leave_application
SET duration = DATEDIFF(end_date, start_date) + 1
WHERE duration IS NULL;

UPDATE student_leave_application la
  JOIN student_course sc ON sc.id = la.course_id
SET la.course_teacher_id = (SELECT tc.user_id FROM teacher_course tc WHERE tc.id = sc.course_ref_id LIMIT 1)
WHERE la.course_teacher_id IS NULL;

UPDATE student_leave_application la
  JOIN student s ON s.id = la.user_id
  JOIN class_info ci ON ci.id = s.class_id
SET la.counselor_id = ci.counselor_id,
    la.teacher_id = COALESCE(la.teacher_id, ci.counselor_id)
WHERE la.counselor_id IS NULL;
