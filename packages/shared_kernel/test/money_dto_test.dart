import 'package:amansi_shared_kernel/amansi_shared_kernel.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses the backend money shape', () {
    final money = MoneyDto.fromJson({'amountMinorUnits': 2500, 'currency': 'XOF'});

    expect(money.amountMinorUnits, 2500);
    expect(money.currency, 'XOF');
  });

  test('adds and multiplies amounts of the same currency', () {
    const base = MoneyDto(amountMinorUnits: 2000, currency: 'XOF');
    const extra = MoneyDto(amountMinorUnits: 500, currency: 'XOF');

    expect((base + extra).amountMinorUnits, 2500);
    expect((base * 3).amountMinorUnits, 6000);
    expect((base - extra).amountMinorUnits, 1500);
  });

  test('refuses to add amounts of different currencies', () {
    const xof = MoneyDto(amountMinorUnits: 1, currency: 'XOF');
    const eur = MoneyDto(amountMinorUnits: 1, currency: 'EUR');

    expect(() => xof + eur, throwsArgumentError);
  });

  test('formats whole XOF with grouped thousands and the FCFA suffix', () {
    const money = MoneyDto(amountMinorUnits: 12500, currency: 'XOF');

    expect(money.format('en'), '12,500 FCFA');
    expect(money.format('fr').replaceAll(RegExp(r'\s'), ' '), '12 500 FCFA');
  });

  test('formats zero', () {
    const money = MoneyDto(amountMinorUnits: 0, currency: 'XOF');

    expect(money.format('en'), '0 FCFA');
  });

  test('splits the grouped amount from the currency symbol', () {
    const price = MoneyDto(amountMinorUnits: 9425, currency: 'XOF');

    expect(price.formatAmount('en'), '9,425');
    expect(price.symbol, 'FCFA');
    expect(price.format('en'), '9,425 FCFA');
  });

  test('keeps an unknown currency code as its symbol', () {
    expect(const MoneyDto(amountMinorUnits: 5, currency: 'EUR').symbol, 'EUR');
  });

  test('formats with the currency code when an app asks for it', () {
    const money = MoneyDto(amountMinorUnits: 7500, currency: 'XOF');

    expect(money.formatWithCode('fr'), '7\u202f500 XOF');
    expect(money.formatWithCode('en'), '7,500 XOF');
    expect(money.formatSigned('en', credit: true), '+7,500 XOF');
    expect(money.formatSigned('en', credit: false), '−7,500 XOF');
  });

  test('two amounts are equal when the value and the currency are', () {
    expect(
      const MoneyDto(amountMinorUnits: 1, currency: 'XOF'),
      MoneyDto.fromJson({'amountMinorUnits': 1, 'currency': 'XOF'}),
    );
    expect(
      const MoneyDto(amountMinorUnits: 1, currency: 'XOF') == const MoneyDto(amountMinorUnits: 1, currency: 'USD'),
      isFalse,
    );
  });
}
