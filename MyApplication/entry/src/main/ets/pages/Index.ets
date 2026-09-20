import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { SegmentedTabBar, SegTabItem } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { LoginPage } from '@campus/feature-auth';
import { HomePage } from '@campus/feature-home';
import { NewsPage } from '@campus/feature-news';
import { SchedulePage } from '@campus/feature-schedule';
import { ActivityPage } from '@campus/feature-campus';
import { ProfilePage } from '@campus/feature-profile';

/**
 * 应用入口页面
 * 包含 5 个 Tab：首页 / 资讯 / 课表 / 活动 / 我的
 * 未登录时显示 LoginPage，已登录后显示分段 TabBar + 各 Tab 内容
 */
@Entry
@Component
struct Index {
  @StorageLink('isLoggedIn') isLoggedIn: boolean = false;
  @State currentIndex: number = 0;

  private tabs: SegTabItem[] = [
    { title: '首页', icon: IconConstants.HOME },
    { title: '资讯', icon: IconConstants.NEWS },
    { title: '课表', icon: IconConstants.CALENDAR },
    { title: '活动', icon: IconConstants.ACTIVITY },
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
      AppStorage.setOrCreate('userName', userName);
      AppStorage.setOrCreate('studentId', studentId);
    }
  }

  // MARK: - 各 Tab 内容构建器（使用 Navigation 包裹并隐藏标题栏）
  @Builder
  HomeTab() {
    Navigation() {
      HomePage()
    }
    .hideTitleBar(true)
  }

  @Builder
  NewsTab() {
    Navigation() {
      NewsPage()
    }
    .hideTitleBar(true)
  }

  @Builder
  ScheduleTab() {
    Navigation() {
      SchedulePage()
    }
    .hideTitleBar(true)
  }

  @Builder
  ActivityTab() {
    Navigation() {
      ActivityPage()
    }
    .hideTitleBar(true)
  }

  @Builder
  ProfileTab() {
    Navigation() {
      ProfilePage()
    }
    .hideTitleBar(true)
  }

  // MARK: - 当前 Tab 内容
  @Builder
  ContentArea() {
    // 使用 Stack 叠加：内容铺满全屏并可延伸至悬浮导航栏之下，
    // 导航栏作为浮层叠加在内容之上（毛玻璃透出下方内容）
    Stack({ alignContent: Alignment.Bottom }) {
      // 内容区域
      Stack() {
        if (this.currentIndex === 0) {
          this.HomeTab();
        } else if (this.currentIndex === 1) {
          this.NewsTab();
        } else if (this.currentIndex === 2) {
          this.ScheduleTab();
        } else if (this.currentIndex === 3) {
          this.ActivityTab();
        } else {
          this.ProfileTab();
        }
      }
      .width('100%')
      .height('100%')

      // 悬浮玻璃导航栏
      SegmentedTabBar({
        tabs: this.tabs,
        currentIndex: $currentIndex,
        onTabChange: (index: number) => {
          this.currentIndex = index;
        }
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(ColorConstants.BG_PAGE)
  }

  build() {
    if (this.isLoggedIn) {
      this.ContentArea();
    } else {
      // 未登录显示登录页
      Navigation() {
        LoginPage()
      }
      .hideTitleBar(true)
    }
  }
}
