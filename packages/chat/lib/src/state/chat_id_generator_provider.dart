import 'package:amansi_network/amansi_network.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final chatIdGeneratorProvider = Provider<RequestIdGenerator>((ref) => RequestIdGenerator());
