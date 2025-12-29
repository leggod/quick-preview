# MediaPreview

#### 介绍

- 简单易用，支持图片、视频、动图（或者自定义其他)
- 完全自定义
- 支持按需加载，再也不用一瞬间打开几张图啦
- 基于 V2 版本开发

#### 安装教程

执行安装命令
`ohpm install @xcx/quick-preview`
#### >=1.0.1效果预览
![preview](src/main/resources/base/media/preview2.gif)
#### 1.0.0效果预览
![preview](src/main/resources/base/media/preview.gif)


#### 使用说明
简单使用
```
import { DefaultMediaModel, DefaultMediaType, QuickPreview, QuickPreviewOptions } from '@xcx/quick-preview'
@ComponentV2
struct Test2 {
  @Local resources: DefaultMediaModel[] = [
    new DefaultMediaModel({
      src: 'http资源'
    }),
    new DefaultMediaModel({
      src: 'http资源',
    }),
    new DefaultMediaModel({
      src: 'http资源',
      type: DefaultMediaType.VIDEO
    }),
    new DefaultMediaModel({
      src: 'http资源',
      video: 'http资源',
      type: DefaultMediaType.LIVE_PHOTO
    })
  ]
  @Local options: QuickPreviewOptions<DefaultMediaModel> = new QuickPreviewOptions()

  build() {
    Button("图片预览")
      .onClick(() => {
        this.options
          .setInitIndex(0)
          .setMedias(this.resources)
        QuickPreview.open(this.getUIContext(), this.options)
      })
  }
}
```


#### 自定义

* 完全自定义

重新这些，
包括你要预览的类型，包括预览类型（图片、动图、视频），比如

```c
import {
  MediaModel,
  MediaPreviewComponent,
  QuickPreviewOptions,
  PreviewCloseParam,
  PromptActionTool
} from "@xcx/quick-preview"
//下面3个完全自定义
import { DefaultImageItem } from "./DefaultImageItem";
import { DefaultLivePhotoItem } from "./DefaultLivePhotoItem";
import { DefaultVideoItem } from "./DefaultViedeoItem";
//这个非必须，不自定义，就在最上面的 import 引入
import { DefaultMediaModel, DefaultMediaType } from "./DefaultMediaModel";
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
```

#### 开源协议

[Apache-2.0](LICENSE)
