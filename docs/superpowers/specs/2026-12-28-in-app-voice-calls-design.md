# In-app voice calls between customer and rider

Status: **approved by the Project Owner on 2026-12-28**, including LiveKit Cloud and the values marked **Proposed**. No code exists yet.

## Why

The customer and the rider must be able to speak during a delivery without ever learning each other's phone number and without leaving the app.

## Goals

1. No customer or rider phone number reaches the other side, in any API answer, event, push or log.
2. A call rings like a normal phone call: app open, in the background, closed, or phone locked.
3. The backend alone decides who may call, when, and for how long (180 seconds at most).
4. Every call is saved and shown in the chat, and a missed call can be called back during the delivery.

**Not included:** video, recording, group calls, calls with the restaurant or with Amansi Support, calls to people who have no account, voicemail.

**This would be a failure even if calls work:** a rider left with no way to reach a customer; a call that continues after the delivery; a phone number still present in an API answer but hidden on the screen.

## What exists today

| Subject | Today |
|---|---|
| Customer's number | Sent in full to the rider (`DropoffResponse.recipientPhone`); the rider app opens the phone dialer |
| Rider's number | Sent in full to the customer (`DriverSummaryResponse.phoneNumber`); the customer app offers call and SMS |
| Chat rules | `ConversationAccessPolicy`: only the customer and the assigned rider, only **after pickup**, read-only once the order ends. Enforced by the backend |
| Real time | STOMP WebSocket, single-use tickets bound to the login session, Redis between instances |
| Push | Firebase only, one device per account. Android can ring with a data message (rider app only). No Apple VoIP push |
| iPhone push | Firebase refused every iPhone push on 2026-12-24 because the Apple key is invalid (`REVIEW.md` RT-002) |

## Approaches considered

| | Trade-off |
|---|---|
| **LiveKit Cloud (chosen)** | Managed audio server and relay. The backend can close a call for real, and the phones never see each other's IP address. Monthly cost with growth |
| Direct WebRTC with a relay | Very cheap, but a modified app could continue after 180 seconds, and we would build ICE, reconnection and signaling ourselves |
| Our own LiveKit server | Same software and full control, but servers to run. Possible later without changing the apps' logic |

## Rules

| # | Rule |
|---|---|
| 1 | A call belongs to one `CUSTOMER_RIDER` conversation. It is allowed exactly when a message may be sent there: order paid and running, rider still assigned, order picked up |
| 2 | The rule is checked when the call is created **and again** when it is accepted |
| 3 | One call at a time per person. A second attempt answers `409 CALL_BUSY`. If both people call at the same moment, the first request wins and the second app shows the incoming call |
| 4 | An unanswered call ends after **45 seconds** and is missed (**Proposed**) |
| 5 | After accepting, both phones have **20 seconds** to connect, otherwise the call has failed (**Proposed**) |
| 6 | The 180 seconds start when both people are connected. The backend then closes the audio room |
| 7 | When the order ends (delivered, cancelled), a ringing or running call is closed at once (**Proposed**: no grace period) |
| 8 | At most **5 calls per 10 minutes** per person and conversation (**Proposed**), then `429` |
| 9 | A call is offered only when the other person's app can ring. Each app declares this when it registers its phone; without it the answer is `409 CALL_NOT_SUPPORTED` |
| 10 | Call history stays readable after the delivery. Calling and calling back are refused |

### Reaching someone who cannot be called

The call rings the **account that ordered**. It cannot reach another person named as the recipient, or a phone without internet. **Approved:** after a missed or failed call the rider app offers "Contact Amansi Support". Admin staff already see the recipient's number in the delivery details. A paid masked phone line stays a possible later addition.

## Call lifecycle

```
RINGING ──accept──▶ CONNECTING ──both joined──▶ CONNECTED ──▶ ENDED
   │                     │                          │
   └─ rejected, missed,  └─ failed, hung up         └─ hung up, 180 s limit,
      cancelled, order ended   order ended             order ended, connection lost
```

