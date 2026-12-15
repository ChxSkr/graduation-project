import { ApiConfig, PrefKeys, PreferencesUtil } from '@campus/common';

/**
 * 手表端视觉与运行时常量
 *
 * 手表屏幕小、底色深，因此不复用手机端的浅色主题色板，单独定义一套深色高对比配色。
 */
export class WearableConstants {
  /** 页面底色（纯黑，OLED 手表更省电） */
  static readonly BG: string = '#000000';
  /** 卡片 / 分区底色 */
  static readonly CARD: string = '#161616';
  /** 主文字 */
  static readonly TEXT_PRIMARY: string = '#FFFFFF';
  /** 次级文字 */
  static readonly TEXT_SECONDARY: string = '#A3A9B3';
  /** 弱提示文字 */
  static readonly TEXT_TERTIARY: string = '#6C727C';
  /** 步数主色 */
  static readonly STEPS: string = '#4ADE80';
  /** 睡眠主色 */
  static readonly SLEEP: string = '#7C9CFF';
  /** 睡眠评分等级色：优秀 / 良好 / 一般 / 较差 */
  static readonly SCORE_EXCELLENT: string = '#4ADE80';
  static readonly SCORE_GOOD: string = '#7C9CFF';
  static readonly SCORE_FAIR: string = '#FFB454';
  static readonly SCORE_POOR: string = '#FF6B6B';
  /** 心率主色 */
  static readonly HEART: string = '#FF6B81';
  /** 错误 / 预警 */
  static readonly ERROR: string = '#FF6B6B';
  /** 进度环 / 柱状图底轨 */
  static readonly TRACK: string = '#262626';
  /** 分割线 */
  static readonly DIVIDER: string = '#242424';
  /** 圆形卡片 / 图标按钮描边 */
  static readonly BORDER: string = '#333333';
  /** 趋势弧线次级色（非今日） */
  static readonly STEPS_DIM: string = '#2E7D52';

  /** 每日步数目标（进度环满环基准） */
  static readonly STEP_TARGET: number = 8000;
  /** 趋势展示天数 */
  static readonly TREND_DAYS: number = 7;

  /**
   * 穿戴端默认后端地址
   *
   * 手表与手机是两套存储，此处写入的是手表本地 Preferences，不影响手机端。
   * 模拟器默认走 10.0.2.2（宿主机回环映射）；真机联调时改成电脑/服务器的局域网 IP。
   */
  static readonly DEFAULT_BASE_URL: string = 'http://10.0.2.2:8080/api';

  /**
   * 首次启动写入默认后端地址；用户已在登录页改过服务器地址时保持不动
   */
  static ensureBaseUrl(): void {
    const saved: string = PreferencesUtil.getString(PrefKeys.API_BASE_URL, '');
    if (saved.length === 0) {
      ApiConfig.setBaseUrl(WearableConstants.DEFAULT_BASE_URL);
    }
  }
}
