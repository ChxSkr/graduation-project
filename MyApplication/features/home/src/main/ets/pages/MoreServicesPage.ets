import router from '@ohos.router';
import { ColorConstants, GradientColor } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { Logger } from '@campus/common';

/**
 * 更多服务页面
 * 以网格卡片形式展示更多功能入口
 */
@Component
export struct MoreServicesPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  // 功能入口配置
  private services: ServiceItem[] = [
    { name: '校园助手', icon: IconConstants.ROBOT, route: 'pages/ai/AiChatPage' },
    { name: '健康生活', icon: IconConstants.ACTIVITY, route: 'pages/health/HealthPage' },
    { name: '考试安排', icon: IconConstants.EXAM, route: 'pages/exam/ExamPage' },
    { name: '校历查询', icon: IconConstants.CALENDAR, route: 'pages/calendar/CalendarPage' },
    { name: '校园广场', icon: IconConstants.PLAZA, route: '' },
    { name: '失物招领', icon: IconConstants.SEARCH, route: 'pages/lostfound/LostFoundPage' },
    { name: '我的发布', icon: IconConstants.CLIPBOARD, route: 'pages/lostfound/MyPublishPage' },
    { name: '编辑资料', icon: IconConstants.PERSON, route: 'pages/profile/EditProfilePage' },
    { name: '账号绑定', icon: IconConstants.LINK, route: 'pages/profile/AccountBindPage' },
    { name: '设置', icon: IconConstants.SETTINGS, route: 'pages/profile/SettingsPage' }
  ];

  // MARK: - 颜色辅助方法
  private getTextPrimary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY;
  }

  private getTextSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_SECONDARY : ColorConstants.TEXT_SECONDARY;
  }

  private getBgPage(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE;
  }

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  // MARK: - 交互方法
  private onServiceClick(service: ServiceItem): void {
    // 入口保留但功能未开发（如校园广场），仅提示不跳转
    if (service.route.length === 0) {
      CommonUtil.showToast('功能未开发');
      return;
    }
    router.pushUrl({ url: service.route }).catch((e: Object) => {
      Logger.error('跳转 ' + service.route + ' 失败: ' + JSON.stringify(e));
      CommonUtil.showToast('页面跳转失败');
    });
  }

  // MARK: - 渐变色
  private getServiceGradient(index: number): GradientColor {
    const gradients = ColorConstants.QUICK_ENTRY_GRADIENTS;
    return gradients[index % gradients.length];
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('更多服务')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Blank().width(40);
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgPage());
  }

  // MARK: - 单个服务卡片
  @Builder
  ServiceCard(service: ServiceItem, index: number) {
    Column({ space: 8 }) {
      Stack() {
        Image(service.icon)
          .width(24)
          .height(24)
          .objectFit(ImageFit.Contain)
          .fillColor(Color.White);
      }
      .width(48)
      .height(48)
      .borderRadius(16)
      .linearGradient({
        direction: GradientDirection.RightBottom,
        colors: [
          [this.getServiceGradient(index).start, 0],
          [this.getServiceGradient(index).end, 1]
        ]
      })
      .shadow({
        radius: 8,
        color: this.getServiceGradient(index).start + '55',
        offsetX: 0,
        offsetY: 3
      });

      Text(service.name)
        .fontSize(13)
        .fontColor(this.getTextPrimary())
        .maxLines(1);
    }
    .width('100%')
    .padding({ top: 16, bottom: 16 })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .shadow({
      radius: 10,
      color: 'rgba(20, 40, 90, 0.08)',
      offsetX: 0,
      offsetY: 3
    })
    .onClick(() => this.onServiceClick(service));
  }

  build() {
    Column() {
      this.NavBar();

      Divider()
        .color(this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER)
        .strokeWidth(0.5);

      Scroll() {
        // 4列网格，两行展示
        Grid() {
          ForEach(this.services, (service: ServiceItem, index: number) => {
            GridItem() {
              this.ServiceCard(service, index);
            }
          }, (service: ServiceItem) => service.name)
        }
        .columnsTemplate('1fr 1fr 1fr 1fr')
        .columnsGap(12)
        .rowsGap(12)
        .width('100%')
        .padding({ left: 16, right: 16, top: 16, bottom: 24 });
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1)
      .align(Alignment.Top);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}

/**
 * 服务入口项（内部类型）
 */
interface ServiceItem {
  name: string;
  icon: ResourceStr;
  route: string;
}
