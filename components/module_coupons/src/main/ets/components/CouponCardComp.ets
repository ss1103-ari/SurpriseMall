import { ReductionTypes, ScenarioStatus } from '../types/Types';
import { getReduceDays, getReduceDesc, getScenarioStatus } from '../utils/Service';
import { CommonConstants } from '../constants/Contants';
import { CouponItem } from '../network/types/responseTypes/GetCouponsResp';
import type { ResourceStr } from 'lib_foundation';
import { LanguageManager, resolveResourceToString } from 'lib_foundation';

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
  
  // 获取优惠券名称的国际化文本
  getCouponNameText(): ResourceStr {
    switch (this.coupon.couponName) {
      case '限时满减券':
        return $r('app.string.coupon_name_limited_time_discount');
      case '全场折扣券':
        return $r('app.string.coupon_name_store_wide_discount');
      case '新人专享券':
        return $r('app.string.coupon_name_new_user_exclusive');
      case '无门槛立减券':
        return $r('app.string.coupon_name_no_threshold_instant');
      case '生活用品券':
        return $r('app.string.coupon_name_daily_necessities');
      case '数码产品券':
        return $r('app.string.coupon_name_digital_products');
      case '服饰美妆券':
        return $r('app.string.coupon_name_fashion_beauty');
      case '食品生鲜券':
        return $r('app.string.coupon_name_food_fresh');
      case '家居家纺券':
        return $r('app.string.coupon_name_home_textiles');
      default:
        return this.coupon.couponName;
    }
  }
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

  private get statusText(): ResourceStr {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return $r('app.string.coupon_status_can_use');
      case ScenarioStatus.FUTURE_USE:
        return $r('app.string.coupon_status_not_started');
      case ScenarioStatus.LESS_FULL:
        return $r('app.string.coupon_status_below_threshold');
      case ScenarioStatus.HAS_USED:
        return $r('app.string.coupon_status_used');
      default:
        return $r('app.string.coupon_status_expired');
    }
  }

  private get statusColor(): ResourceColor {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return $r('app.color.color_brand_primary');
      case ScenarioStatus.FUTURE_USE:
        return $r('app.color.color_warning');
      case ScenarioStatus.LESS_FULL:
        return $r('app.color.color_warning');
      case ScenarioStatus.HAS_USED:
        return $r('app.color.color_text_tertiary');
      default:
        return $r('app.color.color_text_tertiary');
    }
  }

  private get toneSurface(): ResourceColor {
    return this.isAvailable ? $r('app.color.color_bg_surface_secondary') : $r('app.color.color_bg_page');
  }

  private get ruleLabel(): ResourceStr {
    if (this.coupon.amountRule.discountType === ReductionTypes.FULL_REDUCTION) {
      return $r('app.string.coupon_rule_full_reduction');
    }
    if (this.coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
      return $r('app.string.coupon_rule_discount');
    }
    return $r('app.string.coupon_rule_no_threshold');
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
              Text(this.getCouponNameText())
                .maxLines(1)
                .fontColor($r('app.color.color_text_primary'))
                .fontWeight(FontWeight.Medium)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              this.statusChip();
            }
            .alignItems(VerticalAlign.Center)
            .width('100%')

            Row({ space: 6 }) {
              this.ruleTag();
              Text(this.thresholdLabel())
                .fontColor($r('app.color.color_text_secondary'))
                .fontSize(12)
            }
            .width('100%')

            Row({ space: 4 }) {
              Text(this.formatCouponDateRange())
                .fontColor($r('app.color.color_text_secondary'))
                .fontSize(11)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')

            if (this.isOrder && (this._status === ScenarioStatus.FUTURE_USE || this._status === ScenarioStatus.LESS_FULL)) {
              Row({ space: 4 }) {
                Image($r('app.media.ic_icon_error')).width(14).height(14)
                Text(this._status === ScenarioStatus.LESS_FULL
                  ? $r('app.string.below_threshold', (Number(this.coupon.amountRule.fullAmount) - this.totalMoney).toFixed(2))
                  : $r('app.string.below_startTime', resolveResourceToString(getReduceDays(this.coupon))))
                  .rightReminderStyle()
              }
              .margin({ top: 2 })
            }
          }
        }.alignItems(VerticalAlign.Top)

        Row({ space: 10 }) {
          Text(getReduceDesc(this.coupon))
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          this.actionArea();
        }
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

  Divider().color($r('app.color.color_divider'))

        Row({ space: 6 }) {
          Text($r('app.string.coupon_usage_instructions'))
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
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
            Text() {
              Span($r('app.string.coupon_instruction_time_label'));
              Span(': ');
              Span(this.formatCouponDateRange());
            }.descTextStyle()
            Text() {
              Span($r('app.string.coupon_instruction_method_label'));
              Span(': ');
              Span(getReduceDesc(this.coupon));
            }.descTextStyle()
            Text(this.scenarioHint()).descTextStyle()
          }
          .padding({ left: 4, right: 4, top: 2 })
        }
      }
      .clip(true)
      .width(CommonConstants.FULL_WIDTH)
      .borderRadius(18)
      .backgroundColor($r('app.color.color_bg_card'))
      .padding({ left: 14, right: 14, top: 16, bottom: 12 })
  .shadow({ radius: 14, color: $r('app.color.color_shadow_medium'), offsetX: 0, offsetY: 6 })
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
          Text($r('app.string.coupon_unit_discount')).leftMainUnitStyle().margin({ top: 6 })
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
        .radioStyle({ checkedBackgroundColor: $r('app.color.color_brand_primary') })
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
        .fontColor($r('app.color.color_on_brand_primary'))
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

  private thresholdLabel(): ResourceStr {
    if (this.coupon.amountRule.discountType === ReductionTypes.FULL_REDUCTION) {
      const fullAmountYuan = Number(this.coupon.amountRule.fullAmount) / 100;
      return $r('app.string.coupon_threshold_full_amount', fullAmountYuan);
    }
    if (this.coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
      return $r('app.string.coupon_threshold_discount_designated');
    }
    return $r('app.string.coupon_threshold_no_threshold');
  }

  private scenarioHint(): ResourceStr {
    switch (this._status) {
      case ScenarioStatus.NOW_USE:
        return $r('app.string.coupon_hint_can_use');
      case ScenarioStatus.FUTURE_USE:
        return $r('app.string.coupon_hint_not_started');
      case ScenarioStatus.LESS_FULL:
        return $r('app.string.coupon_hint_below_threshold');
      case ScenarioStatus.HAS_USED:
        return $r('app.string.coupon_hint_used');
      default:
        return $r('app.string.coupon_hint_expired');
    }
  }

  private formatCouponDateRange(): string {
    const locale = LanguageManager.getInstance().getLocaleTag();
    const start = new Date(this.coupon.startTime + 'T00:00:00');
    const end = new Date(this.coupon.endTime + 'T23:59:59');
    if (isNaN(start.getTime()) || isNaN(end.getTime())) {
      return `${this.coupon.startTime} - ${this.coupon.endTime}`;
    }
    const formatter = new Intl.DateTimeFormat(locale ?? undefined, {
      year: 'numeric',
      month: '2-digit',
      day: '2-digit',
    });
    return formatter.format(start) + ' - ' + formatter.format(end);
  }
}

@Extend(Text)
function leftMainNumberStyle() {
  .fontWeight(FontWeight.Bold)
  .fontColor($r('app.color.color_brand_secondary'))
  .fontSize(28);
}

@Extend(Text)
function leftMainUnitStyle() {
  .fontColor($r('app.color.color_brand_secondary'))
  .fontSize(12);
}

@Extend(Text)
function leftSubStyle() {
  .fontColor($r('app.color.color_brand_secondary'))
  .fontSize(11)
  .lineHeight(14);
}

@Extend(Text)
function rightSubStyle() {
  .fontSize(12)
  .lineHeight(16)
  .fontColor($r('app.color.color_brand_secondary'));
}


@Extend(Text)
function rightReminderStyle() {
  .fontSize(11)
  .fontColor($r('app.color.color_brand_secondary'));
}

@Extend(Text)
function descTextStyle() {
  .fontSize(11)
  .fontColor($r('app.color.color_text_secondary'));
}
