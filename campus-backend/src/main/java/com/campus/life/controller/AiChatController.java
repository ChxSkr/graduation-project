package com.campus.life.controller;

import com.campus.life.common.Result;
import com.campus.life.dto.AiChatRequest;
import com.campus.life.dto.AiChatResponse;
import com.campus.life.dto.AiConversationVO;
import com.campus.life.dto.AiMessageVO;
import com.campus.life.service.AiChatService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/**
 * AI 校园助手 Controller
 * 路径前缀：/ai（需登录，JwtInterceptor 不放行）
 */
@RestController
@RequestMapping("/ai")
@RequiredArgsConstructor
public class AiChatController {

    private final AiChatService aiChatService;

    /**
     * 发送消息并获取 AI 回复
     * POST /api/ai/chat
     */
    @PostMapping("/chat")
    public Result<AiChatResponse> chat(@Valid @RequestBody AiChatRequest request) {
        return Result.success(aiChatService.chat(request));
    }

    /**
     * 当前用户的会话列表
     * GET /api/ai/conversations
     */
    @GetMapping("/conversations")
    public Result<List<AiConversationVO>> conversations() {
        return Result.success(aiChatService.listConversations());
    }

    /**
     * 会话消息历史
     * GET /api/ai/conversations/{id}/messages
     */
    @GetMapping("/conversations/{id}/messages")
    public Result<List<AiMessageVO>> messages(@PathVariable Long id) {
        return Result.success(aiChatService.listMessages(id));
    }

    /**
     * 置顶 / 取消置顶会话
     * PUT /api/ai/conversations/{id}/pin?pinned=true|false
     */
    @PutMapping("/conversations/{id}/pin")
    public Result<Void> pinConversation(@PathVariable Long id, @RequestParam boolean pinned) {
        aiChatService.pinConversation(id, pinned);
        return Result.success();
    }

    /**
     * 删除会话
     * DELETE /api/ai/conversations/{id}
     */
    @DeleteMapping("/conversations/{id}")
    public Result<Void> deleteConversation(@PathVariable Long id) {
        aiChatService.deleteConversation(id);
        return Result.success();
    }
}
