import { Check } from "lucide-react";

type StepIndicatorProps = {
  labels: string[];
  currentIndex: number;
  progress: string;
};

export function StepIndicator({ labels, currentIndex, progress }: StepIndicatorProps) {
  return (
    <div>
      <p className="mb-3 text-sm font-semibold text-forest-700" aria-live="polite">
        {progress}
      </p>
      <ol className="flex items-center gap-2 overflow-x-auto pb-1">
        {labels.map((label, index) => {
          const done = index < currentIndex;
          const current = index === currentIndex;
          return (
            <li key={label} className="flex items-center gap-2" aria-current={current ? "step" : undefined}>
              <span
                className={`grid size-8 shrink-0 place-items-center rounded-full text-sm font-bold transition ${
                  done ? "bg-forest-900 text-white" : current ? "bg-ochre-500 text-forest-950" : "bg-forest-100 text-forest-700"
                }`}
              >
                {done ? <Check aria-hidden className="size-4" strokeWidth={3} /> : index + 1}
              </span>
              <span className={`whitespace-nowrap text-sm ${current ? "font-bold text-forest-950" : "sr-only"}`}>{label}</span>
              {index < labels.length - 1 ? <span aria-hidden className={`h-0.5 w-5 rounded-full sm:w-8 ${done ? "bg-forest-900" : "bg-line"}`} /> : null}
            </li>
          );
        })}
      </ol>
    </div>
  );
}
