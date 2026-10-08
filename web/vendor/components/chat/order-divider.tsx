export function OrderDivider({ reference }: { reference: string }) {
  return (
    <div className="flex items-center gap-3 px-4 py-2">
      <span className="h-px flex-1 bg-border" />
      <span className="text-[11px] font-medium text-muted-foreground">Order {reference}</span>
      <span className="h-px flex-1 bg-border" />
    </div>
  );
}
