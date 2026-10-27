# Google Play — Data safety (projekt odpowiedzi)

Stan kodu: commit `fca15de`, wersja 1.0.0-beta.2+3, build release **bez** flag eksperymentalnych.
Definicje Google: [Data safety — pomoc Play Console](https://support.google.com/googleplay/android-developer/answer/10787469)
(sprawdzone 2026-10-28). **Nie przesłano do Play Console** — wymaga decyzji właściciela.

Legenda: ✅ ustalone w kodzie · ⚠️ **DO POTWIERDZENIA** (interpretacja definicji Google albo decyzja właściciela).

## 1. Audyt przepływu danych (podstawa odpowiedzi)

### Połączenia sieciowe (jedyne w aplikacji)

| Cel | Host | Metody | Co wysyła aplikacja | Źródło |
|---|---|---|---|---|
| API Synergii | `synergia.librus.pl/gateway/api/2.0/` | GET | ciasteczka sesji, parametry (np. `weekStart`, identyfikatory przedmiotów) | `lib/core/network/synergia_api_client.dart` |
| Wylogowanie | `synergia.librus.pl/wyloguj` | GET | ciasteczka sesji | `SynergiaApiClient.endRemoteSession` |
| Serwis wiadomości | `wiadomosci.librus.pl/api/` (+ inicjalizacja przez `synergia.librus.pl/wiadomosci3`) | GET, **POST** (wysłanie wiadomości/odpowiedzi) | ciasteczka sesji; przy wysyłce: **temat, treść, identyfikatory adresatów** | `lib/features/messages/data/messages_api_client.dart`, `messages_repository.dart` |
| e-Usprawiedliwienia natywne | `synergia.librus.pl/eusprawiedliwienia/dodaj` | POST | — **wyłączone** w buildzie Play (`SYNERGIA_NATIVE_EXCUSE_SUBMIT=false`) | `lib/features/excuses/domain/excuse_submission.dart` |
| WebView logowania | `*.librus.pl` (strony Librusa) | przeglądarka | dane wpisywane przez użytkownika na stronach Librusa; aplikacja nie wstrzykuje JS, nie ma mostów JS, nie czyta pól | `lib/features/auth/presentation/login_screen.dart` |
| WebView e-Usprawiedliwień | `synergia.librus.pl/eusprawiedliwienia` | przeglądarka | jw. — formularz obsługuje Librus | `official_excuses_screen.dart` |

Brak innych hostów: brak analityki, reklam, crash reportingu, Firebase, FCM, własnego serwera.
Zależności (pubspec): dio, flutter_secure_storage, flutter_riverpod, go_router, webview_flutter(_android),
html, workmanager, flutter_local_notifications — żadna nie wysyła danych sama z siebie.
Tryb DEMO nie wykonuje żadnych połączeń (`lib/features/demo/demo_backend.dart`, test `test/features/demo`).

### Dane w telefonie (nie są „zbierane” w rozumieniu Google, jeśli nie opuszczają urządzenia)

Sesja (Keystore), robocze wiadomości (Keystore), ustawienia i identyfikatory ostatnio widzianych
wiadomości (Keystore), dane WebView. Dane z dziennika tylko w RAM. `allowBackup=false`.

## 2. Odpowiedzi — sekcja „Data collection and security”

| Pytanie | Proponowana odpowiedź | Uzasadnienie |
|---|---|---|
| Does your app collect or share any of the required user data types? | ⚠️ **Yes** (rekomendacja ostrożna) | Wysłanie wiadomości przesyła treść napisaną przez użytkownika poza urządzenie (POST do Librusa). Definicja Google: „Collect” = transmitting data from your app off a user's device — bez wyjątku dla usług stron trzecich, z których korzysta użytkownik. Wariant „No” byłby możliwy tylko przy interpretacji, że aplikacja działa jak przeglądarka dla usługi użytkownika — Google nie potwierdza tego wprost. |
| Is all of the user data collected by your app encrypted in transit? | ✅ **Yes** | Tylko HTTPS: stałe adresy `https://`, `network_security_config` z `cleartextTrafficPermitted=false`, przekierowania tylko HTTPS (`test/release/android_release_config_test.dart`, `messages_api_client.dart`). |
| Do you provide a way for users to request that their data is deleted? | ⚠️ **No** (wyjaśnienie w polityce) | Twórca nie przechowuje danych. Wysłane wiadomości są w Librusie — usuwa je użytkownik/szkoła w Librusie. Dane lokalne usuwa wylogowanie/odinstalowanie. Formularz Google dotyczy usuwania danych zebranych przez dewelopera — **do potwierdzenia**, czy odpowiedź „No” nie obniży oceny; alternatywnie „Yes” z opisem (wylogowanie usuwa dane z telefonu). |
| Account creation | ✅ aplikacja **nie tworzy kont** | Logowanie do istniejącego konta Librusa; wymóg URL usuwania konta nie dotyczy. |

### Typy danych

| Kategoria → typ | Zbierane? | Udostępniane? | Przetwarzanie efemeryczne? | Wymagane/opcjonalne | Cel | Uzasadnienie |
|---|---|---|---|---|---|---|
| Messages → **Other in-app messages** | ⚠️ **Tak** | **Nie** — przekazanie na wyraźne żądanie użytkownika (wyjątek „user-initiated action” w definicji „sharing”) | Nie (treść trafia do Librusa i tam jest przechowywana) | **Opcjonalne** (wysyłanie nie jest konieczne do korzystania) | App functionality | POST `messages` / `messages/reply` z tematem i treścią (`messages_repository.dart`). |
| Personal info → User IDs | ⚠️ **Nie** (do potwierdzenia) | Nie | — | — | — | Aplikacja wysyła do Librusa ciasteczka sesji (wydane przez Librusa) i identyfikatory adresatów (konta nauczycieli — nie dane użytkownika). Identyfikator konta wiadomości (`accountId`) jest tylko **odbierany** i zapisywany lokalnie (stan powiadomień). |
| Personal info → Name, Email, Phone, Address | ✅ Nie | Nie | — | — | — | Imię ucznia/rodzica tylko odbierane i wyświetlane, nie wysyłane. |
| Health and fitness → Health info | ⚠️ **Nie** w tej wersji | Nie | — | — | — | Uzasadnienie nieobecności (może dotyczyć zdrowia) wysyła strona Librusa w WebView, którą aplikacja wyświetla bez modyfikacji; natywna wysyłka jest wyłączona. **Jeśli** `SYNERGIA_NATIVE_EXCUSE_SUBMIT` zostanie włączone w przyszłości → zadeklarować „Health info” (opcjonalne, App functionality) i „Other in-app messages”. |
| Photos/videos, Files and docs | ✅ Nie | Nie | — | — | — | Brak wyboru plików (WebView bez `onShowFileSelector`), brak uprawnień do plików. |
| Location, Contacts, Calendar, Audio, Financial, Web browsing, Search history | ✅ Nie | Nie | — | — | — | Brak uprawnień i kodu. |
| App activity, App info and performance (crash logs, diagnostics) | ✅ Nie | Nie | — | — | — | Brak analityki i raportów awarii; diagnostyka integracji niedostępna w release (`BuildConfig.diagnostics`). |
| Device or other IDs | ✅ Nie | Nie | — | — | — | Brak identyfikatorów urządzenia/reklamowych; User-Agent stały (`SynergiaLite/0.1 …`). |

### Dane w WebView

Google: dane z WebView deklaruje się, gdy aplikacja **kontroluje kod lub zachowanie** strony; nie
deklaruje się WebView do przeglądania otwartego internetu. Strony Librusa (logowanie, formularz
usprawiedliwień) są wyświetlane bez wstrzykiwania kodu i bez odczytu pól → ⚠️ **nie deklarujemy**
danych logowania ani treści formularza Librusa (do potwierdzenia; interpretacja ostrożna jest
odnotowana w polityce prywatności §4.1 i §4.5).

## 3. Sekcja „Security practices” (pokazywane w sklepie)

| Element | Odpowiedź |
|---|---|
| Data is encrypted in transit | ✅ Tak |
| You can request that data be deleted | ⚠️ zależy od odpowiedzi wyżej |
| Committed to follow the Play Families Policy | Nie dotyczy (grupa docelowa 18+) |
| Independent security review | Nie |

## 4. Powiązane deklaracje App content

| Deklaracja | Propozycja | Uzasadnienie |
|---|---|---|
| Privacy policy | URL HTTPS strony z `privacy-policy-pl.html` | wymagane zawsze |
| Ads | **No ads** | brak SDK reklamowych |
| App access | **All or some functionality is restricted** — instrukcja w [app-access.md](app-access.md) | wymaga konta Librusa |
| Target audience | **18+** | aplikacja dla rodziców/opiekunów; dzieci nie są odbiorcami (polityka §9) |
| Content rating | kwestionariusz IARC: kategoria „Utility/Productivity/Communication”; komunikacja między użytkownikami: **Tak** (wiadomości do nauczycieli), brak treści generowanych publicznie, brak zakupów | IARC może przypisać wyższą kategorię wiekową przez funkcję komunikacji — to oczekiwane |
| News app | No | |
| COVID-19, Government app, Financial features, Health apps | No | aplikacja nie jest rządowa ani zdrowotna |
| Data safety | wg tego dokumentu | |
| Advertising ID | **No** — brak uprawnienia `AD_ID` | sprawdzić scalony manifest (raport build) |
| Foreground service / exact alarm / background location permissions | nie dotyczy — uprawnienia FGS usunięte z manifestu; brak dokładnych alarmów | `AndroidManifest.xml` (`tools:node="remove"`) |

## 5. Do decyzji właściciela

1. Wariant ostrożny („Yes, collected: Other in-app messages”) vs. „No data collected” — rekomendacja:
   **ostrożny**. Rozbieżność deklaracji z rzeczywistością jest podstawą do odrzucenia/zawieszenia;
   nadmiarowa deklaracja — nie.
2. Odpowiedź na pytanie o usuwanie danych.
3. Przegląd po każdej zmianie funkcji (zwłaszcza włączenie natywnych usprawiedliwień lub
   synchronizacji w tle — ta ostatnia nie wysyła nowych typów danych, tylko częściej pobiera).
