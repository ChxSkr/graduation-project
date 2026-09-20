import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';

/**
 * 社团模型
 */
interface Club {
  id: string;
  name: string;
  icon: ResourceStr;
  category: string;
  intro: string;
  memberCount: number;
}

/**
 * 社团列表页
 * 浏览校园社团，按分类筛选
 */
@Component
export struct ClubPage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State currentCategory: string = '全部';

  // 分类列表
  private readonly categories: string[] = ['全部', '学术科技', '文化艺术', '体育健身', '公益服务', '创新创业'];

  // 社团 mock 数据
  private readonly allClubs: Club[] = [
    {
      id: 'c001', name: '计算机协会', icon: IconConstants.LAPTOP, category: '学术科技',
      intro: '专注于计算机技术研究与交流，定期举办技术分享会与编程比赛。', memberCount: 156
    },
    {
      id: 'c002', name: '机器人创新实验室', icon: IconConstants.ROBOT, category: '学术科技',
      intro: '致力于机器人研发与人工智能应用，参加国内外机器人大赛。', memberCount: 88
    },
    {
      id: 'c003', name: '吉他社', icon: IconConstants.MUSIC, category: '文化艺术',
      intro: '聚集音乐爱好者，开展吉他教学、乐队组建与校园演出活动。', memberCount: 124
    },
    {
      id: 'c004', name: '汉服社', icon: IconConstants.CULTURE, category: '文化艺术',
      intro: '传承与弘扬汉服文化，定期举办汉服展示、传统礼仪体验活动。', memberCount: 96
    },
    {
      id: 'c005', name: '篮球协会', icon: IconConstants.SPORT, category: '体育健身',
      intro: '组织校内外篮球赛事与训练，提升篮球技艺，培养团队精神。', memberCount: 203
    },
    {
      id: 'c006', name: '瑜伽社', icon: IconConstants.YOGA, category: '体育健身',
      intro: '推广健康生活方式，开展瑜伽教学与冥想放松活动。', memberCount: 75
    },
    {
      id: 'c007', name: '青年志愿者协会', icon: IconConstants.CLUB, category: '公益服务',
      intro: '组织各类志愿服务活动，服务校园与社会，传递爱心。', memberCount: 312
    },
    {
      id: 'c008', name: '创新创业俱乐部', icon: IconConstants.ROCKET, category: '创新创业',
      intro: '搭建创业交流平台，开展创业培训、项目路演与资源对接。', memberCount: 134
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
  private getFilteredClubs(): Club[] {
    if (this.currentCategory === '全部') {
      return this.allClubs;
    }
    return this.allClubs.filter((c: Club) => c.category === this.currentCategory);
  }

  private onCategoryChange(cat: string): void {
    this.currentCategory = cat;
  }

  private onClubClick(club: Club): void {
    CommonUtil.showToast('查看' + club.name);
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('社团列表')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Blank().width(40);
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.getBgCard());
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
    .width('100%');
  }

  // MARK: - 社团卡片
  @Builder
  ClubCard(club: Club) {
    Row() {
      // 左侧图标
      Column() {
        Image(club.icon)
          .width(32)
          .height(32)
          .objectFit(ImageFit.Contain);
      }
      .width(64)
      .height(64)
      .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
      .borderRadius(12)
      .justifyContent(FlexAlign.Center);

      // 右侧内容
      Column() {
        // 名称 + 分类标签
        Row() {
          Text(club.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary())
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1);

          Text(club.category)
            .fontSize(11)
            .fontColor(ColorConstants.PRIMARY)
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .backgroundColor('rgba(10, 89, 247, 0.12)')
            .borderRadius(10);
        }
        .width('100%');

        // 简介
        Text(club.intro)
          .fontSize(12)
          .fontColor(this.getTextSecondary())
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
          .margin({ top: 6 });

        // 成员数
        Row({ space: 4 }) {
          Image(IconConstants.CLUB)
            .width(12)
            .height(12)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary());

          Text(club.memberCount + ' 人')
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
        .alignItems(VerticalAlign.Center)
        .width('100%')
        .margin({ top: 6 });
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .onClick(() => this.onClubClick(club));
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.SEARCH)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text('该分类下暂无社团')
        .fontSize(14)
        .fontColor(this.getTextTertiary());
    }
    .width('100%')
    .padding({ top: 80, bottom: 80 })
    .justifyContent(FlexAlign.Center);
  }

  build() {
    Column() {
      this.NavBar();

      // 分类标签
      Column() {
        this.CategoryTabs();
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 });

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      // 列表
      Scroll() {
        Column({ space: 12 }) {
          if (this.getFilteredClubs().length === 0) {
            this.EmptyState();
          } else {
            ForEach(this.getFilteredClubs(), (club: Club) => {
              this.ClubCard(club);
            }, (club: Club) => club.id);
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 16 });
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Off)
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
