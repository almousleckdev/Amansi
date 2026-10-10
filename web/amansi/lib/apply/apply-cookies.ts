import "server-only";
import { cookies } from "next/headers";
import { APPLY_COOKIE_MAX_AGE_SECONDS } from "./cookie-names";

export async function setApplyCookie(name: string, value: string): Promise<void> {
  const store = await cookies();
  store.set(name, value, {
    httpOnly: true,
    secure: process.env.NODE_ENV === "production",
    sameSite: "lax",
    path: "/",
    maxAge: APPLY_COOKIE_MAX_AGE_SECONDS,
  });
}

export async function readApplyCookie(name: string): Promise<string | undefined> {
  const store = await cookies();
  return store.get(name)?.value;
}

export async function clearApplyCookies(...names: string[]): Promise<void> {
  const store = await cookies();
  names.forEach((name) => store.delete(name));
}
