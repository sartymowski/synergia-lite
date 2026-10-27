# Dostęp dla recenzentów Google (App access)

## 1. Analiza opcji

| Opcja | Ocena | Status |
|---|---|---|
| **A. Konto demonstracyjne od Librusa lub szkoły** | Jedyna opcja, która pozwala Google sprawdzić **prawdziwą integrację** (logowanie, dane z Synergii). Google wymaga danych logowania „dostępnych zawsze, wielokrotnego użytku, ważnych niezależnie od lokalizacji”. Konto Synergii rodzica zakłada szkoła — nie da się go wygenerować samodzielnie. Publicznego konta demonstracyjnego Synergii nie znaleziono (do potwierdzenia u Librusa). | ⚠️ **Nierozwiązane** — wymaga zapytania do Librusa (librus@librus.pl) albo szkoły o konto testowe bez danych prawdziwego ucznia. |
| **B. Lokalny tryb DEMO** | Zaimplementowany (`lib/features/demo/`). Pokazuje wszystkie ekrany i funkcje na fikcyjnych danych, bez sieci, wyraźnie oznaczony. Google nie opisuje trybu demo jako sposobu dostępu; dopuszcza „instructions” i „other access resources”. Recenzent zobaczy całe UI, ale **nie** prawdziwe logowanie ani odpowiedzi serwera Librusa. | ✅ Gotowy (testy: `test/features/demo/`). |
| **C. Inne** | Konto prywatnego rodzica — **niedopuszczalne** (dane dziecka, regulamin Librusa, Google wymaga trwałego dostępu). Nagranie wideo przepływu — można dołączyć jako materiał pomocniczy (link w polu instrukcji), ale nie zastępuje dostępu. | — |

**Wniosek:** wysyłamy instrukcję opartą na trybie DEMO i jawnie piszemy, że prawdziwe logowanie
wymaga konta szkolnego, którego nie możemy udostępnić. To zgodne z faktami, ale **ryzyko odrzucenia
jest realne** („recenzent nie mógł zalogować się”). Dlatego dostęp recenzenta jest oznaczony jako
**bloker o statusie „ryzyko”**: do zamkniętego testu można wysłać, a w razie odrzucenia —
opcja A albo nagranie wideo jako uzupełnienie. Nie obchodzimy wymagań Google.

## 2. Tekst do Play Console → App content → App access

Wybierz: **„All or some functionality in my app is restricted”** → **Add instructions**.

- **Name:** `Demo mode (no account required)`
- **Username / Password:** zostaw puste (pole opcjonalne przy instrukcjach) — **nie** podawaj
  danych prawdziwego konta.
- **Any other information required to access your app:**

<!-- app-access-en -->
Synergia Lite is an unofficial client for parents using LIBRUS Synergia, a Polish school e-gradebook operated by Librus Sp. z o.o. It is not affiliated with Librus. Real sign-in requires a parent account issued by a school; we cannot share such an account because it would expose a real child's school records.

To review all app features without an account, use the built-in DEMO mode:
1. Launch the app. The Librus sign-in page (WebView) opens.
2. Tap the button "Tryb DEMO (fikcyjne dane)" ("DEMO mode (fictional data)") below the info line at the top of the screen.
3. The app opens with fictional data. An orange bar "TRYB DEMO" is shown on every screen.
4. Bottom tabs: "Oceny" (grades), "Plan lekcji" (timetable), "Wiadomości" (messages: inbox, sent, drafts, compose), "Usprawiedliwienia" (absence excuses history).
5. Gear icon = Settings (privacy policy, licenses, app info). Logout icon = exit DEMO mode.

DEMO mode uses only fictional data bundled in the app and makes no network requests. Sending messages or excuses is disabled in DEMO mode. Background notifications are not enabled in this version.

In normal mode the user signs in on the official Librus web page shown in a WebView; the app never reads or stores the password. All network traffic goes only to *.librus.pl over HTTPS.
<!-- /app-access-en -->

## 3. Co jeszcze przygotować (opcjonalnie, zwiększa szanse)

- Krótkie nagranie ekranu (1–2 min) prawdziwego logowania i nawigacji **na koncie bez danych
  prawdziwego dziecka** albo z zamazanymi danymi — tylko jeśli takie konto będzie dostępne.
- Odpowiedź Librusa na zapytanie o konto testowe/zgodę (zob. [policy-review.md](policy-review.md) §3).