- `end_reason`: `REJECTED`, `MISSED`, `CANCELLED`, `FAILED`, `HUNG_UP`, `TIME_LIMIT`, `ORDER_ENDED`, `CONNECTION_LOST`.
- History shows: **Answered** (it was connected, with its duration), **Rejected**, **Missed** (missed, or cancelled by the caller while ringing), **Failed**.
- Every change is one conditional update (`where id = ? and status = ?`). Repeating the same action returns the current state. A late or contradictory action changes nothing.
- A connected call where one person has been gone for 20 seconds ends as `CONNECTION_LOST`. Before that the app shows "Reconnecting".

## Backend

### Module `calls` (new bounded context)

Layers as in every module. It depends on published services of `chat`, `cartordering` and `notifications`, and on the account-deletion events of `customeridentity` and `driveridentity`; none of them depends on `calls`.

| Need | Published by |
|---|---|
| "May this person call in this conversation, and who is the other side?" | `chat`, reusing `ConversationAccessPolicy` (no second copy of the rule) |
| Add the finished call to the conversation | `chat` |
| The order has ended | `cartordering` event `OrderStatusChanged` |
| Ring a phone | `notifications` |

Ports in the domain: `CallRepository`, `VoiceRooms` (open, close, who is present, join key), `CallRinger`, `CallEventPublisher`. LiveKit appears only in the `VoiceRooms` adapter and in the webhook verifier.

### Data (migrations from `V92`)

Table `calls.voice_call`: id, conversation, order, caller and callee (role and id), `client_call_id`, status, end reason, times (created, answered, connected, ended), `deadline_at`, `room_closed_at`.

- Unique (`caller`, `client_call_id`): a repeated request returns the same call.
- `calls.active_party`, primary key (role, id): one row per person in a live call, inserted with the call and removed when it ends. The database therefore refuses a second call for either person, even with two backend instances.
- No phone number, name or audio is stored. Deleting an account removes its calls, as chat already does with its conversations.

### API, for `/api/v1/customer/calls` and `/api/v1/driver/calls`

| Method and path | Purpose |
|---|---|
| `POST /` `{conversationId, clientCallId}` | create a call and ring the other person |
| `GET /active` | my live call, to recover after a restart |
| `GET /{id}` | state of one call |
| `POST /{id}/accept` | accept; answers with the join key |
| `POST /{id}/join-key` | the caller's key once accepted, or a new key to reconnect |
| `POST /{id}/reject`, `/{id}/hang-up` | end the call; the backend records rejected, cancelled or hung up |
| `PUT /devices/call-token`, `DELETE` | the phone that rings: an Android token or an iPhone VoIP token (under the existing `/devices` path; named `voip-token` in the approved text, changed in part 3 so both kinds of phone use one path) |
| `POST /api/v1/webhooks/livekit` | LiveKit events, signature checked |

An unknown call and someone else's call both answer `404`.

### Closing on time

- A job runs every second and takes the calls whose `deadline_at` has passed, with `for update skip locked`, so several backend instances are safe. Expected precision: 1 to 2 seconds.
- The same job closes LiveKit rooms that are still open after the end of a call, and retries until LiveKit confirms (`room_closed_at`).
- If a LiveKit event is lost, the job asks LiveKit who is present before it declares a connection failed.

### LiveKit rules (from its documentation, checked 2026-12-28)

- **"Automatically create rooms on participant join" must be off** in the LiveKit project. Otherwise a person who rejoins with an old key re-opens a closed call.
- The backend creates each room, for 2 people. The room name and participant names are random ids: LiveKit writes them in its logs.
- A join key is valid for one room, one person, the microphone only, and expires after 60 seconds. LiveKit renews the key of a connected person itself.
- The backend uses the existing HTTP client and `nimbus-jose-jwt`; no new backend library.
- LiveKit lists servers in Marseille and London. Real quality from Mali is unknown until the trial.

