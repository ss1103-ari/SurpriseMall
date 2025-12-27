import { WindowUtil, resolveResourceToString } from 'lib_foundation'
import { ProductApis, ProductCardItem } from 'lib_network'
import { CommonConfirmDialog, NavTitleBar } from 'lib_widget'
import { ProductList } from '../components/ProductList'

@Builder
export function buildMyCollectionPage() {
  MyCollectionPage()
}

@Entry
@ComponentV2
export struct MyCollectionPage {
  @Local
  productList: ProductCardItem[] = []
  @Local
  curPage: number = 1
  @Local
  isFinal: boolean = false;
  @Local
  isEdit: boolean = false
  @Local
  isLoading: boolean = false;

  build() {
    NavDestination() {
      NavTitleBar({
        title: $r('app.string.my_collection_title'),
      }) {
        Blank()
        Button(this.isEdit ? $r('app.string.action_exit_edit') : $r('app.string.action_edit'))
          .backgroundColor($r('app.color.color_bg_card'))
          .fontColor($r('app.color.color_text_primary'))
          .onClick(() => {
            this.isEdit = !this.isEdit
          })
      }

      ProductList({
        productList: this.productList,
        isEdit: this.isEdit,
        isLoading: this.isLoading,
        onReachEnd: async () => {
          await this.getCollectionList()
        },
        handleDelete: (list: string[]) => {
          CommonConfirmDialog.show({
            content: $r('app.string.my_collection_cancel_confirm'),
            confirm: () => {
              ProductApis.cancelCollectProduct(list).then((res) => {
                if (res.code === 0) {
                  WindowUtil.toast(resolveResourceToString($r('app.string.my_collection_cancel_success')))
                  this.isEdit = false;
                  this.refresh()
                }
              })
            },
          })
        },
      })
    }
    .hideTitleBar(true)
    .backgroundColor($r('app.color.color_bg_page'))
    .onShown(() => {
      this.refresh()
    })
  }

  async refresh() {
    this.productList = []
    this.curPage = 1;
    this.isFinal = false;
    this.getCollectionList()
  }

  async getCollectionList() {
    if (this.isFinal || this.isLoading) {
      return;
    }
    this.isLoading = true
    const res = await ProductApis.getCollectedProductList({ curPage: this.curPage })
    if (res.code === 0) {
      this.productList.push(...res.list)
      this.isFinal = res.isFinal;
    }
    if (!this.isFinal) {
      this.curPage++;
    }
    this.isLoading = false;
  }
}