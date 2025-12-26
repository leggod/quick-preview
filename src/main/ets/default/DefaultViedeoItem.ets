import { DefaultMediaModel } from './DefaultMediaModel'
import { promptAction } from '@kit.ArkUI'
import { BusinessError } from '@kit.BasicServicesKit';

@ComponentV2
export struct DefaultVideoItem {
  @Param @Require resource: DefaultMediaModel
  @Param @Require index: number
  @Param onLongPressListener: (item: DefaultMediaModel, index: number) => void = () => {
  }

  build() {
    Column() {
      VideoPlayer({
        src: this.resource.sourceSrc,
        placeholder: this.resource.placeholder
      })
        .width("100%")
        .height('100%')
    }
    .justifyContent(FlexAlign.Center)
    .width("100%")
    .height("100%")
    .gesture(
      LongPressGesture({ duration: 300 })
        .onAction((_event) => {
          this.onLongPressListener?.(this.resource, this.index)
        })
    )
  }
}

enum PlayerState {
  STATE_NOT_PLAY = "not_play",
  STATE_PLAYING = "playing",
  STATE_PAUSED = "paused",
  STATE_COMPLETED = "completed",
  STATE_ERROR = "error"
}

@ComponentV2
export struct VideoPlayer {
  controller: VideoController = new VideoController()
  @Param @Require src: string | Resource
  @Param previewUri: string | PixelMap | Resource = ''
  @Param placeholder?: string | Resource | PixelMap = ""
  @Local isPlaying: boolean = false
  @Local playerState: PlayerState = PlayerState.STATE_NOT_PLAY
  @Local totalTime: number = 0
  @Local currentTime: number = 0

  aboutToDisappear(): void {
    this.controller.stop()
  }

  build() {
    Column() {
      Stack({ alignContent: Alignment.Bottom }) {
        this.setupVideo()
        this.placeImageUI()
        this.bottomViewUI()
      }
      .width("100%")
      .height("100%")
    }
    .onClick(() => this.playAction())
    .onVisibleAreaChange([0.0, 1.0], (isVisible, currentRatio) => {
      if (currentRatio == 0) {
        if (this.isPlaying) {
          this.controller.pause()
        }
      } else {
        if (!this.isPlaying) {
          this.controller.start()
        }
      }
    })
  }

  @Builder
  setupVideo() {
    Video({ src: this.src, controller: this.controller })
      .width("100%")
      .height('100%')
      .onPrepared((time) => {
        this.totalTime = time.duration
      })
      .onStart(() => {
        this.isPlaying = true
        this.playerState = PlayerState.STATE_PLAYING
      })
      .onPause(() => {
        this.isPlaying = false //暂停
        this.playerState = PlayerState.STATE_PAUSED
      })
      .onFinish(() => {
        this.isPlaying = false //播放完成
        this.playerState = PlayerState.STATE_COMPLETED
      })
      .onError(() => {
        this.isPlaying = false //播放出错
        this.playerState = PlayerState.STATE_ERROR
        try {
          promptAction.showToast({
            message: '视频加载失败',
            duration: 2000
          });
        } catch (error) {
          let message = (error as BusinessError).message
          let code = (error as BusinessError).code
          console.error(`showToast args error code is ${code}, message is ${message}`);
        }
        ;
      })
      .onUpdate((time) => {
        this.currentTime = time.time
      })
      .objectFit(ImageFit.Contain)// 自适应视频的最佳状态，不要拉伸视频
      .controls(false)
      .autoPlay(false)//#issue IBC1NZ https://gitee.com/lyb5834/media-preview/issues/IBC1NZ 视频不设置自动播放
      .loop(true)
  }

  @Builder
  placeImageUI() {
    Image(this.previewUri)
      .width("100%")
      .height("100%")
      .alt(this.placeholder)
      .objectFit(ImageFit.Contain)
      .visibility((this.playerState === PlayerState.STATE_PLAYING
        || this.playerState === PlayerState.STATE_PAUSED
        || this.playerState === PlayerState.STATE_COMPLETED
        || this.playerState === PlayerState.STATE_ERROR) ? Visibility.Hidden : Visibility.Visible)
  }

  @Builder
  bottomViewUI() {
    Row({ space: 8 }) {
      Image(this.isPlaying ? $r('app.media.iv_pause') : $r('app.media.iv_play'))
        .width(25)
        .height(25)
        .objectFit(ImageFit.Fill)
      Text(this.getTextTime(this.currentTime)).fontColor(Color.White).fontSize(16)
      Slider({
        value: this.currentTime,
        min: 0,
        max: this.totalTime,
        step: 1,
        style: SliderStyle.OutSet
      })
        .layoutWeight(1)
        .blockColor(Color.White)
        .trackColor(Color.Gray)
        .selectedColor(Color.White)
        .showSteps(false)
        .showTips(false)
        .trackThickness(4)
        .onChange((num, mode) => {
          let n = Math.floor(num)
          this.currentTime = n
          this.controller?.setCurrentTime(num)
          if (mode == SliderChangeMode.End) {
            this.controller?.start()
          } else {
            this.controller?.pause()
          }
        })
      Text(this.getTextTime(this.totalTime)).fontColor(Color.White).fontSize(16)
    }
    .padding({
      left: 16,
      right: 16,
      bottom: 40,
    })
    .width('100%')
    .height(60)
    .linearGradient({
      direction: GradientDirection.Top,
      colors: [["#99000000", 0.0], ["#00000000", 1.0]]
    })
  }

  private playAction() {
    if (this.isPlaying) {
      this.controller?.pause()
    } else {
      this.controller?.start()
      this.playerState = PlayerState.STATE_NOT_PLAY
    }
    this.isPlaying = !this.isPlaying
  }

  private getTextTime(num: number) {
    let str: string = ''
    if (num < 60) {
      return `00:${num < 10 ? `0${num}` : num}`
    }
    if (num < 60 * 60) {
      let m = Number.parseInt(`${num / 60}`)
      let s = num % 60
      return `${m < 10 ? `0${m}` : m}:${s < 10 ? `0${s}` : s}`
    }
    return str
  }
}