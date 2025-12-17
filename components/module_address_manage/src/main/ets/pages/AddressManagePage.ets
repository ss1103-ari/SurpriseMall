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
      .backgroundColor(IColor.BACKGROUND)
      .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
    }
    .title('收货地址')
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
            Text('暂无收货地址')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(IColor.BLACK_TRANSPARENT_90)
            Text('添加一个常用地址，结算时即可一键选择')
              .fontSize(12)
              .fontColor(IColor.BLACK_TRANSPARENT_60)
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
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Column({ space: 6 }) {
          Text(address.title)
            .width('100%')
            .fontColor(IColor.BLACK_TRANSPARENT_90)
            .fontSize(15)
            .fontWeight(600)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(address.fullAddress)
            .width('100%')
            .fontColor(IColor.BLACK_TRANSPARENT_60)
            .fontSize(12)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .lineHeight(16)
        }
        .layoutWeight(1)

        if (address.isDefault) {
          Text('默认')
            .fontSize(10)
            .fontColor(IColor.THEME_PRIMARY)
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor('#1AE64566')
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
            .selectedColor(IColor.THEME_PRIMARY)
            .shape(CheckBoxShape.CIRCLE)
            .select(address.isDefault)
          Text(address.isDefault ? '已设为默认' : '设为默认')
            .fontColor($r('sys.color.font_primary'))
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
            Text('删除')
              .fontColor(IColor.BLACK_TRANSPARENT_60)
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
            Text('编辑')
              .fontColor(IColor.BLACK_TRANSPARENT_60)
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
    .backgroundColor(IColor.WHITE)
    .padding(16)
    .shadow({ radius: 12, color: IColor.BLACK_TRANSPARENT_5, offsetX: 0, offsetY: 6 })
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
        Button('添加新地址')
          .width('88%')
          .height(44)
          .fontWeight(600)
          .fontSize(15)
          .backgroundColor(IColor.THEME_PRIMARY)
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
    .backgroundColor(IColor.WHITE)
    .expandSafeArea([SafeAreaType.SYSTEM, SafeAreaType.CUTOUT], [SafeAreaEdge.BOTTOM, SafeAreaEdge.TOP])
  }

  @Builder
  private buildHeroSection(): void {
    Row({ space: 12 }) {
      Column({ space: 6 }) {
        Text('地址管理')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(IColor.BLACK_TRANSPARENT_90)
        Text('常用地址一目了然')
          .fontSize(12)
          .fontColor(IColor.BLACK_TRANSPARENT_60)
      }
      .layoutWeight(1)

      Column({ space: 4 }) {
        Text('地址数').fontSize(11).fontColor(IColor.BLACK_TRANSPARENT_60)
        Text(`${this.totalCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(IColor.THEME_PRIMARY)
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor(IColor.WHITE)
      .borderRadius(12)
      .shadow({ radius: 10, color: IColor.BLACK_TRANSPARENT_5, offsetX: 0, offsetY: 4 })

      Column({ space: 4 }) {
        Text('默认地址').fontSize(11).fontColor(IColor.BLACK_TRANSPARENT_60)
        Text(`${this.defaultCount}`)
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .fontColor(IColor.BLACK_TRANSPARENT_90)
      }
      .padding({ left: 12, right: 12, top: 10, bottom: 10 })
      .backgroundColor('#FFF7F7F9')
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
    Text('确定要删除地址吗？')
      .fontSize(16)
      .fontColor(IColor.BLACK_TRANSPARENT_90)
      .fontWeight(600)
      .margin({ bottom: 8 })
    Row() {
      Button() {
        Text('取消')
          .fontColor(IColor.BLACK_TRANSPARENT_60)
      }
      .width('50%')
      .height(40)
      .fontWeight(500)
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => params.onClose())

      Button() {
        Text('删除')
          .fontColor(IColor.THEME_PRIMARY)
      }
      .width('50%')
      .height(40)
      .fontWeight(500)
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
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
  .backgroundColor(IColor.GRAY_LIGHT_TRANSPARENT_85)
  .borderRadius(24)
}

@Extend(Row)
function buttonStyle() {
  .borderWidth(1)
  .borderColor('#99000000')
  .borderRadius($r('app.string.border_radius_capsule'))
  .padding({
    left: 8,
    right: 8,
    top: 4,
    bottom: 4,
  })
}