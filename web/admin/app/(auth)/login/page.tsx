import { Suspense } from "react";
import Image from "next/image";
import type { Metadata } from "next";
import { CheckCircle2, Globe, Languages, ScrollText, ShieldCheck } from "lucide-react";
import { LoginForm } from "@/components/forms/login-form";

export const metadata: Metadata = {
  title: "Sign in — Amansi Admin",
};

const ACTIVE_ROUTERS = [
  { name: "Accra Gateway (ACC-HUB-01)", region: "GH-GRA", latency: "14ms" },
  { name: "Lagos Gateway (LOS-HUB-02)", region: "NG-NDPR", latency: "21ms" },
  { name: "Abidjan Gateway (ABJ-HUB-01)", region: "CI-ARTCI", latency: "26ms" },
];

const CERTIFICATIONS = [
  "ISO 27001 & SOC2 Type II Certified",
  "GDPR Compliant",
  "Ghana GRA Certified",
  "Nigeria NDPR",
  "Côte d'Ivoire ARTCI",
];

export default function LoginPage() {
  return (
    <div className="mx-auto flex min-h-svh max-w-6xl flex-col gap-8 px-6 py-10">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex items-center gap-3">
          <Image src="/logo/icon.png" alt="Amansi" width={319} height={319} className="size-9 object-contain" priority />
          <span className="text-xl font-bold tracking-wide">AMANSI</span>
          <span className="h-6 w-px bg-border" />
          <span className="text-sm font-medium tracking-wide text-muted-foreground uppercase">Platform Command</span>
        </div>
        <div className="flex items-center gap-5 text-sm text-muted-foreground">
          <span className="flex items-center gap-1.5">
            <span className="size-2 rounded-full bg-success" />
            <span className="font-medium tracking-wide uppercase">Nodes Operational</span>
          </span>
          <span className="flex items-center gap-1.5">
            <Globe className="size-4" />
            <span className="font-semibold text-foreground">EN</span>
            <span className="cursor-not-allowed">/ FR / AR</span>
          </span>
        </div>
      </header>

      <div className="flex flex-wrap items-center justify-between gap-2 rounded-lg border bg-card px-5 py-3 text-sm text-muted-foreground">
        <div className="flex items-center gap-3">
          <span>PROD-CLUSTER-WA-01</span>
          <span className="flex items-center gap-1.5">
            <span className="size-2 rounded-full bg-success" />
            Kafka Mutual TLS Secured
          </span>
        </div>
        <div className="flex items-center gap-3">
          <span className="flex items-center gap-1.5">
            <CheckCircle2 className="size-4 text-success" />
            All 8 Regional Gateways Operational
          </span>
          <span>•</span>
          <span>STOMP v1.2</span>
        </div>
      </div>

      <div className="grid flex-1 gap-6 lg:grid-cols-2">
        <div className="flex flex-col gap-8 rounded-xl border bg-card p-8">
          <div className="flex flex-col items-center gap-5 text-center">
            <Image src="/logo/logo.png" alt="Amansi" width={677} height={369} className="h-24 w-auto object-contain" />
            <span className="rounded-full bg-muted px-3 py-1 text-xs font-medium tracking-wide text-muted-foreground uppercase">
              Tier-1 Access Control
            </span>
            <div className="space-y-2">
              <h1 className="text-3xl font-bold tracking-tight">Platform Command Console</h1>
              <p className="mx-auto max-w-sm text-base text-muted-foreground">
                Restricted administrative gateway for West Africa marketplace operations (GH · NG · CI).
              </p>
            </div>
          </div>

          <div className="rounded-lg border bg-muted/30 p-4">
            <div className="mb-3 flex items-center justify-between text-xs font-medium tracking-wide text-muted-foreground uppercase">
              <span>Active Core Routers</span>
              <span>Synchronized</span>
            </div>
            <div className="flex flex-col gap-3">
              {ACTIVE_ROUTERS.map((router) => (
                <div key={router.name} className="flex items-center justify-between text-sm">
                  <span className="flex items-center gap-2">
                    <span className="size-1.5 rounded-full bg-success" />
                    {router.name}
                  </span>
                  <span className="text-xs text-muted-foreground">
                    {router.region} • {router.latency}
                  </span>
                </div>
              ))}
            </div>
          </div>

          <div className="flex gap-3 rounded-lg border border-amber-200 bg-amber-50 p-4 text-amber-900 dark:border-amber-900/40 dark:bg-amber-950/30 dark:text-amber-200">
            <ShieldCheck className="mt-0.5 size-5 shrink-0" />
            <p className="text-sm leading-relaxed">
              <span className="font-semibold tracking-wide uppercase">Security &amp; Telemetry Notice. </span>
              Protected enterprise resource. All access attempts, session IP addresses, and command executions are
              cryptographically hashed and logged to immutable audit storage (
              <span className="font-medium">Trace ID: sec-auth-8f2a991</span>
              ). Unauthorized access is strictly prohibited under applicable cybercrime legislation.
            </p>
          </div>
        </div>

        <Suspense>
          <LoginForm />
        </Suspense>
      </div>

      <div className="flex flex-wrap items-center justify-between gap-3 rounded-lg border bg-card px-5 py-4 text-sm text-muted-foreground">
        <div className="flex flex-col gap-1.5">
          <span className="flex items-center gap-1.5">
            <Languages className="size-4" />
            LOCALE: <span className="font-semibold text-foreground">English</span>
            <span className="cursor-not-allowed">Français</span>
          </span>
          <span className="flex items-center gap-1.5">
            <Globe className="size-4" />
            GATEWAY NODE: West Africa Hub (Accra / Lagos / Abidjan)
          </span>
        </div>
        <div className="text-right text-xs">
          <p>v2.8.4-RELEASE • FIPS 140-3 Compliant</p>
          <p>Zero Trust Network Access</p>
        </div>
      </div>

      <footer className="flex flex-wrap items-center justify-between gap-3 pb-2 text-xs text-muted-foreground">
        <span className="flex flex-wrap items-center gap-2">
          <ScrollText className="size-3.5" />
          {CERTIFICATIONS.join(" • ")}
        </span>
        <span>© {new Date().getFullYear()} Amansi Platform Command</span>
      </footer>
    </div>
  );
}
