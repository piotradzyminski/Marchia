# Marchia

## Uruchomienie w Godocie

Otwórz [project.godot](project.godot) w Godot 4.8. Katalog projektu to `marchia/` względem katalogu głównego Git. W nim wykonuj również polecenia PowerShell.

- **F5** uruchamia [scenę główną](scenes/main/main.tscn) z terenem i kamerą. WASD przesuwa widok, kółko zmienia zoom. LPM i PPM na terenie pokazują X/Z, kliknięcie poza nim czyści odczyt. Nad panelem kliknięcia i przewijanie powinny pozostać bez efektu.
- **F6** po otwarciu [sceny A15](scenes/debug/art_reference.tscn) uruchamia dioramę. Klawisze 1, 2 i 3 ustawiają wysokość widoku na 20, 40 i 60 m. L zmienia światło, B przełącza warianty sprite’ów. Postacie i pierścień są próbkami wizualnymi.

## Rozkazy w scenie głównej

Scenariusz 20 mieszkańców uruchom przez **F6** po otwarciu [rts_twenty.tscn](scenes/debug/rts_twenty.tscn). [Opis próby i wyniki profili 50/200](docs/benchmarks/m1-07.md).

Zaznacz mieszkańców LPM lub przeciągnij prostokąt. Shift przełącza wybór. Ctrl+1–9 zapisuje grupę, cyfra ją przywołuje, a dwukrotne naciśnięcie centruje kamerę.

PPM na gruncie zastępuje kolejkę marszu, Shift+PPM dodaje cel. Żółte punkty pokazują aktualne cele, błękitne obręcze kolejne. Linie łączą cele w kolejności wykonania. Trasa może omijać przeszkody. X zatrzymuje, H utrzymuje pozycję (kreska pod postacią). Oba skróty czyszczą kolejkę. Nowy marsz kończy utrzymywanie pozycji.

## Kontrola bez okna

Dostosuj ścieżkę do lokalnej binarki konsolowej. Sprawdź kod wyjścia i log po każdym poleceniu. Oczekiwany kod wynosi 0. Przerwij polecenie, jeśli trwa ponad 45 s.

```powershell
$godot = 'X:\godot\Godot_v4.8-stable_win64_console.exe'
& $godot --version
& $godot --headless --path . --import
& $godot --headless --path . --quit-after 5
& $godot --headless --path . --script res://tests/smoke_main.gd
& $godot --headless --path . --script res://tests/run_tests.gd
```

## Walidacja M0-05 · 2026-12-12

Windows, Godot `4.8.stable.official.6b1d9928d`, Forward+ / D3D12 12_0, GeForce RTX 4090, Ryzen 7 7800X3D, ok. 63,2 GiB RAM widoczne w systemie.

Import, uruchomienie bez okna i start graficzny sceny głównej zakończyły się kodem 0. Test startowy przeszedł 3/3, pełny zestaw 6/6 (obejmuje te same trzy kontrole). Lokalne logi z walidacji znajdują się w `.godot/m0-05-*.log`.

**A15 — PASS techniczny.** W oknie Godota podano zdarzenia klawiszy 1–3 i sprawdzono rozmiar kamery. Oględziny kadrów przy trzech zoomach potwierdziły widoczność sylwetek, tarasów, chaty, cieni i pierścienia. Wszystkie siedem ponownie wyrenderowanych PNG miało identyczne sumy SHA-256 jak [materiał referencyjny](docs/art/a15/review.md) na tym komputerze. Przy 60 m giną drobne detale. Animacja chodu ma widoczny poślizg stóp. Zatwierdzenie stylu przez właściciela oraz pomiary wydajności A13 pozostają otwarte.
