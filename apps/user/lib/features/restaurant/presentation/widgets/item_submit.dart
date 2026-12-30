import 'package:flutter/widgets.dart';
import '../../application/item_selection.dart';
import 'item_submission.dart';

typedef ItemSubmit = Future<ItemSubmission> Function(BuildContext context, ItemSelection selection);
