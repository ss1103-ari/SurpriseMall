export class Constants {
  public static readonly THEME_COLOR: ResourceColor = $r('app.color.color_brand_primary');
  public static readonly THEME_COLOR_SECOND: ResourceColor = $r('app.color.color_brand_secondary');

  // 这里历史上用的是不同透明度的黑色（#E6/#99/#66），统一映射到语义 token。
  public static readonly FONT_COLOR_LEVEL1: ResourceColor = $r('app.color.color_text_primary');
  public static readonly FONT_COLOR_1_INVERT: ResourceColor = $r('app.color.color_on_brand_primary');
  public static readonly FONT_COLOR_LEVEL2: ResourceColor = $r('app.color.color_text_secondary');
  public static readonly FONT_COLOR_LEVEL3: ResourceColor = $r('app.color.color_text_tertiary');

  public static readonly BACKGROUND_COLOR: ResourceColor = $r('app.color.color_bg_card');
  public static readonly BACKGROUND_COLOR_GREY: ResourceColor = $r('app.color.color_bg_grey_light');
  public static readonly BACKGROUND_COLOR_GREY_2: ResourceColor = $r('app.color.color_overlay_04');
  public static readonly BACKGROUND_COLOR_THEME: ResourceColor = $r('app.color.color_overlay_04');
  public static readonly BORDER_RADIUS_4 = '4vp';
  public static readonly BORDER_RADIUS_CAPSULE = '99vp';
  public static readonly SPACE_XS = '4vp';
  public static readonly SPACE_S = '8vp';
  public static readonly SPACE_M = '12vp';
  public static readonly SPACE_L = '16vp';
}
