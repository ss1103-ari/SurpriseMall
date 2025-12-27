import { LanguageManager, LanguageType, LanguageConfig } from 'lib_foundation'

/**
 * 语言选择器组件 - 用于设置页面
 */
@Component
export struct LanguageSelector {
  @State selectedLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @State languages: LanguageConfig[] = LanguageManager.getInstance().getLanguages()
  private onLanguageChanged?: (language: LanguageType) => void

  build() {
    Column({ space: 0 }) {
      // 语言选项列表
      ForEach(this.languages, (item: LanguageConfig, index: number) => {
        this.LanguageOption(item, index === this.languages.length - 1)
      })
    }
    .width('100%')
    .backgroundColor($r('app.color.color_bg_card'))
    .borderRadius(12)
  }

  @Builder
  LanguageOption(config: LanguageConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(config.label)
            .fontSize(16)
            .fontColor(this.selectedLanguage === config.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_on_light'))
            .fontWeight(this.selectedLanguage === config.code ? FontWeight.Medium : FontWeight.Normal)
          
          Text(config.name)
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 选中指示器
        if (this.selectedLanguage === config.code) {
          Text($r('app.string.symbol_check'))
            .fontSize(20)
            .fontColor($r('app.color.color_brand_primary'))
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      // 分割线（最后一项不显示）
      if (!isLast) {
        Divider()
          .strokeWidth(1)
          .color($r('app.color.color_divider'))
          .margin({ left: 16, right: 16 })
      }
    }
    .onClick(() => {
      this.selectLanguage(config.code)
    })
  }

  /**
   * 选择语言
   */
  private selectLanguage(language: LanguageType): void {
    if (this.selectedLanguage !== language) {
      this.selectedLanguage = language
      LanguageManager.getInstance().setLanguage(language)
      
      // 触发回调
      if (this.onLanguageChanged) {
        this.onLanguageChanged(language)
      }
    }
  }
}

/**
 * 语言选择器对话框版本 - 带标题和关闭按钮
 */
@Component
export struct LanguageSelectorDialog {
  @State selectedLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @State languages: LanguageConfig[] = LanguageManager.getInstance().getLanguages()
  @State isVisible: boolean = true
  private onClose?: () => void
  private onLanguageChanged?: (language: LanguageType) => void

  build() {
    Column() {
      // 标题栏
      Row({ space: 12 }) {
        Text($r('app.string.dialog_language_select_title'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
        
        Button({ type: ButtonType.Normal }) {
          Text($r('app.string.symbol_close'))
            .fontSize(20)
            .fontColor($r('app.color.color_text_primary'))
        }
        .width(40)
        .height(40)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.isVisible = false
          if (this.onClose) {
            this.onClose()
          }
        })
      }
      .width('100%')
      .height(50)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      Divider()
        .strokeWidth(1)
        .color($r('app.color.color_divider'))

      // 语言选项列表
      Scroll() {
        Column({ space: 0 }) {
          ForEach(this.languages, (item: LanguageConfig, index: number) => {
            this.LanguageOption(item, index === this.languages.length - 1)
          })
        }
        .width('100%')
      }
      .layoutWeight(1)

      // 确定按钮
      Button($r('app.string.action_confirm'))
        .width('90%')
        .height(44)
        .backgroundColor($r('app.color.color_brand_primary'))
        .borderRadius(8)
        .fontSize(16)
        .fontColor($r('app.color.color_on_brand_primary'))
        .margin({ top: 16, bottom: 20 })
        .onClick(() => {
          this.isVisible = false
          if (this.onClose) {
            this.onClose()
          }
        })
    }
    .width('100%')
    .padding(16)
  .backgroundColor($r('app.color.color_bg_card'))
    .borderRadius(16)
  }

  @Builder
  LanguageOption(config: LanguageConfig, isLast: boolean) {
    Column() {
      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(config.label)
            .fontSize(16)
            .fontColor(this.selectedLanguage === config.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_on_light'))
            .fontWeight(this.selectedLanguage === config.code ? FontWeight.Medium : FontWeight.Normal)
          
          Text(config.name)
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 选中指示器
        if (this.selectedLanguage === config.code) {
          Text($r('app.string.symbol_check'))
            .fontSize(20)
            .fontColor($r('app.color.color_brand_primary'))
            .fontWeight(FontWeight.Bold)
        }
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 })
      .alignItems(VerticalAlign.Center)

      // 分割线（最后一项不显示）
      if (!isLast) {
        Divider()
          .strokeWidth(1)
          .color($r('app.color.color_divider'))
          .margin({ left: 16, right: 16 })
      }
    }
    .onClick(() => {
      this.selectLanguage(config.code)
    })
  }

  /**
   * 选择语言
   */
  private selectLanguage(language: LanguageType): void {
    if (this.selectedLanguage !== language) {
      this.selectedLanguage = language
      LanguageManager.getInstance().setLanguage(language)
      
      // 触发回调
      if (this.onLanguageChanged) {
        this.onLanguageChanged(language)
      }
    }
  }
}

/**
 * 简化版语言选择器 - 用于快速集成
 */
@Component
export struct LanguageSelectorSimple {
  @State currentLanguage: LanguageType = LanguageManager.getInstance().getLanguage()
  @State languages: LanguageConfig[] = LanguageManager.getInstance().getLanguages()

  build() {
    Column({ space: 12 }) {
      ForEach(this.languages, (item: LanguageConfig) => {
        Row({ space: 12 }) {
          Text(item.label)
            .fontSize(16)
            .fontColor(this.currentLanguage === item.code ? $r('app.color.color_brand_primary') : $r('app.color.color_text_primary'))
            .layoutWeight(1)

          if (this.currentLanguage === item.code) {
            Text($r('app.string.symbol_check'))
              .fontSize(18)
              .fontColor($r('app.color.color_brand_primary'))
              .fontWeight(FontWeight.Bold)
          }
        }
        .width('100%')
        .height(48)
        .padding({ left: 16, right: 16 })
  .backgroundColor(this.currentLanguage === item.code ? $r('app.color.color_bg_grey_light') : $r('app.color.color_bg_card'))
        .borderRadius(8)
        .onClick(() => {
          this.currentLanguage = item.code
          LanguageManager.getInstance().setLanguage(item.code)
        })
      })
    }
    .width('100%')
    .padding(16)
  }
}
