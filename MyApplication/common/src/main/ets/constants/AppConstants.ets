export class PrefKeys {
  static readonly USER_INFO = 'user_info';
  static readonly COURSE_LIST = 'course_list';
  static readonly CARD_INFO = 'card_info';
  static readonly CARD_RECORDS = 'card_records';
  static readonly NEWS_LIST = 'news_list';
  static readonly LOST_FOUND_LIST = 'lost_found_list';
  static readonly DARK_MODE = 'dark_mode';
  static readonly NOTIFICATION_ENABLED = 'notification_enabled';
  static readonly FONT_SIZE = 'font_size';
  static readonly MOCK_INITED = 'mock_inited';
  static readonly SEARCH_HISTORY = 'search_history';
  // 欢迎页展示标记（首次启动后置为 true，后续启动跳过欢迎页）
  static readonly WELCOME_SHOWN = 'welcome_shown';
  // 登录状态相关
  static readonly STUDENT_ID = 'student_id';
  static readonly USER_NAME = 'user_name';
  // 用户身份（STUDENT / TEACHER / ADMIN），用于教师端 UI 分流
  static readonly USER_TYPE = 'user_type';
  // 教师是否为辅导员：1-是 0-否
  static readonly IS_COUNSELOR = 'is_counselor';
  // 用户头像（后端返回的相对地址，如 /uploads/avatar/av_s12_xxx.jpg）
  static readonly USER_AVATAR = 'user_avatar';
  // 校园卡余额预警
  static readonly CARD_WARN_ENABLED = 'card_warn_enabled';
  static readonly CARD_WARN_THRESHOLD = 'card_warn_threshold';
  // 后端服务器地址（设置页可修改，未设置时回退 ApiConfig.DEFAULT_BASE_URL）
  static readonly API_BASE_URL = 'api_base_url';
  // 首页四个模块卡片的顺序与内容（字符串数组，模块 id 见 HomePage 的 moduleCatalog）
  static readonly HOME_CARD_IDS = 'home_card_ids';
}

export class AppConstants {
  static readonly PREFS_NAME = 'campus_life_prefs';
  static readonly DEFAULT_TOTAL_WEEKS = 20;
  static readonly DEFAULT_DAILY_SECTIONS = 12;
}
