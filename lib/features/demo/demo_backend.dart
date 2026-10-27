import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'demo_data.dart';

/// Adapter HTTP trybu DEMO: odpowiada z [DemoData] w pamięci i NIGDY nie
/// otwiera połączenia sieciowego (nie deleguje do domyślnego adaptera Dio).
///
/// Każde żądanie zapisu (inne niż GET) jest odrzucane kodem 403 — w DEMO nic
/// nie jest wysyłane, nawet do fikcyjnego serwera. Nieznane ścieżki → 404.
class DemoHttpAdapter implements HttpClientAdapter {
  DemoHttpAdapter(this.data);

  final DemoData data;

  /// Dla testów i diagnostyki: odrzucone próby zapisu.
  int blockedWrites = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final uri = options.uri;
    if (options.method.toUpperCase() != 'GET') {
      blockedWrites++;
      return _json({
        'errors': ['Tryb DEMO: wysyłanie jest wyłączone.'],
      }, status: 403);
    }
    return switch (uri.host) {
      'synergia.librus.pl' => _synergia(uri),
      'wiadomosci.librus.pl' => _messages(uri),
      _ => _json({}, status: 404),
    };
  }

  ResponseBody _synergia(Uri uri) {
    const gateway = '/gateway/api/2.0/';
    if (uri.path == '/wiadomosci3') {
      return _redirect('https://wiadomosci.librus.pl/MultiDomainLogon?demo=1');
    }
    if (uri.path == '/wyloguj') return _text('');
    if (!uri.path.startsWith(gateway)) return _json({}, status: 404);
    final segments = uri.path.substring(gateway.length).split('/');
    Set<int> ids(int at) => segments.length > at
        ? {for (final s in segments[at].split(',')) ?int.tryParse(s)}
        : const {};
    return switch (segments.first) {
      'Me' => _json(data.me()),
      'Grades' when segments.length > 1 && segments[1] == 'Categories' => _json(
        data.categories(ids(2)),
      ),
      'Grades' => _json(data.grades()),
      'Subjects' => _json(data.subjects(ids(1))),
      'Users' => _json(data.users(ids(1))),
      'Timetables' => _json(
        data.timetable(
          DateTime.tryParse(uri.queryParameters['weekStart'] ?? '') ?? data.now,
        ),
      ),
      'Justifications' => _json(data.justifications()),
      _ => _json({}, status: 404),
    };
  }

  ResponseBody _messages(Uri uri) {
    if (uri.path == '/MultiDomainLogon') {
      return _redirect(
        '/module/inbox',
        setCookie: ['DEMOSID=demo; path=/; secure; HttpOnly'],
      );
    }
    if (uri.path == '/module/inbox') return _text('<html>DEMO</html>');
    if (!uri.path.startsWith('/api/')) return _json({}, status: 404);
    final path = uri.path.substring('/api/'.length);
    final q = uri.queryParameters;
    final parts = path.split('/');
    if (parts.length == 2 && parts[1] == 'messages') {
      return _json(
        data.page(
          parts[0],
          int.tryParse(q['page'] ?? '') ?? 1,
          int.tryParse(q['limit'] ?? '') ?? 20,
        ),
      );
    }
    if (parts.length == 3 && parts[1] == 'messages') {
      final detail = data.detail(parts[0], Uri.decodeComponent(parts[2]));
      return detail == null ? _json({}, status: 404) : _json(detail);
    }
    return switch (path) {
      'me' => _json(data.messagesMe()),
      'inbox/unreadMessagesCount' => _json(data.unread()),
      'receivers/types' => _json(data.recipientTypes()),
      'receivers/groups/school-employees' => _json(
        data.recipients(q['receiverType'] ?? ''),
      ),
      'receivers/student-subjects' => _json(data.teacherSubjects()),
      _ => _json({}, status: 404),
    };
  }

  static ResponseBody _json(Object json, {int status = 200}) =>
      ResponseBody.fromString(
        jsonEncode(json),
        status,
        headers: {
          Headers.contentTypeHeader: ['application/json; charset=utf-8'],
        },
      );

  static ResponseBody _text(String text) => ResponseBody.fromString(
    text,
    200,
    headers: {
      Headers.contentTypeHeader: ['text/html; charset=utf-8'],
    },
  );

  static ResponseBody _redirect(
    String location, {
    List<String> setCookie = const [],
  }) => ResponseBody.fromString(
    '',
    302,
    headers: {
      'location': [location],
      if (setCookie.isNotEmpty) 'set-cookie': setCookie,
    },
  );

  @override
  void close({bool force = false}) {}
}
