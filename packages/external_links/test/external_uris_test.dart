import 'package:amansi_external_links/amansi_external_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a phone number opens the dialer', () {
    expect(phoneUri('+22370000001').toString(), 'tel:+22370000001');
  });

  test('a phone number opens WhatsApp without the plus sign', () {
    expect(whatsappUri('+223 70 00 00 01').toString(), 'https://wa.me/22370000001');
  });

  test('an address opens the mail app', () {
    expect(emailUri('help@example.com').toString(), 'mailto:help@example.com');
  });

  test('a website page opens in the language of the app', () {
    final page = websitePageUri(baseUrl: 'https://example.com', language: 'fr', path: '/legal/terms');

    expect(page.toString(), 'https://example.com/fr/legal/terms');
  });
}
