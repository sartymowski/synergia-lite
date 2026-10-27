// Generuje stronę HTML polityki prywatności z assets/legal/privacy-policy-pl.md
// (to samo źródło, które wyświetla aplikacja).
//
//   dart run tool/privacy_policy_html.dart [plik_wyjściowy]
//
// Domyślnie: dist/google-play/privacy-policy-pl.html. Wynik to samodzielna
// strona bez zewnętrznych skryptów i czcionek, do opublikowania pod adresem
// HTTPS podanym w Google Play Console.
import 'dart:convert';
import 'dart:io';

import 'package:synergia_lite/shared/simple_markdown.dart';

void main(List<String> args) {
  final source = File('assets/legal/privacy-policy-pl.md').readAsStringSync();
  final out = File(
    args.isNotEmpty ? args.first : 'dist/google-play/privacy-policy-pl.html',
  );
  out.parent.createSync(recursive: true);
  out.writeAsStringSync(render(source));
  final todo = RegExp(r'\[UZUPEŁNIJ[^\]]*\]').allMatches(source).length;
  stdout.writeln('Zapisano ${out.path}');
  if (todo > 0) {
    stdout.writeln(
      'UWAGA: $todo pól [UZUPEŁNIJ: …] — uzupełnij przed publikacją.',
    );
  }
}

String render(String markdown) {
  const esc = HtmlEscape(HtmlEscapeMode.element);
  final blocks = parseSimpleMarkdown(markdown);
  final title = blocks.whereType<MdHeading>().first.text;
  final body = StringBuffer();
  for (final block in blocks) {
    switch (block) {
      case MdHeading(:final level, :final text):
        body.writeln('<h$level>${esc.convert(text)}</h$level>');
      case MdParagraph(:final text):
        body.writeln('<p>${esc.convert(text)}</p>');
      case MdList(:final items):
        body.writeln('<ul>');
        for (final item in items) {
          body.writeln('  <li>${esc.convert(item)}</li>');
        }
        body.writeln('</ul>');
    }
  }
  return '''
<!doctype html>
<html lang="pl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc.convert(title)}</title>
<style>
  :root { color-scheme: light dark; --fg: #1b1b1f; --bg: #ffffff; --muted: #5d5e66; --accent: #2e6bd8; }
  @media (prefers-color-scheme: dark) { :root { --fg: #e4e2e6; --bg: #1b1b1f; --muted: #c6c6d0; --accent: #adc6ff; } }
  body { margin: 0; background: var(--bg); color: var(--fg); font: 16px/1.6 system-ui, -apple-system, "Segoe UI", Roboto, sans-serif; }
  main { max-width: 760px; margin: 0 auto; padding: 24px 16px 48px; }
  h1 { font-size: 1.6rem; line-height: 1.25; }
  h2 { font-size: 1.2rem; margin-top: 2rem; border-top: 1px solid color-mix(in srgb, var(--muted) 30%, transparent); padding-top: 1rem; }
  h3 { font-size: 1.05rem; margin-top: 1.4rem; }
  li { margin-bottom: .35rem; }
  p, li { overflow-wrap: anywhere; }
</style>
</head>
<body>
<main>
$body</main>
</body>
</html>
''';
}
