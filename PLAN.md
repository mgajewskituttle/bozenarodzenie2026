# Plan implementacji: „Święta 2026” – lista obecności rodziny

> Ten dokument jest instrukcją dla modelu implementującego (Sonnet). Implementuj **dokładnie** według planu, bez dodawania frameworków ani kroków budowania.

## 1. Cel

Prosta strona internetowa dla rodziny, na której:

1. Widać informacje o świętach:
   - **Wigilia – czwartek 24.12.2026** – Koleczkowo, u Mateusza i Martyny
   - **Pierwszy dzień świąt – piątek 25.12.2026** – ul. Gradowa, Wiczlino (Gdynia)
2. Każdy może wpisać na listę siebie albo całą rodzinę (np. „Mateusz i Martyna”) i wybrać: tylko Wigilia / tylko 25.12 / oba dni.
3. Każdy może wpisać, co przynosi (osobno na każdy dzień, na który przychodzi).
4. Każdy widzi aktualną listę obecności i to, kto co przynosi.

Wymagania niefunkcjonalne: **najprostsza możliwa implementacja**, wygodna na telefonie i na komputerze, po polsku, bez logowania.

## 2. Architektura (najprostsza)

- **Frontend:** jeden plik `index.html` (HTML + CSS + vanilla JS w środku). Bez Reacta, bez npm, bez bundlera.
- **Baza danych:** [Supabase](https://supabase.com) (darmowy plan) – jedna tabela, dostęp przez bibliotekę `@supabase/supabase-js` ładowaną z CDN.
- **Hosting:** GitHub Pages (darmowy, z własną domeną i automatycznym HTTPS) pod adresem **https://bozenarodzenie2026.koleczkowo.com**. Alternatywa równie darmowa: Netlify z tą samą domeną. Własny komputer + Cloudflare Tunnel nie jest potrzebny.
- **Bez logowania:** link do strony jest „tajny”, wysyłany rodzinie na WhatsAppie/Messengerze. Każdy może dodawać, edytować i usuwać wpisy (rodzina – zaufanie).

Struktura repo:

```
/index.html        – cała aplikacja
/config.js         – URL i anon key Supabase + dane wydarzeń (łatwe do edycji)
/supabase.sql      – skrypt tworzący tabelę i polityki RLS
/README.md         – jak założyć Supabase, uruchomić lokalnie i wdrożyć
/CNAME             – jedna linia: bozenarodzenie2026.koleczkowo.com (dla GitHub Pages)
```

## 3. Baza danych – `supabase.sql`

```sql
create table public.attendees (
  id             uuid primary key default gen_random_uuid(),
  name           text not null check (char_length(name) between 1 and 80),
  people_count   int  not null default 1 check (people_count between 1 and 20),
  wigilia        boolean not null default false,
  swieta         boolean not null default false,
  brings_wigilia text check (char_length(brings_wigilia) <= 300),
  brings_swieta  text check (char_length(brings_swieta) <= 300),
  note           text check (char_length(note) <= 300),
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now(),
  constraint at_least_one_day check (wigilia or swieta)
);

alter table public.attendees enable row level security;

-- Rodzina bez logowania: rola anon może wszystko na tej jednej tabeli.
create policy "anon select" on public.attendees for select to anon using (true);
create policy "anon insert" on public.attendees for insert to anon with check (true);
create policy "anon update" on public.attendees for update to anon using (true) with check (true);
create policy "anon delete" on public.attendees for delete to anon using (true);
```

Uwaga: wybór „tylko jeden dzień / oba dni” jest zapisany jako dwa booleany (`wigilia`, `swieta`) – prościej filtrować i liczyć niż enum.

## 4. `config.js`

```js
window.APP_CONFIG = {
  supabaseUrl: "https://TODO.supabase.co",
  supabaseAnonKey: "TODO",
  events: {
    wigilia: {
      title: "Wigilia",
      date: "czwartek, 24 grudnia 2026",
      time: "16:00",
      place: "Koleczkowo – u Mateusza i Martyny",
      address: "ul. Przemysłowa 6, Koleczkowo",
      mapsUrl: "https://maps.google.com/?q=Przemys%C5%82owa+6,+Koleczkowo"
    },
    swieta: {
      title: "Pierwszy dzień świąt",
      date: "piątek, 25 grudnia 2026",
      time: "15:00",
      place: "Gradowa, Wiczlino",
      address: "TODO ul. Gradowa ..., Gdynia",
      mapsUrl: "https://maps.google.com/?q=Gradowa+Gdynia+Wiczlino"
    }
  }
};
```

Pozostałe wartości `TODO` (klucze Supabase, numer domu na Gradowej) zostawić – właściciel uzupełni. Strona ma się renderować poprawnie także z nimi (po prostu pokaże tekst).

## 5. Układ strony (`index.html`)

Jedna kolumna, mobile-first, `max-width: 720px`, wyśrodkowana na komputerze. Na szerokości ≥ 720px karty wydarzeń mogą stać obok siebie (CSS grid 2 kolumny).

Sekcje od góry:

1. **Nagłówek** – „Święta 2026 🎄” + krótki podtytuł („Wpisz się, żebyśmy wiedzieli, ile nakryć szykować”).
2. **Dwie karty wydarzeń** – tytuł, data, godzina, miejsce, adres, przycisk „Pokaż na mapie” (link `mapsUrl`, `target="_blank"`). Pod każdą kartą licznik: „Będzie: X osób”.
3. **Formularz „Wpisz się”**:
   - `Kto przychodzi?` – input tekstowy, placeholder „np. Mateusz i Martyna” (wymagany)
   - `Ile osób?` – input number, min 1, domyślnie 1
   - `Kiedy będziecie?` – 3 duże przyciski-radio (łatwe do kliknięcia palcem): „Tylko Wigilia”, „Tylko 25.12”, „Oba dni”
   - `Co przynosisz na Wigilię?` – textarea, widoczna tylko gdy wybrano Wigilię lub oba dni
   - `Co przynosisz na 25.12?` – textarea, widoczna tylko gdy wybrano 25.12 lub oba dni
   - `Uwagi` – opcjonalne (np. „będziemy ok. 18:30”, alergie)
   - Przycisk „Zapisz” (pełna szerokość na telefonie)
4. **Lista obecności** – dwie sekcje (Wigilia / 25.12), w każdej lista wpisów obecnych tego dnia:
   - nazwa + „(N os.)”
   - „Przynosi: …” (pole dla danego dnia; jeśli puste – „—”)
   - uwagi (mniejszą czcionką), jeśli są
   - małe przyciski „Edytuj” i „Usuń”
   - na górze sekcji suma osób
5. **Podsumowanie „Co kto przynosi”** – osobna, zwarta lista dla każdego dnia: `• Sałatka jarzynowa – Ania i Tomek`. Pomaga uniknąć dubli. (Można to połączyć z pkt 4, jeśli wyjdzie czytelniej – wtedy wystarczy lista z pkt 4.)
6. **Stopka** – „Masz pytania? Zadzwoń do Mateusza” (bez numeru, chyba że właściciel doda).

## 6. Logika JS

- Na starcie: `supabase.createClient(url, anonKey)`, potem `loadAll()` → `select * from attendees order by created_at`.
- `render(rows)` – buduje listy i liczniki od nowa (proste `innerHTML` z **escapowaniem** tekstu użytkownika – funkcja `escapeHtml`; nigdy nie wstawiać surowego tekstu).
- **Dodawanie:** walidacja (nazwa niepusta, wybrany dzień), `insert`, potem `loadAll()`, reset formularza, komunikat „Zapisano! 🎉”.
- **Edycja:** „Edytuj” wypełnia formularz danymi wpisu, przycisk zmienia się na „Zapisz zmiany” + pojawia się „Anuluj”; zapis robi `update ... eq('id', id)` z `updated_at = new Date().toISOString()`. Po kliknięciu „Edytuj” przewinąć do formularza (`scrollIntoView`).
- **Usuwanie:** `confirm("Usunąć wpis „X”?")`, potem `delete ... eq('id', id)`.
- Przy zmianie dnia na „tylko jeden” – wyczyścić pole „co przynosisz” dla dnia, którego nie ma (żeby nie zostały śmieci).
- **Odświeżanie listy:** najprościej – `setInterval(loadAll, 30000)` + odświeżenie po każdej własnej zmianie. (Realtime Supabase niepotrzebny.)
- **„Moje wpisy”:** po dodaniu zapisać `id` w `localStorage` (w `try/catch`) i oznaczać takie wpisy etykietą „Twój wpis”. To tylko wygoda – edytować/usuwać może każdy.
- **Błędy sieci:** czytelny komunikat po polsku („Nie udało się zapisać, spróbuj ponownie”), przycisk zablokowany podczas zapisu.
- Stan ładowania: „Ładuję listę…” zanim dane przyjdą.

## 7. Wygląd

- Kolory świąteczne, ale stonowane: ciemna zieleń (`#1f4d3a`), czerwień (`#b3261e`), kremowe tło (`#fbf7f0`), złoty akcent (`#c9a227`). Kolory jako zmienne CSS w `:root`.
- Font systemowy (`system-ui`) albo jeden z Google Fonts (np. nagłówki „Playfair Display”) – opcjonalnie.
- Bazowy rozmiar czcionki 17–18px, elementy klikalne min. 44px wysokości (starsi członkowie rodziny, telefony).
- `<meta name="viewport" content="width=device-width, initial-scale=1">`, marginesy boczne 16px, brak poziomego scrolla.
- Karty z zaokrągleniem i delikatnym cieniem. Bez animacji poza ewentualnie subtelnym hoverem.
- Inputy z `font-size: 16px` lub więcej (iOS nie zoomuje).

## 8. README.md – instrukcja dla właściciela

1. Załóż projekt na supabase.com → SQL Editor → wklej `supabase.sql` → Run.
2. Settings → API → skopiuj `Project URL` i `anon public` key do `config.js`.
3. Uzupełnij numer domu na Gradowej w `config.js`.
4. Test lokalny: `python3 -m http.server 8000` w folderze i otwórz `http://localhost:8000`.
5. Wdrożenie na GitHub Pages pod własną domeną:
   1. Wypchnij repo na GitHub (może być publiczne – anon key Supabase jest z założenia publiczny; prywatne repo z Pages wymaga płatnego planu).
   2. Repo → Settings → Pages → Source: „Deploy from a branch”, branch `main`, folder `/`.
   3. W tym samym miejscu w polu **Custom domain** wpisz `bozenarodzenie2026.koleczkowo.com` (plik `CNAME` w repo już to ustawia).
   4. U operatora DNS domeny `koleczkowo.com` dodaj rekord: `CNAME` · nazwa `bozenarodzenie2026` · wartość `<twoj-login-github>.github.io`. Jeśli DNS jest w Cloudflare – ustaw „DNS only” (szara chmurka), żeby GitHub mógł wystawić certyfikat.
   5. Po propagacji DNS (zwykle kilka–kilkanaście minut) zaznacz **Enforce HTTPS**.
   - Alternatywa: Netlify → „Add new site” → import z GitHuba → Domain settings → Add custom domain `bozenarodzenie2026.koleczkowo.com` → rekord `CNAME bozenarodzenie2026 → <nazwa-strony>.netlify.app`.
   - Ostateczność (niepotrzebna, jeśli powyższe działa): `python3 -m http.server` na własnym komputerze + `cloudflared tunnel` z public hostname `bozenarodzenie2026.koleczkowo.com` → `http://localhost:8000`; wymaga, żeby komputer był włączony do świąt.
6. Wyślij link https://bozenarodzenie2026.koleczkowo.com rodzinie.

## 9. Kryteria akceptacji (do sprawdzenia przez implementującego)

- [ ] Strona działa po otwarciu przez `python3 -m http.server` z poprawnym `config.js`.
- [ ] Można dodać wpis „Mateusz i Martyna”, 2 os., oba dni, z różnymi rzeczami na każdy dzień – pojawia się w obu sekcjach z właściwym „przynosi”.
- [ ] Wpis „tylko Wigilia” pojawia się tylko w sekcji Wigilii; liczniki osób sumują się poprawnie.
- [ ] Nie da się zapisać bez nazwy ani bez wybranego dnia.
- [ ] Edycja i usuwanie działają; druga karta przeglądarki widzi zmiany najpóźniej po 30 s.
- [ ] Tekst z `<script>` w nazwie wyświetla się jako tekst (escapowanie).
- [ ] Wszystkie ścieżki do plików są względne (`./config.js`), żeby strona działała pod własną domeną i lokalnie; plik `CNAME` istnieje.
- [ ] Na szerokości 375px wszystko czytelne, bez poziomego scrolla; na 1280px układ wyśrodkowany, karty wydarzeń obok siebie.

## 10. Poza zakresem (nie robić)

Logowanie, panel admina, powiadomienia e-mail, realtime, framework JS, krok budowania, testy automatyczne, wielojęzyczność.
