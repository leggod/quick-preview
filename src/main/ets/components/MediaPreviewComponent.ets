import { QuickPreviewOptions } from '../models/QuickPreviewOptions'
import { JSON } from '@kit.ArkTS'
import { MediaContainer } from './MediaContainer'
import ComponentUtils from '@ohos.arkui.UIContext';
import type componentUtils from '@ohos.arkui.componentUtils';
import { display } from '@kit.ArkUI';
import { PromptActionTool } from '../utils/PromptActionTool';

class PreviewDataSource implements IDataSource {
  private listeners: DataChangeListener[] = [];

  // 该方法为框架侧调用，为LazyForEach组件向其数据源处添加listener监听
  registerDataChangeListener(listener: DataChangeListener): void {
    if (this.listeners.indexOf(listener) < 0) {
      console.info('add listener');
      this.listeners.push(listener);
    }
  }

  // 该方法为框架侧调用，为对应的LazyForEach组件在数据源处去除listener监听
  unregisterDataChangeListener(listener: DataChangeListener): void {
    const pos = this.listeners.indexOf(listener);
    if (pos >= 0) {
      console.info('remove listener');
      this.listeners.splice(pos, 1);
    }
  }

  // 通知LazyForEach组件需要重载所有子组件
  notifyDataReload(): void {
    this.listeners.forEach(listener => {
      listener.onDataReloaded();
    });
  }

  // 通知LazyForEach组件需要在index对应索引处添加子组件
  notifyDataAdd(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataAdd(index);
      // 写法2：listener.onDatasetChange([{type: DataOperationType.ADD, index: index}]);
    });
  }

  // 通知LazyForEach组件在index对应索引处数据有变化，需要重建该子组件
  notifyDataChange(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataChange(index);
      // 写法2：listener.onDatasetChange([{type: DataOperationType.CHANGE, index: index}]);
    });
  }

  // 通知LazyForEach组件需要在index对应索引处删除该子组件
  notifyDataDelete(index: number): void {
    this.listeners.forEach(listener => {
      listener.onDataDelete(index);
      // 写法2：listener.onDatasetChange([{type: DataOperationType.DELETE, index: index}]);
    });
  }

  // 通知LazyForEach组件将from索引和to索引处的子组件进行交换
  notifyDataMove(from: number, to: number): void {
    this.listeners.forEach(listener => {
      listener.onDataMove(from, to);
      // 写法2：listener.onDatasetChange(
      //         [{type: DataOperationType.EXCHANGE, index: {start: from, end: to}}]);
    });
  }

  notifyDatasetChange(operations: DataOperation[]): void {
    this.listeners.forEach(listener => {
      listener.onDatasetChange(operations);
    });
  }

  private dataList: ESObject[] = []

  // 必须实现的方法
  totalCount(): number {
    return this.dataList.length
  }

  public getData(index: number): string {
    return this.dataList[index];
  }

  close(): void {
    this.dataList = []
  }

  public pushData(data: ESObject[]): void {
    this.dataList.push(...data);
    this.notifyDataAdd(this.dataList.length - 1);
  }
}

@ComponentV2
export struct MediaPreviewComponent {
  @Require @Param options: QuickPreviewOptions<ESObject>
  @Require @BuilderParam contentBuilder: (item: ESObject, index: number) => void
  @BuilderParam thumbBuilder: (item: ESObject, index: number) => void
  @BuilderParam toolBuilder: () => void
  @Local private currentPage: number = 0
  @Local private alpha: number = 0
  @Local private currentOffsetX: number = 0
  @Local private currentOffsetY: number = 0
  @Local private preOffsetX: number = 0
  @Local private preOffsetY: number = 0
  private dismissOffsetY: number = 150
  @Local private scaleRadio: number = 1
  private firstLoad: boolean = false
  @Local private animating: boolean = false
  private previewComponentInfo?: componentUtils.ComponentInfo
  @Local private thumbWidth?: Length = 0
  @Local private thumbHeight?: Length = 0
  @Local private thumbX?: Length = 0
  @Local private thumbY?: Length = 0
  private componentUtils: ComponentUtils.ComponentUtils = this.getUIContext().getComponentUtils()
  private isScrolling: boolean = false
  private timeOutTag: number = 0
  private dataSource: PreviewDataSource = new PreviewDataSource() // 新增数据源实例

