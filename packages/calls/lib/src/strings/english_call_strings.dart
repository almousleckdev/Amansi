import 'call_strings.dart';

class EnglishCallStrings extends CallStrings {
  const EnglishCallStrings();

  @override
  String get naddinaCall => 'Naddina call';
  @override
  String get calling => 'Calling…';
  @override
  String get ringing => 'Ringing…';
  @override
  String get incoming => 'Incoming call';
  @override
  String get connecting => 'Connecting…';
  @override
  String get reconnecting => 'Reconnecting…';
  @override
  String get ended => 'Call ended';
  @override
  String get rejected => 'Call declined';
  @override
  String get noAnswer => 'No answer';
  @override
  String get failed => 'The call failed';
  @override
  String get timeLimit => 'Time limit reached';
  @override
  String get orderEnded => 'The order has ended';
  @override
  String get connectionLost => 'Connection lost';
  @override
  String get almostOver => 'The call ends in a few seconds';
  @override
  String get answer => 'Answer';
  @override
  String get decline => 'Decline';
  @override
  String get hangUp => 'Hang up';
  @override
  String get mute => 'Mute';
  @override
  String get unmute => 'Unmute';
  @override
  String get speaker => 'Speaker';
  @override
  String get earpiece => 'Earpiece';
  @override
  String get close => 'Close';
  @override
  String get openSettings => 'Settings';
  @override
  String get notNow => 'Not now';
  @override
  String get microphoneTitle => 'Microphone needed';
  @override
  String get microphoneMessage => 'Allow the microphone in your phone settings to make and receive calls.';
  @override
  String get fullScreenTitle => 'Calls on a locked screen';
  @override
  String get fullScreenMessage =>
      'Allow Naddina to show calls in full screen. Without it, a call only appears as a notification.';
  @override
  String get contactSupport => 'Naddina Support';
  @override
  String get phoneCallTitle => 'This call cannot be made in the app';
  @override
  String get phoneCallMessage => 'Do you want to call with your phone? Your operator may charge for this call.';
  @override
  String get phoneCallConfirm => 'Call';
  @override
  String get busyProblem => 'This person is already in a call. Try again in a moment.';
  @override
  String get notSupportedProblem => 'This person cannot receive calls right now. Send a message instead.';
  @override
  String get unavailableProblem => 'Calls are not available right now.';
  @override
  String get tooManyProblem => 'Too many calls in a short time. Try again in a few minutes.';
  @override
  String get notAllowedProblem => 'Calling is no longer possible for this order.';
  @override
  String get networkProblem => 'Check your internet connection and try again.';
}
