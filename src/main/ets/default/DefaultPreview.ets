import { MediaPreviewComponent } from "../components/MediaPreviewComponent";
import { QuickPreviewOptions } from "../models/QuickPreviewOptions";
import { DefaultImageItem } from "./DefaultImageItem";
import { DefaultLivePhotoItem } from "./DefaultLivePhotoItem";
import { DefaultMediaModel, DefaultMediaType } from "./DefaultMediaModel";
import { DefaultVideoItem } from "./DefaultViedeoItem";

@ComponentV2
export struct DefaultPreview {
  @Require @Param option: QuickPreviewOptions<DefaultMediaModel>

  build() {
    MediaPreviewComponent({
      options: this.option,
      contentBuilder: this.option.contentBuilder ? this.option.contentBuilder :
        (item: DefaultMediaModel, index: number) => {
          if (item.type == DefaultMediaType.IMAGE) {
            this.imageBuilder(item, index)
          } else if (item.type == DefaultMediaType.VIDEO) {
            this.videoBuilder(item, index)
          } else if (item.type == DefaultMediaType.LIVE_PHOTO) {
            this.livePhotoBuilder(item, index)
          }
        },
      // thumbBuilder: this.option.thumbBuilder,
      toolBuilder: this.option.toolBuilder,
    })
      .width('100%')
      .height('100%')
  }

  @Builder
  imageBuilder(item: DefaultMediaModel, index: number) {
    DefaultImageItem({
      resource: item,
      index: index,
      onLongPressListener: this.option.onLongPressListener,
    })
  }

  @Builder
  videoBuilder(item: DefaultMediaModel, index: number) {
    DefaultVideoItem({
      resource: item,
      index: index,
      onLongPressListener: this.option.onLongPressListener,
    })
  }

  @Builder
  livePhotoBuilder(item: DefaultMediaModel, index: number) {
    DefaultLivePhotoItem({
      resource: item,
      index: index,
      onLongPressListener: this.option.onLongPressListener,
    })
  }
}

@Builder
export function DefaultPreviewBuilder(option: QuickPreviewOptions<ESObject>) {
  DefaultPreview({
    option: option,
  })
}