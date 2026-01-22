import { PromptActionBaseBean, PromptActionTool } from '../../../../Index'
import { MediaModel } from './MediaModel'

export class QuickPreviewOptions<T extends MediaModel> extends PromptActionBaseBean {
  /**
   * 数据源
   */
  dataList: T[] = []
  /**
   * 初始化index
   */
  initIndex: number = 0
  /**
   * 最小缩放比例
   */
  minScale: number = 0.5
  /**
   * 最大缩放比例
   */
  maxScale: number = 3
  /**
   * 额外缩放比例，在最大最小的基础上缩放，提升用户体验
   */
  extraScale: number = 0.5
  /**
   * 指示器
   */
  indicator: DotIndicator | DigitIndicator | boolean = false
  /**
   * 背景色 默认 #000000
   */
  backgroundColor: ResourceColor = '#000000'
  /**
   * 动画时长
   */
  duration: number = 300
  /**
   * 是否显示分页文字
   */
  showPageText: boolean = true
  /**
   * 是否单击关闭preview 默认 true
   */
  dismissOnTap: boolean = true
  /**
   * 是否拖动关闭preview 默认 true
   */
  dismissOnDrag: boolean = true
  /**
   * 是否支持系统返回关闭 默认 true
   */
  dismissOnSystemBack:boolean= true
  /**
   * 设置item的id 默认是 model + index
   */
  idBuilder: (item: T, index: number) => string = (item, index) => JSON.stringify(item) + index
  /**
   * 可设置thumb, 必须传@Builder，优化一镜到底效果
   */
  thumbBuilder?: (item: T, index: number) => void
  /**
   * 预览页，自定义的时候可传
   */
  contentBuilder?: (item: T, index: number) => void
  /**
   * 工具页
   */
  toolBuilder?: () => void
  /**
   * 是否支持缩放，默认是true
   */
  onZoomEnable: (item: T, index: number) => boolean = () => true
  /**
   * 长按事件回调
   */
  onLongPressListener: (item: T, index: number) => void = () => {
  }
  /**
   * 返回回调
   */
  onBackListener: () => void = () => {
  }
  /**
   * page 切换回调
   */
  onPageChangedListener: (item: T, index: number) => void = () => {
  }

  constructor(medias: T[] = [], initIndex: number = 0) {
    super()
    this.dataList = [...medias];
    this.initIndex = initIndex
  }

  //=================================== Builders ===================================//
  /**
   * 设置数据list
   */
  setMedias(medias: T[]): QuickPreviewOptions<T> {
    this.dataList = [...medias];
    return this
  }

  /**
   * 增加一条数据
   */
  addMedia(media: T): QuickPreviewOptions<T> {
    this.dataList.push(media)
    PromptActionTool.updateCustomDialog(this)
    return this
  }

  /**
   * 指定位置增加数据
   */
  spliceMedias(index: number, medias: T[]): QuickPreviewOptions<T> {
    this.dataList.splice(index, 0, ...medias)
    PromptActionTool.updateCustomDialog(this)
    return this
  }

  /**
   * 删除一条数据
   */
  deleteMedia(index: number): QuickPreviewOptions<T> {
    this.dataList.splice(index, 1)
    PromptActionTool.updateCustomDialog(this)
    return this
  }

  /**
   * 设置初始化index
   */
  setInitIndex(initIndex: number): QuickPreviewOptions<T> {
    this.initIndex = initIndex
    return this
  }

  /**
   * 设置最小缩放比例
   */
  setMinScale(minScale: number): QuickPreviewOptions<T> {
    this.minScale = minScale
    return this
  }

  /**
   * 设置最大缩放比例
   */
  setMaxScale(maxScale: number): QuickPreviewOptions<T> {
    this.maxScale = maxScale
    return this
  }

  /**
   * 设置额外缩放比例
   */
  setExtraScale(extraScale: number): QuickPreviewOptions<T> {
    this.extraScale = extraScale
    return this
  }

