# Order alerts and voice messages

Status: requested by the Project Owner on 2026-12-27. The items marked **Assumed** were chosen while building and wait for confirmation.

## Requirements and what exists

| # | Requirement | State before this work |
|---|---|---|
| 1 | A customer cannot cancel once the rider has picked the order up | Already enforced (`DeliveryTask.cancel`, code `ORDER_ALREADY_PICKED_UP`) and tested (`CustomerCancellationVersusPickupIntegrationTests`) |
| 2 | Two riders can never accept the same order | Already enforced by row locks and tested (`DispatchFlowIntegrationTests`) |
| 3 | After pickup, the road from the rider to the customer is drawn | Already built (`LIVE_TRACKING.md`); the rider map is blank because Google refuses the Android key |
| 4 | The customer is told clearly when the rider arrives | A push exists; an iPhone never receives it while the APNs key is invalid |
| 5 | The rider's phone rings until the rider answers | The ring stops when the rider opens the notification shade, taps the notification or opens the app |
| 6 | The restaurant panel announces a new order aloud in French until it is accepted or rejected | Nothing |
| 7 | Customers, riders, restaurants and admins send voice messages and images | Images only; the rider iPhone app lacks the camera and photo permission texts |

## Behaviour

**Rider ring.** The ring notification cannot be swiped or tapped away. The app raises it again whenever an unanswered offer is on screen and the rider comes back to the app, and raises it by itself when it learns of an offer without a push. It ends when the rider accepts or declines, or when the offer ends. The offer lifetime (30 seconds), one rider at a time and at most 3 offers are unchanged (DISP-003).

**Restaurant alert.** While a paid order waits for an answer, the panel plays a chime and says "Vous avez une nouvelle commande de {customer first name}", again and again, on every page of the panel, also when the tab is in the background. With several waiting orders it announces them in turn. It stops when no order waits. Only one open tab speaks. A browser refuses sound until the user has clicked once in the page: until then the alert offers an "Enable sound" button. Only staff who can read orders hear it.

**Arrival.** While the customer app follows the order, it raises the arrival alert itself, so it also works without a push. A push for the same arrival is then not shown twice.

**Voice messages.** A message of kind `VOICE` carries one recording and no text.

| Rule | Value |
|---|---|
| Length | 1 second to 2 minutes, recording stops by itself at 2 minutes (**Assumed**) |
| Size | 5 MB |
| Accepted | MP4/M4A, WebM and Ogg audio; the bytes must match the type |
| Stored | converted to M4A so every phone and browser can play it |
| Limit | shares the 10 uploads per minute per person with images |
| Who can send | the same rules as text and images (active conversation, participant only, `SUPPORT_MANAGE` for staff) |
| Deletion | removed with the account, like images |

The duration is declared by the sender's app and only used for display.

## Security

Same model as images: the client receives a single-use `voiceId` bound to the conversation and the uploader; a message never carries an address chosen by a client. The microphone is asked for only when the person taps the microphone.

## API

- `POST .../conversations/{id}/voice-notes` and `POST /api/v1/admin/chat/threads/{id}/voice-notes`, multipart `file` and `durationMs`, answers `{voiceId, url, durationMs}`.
- `POST .../messages` accepts `{clientMessageId, kind: "VOICE", voiceId}`.
- A message has `voiceUrl` and `voiceDurationMs`.
