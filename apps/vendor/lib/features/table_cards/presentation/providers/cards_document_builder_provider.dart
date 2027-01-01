import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/cards_document.dart';
import '../../data/cards_document_builder.dart';

final cardsDocumentBuilderProvider = Provider<CardsDocumentBuilder>((ref) => buildCardsDocument);
