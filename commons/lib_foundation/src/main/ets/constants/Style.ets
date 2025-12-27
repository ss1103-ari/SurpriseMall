export class Style {
  // 底部导航栏高度
  public static readonly BOTTOM_NAV_HEIGHT: number = 48;
  // 底部导航栏模糊选项 (开启模糊时生效)
  public static readonly BOTTOM_NAV_BLUR_STYLE_OPTION: BackgroundBlurStyleOptions =
    { scale: 0.9 };
  // 元服务胶囊高度
  public static readonly MENU_BAR_HEIGHT: number = 36;
  // 元服务胶囊宽度
  public static readonly MENU_BAR_WIDTH: number = 80.92;
  // 元服务胶囊边框宽度
  public static readonly MENU_BAR_BORDER_WIDTH: Length = $r(
    'sys.float.border_small',
  );
  // 元服务胶囊边框圆角半径
  public static readonly MENU_BAR_BORDER_RADIUS: number = 18;
  // 元服务胶囊与屏幕右边缘的距离
  public static readonly MENU_BAR_MARGIN_RIGHT: number = 8;
  // 标题栏高度
  public static readonly TITLE_BAR_HEIGHT: number = 56;
  // 标题栏返回按钮宽度
  public static readonly TITLE_BAR_BACK_BTN_WIDTH: number = 42;
  // 标题栏返回按钮内嵌图标高度
  public static readonly TITLE_BAR_BACK_ICON_HEIGHT: number = 22;
  // 分割线高度
  public static readonly DIVIDER_HEIGHT: number = 1;
  public static readonly FONT_SIZE_10 = '10fp';
  public static readonly FONT_SIZE_12 = '12fp';
  public static readonly FONT_SIZE_14 = '14fp';
  public static readonly FONT_SIZE_16 = '16fp';
  public static readonly FONT_SIZE_18 = '18fp';
  public static readonly FONT_SIZE_20 = '20fp';
  public static readonly FONT_SIZE_24 = '24fp';
  public static readonly THEME_COLOR = $r('app.color.color_route_primary');
  public static readonly THEME_COLOR_SECOND = $r('app.color.color_brand_secondary_alt');
  public static readonly FONT_COLOR_LEVEL1 = $r('app.color.color_text_primary_default');
  public static readonly FONT_COLOR_1_INVERT = $r('app.color.color_on_brand_primary');
  public static readonly FONT_COLOR_LEVEL2 = $r('app.color.color_text_secondary');
  public static readonly FONT_COLOR_LEVEL3 = $r('app.color.color_text_tertiary');
  public static readonly DIVIDER_COLOR = $r('app.color.color_divider_legacy');
  public static readonly WARNING_COLOR = $r('app.color.color_warning_alert');
  public static readonly BACKGROUND_COLOR = $r('app.color.color_bg_card');
  public static readonly BACKGROUND_COLOR_GREY = $r('app.color.color_bg_grey_light_legacy');
  public static readonly BACKGROUND_COLOR_THEME = $r('app.color.color_member_gradient_0');
  public static readonly BACKGROUND_COLOR_GREY_2 = $r('app.color.color_overlay_05');
  public static readonly ICON_COLOR_GREY = $r('app.color.color_icon_secondary');
  public static readonly BORDER_RADIUS_4 = '4vp';
  public static readonly BORDER_RADIUS_8 = '8vp';
  public static readonly BORDER_RADIUS_16 = '16vp';
  public static readonly BORDER_RADIUS_CAPSULE = '99vp';
}
