package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.HomeworkCreateRequest;
import com.campus.life.dto.HomeworkSubmitRequest;
import com.campus.life.dto.HomeworkVO;
import com.campus.life.entity.Homework;
import com.campus.life.entity.HomeworkSubmission;
import com.campus.life.mapper.HomeworkMapper;
import com.campus.life.mapper.HomeworkSubmissionMapper;
import com.campus.life.service.HomeworkService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 作业服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class HomeworkServiceImpl extends ServiceImpl<HomeworkMapper, Homework> implements HomeworkService {

    private final HomeworkSubmissionMapper homeworkSubmissionMapper;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public HomeworkVO createHomework(Long teacherId, HomeworkCreateRequest request) {
        validateDeadline(request.getDeadline());

        Homework homework = new Homework();
        homework.setCourseId(request.getCourseId());
        homework.setCourseName(request.getCourseName());
        homework.setTeacherId(teacherId);
        homework.setTitle(request.getTitle());
        homework.setContent(request.getContent());
        homework.setType(request.getType());
        homework.setDeadline(request.getDeadline());
        homework.setStatus("published");
        save(homework);

        log.info("创建作业 | teacherId={} | homeworkId={} | title={}", teacherId, homework.getId(), homework.getTitle());

        return toVO(homework, teacherId, 0);
    }

    @Override
    public List<HomeworkVO> getCourseHomeworks(Long courseId) {
        List<Homework> list = list(new LambdaQueryWrapper<Homework>()
                .eq(Homework::getCourseId, courseId)
                .eq(Homework::getStatus, "published")
                .orderByDesc(Homework::getDeadline));
        return list.stream()
                .map(h -> {
                    long submissionCount = homeworkSubmissionMapper.selectCount(
                            new LambdaQueryWrapper<HomeworkSubmission>()
                                    .eq(HomeworkSubmission::getHomeworkId, h.getId()));
                    return toVO(h, h.getTeacherId(), (int) submissionCount);
                })
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public HomeworkSubmission submitHomework(Long userId, HomeworkSubmitRequest request) {
        Homework homework = getById(request.getHomeworkId());
        if (homework == null) {
            throw new BusinessException(ResultCode.HOMEWORK_NOT_EXIST);
        }

        checkDuplicateSubmission(userId, homework.getId());

        boolean deadlinePassed = LocalDateTime.now().isAfter(homework.getDeadline());

        HomeworkSubmission submission = new HomeworkSubmission();
        submission.setHomeworkId(homework.getId());
        submission.setUserId(userId);
        submission.setContent(request.getContent());
        submission.setAttachments(request.getAttachments());
        submission.setSubmitTime(LocalDateTime.now());
        submission.setStatus(deadlinePassed ? "late" : "submitted");
        homeworkSubmissionMapper.insert(submission);

        log.info("提交作业 | userId={} | homeworkId={} | status={}", userId, homework.getId(), submission.getStatus());

        return submission;
    }

    @Override
    public List<HomeworkSubmission> getMySubmissions(Long userId) {
        return homeworkSubmissionMapper.selectList(new LambdaQueryWrapper<HomeworkSubmission>()
                .eq(HomeworkSubmission::getUserId, userId)
                .orderByDesc(HomeworkSubmission::getSubmitTime));
    }

    /**
     * 校验截止时间不能早于当前时间
     */
    private void validateDeadline(LocalDateTime deadline) {
        if (deadline.isBefore(LocalDateTime.now())) {
            throw new BusinessException("截止时间不能早于当前时间");
        }
    }

    /**
     * 重复提交检查：同一用户对同一作业只能提交一次
     */
    private void checkDuplicateSubmission(Long userId, Long homeworkId) {
        Long count = homeworkSubmissionMapper.selectCount(new LambdaQueryWrapper<HomeworkSubmission>()
                .eq(HomeworkSubmission::getUserId, userId)
                .eq(HomeworkSubmission::getHomeworkId, homeworkId));
        if (count > 0) {
            throw new BusinessException(ResultCode.HOMEWORK_ALREADY_SUBMITTED);
        }
    }

    /**
     * 转换为 VO
     */
    private HomeworkVO toVO(Homework homework, Long teacherId, int submissionCount) {
        HomeworkVO vo = new HomeworkVO();
        vo.setId(homework.getId());
        vo.setCreateTime(homework.getCreateTime());
        vo.setUpdateTime(homework.getUpdateTime());
        vo.setCourseId(homework.getCourseId());
        vo.setCourseName(homework.getCourseName());
        vo.setTeacherId(teacherId);
        vo.setTitle(homework.getTitle());
        vo.setContent(homework.getContent());
        vo.setType(homework.getType());
        vo.setDeadline(homework.getDeadline());
        vo.setAttachments(homework.getAttachments());
        vo.setStatus(homework.getStatus());
        vo.setSubmissionCount(submissionCount);
        return vo;
    }
}