import { DefaultMediaModel } from "./DefaultMediaModel"
import vibrator from "@ohos.vibrator"
import { BusinessError } from '@kit.BasicServicesKit';
@ComponentV2
export struct DefaultLivePhotoItem {
  @Param @Require resource: DefaultMediaModel
  @Param index: number = 0
  @Param onLongPressListener: (item: DefaultMediaModel, index: number) => void = () => {}
  @Param onPageChangedListener: (item: DefaultMediaModel, index: number) => void = () => {}
  private videoController = new VideoController()
  @Local showVideo: boolean = false;

  build() {
    Column() {
      Stack({ alignContent: Alignment.Center }) {
        if (this.showVideo) {
          Video({
            controller: this.videoController,
            src: this.resource.videoSrc,
          })
            .enabled(false)
            .muted(false)
            .controls(false)
            .autoPlay(true)
            .loop(false)
            .id("video")
            .width("100%")
            .height('100%')
            .objectFit(ImageFit.Contain)
            .onFinish(() => {
              this.showVideo = false
            })
        } else {
          Image(this.resource?.sourceSrc)
            .objectFit(ImageFit.Cover)
            .width("100%")
        }

        Row() {
          Image($r("app.media.live")).height(20).width(20)
          Text('LIVE').fontSize(15).fontColor('white')
        }
        .padding(8)
        .shadow(20)
        .borderRadius(100)
        .backgroundColor('rgba(0, 0, 0, 0.2)')
        .position({ left: 20, bottom: 50 })
        .zIndex(1)
        .onClick(() => {
          this.showVideo = true;
          try {
            vibrator.startVibration({
              type: 'preset',
              effectId: 'haptic.notice.success',
              count: 1,
            }, {
              usage: 'notification' // 根据实际选择类型归属不同的开关管控
            }, (error: BusinessError) => {
              if (error) {
                console.error(`Failed to start vibration. Code: ${error.code}, message: ${error.message}`);
                return;
              }
              console.info('Succeed in starting vibration');

            });
          } catch (err) {
            let e: BusinessError = err as BusinessError;
            console.error(`An unexpected error occurred. Code: ${e.code}, message: ${e.message}`);
          }
        })
      }.height('100%').height('100%')
    }
    .justifyContent(FlexAlign.Center)
    .width("100%")
    .clip(true)
    .gesture(
      LongPressGesture({ duration: 300 })
        .onAction((_event) => {
          this.onLongPressListener?.(this.resource, this.index)
        })
    )
  }
}