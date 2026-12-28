# Voice Calls, Part 1: Backend Rules and History — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The backend can create, accept, reject, end and time out a customer–rider call, and writes each finished call into the chat. It stays switched off; no app uses it yet.

**Architecture:** A new Spring Modulith module `calls` owns the call lifecycle and its tables. It asks `chat` whether a call is allowed and gives `chat` the finished call; `chat` never depends on `calls`. A one-second job applies deadlines, one transaction per call.

**Tech Stack:** Java 21, Spring Boot 4 Modulith, JdbcTemplate, Flyway, Postgres, Redis, Testcontainers.

**Spec:** `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md` (approved 2026-12-28)

## The whole feature

One plan per part. Each later plan is written when the part before it is merged.

| Part | Content | Needs from the Project Owner |
|---|---|---|
| **1 (this plan)** | Rules, lifecycle, timeouts, history | nothing |
| 2 | LiveKit rooms, join keys, signed webhook, lost connections, closing the room | LiveKit project and keys on Railway |
| 3 | VoIP token, Apple VoIP push, Android call push, WebSocket call events, missed-call push, rule 9 (`CALL_NOT_SUPPORTED`). Starts with the locked-iPhone trial | valid Apple `.p8` key, one iPhone |
| 4 | `packages/calls`, screens, native ringing, history in the chat, masked number in the call answer | phones |
| 5 | Turn calls on, remove phone dialing and SMS, mask the numbers in delivery and tracking answers | the masking date, Play declaration |

**Sound trial (Project Owner, during part 1, no code):** in a *trial* LiveKit project, generate two tokens for the same room in the LiveKit dashboard and join from two phones on mobile data in Mali, using the "Custom" tab of `https://meet.livekit.io`. Note delay, cuts and echo over ten calls. Part 1 does not depend on the result; part 2 does not start without it. The spec's locked-iPhone trial moves to the start of part 3, because it needs a valid Apple key.

## Carried into the later parts (found by the review of part 1)

- **Part 2:** join-key requests and closing the room use the same `callScheduler`, never the shared scheduler.
- **Part 4:** `chat_connection_scope.dart` and `chat_list_controller.dart` must ignore a `CALL` entry that is not `MISSED`, otherwise the app announces "new message" after every answered call.
- **Part 5, release order:** deploy this backend everywhere first and set `AMANSI_CALLS_ENABLED=true` later. After the first call is stored, never roll back to a version older than part 1: it cannot read `CALL` messages and the chat list of both people fails.

## Global Constraints

- Ringing **45 seconds**, connecting **20 seconds**, call **180 seconds**, **5 calls per 10 minutes** per person and conversation.
- A call is allowed exactly when `ConversationAccessPolicy` allows a message in a `CUSTOMER_RIDER` conversation. Never a second copy of that rule.
- An unknown call and someone else's call both answer `404`.
- No phone number in any call table, answer or log line.
- `amansi.calls.enabled` defaults to `false`; starting a call then answers `503 CALLS_UNAVAILABLE`.
- Never edit an applied migration. New ones: `V92`, `V93`.
- No comments in source. One type per file, no nested types. Cross-module types carry `@NamedInterface`.
- The Project Owner commits. Each "Hand over" step lists the files and the proposed message, without any AI trailer.
- Tests run in a copy: `S=/private/tmp/claude-501/s/061174030654/scratchpad/backend; rsync -a --delete --exclude target --exclude .git backend/ $S/ && cd $S`, then the command shown.

## Review Focus

1. The callee taps Accept just after the 45 seconds, before the job ran: the call is missed, never connected. (Task 3)
2. The order is delivered between the start of the call and Accept: the answer is an ended call, not an error, and the caller is free again. (Task 5)
3. Both people press Call at the same moment: exactly one call exists and nobody stays "busy" afterwards. (Task 4)
4. The network repeats "start call" after the call already ended: the same ended call comes back and nobody's phone rings again. (Task 5)
5. A modified app sends a chat message of kind `CALL` to fake a call entry: refused with `400`. (Task 1)

