import { util } from "@kit.ArkTS"

@ObservedV2
export class PromptActionBaseBean {
  dialogId: string
  dismissOnSystemBack: boolean = true
  @Trace needDismiss: boolean = true
  dismissAnimation: boolean = true
  levelMode?: LevelMode
  levelUniqueId?: number | string
  immersiveMode?: ImmersiveMode
  /**
   * 返回回调
   */
  onBackListener: () => void = () => {
  }
  constructor(dialogId: string = '') {
    if (dialogId === '') {
      dialogId = util.generateRandomUUID()
    }
    this.dialogId = dialogId
  }
}