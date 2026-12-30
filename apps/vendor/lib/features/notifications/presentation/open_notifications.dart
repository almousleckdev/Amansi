import 'package:flutter/material.dart';

import 'screens/notifications_screen.dart';

void openNotifications(BuildContext context) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const NotificationsScreen()));
