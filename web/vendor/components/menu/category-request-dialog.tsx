"use client";

import { useMutation, useQueryClient } from "@tanstack/react-query";
import { zodResolver } from "@hookform/resolvers/zod";
import { Controller, useForm } from "react-hook-form";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Dialog, DialogContent, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { clientFetch } from "@/lib/api/client";
import { CATEGORY_REQUESTS_KEY } from "@/lib/menu/queries";
import { categoryRequestSchema, type CategoryRequestFormValues } from "@/lib/validation/category-request-schema";
import { ApiError } from "@/types/api-error";

export function CategoryRequestDialog({ onClose }: { onClose: () => void }) {
  const queryClient = useQueryClient();
  const {
    register,
    control,
    handleSubmit,
    formState: { errors },
  } = useForm<CategoryRequestFormValues>({
    resolver: zodResolver(categoryRequestSchema),
    defaultValues: { kind: "PRODUCT", name: "" },
  });

  const mutation = useMutation({
    mutationFn: (values: CategoryRequestFormValues) => clientFetch("/api/vendor/category-requests", { method: "POST", body: values }),
    onSuccess: async () => {
      toast.success("Request sent. We will review it shortly.");
      await queryClient.invalidateQueries({ queryKey: CATEGORY_REQUESTS_KEY });
      onClose();
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not send the request."),
  });

  return (
    <Dialog open onOpenChange={(open) => !open && !mutation.isPending && onClose()}>
      <DialogContent>
        <form onSubmit={handleSubmit((values) => mutation.mutate(values))} className="flex flex-col gap-4">
          <DialogHeader>
            <DialogTitle>Request a category</DialogTitle>
            <DialogDescription>
              Can&apos;t find the category you need? Ask the Naddina team to add it. You will see the outcome on this page.
            </DialogDescription>
          </DialogHeader>

          <div className="flex flex-col gap-1.5">
            <Label>Type</Label>
            <Controller
              control={control}
              name="kind"
              render={({ field }) => (
                <Select value={field.value} onValueChange={field.onChange}>
                  <SelectTrigger className="data-[size=default]:h-11 w-full">
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="PRODUCT">Product category (e.g. Wraps, Pizza)</SelectItem>
                    <SelectItem value="BUSINESS">Business category (e.g. Ethiopian)</SelectItem>
                  </SelectContent>
                </Select>
              )}
            />
          </div>

          <div className="flex flex-col gap-1.5">
            <Label htmlFor="category-request-name">Category name</Label>
            <Input id="category-request-name" className="h-11" placeholder="e.g. Wraps" {...register("name")} />
            {errors.name ? <p className="text-sm text-destructive">{errors.name.message}</p> : null}
          </div>

          <DialogFooter>
            <Button type="button" variant="outline" onClick={onClose} disabled={mutation.isPending}>
              Cancel
            </Button>
            <Button type="submit" disabled={mutation.isPending}>
              {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
              Send request
            </Button>
          </DialogFooter>
        </form>
      </DialogContent>
    </Dialog>
  );
}
