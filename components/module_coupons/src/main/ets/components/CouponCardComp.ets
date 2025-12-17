import { ReductionTypes, ScenarioStatus } from '../types/Types';
import { getReduceDays, getReduceDesc, getScenarioStatus } from '../utils/Service';
import { CommonConstants } from '../constants/Contants';
import { CouponItem } from '../network/types/responseTypes/GetCouponsResp';

@ComponentV2
export struct CouponCardComp {
  /** 接收参数 **/
  // 优惠券信息
  @Require @Param coupon: CouponItem;
  // 是否来源订单页;
  @Param isOrder: boolean = false;
  // 订单总金额;
  @Param totalMoney: number = 0;
  // 已选择优惠券ID;
  @Param selectId: string = '';
  // 选中优惠券回调
  @Event clickCoupon: (coupon: CouponItem) => void;
  /** 本地参数 **/
  @Local showInstruction: boolean = false;
  private _status: ScenarioStatus = ScenarioStatus.NOW_USE;

  private get isAvailable(): boolean {
    return this._status === ScenarioStatus.NOW_USE;
  }

  private get cardOpacity(): number {
    if (this._status === ScenarioStatus.NOW_USE) {
      return 1;
    }
    if (this._status === ScenarioStatus.FUTURE_USE || this._status === ScenarioStatus.LESS_FULL) {
      return 0.9;
    }
    return 0.55;
  }

