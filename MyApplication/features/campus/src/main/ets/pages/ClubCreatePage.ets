import router from '@ohos.router';
import { IconConstants } from '@campus/common';
import { ColorConstants } from '@campus/common';
import { CommonUtil } from '@campus/common';
import { BackButton } from '@campus/common';
import { Logger } from '@campus/common';
import { DebounceUtil } from '@campus/common';
import { ClubApi } from '@campus/common';
import { ApiError } from '@campus/common';
import { ClubCreationApplyRequest } from '@campus/common';
import { TeacherOption } from '@campus/common';

/**
 * 创建社团申请页
 * 学生填写社团信息并搜索选择一位指导教师，提交后由管理员审核，审核通过才成立社团。
 */
@Component
export struct ClubCreatePage {
  @StorageProp('statusBarHeight') statusBarHeight: number = 0;
  @StorageLink('darkMode') isDarkMode: boolean = false;

  @State clubName: string = '';
  @State category: string = '';
  @State description: string = '';
  @State reason: string = '';

  // 指导教师搜索
  @State teacherKeyword: string = '';
  @State teacherOptions: TeacherOption[] = [];
  @State selectedTeacher: TeacherOption | null = null;
  @State searching: boolean = false;

  @State submitting: boolean = false;

  private readonly categories: string[] = ['学术科技', '文化艺术', '体育健身', '公益服务', '创新创业'];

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

  private getBgSecondary(): string {
    return this.isDarkMode ? ColorConstants.DARK_BG_SECONDARY : ColorConstants.BG_SECONDARY;
  }

  // MARK: - 指导教师搜索
  private onTeacherKeywordChange(val: string): void {
    this.teacherKeyword = val;
    if (val.trim() === '') {
      this.teacherOptions = [];
      return;
    }
    DebounceUtil.debounce('clubTeacherSearch', () => {
      this.searchTeachers();
    }, 300);
  }

  private async searchTeachers(): Promise<void> {
    const keyword = this.teacherKeyword.trim();
    if (keyword === '') {
      this.teacherOptions = [];
      return;
    }
    this.searching = true;
    try {
      this.teacherOptions = await ClubApi.searchTeachers(keyword);
    } catch (e) {
      this.teacherOptions = [];
      Logger.error('ClubCreatePage: 搜索指导教师失败 ' + JSON.stringify(e));
    } finally {
      this.searching = false;
    }
  }

  private onSelectTeacher(teacher: TeacherOption): void {
    this.selectedTeacher = teacher;
    this.teacherOptions = [];
    this.teacherKeyword = '';
  }

  private onReselectTeacher(): void {
    this.selectedTeacher = null;
  }

  // MARK: - 提交
  private canSubmit(): boolean {
    return this.clubName.trim() !== '' && this.selectedTeacher !== null && !this.submitting;
  }

  private async onSubmit(): Promise<void> {
    if (this.clubName.trim() === '') {
      CommonUtil.showToast('请填写社团名称');
      return;
    }
    const teacher = this.selectedTeacher;
    if (teacher === null) {
      CommonUtil.showToast('请选择指导教师');
      return;
    }
    if (this.submitting) {
      return;
    }

    const body: ClubCreationApplyRequest = {
      clubName: this.clubName.trim(),
      category: this.category,
      description: this.description.trim(),
      teacherId: teacher.id,
      reason: this.reason.trim()
    };

    this.submitting = true;
    try {
      await ClubApi.applyCreation(body);
      CommonUtil.showToast('已提交，等待管理员审核');
      router.back();
    } catch (e) {
      const err = e as ApiError;
      CommonUtil.showToast(err.message || '提交失败，请稍后重试');
      Logger.error('ClubCreatePage: 提交创建申请失败 ' + JSON.stringify(e));
    } finally {
      this.submitting = false;
    }
  }