### Settings

`AMANSI_LIVEKIT_URL`, `AMANSI_LIVEKIT_API_KEY`, `AMANSI_LIVEKIT_API_SECRET`, `AMANSI_APNS_KEY`, `AMANSI_APNS_KEY_ID`, `AMANSI_APNS_TEAM_ID`, and the limits of the rules above. Without the LiveKit settings calling is unavailable (`503 CALLS_UNAVAILABLE`) and the apps hide the call button; the rest of the backend starts normally. Staging and production use separate LiveKit projects.

## Ringing

The call always goes out by push **and** by WebSocket; the app shows one call per call id.

| | Android | iPhone |
|---|---|---|
| Push | Firebase high-priority data message | Apple VoIP push, sent by the backend directly to Apple |
| Screen | Full-screen incoming call | Apple CallKit |
| Content | call id, expiry, type. No name, no number | the same |
| Lifetime | the remaining ringing time | the same |

- The incoming screen first shows "Naddina call" ("Appel Naddina"); the first name appears once the app has read the call from the backend. The masked number is never sent in a push.
- Apple stops an app that receives a VoIP push without showing a call. Every VoIP push is therefore shown at once, even when the call has already ended, and is then closed.
- VoIP push is used for calls only, never for offers or messages.
- An iPhone keeps two tokens: the normal one and the VoIP one. Both go away on logout.
- When a call ends before it is answered, the other phone stops ringing through the WebSocket, and on Android also through a data message.

## Apps

- New shared package `packages/calls` for both apps: models, API, state, screens, texts (French and English), and a `CallAudio` interface with LiveKit behind it. `packages/chat` gets the call button and history entry through a small interface and does not know LiveKit.
- New libraries: `livekit_client` (audio) and `flutter_callkit_incoming` (native call screens). Both support the current iOS 15 minimum; versions are fixed when they are added.
- iPhone: background modes `voip` and `audio`, PushKit in each `AppDelegate`, a VoIP topic per app.
- Android: full-screen permission, phone-call and microphone services. The call library also declares the camera; the rider app must remove that declaration.
- **The login must be readable while the phone is locked.** `AuthTokenStore` uses the default iPhone keychain setting, which is closed on a locked phone. It changes to "after first unlock", with a safe move of existing logins so nobody is logged out.
- The microphone permission is asked before the first call. Refused: a clear message and a button to the phone settings.
- If full-screen or notification permission is missing on Android, the app explains it once and the call still rings as a notification.

### Screens

All use the existing colours, avatar, fonts and Material icons.

```
     Outgoing                    In call                   In the chat
 ┌────────────────┐        ┌────────────────┐     ┌─────────────────────────┐
 │                │        │                │     │ ↗ Outgoing call         │
 │    (photo)     │        │    (photo)     │     │   Answered · 01:32      │
 │     Moussa     │        │     Moussa     │     ├─────────────────────────┤
 │   7******8     │        │     01:12      │     │ ↙ Missed call   14:05   │ red
 │   Ringing…     │        │                │     │   Call back             │
 │                │        │  mute  speaker │     └─────────────────────────┘
 │     (end)      │        │     (end)      │
 └────────────────┘        └────────────────┘
```

- States shown: Calling, Ringing, Connecting, Connected with the time, Reconnecting, Ended, Rejected, No answer, Failed. A short notice appears 15 seconds before the limit.
- A call entry is a chat message of kind `CALL`, sent by the caller, with the outcome and duration. It keeps the order of messages and loads with the history. Only a missed call counts as unread. The message also carries a plain text ("Appel vocal"), because installed older apps show an unknown kind as text and would otherwise draw an empty bubble.
- "Call back" appears only while the backend says the chat is open.

## Phone numbers

