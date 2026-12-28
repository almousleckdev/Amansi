# Voice Calls, Part 2: LiveKit Rooms — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The backend opens a LiveKit room for an accepted call, gives each person a key for that room only, knows when both are connected, and closes the room for good when the call ends. Still switched off.

**Architecture:** LiveKit stays behind one domain port, `VoiceRooms`. A LiveKit event is only a hint: the backend then asks LiveKit who is in the room and decides itself, so lost, repeated, late or replayed events cannot corrupt a call. No LiveKit request is ever made while a database row is locked.

**Tech Stack:** Java 21, Spring Boot 4, `RestClient`, `nimbus-jose-jwt` (already present), WireMock (already present). No new library.

**Spec:** `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md`. Part 1 must be committed first.

## Global Constraints

- "Automatically create rooms on participant join" is off in the LiveKit project. The backend creates every room, for 2 people.
- A key: one room, one person, microphone only, no data messages, 60 seconds. Never in a log.
- Room name = the call id. Participant identity = `customer` or `rider`. Nothing personal: LiveKit logs both.
- Connecting **20 seconds**, call **180 seconds** from the moment both are connected, connection lost after **20 seconds**.
- No LiveKit settings: `503 CALLS_UNAVAILABLE`, and the backend starts normally. Only some of the three settings, or a secret under 32 characters: the backend refuses to start with a clear message that never contains a value.
- LiveKit requests time out after **4 seconds**. Cutting a call at 180 seconds never waits for LiveKit.
- The rules of part 1 stay: no comments, one type per file, no commits by Claude, tests in the scratch copy, code scheduled on `callScheduler`.

## Review Focus

1. The caller asks for a key at the same moment as the call ends: no key, and the room does not come back to life. (Task 2)
2. LiveKit's "both joined" event is lost: the call still connects, and its 180 seconds count from the real moment. (Task 4)
3. LiveKit is down when a call ends: the person is free at once, and the room is closed when LiveKit returns. (Task 4)
4. One person passes through a tunnel for 10 seconds: the call goes on. (Task 4)
5. Somebody sends a forged, altered or old LiveKit event: nothing changes. (Task 3)

## LiveKit's API (checked in `livekit/protocol` on 2026-12-28)

- `POST {https url}/twirp/livekit.RoomService/{CreateRoom|DeleteRoom|ListParticipants}`, JSON, `Authorization: Bearer <JWT>`. An unknown room answers `404` with code `not_found`.
- The JWT is HS256 with the API secret; `iss` = API key, `sub` = identity, `nbf`, `exp`, and `video` = the grants: `roomCreate` for create and delete, `roomAdmin` + `room` for the list, and for a person `roomJoin`, `room`, `canPublish`, `canSubscribe`, `canPublishData=false`, `canPublishSources=["microphone"]`.
- Participant `state`: `JOINING`, `JOINED`, `ACTIVE` (audio path ready), `DISCONNECTED`; `joinedAtMs` (a 64-bit number sent as text).
- Webhook: `Authorization` holds a JWT without `Bearer`, signed with the same secret; claim `sha256` = standard Base64 of the body's SHA-256. The body has `event`, `room.name`, `id`.

---

### Task 1: The LiveKit adapter

**Files** (`C` = `calls` module): create `C/domain/{VoiceRooms,JoinKey,RoomPresence}.java`, `C/infrastructure/{LiveKitSettings,LiveKitTokens,LiveKitVoiceRooms,UnavailableVoiceRooms,LiveKitConfiguration}.java` and one record per LiveKit request and answer. Modify `application.yml`. Test `LiveKitVoiceRoomsTests` (WireMock), `LiveKitTokensTests`, `LiveKitConfigurationTests`.

**Produces:**
- `VoiceRooms`: `isAvailable(): boolean`, `open(UUID callId): void` (repeatable), `close(UUID callId): void` (an unknown room counts as closed), `presenceIn(UUID callId): RoomPresence`, `joinKey(UUID callId, CallRole role): JoinKey`. Failures throw `ProviderUnavailableException` without any key or token in the message.
- `record JoinKey(String url, String token, Instant expiresAt)`; `toString` hides the token.
- `record RoomPresence(@Nullable Instant customerSince, @Nullable Instant riderSince)` with `both(): boolean` and `bothSince(): Optional<Instant>` (the later of the two). Only `ACTIVE` participants count.