  private get statusText(): string {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return '可使用';
      case ScenarioStatus.FUTURE_USE:
        return '待开始';
      case ScenarioStatus.LESS_FULL:
        return '未达门槛';
      case ScenarioStatus.HAS_USED:
        return '已使用';
      default:
        return '已过期';
    }
  }

  private get statusColor(): string {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return '#FF4D8E';
      case ScenarioStatus.FUTURE_USE:
        return '#FFA96A';
      case ScenarioStatus.LESS_FULL:
        return '#FF9E4D';
      case ScenarioStatus.HAS_USED:
        return '#A7ABB9';
      default:
        return '#C4C6D1';
    }
  }

  private get toneSurface(): string {
    return this.isAvailable ? '#FFF1F6' : '#F5F6FA';
  }

  private get ruleLabel(): string {
    if (this.coupon.amountRule.discountType === ReductionTypes.FULL_REDUCTION) {
      return '满减';
    }
    if (this.coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
      return '折扣';
    }
    return '无门槛';
  }

  aboutToAppear() {
    this._status = getScenarioStatus(this.coupon, this.totalMoney);
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column({ space: 12 }) {
        Row({ space: 12 }) {
          this.amountBadge();

          Column({ space: 6 }) {
            Row({ space: 8 }) {
              Text(this.coupon.couponName)
                .maxLines(1)
                .fontColor($r('sys.color.font_primary'))
                .fontWeight(FontWeight.Medium)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              this.statusChip();
            }.alignItems(VerticalAlign.Center)

            Row({ space: 6 }) {
              this.ruleTag();
              Text(this.thresholdLabel())
                .fontColor('#8A8A9E')
                .fontSize(12)
            }

            Row({ space: 4 }) {
              Text(`${this.coupon.startTime} 00:00 - ${this.coupon.endTime} 23:59`)
                .fontColor('#A7ABB9')
                .fontSize(11)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }

            if (this.isOrder && (this._status === ScenarioStatus.FUTURE_USE || this._status === ScenarioStatus.LESS_FULL)) {
              Row({ space: 4 }) {
                Image($r('app.media.ic_icon_error')).width(14).height(14)
                Text(this._status === ScenarioStatus.LESS_FULL
                  ? $r('app.string.below_threshold', (Number(this.coupon.amountRule.fullAmount) - this.totalMoney).toFixed(2))
                  : $r('app.string.below_startTime', getReduceDays(this.coupon)))
                  .rightReminderStyle()
              }
              .margin({ top: 2 })
            }
          }
        }.alignItems(VerticalAlign.Top)

        Row({ space: 10 }) {
          Text(getReduceDesc(this.coupon))
            .fontSize(12)
            .fontColor('#6F7380')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          this.actionArea();
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        Divider().color('rgba(0,0,0,0.06)')

        Row({ space: 6 }) {
          Text('使用说明')
            .fontSize(12)
            .fontColor('#6F7380')
          Image(this.showInstruction ? $r('app.media.ic_up') : $r('app.media.ic_down'))
            .width(18)
            .height(18)
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)
        .onClick(() => {
          this.showInstruction = !this.showInstruction;
        })

        if (this.showInstruction) {
          Column({ space: 6 }) {
            Text(`优惠时间: ${this.coupon.startTime} 00:00 至 ${this.coupon.endTime} 23:59`).descTextStyle()
            Text(`优惠方式: ${getReduceDesc(this.coupon)}`).descTextStyle()
            Text(this.scenarioHint()).descTextStyle()
          }
          .padding({ left: 4, right: 4, top: 2 })
        }
      }
      .clip(true)
      .width(CommonConstants.FULL_WIDTH)
      .borderRadius(18)
      .backgroundColor($r('app.color.sys_background_white'))
      .padding({ left: 14, right: 14, top: 16, bottom: 12 })
      .shadow({ radius: 14, color: 'rgba(19,18,63,0.08)', offsetX: 0, offsetY: 6 })
      .opacity(this.cardOpacity)

      this.cornerStamp();
    }
    .width(CommonConstants.FULL_WIDTH)
  }

  @Builder
  amountBadge() {
    Column({ space: 4 }) {
      Row({ space: 4 }) {
        if (this.coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
          Text((Number(this.coupon.amountRule.discountCoefficient) * 10).toFixed(1)).leftMainNumberStyle()
          Text('折').leftMainUnitStyle().margin({ top: 6 })
        } else {
          Text($r('app.string.currency_symbol')).leftMainUnitStyle().margin({ top: 6 })
          Text(this.coupon.amountRule.discountAmount).leftMainNumberStyle()
        }
      }.alignItems(VerticalAlign.Bottom)

      Text(this.thresholdLabel())
        .leftSubStyle()
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width(108)
    .padding({ left: 12, right: 12, top: 12, bottom: 12 })
    .backgroundColor(this.toneSurface)
    .borderRadius(14)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  statusChip() {
    Text(this.statusText)
      .fontSize(11)
      .fontColor(this.statusColor)
      .padding({ left: 10, right: 10, top: 4, bottom: 4 })
      .backgroundColor(this.toneSurface)
      .borderRadius(14)
  }

  @Builder
  ruleTag() {
    Text(this.ruleLabel)
      .fontSize(11)
      .fontColor(this.statusColor)
      .padding({ left: 8, right: 8, top: 4, bottom: 4 })
      .backgroundColor(this.toneSurface)
      .borderRadius(12)
  }

  @Builder
  actionArea() {
    if (this.isOrder) {
      Radio({ value: '', group: 'radioGroup' })
        .checked(this.selectId === this.coupon.couponID)
        .radioStyle({ checkedBackgroundColor: $r('app.color.sys_brand_fuchsia') })
        .height(22)
        .width(22)
        .opacity(this._status === ScenarioStatus.NOW_USE ? 1 : 0.5)
        .onClick(() => {
          if (this._status === ScenarioStatus.NOW_USE) {
            this.clickCoupon(this.coupon);
          }
        })
    } else {
      Text($r('app.string.use_now'))
        .fontSize(14)
        .lineHeight(18)
        .fontColor($r('app.color.sys_background_white'))
        .borderRadius(10)
        .backgroundColor(this.statusColor)
        .opacity(this.isAvailable ? 1 : 0.55)
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .onClick(() => {
          if (this._status === ScenarioStatus.NOW_USE) {
            this.clickCoupon(this.coupon);
          }
        })
    }
  }

  @Builder
  cornerStamp() {
    if (this._status === ScenarioStatus.HAS_USED) {
      Image($r('app.media.ic_coupon_used')).width(48).position({ top: -24, right: -8 })
    } else if (this._status === ScenarioStatus.EXPIRE) {
      Image($r('app.media.ic_coupon_expired')).width(48).position({ top: -24, right: -8 })
    }
  }

  private thresholdLabel(): string {
    if (this.coupon.amountRule.discountType === ReductionTypes.FULL_REDUCTION) {
      return `满${Number(this.coupon.amountRule.fullAmount)}可用`;
    }
    if (this.coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
      return '指定商品折扣券';
    }
    return '无门槛立减';
  }

  private scenarioHint(): string {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return '当前满足使用条件，可直接抵扣。';
      case ScenarioStatus.FUTURE_USE:
        return '未到生效时间，生效后即可使用。';
      case ScenarioStatus.LESS_FULL:
        return '订单金额尚未满足门槛，凑单后可使用。';
      case ScenarioStatus.HAS_USED:
        return '该券已使用，感谢惠顾。';
      default:
        return '已过期，关注新的优惠券。';
    }
  }
}

@Extend(Text)
function leftMainNumberStyle() {
  .fontWeight(FontWeight.Bold)
  .fontColor($r('app.color.sys_brand_fuchsia'))
  .fontSize(28);
}

@Extend(Text)
function leftMainUnitStyle() {
  .fontColor($r('app.color.sys_brand_fuchsia'))
  .fontSize(12);
}

@Extend(Text)
function leftSubStyle() {
  .fontColor($r('app.color.sys_brand_fuchsia'))
  .fontSize(11)
  .lineHeight(14);
}

@Extend(Text)
function rightSubStyle() {
  .fontSize(12)
  .lineHeight(16)
  .fontColor($r('app.color.sys_brand_fuchsia'));
}


@Extend(Text)
function rightReminderStyle() {
  .fontSize(11)
  .fontColor($r('app.color.sys_brand_fuchsia'));
}

@Extend(Text)
function descTextStyle() {
  .fontSize(11)
  .fontColor($r('sys.color.font_secondary'));
}