## Files

`C` = `backend/src/main/java/com/amansi/calls`, `H` = `backend/src/main/java/com/amansi/chat`, `CT` and `HT` = the same packages under `src/test/java`.

| Unit | Files |
|---|---|
| Chat: call entry | `H/domain/{CallOutcome,CallNote}.java`; changes in `Message`, `MessageKind`, repository, payload, response, mapper |
| Chat: published services | `H/application/{ConversationSide,CallableConversation,CallCounterpart,CallLogEntry,ConversationCallAccess,ConversationCallLog}.java` |
| Call rules | `C/domain/{CallRole,CallParty,CallStatus,CallEndReason,CallLimits,VoiceCall,CallRepository,CallDataEraser}.java` |
| Storage | `V93__voice_calls.sql`, `C/infrastructure/{JdbcCallRepository,JdbcCallDataEraser}.java` |
| Use cases | `C/application/{CallProperties,CallService,CallView,CallRecorder,CallExpiryService,CallTimeoutJob,CallOrderEndListener,CallCustomerDeletionListener,CallDriverDeletionListener,CallBusyException}.java` |
| HTTP | `C/interfaces/{CallController,CallActorResolver,CallResponseMapper,StartCallRequest,CallResponse}.java`; `platform/api/FeatureUnavailableException.java` |

---

## Pull request A: call entries in the chat

### Task 1: A `CALL` message

**Files:** Create `V92__chat_call_messages.sql`, `H/domain/CallOutcome.java`, `H/domain/CallNote.java`. Modify `H/domain/{MessageKind,Message}.java`, `H/application/{MessageService,SendCommand}.java`, `H/infrastructure/{JdbcMessageRepository,ChatMessagePayload,JdbcParticipantStateRepository}.java`, `H/interfaces/{MessageResponse,ChatResponseMapper}.java`. Test `HT/domain/{MessageTests,CallNoteTests}.java`, `HT/interfaces/ChatMessagingIntegrationTests.java`.

**Interfaces — Produces:**
- `@NamedInterface enum CallOutcome { ANSWERED, REJECTED, MISSED, FAILED }`
- `record CallNote(CallOutcome outcome, @Nullable Duration duration)`; a duration exactly when `ANSWERED`, never negative.
- `Message` gets `@Nullable CallNote call` directly after `voice`; required exactly for `MessageKind.CALL`.
- JSON (HTTP and WebSocket): `callOutcome`, `callDurationMs`, both null for other kinds.

- [ ] **Step 1: Failing tests**

```java
class CallNoteTests {
    @Test void onlyAnAnsweredCallHasADuration() {
        assertThat(new CallNote(CallOutcome.ANSWERED, Duration.ofSeconds(92)).duration()).hasSeconds(92);
        assertThat(new CallNote(CallOutcome.MISSED, null).duration()).isNull();
        assertThatThrownBy(() -> new CallNote(CallOutcome.MISSED, Duration.ofSeconds(1))).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new CallNote(CallOutcome.ANSWERED, null)).isInstanceOf(IllegalArgumentException.class);
    }
}
```

`MessageTests.aCallMessageNeedsACallAndNothingElseMayCarryOne`: `CALL` with a null `CallNote` and `TEXT` with a `CallNote` both throw `IllegalArgumentException`.
`ChatMessagingIntegrationTests.aPersonCannotWriteACallEntry`: after `assignRider(); pickUp();` the customer posts `{"clientMessageId":"<uuid>","kind":"CALL","body":"Appel vocal"}` to the rider conversation → `400`, and the history stays empty.

- [ ] **Step 2:** `./mvnw -o -q test -Dtest='CallNoteTests,MessageTests,ChatMessagingIntegrationTests'` → compilation fails on `CallNote`.
- [ ] **Step 3: Migration `V92`**

