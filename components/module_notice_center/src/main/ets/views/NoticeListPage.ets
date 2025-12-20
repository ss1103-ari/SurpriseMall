import { CommonConfirmDialog } from 'module_ui_base';
import { MessageGroup, MessageItem } from '../commons/Types'
import { formatTimestamp } from '../commons/Utils';
import { NoticeApis } from '../https/Apis'

import('../https/MockApis');

@Builder
export function buildNoticeListPage() {
  NoticeListPage()
}

@ComponentV2
export struct NoticeListPage {
  @Local
  title: string = ''
  @Local
  group: MessageGroup | undefined
  @Local
  list: MessageItem[] = []
  @Local
  isLoading: boolean = false

  build() {
    NavDestination() {
      if (this.isLoading) {
        LoadingProgress().height(32)
      } else if (!this.list.length) {
        Column({ space: 12 }) {
          Image($r('app.media.ic_search_empty')).width(120).opacity(0.8)
          Text('暂无消息通知')
            .fontSize(14)
            .fontColor('#8A8A9E')
          Text('保持关注，我们会在第一时间推送重要消息')
            .fontSize(12)
            .fontColor('#C4C6D1')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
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
      }

    }
    .title(this.title)
    .onReady(async (context) => {
      this.group = context.pathInfo.param as MessageGroup | undefined
      if (this.group) {
        this.title = this.group.title;
        this.isLoading = true
        this.list = await NoticeApis.getNoticeList(this.group.type)
      }
      this.isLoading = false;
    })
    .backgroundColor($r('app.color.background_color_grey'))
  }

  @Builder
  buildDeleteIcon(id: string) {
    Row() {
      Row() {
        SymbolGlyph($r('sys.symbol.trash_fill'))
          .fontColor([$r('app.color.background_color_white')])
          .fontSize(20)
      }
      .backgroundColor($r('sys.color.warning'))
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
    .backgroundColor($r('app.color.background_color_grey'))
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
            Text(this.group.title)
              .fontSize(13)
              .fontWeight(FontWeight.Medium)
              .fontColor('#2C2F36')
            Text(formatTimestamp(message.timestamp))
              .contentStyle()
          }

          Blank().layoutWeight(1)

          if (!message.isRead) {
            Text('未读')
              .fontSize(11)
              .fontColor($r('app.color.theme_color'))
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .backgroundColor('rgba(255,77,142,0.08)')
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
      .backgroundColor($r('app.color.background_color_white'))
      .borderRadius($r('app.string.border_radius_16'))
      .padding($r('app.string.space_m'))
      .width($r('app.string.size_percent_full'))
      .alignItems(HorizontalAlign.Start)
      .shadow({ radius: 10, color: 'rgba(0,0,0,0.05)', offsetX: 0, offsetY: 4 })
    }

  }

  handleNoticeDelete(id: string) {
    CommonConfirmDialog.show({
      content: '是否确认删除此条消息？',
      confirm: () => {
        NoticeApis.deleteNotice(id)
          .then(async (res) => {
            if (res === 0) {
              this.getUIContext().getPromptAction().showToast({ message: '消息删除成功！' })
              this.isLoading = true
              this.list = await NoticeApis.getNoticeList(this.group!.type)
              this.isLoading = false
            }
          })
      },
    })
  }
}

@Extend(Text)
function titleStyle() {
  .fontWeight(FontWeight.Medium)
  .fontColor($r('app.color.font_color_level1'))
  .margin({
    top: $r('app.string.space_m'),
    bottom: $r('app.string.space_m'),
  })
}

@Extend(Text)
function contentStyle() {
  .fontSize(12)
  .fontColor($r('app.color.font_color_level2'))
}