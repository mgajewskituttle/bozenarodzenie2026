# Święta 2026 – lista obecności rodziny

Prosta strona (jeden `index.html`, bez buildu) + Supabase jako baza. Adres docelowy: https://bozenarodzenie2026.koleczkowo.com

## Konfiguracja

1. Załóż projekt na supabase.com → SQL Editor → wklej `supabase.sql` → Run.
2. Settings → API → skopiuj `Project URL` i `anon public` key do `config.js`.
3. Uzupełnij numer domu na Gradowej w `config.js` (pole `address`).
4. Test lokalny: `python3 -m http.server 8000` w folderze i otwórz `http://localhost:8000`.

## Wdrożenie na GitHub Pages pod własną domeną

1. Wypchnij repo na GitHub (może być publiczne – anon key Supabase jest z założenia publiczny; prywatne repo z Pages wymaga płatnego planu).
2. Repo → Settings → Pages → Source: „Deploy from a branch”, branch `main`, folder `/`.
3. W polu **Custom domain** wpisz `bozenarodzenie2026.koleczkowo.com` (plik `CNAME` w repo już to ustawia).
4. U operatora DNS domeny `koleczkowo.com` dodaj rekord: `CNAME` · nazwa `bozenarodzenie2026` · wartość `<twoj-login-github>.github.io`. Jeśli DNS jest w Cloudflare – ustaw „DNS only” (szara chmurka), żeby GitHub mógł wystawić certyfikat.
5. Po propagacji DNS (zwykle kilka–kilkanaście minut) zaznacz **Enforce HTTPS**.

Alternatywa: Netlify → „Add new site” → import z GitHuba → Domain settings → Add custom domain `bozenarodzenie2026.koleczkowo.com` → rekord `CNAME bozenarodzenie2026 → <nazwa-strony>.netlify.app`.

Ostateczność: `python3 -m http.server` na własnym komputerze + `cloudflared tunnel` z public hostname `bozenarodzenie2026.koleczkowo.com` → `http://localhost:8000` (komputer musi być włączony do świąt).

## Na koniec

Wyślij link https://bozenarodzenie2026.koleczkowo.com rodzinie.
