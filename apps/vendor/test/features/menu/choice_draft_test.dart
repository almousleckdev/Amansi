import 'package:flutter_test/flutter_test.dart';
import 'package:vendor_app/features/menu/presentation/choice_draft.dart';

import '../../support/test_menu.dart';

void main() {
  ChoiceDraft opened(ChoiceDraft draft) {
    addTearDown(draft.dispose);
    return draft;
  }

  ChoiceDraft edit({bool required = true, int minimum = 1, int maximum = 1, List<String> options = const ['A', 'B']}) =>
      opened(
        ChoiceDraft(
          choice: testChoice(required: required, minimum: minimum, maximum: maximum, displayOrder: 2, options: options),
          currency: 'XOF',
          nextDisplayOrder: 9,
        ),
      );

  (int, int) limits(ChoiceDraft draft) => (draft.toChoice().minimum, draft.toChoice().maximum);

  test('an unchanged option has nothing to save and keeps its place and limits', () {
    final draft = edit(minimum: 2, maximum: 3, options: ['A', 'B', 'C']);

    expect(draft.hasChanges, isFalse);
    expect(draft.toChoice().displayOrder, 2);
    expect(limits(draft), (2, 3));
  });

  test('one choice is 1 to 1 when required and 0 to 1 when not', () {
    final draft = edit();
    expect(limits(draft), (1, 1));
    draft.chooseRequired(required: false);
    expect(limits(draft), (0, 1));
    expect(draft.hasChanges, isTrue);
  });

  test('several choices never ask for more than the options offered', () {
    final draft = edit(minimum: 3, maximum: 3, options: ['A', 'B', 'C']);
    draft.removeOption(draft.options.last);

    expect(limits(draft), (2, 2));
    expect(draft.canRaiseMaximum, isFalse);
    draft.chooseRequired(required: false);
    expect(limits(draft), (0, 2));
  });

  test('a new option is complete once it and its choices have a name', () {
    final draft = opened(ChoiceDraft(currency: 'XOF', nextDisplayOrder: 9));
    expect(draft.isComplete, isFalse);

    draft.name.text = 'Sauce';
    draft.options.first.name.text = 'Piment';
    expect(draft.isComplete, isFalse);
    draft.options.last.name.text = 'Arachide';
    draft.options.last.extraPrice.text = '250';
    expect(draft.isComplete, isTrue);

    final choice = draft.toChoice();
    expect(choice.displayOrder, 9);
    expect(choice.options.map((option) => option.extraPrice), [cfa(0), cfa(250)]);
  });

  test('several needs at least two choices', () {
    final draft = edit(options: ['A'])..chooseSeveral(several: true);
    expect(draft.isComplete, isFalse);
  });
}
