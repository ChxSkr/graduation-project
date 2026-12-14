package com.campus.life.ai;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * 智谱 GLM 配置项（application.yml 中 ai.glm 前缀）
 */
@Data
@Component
@ConfigurationProperties(prefix = "ai.glm")
public class GlmProperties {

    /** API 地址（OpenAI 兼容端点） */
    private String baseUrl = "https://open.bigmodel.cn/api/paas/v4";

    /** API Key（环境变量 GLM_API_KEY 注入） */
    private String apiKey = "";

    /** 模型名 */
    private String model = "glm-4-flash";

    /** 单轮对话携带的历史消息条数上限 */
    private int maxHistoryMessages = 12;

    /** 工具调用循环最大轮数 */
    private int maxToolRounds = 5;

    /** 调用超时（秒） */
    private int timeoutSeconds = 60;
}
