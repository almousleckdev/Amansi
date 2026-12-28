import 'package:intl/intl.dart';

String orderPlacedLabel(DateTime placedAt, String localeName) =>
    DateFormat.yMMMd(localeName).add_Hm().format(placedAt.toLocal());
