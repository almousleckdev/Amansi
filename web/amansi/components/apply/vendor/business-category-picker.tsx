"use client";

import { useCallback, useEffect, useMemo, useRef, useState } from "react";
import { Loader2 } from "lucide-react";
import { clientFetch } from "@/lib/api/client-fetch";
import { categoryIdsUnder } from "@/lib/categories/category-ids-under";
import type { CategoryTreeNode } from "@/lib/categories/category-tree-node";
import { flattenCategoryTree } from "@/lib/categories/flatten-category-tree";
import { splitVerticalsByBusinessType } from "@/lib/categories/split-verticals-by-business-type";
import type { ApplicationCopy } from "@/lib/i18n/application-copy";
import { fillTemplate } from "@/lib/i18n/fill-template";
import { AlertMessage } from "../shared/alert-message";
import { CONTROL_BASE, CONTROL_INVALID, CONTROL_VALID } from "../shared/control-classes";
import { FieldShell } from "../shared/field-shell";
import { CategoryChip } from "./category-chip";
import { CategorySuggestionField } from "./category-suggestion-field";

type BusinessCategoryPickerProps = {
  copy: ApplicationCopy["vendor"]["categories"];
  businessType: string | undefined;
  businessTypeLabel: string | undefined;
  primaryCategoryId: string | undefined;
  primaryError: string | undefined;
  additionalIds: string[];
  suggestions: string[];
  onPrimaryChange: (value: string) => void;
  onAdditionalIdsChange: (value: string[]) => void;
  onSuggestionsChange: (value: string[]) => void;
};

export function BusinessCategoryPicker(props: BusinessCategoryPickerProps) {
  const { copy, businessType, businessTypeLabel, primaryCategoryId, additionalIds, onPrimaryChange, onAdditionalIdsChange } = props;
  const pickedByHand = useRef(false);
  const [tree, setTree] = useState<CategoryTreeNode[] | null>(null);
  const [failed, setFailed] = useState(false);

  useEffect(() => {
    let cancelled = false;
    clientFetch<CategoryTreeNode[]>("/api/apply/vendor/categories")
      .then((nodes) => {
        if (!cancelled) setTree(nodes);
      })
      .catch(() => {
        if (!cancelled) setFailed(true);
      });
    return () => {
      cancelled = true;
    };
  }, []);

  const verticals = useMemo(() => tree ?? [], [tree]);
  const { recommended, others } = useMemo(() => splitVerticalsByBusinessType(verticals, businessType), [verticals, businessType]);
  const primary = verticals.find((vertical) => vertical.id === primaryCategoryId);
  const subcategories = useMemo(() => flattenCategoryTree(primary?.children ?? []), [primary]);
  const otherVerticals = verticals.filter((vertical) => vertical.id !== primaryCategoryId);

  const choosePrimary = useCallback(
    (id: string, byHand: boolean) => {
      pickedByHand.current = byHand || pickedByHand.current;
      const dropped = new Set([id, ...(primary ? categoryIdsUnder(primary) : [])]);
      onPrimaryChange(id);
      onAdditionalIdsChange(additionalIds.filter((item) => !dropped.has(item)));
    },
    [primary, additionalIds, onPrimaryChange, onAdditionalIdsChange],
  );

  useEffect(() => {
    if (!pickedByHand.current && recommended.length > 0 && recommended[0].id !== primaryCategoryId) {
      choosePrimary(recommended[0].id, false);
    }
  }, [recommended, primaryCategoryId, choosePrimary]);

  function toggle(id: string) {
    props.onAdditionalIdsChange(additionalIds.includes(id) ? additionalIds.filter((item) => item !== id) : [...additionalIds, id]);
  }

  if (failed) return <AlertMessage>{copy.loadError}</AlertMessage>;
  if (!tree) {
    return (
      <p className="flex items-center gap-2 text-sm text-muted">
        <Loader2 aria-hidden className="size-4 animate-spin" />
        {copy.loading}
      </p>
    );
  }

  return (
    <div className="space-y-6">
      <FieldShell
        id="primaryCategoryId"
        label={copy.primary}
        error={props.primaryError}
        hint={businessTypeLabel ? fillTemplate(copy.primaryHint, { type: businessTypeLabel.toLowerCase() }) : copy.primaryHintNone}
      >
        <select
          id="primaryCategoryId"
          value={primaryCategoryId ?? ""}
          onChange={(event) => choosePrimary(event.target.value, true)}
          aria-invalid={props.primaryError ? true : undefined}
          className={`${CONTROL_BASE} ${props.primaryError ? CONTROL_INVALID : CONTROL_VALID}`}
        >
          <option value="">{copy.selectPrimary}</option>
          {recommended.length > 0 ? (
            <optgroup label={copy.recommended}>
              {recommended.map((vertical) => (
                <option key={vertical.id} value={vertical.id}>
                  {vertical.name}
                </option>
              ))}
            </optgroup>
          ) : null}
          <optgroup label={recommended.length > 0 ? copy.others : copy.primary}>
            {others.map((vertical) => (
              <option key={vertical.id} value={vertical.id}>
                {vertical.name}
              </option>
            ))}
          </optgroup>
        </select>
      </FieldShell>

      {primary && subcategories.length > 0 ? (
        <div className="space-y-2">
          <p className="text-sm font-semibold text-forest-950">{fillTemplate(copy.offerIn, { name: primary.name })}</p>
          <p className="text-sm text-muted">{copy.pickAll}</p>
          <div className="flex flex-wrap gap-2">
            {subcategories.map((choice) => (
              <CategoryChip key={choice.id} label={choice.path} selected={additionalIds.includes(choice.id)} onToggle={() => toggle(choice.id)} />
            ))}
          </div>
        </div>
      ) : null}

      {primary && otherVerticals.length > 0 ? (
        <div className="space-y-2">
          <p className="text-sm font-semibold text-forest-950">{copy.alsoSell}</p>
          <p className="text-sm text-muted">{copy.alsoSellHint}</p>
          <div className="flex flex-wrap gap-2">
            {otherVerticals.map((vertical) => (
              <CategoryChip key={vertical.id} label={vertical.name} selected={additionalIds.includes(vertical.id)} onToggle={() => toggle(vertical.id)} />
            ))}
          </div>
        </div>
      ) : null}

      <CategorySuggestionField copy={copy} suggestions={props.suggestions} onSuggestionsChange={props.onSuggestionsChange} />
    </div>
  );
}
