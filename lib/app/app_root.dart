import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../features/demo/demo_mode.dart';
import 'app.dart';

/// Przełącza aplikację między zwykłym zakresem providerów a odizolowanym
/// zakresem DEMO. Zmiana [ProviderScope] (inny klucz) usuwa cały stan
/// poprzedniego zakresu — dane DEMO i prawdziwe nigdy się nie mieszają.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key, this.overrides = const []});

  /// Nadpisania zwykłego zakresu (np. zainicjalizowane powiadomienia).
  final List<Override> overrides;

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _demo = false;

  @override
  Widget build(BuildContext context) => ProviderScope(
    key: ValueKey(_demo),
    // Bez automatycznych ponowień: odświeżanie tylko na żądanie użytkownika,
    // żeby nie generować zbędnego ruchu do Synergii.
    retry: (_, _) => null,
    overrides: _demo
        ? demoOverrides(exit: () => setState(() => _demo = false))
        : [
            ...widget.overrides,
            demoEnterProvider.overrideWithValue(
              () => setState(() => _demo = true),
            ),
          ],
    child: const SynergiaLiteApp(),
  );
}
