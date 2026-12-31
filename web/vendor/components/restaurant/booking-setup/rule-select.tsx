import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";

type RuleSelectProps = {
  id: string;
  label: string;
  value: number;
  choices: number[];
  describe: (choice: number) => string;
  onChange: (choice: number) => void;
};

export function RuleSelect({ id, label, value, choices, describe, onChange }: RuleSelectProps) {
  const offered = choices.includes(value) ? choices : [...choices, value].sort((a, b) => a - b);
  return (
    <div className="flex flex-col gap-1.5">
      <Label htmlFor={id}>{label}</Label>
      <Select value={String(value)} onValueChange={(next) => onChange(Number(next))}>
        <SelectTrigger id={id} className="w-full">
          <SelectValue />
        </SelectTrigger>
        <SelectContent>
          {offered.map((choice) => (
            <SelectItem key={choice} value={String(choice)}>
              {describe(choice)}
            </SelectItem>
          ))}
        </SelectContent>
      </Select>
    </div>
  );
}
