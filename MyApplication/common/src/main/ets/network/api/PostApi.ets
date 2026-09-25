import { HttpClient } from '../HttpClient';
import { ApiConfig, ApiPageResult } from '../ApiConfig';
import { PostCommentCreateRequest, PostCommentItem, PostCreateRequest, PostItem } from '../../models/Post';

/**
 * 校园广场动态 API
 *
 * 后端返回结构与本模块展示模型字段名/格式不完全一致（id 为数字、时间 ISO、
 * 相对地址需拼域名），统一在本文件内归一化，调用方只接触 PostItem / PostCommentItem。
 */
export class PostApi {
  /** 动态列表（分页 + 话题筛选，topic 传「全部」表示不筛选） */
  static async list(params: PostListParams): Promise<ApiPageResult<PostItem>> {
    const page = await HttpClient.get<ApiPageResult<RawPost>>('/post/list', JSON.parse(JSON.stringify(params)));
    return PostApi.toItemPage(page);
  }

  /** 我的动态 */
  static async myList(params: PostMyListParams): Promise<ApiPageResult<PostItem>> {
    const page = await HttpClient.get<ApiPageResult<RawPost>>('/post/my', JSON.parse(JSON.stringify(params)));
    return PostApi.toItemPage(page);
  }

  /** 发布动态 */
  static async publish(params: PostCreateRequest): Promise<PostItem> {
    const raw = await HttpClient.post<RawPost>('/post/publish', JSON.parse(JSON.stringify(params)));
    return PostApi.toItem(raw);
  }

  /** 删除动态（仅本人） */
  static remove(id: number): Promise<void> {
    return HttpClient.delete<void>('/post/' + id);
  }

  /** 点赞 / 取消点赞，返回更新后的动态 */
  static async toggleLike(id: number): Promise<PostItem> {
    const raw = await HttpClient.post<RawPost>('/post/' + id + '/like');
    return PostApi.toItem(raw);
  }

  /** 评论列表 */
  static async listComments(postId: number): Promise<PostCommentItem[]> {
    const rows = await HttpClient.get<RawPostComment[]>('/post/' + postId + '/comments');
    const result: PostCommentItem[] = [];
    if (!rows) {
      return result;
    }
    for (let i = 0; i < rows.length; i++) {
      result.push(PostApi.toComment(rows[i]));
    }
    return result;
  }

  /** 发表评论 */
  static async addComment(postId: number, params: PostCommentCreateRequest): Promise<PostCommentItem> {
    const raw = await HttpClient.post<RawPostComment>('/post/' + postId + '/comments',
      JSON.parse(JSON.stringify(params)));
    return PostApi.toComment(raw);
  }

  /**
   * 上传动态配图
   * 返回相对地址（如 /uploads/post/ps_s1_20260925210101a1b2.jpg），
   * 直接放进 PostCreateRequest.images 再调用发布接口即可。
   */
  static uploadImage(filePath: string): Promise<string> {
    return HttpClient.uploadFile<string>('/post/image', filePath, { fieldName: 'file' });
  }

  // MARK: - 归一化

  private static toItemPage(page: ApiPageResult<RawPost>): ApiPageResult<PostItem> {
    const items: PostItem[] = [];
    const records = page.records;
    if (records) {
      for (let i = 0; i < records.length; i++) {
        items.push(PostApi.toItem(records[i]));
      }
    }
    const result: ApiPageResult<PostItem> = {
      records: items,
      total: page.total,
      current: page.current,
      size: page.size,
      pages: page.pages
    };
    return result;
  }

  private static toItem(raw: RawPost): PostItem {
    const images: string[] = [];
    const rawImages = raw.images;
    if (rawImages) {
      for (let i = 0; i < rawImages.length; i++) {
        const url = PostApi.resolveFileUrl(rawImages[i]);
        if (url.length > 0) {
          images.push(url);
        }
      }
    }
    const item: PostItem = {
      id: PostApi.toId(raw.id),
      userId: PostApi.toId(raw.userId),
      userType: raw.userType ? raw.userType : '',
      nickname: raw.nickname ? raw.nickname : '',
      avatar: PostApi.resolveFileUrl(raw.avatar ? raw.avatar : ''),
      content: raw.content ? raw.content : '',
      images: images,
      topic: raw.topic ? raw.topic : '',
      likeCount: raw.likeCount ? raw.likeCount : 0,
      commentCount: raw.commentCount ? raw.commentCount : 0,
      liked: raw.liked === true,
      mine: raw.mine === true,
      anonymous: raw.anonymous === true,
      createTime: PostApi.toDisplayTime(raw.createTime ? raw.createTime : '')
    };
    return item;
  }

  private static toComment(raw: RawPostComment): PostCommentItem {
    const item: PostCommentItem = {
      id: PostApi.toId(raw.id),
      postId: PostApi.toId(raw.postId),
      userId: PostApi.toId(raw.userId),
      userType: raw.userType ? raw.userType : '',
      nickname: raw.nickname ? raw.nickname : '',
      avatar: PostApi.resolveFileUrl(raw.avatar ? raw.avatar : ''),
      content: raw.content ? raw.content : '',
      parentId: PostApi.toId(raw.parentId),
      mine: raw.mine === true,
      createTime: PostApi.toDisplayTime(raw.createTime ? raw.createTime : '')
    };
    return item;
  }

  /** 数字主键转字符串（前端模型统一用 string） */
  private static toId(raw?: number): string {
    return raw === undefined ? '' : raw.toString();
  }

  /** 时间归一化：`2026-09-25T21:00:00` → `2026-09-25 21:00:00` */
  private static toDisplayTime(raw: string): string {
    if (!raw) {
      return '';
    }
    return raw.indexOf('T') >= 0 ? raw.replace('T', ' ') : raw;
  }

  /** 后端返回相对地址（/uploads/...），Image 组件需要完整 URL */
  private static resolveFileUrl(path: string): string {
    if (!path || path.length === 0) {
      return '';
    }
    if (path.startsWith('http://') || path.startsWith('https://')
      || path.startsWith('file://') || path.startsWith('data:')) {
      return path;
    }
    return ApiConfig.buildFileUrl(path);
  }
}

/** 动态列表查询参数 */
export interface PostListParams {
  current?: number;
  size?: number;
  /** 「全部」表示不筛选 */
  topic?: string;
  /** 关键词，后端对动态内容与话题做模糊匹配；为空表示不筛选 */
  keyword?: string;
}

/** 我的动态查询参数 */
export interface PostMyListParams {
  current?: number;
  size?: number;
}

/**
 * 后端动态原始返回结构（字段名/类型与前端模型不同，仅在本文件内部使用）
 */
interface RawPost {
  id: number;
  userId?: number;
  userType?: string;
  nickname?: string;
  avatar?: string;
  content?: string;
  images?: string[];
  topic?: string;
  likeCount?: number;
  commentCount?: number;
  liked?: boolean;
  mine?: boolean;
  anonymous?: boolean;
  createTime?: string;
}

/**
 * 后端评论原始返回结构
 */
interface RawPostComment {
  id: number;
  postId?: number;
  userId?: number;
  userType?: string;
  nickname?: string;
  avatar?: string;
  content?: string;
  parentId?: number;
  mine?: boolean;
  createTime?: string;
}