  /**
   * 设置指示器
   */
  setIndicator(indicator: DotIndicator | DigitIndicator | boolean): QuickPreviewOptions<T> {
    this.indicator = indicator
    return this
  }

  /**
   * 设置背景色
   */
  setBackgroundColor(backgroundColor: ResourceColor): QuickPreviewOptions<T> {
    this.backgroundColor = backgroundColor
    return this
  }

  /**
   * 设置回调
   */
  setBackListener(onBackListener: () => void): QuickPreviewOptions<T> {
    this.onBackListener = onBackListener
    return this
  }

  /**
   * 设置id
   */
  setIdBuilder(idBuilder: (item: T, index: number) => string): QuickPreviewOptions<T> {
    this.idBuilder = idBuilder
    return this
  }

  /**
   * 设置是否可以缩放
   */
  setZoomEnable(zoomBuilder: (item: T, index: number) => boolean): QuickPreviewOptions<T> {
    this.onZoomEnable = zoomBuilder
    return this
  }

  /**
   * 设置thumb,优化一镜到底效果
   */
  setThumbBuilder(thumbBuilder: (item: T, index: number) => void): QuickPreviewOptions<T> {
    this.thumbBuilder = thumbBuilder
    return this
  }

  /**
   * 设置content，自定义预览组件
   */
  setContentBuilder(contentBuilder: (item: T, index: number) => void): QuickPreviewOptions<T> {
    this.contentBuilder = contentBuilder
    return this
  }

  /**
   * 可设置工具栏
   */
  setToolBuilder(toolBuilder: () => void): QuickPreviewOptions<T> {
    this.toolBuilder = toolBuilder
    return this
  }

  /**
   * 监听page切换
   */
  setPageChangedListener(onPageChangedListener: (item: T, index: number) => void): QuickPreviewOptions<T> {
    this.onPageChangedListener = onPageChangedListener
    return this
  }

  /**
   * 长按事件监听,自定义时失效
   */
  setLongPressListener(onLongPressListener: (item: T, index: number) => void): QuickPreviewOptions<T> {
    this.onLongPressListener = onLongPressListener
    return this
  }

  /**
   * 设置动画时长
   */
  setDuration(duration: number): QuickPreviewOptions<T> {
    this.duration = duration
    return this
  }

  /**
   * 设置是否显示分页文字
   */
  setShowPageText(showPageText: boolean): QuickPreviewOptions<T> {
    this.showPageText = showPageText
    return this
  }

  /**
   * 设置是否单击关闭preview
   */
  setDismissOnTap(dismissOnTap: boolean): QuickPreviewOptions<T> {
    this.dismissOnTap = dismissOnTap
    return this
  }

  /**
   * 设置是否拖动关闭preview
   */
  setDismissOnDrag(dismissOnDrag: boolean): QuickPreviewOptions<T> {
    this.dismissOnDrag = dismissOnDrag
    return this
  }

  /**
   * 设置是否可以通过系统返回关闭preview 默认 true
   */
  setDismissOnSystemBack(dismissOnSystemBack: boolean): QuickPreviewOptions<T> {
    this.dismissOnSystemBack = dismissOnSystemBack
    return this
  }

  /**
   * 设置 levelMode，可以设置弹窗随 Router push 消失
   */
  setLevelMode(levelMode?: LevelMode): QuickPreviewOptions<T> {
    this.levelMode = levelMode
    return this
  }

  /**
   * 设置页面 id，可以使弹出框在指定页面内弹出
   */
  setLevelUniqueId(levelUniqueId?: number | string): QuickPreviewOptions<T> {
    this.levelUniqueId = levelUniqueId
    return this
  }

  /**
   * 设置 immersiveMode，可以设置页面级弹出框蒙层样式
   */
  setImmersiveMode(immersiveMode?: ImmersiveMode): QuickPreviewOptions<T> {
    this.immersiveMode = immersiveMode
    return this
  }
}