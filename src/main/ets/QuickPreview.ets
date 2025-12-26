import { DefaultPreviewBuilder } from "./default/DefaultPreview";
import { MediaModel } from "./models/MediaModel";
import { QuickPreviewOptions } from "./models/QuickPreviewOptions";
import { PreviewCloseParam, PromptActionTool } from "./utils/PromptActionTool";

export class QuickPreview {
  static open<T extends MediaModel>(uiContext: UIContext, options: QuickPreviewOptions<T>): string {
    PromptActionTool.openCustomDialog<QuickPreviewOptions<T>>(uiContext, {
      builder: wrapBuilder(DefaultPreviewBuilder),
      params: options,
    })
    return options.dialogId
  }

  static close(params?: PreviewCloseParam) {
    PromptActionTool.closePreview(params)
  }
}