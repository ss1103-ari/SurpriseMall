import { buildCartPage } from '../tabviews/CartPage';
import { buildCategoryPage } from '../tabviews/CategoryPage';
import { buildHomePage } from '../tabviews/HomePage';
import { buildProfilePage } from '../tabviews/ProfilePage';
import { TabListItem } from './Types';

export const TAB_LIST: TabListItem[] = [
  {
    label: $r('app.string.tab_home'),
    icon: $r('app.media.ic_tab_inactive_home'),
    iconChecked: $r('app.media.ic_tab_active_home'),
    component: wrapBuilder(buildHomePage),
  },
  {
    label: $r('app.string.tab_category'),
    icon: $r('app.media.ic_tab_inactive_category'),
    iconChecked: $r('app.media.ic_tab_active_category'),
    component: wrapBuilder(buildCategoryPage),
  },
  {
    label: $r('app.string.tab_cart'),
    icon: $r('app.media.ic_tab_inactive_cart'),
    iconChecked: $r('app.media.ic_tab_active_cart'),
    component: wrapBuilder(buildCartPage),
  },
  {
    label: $r('app.string.tab_profile'),
    icon: $r('app.media.ic_tab_inactive_profile'),
    iconChecked: $r('app.media.ic_tab_active_profile'),
    component: wrapBuilder(buildProfilePage),
  },
];
