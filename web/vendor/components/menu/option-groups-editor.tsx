"use client";

import { useState, type ReactNode } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { useFieldArray, useForm, useWatch } from "react-hook-form";
import { toast } from "sonner";
import { Loader2, Pencil, Plus, Trash2 } from "lucide-react";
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
import { cn } from "cn";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { useAuth } from "@/components/providers/auth-provider";
import { clientFetch } from "@/lib/api/client";
import { OptionGroupSummary } from "@/components/menu/option-group-summary";
import { OPTION_TEMPLATES } from "@/components/menu/option-templates";
import { PRODUCTS_KEY } from "@/lib/menu/queries";
import { choiceKindOf, selectionLimits } from "@/lib/menu/option-rules";
import type { OptionGroup } from "@/lib/menu/option-group";
import { optionGroupSchema } from "@/lib/validation/product-schema";
import { type OptionGroupFormValues } from "@/lib/validation/option-group-form-values";
import { ApiError } from "@/types/api-error";

const EMPTY_FORM: OptionGroupFormValues = {
  name: "",
  choice: "ONE",
  required: true,
  minChoices: "1",
  maxChoices: "2",
  options: [
    { name: "", priceDelta: "0" },
    { name: "", priceDelta: "0" },
  ],
};

function toFormValues(group: OptionGroup | null): OptionGroupFormValues {
  if (!group) return EMPTY_FORM;
  const choice = choiceKindOf(group);
  return {
    name: group.name,
    choice,
    required: group.required,
    minChoices: String(Math.max(1, group.minSelections)),
    maxChoices: String(choice === "MANY" ? group.maxSelections : 2),
    options: group.options.map((option) => ({ name: option.name, priceDelta: String(option.priceDelta.amountMinorUnits) })),
  };
}

function ChoiceCard({
  title,
  example,
  children,
}: {
  title: string;
  example: string;
  children: ReactNode;
}) {
  return (
    <label
      className={cn(
        "flex cursor-pointer flex-col gap-0.5 rounded-lg border p-3 text-sm transition-colors hover:bg-muted/40",
        "has-[:checked]:border-primary has-[:checked]:bg-primary/5 has-[:focus-visible]:ring-2 has-[:focus-visible]:ring-ring",
      )}
    >
      {children}
      <span className="font-medium">{title}</span>
      <span className="text-xs text-muted-foreground">{example}</span>
    </label>
  );
}

