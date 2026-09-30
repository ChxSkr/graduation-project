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
import { AvatarUtil } from '@campus/common';
import { ApiError } from '@campus/common';

/**
 * 表单行参数
 * 注意：必须整体作为一个对象「按引用」传入 @Builder，
 * 否则 ArkUI 对 @Builder 的按值传参不会随状态变量变化刷新 UI，
 * 会导致异步加载的资料无法回填到输入框。
 */
interface EditFormRowOptions {
  label: string;
  value: string;
  placeholder: string;
  editable: boolean;
  isLast: boolean;
  onValueChange: (value: string) => void;
}

@Component
export struct EditProfilePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @StorageLink('userType') userType: string = '';
  // 表单字段
  @State name: string = '';
  @State studentId: string = '';
  @State college: string = '';
  @State major: string = '';
  @State grade: string = '';
  @State phone: string = '';
  @State email: string = '';
  // 头像（后端返回的相对地址，如 /uploads/avatar/av_s12_xxx.jpg）
  @State avatar: string = '';
  @State isUploadingAvatar: boolean = false;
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
      // 学生取学号、教师取工号（account）
      this.studentId = userInfo.studentId || userInfo.account || '';
      this.college = userInfo.college || '';
      this.major = userInfo.major || '';
      this.grade = userInfo.grade || '';
      this.phone = userInfo.phone || '';
      this.email = userInfo.email || '';
      // 头像以服务端为准，并同步到全局状态与本地缓存
      this.avatar = userInfo.avatar || '';
      AvatarUtil.apply(this.avatar);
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

  /**
   * 更换头像：选图 → 上传 → 即时生效
   *
   * 上传接口在服务端完成「落盘 + 写库 + 清理旧文件」，因此选图成功后无需再点保存；
   * 用户取消选择时静默返回，不打断编辑流程。
   */
  private async changeAvatar(): Promise<void> {
    if (this.isUploadingAvatar) {
      return;
    }
    const localUri: string = await AvatarUtil.pickImage();
    if (!localUri) {
      return;
    }
    this.isUploadingAvatar = true;
    try {
      const updatedUser: UserInfo = await UserApi.uploadAvatar(localUri);
      this.avatar = updatedUser.avatar || '';
      AvatarUtil.apply(this.avatar);
      Logger.info('EditProfilePage: 头像更新成功 ' + this.avatar);
      CommonUtil.showToast('头像已更新');
    } catch (e) {
      const err = e as ApiError;
      Logger.error('EditProfilePage: 头像上传失败 ' + JSON.stringify(e));
      CommonUtil.showToast(err.message || '头像上传失败，请重试');
    } finally {
      this.isUploadingAvatar = false;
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
  FormRow(opts: EditFormRowOptions) {
    Column() {
      Row() {
        Text(opts.label)
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width(80)

        if (opts.editable) {
          TextInput({ text: opts.value, placeholder: opts.placeholder })
            .fontSize(15)
            .fontColor(this.getTextPrimary())
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .textAlign(TextAlign.End)
            .onChange((val: string) => {
              opts.onValueChange(val);
            })
        } else {
          Text(opts.value || '—')
            .fontSize(15)
            .fontColor(this.getTextTertiary())
            .layoutWeight(1)
            .textAlign(TextAlign.End)
        }
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 12, bottom: 12 })

      if (!opts.isLast) {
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
      .height(56 + this.statusBarHeight)
      .padding({ left: 16, right: 16, top: this.statusBarHeight })
      .backgroundColor(this.getBgPage())

      // 内容区域
      Scroll() {
        Column() {
          // 头像区域：已设置头像时显示图片，未设置时回退姓名首字母渐变
          Column() {
            Stack() {
              if (AvatarUtil.hasAvatar(this.avatar)) {
                Image(AvatarUtil.resolveUrl(this.avatar))
                  .width(96)
                  .height(96)
                  .borderRadius(48)
                  .objectFit(ImageFit.Cover)
                  .backgroundColor(this.getDividerColor())
              } else {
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
              }

              // 上传中遮罩：同时起到防重复点击的视觉反馈作用
              if (this.isUploadingAvatar) {
                Column() {
                  LoadingProgress()
                    .width(30)
                    .height(30)
                    .color('#FFFFFF')
                }
                .width(96)
                .height(96)
                .borderRadius(48)
                .justifyContent(FlexAlign.Center)
                .backgroundColor('rgba(0, 0, 0, 0.45)')
              }
            }
            .width(96)
            .height(96)

            Text(this.isUploadingAvatar ? '上传中…' : '点击修改头像')
              .fontSize(13)
              .fontColor(this.getTextTertiary())
              .margin({ top: 8 })
          }
          .width('100%')
          .padding({ top: 24, bottom: 8 })
          .onClick(() => {
            this.changeAvatar();
          })

          // 基本信息：姓名（可编辑）、学号（只读）
          this.GroupHeader('基本信息')
          Column() {
            this.FormRow({
              label: '姓名',
              value: this.name,
              placeholder: '请输入姓名',
              editable: true,
              isLast: false,
              onValueChange: (value: string) => {
                this.name = value;
                this.checkChanges();
              }
            })
            this.FormRow({
              label: this.userType === 'TEACHER' ? '工号' : '学号',
              value: this.studentId,
              placeholder: '',
              editable: false,
              isLast: true,
              onValueChange: (value: string) => {}
            })
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 院系信息：学院、专业、年级（教师无专业/年级，仅展示学院）
          this.GroupHeader('院系信息')
          Column() {
            this.FormRow({
              label: '学院',
              value: this.college,
              placeholder: '请输入学院',
              editable: true,
              isLast: this.userType === 'TEACHER',
              onValueChange: (value: string) => {
                this.college = value;
                this.checkChanges();
              }
            })
            if (this.userType !== 'TEACHER') {
              this.FormRow({
                label: '专业',
                value: this.major,
                placeholder: '请输入专业',
                editable: true,
                isLast: false,
                onValueChange: (value: string) => {
                  this.major = value;
                  this.checkChanges();
                }
              })
              this.FormRow({
                label: '年级',
                value: this.grade,
                placeholder: '请输入年级',
                editable: true,
                isLast: true,
                onValueChange: (value: string) => {
                  this.grade = value;
                  this.checkChanges();
                }
              })
            }
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16 })

          // 联系方式：手机号、邮箱
          this.GroupHeader('联系方式')
          Column() {
            this.FormRow({
              label: '手机号',
              value: this.phone,
              placeholder: '请输入手机号',
              editable: true,
              isLast: false,
              onValueChange: (value: string) => {
                this.phone = value;
                this.checkChanges();
              }
            })
            this.FormRow({
              label: '邮箱',
              value: this.email,
              placeholder: '请输入邮箱',
              editable: true,
              isLast: true,
              onValueChange: (value: string) => {
                this.email = value;
                this.checkChanges();
              }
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
