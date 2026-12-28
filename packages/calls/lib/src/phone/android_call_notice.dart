import 'package:flutter_callkit_incoming/entities/entities.dart';

import '../strings/call_strings.dart';

CallKitParams androidCallNotice(String callId, {required CallStrings strings, String? name, Duration? ringFor}) =>
    CallKitParams(
      id: callId,
      appName: 'Naddina',
      nameCaller: name == null || name.isEmpty ? strings.naddinaCall : name,
      handle: strings.naddinaCall,
      type: 0,
      duration: ringFor?.inMilliseconds,
      missedCallNotification: const NotificationParams(showNotification: false),
      callingNotification: NotificationParams(
        showNotification: true,
        isShowCallback: true,
        subtitle: strings.naddinaCall,
        callbackText: strings.hangUp,
      ),
      android: AndroidParams(
        isCustomNotification: false,
        isShowLogo: false,
        isShowFullLockedScreen: true,
        isImportant: true,
        ringtonePath: 'system_ringtone_default',
        backgroundColor: '#1B3B36',
        incomingCallNotificationChannelName: strings.incoming,
        textAccept: strings.answer,
        textDecline: strings.decline,
      ),
    );
