type ReviewRowProps = {
  label: string;
  value: string;
};

export function ReviewRow({ label, value }: ReviewRowProps) {
  return (
    <div className="flex items-start justify-between gap-6 border-b border-line py-3 text-[15px] last:border-b-0">
      <dt className="text-muted">{label}</dt>
      <dd className="text-right font-semibold text-forest-950">{value}</dd>
    </div>
  );
}
