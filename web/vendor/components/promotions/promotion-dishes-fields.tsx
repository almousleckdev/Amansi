"use client";

import { useQuery } from "@tanstack/react-query";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Skeleton } from "@/components/ui/skeleton";
import { MENU_GROUPS_KEY, PRODUCTS_KEY, fetchMenuGroups, fetchProducts } from "@/lib/menu/queries";
import type { DishSelection } from "@/lib/promotions/dish-selection";
import { SELECTION_LABELS, formatFcfa } from "@/lib/promotions/presentation";
import type { PromotionForm } from "@/lib/promotions/promotion-form";
import { withDishes } from "@/lib/promotions/with-dishes";

type PromotionDishesFieldsProps = { form: PromotionForm; onChange: (form: PromotionForm) => void };

export function PromotionDishesFields({ form, onChange }: PromotionDishesFieldsProps) {
  const products = useQuery({ queryKey: PRODUCTS_KEY, queryFn: fetchProducts, enabled: form.selection === "DISHES" });
  const groups = useQuery({ queryKey: MENU_GROUPS_KEY, queryFn: fetchMenuGroups, enabled: form.selection === "GROUPS" });
  const choices =
    form.selection === "GROUPS"
      ? groups.data?.map((group) => ({ id: group.id, name: group.name, detail: null }))
      : products.data?.map((product) => ({ id: product.id, name: product.name, detail: formatFcfa(product.basePrice.amountMinorUnits) }));

  function toggle(id: string, chosen: boolean) {
    onChange(withDishes(form, form.selection, chosen ? [...form.itemIds, id] : form.itemIds.filter((itemId) => itemId !== id)));
  }

  return (
    <div className="flex flex-col gap-3">
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="promotion-selection">What is on offer</Label>
        <Select value={form.selection} onValueChange={(value) => onChange(withDishes(form, value as DishSelection, []))}>
          <SelectTrigger id="promotion-selection" className="w-full sm:w-72">
            <SelectValue />
          </SelectTrigger>
          <SelectContent>
            {(Object.keys(SELECTION_LABELS) as DishSelection[]).map((selection) => (
              <SelectItem key={selection} value={selection}>
                {SELECTION_LABELS[selection]}
              </SelectItem>
            ))}
          </SelectContent>
        </Select>
      </div>

      {form.selection === "MENU" ? (
        <p className="text-xs text-muted-foreground">Choose some dishes to offer one bought, one free, or a set menu.</p>
      ) : (
        <fieldset className="flex flex-col gap-1">
          <legend className="text-sm font-medium">{SELECTION_LABELS[form.selection]}</legend>
          {choices === undefined ? <Skeleton className="h-20 w-full" /> : null}
          {choices?.length === 0 ? <p className="text-sm text-muted-foreground">There is nothing to choose yet.</p> : null}
          <ul className="grid max-h-56 gap-1 overflow-y-auto sm:grid-cols-2">
            {(choices ?? []).map((choice) => (
              <li key={choice.id}>
                <label className="flex cursor-pointer items-center gap-2 rounded-md px-2 py-1.5 text-sm hover:bg-muted">
                  <input type="checkbox" checked={form.itemIds.includes(choice.id)} onChange={(event) => toggle(choice.id, event.target.checked)} />
                  <span className="flex-1">{choice.name}</span>
                  {choice.detail ? <span className="text-xs text-muted-foreground">{choice.detail}</span> : null}
                </label>
              </li>
            ))}
          </ul>
        </fieldset>
      )}
    </div>
  );
}