  // MARK: - 导航栏
  @Builder
  NavBar() {
    Row() {
      BackButton();

      Text('创建社团')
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
    .backgroundColor(this.getBgCard());
  }

  // MARK: - 表单区块标题
  @Builder
  FieldLabel(label: string, required: boolean) {
    Row() {
      Text(label)
        .fontSize(13)
        .fontColor(this.getTextSecondary());

      if (required) {
        Text(' *')
          .fontSize(13)
          .fontColor(ColorConstants.IOS_RED);
      }
    }
    .width('100%')
    .margin({ bottom: 8 });
  }

  // MARK: - 指导教师选择
  @Builder
  TeacherPicker() {
    Column() {
      this.FieldLabel('指导教师', true);

      if (this.selectedTeacher !== null) {
        Row() {
          Column() {
            Text(this.selectedTeacher.name)
              .fontSize(14)
              .fontColor(this.getTextPrimary())
              .width('100%');

            Text(this.teacherSubtitle(this.selectedTeacher))
              .fontSize(12)
              .fontColor(this.getTextTertiary())
              .width('100%')
              .margin({ top: 4 });
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1);

          Text('重选')
            .fontSize(13)
            .fontColor(ColorConstants.PRIMARY)
            .onClick(() => this.onReselectTeacher());
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.getBgSecondary())
        .borderRadius(8)
        .alignItems(VerticalAlign.Center);
      } else {
        Row() {
          Image(IconConstants.SEARCH)
            .width(14)
            .height(14)
            .objectFit(ImageFit.Contain)
            .fillColor(this.getTextTertiary())
            .margin({ right: 8 });

          TextInput({ placeholder: '输入教师姓名或工号搜索', text: this.teacherKeyword })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .backgroundColor(ColorConstants.TRANSPARENT)
            .layoutWeight(1)
            .onChange((val: string) => this.onTeacherKeywordChange(val));
        }
        .width('100%')
        .height(42)
        .padding({ left: 12, right: 12 })
        .backgroundColor(this.getBgSecondary())
        .borderRadius(8);

        if (this.searching) {
          Text('搜索中...')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .margin({ top: 8 });
        } else if (this.teacherOptions.length > 0) {
          List() {
            ForEach(this.teacherOptions, (teacher: TeacherOption) => {
              ListItem() {
                Column() {
                  Text(teacher.name)
                    .fontSize(14)
                    .fontColor(this.getTextPrimary())
                    .width('100%');

                  Text(this.teacherSubtitle(teacher))
                    .fontSize(12)
                    .fontColor(this.getTextTertiary())
                    .width('100%')
                    .margin({ top: 4 });
                }
                .alignItems(HorizontalAlign.Start)
                .padding({ top: 10, bottom: 10 })
                .onClick(() => this.onSelectTeacher(teacher));
              }
            }, (teacher: TeacherOption) => String(teacher.id))
          }
          .width('100%')
          .height(160)
          .margin({ top: 8 })
          .backgroundColor(this.getBgSecondary())
          .borderRadius(8)
          .divider({ strokeWidth: 0.5, color: this.getTextTertiary() })
          .scrollBar(BarState.Off);
        } else if (this.teacherKeyword.trim() !== '') {
          Text('未找到匹配的教师')
            .fontSize(12)
            .fontColor(this.getTextTertiary())
            .margin({ top: 8 });
        }
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start);
  }

  private teacherSubtitle(teacher: TeacherOption): string {
    const parts: string[] = [];
    if (teacher.title !== undefined && teacher.title !== '') {
      parts.push(teacher.title);
    }
    if (teacher.college !== undefined && teacher.college !== '') {
      parts.push(teacher.college);
    }
    return parts.length > 0 ? parts.join(' · ') : '教师';
  }

  // MARK: - 表单内容
  @Builder
  FormContent() {
    Scroll() {
      Column({ space: 20 }) {
        // 社团名称
        Column() {
          this.FieldLabel('社团名称', true);
          TextInput({ placeholder: '请输入社团名称', text: this.clubName })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .backgroundColor(this.getBgSecondary())
            .borderRadius(8)
            .onChange((val: string) => {
              this.clubName = val;
            });
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);

        // 社团分类
        Column() {
          this.FieldLabel('社团分类', false);
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.categories, (cat: string) => {
              Text(cat)
                .fontSize(13)
                .fontColor(this.category === cat ? '#FFFFFF' : this.getTextSecondary())
                .backgroundColor(this.category === cat ? ColorConstants.PRIMARY : this.getBgSecondary())
                .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                .borderRadius(16)
                .margin({ right: 8, bottom: 8 })
                .onClick(() => {
                  this.category = this.category === cat ? '' : cat;
                });
            }, (cat: string) => cat)
          }
          .width('100%');
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);

        // 社团简介
        Column() {
          this.FieldLabel('社团简介', false);
          TextArea({ placeholder: '介绍一下社团的定位与活动内容', text: this.description })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .backgroundColor(this.getBgSecondary())
            .borderRadius(8)
            .height(96)
            .onChange((val: string) => {
              this.description = val;
            });
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);

        // 指导教师
        this.TeacherPicker();

        // 申请理由
        Column() {
          this.FieldLabel('申请理由', false);
          TextArea({ placeholder: '说明成立该社团的目的与规划', text: this.reason })
            .fontSize(14)
            .placeholderColor(this.getTextTertiary())
            .backgroundColor(this.getBgSecondary())
            .borderRadius(8)
            .height(80)
            .onChange((val: string) => {
              this.reason = val;
            });
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start);

        Text('提交后由管理员审核，审核通过后社团正式成立，你将成为社长。')
          .fontSize(12)
          .fontColor(this.getTextTertiary())
          .width('100%');
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 24 });
    }
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Off)
    .layoutWeight(1)
    .align(Alignment.Top);
  }

  // MARK: - 底部提交按钮
  @Builder
  BottomBar() {
    Row() {
      Text(this.submitting ? '提交中...' : '提交审核')
        .fontSize(15)
        .fontWeight(FontWeight.Medium)
        .fontColor('#FFFFFF');
    }
    .width('100%')
    .height(46)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.canSubmit() ? ColorConstants.PRIMARY : ColorConstants.TEXT_TERTIARY)
    .borderRadius(23)
    .onClick(() => this.onSubmit());
  }

  build() {
    Column() {
      this.NavBar();
      this.FormContent();

      Column() {
        this.BottomBar();
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 24 })
      .backgroundColor(this.getBgCard());
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.getBgPage());
  }
}
