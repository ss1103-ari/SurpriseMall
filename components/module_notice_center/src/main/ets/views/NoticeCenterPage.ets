import { NoticeRouterMap } from '../commons/Enums';
import { MessageGroup } from '../commons/Types'
import { formatTimestamp } from '../commons/Utils';
import { NoticeApis } from '../https/Apis';
import { MOCK_MESSAGE_GROUP } from '../https/MockData';

@Builder
export function buildNoticeCenterPage() {
  NoticeCenterPage()
}

@ComponentV2
export struct NoticeCenterPage {
  @Local
  groups: MessageGroup[] = MOCK_MESSAGE_GROUP
  @Local
  stack: NavPathStack = new NavPathStack()
  @Local
  loading:boolean = false

  @Computed
  get unreadTotal(): number {
    let total = 0;
    this.groups.forEach(item => total += item.unreadCount);
    return total;
  }

  build() {
    NavDestination() {
      Column() {
        this.buildHeader()
        this.buildHero()
        if(this.loading){
          LoadingProgress().width(32).height(32).layoutWeight(1)
        }else{
          this.buildMessageGroup()
        }
      }
      .layoutWeight(1)
    }
    .hideTitleBar(true)
    .padding({
      left: $r('app.string.space_l'),
      right: $r('app.string.space_l'),
    })
    .onReady((context) => {
      if (context.pathStack) {
        this.stack = context.pathStack;
      }
    })
    .onShown(()=>{
      this.getMessageGroup()
    })
  }

  @Builder
  buildHeader() {
    Row({ space: 12 }) {
      if (this.stack?.size?.()) {
        Image($r('app.media.ic_back'))
          .width(40)
          .height(40)
          .aspectRatio(1)
          .draggable(false)
          .margin({ right: $r('app.string.space_s') })
          .borderRadius($r('app.string.border_radius_capsule'))
          .stateStyles({
            normal: { .backgroundColor($r('app.color.background_color_transparent'))
            },
            pressed: { .backgroundColor($r('sys.color.interactive_pressed'))
            },
          })
          .onClick(() => {
            this.stack.pop()
          })
      }
      Text('消息通知')
        .fontSize($r('sys.float.Title_S'))
        .fontColor($r('app.color.font_color_level1'))
        .fontWeight(FontWeight.Bold)
      Blank()
      this.buildClearAll()
    }
    .width('100%')
  }

  @Builder
  buildClearAll() {
    Row() {
      SymbolGlyph($r('sys.symbol.clean'))
        .fontSize(22)
        .fontColor([$r('sys.color.font_primary')])
    }
    .width(42)
    .height(42)
    .borderRadius(21)
    .backgroundColor('rgba(0,0,0,0.04)')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      NoticeApis.changeAllNoticeReadStatus().then(async (res) => {
        if (res === 0) {
          await this.getMessageGroup()
          this.getUIContext().getPromptAction().showToast({
            message: '操作成功',
          })
        }
      })
    })
  }

  @Builder
  buildHero() {
    Column({ space: 8 }) {
      Text('收件箱概览')
        .fontSize(14)
        .fontColor('#8A8A9E')

      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text('未读消息')
            .fontSize(12)
            .fontColor('#8A8A9E')
          Text(`${this.unreadTotal}`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.theme_color'))
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 12 })
        .backgroundColor('rgba(255,77,142,0.08)')
        .borderRadius(16)

        Column({ space: 4 }) {
          Text('全部分组')
            .fontSize(12)
            .fontColor('#8A8A9E')
          Text(`${this.groups.length}`)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#2C2F36')
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 12 })
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({ radius: 12, color: 'rgba(0,0,0,0.04)', offsetX: 0, offsetY: 4 })
      }
    }
    .padding({ top: 12, bottom: 4 })
  }

  @Builder
  buildMessageGroup() {
    List({ space: 12 }) {
      ForEach(this.groups, (group: MessageGroup) => {
        ListItem() {
          Column({ space: 8 }) {
            Row({ space: 12 }) {
              Badge({
                count: group.unreadCount,
                style: {
                  badgeSize: 16,
                  badgeColor: $r('app.color.theme_color'),
                  fontWeight: FontWeight.Medium,
                  fontSize: 10,
                },
                position: BadgePosition.RightTop,
              }) {
                Image(group.icon)
                  .width(52)
                  .height(52)
                  .borderRadius(16)
              }

              Column({ space: 6 }) {
                Row({ space: 6 }) {
                  Text(group.title)
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .fontWeight(FontWeight.Medium)
                  Text(formatTimestamp(group.latestTime))
                    .fontSize(12)
                    .fontColor('#8A8A9E')
                }

                Text(group.latestContent)
                  .width('100%')
                  .fontSize(13)
                  .fontColor('#4B4F59')
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)

              SymbolGlyph($r('sys.symbol.chevron_right'))
                .fontSize(18)
                .fontColor([$r('sys.color.font_secondary')])
            }
          }
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .backgroundColor($r('app.color.background_color_white'))
          .borderRadius(16)
          .shadow({ radius: 10, color: 'rgba(0,0,0,0.06)', offsetX: 0, offsetY: 4 })
          .onClick(() => {
            this.stack.pushPath({ name: NoticeRouterMap.NOTICE_LIST, param: group })
            NoticeApis.changeNoticeReadStatus(group.type)
          })
        }
      }, (group: MessageGroup) => group.type + group.title)
    }
    .scrollBar(BarState.Off)
    .padding({ top: 12, bottom: 12 })
  }

  async getMessageGroup() {
    this.loading = true
    const res = await NoticeApis.getNoticeGroups()
    if (res.length) {
      this.groups = res;
    }
    this.loading = false;
  }
}