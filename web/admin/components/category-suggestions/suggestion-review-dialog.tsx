"use client";

import { useMemo, useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { CATEGORIES_QUERY_KEY } from "@/components/categories/category-query-key";
import { ImageUploadField } from "@/components/categories/image-upload-field";
import { PRODUCT_CATEGORIES_QUERY_KEY } from "@/components/product-categories/product-category-dialog";
import { clientFetch, clientUpload } from "@/lib/api/client";
import { buildCategoryTree } from "@/lib/categories/build-category-tree";
import { imageProblem } from "@/lib/categories/image-problem";
import { logoProblem } from "@/lib/categories/logo";
import { parentOptions } from "@/lib/categories/parent-options";
import type { CategorySuggestion } from "@/lib/category-suggestions/category-suggestion";
import type { SuggestionAction } from "@/lib/category-suggestions/suggestion-action";
import { ApiError } from "@/types/api-error";
import { useBusinessCategories, useProductCategories } from "./use-merge-targets";

const TOP_LEVEL = "__top_level__";

const COPY: Record<SuggestionAction, { title: string; confirm: string }> = {
  approve: { title: "Approve as a new category", confirm: "Approve" },
  merge: { title: "Merge into an existing category", confirm: "Merge" },
  reject: { title: "Reject suggestion", confirm: "Reject" },
};

export function SuggestionReviewDialog({
  suggestion,
  action,
  onClose,
}: {
  suggestion: CategorySuggestion;
  action: SuggestionAction;
  onClose: () => void;
}) {
  const queryClient = useQueryClient();
  const isBusiness = suggestion.kind === "BUSINESS";
  const businessCategories = useBusinessCategories(isBusiness);
  const productCategories = useProductCategories(!isBusiness);

  const [parentId, setParentId] = useState(TOP_LEVEL);
  const [displayOrder, setDisplayOrder] = useState("");
  const [existingCategoryId, setExistingCategoryId] = useState("");
  const [note, setNote] = useState("");
  const [image, setImage] = useState<File | null>(null);

  const tree = useMemo(() => buildCategoryTree(businessCategories.data ?? []), [businessCategories.data]);
  const parents = useMemo(() => parentOptions(tree, null, null), [tree]);
  const mergeTargets = isBusiness
    ? (businessCategories.data ?? []).filter((category) => category.status === "ACTIVE").map((category) => ({ id: category.id, name: category.name }))
    : (productCategories.data ?? []).filter((category) => category.status === "ACTIVE").map((category) => ({ id: category.id, name: category.name }));
  const defaultDisplayOrder = String(Math.max(0, ...(productCategories.data ?? []).map((category) => category.displayOrder)) + 1);

  const mutation = useMutation({
    mutationFn: () => {
      const path = `/api/category-suggestions/${suggestion.id}/${action}`;
      if (action === "approve") {
        const form = new FormData();
        if (isBusiness) {
          if (parentId !== TOP_LEVEL) form.set("parentId", parentId);
        } else {
          form.set("displayOrder", displayOrder || defaultDisplayOrder);
        }
        if (image) form.set("logo", image);
        return clientUpload(path, form);
      }
      const body = action === "merge" ? { existingCategoryId } : { note: note.trim() || null };
      return clientFetch(path, { method: "POST", body });
    },
    onSuccess: async () => {
      toast.success("Suggestion updated.");
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["category-suggestions"] }),
        queryClient.invalidateQueries({ queryKey: isBusiness ? CATEGORIES_QUERY_KEY : PRODUCT_CATEGORIES_QUERY_KEY }),
      ]);
      onClose();
    },
    onError: (error) => {
      toast.error(error instanceof ApiError ? error.message : "Could not update the suggestion.");
    },
  });

  const imageError = image ? imageProblem(image, isBusiness ? "icon" : "logo") : null;
  const approveValid = isBusiness ? imageError === null : logoProblem(image) === null && Number(displayOrder || defaultDisplayOrder) >= 0;
  const isValid = action === "approve" ? approveValid : action === "merge" ? existingCategoryId !== "" : true;

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{COPY[action].title}</DialogTitle>
          <DialogDescription>
            Suggested name: <span className="font-medium text-foreground">{suggestion.suggestedName}</span>
          </DialogDescription>
        </DialogHeader>

        {action === "approve" && isBusiness ? (
          <div className="flex flex-col gap-2">
            <Label htmlFor="suggestion-parent">Parent category</Label>
            <Select value={parentId} onValueChange={setParentId}>
              <SelectTrigger id="suggestion-parent" className="w-full">
                <SelectValue />
              </SelectTrigger>
              <SelectContent>
                <SelectItem value={TOP_LEVEL}>None (top-level category)</SelectItem>
                {parents.map((option) => (
                  <SelectItem key={option.id} value={option.id}>
                    {option.label}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        ) : null}

        {action === "approve" ? (
          <ImageUploadField
            id="suggestion-image"
            label={isBusiness ? "Icon" : "Logo"}
            hint={isBusiness ? "Optional. JPG, PNG or WebP, up to 5 MB." : "Required. JPG, PNG or WebP, up to 5 MB."}
            file={image}
            existingUrl={null}
            error={imageError}
            onChange={setImage}
          />
        ) : null}

        {action === "approve" && !isBusiness ? (
          <div className="flex flex-col gap-2">
            <Label htmlFor="suggestion-display-order">Display order</Label>
            <Input
              id="suggestion-display-order"
              type="number"
              min={0}
              value={displayOrder || defaultDisplayOrder}
              onChange={(event) => setDisplayOrder(event.target.value)}
            />
          </div>
        ) : null}

        {action === "merge" ? (
          <div className="flex flex-col gap-2">
            <Label>Existing category</Label>
            <Select value={existingCategoryId} onValueChange={setExistingCategoryId}>
              <SelectTrigger>
                <SelectValue placeholder="Choose a category" />
              </SelectTrigger>
              <SelectContent>
                {mergeTargets.map((category) => (
                  <SelectItem key={category.id} value={category.id}>
                    {category.name}
                  </SelectItem>
                ))}
              </SelectContent>
            </Select>
          </div>
        ) : null}

        {action === "reject" ? (
          <div className="flex flex-col gap-2">
            <Label htmlFor="suggestion-note">Note (optional)</Label>
            <Textarea id="suggestion-note" value={note} onChange={(event) => setNote(event.target.value)} rows={3} />
          </div>
        ) : null}

        <DialogFooter>
          <Button variant="outline" onClick={onClose} disabled={mutation.isPending}>
            Cancel
          </Button>
          <Button onClick={() => mutation.mutate()} disabled={!isValid || mutation.isPending}>
            {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
            {COPY[action].confirm}
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
