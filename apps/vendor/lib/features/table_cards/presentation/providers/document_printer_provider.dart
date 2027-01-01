import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/device_document_printer.dart';
import '../../data/document_printer.dart';

final documentPrinterProvider = Provider<DocumentPrinter>((ref) => const DeviceDocumentPrinter());
