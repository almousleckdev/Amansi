import Image from "next/image";
import type { ScreenImage } from "@/lib/config/screen-image";

type ScreenPictureProps = {
  screen: ScreenImage;
  alt: string;
  sizes: string;
  priority?: boolean;
  className?: string;
};

export function ScreenPicture({ screen, alt, sizes, priority = false, className = "" }: ScreenPictureProps) {
  return (
    <Image
      src={screen.src}
      alt={alt}
      width={screen.width}
      height={screen.height}
      sizes={sizes}
      priority={priority}
      quality={95}
      className={`h-auto w-full drop-shadow-[0_30px_50px_rgba(10,42,34,0.28)] ${className}`}
    />
  );
}
