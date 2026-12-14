package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.MessageVO;
import com.campus.life.service.MessageService;
import com.campus.life.utils.UserContext;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * 消息控制器
 * 路径前缀：/messages
 * 提供消息的查询、标记已读、全部已读、删除等功能
 */
@RestController
@RequestMapping("/messages")
@RequiredArgsConstructor
public class MessageController {

    private final MessageService messageService;

    /**
     * 查询我的消息列表
     * GET /api/messages?type=system
     */
    @GetMapping
    public Result<List<MessageVO>> getMyMessages(@RequestParam(required = false) String type) {
        Long userId = UserContext.getUserId();
        return Result.success(messageService.getMyMessages(userId, type));
    }

    /**
     * 标记已读
     * PUT /api/messages/{id}/read
     */
    @PutMapping("/{id}/read")
    public Result<Void> markAsRead(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        messageService.markAsRead(userId, id);
        return Result.success(null, "标记已读成功");
    }

    /**
     * 全部已读
     * PUT /api/messages/read-all
     */
    @PutMapping("/read-all")
    public Result<Void> markAllAsRead() {
        Long userId = UserContext.getUserId();
        messageService.markAllAsRead(userId);
        return Result.success(null, "全部标记已读成功");
    }

    /**
     * 删除消息
     * DELETE /api/messages/{id}
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteMessage(@PathVariable Long id) {
        Long userId = UserContext.getUserId();
        messageService.deleteMessage(userId, id);
        return Result.success(null, "删除消息成功");
    }
}