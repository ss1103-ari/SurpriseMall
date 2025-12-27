import { MainMenuOption, SubMenuOption } from './Enums';
import type { ResourceStr } from 'lib_foundation';

export interface TabListItem {
  label: ResourceStr;
  icon: Resource;
  iconChecked: Resource;
  component: WrappedBuilder<[]>;
}

export interface MainMenuItem {
  type: MainMenuOption;
  icon: ResourceStr;
  label: ResourceStr;
}

export interface SubMenuItem {
  type: SubMenuOption;
  icon: Resource;
  label: ResourceStr;
}
