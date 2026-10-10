"use client";

import Image from "next/image";
import { useEffect, useRef } from "react";
import { LAPTOP_CLOSED_ANGLE, LAPTOP_DEPTH_RATIO, LAPTOP_FLAT_SCALE, LAPTOP_HINGE_COMPENSATION } from "./laptop-geometry";

type ScrollLaptopProps = {
  alt: string;
  title: string;
  body: string;
};

export function ScrollLaptop({ alt, title, body }: ScrollLaptopProps) {
  const track = useRef<HTMLDivElement>(null);
  const lidPivot = useRef<HTMLDivElement>(null);
  const lidFold = useRef<HTMLDivElement>(null);
  const lidShade = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const trackElement = track.current;
    const pivot = lidPivot.current;
    const fold = lidFold.current;
    const shade = lidShade.current;
    if (!trackElement || !pivot || !fold || !shade) return;
    const reduced = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    let frame = 0;

    const update = () => {
      frame = 0;
      const rect = trackElement.getBoundingClientRect();
      const scrollable = rect.height - window.innerHeight;
      const raw = reduced ? 1 : -rect.top / Math.max(scrollable, 1);
      const progress = Math.min(1, Math.max(0, raw / 0.6));
      const open = progress * progress * (3 - 2 * progress);
      shade.style.opacity = String(0.4 * (1 - open));
      if (open >= 0.999) {
        pivot.style.transform = "none";
        fold.style.transform = "none";
        return;
      }
      const depth = fold.offsetHeight * LAPTOP_DEPTH_RATIO;
      const angle = LAPTOP_CLOSED_ANGLE * (1 - open);
      const flat = LAPTOP_FLAT_SCALE + (1 - LAPTOP_FLAT_SCALE) * open;
      pivot.style.transform = `translateY(${Math.round(open * depth * LAPTOP_HINGE_COMPENSATION)}px) translateZ(${-Math.round(depth)}px) rotateX(${angle.toFixed(2)}deg)`;
      fold.style.transform = `scaleY(${flat.toFixed(3)})`;
    };

    const schedule = () => {
      if (!frame) frame = requestAnimationFrame(update);
    };

    const observer = new ResizeObserver(schedule);
    observer.observe(fold);
    update();
    window.addEventListener("scroll", schedule, { passive: true });
    return () => {
      observer.disconnect();
      window.removeEventListener("scroll", schedule);
      if (frame) cancelAnimationFrame(frame);
    };
  }, []);

  return (
    <section ref={track} className="relative h-[230vh] bg-mist">
      <div className="sticky top-[72px] flex h-[calc(100svh-72px)] flex-col items-center justify-center overflow-hidden px-5">
        <div className="mb-6 max-w-2xl text-center sm:mb-8">
          <h2 className="text-3xl font-extrabold text-forest-950 sm:text-5xl">{title}</h2>
          <p className="mt-3 text-lg text-muted">{body}</p>
        </div>
        <div
          className="w-full max-w-[min(1180px,100%,calc((100svh-340px)*1.68))]"
          style={{ perspective: "2600px", perspectiveOrigin: "50% -70%" }}
        >
          <div className="relative [transform-style:preserve-3d]">
            <div ref={lidPivot} className="origin-bottom [transform-style:preserve-3d]">
              <div ref={lidFold} className="relative origin-bottom [transform-style:preserve-3d]">
                <Image
                  src="/vendor/laptop-lid.png"
                  alt={alt}
                  width={1880}
                  height={1086}
                  priority
                  quality={95}
                  sizes="(min-width: 1280px) 1180px, 100vw"
                  className="block h-auto w-full [backface-visibility:hidden]"
                />
                <div ref={lidShade} aria-hidden className="absolute inset-0 rounded-[3.2%/5.4%] bg-forest-950 [backface-visibility:hidden]" style={{ opacity: 0.4 }} />
                <div
                  aria-hidden
                  className="absolute inset-0 rounded-[3.2%/5.4%] bg-gradient-to-b from-[#ece6dc] to-[#d6cdbf] [backface-visibility:hidden] [transform:rotateX(180deg)]"
                />
              </div>
            </div>
            <Image src="/vendor/laptop-base.png" alt="" aria-hidden width={1880} height={52} quality={95} sizes="(min-width: 1280px) 1180px, 100vw" className="relative block h-auto w-full" />
          </div>
        </div>
      </div>
    </section>
  );
}
