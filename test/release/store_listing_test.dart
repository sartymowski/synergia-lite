import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Limity Google Play dla tekstów w docs/google-play/store-listing-pl.md.
void main() {
  final doc = File('docs/google-play/store-listing-pl.md').readAsStringSync();

  String section(String name) {
    final m = RegExp(
      '<!-- $name -->\\s*\\n(.*?)\\n\\s*<!-- /$name -->',
      dotAll: true,
    ).firstMatch(doc);
    expect(m, isNotNull, reason: 'brak sekcji $name');
    return m!.group(1)!.trim();
  }

  test('limity znaków Google Play', () {
    expect(section('name').length, lessThanOrEqualTo(30));
    expect(section('short').length, lessThanOrEqualTo(80));
    expect(section('full').length, lessThanOrEqualTo(4000));
    final notes = section(
      'release-notes',
    ).replaceAll(RegExp(r'</?pl-PL>'), '').trim();
    expect(notes.length, lessThanOrEqualTo(500));
  });

  test('opis nie sugeruje oficjalnego produktu', () {
    final full = section('full').toLowerCase();
    expect(full, contains('nieoficjaln'));
    expect(full, contains('nie jest produktem firmy librus'));
    expect(section('name').toLowerCase(), isNot(contains('librus')));
    expect(
      section('name').toLowerCase(),
      isNot(contains('oficjalna aplikacja')),
    );
  });
}