```sql
alter table chat.message drop constraint message_kind_check;
alter table chat.message add constraint message_kind_check check (kind in ('TEXT', 'IMAGE', 'VOICE', 'CALL'));
alter table chat.message add column call_outcome text
    check (call_outcome in ('ANSWERED', 'REJECTED', 'MISSED', 'FAILED'));
alter table chat.message add column call_duration_ms integer check (call_duration_ms >= 0);
alter table chat.message add constraint message_call_check check (
    (kind = 'CALL') = (call_outcome is not null)
    and (coalesce(call_outcome, '') = 'ANSWERED') = (call_duration_ms is not null));
```

- [ ] **Step 4:** Implement the types and mappings. `SendCommand`'s constructor throws `IllegalArgumentException("a call entry is written by the platform")` for `CALL`. `UNREAD_JOIN` gets `and (m.kind <> 'CALL' or m.call_outcome = 'MISSED')`.
- [ ] **Step 5:** `./mvnw -o -q test -Dtest='com.amansi.chat.**'` → all pass.

### Task 2: What `chat` publishes for calls

**Files:** Create the six files of "Chat: published services". Test `HT/application/ConversationCallAccessIntegrationTests.java`, `HT/application/ConversationCallLogIntegrationTests.java` (both extend `DeliveryWorldTestBase`).

**Interfaces — Produces** (all `@NamedInterface`):
- `enum ConversationSide { CUSTOMER, RIDER }`
- `record CallableConversation(UUID conversationId, String orderReference, UUID customerId, UUID riderId)`
- `record CallCounterpart(String displayName, @Nullable String avatarUrl)`
- `record CallLogEntry(UUID conversationId, ConversationSide callerSide, UUID callerId, CallOutcome outcome, @Nullable Duration duration)`
- `ConversationCallAccess.requireCallable(UUID conversationId, ConversationSide side, UUID participantId): CallableConversation` — `ResourceNotFoundException` for an unknown conversation, a non-participant or another kind than `CUSTOMER_RIDER`; otherwise `ChatAccess.refusal()` when sending is refused.
- `ConversationCallAccess.stillCallable(UUID conversationId): boolean` — never throws.
- `ConversationCallAccess.counterpartOf(UUID conversationId, ConversationSide viewer): CallCounterpart` — from `PartyDirectory`.
- `ConversationCallLog.append(CallLogEntry entry): void`

- [ ] **Step 1: Failing tests**

| Test | Asserts |
|---|---|
| `aCallIsAllowedOnlyAfterPickup` | assigned: `ConflictException` with code `CHAT_BEFORE_PICKUP`; after `pickUp()`: ids of customer, rider and order reference returned |
| `aCallIsRefusedOnceTheOrderIsDelivered` | code `CHAT_ENDED`; `stillCallable` is false |
| `aStrangerAndTheRestaurantConversationAnswerNotFound` | `ResourceNotFoundException` for both |
| `aFinishedCallAppearsInTheHistoryAsWrittenByTheCaller` | one message, kind `CALL`, body `Appel vocal`, sender is the caller. "Once" is guaranteed by the call row and tested in tasks 5 and 6 |
| `onlyAMissedCallIsUnread` | an answered call leaves the rider's unread total unchanged, a missed one adds 1 |
| `aCallEndedByTheDeliveryIsStillRecorded` | `deliverWithTheRightCode()`, then `append` → present in the history |
| `aDeletedConversationIsIgnored` | unknown conversation id → no exception, nothing written |

- [ ] **Step 2:** Run both classes → compilation fails.
- [ ] **Step 3:** Implement. `append` is `@Transactional`: lock with `findByIdForUpdate`, `allocateSequence`, insert, publish `ChatEvent.message` through `AfterCommit`. It does not check access, does not mark anything read and does not push (part 3 adds the missed-call push).
- [ ] **Step 4:** `./mvnw -o -q test -Dtest='com.amansi.chat.**,ModularityTests'` → all pass.
- [ ] **Step 5: Hand over.** Proposed message: `feat: record voice calls in chat history`

---

