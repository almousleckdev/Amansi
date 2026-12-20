import Link from "next/link";
import { Container } from "@/components/ui/container";

export default function NotFound() {
  return (
    <Container className="py-32 text-center">
      <p className="font-display text-8xl font-extrabold text-ochre-500">404</p>
      <h1 className="mt-6 text-4xl font-extrabold text-forest-950">Not on the menu · Pas au menu</h1>
      <p className="mx-auto mt-4 max-w-md text-muted">
        This page does not exist. · Cette page n&apos;existe pas.
      </p>
      <Link href="/" className="mt-8 inline-flex rounded-full bg-forest-900 px-5 py-2.5 text-sm font-semibold text-white">
        Naddina
      </Link>
    </Container>
  );
}
