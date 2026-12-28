# Voice calls, part 5: replace phone calls and hide numbers

**Goal:** A customer and a rider call each other in the app, and the backend can stop sending their numbers to each other.

**Spec:** `docs/superpowers/specs/2026-12-28-in-app-voice-calls-design.md`, "Phone numbers", "Reaching someone who cannot be called" and "Order of deployment in step 5".

## Global constraints

- `phoneNumber` (rider) and `recipientPhone` (customer) keep their names and carry `7******8` when hidden: first and last digit of the local number, six stars, no country code.
- Hiding is a switch, off by default: `AMANSI_HIDE_PHONE_NUMBERS`. The Project Owner turns it on after most people have updated. Older apps would otherwise dial a hidden number.
- The customer keeps seeing the recipient number they typed. The restaurant and the admin panel keep the full number.
- The call answer always carries only the hidden number of the other person.
- Calling the restaurant, support and emergency services stays an ordinary phone call.

## Review focus

1. A hidden number must never reach the phone dialer.
2. Calls switched off, or the other app too old: the ordinary call is still offered while the number is not hidden.
3. No internet, or the chat closed, when the call button is pressed.
4. Every rider answer with a delivery (current, one, accept, advance, complete) hides the number, not only the first.
5. An order without a recipient number, or an account without a phone number.

## Tasks

### 1. Backend: hidden numbers
- `PhoneNumber.hidden(@Nullable String) : @Nullable String`, never throws.
- `ContactNumbers.shown(@Nullable String)` in `deliverydispatch.interfaces`, reads `amansi.dispatch.hide-phone-numbers`.
- `AdminDropoffResponse` for the admin panel, `DropoffResponse` for the apps.
- `CallCounterpart.hiddenPhoneNumber`, `CallResponse.counterpartPhone`.
- Tests: `PhoneNumberTests`, `HiddenPhoneNumbersIntegrationTests`, `DeliveryControllersIntegrationTests` (switch off), `CallFlowIntegrationTests`.

### 2. Calls package
- `CallState.phone`, shown under the name while nobody has answered.
- `OrderCall.start(context, ref, {orderId, counterpart, phoneNumber, dial})`: in-app call; when it is not possible and the number is complete, offers the ordinary call.
- `callHelpProvider` and a support button after an outgoing call that was missed or failed.
- Tests: `order_call_test.dart`, `call_screen_test.dart`, `call_controller_test.dart`.

### 3. Both apps
- Customer: choices "Chat in the app" and "Call the rider". SMS code and texts removed.
- Rider: the customer's call buttons use `OrderCall`; support button after an unanswered call.

### 4. Documents, all checks, one independent review, one fix pass
