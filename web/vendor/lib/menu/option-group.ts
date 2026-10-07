import type { MenuOption } from "./menu-option";

export type OptionGroup = {
  id: string;
  name: string;
  required: boolean;
  minSelections: number;
  maxSelections: number;
  displayOrder: number;
  options: MenuOption[];
};
