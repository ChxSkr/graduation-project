package com.campus.life.service.impl;

import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.common.UserType;
import com.campus.life.service.FileStorageService;
import jakarta.annotation.PostConstruct;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;

/**
 * 本地磁盘文件存储实现。
 *
 * <p>设计要点：
 * <ul>
 *   <li>文件名完全由服务端生成，<b>不采用客户端原始文件名</b>，从根上规避路径穿越与覆盖攻击；</li>
 *   <li>扩展名走白名单（jpg/jpeg/png/gif/webp/bmp），对客户端声明的 contentType 不作信任；</li>
 *   <li>目录按相对启动目录解析后转绝对路径，保证静态资源映射与写入目录严格一致；</li>
 *   <li>删除旧头像属「尽力而为」，任何异常只记日志不抛出，避免影响上传主流程。</li>
 * </ul>
 */
@Slf4j
@Service
public class FileStorageServiceImpl implements FileStorageService {

    private static final DateTimeFormatter FILE_TIME_FORMAT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");

    /** 扩展名白名单：客户端给的扩展名 ->
     * 规范扩展名（统一小写，避免 JPG / jpg 落成两个文件后缀） */
    private static final Map<String, String> ALLOWED_EXTENSIONS = new HashMap<String, String>();

    static {
        ALLOWED_EXTENSIONS.put("jpg", "jpg");
        ALLOWED_EXTENSIONS.put("jpeg", "jpg");
        ALLOWED_EXTENSIONS.put("png", "png");
        ALLOWED_EXTENSIONS.put("gif", "gif");
        ALLOWED_EXTENSIONS.put("webp", "webp");
        ALLOWED_EXTENSIONS.put("bmp", "bmp");
    }

    @Value("${file.upload.avatar-dir:./uploads/avatar}")
    private String avatarDir;

    @Value("${file.upload.avatar-url-prefix:/uploads/avatar/}")
    private String avatarUrlPrefix;

    @Value("${file.upload.post-dir:./uploads/post}")
    private String postDir;

    @Value("${file.upload.post-url-prefix:/uploads/post/}")
    private String postUrlPrefix;

    /** 头像目录绝对路径 */
    private Path avatarRoot;

    /** 对外访问前缀，统一保证以 / 开头并以 / 结尾 */
    private String normalizedUrlPrefix;

    /** 动态配图目录绝对路径 */
    private Path postRoot;

    /** 动态配图对外访问前缀，统一保证以 / 开头并以 / 结尾 */
    private String normalizedPostUrlPrefix;

    @PostConstruct
    public void init() {
        this.avatarRoot = initRoot(avatarDir, "头像");
        this.normalizedUrlPrefix = normalizePrefix(avatarUrlPrefix, "/uploads/avatar/");
        this.postRoot = initRoot(postDir, "动态配图");
        this.normalizedPostUrlPrefix = normalizePrefix(postUrlPrefix, "/uploads/post/");
    }

    /** 解析目录为绝对路径并确保存在 */
    private Path initRoot(String dir, String label) {
        Path root = Paths.get(dir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(root);
            log.info("{}存储目录已就绪: {}", label, root);
        } catch (IOException e) {
            log.error("创建{}存储目录失败: {}", label, root, e);
        }
        return root;
    }

    /** 统一保证前缀以 / 开头并以 / 结尾 */
    private String normalizePrefix(String prefix, String fallback) {
        String value = prefix == null ? fallback : prefix.trim();
        if (!value.startsWith("/")) {
            value = "/" + value;
        }
        if (!value.endsWith("/")) {
            value = value + "/";
        }
        return value;
    }

    @Override
    public String saveAvatar(MultipartFile file, UserType userType, Long userId) {
        return saveImage(file, avatarRoot, normalizedUrlPrefix, "av_", userType, userId,
                MAX_AVATAR_SIZE, "头像",
                ResultCode.AVATAR_EMPTY, ResultCode.AVATAR_TOO_LARGE,
                ResultCode.AVATAR_TYPE_UNSUPPORTED, ResultCode.AVATAR_SAVE_FAILED);
    }

    @Override
    public String savePostImage(MultipartFile file, UserType userType, Long userId) {
        return saveImage(file, postRoot, normalizedPostUrlPrefix, "ps_", userType, userId,
                MAX_POST_IMAGE_SIZE, "动态配图",
                ResultCode.POST_IMAGE_EMPTY, ResultCode.POST_IMAGE_TOO_LARGE,
                ResultCode.POST_IMAGE_TYPE_UNSUPPORTED, ResultCode.POST_IMAGE_SAVE_FAILED);
    }

