"use client";

import { useState } from "react";
import { useMutation, useQueryClient } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { clientFetch } from "@/lib/api/client";
import type { CategorySuggestion, CuisineCategory, SuggestionAction } from "@/lib/category-suggestions/types";
import { ApiError } from "@/types/api";

const COPY: Record<SuggestionAction, { title: string; confirm: string }> = {
  approve: { title: "Approve as a new category", confirm: "Approve" },
  merge: { title: "Merge into an existing category", confirm: "Merge" },
  reject: { title: "Reject suggestion", confirm: "Reject" },
};

export function SuggestionReviewDialog({
  suggestion,
  action,
  categories,
  onClose,
}: {
  suggestion: CategorySuggestion;
  action: SuggestionAction;
  categories: CuisineCategory[];
  onClose: () => void;
}) {
  const queryClient = useQueryClient();
  const [displayOrder, setDisplayOrder] = useState(() => String(Math.max(0, ...categories.map((c) => c.displayOrder)) + 1));
  const [existingCategoryId, setExistingCategoryId] = useState("");
  const [note, setNote] = useState("");

  const mutation = useMutation({
    mutationFn: () => {
      const body =
        action === "approve"
          ? { displayOrder: Number(displayOrder) }
          : action === "merge"
            ? { existingCategoryId }
            : { note: note.trim() || null };
      return clientFetch(`/api/category-suggestions/${suggestion.id}/${action}`, { method: "POST", body });
    },
    onSuccess: async () => {
      toast.success("Suggestion updated.");
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: ["category-suggestions"] }),
        queryClient.invalidateQueries({ queryKey: ["categories", suggestion.kind] }),
        queryClient.invalidateQueries({ queryKey: ["admin-categories", suggestion.kind] }),
      ]);
      onClose();
    },
    onError: (error) => {
      toast.error(error instanceof ApiError ? error.message : "Could not update the suggestion.");
    },
  });

  const isValid =
    action === "approve" ? displayOrder !== "" && Number(displayOrder) >= 0 : action === "merge" ? existingCategoryId !== "" : true;

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <DialogHeader>
          <DialogTitle>{COPY[action].title}</DialogTitle>
          <DialogDescription>
            Suggested name: <span className="font-medium text-foreground">{suggestion.suggestedName}</span>
          </DialogDescription>
        </DialogHeader>

        {action === "approve" ? (
          <div className="flex flex-col gap-2">
            <Label htmlFor="suggestion-display-order">Display order</Label>
            <Input
              id="suggestion-display-order"
              type="number"
              min={0}
              value={displayOrder}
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
                {categories.map((category) => (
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
