import { TriangleAlert } from "lucide-react";
import type { ReactNode } from "react";

type AlertMessageProps = {
  children: ReactNode;
  action?: ReactNode;
};

export function AlertMessage({ children, action }: AlertMessageProps) {
  return (
    <div role="alert" className="flex items-start gap-3 rounded-2xl border border-clay-500/30 bg-clay-500/10 px-5 py-4 text-[15px] font-medium text-clay-500">
      <TriangleAlert aria-hidden className="mt-0.5 size-5 shrink-0" />
      <div className="space-y-3">
        <p>{children}</p>
        {action}
      </div>
    </div>
  );
}
