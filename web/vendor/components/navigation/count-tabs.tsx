import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";

type CountTabsProps = {
  tabs: { label: string; count: number }[];
  activeIndex: number;
  onChange: (index: number) => void;
};

export function CountTabs({ tabs, activeIndex, onChange }: CountTabsProps) {
  return (
    <div className="flex flex-wrap gap-2">
      {tabs.map((tab, index) => (
        <Button
          key={tab.label}
          type="button"
          variant={index === activeIndex ? "default" : "outline"}
          size="sm"
          onClick={() => onChange(index)}
        >
          {tab.label}
          <Badge variant={index === activeIndex ? "secondary" : "outline"}>{tab.count}</Badge>
        </Button>
      ))}
    </div>
  );
}
