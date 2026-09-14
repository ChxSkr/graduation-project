DELETE FROM sys_user WHERE student_id = 't001';
INSERT INTO sys_user (student_id, password, name, college, major, title, role, status, deleted) VALUES ('t001', '$2a$10$bFodZPzPTxOvrx45ntUx6OrfweQNF.ha7WefyLmnoXKEe80vn8yka', '王老师', '计算机与软件工程学院', '软件工程', '副教授', 'TEACHER', 1, 0);
