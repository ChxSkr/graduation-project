package com.campus.life.service;

import com.campus.life.common.UserType;
import org.springframework.web.multipart.MultipartFile;

/**
 * 文件存储服务
 * 当前仅用于头像上传，后续可扩展为通用附件上传（作业附件 / 失物图片等）。
 */
public interface FileStorageService {

    /** 头像单文件大小上限：2MB */
    long MAX_AVATAR_SIZE = 2L * 1024 * 1024;

    /** 动态配图单文件大小上限：5MB */
    long MAX_POST_IMAGE_SIZE = 5L * 1024 * 1024;

    /**
     * 保存用户头像
     *
     * @param file     上传的图片文件
     * @param userType 身份类型（用于生成文件名前缀）
     * @param userId   用户主键（用于生成文件名前缀）
     * @return 可直接对外访问的相对 URL，如 /uploads/avatar/av_s12_20260923010203a1b2.jpg
     */
    String saveAvatar(MultipartFile file, UserType userType, Long userId);

    /**
     * 保存校园广场动态配图
     *
     * <p>校验规则与头像一致（扩展名白名单 + 服务端生成文件名），仅目录与大小上限不同。
     *
     * @param file     上传的图片文件
     * @param userType 身份类型（用于生成文件名前缀）
     * @param userId   用户主键（用于生成文件名前缀）
     * @return 可直接对外访问的相对 URL，如 /uploads/post/ps_s12_2026092521010123ab.jpg
     */
    String savePostImage(MultipartFile file, UserType userType, Long userId);

    /**
     * 删除头像文件；仅处理本站存储路径，外链与异常输入静默忽略
     *
     * @param avatarUrl 头像相对 URL（即 saveAvatar 的返回值）
     */
    void deleteAvatar(String avatarUrl);

    /**
     * 获取头像目录的 Spring 静态资源位置（file: 协议的绝对路径，以 / 结尾）
     */
    String getAvatarRootLocation();

    /**
     * 获取动态配图目录的 Spring 静态资源位置（file: 协议的绝对路径，以 / 结尾）
     */
    String getPostImageRootLocation();
}
