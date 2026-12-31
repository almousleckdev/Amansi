import 'package:flutter/services.dart';

const _longestAmount = 9;

final wholeAmountFormatters = <TextInputFormatter>[
  FilteringTextInputFormatter.digitsOnly,
  LengthLimitingTextInputFormatter(_longestAmount),
];
