import { Https } from '../network/apis/HttpRequestApi';
import { CouponItem } from '../network/types/responseTypes/GetCouponsResp';
import { getCouponsMock1, getCouponsMock2 } from '../network/mocks/mockData/GetCoupons';
import {
  CouponStatus,
  ReductionTypes,
  ScenarioStatus,
  VerificationStatus,
} from '../types/Types';
import type { ResourceStr } from 'lib_foundation';

/**
 * 获取优惠减免金额
 */
export function getReduceAmount(coupon: CouponItem, orderMoney: number) {
  const precision = 1000;
  if (coupon.amountRule.discountType === ReductionTypes.DISCOUNT_REDUCTION) {
    return (
      ((1 * precision -
        Number(coupon.amountRule.discountCoefficient) * precision) *
        orderMoney) /
      precision
    );
  }
  return Number(coupon.amountRule.discountAmount);
}

/**
 * 获取减免方式说明
 */
export function getReduceDesc(coupon: CouponItem): ResourceStr {
  switch (coupon.amountRule.discountType) {
    case ReductionTypes.FULL_REDUCTION:
      return $r('app.string.coupon_reduce_desc_full_reduction');
    case ReductionTypes.DIRECT_REDUCTION:
      return $r('app.string.coupon_reduce_desc_direct_reduction');
    case ReductionTypes.DISCOUNT_REDUCTION:
      return $r('app.string.coupon_reduce_desc_discount_reduction');
    default:
      return '';
  }
}

/**
 * 获取距离优惠日天数
 */
export function getReduceDays(coupon: CouponItem): ResourceStr {
  const currentDate = new Date();
  const targetDate = new Date(coupon.startTime);
  const timeDifference = targetDate.getTime() - currentDate.getTime();
  const daysDifference = Math.ceil(timeDifference / (1000 * 3600 * 24));
  if (daysDifference < 7) {
    return $r('app.string.time_unit_days', daysDifference);
  } else if (daysDifference < 30) {
    const weeks = Math.floor(daysDifference / 7);
    return $r('app.string.time_unit_weeks', weeks);
  } else if (daysDifference < 365) {
    const months = Math.floor(daysDifference / 30);
    return $r('app.string.time_unit_months', months);
  } else {
    const years = Math.floor(daysDifference / 365);
    return $r('app.string.time_unit_years', years);
  }
}

/**
 * 获取对用户可见的全部优惠券
 * 1.生效
 * 2.失效且已被使用/核销
 */
export async function getCouponList(): Promise<CouponItem[]> {
  try {
    const res1 = await Https.getCoupons({
      userId: 'xxx',
      status: CouponStatus.effective,
    });
    const res2 = await Https.getCoupons({
      userId: 'xxx',
      status: CouponStatus.lapsed,
      couponStatus: VerificationStatus.CANCEL,
    });
    const list = (res1.code === 0 ? res1.data.couponsList : []).concat(
      res2.code === 0 ? res2.data.couponsList : [],
    );
    if (list.length) {
      return list;
    }
  } catch (err) {
    console.error('[Coupons] getCouponList failed: ' + JSON.stringify(err));
  }
  return (getCouponsMock1.data.couponsList || []).concat(getCouponsMock2.data.couponsList || []);
}

/**
 * 获取优惠券场景状态
 */
export function getScenarioStatus(coupon: CouponItem, orderMoney: number) {
  if (coupon.offsetInfo) {
    return ScenarioStatus.HAS_USED;
  }
  const start = new Date(coupon.startTime + ' 0:0:0').getTime();
  const end = new Date(coupon.endTime + ' 23:59:59').getTime();
  const now = new Date().getTime();
  if (end < now) {
    return ScenarioStatus.EXPIRE;
  }
  if (now < start) {
    return ScenarioStatus.FUTURE_USE;
  }
  if (orderMoney < Number(coupon.amountRule.fullAmount)) {
    return ScenarioStatus.LESS_FULL;
  }
  return ScenarioStatus.NOW_USE;
}
