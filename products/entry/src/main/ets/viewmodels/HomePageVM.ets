import { BusinessError } from '@kit.BasicServicesKit';
import { fileIo } from '@kit.CoreFileKit';
import { subjectSegmentation } from '@kit.CoreVisionKit';
import { image } from '@kit.ImageKit';
import {
  LoadingStatus,
  routerStack,
  RouterMap,
  GlobalStateMgr,
  iData,
  Logger,
  WindowUtil,
  BreakpointSystem,
  BreakpointTypeEnum,
  type ResourceStr,
  resolveResourceToString,
} from 'lib_foundation';
import { CategoryItem, HomeApis } from 'lib_network';
import { LoneTakeAnimationsTransition, LongTakeTransitionParam } from 'module_transition';

const TAG: string = '[HomePageVM]';

@ObservedV2
export class HomePageVM {
  public readonly global: GlobalStateMgr = iData.global;
  @Trace
  public loadingStatus: LoadingStatus = LoadingStatus.LOADING;
  @Trace
  public refreshStatus: RefreshStatus = RefreshStatus.Inactive;
  @Trace
  public isRefreshing: boolean = false;
  @Trace
  categoryList: CategoryItem[] = [];
  @Trace
  searchList: ResourceStr[] = [];
  @Trace
  currentSearchStr: ResourceStr = '';

  @Computed
  get isTablet() {
    return BreakpointSystem.currentBreakpoint.value === BreakpointTypeEnum.LG
  }

  public onRefreshStateChange(state: RefreshStatus): void {
    this.refreshStatus = state;
    if (state === RefreshStatus.Refresh) {
      this.loadHomePage();
    }
  }

  public async loadHomePage(): Promise<void> {
    this.loadingStatus = LoadingStatus.LOADING;
    try {
      const res = await HomeApis.getHomeConfig();
      if (res.code === 0) {
        this.categoryList = res.categoryList;
        this.searchList = res.searchList;
        this.currentSearchStr = res.searchList[0];
        this.loadingStatus = LoadingStatus.SUCCESS;
      }
    } catch (e) {
      this.loadingStatus = LoadingStatus.FAIL;
    }
    this.isRefreshing = false;
  }

  public jumpToCategoryPage(id: string) {
    routerStack.pushPathByName(RouterMap.PRODUCT_CATEGORY, id);
  }

  public jumpToSearchPage(uiContext: UIContext, snapShotComponentId: string) {
    let longTakeTransitionParam: LongTakeTransitionParam | undefined =
      LoneTakeAnimationsTransition.generateLongTakeParam(uiContext, snapShotComponentId, 9);
    const param: Record<string, Object | undefined> = {
      'snapShotId': snapShotComponentId,
      'longTakeTransitionParam': longTakeTransitionParam,
      'defaultSearch': this.currentSearchStr,
    };
    routerStack.pushPath({
      name: RouterMap.PRODUCT_SEARCH,
      param,
    });
  }

  private _getSegmentationImage(pixelMap: PixelMap) {
    if (!pixelMap) {
      return;
    }
    let visionInfo: subjectSegmentation.VisionInfo = {
      pixelMap,
    };
    let config: subjectSegmentation.SegmentationConfig = {
      maxCount: 1,
      enableSubjectDetails: true,
      enableSubjectForegroundImage: true,
    };
    subjectSegmentation
      .doSegmentation(visionInfo, config)
      .then((data: subjectSegmentation.SegmentationResult) => {
        if (data.fullSubject && data.fullSubject.foregroundImage) {
          const segmentedImage = data.fullSubject.foregroundImage;
          routerStack.pushPath({
            name: RouterMap.PRODUCT_SEARCH_RESULTS,
            param: segmentedImage,
          });
        } else {
          Logger.warn(TAG, 'No foreground image in segmentation result');
          WindowUtil.toast(resolveResourceToString($r('app.string.toast_image_subject_not_found')))
        }
      })
      .catch((error: BusinessError) => {
        Logger.error(
          TAG,
          `Image segmentation failed errCode: ${error.code}, errMessage: ${error.message}`,
        );
        WindowUtil.toast(resolveResourceToString($r('app.string.toast_image_subject_not_found')))
      });
  }

  private _readFileToPixelMap(uri: string): Promise<image.PixelMap | undefined> {
    return new Promise((resolve, reject) => {
      let file: fileIo.File | undefined = undefined;
      try {
        file = fileIo.openSync(uri, fileIo.OpenMode.READ_ONLY);
        const imageSource: image.ImageSource = image.createImageSource(file.fd);
        const pixelMap: image.PixelMap = imageSource.createPixelMapSync();
        resolve(pixelMap);
      } catch (e) {
        reject(e);
      } finally {
        if (file) {
          fileIo.closeSync(file);
        }
      }
    });
  }
}
