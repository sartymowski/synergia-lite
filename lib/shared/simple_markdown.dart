/// Minimalny podzbiór Markdown dla dokumentów prawnych zapisanych w
/// `assets/legal/` (nagłówki `#`–`###`, akapity, listy `- `). Wspólny dla
/// ekranu w aplikacji i generatora wersji HTML (`tool/privacy_policy_html.dart`),
/// żeby obie wersje miały zawsze tę samą treść. Czysty Dart (bez Fluttera).
sealed class MdBlock {
  const MdBlock();
}

final class MdHeading extends MdBlock {
  const MdHeading(this.level, this.text);

  final int level;
  final String text;
}

final class MdParagraph extends MdBlock {
  const MdParagraph(this.text);

  final String text;
}

final class MdList extends MdBlock {
  const MdList(this.items);

  final List<String> items;
}

List<MdBlock> parseSimpleMarkdown(String source) {
  final blocks = <MdBlock>[];
  final paragraph = <String>[];
  final items = <String>[];

  void flush() {
    if (paragraph.isNotEmpty) {
      blocks.add(MdParagraph(paragraph.join(' ')));
      paragraph.clear();
    }
    if (items.isNotEmpty) {
      blocks.add(MdList([...items]));
      items.clear();
    }
  }

  for (final raw in source.split('\n')) {
    final line = raw.trimRight();
    final heading = RegExp(r'^(#{1,3})\s+(.*)$').firstMatch(line);
    if (heading != null) {
      flush();
      blocks.add(MdHeading(heading.group(1)!.length, heading.group(2)!.trim()));
    } else if (line.startsWith('- ')) {
      if (paragraph.isNotEmpty) flush();
      items.add(line.substring(2).trim());
    } else if (line.trim().isEmpty) {
      flush();
    } else if (items.isNotEmpty && raw.startsWith('  ')) {
      items[items.length - 1] = '${items.last} ${line.trim()}';
    } else {
      if (items.isNotEmpty) flush();
      paragraph.add(line.trim());
    }
  }
  flush();
  return blocks;
}
