import router from '@ohos.router';
import { ColorConstants } from '@campus/common';
import { IconConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { LostFoundApi, PublishParams } from '@campus/common';
import { Logger } from '@campus/common';
import { ItemType } from '@campus/common';

/**
 * 发布页
 * 支持发布寻物启事或招领启事
 */
@Component
export struct PublishPage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;
  @State selectedType: ItemType = 'lost';
  @State title: string = '';
  @State description: string = '';
  @State location: string = '';
  @State contact: string = '';
  @State category: string = '其他';
  @State eventTime: string = '';
  @State images: string[] = [];
  @State isSubmitting: boolean = false;

  // 分类选项
  private readonly categoryOptions: string[] = ['证件', '电子产品', '钥匙', '书籍', '其他'];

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

  // MARK: - 表单验证
  private validateForm(): boolean {
    if (this.title.trim().length === 0) {
      CommonUtil.showToast('请输入标题');
      return false;
    }
    if (this.description.trim().length === 0) {
      CommonUtil.showToast('请输入详细描述');
      return false;
    }
    if (this.location.trim().length === 0) {
      CommonUtil.showToast('请输入地点');
      return false;
    }
    if (this.contact.trim().length === 0) {
      CommonUtil.showToast('请输入联系方式');
      return false;
    }
    return true;
  }

  // MARK: - 提交发布
  private async onSubmitClick(): Promise<void> {
    if (this.isSubmitting) {
      return;
    }
    if (!this.validateForm()) {
      return;
    }
    this.isSubmitting = true;
    try {
      const params: PublishParams = {
        type: this.selectedType,
        title: this.title.trim(),
        description: this.description.trim(),
        location: this.location.trim(),
        contact: this.contact.trim(),
        category: this.category,
        images: this.images.length > 0 ? this.images : undefined,
        eventTime: this.eventTime || undefined
      };
      await LostFoundApi.publish(params);
      CommonUtil.showToast('发布成功');
      Logger.info('发布成功: ' + params.title);
      setTimeout(() => {
        router.back();
      }, 500);
    } catch (e) {
      Logger.error('发布失败: ' + JSON.stringify(e));
      CommonUtil.showToast('发布失败，请稍后重试');
    } finally {
      this.isSubmitting = false;
    }
  }

  // MARK: - 图片占位点击
  private onPickImageClick(): void {
    CommonUtil.showToast('图片上传功能开发中');
  }

  // MARK: - 日期选择
  private showDatePicker(): void {
    DatePickerDialog.show({
      start: new Date('2020-01-01'),
      end: new Date('2030-12-31'),
      selected: new Date(),
      onAccept: (value: DatePickerResult) => {
        const dateStr = this.formatDate(value);
        this.eventTime = dateStr;
      }
    });
  }

  private formatDate(value: DatePickerResult): string {
    const year = value.year ?? 0;
    const month = ((value.month ?? 0) + 1).toString().padStart(2, '0');
    const day = (value.day ?? 1).toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('发布')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextPrimary())
        .layoutWeight(1)
        .textAlign(TextAlign.Center);

      Text(this.isSubmitting ? '发布中' : '发布')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.isSubmitting ? this.getTextTertiary() : ColorConstants.PRIMARY)
        .width(40)
        .textAlign(TextAlign.Center)
        .onClick(() => this.onSubmitClick());
    }
    .width('100%')
    .height(56 + this.statusBarHeight)
    .padding({ left: 16, right: 16, top: this.statusBarHeight })
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 类型切换
  @Builder
  TypeSelector() {
    Column() {
      Text('信息类型')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextSecondary())
        .width('100%')
        .padding({ left: 16, bottom: 8 });

      Row() {
        // 寻物启事
        Column() {
          Text('寻物启事')
            .fontSize(14)
            .fontWeight(this.selectedType === 'lost' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.selectedType === 'lost' ? ColorConstants.PRIMARY : this.getTextSecondary());
        }
        .layoutWeight(1)
        .height(36)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.selectedType === 'lost' ? this.getBgCard() : ColorConstants.TRANSPARENT)
        .borderRadius(18)
        .onClick(() => this.selectedType = 'lost');

        // 招领启事
        Column() {
          Text('招领启事')
            .fontSize(14)
            .fontWeight(this.selectedType === 'found' ? FontWeight.Medium : FontWeight.Regular)
            .fontColor(this.selectedType === 'found' ? ColorConstants.PRIMARY : this.getTextSecondary());
        }
        .layoutWeight(1)
        .height(36)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.selectedType === 'found' ? this.getBgCard() : ColorConstants.TRANSPARENT)
        .borderRadius(18)
        .onClick(() => this.selectedType = 'found');
      }
      .width('100%')
      .height(40)
      .padding({ left: 2, right: 2 })
      .backgroundColor(ColorConstants.BG_SECONDARY)
      .borderRadius(20)
      .clip(true);
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 });
  }

  // MARK: - 表单项
  @Builder
  FormRow(label: string, placeholder: string, inputType: InputType, isRequired: boolean) {
    Row() {
      Text(label)
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80);

      if (isRequired) {
        Text('*')
          .fontSize(15)
          .fontColor(ColorConstants.IOS_RED)
          .margin({ right: 4 });
      }

      TextInput({ placeholder: placeholder })
        .fontSize(15)
        .placeholderColor(this.getTextTertiary())
        .backgroundColor(ColorConstants.TRANSPARENT)
        .layoutWeight(1)
        .type(inputType);
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 });
  }

  // MARK: - 分类标签选择
  @Builder
  CategorySelector() {
    Column() {
      Row() {
        Text('分类')
          .fontSize(15)
          .fontColor(this.getTextPrimary())
          .width(80);

        Text('*')
          .fontSize(15)
          .fontColor(ColorConstants.IOS_RED);
      }
      .width('100%')
      .padding({ left: 16, top: 14 });

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.categoryOptions, (opt: string) => {
            Text(opt)
              .fontSize(13)
              .fontWeight(this.category === opt ? FontWeight.Medium : FontWeight.Regular)
              .fontColor(this.category === opt ? '#FFFFFF' : this.getTextSecondary())
              .backgroundColor(this.category === opt ? ColorConstants.PRIMARY : (this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY))
              .padding({ left: 14, right: 14, top: 6, bottom: 6 })
              .borderRadius(16)
              .onClick(() => this.category = opt);
          }, (opt: string) => opt)
        }
        .padding({ left: 16, right: 16, top: 10, bottom: 14 });
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .align(Alignment.Start);
    }
    .width('100%');
  }

  // MARK: - 日期选择行
  @Builder
  DateRow() {
    Row() {
      Text('事件时间')
        .fontSize(15)
        .fontColor(this.getTextPrimary())
        .width(80);

      Text(this.eventTime.length > 0 ? this.eventTime : '请选择日期')
        .fontSize(15)
        .fontColor(this.eventTime.length > 0 ? this.getTextPrimary() : this.getTextTertiary())
        .layoutWeight(1)
        .textAlign(TextAlign.End);

      Image(IconConstants.CHEVRON_RIGHT)
        .width(13)
        .height(13)
        .objectFit(ImageFit.Contain)
        .fillColor(this.getTextTertiary())
        .margin({ left: 4 });
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 14, bottom: 14 })
    .onClick(() => this.showDatePicker());
  }

  // MARK: - 图片上传占位
  @Builder
  ImageUploadArea() {
    Column() {
      Text('图片（选填）')
        .fontSize(13)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.getTextSecondary())
        .width('100%')
        .padding({ left: 16, bottom: 8 });

      Row() {
        Column({ space: 4 }) {
          Image(IconConstants.CAMERA)
            .width(28)
            .height(28)
            .objectFit(ImageFit.Contain);
          Text('点击上传图片')
            .fontSize(12)
            .fontColor(this.getTextTertiary());
        }
        .width(96)
        .height(96)
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY)
        .borderRadius(12)
        .border({
          width: 1,
          color: this.getTextTertiary(),
          style: BorderStyle.Dashed
        })
        .onClick(() => this.onPickImageClick());
      }
      .padding({ left: 16, right: 16, bottom: 14 });
    }
    .width('100%');
  }

  build() {
    Column() {
      this.NavBar();

      Scroll() {
        Column() {
          // 类型选择
          this.TypeSelector();

          // 基本信息
          Column() {
            // 标题
            Row() {
              Text('标题')
                .fontSize(15)
                .fontColor(this.getTextPrimary())
                .width(80);
              Text('*')
                .fontSize(15)
                .fontColor(ColorConstants.IOS_RED);
              TextInput({ placeholder: '请输入标题' })
                .fontSize(15)
                .placeholderColor(this.getTextTertiary())
                .backgroundColor(ColorConstants.TRANSPARENT)
                .layoutWeight(1)
                .maxLength(30)
                .onChange((val: string) => this.title = val);
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 14 });

            Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });

            // 描述
            Column() {
              Row() {
                Text('详细描述')
                  .fontSize(15)
                  .fontColor(this.getTextPrimary());
                Text('*')
                  .fontSize(15)
                  .fontColor(ColorConstants.IOS_RED)
                  .margin({ right: 4 });
              }
              .width('100%')
              .padding({ left: 16, top: 14 });

              TextArea({ placeholder: '请详细描述物品特征、丢失/拾获经过等' })
                .fontSize(15)
                .placeholderColor(this.getTextTertiary())
                .backgroundColor(ColorConstants.TRANSPARENT)
                .width('100%')
                .height(100)
                .padding({ left: 12, right: 12 })
                .margin({ left: 4, right: 4, top: 8, bottom: 12 })
                .maxLength(200)
                .onChange((val: string) => this.description = val);
            }
            .width('100%');

            Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });

            // 地点
            Row() {
              Text('地点')
                .fontSize(15)
                .fontColor(this.getTextPrimary())
                .width(80);
              Text('*')
                .fontSize(15)
                .fontColor(ColorConstants.IOS_RED);
              TextInput({ placeholder: '请输入地点' })
                .fontSize(15)
                .placeholderColor(this.getTextTertiary())
                .backgroundColor(ColorConstants.TRANSPARENT)
                .layoutWeight(1)
                .onChange((val: string) => this.location = val);
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 14 });

            Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });

            // 联系方式
            Row() {
              Text('联系方式')
                .fontSize(15)
                .fontColor(this.getTextPrimary())
                .width(80);
              Text('*')
                .fontSize(15)
                .fontColor(ColorConstants.IOS_RED);
              TextInput({ placeholder: '请输入手机号或微信号' })
                .fontSize(15)
                .placeholderColor(this.getTextTertiary())
                .backgroundColor(ColorConstants.TRANSPARENT)
                .layoutWeight(1)
                .type(InputType.PhoneNumber)
                .onChange((val: string) => this.contact = val);
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 14, bottom: 14 });
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16, bottom: 12 });

          // 分类与时间卡片
          Column() {
            this.CategorySelector();
            Divider().color(this.getDividerColor()).strokeWidth(0.5).margin({ left: 16, right: 16 });
            this.DateRow();
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16, bottom: 12 });

          // 图片上传
          Column() {
            this.ImageUploadArea();
          }
          .width('100%')
          .backgroundColor(this.getBgCard())
          .borderRadius(12)
          .clip(true)
          .margin({ left: 16, right: 16, bottom: 24 });

          // 底部发布按钮
          Button(this.isSubmitting ? '发布中...' : '确认发布')
            .width('100%')
            .height(48)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#FFFFFF')
            .backgroundColor(this.isSubmitting ? ColorConstants.TEXT_TERTIARY : ColorConstants.PRIMARY)
            .borderRadius(12)
            .enabled(!this.isSubmitting)
            .onClick(() => this.onSubmitClick());
        }
        .padding({ top: 12 });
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
