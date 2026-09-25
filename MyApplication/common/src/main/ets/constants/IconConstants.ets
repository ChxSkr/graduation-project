/**
 * 矢量图标资源常量
 *
 * 图标来源：Bootstrap Icons v1.11.3（MIT License），单色实心 SVG，
 * 使用 Image(IconConstants.XXX).fillColor(color) 渲染并着色。
 * 资源文件统一放在 common 模块 resources/base/media 下，各业务模块
 * 通过本常量类引用，避免跨模块直接使用 $r('app.media.xxx')。
 */
export class IconConstants {
  // MARK: - 导航与入口
  static readonly HOME: Resource = $r('app.media.ic_home');
  static readonly NEWS: Resource = $r('app.media.ic_news');
  static readonly CALENDAR: Resource = $r('app.media.ic_calendar');
  static readonly ACTIVITY: Resource = $r('app.media.ic_activity');
  static readonly PERSON: Resource = $r('app.media.ic_person');
  static readonly MORE: Resource = $r('app.media.ic_more');
  static readonly LIST: Resource = $r('app.media.ic_list');

  // MARK: - 学业
  static readonly CHART: Resource = $r('app.media.ic_chart');
  static readonly LIBRARY: Resource = $r('app.media.ic_library');
  static readonly BOOK: Resource = $r('app.media.ic_book');
  static readonly STUDY: Resource = $r('app.media.ic_study');
  static readonly EXAM: Resource = $r('app.media.ic_exam');
  static readonly DOCUMENT: Resource = $r('app.media.ic_document');
  static readonly FOLDER: Resource = $r('app.media.ic_folder');
  static readonly CLIPBOARD: Resource = $r('app.media.ic_clipboard');
  static readonly CHECK_CIRCLE: Resource = $r('app.media.ic_check_circle');
  static readonly QUESTION: Resource = $r('app.media.ic_question');
  static readonly GRADUATION: Resource = $r('app.media.ic_graduation');
  static readonly TEACHER: Resource = $r('app.media.ic_teacher');
  static readonly SEAT: Resource = $r('app.media.ic_seat');
  static readonly NEW: Resource = $r('app.media.ic_new');
  /** 班级（人员群组语义，复用 ic_club 资源） */
  static readonly CLASSES: Resource = $r('app.media.ic_club');

  // MARK: - 校园生活
  static readonly CARD: Resource = $r('app.media.ic_card');
  static readonly CHAT: Resource = $r('app.media.ic_chat');
  static readonly CLUB: Resource = $r('app.media.ic_club');
  static readonly PLAZA: Resource = $r('app.media.ic_plaza');
  static readonly MONEY: Resource = $r('app.media.ic_money');
  static readonly CART: Resource = $r('app.media.ic_cart');
  static readonly PACKAGE: Resource = $r('app.media.ic_package');
  static readonly FOOD: Resource = $r('app.media.ic_food');
  static readonly WORK: Resource = $r('app.media.ic_work');
  static readonly ROCKET: Resource = $r('app.media.ic_rocket');
  static readonly ROBOT: Resource = $r('app.media.ic_robot');
  static readonly LAPTOP: Resource = $r('app.media.ic_laptop');
  static readonly MUSIC: Resource = $r('app.media.ic_music');
  static readonly CULTURE: Resource = $r('app.media.ic_culture');
  static readonly SPORT: Resource = $r('app.media.ic_sport');
  static readonly YOGA: Resource = $r('app.media.ic_yoga');
  static readonly RUN: Resource = $r('app.media.ic_run');
  static readonly ELECTRIC: Resource = $r('app.media.ic_electric');
  static readonly WATER: Resource = $r('app.media.ic_water');

  // MARK: - 支付方式
  static readonly WECHAT: Resource = $r('app.media.ic_wechat');
  static readonly ALIPAY: Resource = $r('app.media.ic_alipay');
  static readonly BANK_CARD: Resource = $r('app.media.ic_bank_card');
  static readonly QRCODE: Resource = $r('app.media.ic_qrcode');

  // MARK: - 操作与状态
  static readonly SEARCH: Resource = $r('app.media.ic_search');
  static readonly EDIT: Resource = $r('app.media.ic_edit');
  static readonly SETTINGS: Resource = $r('app.media.ic_settings');
  static readonly DELETE: Resource = $r('app.media.ic_delete');
  static readonly SHARE: Resource = $r('app.media.ic_share');
  static readonly CAMERA: Resource = $r('app.media.ic_camera');
  static readonly TAG: Resource = $r('app.media.ic_tag');
  static readonly LINK: Resource = $r('app.media.ic_link');
  static readonly BELL: Resource = $r('app.media.ic_bell');
  static readonly MOON: Resource = $r('app.media.ic_moon');
  static readonly IDEA: Resource = $r('app.media.ic_idea');
  static readonly INFO: Resource = $r('app.media.ic_info');
  static readonly WARNING: Resource = $r('app.media.ic_warning');
  static readonly LOCK: Resource = $r('app.media.ic_lock');
  static readonly MOBILE: Resource = $r('app.media.ic_mobile');
  static readonly PHONE: Resource = $r('app.media.ic_phone');
  static readonly EMAIL: Resource = $r('app.media.ic_email');
  static readonly LOCATION: Resource = $r('app.media.ic_location');
  static readonly VIEW: Resource = $r('app.media.ic_view');
  static readonly VIEW_OFF: Resource = $r('app.media.ic_view_off');
  static readonly LIKE: Resource = $r('app.media.ic_like');
  static readonly CLOCK: Resource = $r('app.media.ic_clock');
  static readonly ALARM: Resource = $r('app.media.ic_alarm');
  static readonly CHECK: Resource = $r('app.media.ic_check');
  static readonly CLOSE: Resource = $r('app.media.ic_close');
  static readonly CHEVRON_RIGHT: Resource = $r('app.media.ic_chevron_right');
  static readonly CHEVRON_LEFT: Resource = $r('app.media.ic_chevron_left');
  static readonly ARROW_RIGHT: Resource = $r('app.media.ic_arrow_right');
  static readonly STAR: Resource = $r('app.media.ic_star');
  static readonly STAR_FILL: Resource = $r('app.media.ic_star_fill');
  static readonly HEART: Resource = $r('app.media.ic_heart');
  static readonly HEART_FILL: Resource = $r('app.media.ic_heart_fill');
  static readonly SQUARE: Resource = $r('app.media.ic_square');

  // MARK: - 空状态与季节
  static readonly EMPTY: Resource = $r('app.media.ic_empty');
  static readonly SAD: Resource = $r('app.media.ic_sad');
  static readonly FLOWER: Resource = $r('app.media.ic_flower');
  static readonly TREE: Resource = $r('app.media.ic_tree');
  static readonly SUN: Resource = $r('app.media.ic_sun');
  static readonly FLAG: Resource = $r('app.media.ic_flag');
  static readonly MAP: Resource = $r('app.media.ic_map');
}
