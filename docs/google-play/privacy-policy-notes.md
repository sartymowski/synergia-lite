# Polityka prywatności — do uzupełnienia i do oceny prawnej

Źródło: `assets/legal/privacy-policy-pl.md` (aplikacja) → `dart run tool/privacy_policy_html.dart`
→ `dist/google-play/privacy-policy-pl.html` (strona HTTPS). Projekt opisuje przepływ danych
zweryfikowany w kodzie (zob. [data-safety-answers.md](data-safety-answers.md) §1). **Nie jest opinią
prawną** i nie deklaruje zgodności z RODO.

## 1. Pola do uzupełnienia przez właściciela

| Miejsce | Pole |
|---|---|
| nagłówek | data publikacji („Obowiązuje od”) |
| §1 | imię i nazwisko lub nazwa udostępniającego; e-mail ds. prywatności |
| §8 | e-mail kontaktowy |
| §11 | imię i nazwisko/nazwa, e-mail, opcjonalnie adres korespondencyjny |

Skrypt HTML wypisuje liczbę pozostałych pól `[UZUPEŁNIJ: …]` (obecnie 7). Nie publikuj strony,
dopóki liczba nie wynosi 0.

## 2. Aspekty do potwierdzenia (prawnie)

1. **Rola w RODO.** Twórca nie otrzymuje danych (brak serwera, analityki). Prawdopodobnie nie jest
   administratorem danych przetwarzanych na telefonie użytkownika — ale udostępnia narzędzie, które je
   przetwarza. Do potwierdzenia: czy wymagane są dodatkowe informacje (art. 13 RODO) lub czy wystarczy
   obecny opis. Polityka celowo nie wskazuje podstawy prawnej przetwarzania.
2. **Dane dziecka.** Aplikacja wyświetla dane ucznia (oceny, nieobecności, uzasadnienia — mogą
   dotyczyć zdrowia, art. 9 RODO). Przetwarzanie odbywa się na urządzeniu rodzica, w ramach jego
   dostępu do dziennika. Do oceny: wymogi informacyjne.
3. **Wiadomości wysyłane przez aplikację** (Data safety: „Other in-app messages”) — trafiają do Librusa;
   twórca ich nie widzi. Opis w §4.4 — do potwierdzenia, czy wystarczający.
4. **Regulamin Synergii i umowa szkoła–Librus** — korzystanie przez aplikację zewnętrzną
   ([policy-review.md §3](policy-review.md)).
5. **Znaki towarowe** — zdanie o oznaczeniach w §1 (zob. [policy-review.md §2](policy-review.md)).
6. **Kontakt w sprawie naruszeń** — czy i jak zgłaszać incydenty (np. utrata telefonu testera: zalecenie
   wylogowania zdalnego w Librusie przez zmianę hasła).

## 3. Utrzymanie

- Każda zmiana przepływu danych (np. włączenie synchronizacji w tle lub natywnych usprawiedliwień)
  → aktualizacja §4, daty i Data safety **przed** wydaniem.
- Treść w aplikacji i na stronie pochodzi z jednego pliku — po zmianie wygeneruj HTML ponownie.
