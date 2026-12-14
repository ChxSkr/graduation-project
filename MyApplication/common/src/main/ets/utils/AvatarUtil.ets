import photoAccessHelper from '@ohos.file.photoAccessHelper';
import { ApiConfig } from '../network/ApiConfig';
import { PreferencesUtil } from '../database/PreferencesUtil';
import { PrefKeys } from '../constants/AppConstants';
import { Logger } from './Logger';

/**
 * 头像工具类
 *
 * 统一收口三件事，避免各页面各写一套：
 * 1. 拉起系统相册选图（picker 授权模式，无需申请读媒体权限）；
 * 2. 把后端返回的相对地址（/uploads/avatar/xxx.jpg）转成可访问的完整 URL；
 * 3. 头像状态在 AppStorage（页面实时刷新）与 Preferences（冷启动恢复）之间保持一致。
 *
 * 后端不再返回完整域名而是相对地址，因此更换服务器 IP 后历史头像依然可用。
 */
export class AvatarUtil {
  /** AppStorage / @StorageLink 使用的键名 */
  static readonly AVATAR_KEY: string = 'userAvatar';

  /**
   * 拉起系统相册选择一张图片
   *
   * @returns 选中图片的 uri；用户取消或选择失败时返回空串
   */
  static async pickImage(): Promise<string> {
    try {
      const options = new photoAccessHelper.PhotoSelectOptions();
      options.MIMEType = photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE;
      options.maxSelectNumber = 1;
      const picker = new photoAccessHelper.PhotoViewPicker();
      const result = await picker.select(options);
      const uris: string[] = result.photoUris;
      if (uris && uris.length > 0) {
        return uris[0];
      }
      return '';
    } catch (e) {
      // 用户主动取消也会走异常分支，属正常流程，不弹错误提示
      Logger.info('AvatarUtil: 未选择图片（用户取消或选择器不可用）');
      return '';
    }
  }

  /** 是否已有可展示的头像 */
  static hasAvatar(avatar: string): boolean {
    return !!avatar && avatar.length > 0;
  }

  /**
   * 解除 uri 限制的判断：本地临时图片（相册 uri / 沙箱路径）可直接给 Image 使用
   * 只有后端相对地址才需要拼接服务器前缀
   */
  static isLocalUri(avatar: string): boolean {
    return avatar.startsWith('file://') || avatar.startsWith('/data/')
      || avatar.startsWith('datashare://') || avatar.startsWith('http://')
      || avatar.startsWith('https://');
  }

  /**
   * 相对地址转完整可访问 URL；本地 uri 与绝对地址原样返回
   */
  static resolveUrl(avatar: string): string {
    if (!avatar || avatar.length === 0) {
      return '';
    }
    if (AvatarUtil.isLocalUri(avatar)) {
      return avatar;
    }
    return ApiConfig.buildFileUrl(avatar);
  }

  /** 统一写入内存状态与本地缓存（上传成功后调用） */
  static apply(avatar: string): void {
    const value = avatar ? avatar : '';
    AppStorage.setOrCreate(AvatarUtil.AVATAR_KEY, value);
    if (value.length > 0) {
      PreferencesUtil.putString(PrefKeys.USER_AVATAR, value);
    } else {
      PreferencesUtil.remove(PrefKeys.USER_AVATAR);
    }
  }

  /** 清除头像状态（退出登录时调用） */
  static clear(): void {
    AppStorage.setOrCreate(AvatarUtil.AVATAR_KEY, '');
    PreferencesUtil.remove(PrefKeys.USER_AVATAR);
  }
}
