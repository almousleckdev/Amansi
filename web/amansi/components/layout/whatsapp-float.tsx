import { WHATSAPP_NUMBER } from "@/lib/config/contact";
import { WhatsappGlyph } from "./whatsapp-glyph";

type WhatsappFloatProps = {
  label: string;
  greeting: string;
};

export function WhatsappFloat({ label, greeting }: WhatsappFloatProps) {
  const href = `https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(greeting)}`;
  return (
    <a
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={label}
      title={label}
      className="group fixed bottom-5 right-5 z-50 grid size-14 place-items-center rounded-full bg-[#25d366] text-white shadow-[0_10px_30px_-6px_rgba(0,0,0,0.45)] transition hover:scale-105 active:scale-95 sm:bottom-7 sm:right-7 sm:size-16"
    >
      <span aria-hidden className="absolute inset-0 animate-ping rounded-full bg-[#25d366]/40 [animation-duration:2.6s]" />
      <WhatsappGlyph className="relative size-8" />
    </a>
  );
}
