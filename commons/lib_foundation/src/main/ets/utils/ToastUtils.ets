import { promptAction, UIContext } from '@kit.ArkUI'

interface ToastOptions {
  message: string
}

/**
 * 统一的 Toast 入口，避免到处直接调用 promptAction.showToast。
 * - 默认不展示（enabled=false），满足“完全不想看到 toast”。
 * - 如需临时打开（例如调试），把 ToastUtils.enabled 设为 true。
 */
export class ToastUtils {
  static enabled: boolean = false

  static show(message: string, uiContext?: UIContext | null): void {
    if (!ToastUtils.enabled) return

    const toast: ToastOptions = { message }

    if (uiContext) {
      uiContext.getPromptAction()?.showToast(toast)
      return
    }

    promptAction.showToast(toast)
  }
}
