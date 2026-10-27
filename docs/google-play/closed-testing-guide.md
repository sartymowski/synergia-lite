# Google Play — uruchomienie testu zamkniętego (instrukcja dla właściciela)

Dla: prowadzącego projekt, z aktywnym kontem Play Console. Stan na 2026-10-28; nazwy pozycji menu
Play Console mogą się nieco różnić (interfejs PL/EN). **Nic tu nie publikuje się samo** — każdy krok
wykonujesz Ty.

Materiały:

| Co | Gdzie |
|---|---|
| AAB + manifest wydania + SHA-256 | `dist/google-play/` (po kroku 0.3) |
| Teksty sklepu, release notes | [store-listing-pl.md](store-listing-pl.md) |
| Grafiki i zrzuty | `dist/google-play/store-listing/graphics/`, `…/screenshots/` |
| Polityka prywatności (HTML) | `dist/google-play/privacy-policy-pl.html` |
| Data safety | [data-safety-answers.md](data-safety-answers.md) |
| App access (EN) | [app-access.md](app-access.md) |
| Zasady i ryzyka | [policy-review.md](policy-review.md) |
| Poradnik dla rodziców | [../beta/google-play-beta-dla-rodzicow.md](../beta/google-play-beta-dla-rodzicow.md) |

## 0. Przed Play Console (lokalnie)

### 0.1. Decyzje

1. Nazwa w sklepie ([policy-review.md §2](policy-review.md)).
2. Zapytanie do Librusa (zalecane) — przykładowa treść:
   > Dzień dobry, przygotowuję nieodpłatną, nieoficjalną aplikację na Androida dla rodziców
   > (klient LIBRUS Synergia: oceny, plan, wiadomości, e-Usprawiedliwienia), która loguje się przez
   > stronę Librusa i korzysta z tych samych usług co strona Synergii, wyłącznie na żądanie
   > użytkownika. Planuję zamknięty test w Google Play dla ok. 20–50 rodziców. Czy taki sposób
   > korzystania z serwisu jest akceptowany (Regulamin §3 ust. 10)? Czy możliwe jest konto testowe
   > bez danych prawdziwego ucznia na potrzeby recenzji Google? [podpis, kontakt]
3. Dane kontaktowe (e-mail) i miejsce publikacji polityki prywatności.

### 0.2. Polityka prywatności

1. Uzupełnij pola `[UZUPEŁNIJ: …]` w `assets/legal/privacy-policy-pl.md` (lista:
   [privacy-policy-notes.md](privacy-policy-notes.md)), commit.
2. `dart run tool/privacy_policy_html.dart` → `dist/google-play/privacy-policy-pl.html`.
3. Opublikuj plik pod stałym adresem HTTPS (np. GitHub Pages: repozytorium z jednym plikiem
   `index.html` → Settings → Pages). Sprawdź w przeglądarce telefonu.
4. Wstaw e-mail w `docs/google-play/store-listing-pl.md` (opis i pomoc).

### 0.3. Build AAB (w **swoim** terminalu PowerShell — skrypt zapyta o hasło klucza)

```powershell
cd "D:\Synergia Lite"
git status                                   # musi być czysto
.\tool\build_release.ps1 -Format appbundle
```

