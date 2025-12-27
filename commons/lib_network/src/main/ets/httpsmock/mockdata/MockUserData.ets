import { ResourceStr } from 'lib_foundation';
import { UserPointRedemptionSku, UserPointsRecordItem } from '../../types/responses/UserResponse';

export const MOCK_POINTS_RECORD_LIST: UserPointsRecordItem[] = [
  {
    time: Date.now(),
    type: 1,
    label: $r('app.string.mock_points_label_redemption') as ResourceStr,
    points: -25,
  },
  {
    time: new Date('2025-10-15').getTime(),
    type: 1,
    label: $r('app.string.mock_points_label_redemption') as ResourceStr,
    points: -25,
  },
  {
    time: Date.now() - 60*60*1000*24,
    type: 0,
    label: $r('app.string.mock_points_label_check_in') as ResourceStr,
    points: 5,
  },
]

export const MOCK_POINTS_REDEMPTION_LIST: UserPointRedemptionSku[] = [
  {
    skuCode: 'redemption_10001',
    price: 25,
    title: $r('app.string.mock_redemption_title_1') as ResourceStr,
    banner: $r('app.media.mock_redemption_1'),
  },
  {
    skuCode: 'redemption_10002',
    price: 40,
    title: $r('app.string.mock_redemption_title_2') as ResourceStr,
    banner: $r('app.media.mock_redemption_2'),
  },
  {
    skuCode: 'redemption_10003',
    price: 10,
    title: $r('app.string.mock_redemption_title_3') as ResourceStr,
    banner: $r('app.media.mock_redemption_3'),
  },
  {
    skuCode: 'redemption_10004',
    price: 15,
    title: $r('app.string.mock_redemption_title_4') as ResourceStr,
    banner: $r('app.media.mock_redemption_4'),
  },
]