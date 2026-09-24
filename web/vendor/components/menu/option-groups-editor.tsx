"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useFieldArray, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2, Plus, Trash2 } from "lucide-react";
import {
  AlertDialog,
  AlertDialogAction,
  AlertDialogCancel,
  AlertDialogContent,
  AlertDialogDescription,
  AlertDialogFooter,
  AlertDialogHeader,
  AlertDialogTitle,
} from "@/components/ui/alert-dialog";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { formatMoney } from "@/lib/menu/format";
import { PRODUCTS_KEY } from "@/lib/menu/queries";
import type { OptionGroup } from "@/lib/menu/types";
import { optionGroupSchema, type OptionGroupFormValues } from "@/lib/validation/product-schema";
import { ApiError } from "@/types/api";

const EMPTY_FORM: OptionGroupFormValues = {
  name: "",
  required: false,
  minSelections: "0",
  maxSelections: "1",
  options: [{ name: "", priceDelta: "0" }],
};

function toFormValues(group: OptionGroup | null): OptionGroupFormValues {
  if (!group) return EMPTY_FORM;
  return {
    name: group.name,
    required: group.required,
    minSelections: String(group.minSelections),
    maxSelections: String(group.maxSelections),
    options: group.options.map((option) => ({ name: option.name, priceDelta: String(option.priceDelta.amountMinorUnits) })),
  };
}

