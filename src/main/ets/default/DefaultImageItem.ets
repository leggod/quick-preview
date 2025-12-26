import { DefaultMediaModel } from './DefaultMediaModel'

@ComponentV2
export struct DefaultImageItem {
  @Param resource: DefaultMediaModel = new DefaultMediaModel()
  @Param index: number = 0
  @Param onLongPressListener: (item: DefaultMediaModel, index: number) => void = () => {}
  // -1 失败，0 加载中，1加载成功
  @Local private loadingStatus: number = 0

  build() {
    Column() {
      Stack() {
        Image($r('app.media.error')).height(60).width(60).visibility(this.loadingStatus == -1 ? Visibility.Visible : Visibility.None)
        LoadingProgress()
          .color(Color.White)
          .width(60)
          .height(60)
          .layoutWeight(1)
          .visibility(this.loadingStatus == 0 ? Visibility.Visible : Visibility.None)
        Image(this.resource?.sourceSrc)
          .objectFit(ImageFit.Cover)
          .visibility(this.loadingStatus == 1 ? Visibility.Visible : Visibility.Hidden)
          .onComplete(() => {
            this.loadingStatus = 1
          })
          .onError(event => {
            this.loadingStatus = -1;
          })
          .width("100%")
      }
    }
    .justifyContent(FlexAlign.Center)
    .width("100%")
    .clip(true)
    .gesture(
      LongPressGesture({ repeat: false, duration: 400 })
        .onAction((_event) => {
          this.onLongPressListener?.(this.resource, this.index)
        })
    )
  }
}