import { preferences } from '@kit.ArkData'
import i18n from '@ohos.i18n'
import type { ResourceStr } from './ResourceUtil'

/**
 * 支持的语言类型
 */
export enum LanguageType {
  ZH_CN = 'zh_CN',      // 简体中文
  EN_US = 'en_US',      // 英文
  ZH_TW = 'zh_TW',      // 繁体中文
  JA_JP = 'ja_JP'       // 日文
}

/**
 * 语言配置
 */
export interface LanguageConfig {
  code: LanguageType
  name: string
  label: ResourceStr
}

/**
 * 语言管理器 - 单例模式
 */
export class LanguageManager {
  private static instance: LanguageManager
  private currentLanguage: LanguageType = LanguageType.ZH_CN
  private listeners: ((language: LanguageType) => void)[] = []
  private preferencesHelper: PreferencesHelper | null = null

  private constructor() {
    this.preferencesHelper = new PreferencesHelper()
    this.loadLanguage()
  }

  /**
   * 获取单例实例
   */
  static getInstance(): LanguageManager {
    if (!LanguageManager.instance) {
      LanguageManager.instance = new LanguageManager()
    }
    return LanguageManager.instance
  }

  /**
   * 获取所有支持的语言
   */
  getLanguages(): LanguageConfig[] {
    return [
      { code: LanguageType.ZH_CN, name: '简体中文', label: $r('app.string.lang_zh_cn') },
      { code: LanguageType.EN_US, name: 'English', label: $r('app.string.lang_en_us') },
      { code: LanguageType.ZH_TW, name: '繁體中文', label: $r('app.string.lang_zh_tw') },
      { code: LanguageType.JA_JP, name: '日本語', label: $r('app.string.lang_ja_jp') }
    ]
  }

  /**
   * 设置语言
   */
  setLanguage(language: LanguageType): void {
    if (this.currentLanguage !== language) {
      this.currentLanguage = language
      // 同步到系统 i18n 偏好语言（常见做法：冷启动/重建后完全生效）
      try {
        const localeTag = this.resolveLocaleTag(language)
        i18n.System.setAppPreferredLanguage(localeTag ?? 'default')
      } catch (err) {
        console.error('[LanguageManager] setAppPreferredLanguage failed:', err)
      }
      // 保存到本地存储
      if (this.preferencesHelper) {
        this.preferencesHelper.putString('app_language', language)
      }
      // 触发语言变更事件
      this.notifyListeners()
    }
  }

  /**
   * 获取当前语言
   */
  getLanguage(): LanguageType {
    return this.currentLanguage
  }

  /**
   * 获取语言标签
   */
  getLanguageLabel(): ResourceStr {
    const languages = this.getLanguages()
    const config = languages.find(lang => lang.code === this.currentLanguage)
    return config?.label ?? $r('app.string.lang_zh_cn')
  }

  /**
   * 获取当前语言对应的 BCP47 locale，用于 Intl / 日期格式化等需要明确 locale 的场景。
   * FOLLOW_SYSTEM 时返回 undefined，交由系统决定。
   */
  getLocaleTag(): string | undefined {
    return this.resolveLocaleTag(this.currentLanguage)
  }

  /**
   * 从本地加载语言设置
   */
  private loadLanguage(): void {
    try {
      if (this.preferencesHelper) {
        const saved = this.preferencesHelper.getString('app_language', LanguageType.ZH_CN)
        if (saved && Object.values(LanguageType).includes(saved as LanguageType)) {
          this.currentLanguage = saved as LanguageType
        }
      }
    } catch (err) {
      console.error('[LanguageManager] Failed to load language:', err)
    }
  }

  /**
   * 订阅语言变更事件
   */
  subscribe(listener: (language: LanguageType) => void): () => void {
    this.listeners.push(listener)
    // 返回取消订阅函数
    return () => {
      const index = this.listeners.indexOf(listener)
      if (index > -1) {
        this.listeners.splice(index, 1)
      }
    }
  }

  /**
   * 通知所有监听器
   */
  private notifyListeners(): void {
    this.listeners.forEach(listener => {
      try {
        listener(this.currentLanguage)
      } catch (err) {
        console.error('[LanguageManager] Error in listener:', err)
      }
    })
  }

  /**
   * 检查是否为中文
   */
  isChinese(): boolean {
    return this.currentLanguage === LanguageType.ZH_CN
  }

  /**
   * 检查是否为英文
   */
  isEnglish(): boolean {
    return this.currentLanguage === LanguageType.EN_US
  }

  private resolveLocaleTag(language: LanguageType): string | undefined {
    switch (language) {
      case LanguageType.ZH_CN:
        return 'zh-CN'
      case LanguageType.ZH_TW:
        return 'zh-TW'
      case LanguageType.EN_US:
        return 'en-US'
      case LanguageType.JA_JP:
        return 'ja-JP'
      default:
        return 'zh-CN' // 默认使用简体中文
    }
  }
}

/**
 * Preferences 辅助类
 */
class PreferencesHelper {
  private preferencesInstance: preferences.Preferences | null = null
  private readonly preferenceFile: string = 'app_preferences'

  constructor() {
    this.initPreferences()
  }

  private initPreferences(): void {
    try {
      const context = getContext()
      this.preferencesInstance = preferences.getPreferencesSync(context, {
        name: this.preferenceFile
      })
    } catch (err) {
      console.error('[PreferencesHelper] Failed to initialize preferences:', err)
    }
  }

  putString(key: string, value: string): void {
    try {
      if (this.preferencesInstance) {
        this.preferencesInstance.putSync(key, value)
        this.preferencesInstance.flushSync()
      }
    } catch (err) {
      console.error('[PreferencesHelper] Failed to put string:', err)
    }
  }

  getString(key: string, defaultValue: string): string {
    try {
      if (this.preferencesInstance) {
        return this.preferencesInstance.getSync(key, defaultValue) as string
      }
    } catch (err) {
      console.error('[PreferencesHelper] Failed to get string:', err)
    }
    return defaultValue
  }
}
