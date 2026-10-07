import { Button } from "@/components/ui/button";

type PaginationBarProps = {
  page: number;
  size: number;
  total: number;
  onPageChange: (page: number) => void;
};

export function PaginationBar({ page, size, total, onPageChange }: PaginationBarProps) {
  const rangeStart = total === 0 ? 0 : page * size + 1;
  const rangeEnd = Math.min(total, (page + 1) * size);

  return (
    <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
      <p className="text-sm text-muted-foreground">
        Showing {rangeStart}-{rangeEnd} of {total}
      </p>
      <div className="flex gap-2">
        <Button variant="outline" size="sm" disabled={page === 0} onClick={() => onPageChange(page - 1)}>
          Previous
        </Button>
        <Button variant="outline" size="sm" disabled={rangeEnd >= total} onClick={() => onPageChange(page + 1)}>
          Next
        </Button>
      </div>
    </div>
  );
}
