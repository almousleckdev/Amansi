import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:flutter/widgets.dart';

import 'booking_extra.dart';
import 'strings/booking_strings.dart';

class BookingExtrasCard extends StatelessWidget {
  const BookingExtrasCard({super.key, required this.extras});

  final List<BookingExtra> extras;

  @override
  Widget build(BuildContext context) {
    final strings = BookingStrings.of(context);
    return AmansiSectionCard(
      title: strings.extrasTitle,
      subtitle: strings.payOnSite,
      child: Column(
        children: [
          for (final extra in extras) AmansiFactRow(label: extra.name, value: strings.extraPrice(extra.price)),
        ],
      ),
    );
  }
}
