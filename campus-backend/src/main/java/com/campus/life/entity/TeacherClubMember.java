package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 教师社团成员实体（teacher_club_member 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("teacher_club_member")
public class TeacherClubMember extends ClubMember {
}
