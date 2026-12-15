# Chata II i potrzeby domowe — poprawka

Baza: gałąź `patch`, commit `69e76acb6ea8b3d658be55dde4d209b998719176`. Status: do walidacji w Godot 4.8. Bez zmiany milestone'u i statusów ROADMAP.

## Mieszkania

- Chata I: 4 miejsca, Chata II: 6 miejsc. `BuildingDef.beds_for_level()` jest wspólną regułą dla przydziałów mieszkań, pojemności spiżarni i HUD-u.
- Dwa zapasy chleba i wody na miejsce: po 8 sztuk w Chacie I, po 12 w Chacie II. Przy obecnych wagach pojemność 16/24. Transport korzysta z istniejących celów zaopatrzenia `input_targets`.
- Po ukończeniu ulepszenia istniejący magazyn domowy wraca z zachowaną zawartością i otrzymuje większe limity. Podczas rozbudowy utrzymano dotychczasowe zasady czasowego wyłączenia domu; wolne miejsca aktualizują się na następnym ticku potrzeb (maksymalnie jedna minuta gry).
- Panel domu pokazuje liczbę żywych mieszkańców, a informacje o zapasach wyświetla osobno. Widok jest skorygowany w używanej przez sceny klasie `character_work_panel.gd`, bez zmian wspólnych kontrolek budynków.

## Jedzenie, pragnienie i sen

- Gdy postać ukończy odpoczynek w swojej operacyjnej chacie, uzupełnia jedzenie i pragnienie, jeśli dana potrzeba jest wyczerpana lub wynosi mniej niż ustawiony próg. Roboczo 50% (`home_topup_percent` w `resources/characters/resident.tres`); 0 oznacza tylko wyczerpane potrzeby.
- Najpierw dostępna porcja we własnym plecaku, następnie niezarezerwowana porcja w domowej spiżarni. Konsumpcja z domu jest lokalna, rozliczana przez InventorySystem jako `consumption`; nie wymaga wolnego miejsca w plecaku. Każda potrzeba wymaga osobnego rzeczywistego przedmiotu.
- Jeśli przy wyczerpanym śnie wszystkie pilne potrzeby da się zaspokoić w domu, planowana jest jedna wizyta odpoczynkowa zamiast osobnych podróży. Konsumpcja następuje przy zakończeniu odpoczynku, po weryfikacji obecności przez JobSystem. Brak zapasu nie blokuje snu. Dostawy nie są automatycznie rezerwowane na czas snu; przy konkurencji pierwszeństwo ma faktycznie dostępny, niezarezerwowany zapas.
- Gdy pilnych potrzeb nie można zaspokoić w domu, pozostaje istniejący mechanizm pobierania jedzenia lub napoju z dostępnych magazynów, spichlerzy i (dla wody) studni. Magazyn i spichlerz mają pierwszeństwo przed studnią; w ramach kategorii wybierane jest najbliższe źródło, a źródło z nieudaną trasą ma obniżony priorytet. Nie zmieniono czasu odpoczynku, liczby porcji ani zasad kar. Nie można korzystać z prywatnej spiżarni innej chaty.
- Jedzenie, picie i odpoczynek nadal nie przyznają EXP.

## Walidacja

Pięć nowych testów w `tests/home_upgrade_tests.gd` włączone do `tests/run_tests.gd`: rzeczywista rozbudowa i zachowanie zapasów, wspólny odpoczynek z jedzeniem i wodą przy pełnym plecaku, priorytet plecaka i poszanowanie rezerwacji, odpoczynek w pustym domu i prywatność, priorytet publicznego magazynu przed studnią. Nie usunięto żadnego istniejącego testu.

```sh
godot --headless --path marchia --import
godot --headless --path marchia --script res://tests/run_tests.gd
```

W środowisku przygotowania nie ma binarki Godot. Testy wykonawcze, kompilacja i wygląd w grze wymagają sprawdzenia lokalnie.
