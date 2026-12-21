"use client";

import { Mail } from "lucide-react";
import { useState, type FormEvent } from "react";
import { WhatsappGlyph } from "@/components/layout/whatsapp-glyph";
import { WHATSAPP_NUMBER } from "@/lib/config/contact";
import { composeMessage } from "@/lib/forms/compose-message";
import type { ContactSendResult } from "@/lib/forms/contact-send-result";
import { sendContactMessage } from "@/lib/forms/send-contact-message";
import type { MessageStatusMessages } from "@/lib/forms/message-status-messages";
import type { FormFieldDefinition } from "@/lib/forms/form-field-definition";
import type { FormMessages } from "@/lib/forms/form-messages";
import { validateForm } from "@/lib/forms/validate-form";
import { FormInput } from "./form-input";

type Status = "idle" | "sending" | ContactSendResult;

type MessageFormProps = {
  fields: FormFieldDefinition[];
  messages: FormMessages;
  greeting: string;
  statusMessages: MessageStatusMessages;
  whatsappLabel: string;
  emailLabel: string;
  note: string;
};

export function MessageForm({ fields, messages, greeting, statusMessages, whatsappLabel, emailLabel, note }: MessageFormProps) {
  const [values, setValues] = useState<Record<string, string>>({});
  const [errors, setErrors] = useState<Record<string, string>>({});
  const [honeypot, setHoneypot] = useState("");
  const [status, setStatus] = useState<Status>("idle");

  function update(name: string, value: string) {
    setValues((current) => ({ ...current, [name]: value }));
    setErrors((current) => {
      if (!current[name]) return current;
      const next = { ...current };
      delete next[name];
      return next;
    });
  }

  function validated(): boolean {
    const found = validateForm(fields, values, messages);
    setErrors(found);
    if (Object.keys(found).length > 0) {
      document.getElementById(`field-${Object.keys(found)[0]}`)?.focus();
      return false;
    }
    return true;
  }

  function sendWhatsapp() {
    if (!validated()) return;
    const text = composeMessage(greeting, fields, values);
    window.open(`https://wa.me/${WHATSAPP_NUMBER}?text=${encodeURIComponent(text)}`, "_blank", "noopener,noreferrer");
  }

  async function sendEmail() {
    if (!validated()) return;
    const topic = fields.find((field) => field.type === "select");
    const topicLabel = topic?.options?.find((option) => option.value === values[topic.name])?.label;
    setStatus("sending");
    const result = await sendContactMessage(
      {
        senderName: (values.name ?? "").trim(),
        senderEmail: (values.email ?? "").trim(),
        senderPhone: (values.phone ?? "").trim() || undefined,
        subject: topicLabel ? `${greeting} - ${topicLabel}` : greeting,
        body: composeMessage(greeting, fields, values),
      },
      honeypot,
    );
    setStatus(result);
    if (result === "sent") setValues({});
  }

  function onSubmit(event: FormEvent) {
    event.preventDefault();
    void sendEmail();
  }

  return (
    <form noValidate onSubmit={onSubmit} className="relative space-y-5">
      <div className="grid gap-4 sm:grid-cols-2">
        {fields.map((field) => (
          <FormInput key={field.name} field={field} value={values[field.name] ?? ""} error={errors[field.name]} onChange={(value) => update(field.name, value)} />
        ))}
      </div>
      <input
        type="text"
        name="website"
        value={honeypot}
        onChange={(event) => setHoneypot(event.target.value)}
        tabIndex={-1}
        autoComplete="off"
        aria-hidden
        className="absolute -left-[9999px] h-0 w-0 opacity-0"
      />
      <div className="flex flex-wrap gap-3">
        <button
          type="submit"
          disabled={status === "sending"}
          className="inline-flex items-center gap-2.5 rounded-full bg-forest-900 px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-forest-800 active:scale-[0.98] disabled:cursor-wait disabled:opacity-70"
        >
          <Mail aria-hidden className="size-4" />
          {status === "sending" ? statusMessages.sending : emailLabel}
        </button>
        <button
          type="button"
          onClick={sendWhatsapp}
          className="inline-flex items-center gap-2.5 rounded-full bg-[#1ebe5a] px-5 py-2.5 text-sm font-semibold text-white transition hover:bg-[#19a84f] active:scale-[0.98]"
        >
          <WhatsappGlyph className="size-4" />
          {whatsappLabel}
        </button>
      </div>
      <div role="status" aria-live="polite">
        {status === "sent" || status === "failed" || status === "limited" ? (
          <p className={`rounded-2xl px-4 py-3 text-sm font-semibold ${status === "sent" ? "bg-forest-100 text-forest-900" : "bg-clay-500/10 text-clay-500"}`}>
            {statusMessages[status]}
          </p>
        ) : null}
      </div>
      <p className="max-w-xl text-sm leading-relaxed text-muted">{note}</p>
    </form>
  );
}
