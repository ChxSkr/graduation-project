import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { SegmentedTabBar, SegTabItem } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { LoginPage } from '@campus/feature-auth';
import { HomePage } from '@campus/feature-home';
import { TeacherHomePage } from '@campus/feature-home';
import { LeaveApprovalPage } from '@campus/feature-home';
import { NewsPage } from '@campus/feature-news';
import { SchedulePage } from '@campus/feature-schedule';
import { ProfilePage } from '@campus/feature-profile';
import { TeacherProfilePage } from '@campus/feature-profile';

/**
 * 应用入口页面
 * 学生端：首页 / 资讯(含活动) / 课表 / 广场 / 我的
 * 教师端：工作台 / 课表 / 作业 / 审批 / 我的
 * 未登录时显示 LoginPage；已登录后根据 userType 选择学生端或教师端 UI
 * 广场与作业功能暂未开发：入口图标保留，点击提示「功能未开发」
 */
@Entry
@Component
struct Index {
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @StorageLink('userType') userType: string = '';
  // 沉浸式：底部手势条高度（由 EntryAbility 量取写入），用于让悬浮 TabBar 上移
  @StorageProp('bottomAvoidHeight') bottomAvoidHeight: number = 0;
  // 内容区兜底底色需跟随主题（原为固定 BG_PAGE，深色模式下会露出浅色底）
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State currentIndex: number = 0;
  // 教师工作台快捷入口跳转指令（由 TeacherHomePage 写入，Index 监听后切换对应 Tab）
  @StorageLink('teacherTargetTab') @Watch('onTeacherTabTarget') teacherTargetTab: number = -1;
  // 学生首页「更多资讯」跳转指令（由 HomePage 写入，Index 监听后切换到资讯 Tab）
  @StorageLink('homeTargetTab') @Watch('onHomeTabTarget') homeTargetTab: number = -1;

  private readonly studentTabs: SegTabItem[] = [
    { title: '首页', icon: IconConstants.HOME },
    { title: '资讯', icon: IconConstants.NEWS },
    { title: '课表', icon: IconConstants.CALENDAR },
    { title: '广场', icon: IconConstants.PLAZA },
    { title: '我的', icon: IconConstants.PERSON }
  ];

  private readonly teacherTabs: SegTabItem[] = [
    { title: '工作台', icon: IconConstants.HOME },
    { title: '课表', icon: IconConstants.CALENDAR },
    { title: '作业', icon: IconConstants.DOCUMENT },
    { title: '审批', icon: IconConstants.CHECK_CIRCLE },
    { title: '我的', icon: IconConstants.PERSON }
  ];

  aboutToAppear(): void {
    // 恢复登录状态到 AppStorage
    const loggedIn = ApiConfig.isLoggedIn();
    AppStorage.setOrCreate('isLoggedIn', loggedIn);
    if (loggedIn) {
      // 恢复本地缓存的用户信息
      const userName = PreferencesUtil.getString(PrefKeys.USER_NAME, '');
      const studentId = PreferencesUtil.getString(PrefKeys.STUDENT_ID, '');
      const userType = PreferencesUtil.getString(PrefKeys.USER_TYPE, '');
      const isCounselor = PreferencesUtil.getNumber(PrefKeys.IS_COUNSELOR, 0);
      // 头像先取本地缓存，页面 @StorageLink('userAvatar') 可在接口返回前先渲染
      const userAvatar = PreferencesUtil.getString(PrefKeys.USER_AVATAR, '');
      AppStorage.setOrCreate('userName', userName);
      AppStorage.setOrCreate('studentId', studentId);
      AppStorage.setOrCreate('userType', userType);
      AppStorage.setOrCreate('isCounselor', isCounselor);
      AppStorage.setOrCreate('userAvatar', userAvatar);
    } else {
      AppStorage.setOrCreate('userAvatar', '');
    }
  }

  // 是否为教师端
  private isTeacherMode(): boolean {
    return this.userType === 'TEACHER';
  }

  // 教师工作台快捷入口跳转
  private onTeacherTabTarget(): void {
    if (this.isTeacherMode() && this.teacherTargetTab >= 0 && this.teacherTargetTab < 5) {
      this.currentIndex = this.teacherTargetTab;
      AppStorage.setOrCreate('teacherTargetTab', -1);
    }
  }

  // 学生首页「更多资讯」跳转（切到资讯 Tab）
  private onHomeTabTarget(): void {
    if (!this.isTeacherMode() && this.homeTargetTab >= 0 && this.homeTargetTab < 5) {
      this.currentIndex = this.homeTargetTab;
      AppStorage.setOrCreate('homeTargetTab', -1);
    }
  }

  // Tab 切换：广场（学生端 index 3）与作业（教师端 index 2）已下线，入口保留并提示
  private onTabChange(index: number): void {
    this.currentIndex = index;
    if ((!this.isTeacherMode() && index === 3) || (this.isTeacherMode() && index === 2)) {
      CommonUtil.showToast('功能未开发');
    }
  }

