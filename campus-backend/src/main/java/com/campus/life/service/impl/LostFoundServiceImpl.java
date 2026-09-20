package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.LostFoundRequest;
import com.campus.life.entity.LostFound;
import com.campus.life.entity.StudentLostFound;
import com.campus.life.entity.TeacherLostFound;
import com.campus.life.mapper.StudentLostFoundMapper;
import com.campus.life.mapper.TeacherLostFoundMapper;
import com.campus.life.service.LostFoundService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.BeanUtils;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.CollectionUtils;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.stream.Collectors;

/**
 * 失物招领服务实现
 * 按当前登录用户类型在 student_* / teacher_* 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class LostFoundServiceImpl implements LostFoundService {

    private final StudentLostFoundMapper studentMapper;
    private final TeacherLostFoundMapper teacherMapper;

    @Override
    public Page<LostFound> pageList(Long current, Long size, String type, String category, String keyword) {
        if (currentType() == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherLostFound> wrapper = new LambdaQueryWrapper<TeacherLostFound>()
                    .orderByDesc(TeacherLostFound::getPublishTime);
            if (StringUtils.hasText(type) && !"all".equals(type)) {
                wrapper.eq(TeacherLostFound::getType, type);
            }
            if (StringUtils.hasText(category) && !"all".equals(category)) {
                wrapper.eq(TeacherLostFound::getCategory, category);
            }
            if (StringUtils.hasText(keyword)) {
                wrapper.and(w -> w.like(TeacherLostFound::getTitle, keyword)
                        .or().like(TeacherLostFound::getLocation, keyword));
            }
            return toBasePage(teacherMapper.selectPage(new Page<TeacherLostFound>(current, size), wrapper));
        }
        LambdaQueryWrapper<StudentLostFound> wrapper = new LambdaQueryWrapper<StudentLostFound>()
                .orderByDesc(StudentLostFound::getPublishTime);
        if (StringUtils.hasText(type) && !"all".equals(type)) {
            wrapper.eq(StudentLostFound::getType, type);
        }
        if (StringUtils.hasText(category) && !"all".equals(category)) {
            wrapper.eq(StudentLostFound::getCategory, category);
        }
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(StudentLostFound::getTitle, keyword)
                    .or().like(StudentLostFound::getLocation, keyword));
        }
        return toBasePage(studentMapper.selectPage(new Page<StudentLostFound>(current, size), wrapper));
    }

    @Override
    public Page<LostFound> myList(Long current, Long size, String type) {
        Long userId = UserContext.getUserId();
        if (userId == null) {
            throw new BusinessException(ResultCode.UNAUTHORIZED, "未登录");
        }
        if (currentType() == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherLostFound> wrapper = new LambdaQueryWrapper<TeacherLostFound>()
                    .eq(TeacherLostFound::getUserId, userId)
                    .orderByDesc(TeacherLostFound::getPublishTime);
            if (StringUtils.hasText(type) && !"all".equals(type)) {
                wrapper.eq(TeacherLostFound::getType, type);
            }
            return toBasePage(teacherMapper.selectPage(new Page<TeacherLostFound>(current, size), wrapper));
        }
        LambdaQueryWrapper<StudentLostFound> wrapper = new LambdaQueryWrapper<StudentLostFound>()
                .eq(StudentLostFound::getUserId, userId)
                .orderByDesc(StudentLostFound::getPublishTime);
        if (StringUtils.hasText(type) && !"all".equals(type)) {
            wrapper.eq(StudentLostFound::getType, type);
        }
        return toBasePage(studentMapper.selectPage(new Page<StudentLostFound>(current, size), wrapper));
    }

    @Override
    public LostFound getDetail(Long id) {
        LostFound item = selectById(id, currentType());
        if (item == null) {
            throw new BusinessException(ResultCode.LOST_FOUND_NOT_EXIST);
        }
        return item;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public LostFound publish(LostFoundRequest request) {
        if (!"lost".equals(request.getType()) && !"found".equals(request.getType())) {
            throw new BusinessException("类型必须为 lost 或 found");
        }
        LostFound item = newRecord();
        BeanUtils.copyProperties(request, item);
        item.setUserId(UserContext.getUserId());
        item.setStatus("active");
        item.setPublishTime(LocalDateTime.now());
        if (request.getEventTime() == null) {
            item.setEventTime(LocalDateTime.now());
        }
        if (!CollectionUtils.isEmpty(request.getImages())) {
            item.setImages(request.getImages().stream().collect(Collectors.joining(",")));
        }
        insertItem(item);
        log.info("发布失物招领 | userId={} | id={} | type={}", item.getUserId(), item.getId(), item.getType());
        return item;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public LostFound complete(Long id) {
        LostFound item = getOwnedItem(id);
        item.setStatus("completed");
        updateItem(item);
        return item;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void delete(Long id) {
        LostFound item = getOwnedItem(id);
        deleteById(item.getId(), currentType());
    }

    /**
     * 获取当前用户拥有的失物招领信息
     */
    private LostFound getOwnedItem(Long id) {
        LostFound item = selectById(id, currentType());
        if (item == null) {
            throw new BusinessException(ResultCode.LOST_FOUND_NOT_EXIST);
        }
        Long currentUserId = UserContext.getUserId();
        if (currentUserId == null || !item.getUserId().equals(currentUserId)) {
            throw new BusinessException(ResultCode.FORBIDDEN, "无权操作此信息");
        }
        return item;
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private LostFound newRecord() {
        return currentType() == UserType.TEACHER ? new TeacherLostFound() : new StudentLostFound();
    }

    private LostFound selectById(Long id, UserType type) {
        if (type == UserType.TEACHER) {
            return teacherMapper.selectById(id);
        }
        return studentMapper.selectById(id);
    }

    private void insertItem(LostFound item) {
        if (item instanceof TeacherLostFound) {
            teacherMapper.insert((TeacherLostFound) item);
        } else {
            studentMapper.insert((StudentLostFound) item);
        }
    }

    private void updateItem(LostFound item) {
        if (item instanceof TeacherLostFound) {
            teacherMapper.updateById((TeacherLostFound) item);
        } else {
            studentMapper.updateById((StudentLostFound) item);
        }
    }

    private void deleteById(Long id, UserType type) {
        if (type == UserType.TEACHER) {
            teacherMapper.deleteById(id);
        } else {
            studentMapper.deleteById(id);
        }
    }

    private Page<LostFound> toBasePage(Page<? extends LostFound> page) {
        Page<LostFound> result = new Page<>(page.getCurrent(), page.getSize());
        result.setTotal(page.getTotal());
        result.setRecords(new ArrayList<LostFound>(page.getRecords()));
        return result;
    }
}
