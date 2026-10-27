import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:synergia_lite/app/app.dart';
import 'package:synergia_lite/features/demo/demo_backend.dart';
import 'package:synergia_lite/features/demo/demo_data.dart';
import 'package:synergia_lite/features/demo/demo_mode.dart';

/// Zapisuje każde żądanie i kod odpowiedzi adaptera DEMO.
class _RecordingDemoAdapter extends DemoHttpAdapter {
  _RecordingDemoAdapter(super.data);

  final log = <(String, int)>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final r = await super.fetch(options, requestStream, cancelFuture);
    log.add(('${options.method} ${options.uri}', r.statusCode));
    return r;
  }
}

void main() {
  final now = DateTime(2026, 10, 21, 9);

  test('adapter DEMO odrzuca każdy zapis i nie zna obcych hostów', () async {
    final adapter = DemoHttpAdapter(DemoData(now));
    final dio = Dio()
      ..httpClientAdapter = adapter
      ..options.validateStatus = (_) => true;
    final post = await dio.post<dynamic>(
      'https://wiadomosci.librus.pl/api/messages',
      data: {'topic': 'x'},
    );
    expect(post.statusCode, 403);
    final form = await dio.post<dynamic>(
      'https://synergia.librus.pl/eusprawiedliwienia/dodaj',
    );
    expect(form.statusCode, 403);
    expect(adapter.blockedWrites, 2);
    final other = await dio.get<dynamic>('https://example.com/');
    expect(other.statusCode, 404);
  });

  testWidgets(
    'DEMO: wszystkie moduły na fikcyjnych danych, bez zapisu, oznaczenie i wyjście',
    (tester) async {
      final adapter = _RecordingDemoAdapter(DemoData(now));
      var exited = 0;
      await tester.pumpWidget(
        ProviderScope(
          retry: (_, _) => null,
          overrides: demoOverrides(exit: () => exited++, adapter: adapter),
          child: const SynergiaLiteApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Synergia Lite DEMO'), findsOneWidget);
      expect(
        find.text('TRYB DEMO — dane fikcyjne, nic nie jest wysyłane'),
        findsOneWidget,
      );
      expect(find.text('DEMO — dane fikcyjne · Uczeń: Zosia'), findsOneWidget);
      expect(find.text('Biologia'), findsWidgets);

      await tester.tap(find.text('Plan lekcji'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wiadomości'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Wycieczka klasowa — zgody'), findsOneWidget);
      await tester.tap(find.text('Usprawiedliwienia'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Przeziębienie'), findsOneWidget);

      // Oficjalny moduł (prawdziwa strona Librusa) jest w DEMO zablokowany.
      await tester.tap(find.text('Nowe (Librus)'));
      await tester.pump();
      expect(
        find.textContaining('Tryb DEMO: oficjalny formularz'),
        findsOneWidget,
      );
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final failed = [
        for (final (request, status) in adapter.log)
          if (status >= 400) '$request → $status',
      ];
      expect(failed, isEmpty, reason: 'każde żądanie obsłużone lokalnie');
      expect(adapter.blockedWrites, 0);
      expect(adapter.log.every((e) => e.$1.startsWith('GET https://')), isTrue);

      await tester.tap(find.byTooltip('Zakończ tryb DEMO'));
      await tester.pumpAndSettle();
      expect(exited, 1);
    },
  );
}
