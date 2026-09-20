package com.campus.life.service;

import com.campus.life.dto.MessageVO;

import java.util.List;

public interface MessageService {

    List<MessageVO> getMyMessages(Long userId, String type);

    void markAsRead(Long userId, Long messageId);

    void markAllAsRead(Long userId);

    void deleteMessage(Long userId, Long messageId);
}
