import 'dart:async';

import 'package:amansi_chat/amansi_chat.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/vendor_tab.dart';
import '../../../app/vendor_tab_provider.dart';

class MessagesPage extends ConsumerWidget {
  const MessagesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(vendorTabProvider, (_, tab) {
      if (tab == VendorTab.messages) unawaited(ref.read(chatListProvider.notifier).refresh());
    });
    return const ChatListScreen();
  }
}
