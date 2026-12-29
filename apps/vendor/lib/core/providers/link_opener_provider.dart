import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final linkOpenerProvider = Provider<Future<bool> Function(Uri uri)>((ref) => openExternalLink);
