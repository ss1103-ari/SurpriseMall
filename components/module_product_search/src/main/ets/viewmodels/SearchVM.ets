import { HistorySearchItem, HotSearchItem } from '../commons/Types';
import { ProductSearchApis } from '../https/Apis';
import type { ResourceStr } from 'lib_foundation';
import { resolveResourceToString } from 'lib_foundation';

@ObservedV2
export class SearchVM {
  @Trace
  isLoading: boolean = false;
  @Trace
  historyList: HistorySearchItem[] = [];
  @Trace
  guessLikeList: ResourceStr[] = [];
  @Trace
  hotSearchList: HotSearchItem[] = [];
  @Trace
  searchWords: string = '';
  uiContext: UIContext;

  constructor(uiContext: UIContext) {
    this.uiContext = uiContext;
  }

  async initData() {
    this.isLoading = true;
    const promises = [
      this.getHistoryList(),
      this.getGuessLikeList(),
      this.getHotSearchList(),
    ];
    Promise.all(promises).then(() => {
      this.isLoading = false;
    });
  }

  async getHistoryList() {
    this.historyList = await ProductSearchApis.getSearchHistoryList();
  }

  async getGuessLikeList() {
    this.guessLikeList = await ProductSearchApis.getGuessLikeList();
  }

  async getHotSearchList() {
    this.hotSearchList = await ProductSearchApis.getHotSearchList();
    this.hotSearchList.sort((a, b) => b.hotRate - a.hotRate);
  }

  async addHistoryList(value: string) {
    await ProductSearchApis.addSearchHistory(value);
    this.historyList = await ProductSearchApis.getSearchHistoryList();
  }

  async updateHistoryList(list: HistorySearchItem[]) {
    await ProductSearchApis.updateSearchHistoryList(list);
    this.historyList = await ProductSearchApis.getSearchHistoryList();
  }

  async submitSearch(keyword: ResourceStr | string, callback?: Callback<string>) {
    // 将ResourceStr转换为string
    const keywordStr = typeof keyword === 'string' ? keyword : resolveResourceToString(keyword);
    
    if (!keywordStr) {
      this.uiContext.getPromptAction().showToast({
        message: $r('app.string.search_toast_input_empty'),
      });
      return;
    }
    this.searchWords = keywordStr;
    callback?.(keywordStr);
    await ProductSearchApis.addSearchHistory(keywordStr);
    this.historyList = await ProductSearchApis.getSearchHistoryList();
  }
}
