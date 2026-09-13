package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.HomeworkCreateRequest;
import com.campus.life.dto.HomeworkSubmitRequest;
import com.campus.life.dto.HomeworkVO;
import com.campus.life.entity.Homework;
import com.campus.life.entity.HomeworkSubmission;

import java.util.List;

/**
 * 作业服务接口
 */
public interface HomeworkService extends IService<Homework> {

    /**
     * 创建作业
     *
     * @param teacherId 教师ID
     * @param request   创建作业请求
     * @return 作业VO
     */
    HomeworkVO createHomework(Long teacherId, HomeworkCreateRequest request);

    /**
     * 获取课程的作业列表
     *
     * @param courseId 课程ID
     * @return 作业VO列表
     */
    List<HomeworkVO> getCourseHomeworks(Long courseId);

    /**
     * 提交作业
     *
     * @param userId  用户ID
     * @param request 提交作业请求
     * @return 作业提交记录
     */
    HomeworkSubmission submitHomework(Long userId, HomeworkSubmitRequest request);

    /**
     * 获取我的作业提交记录
     *
     * @param userId 用户ID
     * @return 作业提交记录列表
     */
    List<HomeworkSubmission> getMySubmissions(Long userId);
}