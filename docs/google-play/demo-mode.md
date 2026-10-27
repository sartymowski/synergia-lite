# Tryb DEMO

Cel: umożliwić recenzentom Google (i zainteresowanym rodzicom) obejrzenie wszystkich funkcji bez
konta Librusa i bez danych prawdziwych osób. Wejście: ekran logowania → „Tryb DEMO (fikcyjne dane)”.

## Gwarancje i ich realizacja

| Wymaganie | Realizacja | Test |
|---|---|---|
| Wyraźne oznaczenie | pomarańczowy pasek „TRYB DEMO — dane fikcyjne, nic nie jest wysyłane” nad każdym ekranem (`MaterialApp.builder`), tytuł „Synergia Lite DEMO”, podtytuł „DEMO — dane fikcyjne” | `test/features/demo/demo_mode_test.dart` |
| Tylko lokalne, fikcyjne dane | `lib/features/demo/demo_data.dart` (osoby: „Ewa Przykładowa”, „Jan Testowy”…, uczennica „Zosia”); daty względem dnia uruchomienia | jw. |
| Oceny, plan, wiadomości, usprawiedliwienia | odpowiedzi w kształcie prawdziwego API — działają **te same** parsery i ekrany co w normalnym trybie | każde żądanie obsłużone kodem < 400 |
| Bez logowania do Librusa | sesja = fikcyjne ciasteczko w pamięci (`InMemorySessionStore`) | |
| Bez produkcyjnego API / sieci | `DemoHttpAdapter` zastępuje adapter Dio i **nigdy** nie deleguje do sieci; obce hosty → 404 | `adapter DEMO odrzuca…` |
| Bez wysyłania wiadomości i usprawiedliwień | adapter odrzuca każde żądanie inne niż GET (403); dodatkowo przycisk „Wyślij” i oficjalny formularz Librusa pokazują komunikat zamiast działania; natywna wysyłka usprawiedliwień i tak wyłączona flagą | jw. |
| Bez mieszania danych DEMO i prawdziwych | DEMO działa w **osobnym `ProviderScope`** (`lib/app/app_root.dart`): magazyny w pamięci zamiast zaszyfrowanego magazynu, brak czyszczenia WebView, brak zadań w tle i powiadomień. Wyjście (ikona „Zakończ tryb DEMO”) usuwa cały zakres; DEMO nie jest zapamiętywany — restart wraca do logowania | |
| Jawność wobec Google | instrukcja App access mówi wprost, że to tryb demonstracyjny | [app-access.md](app-access.md) |

## Ograniczenia

- Recenzent nie zobaczy prawdziwej integracji (logowanie, odpowiedzi Librusa) — zob. [app-access.md](app-access.md).
- Dane DEMO są stałe; zmiany (np. robocze wiadomości) znikają po wyjściu.
- Ustawienia powiadomień w DEMO są nieaktywne (synchronizacja w tle wyłączona w wydaniu).
