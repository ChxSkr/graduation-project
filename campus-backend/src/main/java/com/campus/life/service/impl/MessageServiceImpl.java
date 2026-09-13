package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.MessageVO;
import com.campus.life.entity.Message;
import com.campus.life.entity.SysUser;
import com.campus.life.mapper.MessageMapper;
import com.campus.life.mapper.SysUserMapper;
import com.campus.life.service.MessageService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class MessageServiceImpl extends ServiceImpl<MessageMapper, Message> implements MessageService {

    private final SysUserMapper sysUserMapper;

    @Override
    public List<MessageVO> getMyMessages(Long userId, String type) {
        LambdaQueryWrapper<Message> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(Message::getReceiverId, userId);
        if (StringUtils.hasText(type)) {
            wrapper.eq(Message::getType, type);
        }
        wrapper.orderByDesc(Message::getCreateTime);
        List<Message> messages = list(wrapper);
        return messages.stream().map(this::convertToVO).collect(Collectors.toList());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void markAsRead(Long userId, Long messageId) {
        Message message = getById(messageId);
        if (message == null) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_EXIST);
        }
        if (!message.getReceiverId().equals(userId)) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_OWNER);
        }
        if (!Boolean.TRUE.equals(message.getIsRead())) {
            message.setIsRead(true);
            updateById(message);
            log.info("标记消息已读 | userId={} | messageId={}", userId, messageId);
        }
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void markAllAsRead(Long userId) {
        List<Message> unreadMessages = list(new LambdaQueryWrapper<Message>()
                .eq(Message::getReceiverId, userId)
                .eq(Message::getIsRead, false));
        for (Message message : unreadMessages) {
            message.setIsRead(true);
            updateById(message);
        }
        log.info("标记全部消息已读 | userId={} | count={}", userId, unreadMessages.size());
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteMessage(Long userId, Long messageId) {
        Message message = getById(messageId);
        if (message == null) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_EXIST);
        }
        if (!message.getReceiverId().equals(userId)) {
            throw new BusinessException(ResultCode.MESSAGE_NOT_OWNER);
        }
        removeById(messageId);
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
            SysUser sender = sysUserMapper.selectById(message.getSenderId());
            if (sender != null) {
                vo.setSenderName(sender.getName());
            }
        }
        return vo;
    }
}