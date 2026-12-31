import { ErrorState } from "@/components/feedback/error-state";
import { Button } from "@/components/ui/button";
import { Skeleton } from "@/components/ui/skeleton";
import type { FreeTime } from "@/lib/bookings/free-time";
import { bookingStub } from "@/lib/bookings/stub";

type FreeTimePickerProps = {
  times: FreeTime[] | undefined;
  failed: boolean;
  selected: string | null;
  onSelect: (time: string) => void;
  onRetry: () => void;
};

export function FreeTimePicker({ times, failed, selected, onSelect, onRetry }: FreeTimePickerProps) {
  if (failed) {
    return <ErrorState onRetry={onRetry} />;
  }
  if (times === undefined) {
    return <Skeleton className="h-16 w-full rounded-lg" />;
  }
  if (times.length === 0) {
    return <p className="text-sm text-muted-foreground">The restaurant is closed that day.</p>;
  }
  return (
    <div role="group" aria-label="Time" className="flex flex-wrap gap-2">
      {times.map(({ startsAt, available }) => {
        const time = bookingStub(startsAt).time;
        return (
          <Button
            key={startsAt}
            type="button"
            size="sm"
            variant={selected === time ? "default" : "outline"}
            aria-pressed={selected === time}
            disabled={!available}
            onClick={() => onSelect(time)}
          >
            {time}
          </Button>
        );
      })}
    </div>
  );
}
