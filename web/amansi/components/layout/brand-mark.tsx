import Image from "next/image";
import Link from "next/link";

type BrandMarkProps = {
  href: string;
  label: string;
  tone?: "light" | "dark";
};

export function BrandMark({ href, label, tone = "light" }: BrandMarkProps) {
  const text = tone === "light" ? "text-forest-900" : "text-white";
  return (
    <Link href={href} aria-label={label} className="flex items-center gap-3">
      <span className="grid h-11 w-12 place-items-center rounded-xl bg-white ring-1 ring-forest-900/10">
        <Image src="/brand/mark.png" alt="" width={260} height={190} className="h-8 w-auto" priority />
      </span>
      <span className={`font-display text-2xl font-extrabold tracking-tight ${text}`}>Naddina</span>
    </Link>
  );
}
