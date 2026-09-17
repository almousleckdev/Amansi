import type { CSSProperties } from "react";

export type SkeletonProps = {
  width?: string | number;
  height?: string | number;
  radius?: string | number;
  circle?: boolean;
  className?: string;
};

export function Skeleton({
  width = "100%",
  height = "1rem",
  radius = "0.5rem",
  circle = false,
  className = "",
}: SkeletonProps) {
  const style: CSSProperties = {
    width,
    height,
    borderRadius: circle ? "9999px" : radius,
  };

  return (
    <span
      role="presentation"
      aria-hidden="true"
      style={style}
      className={`inline-block bg-gradient-to-r from-amansi-shimmer-base via-amansi-shimmer-highlight to-amansi-shimmer-base bg-[length:200%_100%] motion-reduce:animate-none animate-amansi-shimmer ${className}`}
    />
  );
}
