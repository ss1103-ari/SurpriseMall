import { NoticeRouterMap } from '../commons/Enums';
import { MessageGroup } from '../commons/Types'
import { formatTimestamp } from '../commons/Utils';
import { NoticeApis } from '../https/Apis';
import { MOCK_MESSAGE_GROUP } from '../https/MockData';
import { LanguageManager, LanguageType, resolveResourceToString, ToastUtils, type ResourceStr } from 'lib_foundation';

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
      .id(this._languageKey.toString())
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
            normal: { .backgroundColor($r('app.color.color_overlay_transparent'))
            },
            pressed: { .backgroundColor($r('app.color.color_overlay_05'))
            },
          })
          .onClick(() => {
            this.stack.pop()
          })
      }
      Text($r('app.string.notice_center_title'))
        .fontSize($r('sys.float.Title_S'))
        .fontColor($r('app.color.color_text_primary'))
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
        .fontColor([$r('app.color.color_text_primary')])
    }
    .width(42)
    .height(42)
    .borderRadius(21)
  .backgroundColor($r('app.color.color_overlay_04'))
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      NoticeApis.changeAllNoticeReadStatus().then(async (res) => {
        if (res === 0) {
          await this.getMessageGroup()
          ToastUtils.show(resolveResourceToString($r('app.string.action_success')), this.getUIContext())
        }
      })
    })
  }

  @Builder
  buildHero() {
    Column({ space: 8 }) {
      Text($r('app.string.notice_center_inbox_overview'))
        .fontSize(14)
        .fontColor($r('app.color.color_notice_text_hint'))

      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text($r('app.string.notice_center_unread_messages'))
            .fontSize(12)
            .fontColor($r('app.color.color_notice_text_hint'))
          Text(`${this.unreadTotal}`)
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor($r('app.color.color_brand_primary'))
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 12 })
        .backgroundColor($r('app.color.color_notice_tag_bg'))
        .borderRadius(16)

        Column({ space: 4 }) {
          Text($r('app.string.notice_center_all_groups'))
            .fontSize(12)
            .fontColor($r('app.color.color_notice_text_hint'))
          Text(`${this.groups.length}`)
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.color_notice_text_title'))
        }
        .padding({ left: 14, right: 14, top: 12, bottom: 12 })
        .backgroundColor($r('app.color.color_bg_card'))
        .borderRadius(16)
        .shadow({ radius: 12, color: $r('app.color.color_notice_shadow_soft'), offsetX: 0, offsetY: 4 })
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
                  badgeColor: $r('app.color.color_brand_primary'),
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
                  Text(this.getGroupTitle(group))
                    .layoutWeight(1)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .fontWeight(FontWeight.Medium)
                  Text(formatTimestamp(group.latestTime))
                    .fontSize(12)
                    .fontColor($r('app.color.color_notice_text_hint'))
                }

                Text(group.latestContent)
                  .width('100%')
                  .fontSize(13)
                  .fontColor($r('app.color.color_notice_text_body'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .layoutWeight(1)

              SymbolGlyph($r('sys.symbol.chevron_right'))
                .fontSize(18)
                .fontColor([$r('app.color.color_text_secondary')])
            }
          }
          .padding({ left: 12, right: 12, top: 12, bottom: 12 })
          .backgroundColor($r('app.color.color_bg_card'))
          .borderRadius(16)
          .shadow({ radius: 10, color: $r('app.color.color_notice_shadow_medium'), offsetX: 0, offsetY: 4 })
          .onClick(() => {
            this.stack.pushPath({ name: NoticeRouterMap.NOTICE_LIST, param: group })
            NoticeApis.changeNoticeReadStatus(group.type)
          })
        }
      }, (group: MessageGroup) => group.type.toString() + JSON.stringify(group.title))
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
