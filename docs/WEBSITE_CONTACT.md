# Website contact and partnership messages

Status: built with the website motion and full-height hero change. Open questions are at the end.

## Problem

The "Send by email" button on `/contact` and `/partner-up` only opened the visitor's own mail app (`mailto:`). On a phone without a configured mail app, or on a shared computer, nothing was sent and the team never knew. Nothing reached Naddina unless the visitor finished the email themselves.

## Decision

The email button sends the message through the backend, which mails it to the Naddina team. WhatsApp stays as the second channel and still opens WhatsApp with the message ready.

## Flow

1. The visitor fills the form. The browser validates it (name, a valid e-mail, subject, message).
2. The browser posts to the website's own `POST /api/contact` (BFF). It adds a hidden honeypot field that real visitors never fill.
3. The BFF drops honeypot submissions silently (returns success), validates again, and calls `POST /api/v1/public/contact-messages` on the backend.
4. The backend validates, rate limits, and sends one e-mail to `amansi.mail.contact-recipient` (default `contact@naddinaexpress.com`). The visitor's address is the Reply-To, never the From.
5. The visitor sees a confirmation, or a clear error with the WhatsApp alternative.

## Backend rules

- Public endpoint, no login. Response 202 with no body.
- Fields: sender name (max 100), sender e-mail (valid, max 254), optional phone (max 30), subject (max 150), message (max 4000).
- Rate limits (Redis): 3 messages per hour per sender e-mail, 100 per hour overall. Over the limit: 429 `RATE_LIMITED`.
- Line breaks are removed from the name and subject (no header injection). The body is escaped in the HTML part.
- If the mail server fails: 503, nothing is stored. No message is kept in the database.
- Nothing is stored: the e-mail is the only copy.

## Privacy

The visitor's name, e-mail, phone and message are sent to the Naddina mailbox and nowhere else. The page note tells the visitor this.

## Open questions

- Which mailbox receives the messages in production? Default is `contact@naddinaexpress.com`. Set `AMANSI_CONTACT_RECIPIENT` to change it.
- Should an automatic acknowledgement e-mail go back to the visitor? Not built.
