# Voice Calls, Part 3: Ringing — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** When a call starts, the backend makes the other phone ring (Android through Firebase, iPhone directly through Apple), stops the ringing when the call is over, and tells both apps live about every change. Still switched off; the app side is part 4.

**Architecture:** `notifications` owns the phones and the pushes and publishes one service, `CallPushService`. `calls` owns the moment: after the commit it announces each change. No push or live message is sent inside a database transaction.

**Tech Stack:** Java 21 HTTP client (HTTP/2), `nimbus-jose-jwt` (present), Firebase Admin (present), WireMock (present). No new library.

**Spec:** `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md`, sections "Ringing" and rule 9. Built on parts 1 and 2, not committed yet by the Project Owner's choice.

## Global Constraints

- A push holds only `type`, `callId` and `expiresAt`. No name, no number.
- Apple: `POST /3/device/{token}`, `apns-push-type: voip`, topic `<app id>.voip`, priority 10, expiration = the end of the ringing. A VoIP push is sent only for a call that is still ringing, never to stop one.
- The Apple token is ES256, renewed every 40 minutes (Apple allows 20 to 60). All of the key, key id and team id, or none: with only some the backend refuses to start and never shows a value.
- Without the Apple settings an iPhone cannot be called: `409 CALL_NOT_SUPPORTED`.
- An account rings on one phone: the last one that registered.
- A push that fails never breaks a call.

## Review Focus

1. The call is cancelled while the push is on its way: the phone must not ring for a dead call longer than needed.
2. A person changes phone, signs out, or signs in with another account on the same phone: the old phone must not ring.
3. Apple or Firebase is slow or down: starting, cancelling and the 180 second limit are not delayed.
4. A development iPhone build and a store build use different Apple servers.
5. Somebody listens to another person's call topic.

## Tasks

### Task 1: The phone that rings
`V95__call_devices.sql` (`notifications.call_device`: account, app, platform, token, Apple environment); `CallDevice`, `CallDeviceRepository`, `CallApp`, `ApplePushEnvironment`; `CallDeviceService`; `PUT` and `DELETE /api/v1/{customer|driver}/devices/call-token` `{platform, token, environment}`. Signing out (`DELETE push-token`) and account deletion remove it. It rings only while the sign-in it was registered with is the current one.
- [ ] Tests: `CallDeviceEndpointsIntegrationTests`.

### Task 2: Pushes
`CallPushService.canRing(accountId)`, `.ring(accountId, callId, expiresAt)`, `.stopRinging(accountId, callId)`; port `IphoneCallPush` with `ApplePushClient`; `PushAlertKind.SILENT` for Android data messages. Dead tokens are forgotten.
- [ ] Tests: `ApplePushClientTests` (WireMock), `ApplePushConfigurationTests`, `CallPushServiceTests`, `FirebaseMessageFactoryTests`.

### Task 3: Ringing and live updates
Ports `CallRinger`, `CallEventPublisher`; `CallAnnouncer`; rule 9 in `CallService.start`; topic `/topic/calls.party.<ROLE>.<id>` on the existing chat connection; `GET /calls/availability` `{available, topic}`.
- [ ] Tests: `CallRingingIntegrationTests`, `CallLiveUpdatesIntegrationTests`, `CallAnnouncerTests`.

### Task 4: Documents, full checks, one independent review

## Carried into part 4

- The app registers its call token after every sign-in (each sign-in is a new session) and after each token change. At sign-out it also cancels its own VoIP registration, because a sign-out without internet never reaches the backend.
- The same ring can arrive twice: ignore a call id that is already shown.
- An app that is woken by a push reads the call from the backend first and closes the screen when the call is over. On iPhone the ringing is stopped by the live connection or by `expiresAt`.
- A live event is a hint: read the call again. Events may arrive out of order.
