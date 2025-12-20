import { preferences } from '@kit.ArkData'

/**
 * 支持的语言类型
 */
export enum LanguageType {
  ZH_CN = 'zh_CN',      // 中文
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
  label: string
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
      { code: LanguageType.ZH_CN, name: 'Chinese', label: '中文' },
      { code: LanguageType.EN_US, name: 'English', label: 'English' },
      { code: LanguageType.ZH_TW, name: 'Traditional', label: '繁體中文' },
      { code: LanguageType.JA_JP, name: 'Japanese', label: '日本語' }
    ]
  }

  /**
   * 设置语言
   */
  setLanguage(language: LanguageType): void {
    if (this.currentLanguage !== language) {
      this.currentLanguage = language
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
  getLanguageLabel(): string {
    const languages = this.getLanguages()
    const config = languages.find(lang => lang.code === this.currentLanguage)
    return config?.label ?? '中文'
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
    return this.currentLanguage === LanguageType.ZH_CN || 
           this.currentLanguage === LanguageType.ZH_TW
  }

  /**
   * 检查是否为英文
   */
  isEnglish(): boolean {
    return this.currentLanguage === LanguageType.EN_US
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
