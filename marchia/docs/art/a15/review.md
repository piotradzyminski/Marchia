# A15 — przegląd techniczny M0-04

12 grudnia 2026. Scena spełnia techniczne kryteria próbki przy trzech poziomach zoomu. Zatwierdzenie stylu przez właściciela i bramka M0-05 pozostają otwarte.

## Odtworzenie

Otwórz `res://scenes/debug/art_reference.tscn` i użyj F6. WASD oraz kółko działają jak w scenie głównej. Klawisze 1, 2, 3 ustawiają 20, 40 i 60 m. L zmienia światło, B przełącza trzy warianty sprite’ów. F5 uruchamia dotychczasową scenę startową.

Poniższe polecenie ponownie zapisuje siedem PNG w tym katalogu i pięć klatek ruchu w lokalnym cache Godota. Wymaga okna graficznego.

```powershell
& "X:\godot\Godot_v4.8-stable_win64_console.exe" --path . --windowed --script res://tests/capture_a15.gd
```

Godot 4.8.stable.official.6b1d9928d, Forward+, D3D12 12_0, GeForce RTX 4090. Kamera ortograficzna 45° w dół, azymut 45°. Teren 24 × 24 m, dwa stopnie co 0,8 m z cienkimi nakładkami trawy. Słońce z cieniami, światło otoczenia 0,45 i jedno OmniLight3D przy wejściu. Odczyt licznika renderowania wyniósł 460 wywołań rysowania na klatkę. Wiele osobnych brył to koszt prototypu. Bez pomiaru A13.

## Obserwacje z renderów

| Kadr | Wynik |
|---|---|
| [20 m, 1080p](zoom_near_1080p.png) | Widać wejście, okna, cień dachu, pień i uskok gruntu. Przy lewym rogu chaty widać część czerwonej sylwetki, pod koroną fragment pomarańczowej. Niebieska postać pozostaje przed drzewem. |
| [40 m, 1080p](zoom_mid_1080p.png) | Widać całą dioramę. Złoty pierścień odcina się od drogi i trawy. Fioletowa postać stoi na górnym tarasie. |
| [60 m, 1080p](zoom_far_1080p.png) | Wciąż czytelne dom, tarasy, kolory ubrań i pierścień. Twarze tracą detale, zasłonięte postacie trudno rozpoznać. |
| [40 m, 720p](zoom_mid_720p.png) | Podobna wielkość postaci w pikselach jak przy 60 m w 1080p. Panel pozostaje czytelny. |
| [Światło lokalne](local_light.png) | Energia słońca spada z 1,45 do 0,48, lampy rośnie z 0,8 do 5. Światło obejmuje próg i drogę. Postacie w cieniu są ciemniejsze, ale widoczne. |

## Dobór techniki

Zostawić roboczo pionowy billboard Y, nearest, odcięcie alfa i cieniowanie. Matryce 13 × 24 są powiększane bez interpolacji do 26 × 48, z punktem stóp pośrodku dolnej krawędzi i pixel_size 0,0375 m. Pozy korzystają z tego samego punktu. Pod stopami jest dodatkowy półprzezroczysty cień kontaktowy.

[Pełny billboard](full.png) zwiększa widoczną wysokość, ale postacie wyglądają na wydłużone i zmienia się oświetlenie. [Stały obrót 45° i nearest z mipmapami](mip.png) daje przy 40 m podobny kontur do pionowego billboardu. Brak wyraźnej przewagi przy tym kącie. Porównano zestawy ustawień, więc wynik nie rozstrzyga osobno wpływu mipmap.

W pięciu próbkach co 0,1 s z przesunięciem kamery o 0,2 m na krok czerwony sprite przesuwa się zgodnie z kierunkiem drogi. Kontur pozostaje ostry, zmienia się grubość pojedynczych pikseli. Dwie pozy dają skokowy krok i widoczny poślizg stóp. Krótka seria nie wyklucza migotania przy ciągłym ruchu. Marker jest stały. Animacja i warianty kolorystyczne nie testują autonomii, rozpoznawalności profesji ani faktycznej selekcji.
