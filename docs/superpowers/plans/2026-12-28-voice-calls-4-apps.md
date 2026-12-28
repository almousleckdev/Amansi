# Voice Calls, Part 4: The Apps — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A customer and a rider can call each other from their chat, with real ringing on both kinds of phone, call screens and call history. The button stays hidden until the backend says calls are available.

**Architecture:** A new shared package `packages/calls` holds everything about a call. The backend decides; the app shows what the backend says. A live event or a push is only a hint: the app reads the call again. `packages/chat` shows history and offers a button through one small interface and does not know the calls package.

**Tech Stack:** Flutter, Riverpod, `livekit_client` 2.16, `flutter_callkit_incoming` 3.1.6 (both approved in the spec).

**Spec:** `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md`, sections "Ringing" and "Apps". Masked numbers and removing the phone actions are part 5.

## Global Constraints

- No comments in source, one type per file, no nested types, Material icons on both platforms, native dialogs and sheets per platform, French and English texts.
- No name and no number in a push or in a log. The ringing screen first shows "Appel Naddina" / "Naddina call".
- Every iPhone VoIP push shows a call at once, even when the call is already over.
- One call per call id, whether it arrives by push, live event or both.
- The microphone is asked for before a call starts or is answered.

## Review Focus

1. The iPhone app is closed: a VoIP push starts it without a window, and Flutter must already be running.
2. The answer is tapped while the app is still starting: the tap must not be lost.
3. The call ended before the app could answer, or the live connection is missing: no endless ringing or endless "Connecting".
4. Signing out, or losing the session, during a call or while ringing.
5. The microphone stays open after the call ends, or is taken twice.

## Tasks

### Task 1: Call entries in the chat (`packages/chat`)
`ChatMessageKind.call`, `ChatCallNote(outcome, duration)`, a call bubble, list preview, "Call back" on a missed call, `ChatCallAction` with a header button. A call entry that is not `MISSED` neither counts as unread nor raises an alert.

### Task 2: Call rules (`packages/calls`)
Models, `CallApi`/`HttpCallApi`, ports `CallAudio`, `CallPhone` (native call screens), `MicrophoneAccess`, and `CallController`: start, answer, decline, hang up, mute, speaker, follow live events, read the call again on a timer, end.

### Task 3: Screens
`CallScreen`, `CallScope` (opens and closes the screen, shows messages), texts.

### Task 4: Devices
`LiveKitCallAudio`, `NativeCallPhone`, `CallPhoneRegistration` (call token), the Android background message, the iPhone plugin (`PushKit`, Apple environment).

### Task 5: Both apps
Wiring, permissions and background modes, one Flutter engine started with the app on iPhone, login readable after the first unlock.

### Task 6: Documents, all checks, one independent review
