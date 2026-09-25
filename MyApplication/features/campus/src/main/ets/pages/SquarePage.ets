import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';

/**
 * 动态模型
 */
interface Post {
  id: string;
  avatar: ResourceStr;
  nickname: string;
  time: string;
  topic: string;
  content: string;
  likeCount: number;
  commentCount: number;
  liked: boolean;
}

/**
 * 校园广场页
 * 浏览校园动态，支持话题筛选与互动
 */
@Component
export struct SquarePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State currentTopic: string = '全部';
  @State posts: Post[] = [];

  // 话题列表
  private readonly topics: string[] = ['全部', '校园生活', '学习交流', '美食分享', '运动健身', '求职就业'];

  // 动态 mock 数据
  private readonly allPosts: Post[] = [
    {
      id: 'p001', avatar: IconConstants.GRADUATION, nickname: '努力的小明', time: '10分钟前',
      topic: '学习交流', content: '今天在图书馆复习期末考试，发现高数还是有点难，有没有同学一起组队复习的？可以互相讨论题目。',
      likeCount: 24, commentCount: 8, liked: false
    },
    {
      id: 'p002', avatar: IconConstants.FOOD, nickname: '美食猎人', time: '30分钟前',
      topic: '美食分享', content: '二食堂新出的麻辣香锅真的太香了！分量足、味道正，强烈推荐给大家。坐标：二食堂二楼。',
      likeCount: 56, commentCount: 23, liked: false
    },
    {
      id: 'p003', avatar: IconConstants.RUN, nickname: '运动达人', time: '1小时前',
      topic: '运动健身', content: '今晚操场约跑，7点准时开始，欢迎喜欢跑步的同学一起来，跑完去食堂补充能量！',
      likeCount: 18, commentCount: 5, liked: false
    },
    {
      id: 'p004', avatar: IconConstants.WORK, nickname: '准职场人', time: '2小时前',
      topic: '求职就业', content: '收到春招的面试通知了，紧张又期待！有没有经历过同岗位面试的同学，可以分享下经验吗？',
      likeCount: 42, commentCount: 17, liked: false
    },
    {
      id: 'p005', avatar: IconConstants.FLOWER, nickname: '校园观察员', time: '3小时前',
      topic: '校园生活', content: '校园里的樱花开了，路过樱花大道真的太美了，建议大家下课去看看，春天的校园最浪漫。',
      likeCount: 89, commentCount: 31, liked: false
    },
    {
      id: 'p006', avatar: IconConstants.LIBRARY, nickname: '考研战士', time: '5小时前',
      topic: '学习交流', content: '考研倒计时100天，每天坚持去自习室，感觉自己进步了不少，加油！各位考研的同学一起努力！',
      likeCount: 67, commentCount: 12, liked: false
    }
  ];

  aboutToAppear(): void {
    // 深拷贝 mock 数据，便于交互修改
    let copied: Post[] = [];
    for (let i = 0; i < this.allPosts.length; i++) {
      const p = this.allPosts[i];
      const item: Post = {
        id: p.id, avatar: p.avatar, nickname: p.nickname, time: p.time,
        topic: p.topic, content: p.content, likeCount: p.likeCount,
        commentCount: p.commentCount, liked: p.liked
      };
      copied.push(item);
    }
    this.posts = copied;
  }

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
  private getFilteredPosts(): Post[] {
    if (this.currentTopic === '全部') {
      return this.posts;
    }
    return this.posts.filter((p: Post) => p.topic === this.currentTopic);
  }

  // MARK: - 交互方法
  private onTopicChange(topic: string): void {
    this.currentTopic = topic;
  }

  private onPublishClick(): void {
    CommonUtil.showToast('发布动态功能开发中');
  }

  private onLikeClick(post: Post): void {
    const index = this.posts.findIndex((p: Post) => p.id === post.id);
    if (index > -1) {
      const target = this.posts[index];
      target.liked = !target.liked;
      target.likeCount = target.liked ? target.likeCount + 1 : target.likeCount - 1;
      // 触发刷新
      this.posts = [...this.posts];
    }
  }

  private onCommentClick(post: Post): void {
    CommonUtil.showToast('查看评论');
  }

  private onShareClick(post: Post): void {
    CommonUtil.showToast('分享：' + post.nickname + '的动态');
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('校园广场')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Image(IconConstants.STUDY)
        .width(40)
        .height(40)
        .objectFit(ImageFit.Contain)
        .padding(10)
        .onClick(() => this.onPublishClick());
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 话题标签
  @Builder
  TopicTabs() {
    Scroll() {
      Row({ space: 8 }) {
        ForEach(this.topics, (topic: string) => {
          Text(topic)
            .fontSize(13)
            .fontWeight(this.currentTopic === topic ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.currentTopic === topic ? '#FFFFFF' : this.getTextSecondary())
            .backgroundColor(this.currentTopic === topic ? ColorConstants.PRIMARY : this.getBgCard())
            .padding({ left: 14, right: 14, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => this.onTopicChange(topic));
        }, (topic: string) => topic)
      }
      .padding({ left: 16, right: 16 });
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .align(Alignment.Start);
  }

  // MARK: - 动态卡片
  @Builder
  PostCard(post: Post) {
    Column() {
      // 用户信息行
      Row() {
        // 头像
        Image(post.avatar)
          .width(44)
          .height(44)
          .objectFit(ImageFit.Contain)
          .padding(8)
          .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
          .borderRadius(22);

        // 昵称 + 时间
        Column() {
          Text(post.nickname)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.getTextPrimary());

          Text(post.time)
            .fontSize(11)
            .fontColor(this.getTextTertiary())
            .margin({ top: 2 });
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 10 });

        // 话题标签
        Text('# ' + post.topic)
          .fontSize(11)
          .fontColor(ColorConstants.PRIMARY)
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .backgroundColor('rgba(10, 89, 247, 0.12)')
          .borderRadius(10);
      }
      .width('100%');

      // 内容
      Text(post.content)
        .fontSize(14)
        .fontColor(this.getTextPrimary())
        .lineHeight(22)
        .width('100%')
        .margin({ top: 12 });

      // 底部互动栏
      Row() {
        // 点赞
        Row() {
          Image(post.liked ? IconConstants.HEART_FILL : IconConstants.HEART)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(post.liked ? ColorConstants.IOS_RED : this.getTextSecondary());
          Text(post.likeCount.toString())
            .fontSize(13)
            .fontColor(post.liked ? ColorConstants.IOS_RED : this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 12, top: 6, bottom: 6 })
        .onClick(() => this.onLikeClick(post));

        // 评论
        Row() {
          Image(IconConstants.CHAT)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextSecondary());
          Text(post.commentCount.toString())
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 12, top: 6, bottom: 6 })
        .onClick(() => this.onCommentClick(post));

        // 分享
        Row() {
          Image(IconConstants.SHARE)
            .width(16)
            .height(16)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextSecondary());
          Text('分享')
            .fontSize(13)
            .fontColor(this.getTextSecondary())
            .margin({ left: 4 });
        }
        .padding({ left: 8, right: 8, top: 6, bottom: 6 })
        .onClick(() => this.onShareClick(post));

        Blank();

        Image(IconConstants.CHEVRON_RIGHT)
          .width(13)
          .height(13)
          .objectFit(ImageFit.Contain)
          .fillColor(this.getTextTertiary());
      }
      .width('100%')
      .margin({ top: 12 });
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.getBgCard())
    .borderRadius(12)
    .margin({ bottom: 12 });
  }

  // MARK: - 空状态
  @Builder
  EmptyState() {
    Column({ space: 12 }) {
      Image(IconConstants.NEWS)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain);

      Text('该话题下暂无动态')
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

      // 话题标签
      Column() {
        this.TopicTabs();
      }
      .width('100%')
      .padding({ top: 12, bottom: 12 });

      Divider()
        .color(this.getDividerColor())
        .strokeWidth(0.5);

      // 动态列表
      Scroll() {
        Column() {
          if (this.getFilteredPosts().length === 0) {
            this.EmptyState();
          } else {
            ForEach(this.getFilteredPosts(), (post: Post) => {
              this.PostCard(post);
            }, (post: Post) => post.id);
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 12, bottom: 16 });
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
