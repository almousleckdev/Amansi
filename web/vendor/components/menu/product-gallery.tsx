"use client";

import { useState } from "react";
import { ChevronLeft, ChevronRight, ImageOff } from "lucide-react";
import { cn } from "cn";
import type { ProductImage } from "@/lib/menu/product-image";

export function ProductGallery({ images, productName }: { images: ProductImage[]; productName: string }) {
  const [index, setIndex] = useState(0);

  if (images.length === 0) {
    return (
      <div className="flex aspect-[4/3] w-full flex-col items-center justify-center gap-2 rounded-xl border bg-muted text-muted-foreground">
        <ImageOff className="size-6" />
        <p className="text-sm">No images yet</p>
      </div>
    );
  }

  const current = Math.min(index, images.length - 1);
  const go = (step: number) => setIndex((value) => (Math.min(value, images.length - 1) + step + images.length) % images.length);

  return (
    <div className="flex flex-col gap-2">
      <div className="relative aspect-[4/3] w-full overflow-hidden rounded-xl border bg-muted">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img src={images[current].url} alt={`${productName}, image ${current + 1} of ${images.length}`} className="size-full object-cover" />
        {images.length > 1 ? (
          <>
            <button
              type="button"
              aria-label="Previous image"
              onClick={() => go(-1)}
              className="absolute top-1/2 left-2 flex size-8 -translate-y-1/2 items-center justify-center rounded-full bg-background/90 shadow"
            >
              <ChevronLeft className="size-4" />
            </button>
            <button
              type="button"
              aria-label="Next image"
              onClick={() => go(1)}
              className="absolute top-1/2 right-2 flex size-8 -translate-y-1/2 items-center justify-center rounded-full bg-background/90 shadow"
            >
              <ChevronRight className="size-4" />
            </button>
            <span className="absolute right-2 bottom-2 rounded-full bg-black/60 px-2 py-0.5 text-xs text-white">
              {current + 1} / {images.length}
            </span>
          </>
        ) : null}
      </div>
      {images.length > 1 ? (
        <ul className="grid grid-cols-6 gap-2">
          {images.map((image, position) => (
            <li key={image.id}>
              <button
                type="button"
                aria-label={`Show image ${position + 1}`}
                aria-current={position === current}
                onClick={() => setIndex(position)}
                className={cn(
                  "block aspect-square w-full overflow-hidden rounded-md border-2 transition-opacity",
                  position === current ? "border-primary" : "border-transparent opacity-70 hover:opacity-100",
                )}
              >
                {/* eslint-disable-next-line @next/next/no-img-element */}
                <img src={image.url} alt="" className="size-full object-cover" />
              </button>
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}
