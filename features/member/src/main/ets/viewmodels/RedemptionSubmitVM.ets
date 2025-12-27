import { routerStack, WindowUtil, resolveResourceToString } from 'lib_foundation';
import { UserApis, UserPointRedemptionSku } from 'lib_network';
import { getDefaultAddress } from 'module_address_manage';

@ObservedV2
export class RedemptionSubmitVM {
  @Trace
  customerAddress: string = '';
  @Trace
  customerName: string = resolveResourceToString($r('app.string.redemption_placeholder_customer_info'));
  @Trace
  customerPhone: string = '';
  @Trace
  product: UserPointRedemptionSku | undefined

  @Computed
  get displayAddress() {
    return this.customerAddress ? this.customerAddress : '';
  }

  @Computed
  get displayCustomerInfo() {
    if (!this.customerName && !this.customerPhone) {
      return resolveResourceToString($r('app.string.redemption_placeholder_customer_info'))
    }
    return this.customerName + ' ' + this.customerPhone;
  }

  init() {
    getDefaultAddress().then((res) => {
      if (res) {
        this.customerName = res.name;
        this.customerPhone = res.phone;
        this.customerAddress =
          res.province + res.city + res.district + res.street + res.detail;
      }
    });
  }

  async onSubmit() {
    if (!this.product) {
      return;
    }
    if (!this.customerAddress || !this.customerName || !this.customerPhone) {
      WindowUtil.toast(resolveResourceToString($r('app.string.toast_redemption_fill_info')))
      return;
    }
    const res = await UserApis.redeemPointsForProducts(this.product)
    if (res.code === 0) {
      WindowUtil.toast(resolveResourceToString($r('app.string.toast_redeem_success')))
      routerStack.pop(1)
    }
  }
}