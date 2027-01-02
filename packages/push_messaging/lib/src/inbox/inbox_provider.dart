import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'inbox_list_controller.dart';
import 'inbox_notification.dart';

typedef InboxProvider<T> = AutoDisposeAsyncNotifierProvider<InboxListController<T>, PagedList<InboxNotification<T>>>;
