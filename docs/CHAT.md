# Chat

Status: implemented on the backend (module `chat`); customer app, rider app, vendor app (2026-12-30), vendor panel and admin support inbox consume it. The three apps set it up through `chatOverrides` in `packages/chat`. Confirmed by the Project Owner on 2026-10-08.

Chat is its own bounded context. It is not part of Notifications: a chat message is never stored as a notification. The only link is the push fallback, which reuses the Notifications push pipeline to wake a device that is not connected.

## Conversations

| Kind | Between | Available when |
|---|---|---|
| `CUSTOMER_VENDOR` | one customer and one restaurant, a single permanent thread for all their orders | the customer has a paid order with that restaurant that is not ended, or an open table booking (from the request until the visit ends); otherwise the thread is read-only |
| `VENDOR_RIDER` | the restaurant and the rider of the order | a rider has accepted (is assigned to) the delivery |
| `CUSTOMER_RIDER` | the customer and the rider of the order | the rider has picked the order up from the restaurant (before that the chat exists but is read-only: `409 CHAT_BEFORE_PICKUP`, "You can chat with the rider once the order has been picked up from the restaurant.") |
| `SUPPORT` | one customer, restaurant or rider and Amansi Support | always, independent of any order |

- A conversation has exactly two parties. A party is `CUSTOMER` (customer id), `VENDOR` (business id, shared by all the staff of the business), `RIDER` (driver id) or `SUPPORT` (one fixed id for all Amansi staff).
- The customer and restaurant share one thread (`order_id` is empty) however many orders they have. Each message stores the order it was sent for (`order_id`, `order_reference`), so clients draw an "Order AMS-123" divider when the order changes. The thread is never suspended; whether it can be written to is computed on each call from the running orders between the two parties, and clients are told when the last one ends. A customer opens it from the restaurant page with `POST /conversations/restaurants {businessId}`; without a thread and without a running order the answer is `409 CHAT_NO_ORDER` ("Place an order to chat with this restaurant."). Rider chats stay per order.
- The next open booking of the two parties is shown at the top of their thread (day, guests, table numbers once accepted). When the restaurant moves an accepted booking to another table, the thread gets a `TABLE_CHANGED` line with the new numbers, then the restaurant's optional word as a normal message (V119). Rules: `docs/superpowers/specs/2026-12-31-table-bookings-design.md`.
- Order conversations are created on demand: when a participant lists their chats (every active order gets its chats, a rider chat only once a rider is assigned) or opens one with `POST /conversations/orders`. Creation is idempotent (unique per order, kind and pair).
- Every person always has one `SUPPORT` conversation, created on first listing, always first in the list, shown with the Amansi logo.
- Nothing about who the parties are comes from the request. The caller is the authenticated account (the business comes from the staff member's tenant context); the order, its customer, restaurant and assigned rider are read server-side. An unknown conversation and a conversation of someone else both answer `404`.

## Lifecycle

- An order conversation is `ACTIVE` while the order is running. It becomes `SUSPENDED` (read-only) when the order reaches `DELIVERED`, `CANCELLED` or `REJECTED`.
- `DELIVERED` happens only when the rider enters the correct delivery code and the backend confirms it (`DriverDeliveryService.complete`), so a wrong code never ends a chat.
- Suspension is enforced by the backend on every send and image upload: the order is re-checked on each call, and the suspension is also stored (by the `OrderStatusChanged` listener and lazily on access) with a `conversation_event` for audit. A suspended conversation answers `409 CHAT_ENDED` with the text **"This order has ended. You can view the chat history."**. History, marking as read and the support conversation stay available.
- A rider conversation also needs the rider to still be the assigned rider: if the rider gives up the delivery, that conversation becomes read-only for sending (`409 CHAT_RIDER_NOT_ASSIGNED`) while the other chats continue, and the new rider gets new conversations.

## Deleting a conversation

- Each party can delete a conversation from its own list (`DELETE /conversations/{id}`, `204`, idempotent). Nothing is destroyed: the party's `participant_state` records `hidden_at` and `cleared_through_sequence`, a `HIDDEN` event is written for audit, and the other side is unaffected.
- After deleting, the party sees only messages sent after the deletion, unread counts ignore the deleted ones, and the conversation comes back in the list as soon as a new message arrives.
- The vendor party is the business, so a deletion by one staff member hides the conversation for the whole business. The Amansi Support conversation cannot be deleted (`409 CHAT_SUPPORT_NOT_DELETABLE`).
- Apps swipe a conversation right to left to reveal a destructive **Delete** action and ask for confirmation; the vendor panel offers a delete button with a confirmation dialog. Finished order conversations are grouped in a collapsed **Past orders** section.

## Messages

- `TEXT` (1 to 2000 characters after trimming), `IMAGE` (an uploaded image with an optional caption) and `VOICE` (one recording, no text). `CALL` is a finished voice call with its outcome (`ANSWERED`, `REJECTED`, `MISSED`, `FAILED`) and, when answered, its duration; only the platform writes it, a client that sends it gets `400`, and only a missed call counts as unread. Messages are immutable and never deleted: the table is append-only for the application role, which is also the audit trail (sender role, sender account, time).
- In the apps a `CALL` is a small line in the conversation with "Call back", and the call button sits in the header of a customer–rider conversation. Both are hidden when calls are unavailable or the conversation is closed.
- Order inside a conversation is the `sequence`, allocated under a row lock on the conversation, so it is gapless and strictly increasing.
- Idempotency: the client generates `clientMessageId` for every message. Sending the same id again returns the stored message (`200` instead of `201`) and nothing is sent twice, even after the conversation ended or during a retry after a network drop.
- Status of your own messages: `SENT`, `DELIVERED` (the other side was connected, or has fetched it) and `READ` (the other side marked it read). Replying counts as having read everything before.
- Limits: 30 messages and 10 uploads (images and voice messages together) per minute per person.

## Images

- `POST .../conversations/{id}/images` (multipart `file`) checks the caller may send in the conversation, the type (JPEG, PNG or WebP), the size (5 MB) and the file signature (the bytes must match the declared type), then stores the image with the existing storage service (Cloudinary). Only a reference is kept in the database (`chat.image_upload`): never the file.
- The upload returns an `imageId`. The message carries only that `imageId`, never a URL, so no external address can be injected. The id is single-use and bound to the conversation and to the person who uploaded it.
- The image folder is named after the conversation id (a random UUID known only to the participants), so the URL cannot be guessed.

## Voice messages (2026-12-27)

- Customers, riders, restaurants and Support staff record in the chat: 1 second to 2 minutes (the 2 minutes are **assumed**, waiting for the Project Owner), 5 MB. MP4/M4A, WebM and Ogg are accepted and the bytes must match the type; the file is stored as M4A so every phone and browser can play it.
- `POST .../conversations/{id}/voice-notes` (multipart `file` and `durationMs`) follows the same rules as images: may send in the conversation, single-use `voiceId` bound to the conversation and the uploader (`chat.voice_upload`), no address chosen by a client.
- The duration comes from the sender's app and is only displayed.
- One voice message plays at a time. A recording that was not sent is deleted and leaves no file on the server.

## Real time

The backend serves STOMP over WebSocket at `/ws` (Spring messaging with the simple broker). The socket infrastructure (endpoint, tickets, authentication, registry, session sweep) is shared platform code in `com.amansi.platform.realtime` (`ARCHITECTURE.md` §4a); chat supplies its destinations and presence. Events fan out through Redis pub/sub (`chat:events`), so several backend instances each deliver to their own connections.

1. The client calls `POST /api/v1/{customer|driver|vendor}/chat/ws-ticket` (staff: `POST /api/v1/admin/chat/ws-ticket`, needs `SUPPORT_READ`) with its normal login. The answer holds a single-use `ticket` valid for 30 seconds, the `endpoint` and the one `partyTopic` the client may listen to.
2. The client opens the WebSocket and sends STOMP `CONNECT` with the header `ticket`. The ticket is redeemed once and bound to the login session and to the scope `chat` (a ticket issued for another feature, such as live tracking, cannot subscribe to chat); a new login elsewhere invalidates the connection (checked on every frame and every 30 seconds).
3. The client subscribes to its `partyTopic` only (`/topic/chat.party.{ROLE}.{id}`); any other destination ends the connection. The restaurant topic is shared by every logged-in staff member of the business.
4. Events (JSON in the frame body) have `type`: `MESSAGE` (with `message`), `DELIVERED` and `READ` (with `role` of who and `sequence`), `TYPING` (with `role`), `PRESENCE` (with `role` and `online`) and `CONVERSATION_ENDED`.
5. Typing is the only thing a client sends over the socket: `SEND /app/chat/conversations/{id}/typing` (throttled to one event per 2 seconds, only for participants of an active conversation). Everything else (send, read, history, upload) goes through the REST endpoints, so it shares authentication, validation, idempotency and error handling.

Recovery after a drop: reconnect with a new ticket, then call `GET .../messages?after={lastSequenceSeen}` to get what was missed, in order, and continue live. The client shows a message optimistically with its `clientMessageId`, and the `201` response (or the `MESSAGE` event) confirms it with the real `sequence` and time.

Presence: a person is online while any of their devices has a connection; the other side gets `PRESENCE` on the first connection and the last disconnection.

## Push fallback

When the recipient of a message has no connection (the app is closed or in the background, the panel tab is closed), the backend sends one push through the existing Firebase pipeline: generic text ("New message"), data `type=CHAT_MESSAGE` and `conversationId`. At most one push per conversation and recipient every 20 seconds. Messages to Amansi Support do not push anyone (staff use the live inbox).

## Amansi Support inbox

Staff with `SUPPORT_READ` list the support threads (only those with messages, optionally only unread), open a thread, read its history and mark it read. Replying and sending photos needs `SUPPORT_MANAGE`. Staff reply as "Amansi Support"; the real admin account is stored on each message and the audit log records `SUPPORT_CHAT_VIEWED` and `SUPPORT_CHAT_REPLIED`. Staff cannot open order conversations.

## Who people see

| Role | Name | Picture |
|---|---|---|
| Customer | first name | profile picture |
| Rider | first name | profile picture |
| Restaurant | business name | business logo |
| Support | Amansi Support | Amansi logo |

In both phone apps each side's picture is beside its messages, on the last message of a run. The other side's picture comes with the conversation; the person's own picture comes from their profile in the app. Without a picture an icon is shown.

No phone number, address or other personal data is part of a chat response.

## API (per actor prefix `/api/v1/customer/chat`, `/api/v1/driver/chat`, `/api/v1/vendor/chat`)

| Method and path | Purpose |
|---|---|
| `POST /ws-ticket` | single-use WebSocket ticket |
| `GET /conversations` | the chat list, support first, with unread counts and state |
| `POST /conversations/orders` | open (or create) the chat of an order with `VENDOR`, `RIDER` or `CUSTOMER` (with the restaurant it returns the permanent thread) |
| `POST /conversations/bookings` | the customer or the restaurant of an open booking opens their permanent thread, `{bookingId}`; refused for a booking the restaurant added itself |
| `POST /conversations/restaurants` | a customer opens the thread with a restaurant from its page |
| `DELETE /conversations/{id}` | delete the conversation from my list (soft, per party) |
| `GET /conversations/{id}` | one conversation |
| `GET /conversations/{id}/messages?before=&after=&limit=` | history, oldest first inside a page; `before` loads older, `after` loads what was missed; limit at most 50 |
| `POST /conversations/{id}/messages` | send `{clientMessageId, kind, body?, imageId?, voiceId?}` |
| `POST /conversations/{id}/read` | mark read up to `{upToSequence}` |
| `POST /conversations/{id}/images` | upload an image |
| `POST /conversations/{id}/voice-notes` | upload a voice message (`file`, `durationMs`) |
| `GET /unread-count` | total unread messages |

Staff: `/api/v1/admin/chat/` with `ws-ticket`, `threads`, `unread-threads`, `threads/{id}`, `threads/{id}/messages`, `threads/{id}/read`, `threads/{id}/images`, `threads/{id}/voice-notes`.

Errors: `404` not found or not yours, `409` with code `CHAT_ENDED`, `CHAT_RIDER_NOT_ASSIGNED`, `CHAT_BEFORE_PICKUP`, `CHAT_NO_ORDER`, `CHAT_SUPPORT_NOT_DELETABLE` or `CHAT_ORDER_NOT_OPEN`, `400` invalid message or image, `429` too fast.

## Operations and limits

- The WebSocket endpoint allows the origins in `amansi.realtime.allowed-origin-patterns` (default `http://localhost:*,http://127.0.0.1:*`); mobile clients send no origin. Set it to the real panel origins in production, behind HTTPS (`wss`). The former name `amansi.chat.allowed-origin-patterns` still works as a fallback so an existing deployment keeps its value; set the new name and remove the old one (the fallback will be removed in a later release).
- The simple broker keeps subscriptions in memory per instance; cross-instance delivery goes through Redis. A dedicated broker is not needed at the current scale.
- Chat tables carry no row-level security because their parties are platform users and businesses at once; isolation is enforced in the application layer by the participant check on every call, and `business_id` is stored on order and vendor conversations.
- Not built: message editing or deletion of single messages, group chats, reporting or moderation of messages, retention rules, translation. These need a Project Owner decision.

## Unread marks in the apps (2026-12-29)

- The chat list shows the unread number of each conversation. The customer's "Message livreur" button on the order screen and the rider's message buttons on the delivery screen show the unread number of that order's chat (`orderChatUnreadProvider`).
- Inside a conversation, a line with the number of unread messages stands above the first one, and each of them has a dot. Messages missed while the connection was down are marked the same way. Messages that arrive while the chat is open are not marked. Answering removes the marks.
- The conversation still opens at the newest message, so with many unread messages the line is further up.
