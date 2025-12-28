import { iData, RouterMap, routerStack } from 'lib_foundation';
// import { CustomServiceSheet } from 'lib_widget';
// import { FeedbackRouteMap } from 'module_feedback';
import { NoticeRouterMap } from 'module_notice_center';
import { MainMenuOption, SubMenuOption } from '../commons/Enums';
import { MainMenuItem, SubMenuItem } from '../commons/Types';

export class ProfileUtil {
  public static readonly MAIN_MENU_LIST: MainMenuItem[] = [
    {
      type: MainMenuOption.COUPON,
      icon: $r('app.media.ic_mine_coupon'),
      label: $r('app.string.page_my_coupons_title'),
    },
    {
      type: MainMenuOption.COLLECTION,
      icon: $r('app.media.ic_mine_collection'),
      label: $r('app.string.profile_menu_collection'),
    },
    {
      type: MainMenuOption.MESSAGE,
      icon: $r('app.media.ic_mine_message'),
      label: $r('app.string.profile_menu_message'),
    },
    {
      type: MainMenuOption.ADDRESS,
      icon: $r('app.media.ic_mine_address'),
      label: $r('app.string.profile_menu_address'),
    },
  ];
  public static readonly SUB_MENU_LIST: SubMenuItem[] = [
    {
      type: SubMenuOption.VIEW_HISTORY,
      icon: $r('sys.symbol.arrow_counterclockwise_clock'),
      label: $r('app.string.profile_menu_view_history'),
    },
    // {
    //   type: SubMenuOption.FEEDBACK,
    //   icon: $r('sys.symbol.doc_plaintext_and_pencil'),
  //   label: $r('app.string.profile_menu_feedback'),
    // },
    // {
    //   type: SubMenuOption.CUSTOM_SERVICE,
    //   icon: $r('sys.symbol.service'),
  //   label: $r('app.string.profile_menu_contact_service'),
    // },
    {
      type: SubMenuOption.SETTINGS,
      icon: $r('sys.symbol.gearshape'),
      label: $r('app.string.page_setting_title'),
    },
  ];

  public static handleMainMenuClick(menu: MainMenuOption) {
    if (!iData.global.isLogin) {
      routerStack.pushPath({ name: RouterMap.USER_LOGIN });
      return;
    }

    switch (menu) {
      case MainMenuOption.COUPON:
        routerStack.pushPath({ name: RouterMap.USER_COUPON_PAGE });
        break;
      case MainMenuOption.COLLECTION:
        routerStack.pushPath({ name: RouterMap.USER_COLLECTION });
        break;
      case MainMenuOption.MESSAGE:
        routerStack.pushPath({ name: NoticeRouterMap.NOTICE_CENTER });
        break;
      default:
        break;
    }
  }

  public static handleSubMenuClick(menu: SubMenuOption) {
    switch (menu) {
      case SubMenuOption.VIEW_HISTORY:
        if (!iData.global.isLogin) {
          routerStack.pushPath({ name: RouterMap.USER_LOGIN });
          return;
        }
        routerStack.pushPath({ name: RouterMap.USER_VIEW_HISTORY });
        break;
      // case SubMenuOption.FEEDBACK:
      //   routerStack.pushPath({ name: FeedbackRouteMap.FeedbackSubmit });
      //   break;
      // case SubMenuOption.CUSTOM_SERVICE:
      //   CustomServiceSheet.show();
      //   break;
      case SubMenuOption.SETTINGS:
        // 强制定位：直接传字符串路由名，避免枚举值在某些构建/混淆场景下被替换。
        // 若此时依旧没有命中 [INLINE_MARK]，说明存在运行时路由覆盖/别名映射。
        routerStack.pushPathByName('SettingPage', null);
        break;
      default:
        break;
    }
  }
}
