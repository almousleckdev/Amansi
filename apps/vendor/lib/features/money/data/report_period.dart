import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';

class ReportPeriod {
  const ReportPeriod({required this.from, required this.to});

  factory ReportPeriod.dayOf(DateTime moment) {
    final day = formatOperatingDate(operatingTime(moment));
    return ReportPeriod(from: day, to: day);
  }

  final String from;
  final String to;

  Map<String, dynamic> toQuery() => {'from': from, 'to': to};
}
