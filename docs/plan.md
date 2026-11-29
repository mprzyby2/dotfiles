# Plan: niemiecki layout klawiatury

Start sesji: 2026-11-29_19-34

## Cel
Wpisywanie niemieckich znaków (ä ö ü Ä Ö Ü ß) bez utraty polskiego układu.

## Stan obecny
- `hyprland/.config/hypr/input.lua`: `kb_layout = "pl"`, `kb_options = "shift:both_capslock_cancel"`.
- Układ `pl` ma już te znaki: AltGr+[ (martwy diaerezis), potem a/o/u; ß to AltGr+T.

## Rozwiązanie
Drugi układ `de` w wariancie `us` (QWERTY, bez zamiany Y/Z):
- `kb_layout = "pl,de"`
- `kb_variant = ",us"`
- `kb_options = "shift:both_capslock_cancel,grp:ctrls_toggle"`

W układzie niemieckim: AltGr+A = ä, AltGr+O = ö, AltGr+U = ü, AltGr+S = ß, z Shiftem wielkie litery.
Polski pozostaje domyślny. Przełączanie: oba klawisze Ctrl naraz.

## Odrzucone skróty
- Oba Alty: prawy Alt to AltGr.
- Alt+Space (dyktowanie) i Super+Space (menu Omarchy): zajęte. Ctrl+Space też ma przypisanie.
- Oba Shifty: kolizja z `shift:both_capslock_cancel`.

## Bezpieczeństwo
Zmiana tylko w konfiguracji użytkownika: bez sudo, sekretów i zmian w /usr/share/omarchy.
Ryzyko: błąd w konfiguracji. Weryfikacja: `hyprctl reload` i `hyprctl configerrors`; cofnięcie przez git.

## Uwaga
`bindings.lua` ma niezacommitowane zmiany użytkownika; nie trafią do commitów tego zadania.

## Zmiana skrótu (zaakceptowana, zastępuje przełącznik Ctrl+Ctrl)
Klawiatura ma tylko lewy Ctrl, więc `grp:ctrls_toggle` nie da się użyć.
Propozycja: `grp:caps_toggle` (Caps Lock przełącza układ).
Caps Lock jako blokada wielkich liter zostaje dostępny przez oba Shifty (`shift:both_capslock_cancel`).
