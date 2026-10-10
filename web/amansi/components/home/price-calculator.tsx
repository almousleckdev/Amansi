"use client";

import { useState } from "react";
import { quoteOrder } from "@/lib/pricing/quote";
import { formatFcfa } from "@/lib/pricing/format-fcfa";
import type { Dictionary } from "@/lib/i18n/dictionary";
import type { Locale } from "@/lib/i18n/locale";
import { PriceLine } from "./price-line";
import { PriceSlider } from "./price-slider";

type PriceCalculatorProps = {
  lang: Locale;
  copy: Dictionary["home"]["pricing"];
};

export function PriceCalculator({ lang, copy }: PriceCalculatorProps) {
  const [food, setFood] = useState(8000);
  const [distance, setDistance] = useState(4);
  const quote = quoteOrder(food, distance);

  return (
    <div className="grid overflow-hidden rounded-[32px] shadow-[0_30px_60px_-30px_rgba(10,42,34,0.45)] lg:grid-cols-2">
      <div className="space-y-9 bg-white p-7 sm:p-10">
        <PriceSlider
          id="food"
          label={copy.foodLabel}
          value={food}
          min={1000}
          max={30000}
          step={500}
          display={formatFcfa(food, lang)}
          onChange={setFood}
        />
        <PriceSlider
          id="distance"
          label={copy.distanceLabel}
          value={distance}
          min={1}
          max={15}
          step={0.5}
          display={`${distance.toLocaleString(lang === "fr" ? "fr-FR" : "en-US")} ${copy.kmUnit}`}
          onChange={setDistance}
        />
        <p className="text-sm leading-relaxed text-muted">{copy.disclaimer}</p>
      </div>
      <div className="bg-forest-900 p-7 text-white sm:p-10">
        <dl className="divide-y divide-white/15">
          <PriceLine label={copy.food} value={formatFcfa(quote.foodTotal, lang)} />
          <PriceLine label={copy.delivery} value={formatFcfa(quote.deliveryFee, lang)} />
          <PriceLine label={copy.service} value={formatFcfa(quote.serviceFee, lang)} />
        </dl>
        <div className="mt-4 flex items-end justify-between gap-4 border-t-2 border-ochre-500 pt-6" aria-live="polite">
          <span className="text-lg font-semibold">{copy.total}</span>
          <span className="font-display text-3xl font-extrabold tabular-nums text-ochre-400 sm:text-4xl">
            {formatFcfa(quote.total, lang)}
          </span>
        </div>
        <p className="mt-6 rounded-xl bg-white/10 px-4 py-3 text-sm text-forest-100">{copy.restaurantNote}</p>
      </div>
    </div>
  );
}
