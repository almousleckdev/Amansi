"use client";

import { useEffect, useRef, type ReactNode } from "react";
import type { RevealDirection } from "./reveal-direction";

type RevealProps = {
  children: ReactNode;
  delay?: number;
  from?: RevealDirection;
  className?: string;
};

export function Reveal({ children, delay = 0, from = "up", className = "" }: RevealProps) {
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const element = ref.current;
    if (!element) return;
    const observer = new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) {
          element.dataset.reveal = "in";
          observer.disconnect();
        }
      },
      { threshold: 0.12, rootMargin: "0px 0px -40px 0px" },
    );
    observer.observe(element);
    return () => observer.disconnect();
  }, []);

  return (
    <div ref={ref} data-reveal="" data-from={from} className={className} style={{ transitionDelay: `${delay}ms` }}>
      {children}
    </div>
  );
}
