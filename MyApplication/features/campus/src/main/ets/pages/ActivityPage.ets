import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';

/**
 * 活动模型
 */
interface Activity {
  id: string;
  title: string;
  category: string;
  time: string;
  location: string;
  organizer: string;
  coverColor: string;
  status: 'open' | 'closed' | 'full';
}

/**
 * 校园活动页（Tab 页）
 * 浏览校园活动，按分类筛选
 */
@Component
export struct ActivityPage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State currentCategory: string = '全部';

  // 分类列表
  private readonly categories: string[] = ['全部', '社团活动', '学术讲座', '文体赛事', '志愿服务'];

  // 活动 mock 数据
  private readonly allActivities: Activity[] = [
    {
      id: 'a001', title: '春季校园歌手大赛', category: '文体赛事',
      time: '2026-04-15 19:00', location: '大学生活动中心', organizer: '校学生会',
      coverColor: '#FF6B6B', status: 'open'
    },
    {
      id: 'a002', title: '人工智能前沿技术讲座', category: '学术讲座',
      time: '2026-04-20 14:00', location: '图书馆报告厅', organizer: '计算机学院',
      coverColor: '#0A59F7', status: 'open'
    },
    {
      id: 'a003', title: '社区助老志愿服务', category: '志愿服务',
      time: '2026-04-22 09:00', location: '阳光社区', organizer: '青年志愿者协会',
      coverColor: '#27C49A', status: 'full'
    },
    {
      id: 'a004', title: '吉他社春季音乐会', category: '社团活动',
      time: '2026-04-28 19:30', location: '校园广场', organizer: '吉他社',
      coverColor: '#AF52DE', status: 'open'
    },
    {
      id: 'a005', title: '校际篮球联赛', category: '文体赛事',
      time: '2026-05-03 15:00', location: '体育馆', organizer: '体育部',
      coverColor: '#FF9500', status: 'open'
    },
    {
      id: 'a006', title: '区块链技术应用研讨会', category: '学术讲座',
      time: '2026-05-10 14:30', location: '教1-301', organizer: '计算机协会',
      coverColor: '#8B6CE6', status: 'closed'
    }
  ];

  // MARK: - 颜色辅助方法
  private getTextPrimary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_PRIMARY : ColorConstants.TEXT_PRIMARY;
  }

  private getTextSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_SECONDARY : ColorConstants.TEXT_SECONDARY;
  }

  private getTextTertiary(): string {
    return this.isDarkMode ? ColorConstants.DARK_TEXT_TERTIARY : ColorConstants.TEXT_TERTIARY;
  }

  private getBgPage(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_PAGE : ColorConstants.BG_PAGE;
  }

  private getBgCard(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_CARD : ColorConstants.BG_CARD;
  }

  private getDividerColor(): string {
    return this.isDarkMode ? ColorConstants.DARK_DIVIDER : ColorConstants.DIVIDER;
  }

  // MARK: - 数据筛选
  private getFilteredActivities(): Activity[] {
    if (this.currentCategory === '全部') {
      return this.allActivities;
    }
    return this.allActivities.filter((a: Activity) => a.category === this.currentCategory);
  }

  private onCategoryChange(cat: string): void {
    this.currentCategory = cat;
  }

  private onActivityClick(activity: Activity): void {
    CommonUtil.showToast('查看活动详情');
  }

  // MARK: - 状态辅助
  private getStatusText(status: string): string {
    if (status === 'open') {
      return '报名中';
    }
    if (status === 'full') {
      return '已报满';
    }
    return '已结束';
  }

  private getStatusColor(status: string): string {
    if (status === 'open') {
      return ColorConstants.IOS_GREEN;
    }
    if (status === 'full') {
      return ColorConstants.IOS_ORANGE;
    }
    return ColorConstants.TEXT_TERTIARY;
  }

  // MARK: - 顶部标题
  @Builder
  Header() {
    Row() {
      Text('校园活动')
        .fontSize(22)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.getTextPrimary());
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 });
  }

  // MARK: - 分类标签
  @Builder
  CategoryTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.categories, (cat: string) => {
          Text(cat)
            .fontSize(13)
            .fontWeight(this.currentCategory === cat ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.currentCategory === cat ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.currentCategory === cat ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onCategoryChange(cat));
        }, (cat: string) => cat)
      }
      .padding({ left: 16, right: 16 });
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .align(Alignment.Start);
  }

  // MARK: - 活动卡片
  @Builder
  ActivityCard(activity: Activity) {
    Column() {
      // 封面色块
      Column() {
        Text(activity.category)
          .fontSize(13)
          .fontColor('#FFFFFF')
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor('rgba(255, 255, 255, 0.25)')
          .borderRadius(10);
      }
      .width('100%')
      .height(96)
      .backgroundColor(activity.coverColor)
      .justifyContent(FlexAlign.Center)
      .borderRadius({ topLeft: 12, topRight: 12 });

      // 内容区
      Column() {
        // 标题 + 状态
        Row() {
          Text(activity.title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);

          Text(this.getStatusText(activity.status))
            .fontSize(11)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getStatusColor(activity.status))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
            .borderRadius(10);
        }
        .width('100%');

        // 时间
        Row() {
          Image(IconConstants.CLOCK)
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .margin({ right: 6 });
          Text(activity.time)
            .fontSize(12)
            .fontColor(this.getTextSecondary());
        }
        .width('100%')
        .margin({ top: 8 });

        // 地点
        Row() {
          Image(IconConstants.LOCATION)
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .margin({ right: 6 });
          Text(activity.location)
            .fontSize(12)
            .fontColor(this.getTextSecondary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);
        }
        .width('100%')
        .margin({ top: 6 });

        // 主办方
        Row() {
          Image(IconConstants.PERSON)
            .width(13)
            .height(13)
            .objectFit(ImageFit.Contain)
            .margin({ right: 6 });
          Text('主办方：' + activity.organizer)
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
        .width('100%')
        .margin({ top: 6 });
      }
      .width('100%')
      .padding(14);
    }
    .width('100%')
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .clip(true)
    .onClick(() => this.onActivityClick(activity));
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.CALENDAR)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text('该分类下暂无活动')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      this.Header();
      this.CategoryTabs();

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5)
        .margin({ top: 12 });

      // 活动列表
      Scroll() {
        Column({ space: 12 }) {
          if (this.getFilteredActivities().length === 0) {
            this.EmptyState();
          } else {
            ForEach(this.getFilteredActivities(), (activity: Activity) => {
              this.ActivityCard(activity);
            }, (activity: Activity) => activity.id);
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 108 });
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
