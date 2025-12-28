import type { UIContext } from '@kit.ArkUI';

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
    return;
  }
}

export function resolveResourceToString(res: ResourceStr | string): string {
  return typeof res === 'string' ? res : '';
}
