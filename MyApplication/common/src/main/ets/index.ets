/**
 * 公共基础模块统一导出入口
 *
 * 业务模块统一通过 `import { Xxx } from '@campus/common'` 引用，
 * 避免跨模块相对路径耦合。
 */

export { BackButton } from './components/BackButton';
export { GlassTabBar, TabItem } from './components/GlassTabBar';
export { SegTabItem, SegmentedTabBar } from './components/SegmentedTabBar';
export { AppConstants, PrefKeys } from './constants/AppConstants';
export { BadgeConfig, BuildingOutline, ColorConstants, GradientColor } from './constants/ColorConstants';
export { IconConstants } from './constants/IconConstants';
export { RouteName } from './constants/RouteConstants';
export { PreferencesUtil } from './database/PreferencesUtil';
export { CardInfo, ConsumptionRecord } from './models/CampusCard';
export { Course } from './models/Course';
export { ItemType, LostFoundItem } from './models/LostFound';
export { NewsCategory, NewsItem } from './models/News';
export { QuickEntry } from './models/QuickEntry';
export { UserInfo } from './models/User';
export { ApiConfig, ApiPageResult, ApiResult } from './network/ApiConfig';
export { ApiError, HttpClient, RequestOptions } from './network/HttpClient';
export { AuthApi, LoginResponse } from './network/api/AuthApi';
export { CardApi, MonthlySummary } from './network/api/CardApi';
export { CourseApi, CourseParams } from './network/api/CourseApi';
export { ListParams, LostFoundApi, MyListParams, PublishParams } from './network/api/LostFoundApi';
export { NewsApi, PageParams } from './network/api/NewsApi';
export { PaymentApi, PaymentVO } from './network/api/PaymentApi';
export { UpdateUserParams, UserApi } from './network/api/UserApi';
export { AppRouter } from './router/AppRouter';
export { MockDataInitializer } from './services/MockDataInitializer';
export { MockCardData } from './services/mock/MockCardData';
export { MockCourses } from './services/mock/MockCourses';
export { MockLostFound } from './services/mock/MockLostFound';
export { MockNews } from './services/mock/MockNews';
export { MockUser } from './services/mock/MockUser';
export { CommonUtil } from './utils/CommonUtil';
export { DateUtil } from './utils/DateUtil';
export { DebounceUtil } from './utils/DebounceUtil';
export { Logger } from './utils/Logger';
