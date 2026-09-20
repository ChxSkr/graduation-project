package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.campus.life.common.BusinessException;
import com.campus.life.common.IdentityUser;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.dto.MessageVO;
import com.campus.life.entity.Message;
import com.campus.life.entity.StudentMessage;
import com.campus.life.entity.TeacherMessage;
import com.campus.life.mapper.StudentMessageMapper;
import com.campus.life.mapper.TeacherMessageMapper;
import com.campus.life.service.IdentityService;
import com.campus.life.service.MessageService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 消息服务实现
 * 按当前登录用户类型在 student_* / teacher_* 两套表之间派发
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MessageServiceImpl implements MessageService {

    private final StudentMessageMapper studentMapper;
    private final TeacherMessageMapper teacherMapper;
    private final IdentityService identityService;

    @Override
    public List<MessageVO> getMyMessages(Long userId, String type) {
        List<Message> messages = selectByReceiver(userId, currentType(), type);
        return messages.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void markAsRead(Long userId, Long messageId) {
        Message message = selectById(messageId, currentType());
        if (message == null) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_EXIST);
        }
        if (!message.getReceiverId().equals(userId)) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_OWNER);
        }
        if (!Boolean.TRUE.equals(message.getIsRead())) {
            message.setIsRead(true);
            updateMessage(message);
            log.info("标记消息已读 | userId={} | messageId={}", userId, messageId);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void markAllAsRead(Long userId) {
        List<Message> unreadMessages = selectUnreadByReceiver(userId, currentType());
        for (Message message : unreadMessages) {
            message.setIsRead(true);
            updateMessage(message);
        }
        log.info("标记全部消息已读 | userId={} | count={}", userId, unreadMessages.size());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteMessage(Long userId, Long messageId) {
        Message message = selectById(messageId, currentType());
        if (message == null) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_EXIST);
        }
        if (!message.getReceiverId().equals(userId)) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_OWNER);
        }
        deleteById(messageId, currentType());
        log.info("删除消息 | userId={} | messageId={}", userId, messageId);
    }

    private MessageVO convertToVO(Message message) {
        MessageVO vo = new MessageVO();
        vo.setId(message.getId());
        vo.setCreateTime(message.getCreateTime());
        vo.setUpdateTime(message.getUpdateTime());
        vo.setSenderId(message.getSenderId());
        vo.setReceiverId(message.getReceiverId());
        vo.setType(message.getType());
        vo.setTitle(message.getTitle());
        vo.setContent(message.getContent());
        vo.setIsRead(message.getIsRead());
        vo.setRelatedId(message.getRelatedId());
        vo.setRelatedType(message.getRelatedType());
        if (message.getSenderId() != null) {
            IdentityUser sender = identityService.findById(message.getSenderId(), null);
            if (sender != null) {
                vo.setSenderName(sender.getName());
            }
        }
        return vo;
    }

    private UserType currentType() {
        UserType type = UserContext.getUserTypeEnum();
        return type == null ? UserType.STUDENT : type;
    }

    private Message selectById(Long messageId, UserType type) {
        if (type == UserType.TEACHER) {
            return teacherMapper.selectById(messageId);
        }
        return studentMapper.selectById(messageId);
    }

    private void updateMessage(Message message) {
        if (message instanceof TeacherMessage) {
            teacherMapper.updateById((TeacherMessage) message);
        } else {
            studentMapper.updateById((StudentMessage) message);
        }
    }

    private void deleteById(Long messageId, UserType type) {
        if (type == UserType.TEACHER) {
            teacherMapper.deleteById(messageId);
        } else {
            studentMapper.deleteById(messageId);
        }
    }

    private List<Message> selectByReceiver(Long userId, UserType type, String messageType) {
        if (type == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherMessage> wrapper = new LambdaQueryWrapper<TeacherMessage>()
                    .eq(TeacherMessage::getReceiverId, userId)
                    .orderByDesc(TeacherMessage::getCreateTime);
            if (StringUtils.hasText(messageType)) {
                wrapper.eq(TeacherMessage::getType, messageType);
            }
            return new ArrayList<>(teacherMapper.selectList(wrapper));
        }
        LambdaQueryWrapper<StudentMessage> wrapper = new LambdaQueryWrapper<StudentMessage>()
                .eq(StudentMessage::getReceiverId, userId)
                .orderByDesc(StudentMessage::getCreateTime);
        if (StringUtils.hasText(messageType)) {
            wrapper.eq(StudentMessage::getType, messageType);
        }
        return new ArrayList<>(studentMapper.selectList(wrapper));
    }

    private List<Message> selectUnreadByReceiver(Long userId, UserType type) {
        if (type == UserType.TEACHER) {
            LambdaQueryWrapper<TeacherMessage> wrapper = new LambdaQueryWrapper<TeacherMessage>()
                    .eq(TeacherMessage::getReceiverId, userId)
                    .eq(TeacherMessage::getIsRead, false);
            return new ArrayList<>(teacherMapper.selectList(wrapper));
        }
        LambdaQueryWrapper<StudentMessage> wrapper = new LambdaQueryWrapper<StudentMessage>()
                .eq(StudentMessage::getReceiverId, userId)
                .eq(StudentMessage::getIsRead, false);
        return new ArrayList<>(studentMapper.selectList(wrapper));
    }
}
