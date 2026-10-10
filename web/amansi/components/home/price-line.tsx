type PriceLineProps = {
  label: string;
  value: string;
};

export function PriceLine({ label, value }: PriceLineProps) {
  return (
    <div className="flex items-baseline justify-between gap-4 py-3">
      <dt className="text-forest-100">{label}</dt>
      <dd className="font-semibold tabular-nums">{value}</dd>
    </div>
  );
}
