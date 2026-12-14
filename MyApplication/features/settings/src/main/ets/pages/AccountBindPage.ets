import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { UserApi } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { Logger } from '@campus/common';
import { UserInfo } from '@campus/common';

@Component
export struct AccountBindPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  // 用户信息
  @State studentId: string = '';
  @State userName: string = '';
  @State phone: string = '';
  @State email: string = '';
  @State isLoading: boolean = false;
  // 微信绑定状态（mock）
  @State wechatBound: boolean = true;
  // 当前设备信息（mock）
  @State deviceName: string = 'HUAWEI Mate 60 Pro';
  @State loginTime: string = '2026-07-23 09:30';

  // 颜色辅助方法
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

  aboutToAppear() {
    this.loadUserInfo();
  }

  // 加载用户信息
  private async loadUserInfo(): Promise<void> {
    if (!ApiConfig.isLoggedIn()) {
      CommonUtil.showToast('请先登录');
      router.back();
      return;
    }
    this.isLoading = true;
    try {
      const userInfo: UserInfo = await UserApi.getInfo();
      this.studentId = userInfo.studentId || '';
      this.userName = userInfo.name || '';
      this.phone = userInfo.phone || '';
      this.email = userInfo.email || '';
      Logger.info('AccountBindPage: 用户信息加载成功');
    } catch (e) {
      Logger.error('AccountBindPage: 加载用户信息失败 ' + JSON.stringify(e));
      CommonUtil.showToast('加载信息失败，请重试');
    } finally {
      this.isLoading = false;
    }
  }

  @Builder
  GroupHeader(title: string) {
    Text(title)
      .fontSize(13)
      .fontColor(this.getTextSecondary())
      .margin({ left: 16, bottom: 8, top: 24 })
  }

  @Builder
  InfoRow(label: string, value: string, isLast: boolean) {
    Column() {
      Row() {
        Text(label)
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width(90)

        Text(value || '—')
          .fontSize(15)
          .fontColor(this.getTextSecondary())
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16 })
      }
    }
  }

  @Builder
  BindRow(icon: ResourceStr, label: string, value: string, isBound: boolean, isLast: boolean, action: () => void) {
    Column() {
      Row() {
        Image(icon)
          .width(28)
          .height(28)
          .padding(4)
          .objectFit(ImageFit.Contain)

        Text(label)
          .fontSize(16)
          .fontColor(this.getTextPrimary())
          .margin({ left: 12 })

        Text(isBound ? value : '未绑定')
          .fontSize(14)
          .fontColor(isBound ? this.getTextSecondary() : this.getTextTertiary())
          .layoutWeight(1)
          .textAlign(TextAlign.End)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .margin({ right: 8 })

        Text(isBound ? '更换' : '绑定')
          .fontSize(14)
          .fontColor(ColorConstants.PRIMARY)
          .onClick(() => action())
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 56 })
      }
    }
  }

  @Builder
  DeviceRow(label: string, value: string, isLast: boolean, isCurrent: boolean) {
    Column() {
      Row() {
        Text(label)
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width(90)

        Text(value)
          .fontSize(15)
          .fontColor(this.getTextSecondary())
          .layoutWeight(1)

        if (isCurrent) {
          Text('当前设备')
            .fontSize(12)
            .fontColor('#FFFFFF')
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .borderRadius(10)
            .backgroundColor(ColorConstants.IOS_GREEN)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 14, bottom: 14 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16 })
      }
    }
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        BackButton()

        Text('账号绑定')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank().width(40)
      }
      .width('100%')
      .height(56 + this.statusBarHeight)
      .padding({ left: 16, right: 16, top: this.statusBarHeight })
      .backgroundColor(this.getBgPage())

      // 可滚动内容
      Scroll() {
        Column() {
          // 基本信息组（只读）
          this.GroupHeader('基本信息')
          Column() {
            this.InfoRow('学号', this.studentId, false)
            this.InfoRow('姓名', this.userName, true)
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 绑定状态组
          this.GroupHeader('绑定状态')
          Column() {
            // 手机号
            this.BindRow(IconConstants.MOBILE, '手机号', this.phone ? CommonUtil.maskPhone(this.phone) : '', this.phone.length > 0, false, () => {
              CommonUtil.showToast('更换手机号功能开发中');
            })
            // 邮箱
            this.BindRow(IconConstants.EMAIL, '邮箱', this.email, this.email.length > 0, false, () => {
              CommonUtil.showToast('绑定邮箱功能开发中');
            })
            // 微信
            this.BindRow(IconConstants.WECHAT, '微信', '已绑定', this.wechatBound, true, () => {
              if (this.wechatBound) {
                CommonUtil.showToast('解绑微信功能开发中');
              } else {
                CommonUtil.showToast('绑定微信功能开发中');
              }
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 登录设备组
          this.GroupHeader('登录设备')
          Column() {
            this.DeviceRow('设备名称', this.deviceName, false, false)
            this.DeviceRow('登录时间', this.loginTime, false, false)
            this.DeviceRow('设备标识', '当前登录设备', true, true)
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16, bottom: 40 })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .align(Alignment.Top)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage())
  }
}