- `phoneNumber` (rider, for the customer) and `recipientPhone` (customer, for the rider) keep their names but carry the masked text `7******8`. Installed older apps would crash if the field disappeared.
- The country code is left out: first and last digit of the local number, six stars between them.
- The admin panel keeps the full number and gets its own response types, so the two can never be mixed.
- The call-by-phone and SMS actions between customer and rider are removed. Calling the restaurant, Amansi Support and emergency services stays.
- The restaurant still sees the recipient's number on its orders. The Project Owner keeps this unchanged (2026-12-28).

## Security

| Threat | Control |
|---|---|
| Calling someone from an old or finished delivery | Rule 1, checked at creation and acceptance; `404` for non-participants |
| Listening to another call | A key for one room and one person, given only to participants |
| Rejoining after the end | Room closed, automatic creation off, keys valid 60 seconds, no new key for an ended call |
| Repeated or replayed requests | `clientCallId`, conditional updates, one live call per person |
| Forged LiveKit events | Signature and content hash checked; an event can never re-open a call |
| Call spam | Rate limit and one call at a time |
| Stolen or old session | The normal login session is checked on every call request; logout removes both push tokens |
| Leaks in logs and pushes | Only ids. A test fails if a phone number appears in a customer or rider answer |

Audio passes encrypted through LiveKit's servers and is not recorded. LiveKit becomes a processor of customer data, so the privacy policy must name it.

## Work order

Each step is one or more pull requests of about 400 lines, with tests first.

| # | Step | Can be released alone |
|---|---|---|
| 0 | Trial: two phones on LiveKit from Mali, and a CallKit call on a locked iPhone. Throwaway code | Not released |
| 1 | `calls` module: rules, lifecycle, history, `CALL` message | Yes, hidden |
| 2 | LiveKit rooms, webhook, closing on time | Yes, hidden |
| 3 | VoIP token, Apple VoIP push, Android call push | Yes, hidden |
| 4 | `packages/calls`, screens, history, native call screens | Yes, button hidden |
| 5 | Turn calls on, remove phone calls and SMS, mask the numbers | Yes: apps first, then the backend masking |

Masking comes last so that riders and customers are never left without a way to call.

**Order of deployment in step 5:** publish the apps, wait until most people have updated, then mask in the backend. An older app would otherwise dial a masked number. Until the masking, a new app still offers the ordinary phone call when the other person's app is too old to ring (rule 9). The numbers therefore stay exposed until the masking is switched on; the Project Owner chooses that date.

## Tests

- **Backend:** every rule above; each status change, repeated and out of order; both people calling at once; two instances closing the same call; acceptance after the order ended; delivery during a call; exactly 180 seconds with a fake clock; lost, repeated and forged LiveKit events; rate limit; no phone number in any customer or rider answer; account deletion.
- **Apps:** each screen state on both platforms, one call shown for push and WebSocket, missed call and call back, permission refused, restart during a call, existing chat tests unchanged.
- **Real phones (required before release):** app open, background, closed, locked; Wi-Fi to mobile data; headset; a normal phone call arriving during the call; battery saving on the Android brands common in Mali. Automated tests cannot prove these.

## Known limits

- A phone that is off, offline or "force stopped" on Android cannot ring. The call is missed.
- Some Android brands stop background apps; the rider app already explains the battery setting.
- Do Not Disturb and silent mode are respected.
- Google Play decides whether the full-screen permission is granted; the Play Console declaration is needed.

## Needed from the Project Owner

1. A LiveKit Cloud account and project, with automatic room creation off. Keys go only into Railway.
2. A valid Apple push key (.p8). The same key can serve VoIP push for both apps.
3. The Google Play declaration for full-screen calls, at release time.
4. An iPhone and two Android phones for the trial.

## Decisions taken with the approval (2026-12-28)

1. When the rider cannot reach the customer in the app, the rider contacts Amansi Support. No paid masked phone line for now.
2. 45 seconds ringing, 20 seconds connecting, 5 calls per 10 minutes, and the call is cut at once when the order ends.
3. The restaurant keeps seeing the recipient's full number, as today.
4. Call history is kept as long as the chat messages, for which no limit is decided yet.
