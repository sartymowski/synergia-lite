import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synergia_lite/features/legal/privacy_policy_screen.dart';
import 'package:synergia_lite/shared/simple_markdown.dart';

import '../../../tool/privacy_policy_html.dart' as html;

void main() {
  final source = File(PrivacyPolicyScreen.asset).readAsStringSync();

  test('polityka: tylko obsługiwany podzbiór Markdown, kluczowe sekcje', () {
    final blocks = parseSimpleMarkdown(source);
    expect(blocks.first, isA<MdHeading>());
    final headings = blocks.whereType<MdHeading>().map((h) => h.text);
    for (final section in [
      'Kim jesteśmy',
      'Komu przekazywane są dane',
      'Jak długo przechowujemy dane',
      'Kontakt',
    ]) {
      expect(headings.any((h) => h.contains(section)), isTrue, reason: section);
    }
    // Tabele i wyróżnienia nie są renderowane — nie mogą trafić do źródła.
    expect(source.contains('|'), isFalse);
    expect(source.contains('**'), isFalse);
  });

  test('wersja HTML ma tę samą treść i escapuje znaki specjalne', () {
    final page = html.render('# A & B\n\nTekst <b>\n\n- punkt');
    expect(page, contains('<h1>A &amp; B</h1>'));
    expect(page, contains('<p>Tekst &lt;b&gt;</p>'));
    expect(page, contains('<li>punkt</li>'));
    expect(page, contains('<html lang="pl">'));
  });

  testWidgets('ekran polityki prywatności wyświetla treść', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: PrivacyPolicyScreen(load: () async => source)),
    );
    await tester.pumpAndSettle();
    expect(find.text('Polityka prywatności aplikacji Synergia Lite'), findsOne);
    expect(find.text('1. Kim jesteśmy'), findsOne);
  });
}
