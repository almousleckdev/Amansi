"use client";

import { useState } from "react";
import { Plus, X } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";

export function CategorySuggestionField({
  suggestions,
  onSuggestionsChange,
}: {
  suggestions: string[];
  onSuggestionsChange: (value: string[]) => void;
}) {
  const [draft, setDraft] = useState("");

  function addSuggestion() {
    const name = draft.trim();
    if (name && !suggestions.some((item) => item.toLowerCase() === name.toLowerCase())) {
      onSuggestionsChange([...suggestions, name]);
    }
    setDraft("");
  }

  return (
    <div className="flex flex-col gap-2">
      <p className="text-sm font-medium">Suggest a category</p>
      <p className="text-xs text-muted-foreground">
        Can&apos;t find yours? Suggest it and the Naddina team will review it before it becomes available.
      </p>
      <div className="flex gap-2">
        <Input
          value={draft}
          onChange={(event) => setDraft(event.target.value)}
          onKeyDown={(event) => {
            if (event.key === "Enter") {
              event.preventDefault();
              addSuggestion();
            }
          }}
          placeholder="e.g. Ethiopian"
          className="h-11"
        />
        <Button type="button" variant="outline" className="h-11 gap-1.5" onClick={addSuggestion} disabled={!draft.trim()}>
          <Plus className="size-4" />
          Suggest
        </Button>
      </div>
      {suggestions.length > 0 ? (
        <div className="flex flex-wrap gap-2">
          {suggestions.map((name) => (
            <span key={name} className="flex items-center gap-1.5 rounded-full border border-dashed px-3 py-1.5 text-sm text-muted-foreground">
              {name} · pending review
              <button type="button" aria-label={`Remove suggestion ${name}`} onClick={() => onSuggestionsChange(suggestions.filter((item) => item !== name))}>
                <X className="size-3.5" />
              </button>
            </span>
          ))}
        </div>
      ) : null}
    </div>
  );
}