Skrypt: testy i analiza → `flutter build appbundle --release` (bez flag eksperymentalnych) →
`jarsigner` (jeden sygnatariusz, certyfikat = Twój klucz z `%USERPROFILE%\.synergia-lite\`, nie debug)
→ wersja i uprawnienia ze scalonego manifestu → `dist\google-play\synergia-lite-1.0.0-beta.2-3.aab`,
`.aab.sha256`, `.release.json`. Istniejący plik nie zostanie nadpisany.

Grafiki (jeśli zmieniasz nazwę lub chcesz odświeżyć zrzuty):
`flutter test tool/store_assets/generate_store_assets_test.dart`.

## 1. Utworzenie aplikacji

Play Console → **Utwórz aplikację**: nazwa (z 0.1), język domyślny **polski (pl-PL)**, typ
**Aplikacja**, **Bezpłatna**; zaznacz oświadczenia (zasady programu, przepisy eksportowe USA).
Uwaga: „Bezpłatna” jest nieodwracalne — tak ma być.

## 2. Główna strona sklepu (Store listing)

**Rozwijanie → Obecność w sklepie → Główna strona aplikacji**: nazwa, krótki i pełny opis z
[store-listing-pl.md](store-listing-pl.md). **Ustawienia sklepu**: kategoria Edukacja, e-mail kontaktowy.

## 3. Grafiki

Ta sama strona: ikona `icon-512.png`, grafika `feature-graphic-1024x500.png`, zrzuty telefonu
`01…06` (kolejność dowolna; pierwsze 2–3 są najważniejsze). Tablety — pomiń (opcjonalne).

## 4. Polityka prywatności

**Zasady → Zawartość aplikacji → Polityka prywatności**: URL z 0.2.

## 5. App content i Data safety

**Zawartość aplikacji** — kolejno:
- **Reklamy:** Nie.
- **Dostęp do aplikacji:** krok 6.
- **Ocena treści:** kwestionariusz IARC (kategoria: Narzędzia/Komunikacja; czy użytkownicy mogą się
  komunikować — **Tak**; brak przemocy, hazardu, zakupów).
- **Grupa docelowa:** **18+** (tylko). Na pytanie o atrakcyjność dla dzieci — **Nie**.
- **Bezpieczeństwo danych:** wg [data-safety-answers.md](data-safety-answers.md) — najpierw rozstrzygnij
  punkty „DO POTWIERDZENIA”.
- **Aplikacje rządowe / finansowe / zdrowotne / informacyjne:** Nie.
- **Identyfikator wyświetlania reklam:** aplikacja go nie używa (brak uprawnienia `AD_ID`).

## 6. App access

Wklej tekst z [app-access.md §2](app-access.md) (angielski). Nie podawaj danych prawdziwego konta.

## 7. Podpisywanie aplikacji przez Google Play

**Testowanie i publikowanie → Konfiguracja → Integralność aplikacji → Podpisywanie aplikacji**
(pojawia się przy pierwszym przesłaniu AAB):

- Wybierz **„Użyj klucza wygenerowanego przez Google”** (domyślne, zalecane).
- Twój klucz `synergia-lite-release` (`%USERPROFILE%\.synergia-lite\synergia-lite-release.p12`) staje się
  **kluczem przesyłania (upload key)** — podpisujesz nim każdy AAB.
- **Klucz podpisywania aplikacji (app signing key)** generuje i przechowuje Google; nim są podpisane
  APK instalowane z Play. Jego odcisk SHA-256 zobaczysz na tej stronie — zapisz go w menedżerze haseł
  i w [docs/release.md](../release.md).
- Konsekwencja: APK budowane lokalnie (`build_release.ps1` bez `-Format`) są podpisane kluczem
  przesyłania, **nie** kluczem Google — **nie zaktualizują** instalacji z Play i odwrotnie. Wybierz
  jeden kanał dla testerów (zalecane: Play). Ręczne APK nie były dotąd rozsyłane (brak `dist\*.apk`),
  więc nikt nie traci danych.
- Utrata klucza przesyłania nie jest katastrofą (Google może go zresetować), ale kopie zapasowe z
  [release.md §3](../release.md) nadal obowiązują.

## 8. Kanał testu zamkniętego

**Testowanie i publikowanie → Testowanie → Test zamknięty** → domyślna ścieżka „Closed testing - Alpha”
(albo **Utwórz ścieżkę**) → **Zarządzaj ścieżką**. Kraje/regiony: **Polska**.

## 9. Testerzy (20–50)

Zakładka **Testerzy**:
- **Grupy Google** (zalecane): utwórz grupę, np. `synergia-lite-beta@googlegroups.com`, ustawienia
  „kto może dołączyć: tylko zaproszeni”, dodaj adresy Gmail rodziców. Łatwo dodawać/usuwać bez Play Console.
- albo **listy e-mail** w Play Console (maks. 2000 adresów na listę).
- Adres **opinii** (feedback URL/e-mail) — Twój e-mail z 0.1.

Testerzy muszą używać konta Google zapisanego na liście (tego zalogowanego w Sklepie Play na telefonie).

## 10. Przesłanie AAB

**Utwórz nową wersję** → prześlij `dist/google-play/synergia-lite-1.0.0-beta.2-3.aab`. Nazwa wersji:
`1.0.0-beta.2 (3)`. Porównaj SHA-256 pliku z `…aab.sha256`, jeśli przesyłasz z innego komputera.

## 11. Informacje o wersji

Wklej blok `<pl-PL>…</pl-PL>` z [store-listing-pl.md](store-listing-pl.md) (maks. 500 znaków).

## 12. Błędy i ostrzeżenia

**Sprawdź wersję** — Play pokaże błędy (blokujące) i ostrzeżenia. Typowe ostrzeżenia, które można
zaakceptować: brak pliku deobfuskacji (R8 mapping jest w AAB w `BUNDLE-METADATA` — zwykle OK), brak
symboli natywnych (Flutter dołącza `.sym`). **Napraw** wszystko, co dotyczy targetSdk, uprawnień,
polityki prywatności lub deklaracji. Sprawdź też **Pre-launch report** (automatyczne testy na
urządzeniach Google; logowanie się nie uda — to oczekiwane, tryb DEMO powinien działać).

## 13. Wysłanie do weryfikacji

**Publikowanie → Przegląd publikacji → Wyślij zmiany do sprawdzenia**. Pierwsza recenzja: zwykle od
kilku godzin do kilku dni (dla nowych kont bywa dłużej). Odpowiedź przychodzi e-mailem i w Skrzynce
odbiorczej Play Console. Odrzucenie → przeczytaj powód, popraw, prześlij ponownie (nie zakładaj
nowej aplikacji).

## 14. Link dla testerów

Po zatwierdzeniu: **Test zamknięty → Testerzy → Jak testerzy dołączają do testu** → **Kopiuj link**
(`https://play.google.com/apps/testing/pl.synergialite.synergia_lite`). Wyślij go rodzicom razem z
[poradnikiem](../beta/google-play-beta-dla-rodzicow.md). Link działa tylko dla kont z listy.

## 15. Aktualizacja wersji beta

1. Podnieś `version` w `pubspec.yaml` (np. `1.0.0-beta.3+4` — `versionCode` zawsze wyżej), commit.
2. `.\tool\build_release.ps1 -Format appbundle`.
3. Test zamknięty → **Utwórz nową wersję** → prześlij AAB → release notes → sprawdź → wyślij do
   sprawdzenia. Testerzy dostaną aktualizację automatycznie (z zachowaniem danych i sesji).
4. Wycofanie: Play nie pozwala cofnąć `versionCode` — wydaj poprawkę z wyższym numerem
   ([release.md §6](../release.md)). Można też **wstrzymać** wdrażanie wersji na ścieżce.

## Produkcja (na przyszłość)

Nowe konta osobiste: dostęp do produkcji dopiero po teście zamkniętym z ≥ 12 testerami nieprzerwanie
przez 14 dni ([pomoc Google](https://support.google.com/googleplay/android-developer/answer/14151465)).
Przed produkcją: rozstrzygnięte kwestie z [policy-review.md](policy-review.md) §2–§3.
