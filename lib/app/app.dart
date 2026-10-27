import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/demo/demo_mode.dart';
import '../features/notifications/presentation/notifications_providers.dart';
import 'router.dart';
import 'theme.dart';

class SynergiaLiteApp extends ConsumerWidget {
  const SynergiaLiteApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Uzgadnia harmonogram sprawdzania w tle przy zmianach stanu logowania.
    ref.watch(backgroundSyncReconcilerProvider);
    final demo = ref.watch(demoModeProvider);
    return MaterialApp.router(
      title: demo ? 'Synergia Lite DEMO' : 'Synergia Lite',
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: ref.watch(routerProvider),
      debugShowCheckedModeBanner: false,
      // Tryb DEMO jest oznaczony na każdym ekranie.
      builder: demo
          ? (context, child) => Column(
              children: [
                const _DemoStrip(),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: child ?? const SizedBox(),
                  ),
                ),
              ],
            )
          : null,
    );
  }
}

/// Pasek nad każdym ekranem trybu DEMO (także nad ekranami szczegółów).
class _DemoStrip extends StatelessWidget {
  const _DemoStrip();

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.deepOrange.shade700,
    child: SafeArea(
      bottom: false,
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            'TRYB DEMO — dane fikcyjne, nic nie jest wysyłane',
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: Colors.white),
          ),
        ),
      ),
    ),
  );
}
