import type { OptionGroupFormValues } from "@/lib/validation/option-group-form-values";

export type OptionTemplate = {
  id: string;
  label: string;
  hint: string;
  values: OptionGroupFormValues;
};

export const OPTION_TEMPLATES: OptionTemplate[] = [
  {
    id: "size",
    label: "Size",
    hint: "Pick one: Small, Medium, Large",
    values: {
      name: "Size",
      choice: "ONE",
      required: true,
      minChoices: "1",
      maxChoices: "1",
      options: [
        { name: "Small", priceDelta: "0" },
        { name: "Medium", priceDelta: "500" },
        { name: "Large", priceDelta: "1000" },
      ],
    },
  },
  {
    id: "extras",
    label: "Extras",
    hint: "Pick up to 3 extras",
    values: {
      name: "Extras",
      choice: "MANY",
      required: false,
      minChoices: "0",
      maxChoices: "3",
      options: [
        { name: "Extra cheese", priceDelta: "300" },
        { name: "Fried egg", priceDelta: "250" },
        { name: "Extra sauce", priceDelta: "0" },
      ],
    },
  },
  {
    id: "side",
    label: "Side",
    hint: "Pick one side",
    values: {
      name: "Side",
      choice: "ONE",
      required: true,
      minChoices: "1",
      maxChoices: "1",
      options: [
        { name: "Rice", priceDelta: "0" },
        { name: "Fries", priceDelta: "0" },
        { name: "Alloco", priceDelta: "200" },
      ],
    },
  },
  {
    id: "spice",
    label: "Spice level",
    hint: "Pick one, optional",
    values: {
      name: "Spice level",
      choice: "ONE",
      required: false,
      minChoices: "0",
      maxChoices: "1",
      options: [
        { name: "Mild", priceDelta: "0" },
        { name: "Medium", priceDelta: "0" },
        { name: "Hot", priceDelta: "0" },
      ],
    },
  },
];