function OptionGroupForm({ productId, group, onDone }: { productId: string; group: OptionGroup | null; onDone: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    control,
    handleSubmit,
    reset,
    setValue,
    getValues,
    formState: { errors },
  } = useForm<OptionGroupFormValues>({ resolver: zodResolver(optionGroupSchema), defaultValues: toFormValues(group) });
  const { fields, append, remove } = useFieldArray({ control, name: "options" });
  const preview = useWatch({ control });

  const choice = preview.choice ?? "ONE";
  const required = preview.required ?? true;

  const mutation = useMutation({
    mutationFn: (values: OptionGroupFormValues) => {
      const limits = selectionLimits(values.choice, values.required, Number(values.minChoices), Number(values.maxChoices));
      return clientFetch(group ? `/api/menu/products/${productId}/option-groups/${group.id}` : `/api/menu/products/${productId}/option-groups`, {
        method: group ? "PUT" : "POST",
        body: {
          name: values.name,
          required: values.required,
          minSelections: limits.min,
          maxSelections: limits.max,
          displayOrder: 0,
          options: values.options.map((option, index) => ({
            name: option.name,
            priceDelta: { amountMinorUnits: Number(option.priceDelta), currency: "XOF" },
            displayOrder: index,
          })),
        },
      });
    },
    onSuccess: async () => {
      toast.success(group ? "Option group updated." : "Option group added.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
      onDone();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not save the option group."),
  });

  const limits = selectionLimits(choice, required, Number(preview.minChoices ?? 1), Number(preview.maxChoices ?? 2));
  const previewGroup = {
    name: preview.name ?? "",
    required,
    minSelections: limits.min,
    maxSelections: Number.isFinite(limits.max) ? limits.max : 1,
    options: (preview.options ?? []).map((option) => ({
      name: option?.name ?? "",
      priceDelta: { amountMinorUnits: Number(option?.priceDelta) || 0, currency: "XOF" },
    })),
  };

  return (
    <form
      onSubmit={(event) => {
        event.stopPropagation();
        void handleSubmit((values) => mutation.mutate(values))(event);
      }}
      className="flex flex-col gap-5 rounded-lg border bg-muted/20 p-4"
    >
      {group === null ? (
        <div className="flex flex-col gap-2">
          <p className="text-sm font-medium">Start from an example</p>
          <div className="flex flex-wrap gap-2">
            {OPTION_TEMPLATES.map((template) => (
              <button
                key={template.id}
                type="button"
                onClick={() => reset(template.values)}
                className="rounded-lg border bg-background px-3 py-2 text-left transition-colors hover:border-primary hover:bg-primary/5"
              >
                <span className="block text-sm font-medium">{template.label}</span>
                <span className="block text-xs text-muted-foreground">{template.hint}</span>
              </button>
            ))}
          </div>
        </div>
      ) : null}

      <div className="flex flex-col gap-1.5">
        <Label htmlFor="option-group-name">Name of the choice</Label>
        <Input id="option-group-name" placeholder="e.g. Size, Extras, Side" {...register("name")} />
        <p className="text-xs text-muted-foreground">This is the title your customer sees above the options.</p>
        {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
      </div>

      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-medium">How many can the customer pick?</legend>
        <div className="grid gap-2 sm:grid-cols-2">
          <ChoiceCard title="Only one" example="Like a size: Small, Medium or Large">
            <input
              type="radio"
              value="ONE"
              className="sr-only"
              {...register("choice")}
            />
          </ChoiceCard>
          <ChoiceCard title="Several" example="Like extras: cheese, egg and sauce together">
            <input
              type="radio"
              value="MANY"
              className="sr-only"
              {...register("choice", {
                onChange: () => {
                  if (Number(getValues("maxChoices")) < 2) setValue("maxChoices", "2");
                },
              })}
            />
          </ChoiceCard>
        </div>
      </fieldset>

      <fieldset className="flex flex-col gap-2">
        <legend className="mb-1 text-sm font-medium">Must the customer choose?</legend>
        <div className="grid gap-2 sm:grid-cols-2">
          <ChoiceCard title="Yes, required" example="They cannot order the product without choosing">
            <input
              type="radio"
              className="sr-only"
              checked={required}
              onChange={() => setValue("required", true, { shouldDirty: true })}
            />
          </ChoiceCard>
          <ChoiceCard title="No, optional" example="They can skip it and order the product as it is">
            <input
              type="radio"
              className="sr-only"
              checked={!required}
              onChange={() => setValue("required", false, { shouldDirty: true })}
            />
          </ChoiceCard>
        </div>
      </fieldset>

      {choice === "MANY" ? (
        <div className="grid grid-cols-2 gap-3">
          {required ? (
            <div className="flex flex-col gap-1.5">
              <Label htmlFor="option-group-min">At least</Label>
              <Input id="option-group-min" inputMode="numeric" {...register("minChoices")} />
              {errors.minChoices ? <p className="text-sm text-destructive">{errors.minChoices.message}</p> : null}
            </div>
          ) : null}
          <div className={cn("flex flex-col gap-1.5", required ? "" : "col-span-2")}>
            <Label htmlFor="option-group-max">At most</Label>
            <Input id="option-group-max" inputMode="numeric" {...register("maxChoices")} />
            {errors.maxChoices ? <p className="text-sm text-destructive">{errors.maxChoices.message}</p> : null}
          </div>
        </div>
      ) : null}

      <div className="flex flex-col gap-2">
        <div>
          <Label>The options</Label>
          <p className="text-xs text-muted-foreground">
            Write each option and, if it costs more, the extra price. Leave 0 when it is included in the price of the product.
          </p>
        </div>
        {fields.map((field, index) => (
          <div key={field.id} className="flex items-start gap-2">
            <div className="flex-1">
              <Input placeholder="Option name, e.g. Large" aria-label="Option name" {...register(`options.${index}.name`)} />
              {errors.options?.[index]?.name ? (
                <p className="mt-1 text-sm text-destructive">{errors.options[index]?.name?.message}</p>
              ) : null}
            </div>
            <div className="w-40">
              <div className="relative">
                <Input
                  inputMode="numeric"
                  placeholder="0"
                  aria-label="Extra price in FCFA"
                  className="pr-14"
                  {...register(`options.${index}.priceDelta`)}
                />
                <span className="pointer-events-none absolute top-1/2 right-3 -translate-y-1/2 text-xs text-muted-foreground">
                  + FCFA
                </span>
              </div>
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
          Add another option
        </Button>
      </div>

      <div className="flex flex-col gap-2">
        <p className="text-sm font-medium">What your customer will see</p>
        <OptionGroupSummary group={previewGroup} />
      </div>

      <div className="flex justify-end gap-2">
        <Button type="button" variant="outline" size="sm" onClick={onDone} disabled={mutation.isPending}>
          Cancel
        </Button>
        <Button type="submit" size="sm" disabled={mutation.isPending}>
          {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
          Save choice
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
      toast.success("Choice removed.");
      await queryClient.invalidateQueries({ queryKey: PRODUCTS_KEY });
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not remove the choice."),
    onSettled: () => setGroupToRemove(null),
  });

  return (
    <section className="flex flex-col gap-3">
      <div className="flex items-center justify-between">
        <h3 className="text-sm font-semibold">Choices for this product</h3>
        {!isAdding && canUpdate ? (
          <Button type="button" variant="outline" size="sm" onClick={() => setIsAdding(true)}>
            <Plus className="size-4" />
            Add a choice
          </Button>
        ) : null}
      </div>

      {groups.length === 0 && !isAdding ? (
        <p className="text-sm text-muted-foreground">No choices yet. Add a size, extras or a side so customers can customise this product.</p>
      ) : null}

      {groups.map((group) =>
        editingGroupId === group.id ? (
          <OptionGroupForm key={group.id} productId={productId} group={group} onDone={() => setEditingGroupId(null)} />
        ) : (
        <div key={group.id} className="rounded-lg border p-3">
          <div className="flex items-start justify-between gap-2">
            <OptionGroupSummary group={group} className="flex-1" />
            {canUpdate ? (
              <div className="flex gap-1">
                <Button type="button" variant="ghost" size="sm" onClick={() => setEditingGroupId(group.id)}>
                  <Pencil className="size-3.5" />
                  Edit
                </Button>
                <Button type="button" variant="ghost" size="icon" aria-label={`Remove ${group.name}`} onClick={() => setGroupToRemove(group)}>
                  <Trash2 className="size-4" />
                </Button>
              </div>
            ) : null}
          </div>
        </div>
        ),
      )}

      {isAdding ? <OptionGroupForm productId={productId} group={null} onDone={() => setIsAdding(false)} /> : null}

      <AlertDialog open={groupToRemove !== null} onOpenChange={(open) => !open && setGroupToRemove(null)}>
        <AlertDialogContent>
          <AlertDialogHeader>
            <AlertDialogTitle>Remove this choice?</AlertDialogTitle>
            <AlertDialogDescription>
              {groupToRemove ? `"${groupToRemove.name}" and all its options will no longer be offered with this product.` : ""}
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
