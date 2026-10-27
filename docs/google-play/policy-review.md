# Zasady Google Play — przegląd dla Synergia Lite (closed testing)

Sprawdzone 2026-10-28 na stronach pomocy Google (linki przy punktach). Zamknięty test **nie zwalnia**
z zasad programu dla deweloperów — aplikacja przechodzi recenzję jak każda inna.

Legenda: ✅ spełnione · ⚠️ ryzyko / wymaga decyzji · ❌ bloker.

## 1. Podsumowanie

| Obszar | Stan | Co dalej |
|---|---|---|
| Target API | ✅ `targetSdk 36` | wymóg od 31.08.2026: API 36 dla nowych aplikacji i aktualizacji ([target-sdk](https://developer.android.com/google/play/requirements/target-sdk)) |
| Podszywanie się / znaki towarowe | ⚠️ nazwa zawiera „Synergia” | decyzja: nazwa w sklepie (§2) |
| Korzystanie z cudzej usługi / API | ⚠️ nieudokumentowane API Librusa | zapytanie do Librusa (§3) |
| Dostęp recenzenta | ⚠️ tylko tryb DEMO | [app-access.md](app-access.md) |
| Polityka prywatności | ⚠️ projekt gotowy, brak URL i danych kontaktowych | uzupełnić i opublikować (§5) |
| Data safety | ⚠️ projekt, kilka „DO POTWIERDZENIA” | [data-safety-answers.md](data-safety-answers.md) |
| Dane dzieci / Families | ✅ grupa docelowa 18+ | §6 |
| WebView | ✅ bez interfejsów JS | §7 |
| Uprawnienia | ✅ bez uprawnień wymagających deklaracji | §8 |
| Stabilność | ⚠️ brak testu release na urządzeniu | §9 |
| Wymagania dla nowych kont osobistych | ✅ nie blokują testu zamkniętego | §10 |

**Ocena: gotowe do przesłania na zamknięty test po decyzjach z §2, §3, §5 — z realnym ryzykiem
odrzucenia z powodu §2 lub dostępu recenzenta.** Nie jest to gotowość do produkcji.

## 2. Podszywanie się i znaki towarowe ⚠️

Zasada [Impersonation](https://support.google.com/googleplay/android-developer/answer/9888374):
„Don't imply that your app is related to or authorized by someone that it isn't”; naruszenia to m.in.
tytuły i ikony sugerujące powiązanie z inną firmą. Zasada nie przewiduje zastrzeżenia („disclaimer”)
jako sposobu uniknięcia naruszenia. Odnotowane przypadki zawieszeń aplikacji „unofficial” dotyczyły
nazw i grafik innych marek (bez oficjalnego tekstu Google o słowie „unofficial”).

Co mamy: własna ikona (bez logo i kolorystyki Librusa), opis zaczyna się od „nieoficjalna… nie jest
produktem firmy Librus”, `applicationId` bez „librus”. Ryzyko: słowo **„Synergia”** w nazwie to nazwa
produktu Librusa.

**Decyzja właściciela:**
- (a) „Synergia Lite (nieoficjalna)” — zgodne z dotychczasową nazwą, ryzyko odrzucenia/zgłoszenia
  przez właściciela znaku;
- (b) nazwa neutralna, np. „Dziennik Lite dla rodzica”, a nazwę Librusa tylko w opisie („współpracuje
  z LIBRUS Synergia”) — **rekomendowane** przed szerszą dystrybucją. Wymaga zmiany `android:label`
  i tekstów w aplikacji (proste), bez zmiany `applicationId`;
- (c) pisemna zgoda Librusa na nazwę.

## 3. Korzystanie z usługi Librusa ⚠️

Zasada [Device and Network Abuse](https://support.google.com/googleplay/android-developer/answer/9888379):
niedozwolone są „Apps that access or use a service or API in a manner that violates its terms of service”.

Regulamin LIBRUS Synergia v1.6 ([docs/analysis.md §3](../analysis.md)): §1 i §3 ust. 10 dopuszczają
aplikacje zewnętrzne korzystające z API; §4 ust. 3c zakazuje obciążania serwerów (aplikacja odświeża
tylko na żądanie, kolejka ≥ 300 ms, bez ponowień). Regulamin nie opisuje procedury dostępu do API,
a aplikacja używa API frontendu (`gateway/api/2.0`, `wiadomosci.librus.pl/api`) z sesją z WebView.

Wniosek: **nie stwierdzono naruszenia, ale nie ma potwierdzenia**. Jeśli Librus zgłosi sprzeciw do
Google, aplikacja może zostać usunięta. Rekomendacja: przed publikacją wysłać do Librusa zapytanie
o akceptację i (opcjonalnie) konto testowe — szablon w [closed-testing-guide.md](closed-testing-guide.md) §0.

Synchronizacja w tle pozostaje **wyłączona** w buildzie Play (dopuszczalność okresowego odpytywania
niepotwierdzona — [docs/notifications.md §2](../notifications.md)).

## 4. Logowanie

Google wymaga dostępu do funkcji za logowaniem ([App access](https://support.google.com/googleplay/android-developer/answer/15748846)):
dane „accessible at all times, reusable, valid regardless of location”; dla logowania przez inne konto —
„provide all account information with detailed instructions”. Nie możemy dostarczyć konta Librusa →
tryb DEMO + jawne wyjaśnienie ([app-access.md](app-access.md)). Ryzyko odrzucenia — średnie.

Logowanie odbywa się na stronie Librusa w WebView (nie „podrabiamy” formularza), hasło nie trafia do
aplikacji — zgodne z zasadami dot. danych uwierzytelniających.

## 5. Polityka prywatności ⚠️

Wymagana dla każdej aplikacji (także „no data collected”) — link w Play Console **i** dostęp w
aplikacji (jest: logowanie → „Polityka prywatności”, Ustawienia → O aplikacji). Projekt:
`assets/legal/privacy-policy-pl.md`, HTML: `dist/google-play/privacy-policy-pl.html`
(`dart run tool/privacy_policy_html.dart`). Do uzupełnienia: [privacy-policy-notes.md](privacy-policy-notes.md).

Strona musi być publiczna, pod HTTPS, nie PDF, nie edytowalny dokument; np. GitHub Pages lub własna domena.

## 6. Dane osobowe i dane dzieci ✅/⚠️

- Odbiorcy: dorośli (rodzice). Target audience: **18+** → zasady Families nie dotyczą.
- Aplikacja wyświetla dane ucznia (oceny, nieobecności) — dane wrażliwe osób trzecich (dzieci),
  przetwarzane tylko lokalnie; bez analityki. Opis i polityka mówią to wprost.
- Powiadomienia (gdy zostaną włączone) bez nadawcy/tematu.

## 7. WebView ✅

Zasada Device and Network Abuse zabrania WebView z dodanym interfejsem JavaScript ładującym niezaufane
treści. U nas: brak `addJavaScriptChannel`, brak wstrzykiwania skryptów, ramka główna tylko
`https://*.librus.pl` (inne strony zamykane), zdalne debugowanie tylko w debug. JavaScript strony
Librusa działa w WebView — to dozwolone („code that runs in a virtual machine or an interpreter”).

## 8. Uprawnienia ✅

INTERNET, ACCESS_NETWORK_STATE, POST_NOTIFICATIONS, WAKE_LOCK, RECEIVE_BOOT_COMPLETED, VIBRATE,
`DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (AndroidX, poziom podpisu). FOREGROUND_SERVICE* usunięte.
Brak uprawnień wymagających formularza deklaracji (SMS/Call Log, lokalizacja w tle, All files access,
`REQUEST_INSTALL_PACKAGES`, dokładne alarmy, usługi pierwszoplanowe). Pełna lista z buildu — raport
w manifeście wydania (`dist/google-play/*.release.json`).

## 9. Stabilność i działanie ⚠️

- Testy automatyczne i analiza: zielone (zob. raport).
- **Nie** sprawdzono buildu release na urządzeniu (podpis wymaga hasła właściciela). Przed wysłaniem
  do recenzji: zainstalować APK release albo pobrać z Play (wewnętrzny test / „App bundle explorer”
  → pobranie APK) i przejść [docs/beta/release-checklist.md](../beta/release-checklist.md).
- Zmiana strony logowania Librusa może zepsuć logowanie — tryb DEMO pozostaje dostępny dla recenzji.

## 10. Kanał Closed testing i nowe konta

Dla **nowych kont osobistych** Google wymaga przed dostępem do **produkcji** testu zamkniętego z co
najmniej **12 testerami nieprzerwanie przez 14 dni** ([pomoc](https://support.google.com/googleplay/android-developer/answer/14151465)).
Do uruchomienia samego testu zamkniętego wystarczy kompletna konfiguracja aplikacji. Plan 20–50
rodziców spełnia ten próg, jeśli właściciel zechce kiedyś przejść do produkcji.

## 11. Co wymaga zmian / decyzji (lista)

1. Nazwa w sklepie (§2).
2. Zapytanie do Librusa (§3) — zalecane przed wysłaniem do recenzji.
3. Dane kontaktowe i URL polityki prywatności (§5).
4. Odpowiedzi Data safety oznaczone „DO POTWIERDZENIA”.
5. Test release na urządzeniu (§9).