## Pull request B: the call rules and their storage

### Task 3: The call lifecycle

**Files:** Create the `C/domain` files of "Call rules" except the two interfaces, and `C/package-info.java`. Test `CT/domain/VoiceCallTests.java` (no Spring).

**Interfaces — Produces:**
- `enum CallRole { CUSTOMER, RIDER }`, `record CallParty(CallRole role, UUID id)`
- `enum CallStatus { RINGING, CONNECTING, CONNECTED, ENDED }`
- `enum CallEndReason { REJECTED, MISSED, CANCELLED, FAILED, HUNG_UP, TIME_LIMIT, ORDER_ENDED, CONNECTION_LOST }`
- `record CallLimits(Duration ring, Duration connect, Duration longest)`
- `record VoiceCall(UUID id, UUID conversationId, String orderReference, CallParty caller, CallParty callee, UUID clientCallId, CallStatus status, @Nullable CallEndReason endReason, Instant createdAt, @Nullable Instant answeredAt, @Nullable Instant connectedAt, @Nullable Instant endedAt, @Nullable Instant deadlineAt)` with
  - `static ring(UUID conversationId, String orderReference, CallParty caller, CallParty callee, UUID clientCallId, Instant now, CallLimits limits)`
  - `accept(CallParty by, Instant now, CallLimits limits)`, `connected(Instant now, CallLimits limits)`, `reject(CallParty by, Instant now)`, `hangUp(CallParty by, Instant now)`, `end(CallEndReason reason, Instant now)`, `expire(Instant now)`, all returning `VoiceCall`
  - `isLive(): boolean`, `involves(CallParty): boolean`, `duration(): Optional<Duration>`, `outcome(): CallOutcome` (chat's enum; only for an ended call)

An action that does not fit the current state returns **the same instance**. Every action first applies `expire(now)`.

- [ ] **Step 1: Failing tests** (`T` = a fixed instant, limits 45/20/180 s)

| Test | Asserts |
|---|---|
| `aCallRingsForFortyFiveSeconds` | deadline `T+45s`; `expire(T+44s)` is the same instance; `expire(T+45s)` is `ENDED/MISSED`, ended at `T+45s` |
| `acceptingTooLateIsAMissedCall` | `accept(callee, T+46s)` → `ENDED/MISSED` |
| `onlyTheCalleeCanAcceptOrReject` | the caller's `accept` and `reject` return the same instance |
| `anAcceptedCallHasTwentySecondsToConnect` | accept at `T+5s` → deadline `T+25s`; expiry → `FAILED` |
| `aConnectedCallEndsAfterExactlyThreeMinutes` | connected at `T+10s` → deadline `T+190s`; `expire(T+193s)` → `TIME_LIMIT`, duration 180 s |
| `hangingUpWhileRingingDependsOnWhoDoesIt` | caller → `CANCELLED`; callee → `REJECTED` |
| `hangingUpLaterIsAHangUp` | connecting and connected → `HUNG_UP` |
| `repeatingAnActionChangesNothing` | second `accept`, `connected` and `hangUp` return the same instance |
| `anEndedCallNeverComesBack` | after `end(...)`: `accept`, `connected`, `reject` return the same instance |
| `connectedBeforeAcceptedIsIgnored` | `connected` while `RINGING` returns the same instance |
| `theOutcomeTellsWhatHappened` | ever connected → `ANSWERED`; `REJECTED` → `REJECTED`; reason `FAILED`, or accepted but never connected → `FAILED`; everything else → `MISSED` |

- [ ] **Step 2:** `./mvnw -o -q test -Dtest=VoiceCallTests` → compilation fails.
- [ ] **Step 3:** Implement. An expired call takes its deadline as `endedAt`, so a late job never lengthens a call. An ended call has no deadline.
- [ ] **Step 4:** Same command → pass.

### Task 4: Storage and "one call at a time"

**Files:** Create `V93__voice_calls.sql`, `C/domain/{CallRepository,CallDataEraser}.java`, `C/infrastructure/{JdbcCallRepository,JdbcCallDataEraser}.java`. Test `CT/infrastructure/JdbcCallRepositoryIntegrationTests.java`.

**Interfaces — Produces:** `CallRepository`:
- `insertIfAbsent(VoiceCall call): boolean` — false when `(caller, clientCallId)` exists
- `occupy(VoiceCall call): boolean` — false when either person is already in a live call
- `update(VoiceCall call): void` — also frees both people when the call ended
- `findById(UUID)`, `findByIdForUpdate(UUID)`, `findDueForUpdate(UUID id, Instant now)`, `findByClientCallId(CallParty caller, UUID clientCallId)`, `findLiveOf(CallParty)`: `Optional<VoiceCall>`
- `dueIds(Instant now, int limit): List<UUID>`, `liveIdsOfOrder(String orderReference): List<UUID>`

`CallDataEraser.eraseFor(CallParty party): void`

- [ ] **Step 1: Failing tests**

| Test | Asserts |
|---|---|
| `aCallIsReadBackAsItWasWritten` | equal for ringing, connected and ended calls (instants cut to microseconds) |
| `theSameRequestIsStoredOnce` | second `insertIfAbsent` → false |
| `nobodyIsInTwoCallsEvenWhenBothPressAtTheSameMoment` | two threads, customer→rider and rider→customer, each `insertIfAbsent` + `occupy` in its own transaction and rolling back on false: one succeeds, one live call; 20 rounds, no deadlock |
| `anEndedCallFreesBothPeople` | after `update(ended)`, `occupy` works for a new call |
| `aDueCallTakenByOneInstanceIsSkippedByAnother` | while one transaction holds the row, `findDueForUpdate` in another returns empty at once |
| `erasingAPersonRemovesTheirCalls` | both tables are empty for that person, and the other person is free |

- [ ] **Step 2:** Run the class → compilation fails.
- [ ] **Step 3: Migration `V93`**

```sql
create schema if not exists calls authorization amansi_app;
grant usage on schema calls to amansi_app, amansi_admin;

create table calls.voice_call (
    id uuid primary key,
    conversation_id uuid not null,
    order_reference text not null,
    caller_role text not null check (caller_role in ('CUSTOMER', 'RIDER')),
    caller_id uuid not null,
    callee_role text not null check (callee_role in ('CUSTOMER', 'RIDER')),
    callee_id uuid not null,
    client_call_id uuid not null,
    status text not null check (status in ('RINGING', 'CONNECTING', 'CONNECTED', 'ENDED')),
    end_reason text check (end_reason in (
        'REJECTED', 'MISSED', 'CANCELLED', 'FAILED', 'HUNG_UP', 'TIME_LIMIT', 'ORDER_ENDED', 'CONNECTION_LOST')),
    created_at timestamptz not null,
    answered_at timestamptz,
    connected_at timestamptz,
    ended_at timestamptz,
    deadline_at timestamptz,
    unique (caller_role, caller_id, client_call_id),
    check (caller_role <> callee_role),
    check ((status = 'ENDED') = (end_reason is not null)),
    check ((status = 'ENDED') = (ended_at is not null)),
    check ((status = 'ENDED') = (deadline_at is null))
);

create index voice_call_deadline_idx on calls.voice_call (deadline_at) where deadline_at is not null;
create index voice_call_live_order_idx on calls.voice_call (order_reference) where status <> 'ENDED';
create index voice_call_callee_idx on calls.voice_call (callee_role, callee_id);

create table calls.active_party (
    party_role text not null,
    party_id uuid not null,
    call_id uuid not null references calls.voice_call (id) on delete cascade,
    primary key (party_role, party_id)
);

create index active_party_call_idx on calls.active_party (call_id);

grant select, insert, update on calls.voice_call to amansi_app;
grant select, insert, delete on calls.active_party to amansi_app;
grant select, delete on calls.voice_call, calls.active_party to amansi_admin;
```

- [ ] **Step 4:** Implement. `occupy` inserts the customer first, then the rider, always in that order, with `on conflict do nothing`; the fixed order prevents a deadlock. `findDueForUpdate` uses `for update skip locked`. The eraser uses `adminJdbcTemplate`, as `JdbcChatPartyDataEraser` does.
- [ ] **Step 5:** `./mvnw -o -q test -Dtest='com.amansi.calls.**,ModularityTests'` → pass.
- [ ] **Step 6: Hand over.** Proposed message: `feat: add the voice call lifecycle and storage`

---

## Pull request C: starting, answering and ending calls

### Task 5: The API

**Files:** Create `C/application/{CallProperties,CallService,CallView,CallRecorder,CallBusyException}.java`, the `C/interfaces` files, `platform/api/FeatureUnavailableException.java`. Modify `GlobalExceptionHandler.java`, `application.yml`. Test `CT/interfaces/CallTestBase.java` (extends `DeliveryWorldTestBase`, `@TestPropertySource(properties = "amansi.calls.enabled=true")`, runs `assignRider(); pickUp();`), `CT/interfaces/{CallFlowIntegrationTests,CallAuthorizationIntegrationTests,CallsDisabledIntegrationTests}.java`.

**Interfaces — Produces:**
- `CallProperties` (`amansi.calls`): `enabled=false`, `ring=PT45S`, `connect=PT20S`, `longest=PT180S`, `starts-allowed=5`, `starts-window=PT10M`; `limits(): CallLimits`
- `CallService`: `start(CallParty caller, UUID conversationId, UUID clientCallId)`, `accept`, `reject`, `hangUp` and `get(CallParty, UUID callId)`: `CallView`; `active(CallParty): Optional<CallView>`; `bothConnected(UUID callId): void` (used by part 2)
- `record CallView(VoiceCall call, boolean outgoing, CallCounterpart counterpart)`
- `CallRecorder.record(VoiceCall before, VoiceCall after): VoiceCall` — `update`, then, for an ended call, `ConversationCallLog.append` in the same transaction; the only place that records an ended call
- `FeatureUnavailableException(String message, String code)` → `503`; `CallBusyException` extends `ConflictException`, code `CALL_BUSY`

HTTP, under `/api/v1/customer/calls` and `/api/v1/driver/calls`: `POST /` `{conversationId, clientCallId}` (201, or 200 when repeated), `GET /active` (200 or 204), `GET /{id}`, `POST /{id}/accept`, `/{id}/reject`, `/{id}/hang-up` (200). Answer: `id, conversationId, direction (OUTGOING|INCOMING), status, endReason, counterpartName, counterpartAvatarUrl, createdAt, connectedAt, endedAt, deadlineAt, serverTime, durationMs`.

- [ ] **Step 1: Failing tests**

| Test | Asserts |
|---|---|
| `theCustomerCallsAndTheRiderAnswers` | 201 `RINGING/OUTGOING`; the rider's `/active` is `INCOMING` with the customer's name; accept → `CONNECTING`; `bothConnected` → `CONNECTED`; hang-up → `HUNG_UP`; both histories show one `CALL`/`ANSWERED` entry |
| `theRiderCallsAndTheCustomerRejects` | `REJECTED`; entry `REJECTED`, sent by the rider |
| `theCallerGivesUp` | hang-up while ringing → `CANCELLED`; entry `MISSED`; unread for the callee only |
| `repeatingTheStartReturnsTheSameCallEvenAfterItEnded` | same id, 200, status `ENDED`, no second entry, nobody busy |
| `aSecondCallIsRefusedWhileOneIsLive` | from either side: 409 `CALL_BUSY` |
| `theSixthCallInTenMinutesIsRefused` | five start and hang-up rounds, then 429; a repeated `clientCallId` never counts |
| `beforePickupAndAfterDeliveryACallIsRefused` | 409 `CHAT_BEFORE_PICKUP`, 409 `CHAT_ENDED` |
| `answeringAfterTheDeliveryEndsTheCall` | ringing, `deliverWithTheRightCode()`, accept → 200 `ENDED/ORDER_ENDED`; both free |
| `aStrangerSeesNothing` | get, accept, reject, hang-up by another customer → 404; a restaurant token on the customer path → 401 |
| `noAnswerContainsAPhoneNumber` | the raw JSON of start and active does not contain the customer's, recipient's or rider's number |
| `switchedOffMeans503` | default settings: `CALLS_UNAVAILABLE`, no row written |

- [ ] **Step 2:** `./mvnw -o -q test -Dtest='com.amansi.calls.interfaces.**'` → compilation fails.
- [ ] **Step 3:** Implement. Order inside `start`: existing `clientCallId` → enabled → `requireCallable` → both free → rate limit → one transaction with `insertIfAbsent` and `occupy`. A false `occupy` throws `CallBusyException`, which rolls the call back. `accept` locks the row and uses `stillCallable`; when that is false it ends the call with `ORDER_ENDED` instead of throwing.
- [ ] **Step 4:** Same command → pass.

### Task 6: Timeouts, delivery and account deletion

**Files:** Create `C/application/{CallExpiryService,CallTimeoutJob,CallOrderEndListener,CallCustomerDeletionListener,CallDriverDeletionListener}.java`. Test `CT/application/CallEndingIntegrationTests.java` (extends `CallTestBase`; helper `letPass(UUID callId, Duration time)` moves every instant of that row back by SQL).

**Interfaces — Consumes:** `CallRecorder`, `CallRepository`, `OrderStatusChanged`, `CustomerAccountDeleted`, `DriverAccountDeleted`. **Produces:** `CallExpiryService.expire(UUID callId): void` (one transaction), `CallTimeoutJob.runOnce(): void`.

- [ ] **Step 1: Failing tests**

| Test | Asserts |
|---|---|
| `anUnansweredCallIsMissedAfterFortyFiveSeconds` | `letPass(46s)`, `runOnce()` → `MISSED`; both can call again |
| `aConnectedCallIsCutAtThreeMinutes` | `letPass(181s)`, `runOnce()` → `TIME_LIMIT`, `durationMs` 180000 |
| `twoInstancesEndACallOnce` | two threads run `runOnce()` → one history entry |
| `deliveringTheOrderEndsTheCall` | connected call, `deliverWithTheRightCode()`, `await` → `ORDER_ENDED`; entry `ANSWERED` |
| `aWrongDeliveryCodeDoesNotEndTheCall` | still `CONNECTED` |
| `oneBrokenCallDoesNotBlockTheOthers` | two due calls (a second customer and rider), `CallRecorder` failing for the first → the second is ended |
| `deletingAnAccountRemovesItsCalls` | publish each deletion event in a transaction, `await` → no rows |

- [ ] **Step 2:** Run the class → compilation fails.
- [ ] **Step 3:** Implement. The job is `@Scheduled(fixedDelayString = "${amansi.calls.scan-interval:PT1S}")`, takes at most 100 due ids and logs a failure with the call id only. The listeners use `@ApplicationModuleListener`; the order listener acts only when `event.status().isFinal()`.
- [ ] **Step 4:** Run the class → pass.
- [ ] **Step 5: Documents.** `ARCHITECTURE.md` (module map, dependency direction), `DOMAIN_MODEL.md` (new section 26, Voice Calls), `CHAT.md` (kind `CALL`, unread rule), `PRODUCT_REQUIREMENTS.md` (the approved decisions), `RISK_REGISTER.md` (sound from Mali and locked-phone ringing unproven), root `CLAUDE.md` module list, `REVIEW.md` (tests run; PRIV-101 stays open).
- [ ] **Step 6: Full check.** `./mvnw -o -B verify` → `BUILD SUCCESS`, 0 failures.
- [ ] **Step 7: Hand over.** Proposed message: `feat: add voice call API and timeouts, switched off`, with the authorization files listed for review.
