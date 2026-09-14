import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { UserApi, UpdateUserParams } from '@campus/common';
import { ApiConfig } from '@campus/common';
import { Logger } from '@campus/common';
import { PreferencesUtil } from '@campus/common';
import { PrefKeys } from '@campus/common';
import { UserInfo } from '@campus/common';

@Component
export struct EditProfilePage {
  @StorageLink('darkMode') isDarkMode: boolean = false;
  // 表单字段
  @State name: string = '';
  @State studentId: string = '';
  @State college: string = '';
  @State major: string = '';
  @State grade: string = '';
  @State phone: string = '';
  @State email: string = '';
  // 原始数据（用于变更检测）
  @State originalName: string = '';
  @State originalCollege: string = '';
  @State originalMajor: string = '';
  @State originalGrade: string = '';
  @State originalPhone: string = '';
  @State originalEmail: string = '';
  // 是否有修改
  @State hasChanges: boolean = false;
  @State isSaving: boolean = false;
  @State isLoading: boolean = false;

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
    // 登录检查
    if (!ApiConfig.isLoggedIn()) {
      CommonUtil.showToast('请先登录');
      router.back();
      return;
    }
    this.loadUserInfo();
  }

  // 加载用户信息预填表单
  private async loadUserInfo(): Promise<void> {
    this.isLoading = true;
    try {
      const userInfo: UserInfo = await UserApi.getInfo();
      this.name = userInfo.name || '';
      this.studentId = userInfo.studentId || '';
      this.college = userInfo.college || '';
      this.major = userInfo.major || '';
      this.grade = userInfo.grade || '';
      this.phone = userInfo.phone || '';
      this.email = userInfo.email || '';
      // 保存原始数据用于变更检测
      this.originalName = this.name;
      this.originalCollege = this.college;
      this.originalMajor = this.major;
      this.originalGrade = this.grade;
      this.originalPhone = this.phone;
      this.originalEmail = this.email;
      this.hasChanges = false;
      Logger.info('EditProfilePage: 用户信息加载成功');
    } catch (e) {
      Logger.error('EditProfilePage: 加载用户信息失败 ' + JSON.stringify(e));
      CommonUtil.showToast('加载信息失败，请重试');
    } finally {
      this.isLoading = false;
    }
  }

  // 检测是否有修改
  private checkChanges(): void {
    this.hasChanges = this.name !== this.originalName ||
      this.college !== this.originalCollege ||
      this.major !== this.originalMajor ||
      this.grade !== this.originalGrade ||
      this.phone !== this.originalPhone ||
      this.email !== this.originalEmail;
  }

  // 表单验证
  private validateForm(): boolean {
    if (!this.name || this.name.trim().length === 0) {
      CommonUtil.showToast('姓名不能为空');
      return false;
    }
    if (this.phone && !/^1[3-9]\d{9}$/.test(this.phone)) {
      CommonUtil.showToast('手机号格式不正确');
      return false;
    }
    if (this.email && !/^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/.test(this.email)) {
      CommonUtil.showToast('邮箱格式不正确');
      return false;
    }
    return true;
  }

  // 保存用户信息
  private async saveUserInfo(): Promise<void> {
    if (!this.hasChanges || this.isSaving) {
      return;
    }
    if (!this.validateForm()) {
      return;
    }
    this.isSaving = true;
    try {
      const params: UpdateUserParams = {
        name: this.name,
        college: this.college,
        major: this.major,
        grade: this.grade,
        phone: this.phone,
        email: this.email
      };
      const updatedUser: UserInfo = await UserApi.updateInfo(params);
      Logger.info('EditProfilePage: 保存成功 ' + updatedUser.name);
      // 同步用户名到 AppStorage 和 Preferences
      if (updatedUser.name) {
        AppStorage.setOrCreate('userName', updatedUser.name);
        PreferencesUtil.putString(PrefKeys.USER_NAME, updatedUser.name);
      }
      CommonUtil.showToast('保存成功');
      // 延迟500ms返回
      setTimeout(() => {
        router.back();
      }, 500);
    } catch (e) {
      Logger.error('EditProfilePage: 保存失败 ' + JSON.stringify(e));
      CommonUtil.showToast('保存失败，请重试');
    } finally {
      this.isSaving = false;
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
  FormRow(label: string, isLast: boolean, value: string, placeholder: string, editable: boolean, onChange: (value: string) => void) {
    Column() {
      Row() {
        Text(label)
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width(80)

        if (editable) {
          TextInput({ text: value, placeholder: placeholder })
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .textAlign(TextAlign.End)
            .onChange((val: string) => {
              onChange(val);
            })
        } else {
          Text(value)
            .fontSize(15)
            .fontColor(this.getTextTertiary())
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (!isLast) {
        Divider()
          .color(this.getDividerColor())
          .margin({ left: 16 })
      }
    }
  }

  @Builder
  EditableField(value: string, placeholder: string, onChange: (value: string) => void) {
    TextInput({ text: value, placeholder: placeholder })
      .fontSize(15)
      .fontColor(this.getTextPrimary())
      .backgroundColor(ColorConstants.TRANSPARENT)
      .padding({ top: 0, bottom: 0, left: 0, right: 0 })
      .layoutWeight(1)
      .onChange((value: string) => {
        onChange(value);
      })
  }

  @Builder
  ReadonlyField(value: string) {
    Text(value || '—')
      .fontSize(15)
      .fontColor(this.getTextTertiary())
      .layoutWeight(1)
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        BackButton()

        Text('编辑资料')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.getTextPrimary())
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('保存')
          .fontSize(16)
          .fontWeight(this.hasChanges ? FontWeight.Medium : FontWeight.Regular)
          .fontColor(this.hasChanges ? ColorConstants.PRIMARY : this.getTextTertiary())
          .width(44)
          .textAlign(TextAlign.End)
          .onClick(() => {
            this.saveUserInfo();
          })
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(this.getBgPage())

      // 内容区域
      Scroll() {
        Column() {
          // 头像区域
          Column() {
            // 蓝青渐变圆形头像
            Text(this.name ? this.name.charAt(0).toUpperCase() : 'U')
              .fontSize(48)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .width(96)
              .height(96)
              .borderRadius(48)
              .textAlign(TextAlign.Center)
              .linearGradient({
                direction: GradientDirection.Right,
                colors: [[ColorConstants.PRIMARY_GRADIENT_START, 0], [ColorConstants.PRIMARY_GRADIENT_END, 1]]
              })

            Text('点击修改头像')
              .fontSize(13)
              .fontColor(this.getTextTertiary())
              .margin({ top: 8 })
          }
          .width('100%')
          .padding({ top: 24, bottom: 8 })
          .onClick(() => {
            CommonUtil.showToast('头像修改功能开发中');
          })

          // 基本信息：姓名（可编辑）、学号（只读）
          this.GroupHeader('基本信息')
          Column() {
            this.FormRow('姓名', false, this.name, '请输入姓名', true, (value: string) => {
              this.name = value;
              this.checkChanges();
            })
            this.FormRow('学号', true, this.studentId, '', false, (value: string) => {})
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 院系信息：学院、专业、年级
          this.GroupHeader('院系信息')
          Column() {
            this.FormRow('学院', false, this.college, '请输入学院', true, (value: string) => {
              this.college = value;
              this.checkChanges();
            })
            this.FormRow('专业', false, this.major, '请输入专业', true, (value: string) => {
              this.major = value;
              this.checkChanges();
            })
            this.FormRow('年级', true, this.grade, '请输入年级', true, (value: string) => {
              this.grade = value;
              this.checkChanges();
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 联系方式：手机号、邮箱
          this.GroupHeader('联系方式')
          Column() {
            this.FormRow('手机号', false, this.phone, '请输入手机号', true, (value: string) => {
              this.phone = value;
              this.checkChanges();
            })
            this.FormRow('邮箱', true, this.email, '请输入邮箱', true, (value: string) => {
              this.email = value;
              this.checkChanges();
            })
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