    /**
     * 图片落盘的统一实现：校验 → 服务端生成文件名 → 写入 → 返回相对 URL
     */
    private String saveImage(MultipartFile file, Path root, String urlPrefix, String namePrefix,
                             UserType userType, Long userId, long maxSize, String label,
                             ResultCode emptyCode, ResultCode tooLargeCode,
                             ResultCode unsupportedCode, ResultCode failedCode) {
        if (file == null || file.isEmpty()) {
            throw new BusinessException(emptyCode);
        }
        if (file.getSize() > maxSize) {
            throw new BusinessException(tooLargeCode);
        }

        String extension = resolveExtension(file.getOriginalFilename());
        if (extension == null) {
            throw new BusinessException(unsupportedCode);
        }

        String fileName = buildFileName(namePrefix, userType, userId, extension);
        Path target = root.resolve(fileName).normalize();
        // 双保险：生成的文件名不含路径分隔符，此处再校验一次必须落在目标目录内
        if (!target.startsWith(root)) {
            throw new BusinessException(failedCode);
        }

        try (InputStream in = file.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        } catch (IOException e) {
            log.error("{}写入失败: {}", label, target, e);
            throw new BusinessException(failedCode);
        }

        String url = urlPrefix + fileName;
        log.info("{}上传成功: userType={}, userId={}, url={}", label, userType, userId, url);
        return url;
    }

    @Override
    public void deleteAvatar(String avatarUrl) {
        if (avatarUrl == null || avatarUrl.trim().isEmpty()) {
            return;
        }
        String value = avatarUrl.trim();
        // 仅清理本站上传的头像，外链（http/https）或历史脏数据一律不动
        if (!value.startsWith(normalizedUrlPrefix)) {
            return;
        }
        String fileName = value.substring(normalizedUrlPrefix.length());
        if (fileName.isEmpty() || fileName.contains("/") || fileName.contains("\\")) {
            return;
        }
        Path target = avatarRoot.resolve(fileName).normalize();
        if (!target.startsWith(avatarRoot)) {
            return;
        }
        try {
            boolean deleted = Files.deleteIfExists(target);
            if (deleted) {
                log.info("旧头像已清理: {}", fileName);
            }
        } catch (IOException e) {
            log.warn("旧头像清理失败（忽略）: {}", fileName, e);
        }
    }

    @Override
    public String getAvatarRootLocation() {
        return locationOf(avatarRoot);
    }

    @Override
    public String getPostImageRootLocation() {
        return locationOf(postRoot);
    }

    private String locationOf(Path root) {
        String location = root.toUri().toString();
        // Spring 的 resource location 必须以 / 结尾，否则最后一级目录会被当作文件名前缀
        return location.endsWith("/") ? location : location + "/";
    }

    /**
     * 从原始文件名中解析扩展名并做白名单校验
     *
     * @return 规范化的扩展名；不在白名单内返回 null
     */
    private String resolveExtension(String originalFilename) {
        if (originalFilename == null) {
            return null;
        }
        int dotIndex = originalFilename.lastIndexOf('.');
        if (dotIndex < 0 || dotIndex == originalFilename.length() - 1) {
            return null;
        }
        String raw = originalFilename.substring(dotIndex + 1).toLowerCase(Locale.ROOT).trim();
        return ALLOWED_EXTENSIONS.get(raw);
    }

    /**
     * 生成服务端文件名：<前缀><身份首字母><主键>_<时间戳><4位随机>.<扩展名>
     * 例：av_s12_20260923010203a1b2.jpg（头像） / ps_t3_2026092521010123ab.jpg（动态配图）
     */
    private String buildFileName(String namePrefix, UserType userType, Long userId, String extension) {
        String typeTag = userType == null
                ? "u"
                : userType.name().substring(0, 1).toLowerCase(Locale.ROOT);
        String idTag = userId == null ? "0" : String.valueOf(userId);
        String timeTag = LocalDateTime.now().format(FILE_TIME_FORMAT);
        String randomTag = Integer.toHexString(ThreadLocalRandom.current().nextInt(0x10000));
        while (randomTag.length() < 4) {
            randomTag = "0" + randomTag;
        }
        return namePrefix + typeTag + idTag + "_" + timeTag + randomTag + "." + extension;
    }
}
