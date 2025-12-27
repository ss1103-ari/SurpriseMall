import { preferences } from '@kit.ArkData'
import { ConfigurationConstant } from '@kit.AbilityKit'
import { common } from '@kit.AbilityKit'
import { Logger } from './Logger'
import type { ResourceStr } from './ResourceUtil'

export enum ThemeType {
  LIGHT = 'light',
  DARK = 'dark'
}

export interface ThemeConfig {
  code: ThemeType
  label: ResourceStr
  icon: string
}

export const THEME_CONFIGS: ThemeConfig[] = [
  {
    code: ThemeType.LIGHT,
    label: $r('app.string.theme_light'),
    icon: 'ic_theme_light'
  },
  {
    code: ThemeType.DARK,
    label: $r('app.string.theme_dark'),
    icon: 'ic_theme_dark'
  }
]

/**
 * 主题管理器 - 单例模式
 * 用于管理应用的主题（亮色/深色/自动）
 */
export class ThemeManager {
  private static instance: ThemeManager
  private currentTheme: ThemeType = ThemeType.LIGHT
  private preferencesProxy: preferences.Preferences | null = null
  private readonly THEME_KEY = 'app_theme'
  private listeners: Array<(theme: ThemeType) => void> = []

  private constructor() {
    this.initializePreferences()
    this.loadTheme()
    // 立即应用加载的主题
    this.applyTheme()
  }

  /**
   * 获取单例实例
   */
  public static getInstance(): ThemeManager {
    if (!ThemeManager.instance) {
      ThemeManager.instance = new ThemeManager()
    }
    return ThemeManager.instance
  }

  /**
   * 初始化 Preferences
   */
  private initializePreferences(): void {
    try {
      this.preferencesProxy = preferences.getPreferencesSync(
        globalThis.context,
        { name: 'app_theme_prefs' }
      )
    } catch (err) {
      Logger.error('ThemeManager', `初始化 Preferences 失败: ${err}`)
    }
  }

  /**
   * 从存储加载主题设置
   */
  private loadTheme(): void {
    try {
      if (this.preferencesProxy) {
        const theme = this.preferencesProxy.getSync(
          this.THEME_KEY,
          ThemeType.LIGHT
        ) as ThemeType
        this.currentTheme = theme
      }
    } catch (err) {
      Logger.error('ThemeManager', `加载主题失败: ${err}`)
    }
  }

  /**
   * 设置主题
   */
  public setTheme(theme: ThemeType): void {
    if (this.currentTheme === theme) {
      return
    }

    this.currentTheme = theme

    try {
      if (this.preferencesProxy) {
        this.preferencesProxy.putSync(this.THEME_KEY, theme)
        this.preferencesProxy.flush()
      }
    } catch (err) {
      Logger.error('ThemeManager', `保存主题失败: ${err}`)
    }

    // 通知所有监听者
    this.notifyListeners()

    // 应用主题
    this.applyTheme()
  }

  /**
   * 获取当前主题
   */
  public getTheme(): ThemeType {
    return this.currentTheme
  }

  /**
   * 获取主题标签
   */
  public getThemeLabel(): ResourceStr {
    const config = THEME_CONFIGS.find(c => c.code === this.currentTheme)
    return config?.label || $r('app.string.theme_light')
  }

  /**
   * 获取所有主题配置
   */
  public getThemeConfigs(): ThemeConfig[] {
    return THEME_CONFIGS
  }

  /**
   * 订阅主题变化
   */
  public onThemeChange(callback: (theme: ThemeType) => void): () => void {
    this.listeners.push(callback)

    // 返回取消订阅函数
    return () => {
      const index = this.listeners.indexOf(callback)
      if (index > -1) {
        this.listeners.splice(index, 1)
      }
    }
  }

  /**
   * 通知所有监听者
   */
  private notifyListeners(): void {
    for (const listener of this.listeners) {
      try {
        listener(this.currentTheme)
      } catch (err) {
        Logger.error('ThemeManager', `通知监听者失败: ${err}`)
      }
    }
  }

  /**
   * 应用主题到 UI
   */
  private applyTheme(): void {
    try {
      // 获取应用上下文
      let context: common.Context | undefined = globalThis.context as common.Context;
      if (!context) {
        try {
          context = getContext() as common.Context;
        } catch (e) {
          Logger.error('ThemeManager', '无法通过 getContext() 获取上下文')
        }
      }
      
      if (!context) {
        Logger.error('ThemeManager', '无法获取应用上下文')
        return
      }

      // 根据主题设置应用的颜色模式
      const appContext = context.getApplicationContext();
      switch (this.currentTheme) {
        case ThemeType.DARK:
          // 强制设置为深色模式
          appContext.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK)
          Logger.info('ThemeManager', '已切换为深色模式')
          break
        case ThemeType.LIGHT:
        default:
          // 强制设置为浅色模式
          appContext.setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT)
          Logger.info('ThemeManager', '已切换为浅色模式')
          break
      }
    } catch (err) {
      Logger.error('ThemeManager', `应用主题失败: ${JSON.stringify(err)}`)
    }
  }

  /**
   * 检查是否为深色主题
   */
  public isDarkTheme(): boolean {
    return this.currentTheme === ThemeType.DARK
  }

  // 颜色请统一走资源：$r('app.color.xxx')，由 base/dark 限定词目录自动适配
}
