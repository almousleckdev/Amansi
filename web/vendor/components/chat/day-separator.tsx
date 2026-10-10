export function DaySeparator({ label }: { label: string }) {
  return (
    <div className="flex justify-center py-2">
      <span className="rounded-full bg-muted px-2.5 py-0.5 text-[11px] text-muted-foreground">{label}</span>
    </div>
  );
}
