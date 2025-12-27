import { resourceManager } from '@kit.LocalizationKit'

// UI 文本参数通常支持 string | Resource；业务拼接/传输必须是 string。
export type ResourceStr = string | Resource

/**
 * 将 ResourceStr 解析为实际字符串。
 * - 如果是 string：原样返回
 * - 如果是 Resource：尝试通过 ResourceManager 取 string；失败则返回空串
 */
export function resolveResourceToString(value: ResourceStr | undefined | null): string {
  if (value == null) {
    return ''
  }
  if (typeof value === 'string') {
    return value
  }
  try {
    // getContext() 在 ArkUI 中可用；ResourceManager 解析资源字符串
    const rm = getContext().resourceManager
    // ArkTS 的资源 API 是异步/同步在不同版本略有差异，这里用 getStringSync 以保证可用于拼接场景
    return rm.getStringSync(value)
  } catch (e) {
    return ''
  }
}
