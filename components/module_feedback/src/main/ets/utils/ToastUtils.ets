import type { UIContext } from '@kit.ArkUI';

// ResourceStr 在系统类型里通常为 string | Resource，这里用最小联合类型兼容。
export type ResourceStr = string | Resource;

/**
 * 模块内 Toast 工具：默认禁用（不弹 toast）。
 *
 * 说明：部分构建环境下，组件模块的 ohpm 依赖不会自动同步到 oh_modules，
 * 导致 `import ... from 'lib_foundation'` 在该模块内解析失败。
 * 为了不阻塞编译，这里提供一个零依赖的兜底实现。
 */
export class ToastUtils {
  static enabled: boolean = false;

  static show(_message: string, _uiContext?: UIContext): void {
    // 全局禁用：直接返回
    return;
  }
}

/**
 * 兜底资源转字符串。
 * 这里仅保证类型正确与编译通过；真正文案解析请在启用 lib_foundation 后替换为 resolveResourceToString。
 */
export function resolveResourceToString(res: ResourceStr | string): string {
  return typeof res === 'string' ? res : '';
}
