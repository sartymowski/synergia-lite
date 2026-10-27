import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../app/providers.dart';
import '../../core/network/session_cookies.dart';
import '../../core/network/synergia_api_client.dart';
import '../../core/security/session_store.dart';
import '../auth/data/auth_repository.dart';
import '../messages/data/drafts_store.dart';
import '../messages/data/messages_api_client.dart';
import '../messages/domain/message.dart';
import '../notifications/domain/ports.dart';
import '../notifications/presentation/notifications_providers.dart';
import 'demo_backend.dart';
import 'demo_data.dart';

/// Tryb DEMO (zob. docs/google-play/demo-mode.md): fikcyjne dane, bez
/// logowania do Librusa i bez sieci.
///
/// Izolacja od danych prawdziwych: DEMO działa w OSOBNYM `ProviderScope`
/// (tworzonym od nowa przy wejściu i usuwanym przy wyjściu). Wszystkie
/// magazyny są w pamięci, więc DEMO nie odczytuje ani nie nadpisuje sesji,
/// roboczych i stanu powiadomień z zaszyfrowanego magazynu; nie rejestruje
/// zadań w tle i nie pokazuje powiadomień. Nie jest zapamiętywany — restart
/// aplikacji zawsze wraca do zwykłego ekranu logowania.
final demoModeProvider = Provider<bool>((ref) => false);

/// Wejście do DEMO (z ekranu logowania) — ustawiane przez [AppRoot].
final demoEnterProvider = Provider<VoidCallback?>((ref) => null);

/// Wyjście z DEMO — w DEMO zastępuje wylogowanie.
final demoExitProvider = Provider<VoidCallback?>((ref) => null);

const demoWritesDisabledMessage =
    'Tryb DEMO: wysyłanie jest wyłączone. Żadne dane nie opuszczają telefonu.';

/// Nadpisania providerów dla zakresu DEMO.
List<Override> demoOverrides({
  required VoidCallback exit,
  DateTime? now,
  DemoHttpAdapter? adapter,
}) {
  final backend = adapter ?? DemoHttpAdapter(DemoData(now ?? DateTime.now()));
  // Fikcyjne „ciasteczko” tylko w pamięci — AuthController uzna sesję za
  // aktywną, a adapter i tak nie wysyła niczego w sieć.
  final session = InMemorySessionStore(SessionCookies({'DZIENNIKSID': 'demo'}));
  Dio dio() => Dio()..httpClientAdapter = backend;
  final api = SynergiaApiClient(
    sessionStore: session,
    dio: dio(),
    minInterval: Duration.zero,
  );
  return [
    demoModeProvider.overrideWithValue(true),
    demoExitProvider.overrideWithValue(exit),
    demoEnterProvider.overrideWithValue(null),
    sessionStoreProvider.overrideWithValue(session),
    webSessionCleanerProvider.overrideWithValue(const _NoWebCleaner()),
    apiClientProvider.overrideWithValue(api),
    messagesApiClientProvider.overrideWithValue(
      MessagesApiClient(
        synergiaSession: session,
        dio: dio(),
        minInterval: Duration.zero,
      ),
    ),
    draftsStoreProvider.overrideWithValue(DraftsStore(InMemoryKeyValueStore())),
    notificationsKeyValueStoreProvider.overrideWithValue(
      InMemoryKeyValueStore(),
    ),
    backgroundSyncAllowedProvider.overrideWithValue(false),
    syncSchedulerProvider.overrideWithValue(const _NoScheduler()),
    messageNotifierProvider.overrideWithValue(const _NoNotifier()),
    notificationPermissionProvider.overrideWithValue(const _NoNotifier()),
    initialNotificationIntentProvider.overrideWithValue(null),
  ];
}

class _NoWebCleaner implements WebSessionCleaner {
  const _NoWebCleaner();

  /// DEMO nie dotyka danych przeglądarki prawdziwego logowania.
  @override
  Future<void> clear() async {}
}

class _NoScheduler implements SyncScheduler {
  const _NoScheduler();

  @override
  Future<void> schedule() async {}

  @override
  Future<void> cancel() async {}

  @override
  Future<bool> isScheduled() async => false;
}

class _NoNotifier implements MessageNotifier, NotificationPermission {
  const _NoNotifier();

  @override
  Future<bool> canNotify() async => false;

  @override
  Future<bool> granted() async => false;

  @override
  Future<bool> request() async => false;

  @override
  Future<void> showNewMessages(
    String owner,
    List<MessageSummary> messages,
  ) async {}

  @override
  Future<void> showMonitoringPaused(String reason) async {}

  @override
  Future<void> cancelAll() async {}
}
