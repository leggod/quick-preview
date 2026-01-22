import { MediaModel } from "../models/MediaModel";


export enum DefaultMediaType {
  IMAGE,
  VIDEO,
  LIVE_PHOTO
}

export class DefaultMediaModel extends MediaModel {
  /**
   * 类型
   * 默认：图片
   */
  type: DefaultMediaType = DefaultMediaType.IMAGE
  /**
   * 图片或视频资源链接
   */
  sourceSrc?: ResourceStr
  /**
   * 仅livePhoto的视频
   */
  videoSrc?: ResourceStr

  constructor(
    params?: DefaultMediaModelParams
  ) {
    super();
    this.sourceSrc = params?.src ?? ''
    this.type = params?.type ?? DefaultMediaType.IMAGE
    this.videoSrc = params?.video
  }
}

export interface DefaultMediaModelParams {
  src?: ResourceStr,
  video?: ResourceStr,
  type?: DefaultMediaType
}