  // MARK: - 学生端 Tab 内容构建器
  @Builder
  HomeTab() {
    Navigation() {
      HomePage()
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  @Builder
  NewsTab() {
    Navigation() {
      NewsPage()
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  @Builder
  ScheduleTab() {
    Navigation() {
      // isTabPage=true：作为底部 Tab 内容时用大标题形态（无返回键），
      // 被 router.pushUrl 推入（首页快捷入口/学习管理）时用路由形态（返回键 + 标题）
      SchedulePage({ isTabPage: true })
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  @Builder
  SquareTab() {
    // 校园广场功能已下线，入口保留：展示占位页
    this.PlaceholderTab('广场', IconConstants.PLAZA);
  }

  @Builder
  ProfileTab() {
    Navigation() {
      if (this.isTeacherMode()) {
        TeacherProfilePage()
      } else {
        ProfilePage()
      }
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  // MARK: - 教师端 Tab 内容构建器
  @Builder
  TeacherHomeTab() {
    Navigation() {
      TeacherHomePage()
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  @Builder
  HomeworkTab() {
    // 作业功能已下线，入口保留：展示占位页
    this.PlaceholderTab('作业', IconConstants.DOCUMENT);
  }

  // 功能未开发占位页：保留入口图标与名称
  @Builder
  PlaceholderTab(title: string, icon: Resource) {
    Column({ space: 12 }) {
      Image(icon)
        .width(56)
        .height(56)
        .objectFit(ImageFit.Contain)
        .fillColor(this.isDarkMode ? ColorConstants.DARK_TEXT_TERTIARY : ColorConstants.TEXT_TERTIARY);

      Text(title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY);

      Text('功能未开发')
        .fontSize(14)
        .fontColor(this.isDarkMode ? ColorConstants.DARK_TEXT_SECONDARY : ColorConstants.TEXT_SECONDARY);
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  LeaveApprovalTab() {
    Navigation() {
      LeaveApprovalPage()
    }
    .hideTitleBar(true)
    // 强制单栏：本工程用 @ohos.router 做页面跳转，从未接 NavPathStack / push NavDestination，
    // 若保留默认的 NavigationMode.Auto，窗口宽度 ≥600vp（折叠屏展开/平板）时会自动切成
    // 分栏模式 —— 左侧仅 240vp 显示内容，右侧 NavDestination 区永远空白（#071）。
    .mode(NavigationMode.Stack)
  }

  // MARK: - 学生端内容区
  @Builder
  StudentContentArea() {
    Stack({ alignContent: Alignment.Bottom }) {
      Stack() {
        if (this.currentIndex === 0) {
          this.HomeTab();
        } else if (this.currentIndex === 1) {
          this.NewsTab();
        } else if (this.currentIndex === 2) {
          this.ScheduleTab();
        } else if (this.currentIndex === 3) {
          this.SquareTab();
        } else {
          this.ProfileTab();
        }
      }
      .width('100%')
      .height('100%')

      // 沉浸式：只让悬浮 TabBar 底部避让手势条，内容区保持铺满到屏幕底边 ——
      // 若把避让加在内容区上，页面背景就到不了底边，TabBar 与底边之间会露出一条外层底色横带
      Column() {
        SegmentedTabBar({
          tabs: this.studentTabs,
          currentIndex: $currentIndex,
          onTabChange: (index: number) => {
            this.onTabChange(index);
          }
        })
      }
      .width('100%')
      .padding({ bottom: this.bottomAvoidHeight })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE)
  }

  // MARK: - 教师端内容区
  @Builder
  TeacherContentArea() {
    Stack({ alignContent: Alignment.Bottom }) {
      Stack() {
        if (this.currentIndex === 0) {
          this.TeacherHomeTab();
        } else if (this.currentIndex === 1) {
          this.ScheduleTab();
        } else if (this.currentIndex === 2) {
          this.HomeworkTab();
        } else if (this.currentIndex === 3) {
          this.LeaveApprovalTab();
        } else {
          this.ProfileTab();
        }
      }
      .width('100%')
      .height('100%')

      // 沉浸式：只让悬浮 TabBar 底部避让手势条，内容区保持铺满到屏幕底边（同学生端）
      Column() {
        SegmentedTabBar({
          tabs: this.teacherTabs,
          currentIndex: $currentIndex,
          onTabChange: (index: number) => {
            this.onTabChange(index);
          }
        })
      }
      .width('100%')
      .padding({ bottom: this.bottomAvoidHeight })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE)
  }

  build() {
    if (this.isLoggedIn) {
      if (this.isTeacherMode()) {
        this.TeacherContentArea();
      } else {
        this.StudentContentArea();
      }
    } else {
      // 未登录显示登录页
      Navigation() {
        LoginPage()
      }
      .hideTitleBar(true)
      .mode(NavigationMode.Stack)
    }
  }
}