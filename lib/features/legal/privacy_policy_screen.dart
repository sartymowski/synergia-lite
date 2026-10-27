import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../shared/simple_markdown.dart';

/// Polityka prywatności dołączona do aplikacji (działa bez sieci). Ta sama
/// treść jest publikowana jako strona HTTPS podana w Google Play.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key, this.load});

  static const asset = 'assets/legal/privacy-policy-pl.md';

  /// Do testów; domyślnie zasób aplikacji.
  final Future<String> Function()? load;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Polityka prywatności')),
      body: FutureBuilder<String>(
        future: (load ?? () => rootBundle.loadString(asset))(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Nie udało się wczytać polityki prywatności.'),
            );
          }
          final text = snapshot.data;
          if (text == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return SelectionArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: [
                for (final block in parseSimpleMarkdown(text))
                  switch (block) {
                    MdHeading(:final level, :final text) => Padding(
                      padding: EdgeInsets.only(
                        top: level == 1 ? 0 : 16,
                        bottom: 6,
                      ),
                      child: Text(
                        text,
                        style: switch (level) {
                          1 => theme.textTheme.titleLarge,
                          2 => theme.textTheme.titleMedium,
                          _ => theme.textTheme.titleSmall,
                        },
                      ),
                    ),
                    MdParagraph(:final text) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(text, style: theme.textTheme.bodyMedium),
                    ),
                    MdList(:final items) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final item in items)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('•  '),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  },
              ],
            ),
          );
        },
      ),
    );
  }
}
