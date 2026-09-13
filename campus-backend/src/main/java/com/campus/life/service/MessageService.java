package com.campus.life.service;

import com.baomidou.mybatisplus.extension.service.IService;
import com.campus.life.dto.MessageVO;
import com.campus.life.entity.Message;

import java.util.List;

public interface MessageService extends IService<Message> {

    List<MessageVO> getMyMessages(Long userId, String type);

    void markAsRead(Long userId, Long messageId);

    void markAllAsRead(Long userId);

    void deleteMessage(Long userId, Long messageId);
}