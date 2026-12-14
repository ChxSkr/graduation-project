package com.campus.life.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.baomidou.mybatisplus.extension.service.impl.ServiceImpl;
import com.campus.life.common.BusinessException;
import com.campus.life.common.ResultCode;
import com.campus.life.dto.NewsSaveRequest;
import com.campus.life.entity.News;
import com.campus.life.entity.NewsCategory;
import com.campus.life.mapper.NewsCategoryMapper;
import com.campus.life.mapper.NewsMapper;
import com.campus.life.service.NewsService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 资讯服务实现
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class NewsServiceImpl extends ServiceImpl<NewsMapper, News> implements NewsService {

    private final NewsCategoryMapper newsCategoryMapper;

    @Override
    public Page<News> pageNews(Long current, Long size, String categoryCode, String keyword) {
        LambdaQueryWrapper<News> wrapper = new LambdaQueryWrapper<News>()
                .eq(News::getStatus, 1)
                .orderByDesc(News::getPublishTime);
        if (StringUtils.hasText(categoryCode) && !"all".equals(categoryCode)) {
            wrapper.eq(News::getCategoryCode, categoryCode);
        }
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(News::getTitle, keyword)
                    .or().like(News::getSummary, keyword));
        }
        return page(new Page<>(current, size), wrapper);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public News getNewsDetail(Long id) {
        News news = getById(id);
        if (news == null) {
            throw new BusinessException(ResultCode.NEWS_NOT_EXIST);
        }
        // 阅读量 +1（直接 SQL update，避免并发覆盖问题）
        update(new LambdaUpdateWrapper<News>()
                .eq(News::getId, id)
                .setSql("views = views + 1"));
        news.setViews(news.getViews() + 1);
        return news;
    }

    @Override
    public List<NewsCategory> listCategories() {
        return newsCategoryMapper.selectList(new LambdaQueryWrapper<NewsCategory>()
                .orderByAsc(NewsCategory::getSort));
    }

    @Override
    public List<News> listLatest(String categoryCode, Integer limit) {
        if (limit == null || limit <= 0) {
            limit = 5;
        }
        LambdaQueryWrapper<News> wrapper = new LambdaQueryWrapper<News>()
                .eq(News::getStatus, 1)
                .orderByDesc(News::getPublishTime)
                .last("LIMIT " + limit);
        if (StringUtils.hasText(categoryCode)) {
            wrapper.eq(News::getCategoryCode, categoryCode);
        }
        return list(wrapper);
    }

    // ---------------- 管理端（/admin/news） ----------------

    @Override
    public Page<News> pageNewsForAdmin(Long current, Long size, String categoryCode, String keyword, Integer status) {
        // 管理端不做 status=1 的硬过滤，由 status 参数显式控制，以便查看与维护已下架公告
        LambdaQueryWrapper<News> wrapper = new LambdaQueryWrapper<News>()
                .orderByDesc(News::getPublishTime)
                .orderByDesc(News::getId);
        if (StringUtils.hasText(categoryCode) && !"all".equals(categoryCode)) {
            wrapper.eq(News::getCategoryCode, categoryCode);
        }
        if (status != null) {
            wrapper.eq(News::getStatus, status);
        }
        if (StringUtils.hasText(keyword)) {
            wrapper.and(w -> w.like(News::getTitle, keyword)
                    .or().like(News::getSummary, keyword));
        }
        return page(new Page<>(current, size), wrapper);
    }

    @Override
    public News getNewsForAdmin(Long id) {
        News news = getById(id);
        if (news == null) {
            throw new BusinessException(ResultCode.NEWS_NOT_EXIST);
        }
        return news;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public News createNews(NewsSaveRequest request, String operatorName) {
        assertCategoryExists(request.getCategoryCode());
        News news = new News();
        applyRequest(news, request);
        // 未指定作者时落库为当前操作管理员
        news.setAuthor(StringUtils.hasText(request.getAuthor()) ? request.getAuthor().trim() : operatorName);
        news.setViews(0);
        news.setStatus(request.getStatus() != null ? request.getStatus() : 1);
        news.setPublishTime(request.getPublishTime() != null ? request.getPublishTime() : LocalDateTime.now());
        save(news);
        log.info("管理员发布公告 | id={} | title={} | status={}", news.getId(), news.getTitle(), news.getStatus());
        return news;
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public News updateNews(Long id, NewsSaveRequest request) {
        News existed = getNewsForAdmin(id);
        assertCategoryExists(request.getCategoryCode());
        News update = new News();
        update.setId(existed.getId());
        applyRequest(update, request);
        update.setAuthor(StringUtils.hasText(request.getAuthor()) ? request.getAuthor().trim() : existed.getAuthor());
        if (request.getStatus() != null) {
            update.setStatus(request.getStatus());
        }
        if (request.getPublishTime() != null) {
            update.setPublishTime(request.getPublishTime());
        }
        updateById(update);
        log.info("管理员编辑公告 | id={} | title={}", id, request.getTitle());
        return getNewsForAdmin(id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateNewsStatus(Long id, Integer status) {
        if (status == null || (status != 0 && status != 1)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "状态值不合法（0-下架 1-上架）");
        }
        News existed = getNewsForAdmin(id);
        News update = new News();
        update.setId(existed.getId());
        update.setStatus(status);
        // 首次上架且无发布时间时补当前时间，避免列表按发布时间排序时置底
        if (status == 1 && existed.getPublishTime() == null) {
            update.setPublishTime(LocalDateTime.now());
        }
        updateById(update);
        log.info("管理员{}公告 | id={}", status == 1 ? "上架" : "下架", id);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void deleteNews(Long id) {
        getNewsForAdmin(id);
        // BaseEntity.deleted 标注 @TableLogic，removeById 实际为逻辑删除
        removeById(id);
        log.info("管理员删除公告 | id={}", id);
    }

    /**
     * 把请求字段写入实体（仅标题/正文/分类为必填，摘要与封面允许为空）
     */
    private void applyRequest(News news, NewsSaveRequest request) {
        news.setTitle(request.getTitle().trim());
        news.setSummary(StringUtils.hasText(request.getSummary()) ? request.getSummary().trim() : null);
        news.setContent(request.getContent());
        news.setCategoryCode(request.getCategoryCode().trim());
        news.setCoverImage(StringUtils.hasText(request.getCoverImage()) ? request.getCoverImage().trim() : null);
    }

    /**
     * 校验分类编码真实存在于 news_category，避免写入脏分类导致前台筛不到
     */
    private void assertCategoryExists(String categoryCode) {
        if (!StringUtils.hasText(categoryCode)) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "请选择公告分类");
        }
        Long count = newsCategoryMapper.selectCount(new LambdaQueryWrapper<NewsCategory>()
                .eq(NewsCategory::getCode, categoryCode.trim()));
        if (count == null || count == 0) {
            throw new BusinessException(ResultCode.BAD_REQUEST, "公告分类不存在：" + categoryCode);
        }
    }
}
