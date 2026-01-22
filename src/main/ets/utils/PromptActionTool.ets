import { ComponentContent, promptAction } from '@kit.ArkUI'
import { JSON } from '@kit.ArkTS'
import { PromptActionBaseBean } from '../models/PromptActionBaseBean'
import { deviceInfo } from '@kit.BasicServicesKit'

export interface PromptActionOptions<T extends PromptActionBaseBean> {
  builder: WrappedBuilder<[T]>
  params: T
}

interface PromptActionInfo {
  action: PromptActionBaseBean
  componentContent: ComponentContent<object>
}

let promptActionInfos: PromptActionInfo[] = []

function getPromptActionInfoByDialogId(dialogId: string): PromptActionInfo | undefined {
  return promptActionInfos.find(item => dialogId == item.action.dialogId)
}

export class PromptActionTool {
  /**
   * 弹出自定义弹窗
   */
  static async openCustomDialog<T extends PromptActionBaseBean>(uiContext: UIContext,
    value: PromptActionOptions<T>): Promise<void> {
    try {
      const promptAction = uiContext.getPromptAction()
      const componentContent = new ComponentContent(uiContext, value.builder, value.params)

      let options: promptAction.BaseDialogOptions = {
        alignment: DialogAlignment.Center,
        autoCancel: true,
        maskColor: Color.Transparent,
        transition: TransitionEffect.IDENTITY,
        keyboardAvoidMode: KeyboardAvoidMode.NONE,
        onWillDismiss: (dismissDialogAction: DismissDialogAction) => {
          // 1、PRESS_BACK    点击三键back、侧滑（左滑/右滑）、键盘ESC。
          // 2、TOUCH_OUTSIDE    点击遮障层时
          // 3、CLOSE_BUTTON    点击关闭按钮
          if (dismissDialogAction.reason == DismissReason.PRESS_BACK) {
            value.params.needDismiss = true
            value.params.onBackListener();
            dismissDialogAction.dismiss();
          } else if (dismissDialogAction.reason == DismissReason.TOUCH_OUTSIDE) {
            value.params.needDismiss = true
          }
          PromptActionTool.updateCustomDialog<T>(value.params)
        },
        onWillDisappear: () => {
          const index = promptActionInfos.findIndex(item => item.action.dialogId == value.params.dialogId)
          if (index >= 0) {
            promptActionInfos.splice(index, 1)
          } else {
            promptActionInfos.shift()
          }
        }
      }

      if (deviceInfo.sdkApiVersion >= 15) {
        options.levelMode = value.params.levelMode
        options.immersiveMode = value.params.immersiveMode
        // 可以传入 viewID 也可以传 uniqueId
        if (value.params.levelUniqueId && typeof value.params.levelUniqueId == 'string') {
          options.levelUniqueId = uiContext.getFrameNodeById(value.params.levelUniqueId)?.getUniqueId()
        } else if (value.params.levelUniqueId && typeof value.params.levelUniqueId == 'number') {
          options.levelUniqueId = value.params.levelUniqueId
        }
      }

      if (!PromptActionTool.existsCustomDialog(value.params.dialogId)) {
        promptActionInfos.unshift({
          action: value.params,
          componentContent: componentContent
        })
        promptAction.openCustomDialog(componentContent, options)
      }
    } catch (error) {
      console.error('PromptActionUtils', ` openCustomDialog error = ${JSON.stringify(error)}`)
    }
  }

  /**
   * 关闭自定义弹窗
   */
  static async closeCustomDialog(uiContext: UIContext, dialogId?: string): Promise<void> {
    try {
      const promptAction = uiContext.getPromptAction()
      let info: PromptActionInfo | undefined = undefined
      if (dialogId) {
        info = getPromptActionInfoByDialogId(dialogId)
      } else {
        info = promptActionInfos.length > 0 ? promptActionInfos[0] : undefined
      }
      if (info) {
        await promptAction.closeCustomDialog(info.componentContent)
        // @issue #IBAP41  https://gitee.com/lyb5834/media-preview/issues/IBAP41 弹窗关闭后销毁
        info.componentContent.dispose()
      } else {
        console.error('PromptActionUtils', ` closeCustomDialog error = info is undefined`)
      }
    } catch (error) {
      console.error('PromptActionUtils', ` closeCustomDialog error = ${JSON.stringify(error)}`)
    }
  }

  /**
   * 刷新自定义弹窗
   */
  static updateCustomDialog<T extends PromptActionBaseBean>(params: T) {
    let promptActionInfo: PromptActionInfo | undefined = getPromptActionInfoByDialogId(params.dialogId)
    if (promptActionInfo) {
      promptActionInfo.componentContent.update(params)
    }
  }

  /**
   * 关闭预览
   */
  static closePreview(params?: PreviewCloseParam) {
    let promptActionInfo: PromptActionInfo | undefined
    if (params?.dialogId) {
      promptActionInfo = getPromptActionInfoByDialogId(params.dialogId)
    } else {
      promptActionInfo = promptActionInfos.length > 0 ? promptActionInfos[0] : undefined
    }
    if (promptActionInfo) {
      promptActionInfo.action.needDismiss = true
      promptActionInfo.action.dismissAnimation = params?.animated ?? true
      PromptActionTool.updateCustomDialog(promptActionInfo.action)
    }
  }

  /**
   * 是否存在自定义弹窗
   */
  static existsCustomDialog(dialogId: string): boolean {
    let info = getPromptActionInfoByDialogId(dialogId)
    return info != undefined
  }
}

export interface PreviewCloseParam {
  dialogId?: string
  animated?: boolean
}