package com.campus.life.config;

import com.campus.life.interceptor.JwtInterceptor;
import com.campus.life.service.FileStorageService;
import lombok.RequiredArgsConstructor;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Web MVC 配置：注册拦截器 + 静态资源映射 + 跨域
 */
@Configuration
@RequiredArgsConstructor
public class WebMvcConfig implements WebMvcConfigurer {

    private final JwtInterceptor jwtInterceptor;
    private final FileStorageService fileStorageService;

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(jwtInterceptor)
                .addPathPatterns("/**")
                .excludePathPatterns(
                        "/auth/**",            // 登录接口
                        "/public/**",          // 公开接口
                        "/news/**",            // 资讯公开浏览
                        "/lostFound/list",     // 失物招领列表公开浏览
                        "/lostFound/detail/**",// 失物招领详情公开浏览
                        "/uploads/**",         // 上传文件（头像）静态访问，Image 组件无法携带 Token
                        "/error",              // 错误页
                        "/favicon.ico"
                );
    }

    /**
     * 上传文件静态资源映射。
     * 注意：由于 context-path 为 /api，实际访问地址为 /api/uploads/avatar/xxx.jpg，
     * 与前端 ApiConfig.BASE_URL(/api) + avatarUrlPrefix(/uploads/avatar/) 的拼接结果一致。
     */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/uploads/avatar/**")
                .addResourceLocations(fileStorageService.getAvatarRootLocation());
        registry.addResourceHandler("/uploads/post/**")
                .addResourceLocations(fileStorageService.getPostImageRootLocation());
    }

    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                .allowedOriginPatterns("*")
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH")
                .allowedHeaders("*")
                .exposedHeaders("Authorization", "Content-Disposition")
                .allowCredentials(true)
                .maxAge(3600);
    }
}
