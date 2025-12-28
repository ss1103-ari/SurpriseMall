import { CouponCardComp } from '../components/CouponCardComp';
import { TabComp } from '../components/TabComp';
import { CommonConstants } from '../constants/Contants';
import { CouponItem } from '../network/types/responseTypes/GetCouponsResp';
import { ScenarioStatus } from '../types/Types';
import { getCouponList, getScenarioStatus } from '../utils/Service';
import { Coupons } from './SelectCouponsView';
import { window } from '@kit.ArkUI';
import { FullLoading } from '../utils/FullLoading';
import { WindowUtil } from '../utils/WindowUtil';
import type { ResourceStr } from 'lib_foundation'
import { resolveResourceToString } from 'lib_foundation'

interface CouponStats {
  total: number;
  canUse: number;
  used: number;
  expired: number;
}

@ComponentV2
export struct MyCouponsView {
  @Local myCouponsAll: CouponItem[] = [];
  @Event useNow: (couponId: string) => void;
  private _currentIndex: number = 0;

  @Computed
  get contentData() {
    const data: CouponItem[][] = [[], [], [], []];
    this.myCouponsAll.forEach(item => {
      const status = getScenarioStatus(item, 0);
      if (status === ScenarioStatus.EXPIRE) {
        data[3].push(item);
      } else if (status === ScenarioStatus.HAS_USED) {
        data[2].push(item);
      } else {
        data[1].push(item);
      }
    });
    data[0] = [...data[1], ...data[2], ...data[3]];
    return data;
  }

  @Computed
  get stats(): CouponStats {
    const stats: CouponStats = {
      total: this.myCouponsAll.length,
      canUse: this.contentData[1].length,
      used: this.contentData[2].length,
      expired: this.contentData[3].length,
    };
    return stats;
  }

  @Computed
  get tabBarWithCounts(): string[] {
    // 按顺序: 全部 / 待使用 / 已使用 / 已过期
    return [
      `${resolveResourceToString($r('app.string.coupons_tab_all'))} (${this.stats.total})`,
      `${resolveResourceToString($r('app.string.coupons_tab_can_use'))} (${this.stats.canUse})`,
      `${resolveResourceToString($r('app.string.coupons_tab_used'))} (${this.stats.used})`,
      `${resolveResourceToString($r('app.string.coupons_tab_expired'))} (${this.stats.expired})`,
    ];
  }

  async aboutToAppear() {
    try {
      if (!Coupons.uiContext) {
        let windowClass: window.Window = await window.getLastWindow(getContext());
        let uiContext = windowClass.getUIContext();
        Coupons.uiContext = uiContext;
        FullLoading.init(uiContext);
        WindowUtil.init(windowClass);
      }
      const res = await getCouponList();
      this.myCouponsAll = res;
    } catch (err) {
      this.myCouponsAll = [];
      console.error('[MyCouponsView] aboutToAppear error: ' + JSON.stringify(err));
    }
  }

  build() {
    Column({ space: 12 }) {
      this.heroSection();

      TabComp({
        tabBar: this.tabBarWithCounts,
        space: 28,
        index: this._currentIndex,
        activeColor: $r('app.color.sys_brand_fuchsia'),
        frozenColor: $r('app.color.color_text_secondary'),
        tabBarBgColor: $r('app.color.color_bg_page'),
        tabContentBgColor: $r('app.color.color_bg_page'),
        contentUi: (index: number) => {
          this.tabContentBuilder(index);
        },
      })
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(CommonConstants.FULL_HEIGHT)
    .backgroundColor($r('app.color.color_bg_page'))
    .padding({ top: 12, bottom: 12 })
  }

  @Builder
  tabContentBuilder(index: number) {
    if (!this.contentData[index].length) {
      this.emptyStateBuilder();
    } else {
      List({ space: 12 }) {
        ForEach(this.contentData[index], (item: CouponItem) => {
          ListItem() {
            CouponCardComp({
              coupon: item,
              clickCoupon: coupon => this.useNow(coupon.couponID),
            })
          }
          .padding({ left: 2, right: 2 })
        }, (item: CouponItem, index) => JSON.stringify(item) + '_' + index)
      }
      .width(CommonConstants.FULL_WIDTH)
      .height(CommonConstants.FULL_HEIGHT)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
      .align(Alignment.Top)
      .padding({ left: $r('app.string.padding_12'), right: $r('app.string.padding_12'), bottom: 12 })
    }
  }

  @Builder
  heroSection() {
    Column({ space: 10 }) {
      Row({ space: 8 }) {
        Text($r('app.string.page_my_coupons_title'))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.sys_brand_fuchsia'))

        if (this.stats.total > 0) {
          Text($r('app.string.coupons_total_in_record', this.stats.total))
            .fontSize(12)
            .fontColor($r('app.color.color_text_secondary'))
            .margin({ top: 6 })
        }
      }

      Row({ space: 10 }) {
        this.statBadge($r('app.string.coupons_tab_can_use'), 7, $r('app.color.color_brand_primary'));
        this.statBadge($r('app.string.coupons_tab_used'), 6, $r('app.color.color_text_secondary'));
        this.statBadge($r('app.string.coupons_tab_expired'), 3, $r('app.color.color_text_tertiary'));
      }
    }
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .margin({ left: 12, right: 12 })
    .backgroundColor($r('app.color.color_bg_surface_secondary'))
    .borderRadius(16)
    .shadow({ radius: 12, color: $r('app.color.color_shadow_medium'), offsetX: 0, offsetY: 6 })
  }

  @Builder
  statBadge(label: ResourceStr, value: number, color: ResourceColor) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.color_text_secondary'))
      Text(`${value}`)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(color)
    }
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor($r('app.color.color_bg_card'))
    .borderRadius(12)
    .shadow({ radius: 10, color: $r('app.color.color_shadow_soft'), offsetX: 0, offsetY: 4 })
  }

  @Builder
  emptyStateBuilder() {
    Column({ space: 8 }) {
      Text($r('app.string.coupons_empty_title'))
        .fontColor($r('app.color.color_text_secondary'))
        .fontSize(14)
      Text($r('app.string.coupons_empty_desc'))
        .fontColor($r('app.color.color_text_tertiary'))
        .fontSize(12)
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(CommonConstants.FULL_HEIGHT)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
