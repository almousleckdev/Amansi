"use client";

import { useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { toast } from "sonner";
import { Loader2 } from "lucide-react";
import { PageHeader } from "@/components/layout/page-header";
import { RatingPicker } from "@/components/feedback/rating-picker";
import { Button } from "@/components/ui/button";
import { Label } from "@/components/ui/label";
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from "@/components/ui/select";
import { Textarea } from "@/components/ui/textarea";
import { FEEDBACK_KIND_CHOICES, FEEDBACK_TOPICS, FEEDBACK_TOPIC_LABELS } from "@/lib/feedback/presentation";
import { feedbackProblem, sendFeedback } from "@/lib/feedback/queries";
import type { FeedbackKind } from "@/lib/feedback/feedback-kind";
import type { FeedbackTopic } from "@/lib/feedback/feedback-topic";
import { cn } from "@/lib/utils";
import { ApiError } from "@/types/api-error";

export function FeedbackPage() {
  const [kind, setKind] = useState<FeedbackKind>("ISSUE");
  const [topic, setTopic] = useState<FeedbackTopic>("APP");
  const [rating, setRating] = useState<number | null>(null);
  const [message, setMessage] = useState("");

  const mutation = useMutation({
    mutationFn: () => sendFeedback({ kind, topic, rating, message }),
    onSuccess: () => {
      toast.success("Thank you. Your message reached the Naddina team.");
      setRating(null);
      setMessage("");
    },
    onError: (error) => toast.error(error instanceof ApiError ? error.message : "Could not send your message."),
  });

  const problem = feedbackProblem({ kind, rating, message });
  const choice = FEEDBACK_KIND_CHOICES.find((each) => each.value === kind);

  return (
    <div className="flex flex-1 flex-col gap-5">
      <PageHeader title="Support" description="Report a problem, suggest an improvement or tell us how Naddina works for your restaurant." />

      <form
        onSubmit={(event) => {
          event.preventDefault();
          mutation.mutate();
        }}
        className="flex max-w-2xl flex-col gap-5 rounded-2xl border bg-card p-4 sm:p-6"
      >
        <fieldset className="flex flex-col gap-2">
          <legend className="mb-1 text-sm font-medium">What would you like to do?</legend>
          <div className="grid gap-2 sm:grid-cols-3">
            {FEEDBACK_KIND_CHOICES.map((each) => (
              <button
                key={each.value}
                type="button"
                aria-pressed={kind === each.value}
                onClick={() => setKind(each.value)}
                className={cn(
                  "rounded-xl border p-3 text-left text-sm transition-colors",
                  kind === each.value ? "border-primary bg-primary/5" : "hover:bg-muted/60",
                )}
              >
                <span className="block font-medium">{each.label}</span>
              </button>
            ))}
          </div>
          <p className="text-xs text-muted-foreground">{choice?.hint}</p>
        </fieldset>

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="feedback-topic">About</Label>
          <Select value={topic} onValueChange={(value) => setTopic(value as FeedbackTopic)}>
            <SelectTrigger id="feedback-topic" className="w-full sm:w-72">
              <SelectValue />
            </SelectTrigger>
            <SelectContent>
              {FEEDBACK_TOPICS.map((each) => (
                <SelectItem key={each} value={each}>
                  {FEEDBACK_TOPIC_LABELS[each]}
                </SelectItem>
              ))}
            </SelectContent>
          </Select>
        </div>

        {kind === "REVIEW" ? (
          <div className="flex flex-col gap-1.5">
            <Label>Your rating</Label>
            <RatingPicker value={rating} onChange={setRating} />
          </div>
        ) : null}

        <div className="flex flex-col gap-1.5">
          <Label htmlFor="feedback-message">{kind === "REVIEW" ? "Comment (optional)" : "Tell us more"}</Label>
          <Textarea id="feedback-message" rows={5} maxLength={1000} value={message} onChange={(event) => setMessage(event.target.value)} />
        </div>

        <div>
          <Button type="submit" disabled={mutation.isPending || problem !== null}>
            {mutation.isPending ? <Loader2 className="animate-spin" /> : null}
            Send
          </Button>
          {problem ? <p className="mt-2 text-xs text-muted-foreground">{problem}</p> : null}
        </div>
      </form>
    </div>
  );
}
