import { useId } from "react";

type BogolanBandProps = {
  className?: string;
  height?: number;
};

export function BogolanBand({ className = "", height = 40 }: BogolanBandProps) {
  const id = useId();
  return (
    <svg aria-hidden role="presentation" className={`block w-full overflow-hidden ${className}`} height={height}>
      <defs>
        <pattern id={id} width="80" height="40" patternUnits="userSpaceOnUse">
          <path d="M0 20 L10 8 L20 20 L30 8 L40 20" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="square" />
          <path d="M0 32 L10 20 L20 32 L30 20 L40 32" fill="none" stroke="currentColor" strokeWidth="2.5" strokeLinecap="square" opacity="0.55" />
          <circle cx="60" cy="10" r="3" fill="currentColor" />
          <circle cx="72" cy="10" r="3" fill="currentColor" />
          <path d="M52 26 H68 M60 18 V34" stroke="currentColor" strokeWidth="2.5" strokeLinecap="square" />
          <circle cx="74" cy="30" r="2" fill="currentColor" opacity="0.55" />
        </pattern>
      </defs>
      <g className="animate-slide">
        <rect x="0" y="0" height="100%" style={{ width: "calc(100% + 80px)" }} fill={`url(#${id})`} />
      </g>
    </svg>
  );
}
