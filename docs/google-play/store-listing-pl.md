# Google Play — wpis w sklepie (pl-PL)

Teksty do wklejenia w Play Console → **Rozwijanie → Obecność w sklepie → Główna strona aplikacji**.
Limity znaków sprawdza `test/release/store_listing_test.dart`. Grafiki i zrzuty: sekcja „Grafiki” niżej.

## Nazwa aplikacji (maks. 30)

<!-- name -->
Synergia Lite (nieoficjalna)
<!-- /name -->

Wariant bezpieczniejszy pod kątem znaków towarowych (do decyzji właściciela, zob.
[policy-review.md](policy-review.md) §2): „Dziennik Lite dla rodzica” (bez nazwy produktu Librusa).
Zmiana nazwy w sklepie nie wymaga zmiany `applicationId`.

## Krótki opis (maks. 80)

<!-- short -->
Nieoficjalny klient dla rodziców: oceny, plan lekcji, wiadomości, nieobecności
<!-- /short -->

## Pełny opis (maks. 4000)

<!-- full -->
Synergia Lite to nieoficjalna, niekomercyjna aplikacja dla rodziców i opiekunów, którzy korzystają z dziennika elektronicznego LIBRUS Synergia. Nie jest produktem firmy Librus i nie jest przez nią autoryzowana ani wspierana.

Do korzystania potrzebne jest konto rodzica w LIBRUS Synergia założone przez szkołę. Logujesz się na stronie Librusa wyświetlonej w aplikacji — aplikacja nie zna i nie zapisuje Twojego hasła.

CO ZNAJDZIESZ W APLIKACJI
• Oceny — lista ocen z przedmiotów z kategorią, wagą i datą oraz orientacyjną średnią.
• Plan lekcji — tydzień po tygodniu, z zastępstwami i odwołanymi lekcjami.
• Wiadomości — odebrane, wysłane i robocze; czytanie, odpowiadanie i pisanie nowych wiadomości do nauczycieli i sekretariatu.
• e-Usprawiedliwienia — historia zgłoszeń ze statusem; nowe usprawiedliwienie wysyłasz w oficjalnym formularzu Librusa otwieranym w aplikacji.
• Tryb DEMO — możesz obejrzeć aplikację na fikcyjnych danych bez logowania.

PRYWATNOŚĆ
• Aplikacja łączy się wyłącznie z serwerami Librusa, zawsze przez HTTPS.
• Twórca aplikacji nie ma serwera i nie otrzymuje Twoich danych.
• Brak reklam, analityki i narzędzi śledzących.
• Sesja i wiadomości robocze są zapisane w telefonie w postaci zaszyfrowanej; wylogowanie usuwa je z telefonu.

WERSJA TESTOWA
To wczesna wersja udostępniona w zamkniętym teście dla ograniczonej grupy rodziców. Mogą zdarzać się błędy, a zmiany po stronie Librusa mogą czasowo utrudnić logowanie. Powiadomienia o nowych wiadomościach w tle nie są jeszcze dostępne.

Zgłoszenia błędów i pytania: [UZUPEŁNIJ: adres e-mail]. W zgłoszeniach nie podawaj ocen, treści wiadomości ani danych dziecka.

„LIBRUS” i „Synergia” to oznaczenia należące do ich właściciela; zostały użyte wyłącznie w celu wskazania serwisu, z którym aplikacja współpracuje.
<!-- /full -->

## Kategoria i dane kontaktowe

| Pole | Propozycja |
|---|---|
| Typ aplikacji | Aplikacja |
| Kategoria | Edukacja |
| Tagi | Edukacja; Narzędzia do nauki (wybór z listy Play) |
| E-mail kontaktowy (publiczny) | **[UZUPEŁNIJ]** — wymagany |
| Strona WWW | opcjonalnie — np. strona z polityką prywatności |
| Telefon | nie podawać (opcjonalne) |
| Polityka prywatności | URL HTTPS strony wygenerowanej z `assets/legal/privacy-policy-pl.md` — **[UZUPEŁNIJ po publikacji]** |

## Pomoc techniczna (tekst dla testerów / strony WWW)

Pomoc: napisz na [UZUPEŁNIJ: e-mail]. Podaj wersję aplikacji (Ustawienia → O aplikacji), model telefonu,
wersję Androida i opis kroków. Nie wysyłaj zrzutów ekranu z ocenami, wiadomościami ani imionami —
jeśli zrzut jest potrzebny, zrób go w trybie DEMO albo zamaż dane.

## Informacja o nieoficjalnym charakterze (do opisu i strony WWW)

Synergia Lite jest niezależnym projektem. Nie jest produktem firmy Librus Sp. z o.o., nie jest przez nią
autoryzowana, sponsorowana ani wspierana. Aplikacja korzysta z tych samych usług Librusa, z których
korzysta strona internetowa Synergii, w ramach konta rodzica.

## Notatki do wydania (Closed testing, pl-PL, maks. 500)

<!-- release-notes -->
<pl-PL>
Pierwsza wersja testowa w Google Play (1.0.0-beta.2):
• oceny, plan lekcji, wiadomości i historia e-Usprawiedliwień,
• tryb DEMO na fikcyjnych danych,
• polityka prywatności w Ustawieniach,
• nowa ikona.
Uwaga: jeśli masz wersję zainstalowaną z pliku APK, odinstaluj ją przed instalacją z Google Play.
</pl-PL>
<!-- /release-notes -->

## Informacja dla testerów (do e-maila z zaproszeniem)

Dziękuję za udział w teście Synergia Lite. To nieoficjalna aplikacja — nie jest produktem Librusa.
1. Otwórz link zapisu do testu (wyślę go osobno) i zaloguj się kontem Google, którego adres mi podałeś/podałaś.
2. Kliknij „Zostań testerem”, potem „Pobierz z Google Play”.
3. Zaloguj się w aplikacji kontem rodzica Librus Synergia (na stronie Librusa).
4. Błędy zgłaszaj e-mailem — bez ocen, treści wiadomości i danych dziecka. Szczegóły:
   [docs/beta/google-play-beta-dla-rodzicow.md](../beta/google-play-beta-dla-rodzicow.md).

## Grafiki

Generowane przez `flutter test tool/store_assets/generate_store_assets_test.dart`
(wynik w `dist/google-play/store-listing/`). Zrzuty to prawdziwe ekrany aplikacji w trybie DEMO,
w wariancie release (bez narzędzi programisty), na fikcyjnych danych.

| Plik | Wymóg Google Play | Stan |
|---|---|---|
| `graphics/icon-512.png` | 512 × 512, PNG 32-bit, ≤ 1 MB | wygenerowany |
| `graphics/feature-graphic-1024x500.png` | 1024 × 500, JPG/PNG 24-bit bez przezroczystości | wygenerowany |
| `screenshots/01-oceny.png` … `06-ustawienia.png` | telefon: 2–8 zrzutów, 320–3840 px, proporcje ≤ 2:1 | 6 × 1080 × 2160 |

Ikona i grafika nie używają logo, kolorystyki ani elementów identyfikacji Librusa (własny znak:
otwarta książka z odznaczeniem). Zrzuty pokazują pasek „TRYB DEMO” — to celowe (dane fikcyjne).

Znane ograniczenie wizualne: etykieta „Usprawiedliwienia” w dolnym pasku łamie się na telefonach
o szerokości ok. 411 dp (tak samo w aplikacji) — do poprawy w kolejnej wersji.
