package com.campus.life.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 学生社团成员实体（student_club_member 表）
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("student_club_member")
public class StudentClubMember extends ClubMember {
}
