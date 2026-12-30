import 'dart:math';

import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter/widgets.dart';

import '../../../core/forms/form_draft.dart';
import '../data/dish_choice.dart';
import '../data/dish_option.dart';
import 'option_draft.dart';

class ChoiceDraft extends FormDraft {
  ChoiceDraft({DishChoice? choice, required this.currency, required int nextDisplayOrder})
    : _id = choice?.id,
      _displayOrder = choice?.displayOrder ?? nextDisplayOrder,
      _several = choice?.allowsSeveral ?? false,
      _required = choice?.required ?? true,
      _minimum = max(1, choice?.minimum ?? 1),
      _maximum = max(_fewestForSeveral, choice?.maximum ?? _fewestForSeveral),
      name = TextEditingController(text: choice?.name) {
    final known = choice?.options ?? const <DishOption>[];
    for (final option in known) {
      _options.add(OptionDraft(option: option));
    }
    while (_options.length < _fewestForSeveral && choice == null) {
      _options.add(OptionDraft());
    }
    markSaved();
    name.addListener(notifyListeners);
    for (final option in _options) {
      option.addListener(notifyListeners);
    }
  }

  static const longestName = 80;
  static const _fewestForSeveral = 2;

  final String? _id;
  final int _displayOrder;
  final String currency;
  final TextEditingController name;
  final List<OptionDraft> _options = [];
  final List<OptionDraft> _removedOptions = [];
  bool _several;
  bool _required;
  int _minimum;
  int _maximum;

  List<OptionDraft> get options => List.unmodifiable(_options);
  bool get several => _several;
  bool get required => _required;
  int get minimum => min(_minimum, maximum);
  int get maximum => min(_maximum, max(_fewestForSeveral, _options.length));
  bool get canLowerMinimum => minimum > 1;
  bool get canRaiseMinimum => minimum < maximum;
  bool get canLowerMaximum => maximum > max(_fewestForSeveral, _required ? minimum : 0);
  bool get canRaiseMaximum => maximum < _options.length;
  bool get canRemoveOption => _options.length > 1;

  @override
  List<Object?> get content => [
    name.text.trim(),
    _several,
    _required,
    if (_several) maximum,
    if (_several && _required) minimum,
    for (final option in _options) ...[option.name.text.trim(), option.extraPrice.text],
  ];

  @override
  bool get isComplete =>
      name.text.trim().isNotEmpty &&
      _options.every((option) => option.name.text.trim().isNotEmpty) &&
      (!_several || _options.length >= _fewestForSeveral);

  void chooseSeveral({required bool several}) {
    _several = several;
    notifyListeners();
  }

  void chooseRequired({required bool required}) {
    _required = required;
    notifyListeners();
  }

  void changeMinimum(int minimum) {
    _minimum = minimum;
    notifyListeners();
  }

  void changeMaximum(int maximum) {
    _maximum = maximum;
    notifyListeners();
  }

  void addOption() {
    _options.add(OptionDraft()..addListener(notifyListeners));
    notifyListeners();
  }

  void removeOption(OptionDraft option) {
    _options.remove(option);
    _removedOptions.add(option);
    notifyListeners();
  }

  DishChoice toChoice() => DishChoice(
    id: _id,
    name: name.text.trim(),
    required: _required,
    minimum: _required ? (_several ? minimum : 1) : 0,
    maximum: _several ? maximum : 1,
    displayOrder: _displayOrder,
    options: [
      for (final option in _options)
        DishOption(
          name: option.name.text.trim(),
          extraPrice: MoneyDto(amountMinorUnits: int.tryParse(option.extraPrice.text) ?? 0, currency: currency),
        ),
    ],
  );

  @override
  void dispose() {
    name.dispose();
    for (final option in [..._options, ..._removedOptions]) {
      option.dispose();
    }
    super.dispose();
  }
}
