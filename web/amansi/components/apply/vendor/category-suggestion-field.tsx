"use client";

import { Plus, X } from "lucide-react";
import { useState } from "react";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { ActionButton } from "../shared/action-button";
import { CONTROL_BASE, CONTROL_VALID } from "../shared/control-classes";

type CategorySuggestionFieldProps = {
  copy: ApplicationCopy["vendor"]["categories"];
  suggestions: string[];
  onSuggestionsChange: (value: string[]) => void;
};

export function CategorySuggestionField({ copy, suggestions, onSuggestionsChange }: CategorySuggestionFieldProps) {
  const [draft, setDraft] = useState("");

  function add() {
    const name = draft.trim();
    if (name && !suggestions.some((item) => item.toLowerCase() === name.toLowerCase())) {
      onSuggestionsChange([...suggestions, name]);
    }
    setDraft("");
  }

  return (
    <div className="space-y-3">
      <div>
        <p className="text-sm font-semibold text-forest-950">{copy.suggestTitle}</p>
        <p className="text-sm text-muted">{copy.suggestHint}</p>
      </div>
      <div className="flex gap-2">
        <input
          value={draft}
          onChange={(event) => setDraft(event.target.value)}
          onKeyDown={(event) => {
            if (event.key === "Enter") {
              event.preventDefault();
              add();
            }
          }}
          placeholder={copy.suggestPlaceholder}
          aria-label={copy.suggestTitle}
          className={`${CONTROL_BASE} ${CONTROL_VALID}`}
        />
        <ActionButton type="button" variant="outline" onClick={add} disabled={!draft.trim()}>
          <Plus aria-hidden className="size-4" />
          {copy.suggest}
        </ActionButton>
      </div>
      {suggestions.length > 0 ? (
        <ul className="flex flex-wrap gap-2">
          {suggestions.map((name) => (
            <li key={name} className="flex items-center gap-2 rounded-full border border-dashed border-forest-700/50 px-4 py-2 text-sm text-forest-900">
              {name} · {copy.pendingReview}
              <button
                type="button"
                aria-label={fillTemplate(copy.removeSuggestion, { name })}
                onClick={() => onSuggestionsChange(suggestions.filter((item) => item !== name))}
              >
                <X aria-hidden className="size-3.5" />
              </button>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}