  aboutToAppear() {
    this.currentPage = this.options.initIndex
    this.options.onPageChangedListener(this.options.dataList[this.currentPage], this.currentPage)
    this.dataSource.pushData(this.options.dataList)
  }

  @Monitor("valueChanged")
  valueChanged() {
    if (this.options.needDismiss) {
      this.closeAnimation(this.options.dismissAnimation)
    }
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(this.options.backgroundColor)
        .opacity(this.alpha)
      // 动画还没完成的效果
      // 先隐藏了，不需要动画，后面可以缩略图，配合一镜到底，做一些个性化
      /*  Swiper() {
          LazyForEach(this.dataSource, (item: ESObject, index: number) => {
            if (this.thumbBuilder != undefined) {
              this.thumbBuilder(item, index)
            } else {
              this.contentBuilder(item, index)
            }
          }, (item: ESObject, index: number) => JSON.stringify(item) + index)
        }
        .index(this.currentPage)
        .margin({
          left: this.thumbX,
          top: this.thumbY,
        })
        .width(this.thumbWidth)
        .height(this.thumbHeight)
        .indicator(false)
        .loop(false)
        .cachedCount(0)
        .visibility(this.animating ? Visibility.Visible : Visibility.Hidden)*/

      Swiper() {
        LazyForEach(this.dataSource, (item: ESObject, index: number) => {
          Column() {
            MediaContainer({
              options: this.options,
              contentBuilder: () => this.contentBuilder(item, index),
              zoomEnable: this.options.onZoomEnable(item, index),
              onTap: () => {
                if (!this.isScrolling && this.options.dismissOnTap) {
                  this.closeAnimation()
                }
              }
            })
              .id(`preview+${this.options.idBuilder(item, index)}`)
              .offset({
                x: this.currentOffsetX,
                y: this.currentOffsetY,
              })
              .scale({ x: this.scaleRadio, y: this.scaleRadio })
              .visibility(!this.animating && this.firstLoad ? Visibility.Visible : Visibility.Hidden)
              .onAreaChange((_oldValue, newValue) => {
                if (newValue.height > 0) {
                  this.getPreviewUIInfo(index)
                  if (!this.firstLoad) {
                    this.firstLoad = true
                    this.startAnimation()
                  }
                }
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }, (item: ESObject, index: number) => JSON.stringify(item) + index)
      }
      .indicator(this.options.indicator)
      .index(this.currentPage)
      .width("100%")
      .height("100%")
      .loop(false)
      .clip(true)
      .onAnimationStart(() => {
        this.isScrolling = true
      })
      .onAnimationEnd(() => {
        clearTimeout(this.timeOutTag)
        this.timeOutTag = setTimeout(() => {
          this.isScrolling = false
        }, 50)
      })
      .onChange((index) => {
        this.currentPage = index
        this.options.onPageChangedListener(this.options.dataList[index], index)
      })

      Row() {
        Text(`${this.currentPage + 1}/${this.options.dataList.length}`)
          .fontColor(Color.White)
          .fontSize('14sp')
          .visibility(this.options.showPageText && this.options.dataList.length > 1 ? Visibility.Visible :
            Visibility.None)
          .textShadow({
            radius: 4,
            color: "#5C000000",
            offsetX: 0,
            offsetY: 1
          })
          .margin({ top: '40vp' })

      }
      .justifyContent(FlexAlign.Center)
      .alignItems(VerticalAlign.Bottom)
      .width('100%')
      .hitTestBehavior(HitTestMode.Transparent)

      if (this.toolBuilder != null) {
        Column() {
          this.toolBuilder()
        }
        .hitTestBehavior(HitTestMode.Transparent)
        .opacity(this.alpha)
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .onClick(() => {
      if (!this.isScrolling && this.options.dismissOnTap) {
        this.closeAnimation()
      }
    })
    .gesture(
      PanGesture({ fingers: 1 })
        .onActionStart(_event => {
          this.preOffsetX = this.currentOffsetX
          this.preOffsetY = this.currentOffsetY
        })
        .onActionUpdate(event => {
          this.currentOffsetX = this.preOffsetX + event.offsetX
          this.currentOffsetY = this.preOffsetY + event.offsetY
          let progress: number = 0
          if (Math.abs(this.currentOffsetY) >= this.dismissOffsetY) {
            progress = 1
          } else {
            progress = Math.abs(this.currentOffsetY) / this.dismissOffsetY
          }
          this.alpha = 1 - progress
          this.scaleRadio = 1 - 0.2 * (1 - this.alpha)
        })
        .onActionEnd(_event => {
          if (Math.abs(this.currentOffsetY) <= this.dismissOffsetY || !this.options.dismissOnDrag) {
            animateTo({
              duration: this.options.duration,
              curve: Curve.Linear,
              iterations: 1,
            }, () => {
              this.currentOffsetX = 0
              this.currentOffsetY = 0
              this.scaleRadio = 1
              this.alpha = 1
            })
          } else if (Math.abs(this.currentOffsetY) > this.dismissOffsetY) {
            this.closeAnimation()
          }
        })
    )
    .onGestureJudgeBegin((gestureInfo, _event) => {
      if (gestureInfo.type == GestureControl.GestureType.PAN_GESTURE) {
        if (this.isScrolling) {
          return GestureJudgeResult.REJECT
        }
      }
      return GestureJudgeResult.CONTINUE
    })
  }

  getPreviewUIInfo(index: number) {
    let result =
      this.componentUtils.getRectangleById(`preview+${this.options.idBuilder(this.options.dataList[index],
        index)}`)
    this.previewComponentInfo = result
  }

  getInitUIInfo() {
    let id = this.options.idBuilder(this.options.dataList[this.currentPage], this.currentPage)
    let result = this.componentUtils.getRectangleById(id)
    if (result.size.width > 0 && result.size.height > 0) {
      this.thumbX = px2vp(result.screenOffset?.x)
      this.thumbY = px2vp(result.screenOffset?.y)
      this.thumbWidth = px2vp(result.size?.width)
      this.thumbHeight = px2vp(result.size?.height)
    } else {
      this.thumbX = px2vp(display.getDefaultDisplaySync().width) / 2 - 10
      this.thumbY = px2vp(display.getDefaultDisplaySync().height) / 2 - 10
      this.thumbWidth = 10
      this.thumbHeight = 10
    }
  }

  startAnimation() {
    // @issue https://gitee.com/lyb5834/media-preview/issues/IB6B0R
    if (this.animating) {
      return
    }
    this.getInitUIInfo()
    this.animating = true
    animateTo({
      duration: this.options.duration, onFinish: () => {
        this.animating = false
      }
    }, () => {
      this.alpha = 1
      this.thumbX = px2vp(this.previewComponentInfo?.screenOffset?.x)
      this.thumbY = px2vp(this.previewComponentInfo?.screenOffset?.y)
      this.thumbWidth = px2vp(this.previewComponentInfo?.size?.width)
      this.thumbHeight = px2vp(this.previewComponentInfo?.size?.height)
    })
  }

  closeAnimation(animated: boolean = true) {
    // @issue https://gitee.com/lyb5834/media-preview/issues/IB6B0R
    if (this.animating) {
      return
    }
    this.getPreviewUIInfo(this.currentPage)
    this.animating = true
    this.thumbX = px2vp(this.previewComponentInfo?.screenOffset?.x) + this.currentOffsetX
    this.thumbY = px2vp(this.previewComponentInfo?.screenOffset?.y) + this.currentOffsetY
    this.thumbWidth = px2vp(this.previewComponentInfo?.size?.width) * this.scaleRadio
    this.thumbHeight = px2vp(this.previewComponentInfo?.size?.height) * this.scaleRadio
    animateTo({
      duration: animated ? this.options.duration : 0, onFinish: () => {
        this.animating = false
        this.options.onBackListener()
        PromptActionTool.closeCustomDialog(this.getUIContext(), this.options.dialogId)
      }
    }, () => {
      this.getInitUIInfo()
      this.alpha = 0
    })
  }
}