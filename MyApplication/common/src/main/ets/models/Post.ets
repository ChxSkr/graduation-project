/**
 * 校园广场动态模型
 */

/** 动态条目（前端展示模型，已由 PostApi 归一化） */
export interface PostItem {
  id: string;
  userId: string;
  /** 作者身份：STUDENT / TEACHER */
  userType: string;
  nickname: string;
  /** 头像（已转完整可访问 URL） */
  avatar: string;
  content: string;
  /** 配图（已转完整可访问 URL） */
  images: string[];
  topic: string;
  likeCount: number;
  commentCount: number;
  liked: boolean;
  /** 是否当前登录用户自己发布 */
  mine: boolean;
  /**
   * 是否匿名发布。
   * 后端已对匿名动态脱敏：nickname 统一为「匿名用户」、avatar 置空、userId 不下发，
   * 该标记仅用于在卡片上显示「匿名」标识。
   */
  anonymous: boolean;
  /** 展示用时间文本：yyyy-MM-dd HH:mm:ss */
  createTime: string;
}

/** 动态评论（前端展示模型） */
export interface PostCommentItem {
  id: string;
  postId: string;
  userId: string;
  userType: string;
  nickname: string;
  avatar: string;
  content: string;
  parentId: string;
  mine: boolean;
  createTime: string;
}

/** 发布动态请求体 */
export interface PostCreateRequest {
  content: string;
  topic?: string;
  images?: string[];
  /** 是否匿名发布（选填，不传视为实名） */
  anonymous?: boolean;
}

/** 发表评论请求体 */
export interface PostCommentCreateRequest {
  content: string;
  parentId?: number;
}
