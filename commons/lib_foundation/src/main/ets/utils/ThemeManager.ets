import { preferences } from '@kit.ArkData'
import { window } from '@kit.ArkUI'
import { Logger } from './Logger'

export enum ThemeType {
  LIGHT = 'light',
  DARK = 'dark',
  AUTO = 'auto'
}

export interface ThemeConfig {
  code: ThemeType
  label: string
  icon: string
}

export const THEME_CONFIGS: ThemeConfig[] = [
  {
    code: ThemeType.LIGHT,
    label: '浅色',
    icon: 'ic_theme_light'
  },
  {
    code: ThemeType.DARK,
    label: '深色',
    icon: 'ic_theme_dark'
  },
  {
    code: ThemeType.AUTO,
    label: '自动',
    icon: 'ic_theme_auto'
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
  public getThemeLabel(): string {
    const config = THEME_CONFIGS.find(c => c.code === this.currentTheme)
    return config?.label || '浅色'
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
      // 获取根窗口
      const mainWindow: window.Window | undefined = globalThis.windowStage?.getMainWindowSync()
      if (!mainWindow) {
        return
      }

      // 根据主题设置窗口属性
      switch (this.currentTheme) {
        case ThemeType.DARK:
          // 应用深色主题
          mainWindow.setWindowColorSpace(2) // 2 表示深色模式
          break
        case ThemeType.LIGHT:
        case ThemeType.AUTO:
        default:
          // 应用浅色或自动主题
          mainWindow.setWindowColorSpace(1) // 1 表示浅色模式
          break
      }
    } catch (err) {
      Logger.error('ThemeManager', `应用主题失败: ${err}`)
    }
  }

  /**
   * 检查是否为深色主题
   */
  public isDarkTheme(): boolean {
    return this.currentTheme === ThemeType.DARK
  }

  /**
   * 获取主题对应的颜色
   */
  public getThemeColor(lightColor: string, darkColor: string): string {
    return this.isDarkTheme() ? darkColor : lightColor
  }

  /**
   * 获取文本颜色
   */
  public getTextColor(isDark: boolean = false): string {
    if (this.isDarkTheme()) {
      return isDark ? '#999999' : '#E0E0E0'
    }
    return isDark ? '#999999' : '#333333'
  }

  /**
   * 获取背景颜色
   */
  public getBackgroundColor(): string {
    return this.isDarkTheme() ? '#1A1A1A' : '#FFFFFF'
  }

  /**
   * 获取卡片背景颜色
   */
  public getCardBackgroundColor(): string {
    return this.isDarkTheme() ? '#2A2A2A' : '#F5F5F5'
  }
}
