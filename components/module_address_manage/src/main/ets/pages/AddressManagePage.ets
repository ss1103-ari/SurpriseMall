import { Context } from '../common/Context';
import { buildLoadingMask } from '../common/CommonBuilders';
import { IColor, IStyle, Operation, RouteMap, ViewModelState } from '../common/CommonConst';
import { AddressDTO } from '../model/AddressDTO';
import { AddressVM } from '../viewmodel/AddressVM';
import { ComponentContent } from '@kit.ArkUI';

@ComponentV2
struct AddressManagePage {
  @Param
  public ctx: Context = new Context();

  public aboutToAppear(): void {
    this.ctx.addressMgr.initialize();
  }

  @Computed
  private get totalCount(): number {
    return this.ctx.addressMgr.list.length;
  }

  @Computed
  private get defaultCount(): number {
    return this.ctx.addressMgr.list.filter(item => item.isDefault).length;
  }

  public build(): void {
    NavDestination() {
      Column() {
        Stack() {
          if (this.ctx.addressMgr.state === ViewModelState.READY) {
            this.buildMainContent();
          }
          if (this.ctx.addressMgr.isLoading) {
            buildLoadingMask();
          }
        }
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
      .justifyContent(FlexAlign.Start)
      .backgroundColor($r('app.color.color_bg_page'))
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
    }
    .title($r('app.string.page_address_manage_title'))
  }

  @Builder
  private buildMainContent(): void {
    Column() {
      this.buildHeroSection();

      Column() {
        if (this.ctx.addressMgr.list.length > 0) {
          List({ space: IStyle.CARD_GAP }) {
            ForEach(this.ctx.addressMgr.list, (address: AddressVM) => {
              ListItem() {
                this.buildAddressCard(address);
              }
            }, (item: AddressVM, index: number) => index + '__' + JSON.stringify(item))
          }
          .width('100%')
          .height('100%')
          .scrollBar(BarState.Off)
          .edgeEffect(EdgeEffect.Spring, { alwaysEnabled: true })
          .contentStartOffset(IStyle.CARD_GAP)
          .contentEndOffset(IStyle.CARD_GAP)
          .padding({ left: IStyle.CARD_GAP, right: IStyle.CARD_GAP })
        } else {
          Column({ space: 8 }) {
            Text($r('app.string.address_empty_title'))
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.color_text_primary'))
            Text($r('app.string.address_empty_desc'))
              .fontSize(12)
              .fontColor($r('app.color.color_text_secondary'))
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Center)
      .justifyContent(FlexAlign.Center)

      this.buildCreateAddressButton();
    }
    .height('100%')
  }

  @Builder
  private buildAddressCard(address: AddressVM): void {
    Column({ space: 14 }) {
      Row({ space: 10 }) {
        Column({ space: 8 }) {
          Text(address.title)
            .width('100%')
            .fontColor($r('app.color.color_text_primary'))
            .fontSize(16)
            .fontWeight(600)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(address.fullAddress)
            .width('100%')
            .fontColor($r('app.color.color_text_secondary'))
            .fontSize(13)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .lineHeight(18)
        }
        .layoutWeight(1)

        if (address.isDefault) {
          Text($r('app.string.label_default'))
            .fontSize(10)
            .fontColor($r('app.color.color_brand_primary'))
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor($r('app.color.color_overlay_08'))
            .borderRadius(12)
        }
      }

      Row() {
        Row() {
          Checkbox()
            .width(16)
            .height(16)
            .margin(0)
            .hitTestBehavior(HitTestMode.None)
            .selectedColor($r('app.color.color_brand_primary'))
            .shape(CheckBoxShape.CIRCLE)
            .select(address.isDefault)
          Text(address.isDefault ? $r('app.string.address_default_set') : $r('app.string.address_default_set_action'))
            .fontColor($r('app.color.color_text_primary'))
            .fontSize(12)
            .margin({ left: 8 })
        }
        .responseRegion([
          { x: 0, y: '-50%', width: '100%', height: '200%' },
          { x: -16, y: '-50%', width: 16, height: '200%' },
        ])
        .onClick(() => {
          const dto: AddressDTO = address.toDTO();
          dto.isDefault = !dto.isDefault;
          this.ctx.addressMgr.update(dto);
        })

        Row({ space: 12 }) {
          Row() {
            Text($r('app.string.action_delete'))
              .fontColor($r('app.color.color_text_secondary'))
              .fontSize(11)
          }
          .buttonStyle()
          .onClick(() => {
            const uiContext = this.getUIContext();
            const promptAction = uiContext.getPromptAction();
            const params: ParamsForDeleteDialog = new ParamsForDeleteDialog();
            const contentNode = new ComponentContent(uiContext, wrapBuilder(buildDeleteDialog), params);
            params.onClose = () => promptAction.closeCustomDialog(contentNode);
            params.onDelete = () => this.ctx.addressMgr.delete(address.id);
            promptAction.openCustomDialog(contentNode);
          })

          Row() {
            Text($r('app.string.action_edit'))
              .fontColor($r('app.color.color_text_secondary'))
              .fontSize(11)
          }
          .buttonStyle()
          .onClick(() => {
            this.ctx.editingAddressDTO = address.toDTO();
            this.ctx.operation = Operation.EDIT;
            this.ctx.navPathStack.pushPathByName(RouteMap.ADDRESS_EDIT_PAGE, this.ctx);
          })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .borderRadius(14)
    .backgroundColor($r('app.color.color_bg_card'))
    .padding(18)
    .shadow({ radius: 12, color: $r('app.color.color_shadow_medium'), offsetX: 0, offsetY: 6 })
    .onClick(() => {
      if (this.ctx.isSelectMode) {
        this.ctx.onSelect(address.toDTO());
        this.ctx.navPathStack.pop();
      }
    })
  }

  @Builder
  private buildCreateAddressButton(): void {
    Column() {
      Row() {
        Button($r('app.string.address_action_add_new'))
          .width('88%')
          .height(44)
          .fontWeight(600)
          .fontSize(15)
          .backgroundColor($r('app.color.color_brand_primary'))
          .borderRadius(12)
          .onClick(() => {
            this.ctx.editingAddressDTO = null;
            this.ctx.operation = Operation.CREATE;
            this.ctx.navPathStack.pushPathByName(RouteMap.ADDRESS_EDIT_PAGE, this.ctx);
          })
      }
      .width('100%')
      .height(64)
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Center)
    }
    .backgroundColor($r('app.color.color_bg_card'))
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
  }

  @Builder
  private buildHeroSection(): void {
    Row({ space: 12 }) {
      Column({ space: 6 }) {
        Text($r('app.string.page_address_manage_title'))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.color_text_primary'))
        Text($r('app.string.address_manage_subtitle'))
          .fontSize(12)
          .fontColor($r('app.color.color_text_secondary'))
      }
      .layoutWeight(1)

      Column({ space: 4 }) {
        Text($r('app.string.address_total_label')).fontSize(11).fontColor($r('app.color.color_text_secondary'))
        Text(`${this.totalCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_brand_primary'))
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.color_bg_card'))
      .borderRadius(12)
  .shadow({ radius: 10, color: $r('app.color.color_shadow_soft'), offsetX: 0, offsetY: 4 })

      Column({ space: 4 }) {
        Text($r('app.string.address_default_label')).fontSize(11).fontColor($r('app.color.color_text_secondary'))
        Text(`${this.defaultCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.color_text_primary'))
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor($r('app.color.color_bg_surface'))
      .borderRadius(12)
    }
    .width('100%')
    .padding({ left: IStyle.CARD_GAP, right: IStyle.CARD_GAP, top: IStyle.CARD_GAP, bottom: IStyle.CARD_GAP })
  }
}

@Builder
export function buildAddressManagePage(_: string, context: Context) {
  AddressManagePage({ ctx: context })
}

class ParamsForDeleteDialog {
  public onClose = () => {
  };
  public onDelete = () => {
  };
}

@Builder
function buildDeleteDialog(params: ParamsForDeleteDialog): void {
  Column() {
    Text($r('app.string.address_delete_confirm_title'))
      .fontSize(16)
      .fontColor($r('app.color.color_text_primary'))
      .fontWeight(600)
      .margin({ bottom: 8 })
    Row() {
      Button() {
        Text($r('app.string.action_cancel'))
          .fontColor($r('app.color.color_text_secondary'))
      }
      .width('50%')
      .height(40)
      .fontWeight(500)
      .type(ButtonType.Normal)
  .backgroundColor($r('app.color.color_overlay_transparent'))
      .onClick(() => params.onClose())

      Button() {
        Text($r('app.string.action_delete'))
          .fontColor($r('app.color.color_brand_primary'))
      }
      .width('50%')
      .height(40)
      .fontWeight(500)
      .type(ButtonType.Normal)
      .backgroundColor($r('app.color.color_overlay_transparent'))
      .onClick(() => {
        params.onClose();
        params.onDelete();
      })
    }
    .width('100%')
  }
  .width('90%')
  .padding(16)
  .justifyContent(FlexAlign.Start)
  .backgroundColor($r('app.color.color_bg_surface_secondary'))
  .borderRadius(24)
}

@Extend(Row)
function buttonStyle() {
  .borderWidth(1)
  .borderColor($r('app.color.color_overlay_08'))
  .borderRadius($r('app.string.border_radius_capsule'))
  .padding({
    left: 8,
    right: 8,
    top: 4,
    bottom: 4,
  })
}