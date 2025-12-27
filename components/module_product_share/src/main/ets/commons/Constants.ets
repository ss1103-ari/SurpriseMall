import { ShareType } from './Enums';
import { ShareItem } from './Types';

export class Constants {
  public static readonly FONT_COLOR_LEVEL1: ResourceColor = $r('app.color.color_text_primary');
  public static readonly FONT_COLOR_1_INVERT: ResourceColor = $r('app.color.color_on_brand_primary');
  public static readonly FONT_COLOR_LEVEL2: ResourceColor = $r('app.color.color_text_secondary');
  public static readonly FONT_COLOR_LEVEL3: ResourceColor = $r('app.color.color_text_tertiary');

  public static readonly BACKGROUND_COLOR: ResourceColor = $r('app.color.color_bg_card');
  public static readonly BACKGROUND_COLOR_GREY: ResourceColor = $r('app.color.color_bg_grey_light');
  public static readonly BACKGROUND_COLOR_GREY_2: ResourceColor = $r('app.color.color_overlay_04');
  public static readonly BACKGROUND_COLOR_TRANSPARENT: ResourceColor = $r('app.color.color_overlay_transparent');
  public static readonly BORDER_RADIUS_4 = '4vp';
  public static readonly BORDER_RADIUS_16 = '16vp';
  public static readonly BORDER_RADIUS_CAPSULE = '99vp';
  public static readonly SPACE_S = '8vp';
  public static readonly SPACE_M = '12vp';
  public static readonly SPACE_L = '16vp';
  public static readonly SHARE_OPTION_LIST: ShareItem[] = [
    {
      label: $r('app.string.share_generate_poster'),
      type: ShareType.SAVE_POSTER,
      icon: $r('app.media.ic_save_poster'),
    },
    {
      label: $r('app.string.share_copy_link'),
      type: ShareType.COPY_URL,
      icon: $r('app.media.ic_copy_link'),
    },
  ];
}
