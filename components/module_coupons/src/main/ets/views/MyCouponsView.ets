import { CouponCardComp } from '../components/CouponCardComp';
import { TabComp } from '../components/TabComp';
import { CommonConstants, MY_TAB_BAR } from '../constants/Contants';
import { CouponItem } from '../network/types/responseTypes/GetCouponsResp';
import { ScenarioStatus } from '../types/Types';
import { getCouponList, getScenarioStatus } from '../utils/Service';
import { Coupons } from './SelectCouponsView';
import { window } from '@kit.ArkUI';
import { FullLoading } from '../utils/FullLoading';
import { WindowUtil } from '../utils/WindowUtil';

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
      `全部 (${this.stats.total})`,
      `待使用 (${this.stats.canUse})`,
      `已使用 (${this.stats.used})`,
      `已过期 (${this.stats.expired})`,
    ];
  }

  async aboutToAppear() {
    if (!Coupons.uiContext) {
      let windowClass: window.Window = await window.getLastWindow(getContext());
      let uiContext = windowClass.getUIContext();
      Coupons.uiContext = uiContext;
      FullLoading.init(uiContext);
      WindowUtil.init(windowClass);
    }
    const res = await getCouponList();
    this.myCouponsAll = res;
  }

  build() {
    Column({ space: 12 }) {
      this.heroSection();

      TabComp({
        tabBar: this.tabBarWithCounts,
        space: 28,
        index: this._currentIndex,
        activeColor: $r('app.color.sys_brand_fuchsia'),
        frozenColor: '#8A8A9E',
        tabBarBgColor: '#F7F8FB',
        tabContentBgColor: '#F7F8FB',
        contentUi: (index: number) => {
          this.tabContentBuilder(index);
        },
      })
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(CommonConstants.FULL_HEIGHT)
    .backgroundColor('#F7F8FB')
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
        Text('我的优惠券')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor($r('app.color.sys_brand_fuchsia'))

        if (this.stats.total > 0) {
          Text(`${this.stats.total} 张在册`)
            .fontSize(12)
            .fontColor('#8A8A9E')
            .margin({ top: 6 })
        }
      }

      Row({ space: 10 }) {
        this.statBadge('待使用', this.stats.canUse, '#FF4D8E');
        this.statBadge('已使用', this.stats.used, '#8A8A9E');
        this.statBadge('已过期', this.stats.expired, '#C4C6D1');
      }
    }
    .padding({ left: 16, right: 16, top: 16, bottom: 16 })
    .margin({ left: 12, right: 12 })
    .backgroundColor('#FFF1F6')
    .borderRadius(16)
    .shadow({ radius: 12, color: 'rgba(255,77,142,0.14)', offsetX: 0, offsetY: 6 })
  }

  @Builder
  statBadge(label: string, value: number, color: ResourceColor) {
    Column({ space: 4 }) {
      Text(label)
        .fontSize(12)
        .fontColor('#8A8A9E')
      Text(`${value}`)
        .fontSize(20)
        .fontWeight(FontWeight.Medium)
        .fontColor(color)
    }
    .padding({ left: 12, right: 12, top: 10, bottom: 10 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({ radius: 10, color: 'rgba(0,0,0,0.04)', offsetX: 0, offsetY: 4 })
  }

  @Builder
  emptyStateBuilder() {
    Column({ space: 8 }) {
      Text('这里暂时没有优惠券')
        .fontColor('#8A8A9E')
        .fontSize(14)
      Text('去活动页看看有没有新的福利吧')
        .fontColor('#C4C6D1')
        .fontSize(12)
    }
    .width(CommonConstants.FULL_WIDTH)
    .height(CommonConstants.FULL_HEIGHT)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}