function OptionGroupForm({ productId, group, onDone }: { productId: string; group: OptionGroup | null; onDone: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm<OptionGroupFormValues>({ resolver: zodResolver(optionGroupSchema), defaultValues: toFormValues(group) });
  const { fields, append, remove } = useFieldArray({ control, name: "options" });

  const mutation = useMutation({
    mutationFn: (values: OptionGroupFormValues) =>
      clientFetch(group ? `/api/menu/products/${productId}/option-groups/${group.id}` : `/api/menu/products/${productId}/option-groups`, {
        method: group ? "PUT" : "POST",
        body: {
          name: values.name,
          required: values.required,
          minSelections: Number(values.minSelections),
          maxSelections: Number(values.maxSelections),
          displayOrder: 0,
          options: values.options.map((option, index) => ({
            name: option.name,
            priceDelta: { amountMinorUnits: Number(option.priceDelta), currency: "XOF" },
            displayOrder: index,
          })),
        },
      }),
    onSuccess: async () => {
      toast.success(group ? "Option group updated." : "Option group added.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
      onDone();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the option group."),
  });

  return (
    <form
      onSubmit={(event) => {
        event.stopPropagation();
        void handleSubmit((values) => mutation.mutate(values))(event);
      }}
      className="flex flex-col gap-3 rounded-lg border p-3"
    >
      <div className="flex flex-col gap-1.5">
        <Label htmlFor="option-group-name">Group name</Label>
        <Input id="option-group-name" placeholder="e.g. Size, Extras" {...register("name")} />
        {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
      </div>

      <label className="flex items-center gap-2 text-sm">
        <input type="checkbox" {...register("required")} />
        Customer must choose an option
      </label>

      <div className="grid grid-cols-2 gap-3">
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="option-group-min">Minimum choices</Label>
          <Input id="option-group-min" inputMode="numeric" {...register("minSelections")} />
          {errors.minSelections ? <p className="text-sm text-destructive">{errors.minSelections.message}</p> : null}
        </div>
        <div className="flex flex-col gap-1.5">
          <Label htmlFor="option-group-max">Maximum choices</Label>
          <Input id="option-group-max" inputMode="numeric" {...register("maxSelections")} />
          {errors.maxSelections ? <p className="text-sm text-destructive">{errors.maxSelections.message}</p> : null}
        </div>
      </div>

      <div className="flex flex-col gap-2">
        <Label>Options</Label>
        {fields.map((field, index) => (
          <div key={field.id} className="flex items-start gap-2">
            <div className="flex-1">
              <Input placeholder="Option name" aria-label="Option name" {...register(`options.${index}.name`)} />
              {errors.options?.[index]?.name ? (
                <p className="mt-1 text-sm text-destructive">{errors.options[index]?.name?.message}</p>
              ) : null}
            </div>
            <div className="w-32">
              <Input inputMode="numeric" placeholder="+ FCFA" aria-label="Extra price" {...register(`options.${index}.priceDelta`)} />
              {errors.options?.[index]?.priceDelta ? (
                <p className="mt-1 text-sm text-destructive">{errors.options[index]?.priceDelta?.message}</p>
              ) : null}
            </div>
            <Button
              type="button"
              variant="ghost"
              size="icon"
              aria-label="Remove option"
              disabled={fields.length === 1}
              onClick={() => remove(index)}
            >
              <Trash2 className="size-4" />
            </Button>
          </div>
        ))}
        {errors.options?.message ? <p className="text-sm text-destructive">{errors.options.message}</p> : null}
        <Button type="button" variant="outline" size="sm" className="self-start" onClick={() => append({ name: "", priceDelta: "0" })}>
          <Plus className="size-4" />
          Add option
        </Button>
      </div>

      <div className="flex justify-end gap-2">
        <Button type="button" variant="outline" size="sm" onClick={onDone} disabled={mutation.isPending}>
          Cancel
        </Button>
        <Button type="submit" size="sm" disabled={mutation.isPending}>
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save group
        </Button>
      </div>
    </form>
  );
}

export function OptionGroupsEditor({ productId, groups }: { productId: string; groups: OptionGroup[] }) {
  const queryClient = useQueryClient();
  const canUpdate = useAuth().can("MENU_UPDATE");
  const [isAdding, setIsAdding] = useState(false);
  const [editingGroupId, setEditingGroupId] = useState<string | null>(null);
  const [groupToRemove, setGroupToRemove] = useState<OptionGroup | null>(null);

  const removal = useMutation({
    mutationFn: (groupId: string) => clientFetch(`/api/menu/products/${productId}/option-groups/${groupId}`, { method: "DELETE" }),
    onSuccess: async () => {
      toast.success("Option group removed.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not remove the option group."),
    onSettled: () => setGroupToRemove(null),
  });

  return (
    <section className="flex flex-col gap-3">
      <div className="flex items-center justify-between">
        <h3 className="text-sm font-semibold">Options &amp; add-ons</h3>
        {!isAdding && canUpdate ? (
          <Button type="button" variant="outline" size="sm" onClick={() => setIsAdding(true)}>
            <Plus className="size-4" />
            Add option group
          </Button>
        ) : null}
      </div>

      {groups.length === 0 && !isAdding ? (
        <p className="text-sm text-muted-foreground">No options yet. Add sizes, extras or sides customers can choose.</p>
      ) : null}

      {groups.map((group) =>
        editingGroupId === group.id ? (
          <OptionGroupForm key={group.id} productId={productId} group={group} onDone={() => setEditingGroupId(null)} />
        ) : (
        <div key={group.id} className="rounded-lg border p-3">
          <div className="flex items-start justify-between gap-2">
            <div>
              <p className="text-sm font-medium">{group.name}</p>
              <p className="text-xs text-muted-foreground">
                {group.required ? "Required" : "Optional"} · choose {group.minSelections}–{group.maxSelections}
              </p>
            </div>
            {canUpdate ? (
              <div className="flex gap-1">
                <Button type="button" variant="ghost" size="sm" onClick={() => setEditingGroupId(group.id)}>
                  Edit
                </Button>
                <Button type="button" variant="ghost" size="icon" aria-label={`Remove ${group.name}`} onClick={() => setGroupToRemove(group)}>
                  <Trash2 className="size-4" />
                </Button>
              </div>
            ) : null}
          </div>
          <ul className="mt-2 flex flex-col gap-1 text-sm">
            {group.options.map((option) => (
              <li key={option.id} className="flex justify-between">
                <span>{option.name}</span>
                <span className="text-muted-foreground">
                  {option.priceDelta.amountMinorUnits > 0 ? `+ ${formatMoney(option.priceDelta)}` : "Included"}
                </span>
              </li>
            ))}
          </ul>
        </div>
        ),
      )}

      {isAdding ? <OptionGroupForm productId={productId} group={null} onDone={() => setIsAdding(false)} /> : null}

      <AlertDialog open={groupToRemove !== null} onOpenChange={(open) => !open && setGroupToRemove(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Remove this option group?</AlertDialogTitle>
            <AlertDialogDescription>
              {groupToRemove ? `"${groupToRemove.name}" and its options will no longer be offered with this product.` : ""}
            </AlertDialogDescription>
          </AlertDialogHeader>
          <AlertDialogFooter>
            <AlertDialogCancel disabled={removal.isPending}>Cancel</AlertDialogCancel>
            <AlertDialogAction
              disabled={removal.isPending}
              onClick={(event) => {
                event.preventDefault();
                if (groupToRemove) removal.mutate(groupToRemove.id);
              }}
            >
              {removal.isPending ? <Loader2 className="animate-spin" /> : null}
              Remove
            </AlertDialogAction>
          </AlertDialogFooter>
        </AlertDialogContent>
      </AlertDialog>
    </section>
  );
}
