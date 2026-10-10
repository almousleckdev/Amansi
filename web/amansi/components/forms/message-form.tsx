"use client";

import { Mail } from "lucide-react";
import { useState, type FormEvent } from "react";
import { WhatsappGlyph } from "@/components/layout/whatsapp-glyph";
import { CONTACT_EMAIL, WHATSAPP_NUMBER } from "@/lib/config/contact";
import { composeMessage } from "@/lib/forms/compose-message";
import type { FormFieldDefinition } from "@/lib/forms/form-field-definition";
import type { FormMessages } from "@/lib/forms/form-messages";
import { validateForm } from "@/lib/forms/validate-form";
import { FormInput } from "./form-input";

type Channel = "whatsapp" | "email";

type MessageFormProps = {
  fields: FormFieldDefinition[];
  messages: FormMessages;
  greeting: string;
  emailSubject: string;
  whatsappLabel: string;
  emailLabel: string;
  note: string;
};

export function MessageForm({ fields, messages, greeting, emailSubject, whatsappLabel, emailLabel, note }: MessageFormProps) {
  const [values, setValues] = useState<Record<string, string>>({});
  const [errors, setErrors] = useState<Record<string, string>>({});

  function update(name: string, value: string) {
    setValues((current) => ({ ...current, [name]: value }));
    setErrors((current) => {
      if (!current[name]) return current;
      const next = { ...current };
      delete next[name];
      return next;
    });
  }

  function send(channel: Channel) {
    const found = validateForm(fields, values, messages);
    setErrors(found);
    if (Object.keys(found).length > 0) {
      document.getElementById(`field-${Object.keys(found)[0]}`)?.focus();
      return;
    }
    const text = composeMessage(greeting, fields, values);
    const url =
      channel === "whatsapp"
        ? `https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(text)}`
        : `mailto:${CONTACT_EMAIL}?subject=${encodeURIComponent(emailSubject)}&body=${encodeURIComponent(text)}`;
    if (channel === "whatsapp") window.open(url, "_blank", "noopener,noreferrer");
    else window.location.href = url;
  }

  function onSubmit(event: FormEvent) {
    event.preventDefault();
    send("whatsapp");
  }

  return (
    <form noValidate onSubmit={onSubmit} className="space-y-5">
      <div className="grid gap-4 sm:grid-cols-2">
        {fields.map((field) => (
          <FormInput key={field.name} field={field} value={values[field.name] ?? ""} error={errors[field.name]} onChange={(value) => update(field.name, value)} />
        ))}
      </div>
      <div className="flex flex-wrap gap-3">
        <button
          type="submit"
          className="inline-flex items-center gap-2.5 rounded-full bg-[#1ebe5a] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[#19a84f] active:scale-[0.98]"
        >
          <WhatsappGlyph className="size-4" />
          {whatsappLabel}
        </button>
        <button
          type="button"
          onClick={() => send("email")}
          className="inline-flex items-center gap-2.5 rounded-full border border-forest-900/25 px-5 py-2.5 text-sm font-semibold text-forest-900 transition hover:border-forest-900 hover:bg-forest-900/5 active:scale-[0.98]"
        >
          <Mail aria-hidden className="size-4" />
          {emailLabel}
        </button>
      </div>
      <p className="max-w-xl text-sm leading-relaxed text-muted">{note}</p>
    </form>
  );
}
