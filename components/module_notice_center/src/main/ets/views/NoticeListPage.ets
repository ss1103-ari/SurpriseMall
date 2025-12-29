import { CommonConfirmDialog } from 'module_ui_base';
import { MessageGroup, MessageItem } from '../commons/Types'
import { formatTimestamp } from '../commons/Utils';
import { NoticeApis } from '../https/Apis'
import { LanguageManager, LanguageType, resolveResourceToString, ToastUtils, type ResourceStr } from 'lib_foundation'

import('../https/MockApis');

@Builder
export function buildNoticeListPage() {
  NoticeListPage()
}

@ComponentV2
export struct NoticeListPage {
  @Local
  title: ResourceStr = ''
  @Local
  group: MessageGroup | undefined
  @Local
  list: MessageItem[] = []
  @Local
  isLoading: boolean = false
  @Local private _languageKey: LanguageType = LanguageManager.getInstance().getLanguage();
  private _unsubLanguage?: () => void;

  aboutToAppear(): void {
    this._unsubLanguage?.();
    this._unsubLanguage = LanguageManager.getInstance().subscribe((language) => {
      this._languageKey = language;
    });
  }

  aboutToDisappear(): void {
    this._unsubLanguage?.();
    this._unsubLanguage = undefined;
  }

  build() {
    NavDestination() {
      if (this.isLoading) {
        LoadingProgress().height(32)
          .id(this._languageKey.toString())
      } else if (!this.list.length) {
        Column({ space: 12 }) {
          Image($r('app.media.ic_search_empty')).width(120).opacity(0.8)
          Text($r('app.string.notice_list_empty_title'))
            .fontSize(14)
            .fontColor($r('app.color.color_notice_text_hint'))
          Text($r('app.string.notice_list_empty_desc'))
            .fontSize(12)
            .fontColor($r('app.color.color_notice_text_hint_secondary'))
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .id(this._languageKey.toString())
      } else {
        List({ space: 12 }) {
          Repeat<MessageItem>(this.list)
            .each((ri: RepeatItem<MessageItem>) => {
              ListItem() {
                this.buildMessageCard(ri.item)
              }
              .swipeAction({
                end: this.buildDeleteIcon(ri.item.id),
              })
            })
        }
        .padding({
          left: $r('app.string.space_l'),
          right: $r('app.string.space_l'),
        })
        .id(this._languageKey.toString())
      }

    }
    .title(this.title)
    .onReady(async (context) => {
      this.group = context.pathInfo.param as MessageGroup | undefined
      if (this.group) {
        this.title = this.getGroupTitle(this.group);
        this.isLoading = true
        this.list = await NoticeApis.getNoticeList(this.group.type)
      }
      this.isLoading = false;
    })
    .backgroundColor($r('app.color.color_bg_page'))
  }

  @Builder
  buildDeleteIcon(id: string) {
    Row() {
      Row() {
        SymbolGlyph($r('sys.symbol.trash_fill'))
          .fontColor([$r('app.color.background_color_white')])
          .fontSize(20)
      }
  .backgroundColor($r('app.color.color_warning'))
      .width(40)
      .height(40)
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .onClick(() => {
        this.handleNoticeDelete(id)
      })
    }
    .width(72)
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.color_bg_page'))
  }

  @Builder
  buildMessageCard(message: MessageItem) {
    if (this.group) {
      Column({ space: 8 }) {
        Row({ space: 6 }) {
          Image(this.group.icon)
            .width(24)
            .height(24)
            .borderRadius(8)

          Column({ space: 2 }) {
            Text(this.getGroupTitle(this.group))
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.color_notice_text_title'))
            Text(formatTimestamp(message.timestamp))
              .contentStyle()
          }

          Blank().layoutWeight(1)

          if (!message.isRead) {
            Text($r('app.string.notice_list_unread_label'))
              .fontSize(11)
              .fontColor($r('app.color.color_brand_primary'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor($r('app.color.color_notice_tag_bg'))
              .borderRadius(12)
          }
        }

        Text(message.title)
          .titleStyle()
          .fontSize(15)

        Text(message.content)
          .contentStyle()
          .fontSize(13)
          .lineHeight(18)
      }
  .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius($r('app.string.border_radius_16'))
      .padding($r('app.string.space_m'))
      .width($r('app.string.size_percent_full'))
      .alignItems(HorizontalAlign.Start)
  .shadow({ radius: 10, color: $r('app.color.color_notice_shadow_soft'), offsetX: 0, offsetY: 4 })
    }

  }

  handleNoticeDelete(id: string) {
    CommonConfirmDialog.show({
      content: $r('app.string.notice_delete_confirm'),
      confirm: () => {
        NoticeApis.deleteNotice(id)
          .then(async (res) => {
            if (res === 0) {
              ToastUtils.show(resolveResourceToString($r('app.string.notice_delete_success')), this.getUIContext())
              this.isLoading = true
              this.list = await NoticeApis.getNoticeList(this.group!.type)
              this.isLoading = false
            }
          })
      },
    })
  }

  private getGroupTitle(group: MessageGroup): ResourceStr {
    switch (group.type) {
      case 1:
        return $r('app.string.mock_notice_group_system')
      case 2:
        return $r('app.string.mock_notice_group_logistics')
      case 3:
        return $r('app.string.mock_notice_group_activity')
      case 4:
        return $r('app.string.mock_notice_group_customer_service')
      default:
        return group.title
    }
  }
}

@Extend(Text)
function titleStyle() {
  .fontWeight(FontWeight.Medium)
  .fontColor($r('app.color.color_text_primary'))
  .margin({
    top: $r('app.string.space_m'),
    bottom: $r('app.string.space_m'),
  })
}

@Extend(Text)
function contentStyle() {
  .fontSize(12)
  .fontColor($r('app.color.color_text_secondary'))
}