- [ ] Tests first: `aRoomIsCreatedForTwoPeople` (`name`, `max_participants` 2, `empty_timeout` 60, `departure_timeout` 60, a `roomCreate` token), `closingAnUnknownRoomIsFine` (404), `onlyPeopleWithSoundCount` (`JOINED` ignored, a stranger's identity ignored), `anUnknownRoomIsEmpty`, `aSlowOrBrokenLiveKitIsUnavailable` (500 and timeout), `aKeyOpensOneRoomForOnePersonsMicrophone` (every claim above, `exp` − now = 60 s), `aKeyNeverAppearsInText`, `withoutSettingsCallsAreUnavailable`, `halfASettingStopsTheStart`, `aShortSecretStopsTheStart`.
- [ ] Watch them fail, implement, watch them pass. The `wss://` address goes to the apps; the backend uses the same host with `https://`.

### Task 2: Opening the room and giving keys

**Files:** create `V94__voice_call_rooms.sql`, `C/application/{CallRoomService,CallNotJoinableException}.java`, `C/interfaces/JoinKeyResponse.java`. Modify `CallService`, `CallController`, `VoiceCall`, `JdbcCallRepository`, `CallResponse`. Tests: `CallJoinIntegrationTests`; a `FakeVoiceRooms` in `src/test` used by `CallTestBase`.

**Migration:** `calls.voice_call` gets `absent_since timestamptz` and `room_close_due_at timestamptz` with a partial index where it is not null. This replaces the spec's `room_closed_at`: one column says both "still open" and "when to try again".

**Produces:** `CallRoomService.joinKey(CallParty actor, UUID callId): JoinKey`; `POST /{id}/join-key` → `{url, token, expiresAt}`. `accept` also returns `joinKey`, null when the call did not become joinable. `CallService.start` requires `rooms.isAvailable()`.

- [ ] Tests first: `bothPeopleGetAKeyOnceTheCallIsAccepted`, `nobodyGetsAKeyWhileItRings` (409 `CALL_NOT_JOINABLE`), `anEndedCallGivesNoKey`, `aStrangerGetsNoKey` (404), `aCallThatEndsWhileTheRoomOpensGivesNoKeyAndClosesTheRoom`, `whenLiveKitFailsAtAcceptTheCallFails` (200, `ENDED/FAILED`, both free, one entry), `keysAreLimitedToTenAMinute` (429), `theRoomIsOpenedWithoutHoldingTheCallRow`.
- [ ] Implement. `joinKey`: check the call → `rooms.open` → read the call again; when it is no longer joinable, `rooms.close` and refuse. Joinable = `CONNECTING` or `CONNECTED`.

### Task 3: LiveKit events

**Files:** create `C/interfaces/LiveKitWebhookController.java`, `C/domain/RoomEventVerifier.java`, `C/infrastructure/LiveKitWebhookVerifier.java`. Test `LiveKitWebhookIntegrationTests`.

**Produces:** `POST /api/v1/webhooks/livekit`; `RoomEventVerifier.callIn(byte[] body, String authorization): Optional<UUID>` — throws on a bad signature; empty for an event or room that is not ours. A valid event calls `CallPresenceService.refresh(callId)` (task 4).

- [ ] Tests first: `aSignedEventConnectsTheCall`, `aForgedSignatureAnotherKeyAnAlteredBodyAndAnExpiredTokenAreRefused` (each 400, call unchanged), `aMissingHeaderIsRefused`, `aBodyOver64KilobytesIsRefused` (413), `anEventAboutAnUnknownRoomIsAccepted` (200, nothing changes), `aRepeatedOrOutdatedEventChangesNothing`, `aRefusedEventLogsNoToken`.
- [ ] Implement. The checksum is compared in constant time. The bounded body read exists in `StripeWebhookController`: move it to `platform.api.BoundedBody` and use it in both.

### Task 4: Presence, lost connections and closing rooms

**Files:** create `C/application/{CallPresenceService,CallRoomJob}.java`. Modify `VoiceCall`, `CallTimeoutJob`, `CallExpiryService`, `CallRepository`, `CallSchedulingConfiguration` (2 threads). Remove `CallService.bothConnected`. Tests: `VoiceCallTests`, `CallPresenceIntegrationTests`, `CallRoomJobIntegrationTests`.

**Produces:**
- `VoiceCall.seen(RoomPresence presence, Instant now, CallLimits limits)` replaces `connected(...)`: `CONNECTING` with both present → `CONNECTED` from `bothSince`, kept between `answeredAt` and `now`; `CONNECTED` with someone missing → `absentSince`; both back → cleared; missing for 20 seconds → `CONNECTION_LOST`.
- `CallPresenceService.refresh(UUID callId): void` — asks LiveKit without a lock, then applies `seen` in one transaction.
- `CallRoomJob.runOnce()` every second: closes the rooms that are due (on failure tries again after 5 seconds), checks calls with `absentSince` older than 20 seconds, and checks `CONNECTING` calls at their deadline before they fail. `CallTimeoutJob` keeps only ringing and connected calls and never talks to LiveKit.
- `CallResponse.reconnecting: boolean`.

- [ ] Tests first: `aLostEventStillConnectsTheCallFromTheRealMoment`, `aTunnelOfTenSecondsDoesNotEndTheCall`, `twentySecondsAloneEndTheCall`, `everyEndClosesTheRoom` (hang-up, limit, delivery, lost), `aCallNeverAnsweredHasNoRoomToClose`, `whenLiveKitIsDownPeopleAreFreeAndTheRoomIsClosedLater`, `aSlowLiveKitDoesNotDelayTheThreeMinuteCut`, `whenLiveKitIsDownAConnectingCallFails`, `aClockAheadOrBehindNeverShortensOrLengthensTheLimit`.
- [ ] Implement, then run every `calls` test.

### Task 5: Documents, full checks and review

- [ ] `DEPLOYMENT.md` (three settings, webhook address `https://api.naddinaexpress.com/api/v1/webhooks/livekit`, automatic rooms off, separate projects per environment), `DOMAIN_MODEL.md` §26, `ARCHITECTURE.md`, `REVIEW.md`.
- [ ] Full backend suite in three parallel groups, `./mvnw -o -B verify -DskipTests`.
- [ ] One independent review, then the commit commands for the Project Owner.
- [ ] **Real check, only with the Project Owner's yes:** with the keys in `backend/.env`, create, list and delete one empty room in the trial project.

## Order of the pull requests

1. Tasks 1 and 2. 2. Tasks 3, 4 and 5.
