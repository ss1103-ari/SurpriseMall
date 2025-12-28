import type { ResourceStr } from 'lib_foundation';

export class Constants {
  static readonly RATING_LABEL: ResourceStr[] = [
    $r('app.string.rating_desc_1'),
    $r('app.string.rating_desc_2'),
    $r('app.string.rating_desc_3'),
    $r('app.string.rating_desc_4'),
    $r('app.string.rating_desc_5'),
  ];
  static readonly MAX_MEDIA_LENGTH = 6;
}
