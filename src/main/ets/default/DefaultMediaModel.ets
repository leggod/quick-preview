import { MediaModel } from "../models/MediaModel";


export enum DefaultMediaType {
  IMAGE,
  VIDEO,
  LIVE_PHOTO
}

export class DefaultMediaModel extends MediaModel {
  /**
   * 类型
   */
  type: DefaultMediaType = DefaultMediaType.IMAGE
  /**
   * 图片或视频
   */
  sourceSrc?: ResourceStr
  /**
   * 仅livePhoto的视频
   */
  videoSrc?: ResourceStr
  /**
   * 占位图
   */
  placeholder: string | Resource | PixelMap

  constructor(
    params?: DefaultMediaModelParams
  ) {
    super();
    this.sourceSrc = params?.src ?? ''
    this.type = params?.type ?? DefaultMediaType.IMAGE
    this.placeholder = params?.placeholder ?? $r('app.media.placeholder')
    this.videoSrc = params?.video
  }
}

export interface DefaultMediaModelParams {
  src?: ResourceStr,
  video?: ResourceStr,
  type?: DefaultMediaType
  placeholder?: string | Resource | PixelMap
}