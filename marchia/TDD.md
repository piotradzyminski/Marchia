# MARCHIA
## Technical Design Document — v0.1

| Metadane | Wartość |
|---|---|
| Data | 2026-12-12 |
| Dokument nadrzędny | `GDD.md` v0.1 |
| Silnik | Godot 4.8, dokładny build do sprawdzenia w M0 |
| Język | GDScript 2.0, typowanie statyczne w logice domenowej |
| Platforma | PC, single-player (roboczo Windows x64 jako pierwszy target eksportu) |
| Status | Projekt architektury, nie opis istniejącego kodu ani wynik benchmarku |

## 0. Kontrakt dokumentu

TDD przekłada GDD na implementowalne moduły, granice odpowiedzialności, format danych i testy. Nie zmienia wymagań [Z] z GDD. Szczegóły techniczne poniżej są roboczymi decyzjami do walidacji; nie nadają statusu kanonu niezatwierdzonym elementom fabuły. W razie sprzeczności z GDD agent zgłasza konflikt i nie zmienia mechaniki po cichu. MVP i identyfikatory A01–A15 oraz M0–M7 zachowują znaczenie z GDD.

Nie zakłada się istniejącej struktury scen ani kodu. Właściciel podał, że zainstalował Godot 4.8; jego build, system, GPU i zawartość repozytorium nie zostały sprawdzone. Pierwsze zadanie M0 ma to ustalić. Nie aktualizować automatycznie silnika i nie zastępować istniejącego projektu bez sprawdzenia.

## 1. Architektura i decyzje technologiczne

| ID | Decyzja robocza | Uzasadnienie / warunek rewizji |
|---|---|---|
| TD01 | Świat 3D, pikselowe sprite'y w przestrzeni, kamera ortograficzna | Test A15; możliwa zmiana pipeline'u renderingu bez zmiany symulacji |
| TD02 | Forward+ na start; osobny test lżejszego renderera, jeśli sprzęt wymaga | Nie obiecywać identycznego efektu oświetlenia na każdym rendererze |
| TD03 | Dane runtime oddzielone od węzłów prezentacji i od definicji zasobów | Zapis, symulacja bez renderingu, skalowanie populacji |
| TD04 | Stały krok symulacji 30 Hz, ekonomia i AI aktualizowane rzadziej | Wspólny zegar, aktywna pauza, testy niezależne od FPS |
| TD05 | Nawigacja po siatce XZ (`AStarGrid2D`) z lokalnym omijaniem jednostek | Szybkie zmiany zabudowy; profilować przed decyzją o NavMesh |
| TD06 | Jeden model postaci, moduły usługowe, jawna kolejka rozkazów | Mieszkaniec może pracować, walczyć, dołączyć do drużyny |
| TD07 | Rezerwacje i transakcje lokalnych zapasów | Brak duplikacji, odtwarzalne dostawy |
| TD08 | `.tres` dla definicji, wersjonowany JSON dla zapisu | Edycja w Inspectorze; przejrzyste i testowalne snapshoty |
| TD09 | Jeden aktywny region w MVP; później poziomy szczegółowości symulacji | Otwarte doświadczenie świata bez przedwczesnego streamingu |
| TD10 | Brak zewnętrznych pluginów, ECS, GDExtension, wielowątkowości w M0–M3 | Najpierw prostota i pomiary; optymalizacja na podstawie profilerów |

### 1.1. Warstwy

```text
Input / UI / kamera (Godot Nodes)
             | Command
             v
GameSession -> SimulationRunner -> WorldState
                      |               ^
                      v               |
        Character / Movement / Formation / Combat
        Jobs / Inventory / Logistics / Production / Buildings
        Settlement / Quest / Trade / World
                      |
               DomainEvent + ReadModel
                      v
        SceneBinder / widoki 3D / HUD / audio

ContentRegistry ---> niezmienne definicje .tres ---> systemy
SaveCodec <-------- snapshot WorldState ----------> SaveService
```

`WorldState` jest jedynym autorytatywnym stanem bieżącej gry. Usługi domenowe mutują wyłącznie dane, za które odpowiadają, za pomocą jawnych operacji. Prezentacja może odczytywać stan przez metody/query i otrzymywać zdarzenia, lecz nie zmienia bezpośrednio HP, zapasów, postępu ani pozycji logicznej. Nie przechowywać referencji do Node, RID, Callable ani ścieżek do instancji scen w danych zapisu.

W MVP wszystkie mutacje odbywają się na głównym wątku. Systemy mogą być `RefCounted`, dane typowanymi klasami GDScript; adaptery wejścia i renderingu są `Node`. Nie wdrażać pełnego ECS ani frameworka DI. `GameSession` konstruuje moduły i przekazuje jawne zależności. Zdarzenia domenowe są buforowane do końca kroku, by uniknąć rekurencyjnego modyfikowania stanu przez sygnały. UI nie może uruchomić transakcji w reakcji na zdarzenie bez kolejnego rozkazu.

## 2. Repozytorium i konwencje

Zakładana struktura, jeżeli `project.godot` jest w katalogu głównym repozytorium. Jeśli obecnie projekt jest w podkatalogu, zachować jego lokalizację; `res://` zawsze oznacza katalog projektu Godot, a nie koniecznie katalog Git.

```text
Marchia/
├── project.godot
├── GDD.md
├── TDD.md
├── AGENTS.md              # odrębny dokument do przygotowania
├── ROADMAP.md             # stan kamieni milowych
├── README.md
├── .gitignore
├── assets/
│   ├── sprites/{characters,buildings,props}/
│   ├── models/
│   ├── textures/
│   ├── audio/
│   └── ui/
├── scenes/
│   ├── main/main.tscn
│   ├── world/
│   ├── characters/
│   ├── buildings/
│   ├── camera/
│   ├── ui/
│   └── debug/
├── scripts/
│   ├── core/              # state, clock, commands, events, ids, session
│   ├── content/
│   ├── characters/
│   ├── navigation/
│   ├── formations/
│   ├── combat/
│   ├── buildings/
│   ├── economy/
│   ├── logistics/
│   ├── settlements/
│   ├── rpg/
│   ├── world/
│   ├── persistence/
│   ├── presentation/
│   └── ui/
├── resources/
│   ├── items/
│   ├── buildings/
│   ├── recipes/
│   ├── professions/
│   ├── factions/
│   ├── scenarios/
│   └── balance/
├── localization/
├── tests/{unit,integration,scenarios,benchmarks}/
└── docs/{adr,benchmarks}/
```

Tworzyć katalogi w miarę potrzeb. GDScript: `snake_case` dla plików, funkcji i zmiennych; `PascalCase` dla klas i nazw węzłów; stałe `UPPER_SNAKE_CASE`. Identyfikatory contentu po angielsku, UI po polsku (klucze tłumaczeń). Nie polegać na nazwie węzła jako identyfikatorze encji. Trzymać w Git sceny, skrypty, zasoby, ustawienia importu, pliki `.uid` i projekt. Ignorować `.godot/`, eksporty, lokalne zapisy, klucze i dane uwierzytelniające. Duże pliki źródłowe grafiki rozważyć w Git LFS dopiero po uzgodnieniu. Dokumentować pochodzenie/licencje assetów. Nie kopiować assetów z gier referencyjnych.

## 3. Sceny i cykl życia sesji

```text
Main (Node)
├── GameSession (Node)
├── WorldView (Node3D)
│   ├── Terrain (Node3D)
│   ├── Buildings (Node3D)
│   ├── Units (Node3D)
│   ├── Resources (Node3D)
│   ├── Effects (Node3D)
│   ├── DirectionalLight3D
│   └── WorldEnvironment
├── CameraRig (Node3D)
│   └── Camera3D [Orthogonal]
└── HUD (CanvasLayer)
    └── Root (Control)
```

`GameSession` posiada runner, stan i usługi; po `new_game` inicjalizuje definicje, mapę, indeksy, encje i widoki; po `load_game` odtwarza stan z zapisu. `WorldView` wiąże widoki z `entity_id`. `UnitView.tscn`: `Node3D` → `AnimatedSprite3D`, opcjonalne warstwy wyposażenia, znacznik selekcji i uproszczony obiekt picking (`Area3D` z `CollisionShape3D`). `BuildingView.tscn`: `Node3D` → reprezentacja wizualna, picking, znaczniki wejścia. Kolizje używane do wskazywania nie sterują ruchem; siatka i solver ruchu są autorytatywne. `Main` nie ma logiki ekonomii ani AI.

Autoload ograniczyć do ewentualnego `AppSettings` (konfiguracja użytkownika, nie stan sesji). Nie tworzyć globalnego singletona dla każdego systemu. Testy tworzą izolowany `GameSession` lub sam `SimulationRunner`. Reset sesji zwalnia wszystkie widoki, kolejki i połączenia sygnałów; żadna jednostka starej sesji nie może pozostać w nowej.

## 4. Czas, aktualizacje i rozkazy

### 4.1. Zegar symulacji

Jedna oś czasu: `tick: int` (krok 1/30 sekundy symulacji). Wartości balansu receptur i doby w minutach świata konwertować centralnie na ticki; startowa hipoteza 1 sekunda symulacji = 1 minuta świata, doba 1440 sekund przy 1×. Przykład: receptura 10 minut = 300 ticków. Nie używać czasu systemowego, per-unit Timer ani `_process(delta)` do produkcji. Wszystkie systemy używają tego samego zegara. Ustawienie tempa 0×, 1×, 2×, 4× wpływa tylko na liczbę kroków, nie na wydajność pojedynczego cyklu.

Runner akumuluje czas z `_physics_process` (silnik roboczo 60 Hz), mnoży przez tempo i wykonuje całe kroki. Limit początkowy 4 kroki na callback; w razie przeciążenia ograniczyć zaległość z jawnym licznikiem spowolnienia, nie przeskakiwać logicznych ticków. Ruch logiczny nie używa `move_and_slide()` wielokrotnie w jednym kroku fizyki. Widok interpoluje poprzednią i bieżącą pozycję; przy pauzie i wczytaniu wyrównać snapshoty. Nie korzystać z `Engine.time_scale` ani globalnego `SceneTree.paused` jako implementacji aktywnej pauzy: kamera, HUD i kolejka rozkazów działają nadal, lecz stan świata nie postępuje.

```text
na callback fizyki:
    jeśli tempo == 0: nie dodawaj czasu, nie wykonuj kroków
    inaczej: akumulator += delta * tempo
    do limitu kroków, gdy akumulator >= fixed_dt:
        simulation.step()
        akumulator -= fixed_dt
    aktualizuj metryki przeciążenia i prezentację
```

Przy zmianie tempa nie wykonywać zaległych kroków w pauzie. Rozkazy wydane w pauzie tworzą podgląd w UI i są wykonywane przy pierwszym kolejnym ticku. Na zapisie w pauzie zachować kolejkę niewykonanych rozkazów. Zmiana kamery, selekcji, tempa i ustawień UI nie wymaga ticku.

### 4.2. Kolejność systemów

| Faza w obrębie ticku | Częstotliwość początkowa | Działanie |
|---|---|---|
| 1. Commands | 30 Hz | Walidacja, anulowanie, zastosowanie poleceń FIFO |
| 2. Planner / jobs / needs | Planowanie 5 Hz, potrzeby 1 Hz | Wybór zajęcia, przydziały, obsługa priorytetów |
| 3. Formation / path scheduler | Formacje 10 Hz, budżet ścieżek co tick | Cele ruchu, przydział miejsc, kolejka tras |
| 4. Movement | 30 Hz | Ruch, lokalne omijanie, dotarcie do celu |
| 5. Combat | 30 Hz dla aktywnych ataków, wyszukiwanie celu 5 Hz | Zasięg, obrażenia, morale, śmierć |
| 6. Work / transport / build | 10 Hz | Pobranie/dostarczenie, postęp pracy, transakcje |
| 7. Quest / settlement / events | Zdarzeniowo, podsumowania 1 Hz | Cele zadań, agregaty, zdarzenia i publikacja |

Częstotliwości są parametrami, nie twardą regułą balansu. Dla wolniejszych systemów naliczać rzeczywistą liczbę minionych ticków, np. 3 ticki produkcji przy 10 Hz. Nie opóźniać zatwierdzenia transakcji po śmierci: faza combat oznacza jednostkę jako martwą i zwalnia jej pracę przed fazą 6. Usuwanie encji z kolekcji następuje w kontrolowanym punkcie końca kroku. Planowanie rozłożyć fazowo na jednostki (`id mod N`) tam, gdzie możliwe. Stały seed i uporządkowanie ID umożliwiają powtarzalność testów na tym samym buildzie; nie obiecywać bitowej deterministyczności między platformami.

### 4.3. Kontrakt poleceń

`Command`: `sequence`, `issuer_id`, `type`, `entity_ids`, `target_id` lub `target_position`, `queue_mode`, `payload`. Typy MVP: `move`, `interact`, `attack`, `stop`, `hold`, `set_formation`, `regroup`, `retreat`, `assign_job`, `place_building`, `cancel_building`, `set_recipe`, `set_priority`, `set_stock_target`, `mobilize`, `demobilize`, `equip`, `trade`, `quest_choice`. Validator sprawdza właściciela, życie jednostki, dostępność celu, wymagane wyposażenie, warunki transakcji. Wynik: `accepted` lub jawny kod przyczyny (`invalid_target`, `not_owned`, `no_path`, `missing_equipment`, `insufficient_stock`, `occupied`, itd.). Akceptacja do kolejki nie oznacza jeszcze ukończenia rozkazu.

## 5. Dane i identyfikatory

### 5.1. Definicje contentu

Od M3-04 `CharacterDef` dostarcza startowe STR i pojemność plecaka. Wartości prototypowe [P] wynoszą odpowiednio 10 i 5.

Typowane `Resource` z `@export`, osobne instancje `.tres` w `resources/`. Definicje traktować jako niezmienne w trakcie sesji. Registry ładuje jawną listę zasobów z manifestu scenariusza; waliduje unikatowość ID, referencje, dodatnie ilości i czasy, zgodność jednostek pojemności. Nie używać dynamicznego skanowania katalogu jako warunku działania eksportu. Dane testowe mają odrębny manifest.

| Definicja | Minimalne pola |
|---|---|
| ItemDef | `id`, `name_key`, `category`, `weight_units`, `stack_limit`, `icon`, `equipment_slot`, `weapon_stats`, `tags` |
| RecipeDef | `id`, `inputs`, `outputs`, `duration_world_minutes`, `required_job`, `building_tags`, opcjonalne `source_kind` |
| BuildingDef | `id`, `footprint_cells`, `entrances`, `construction_cost`, `work_ticks`, `work_slots`, `storage_capacity`, `allowed_recipes`, `view_scene` |
| ProfessionDef | `id`, `job_tags`, `base_efficiency`, `required_tool_tags` (opcjonalne) |
| CharacterArchetypeDef | `id`, `base_hp`, `move_speed`, `radius`, `starting_skills`, `visual_set` |
| FormationDef | `id`, `spacing`, `row_policy`, `required_front_tags`, `speed_factor`, `front_arc`, `cohesion_thresholds` |
| CultureDef / FactionDef | `id`, `name_key`, `visual_set`, dla frakcji `culture_id` |
| ScenarioDef | `id`, mapa, startowe encje, seed, content manifest, ustawienia zegara |
| QuestDef | `id`, etapy, warunki, dialogi i nagrody |

ID contentu: trwałe teksty np. `item.bread`, `building.mill`, `recipe.mill_flour`. Nazwa wyświetlana i ścieżka pliku mogą się zmienić niezależnie. Parametry liczbowe z GDD przepisać jako dane testowe, a nie powielać w kodzie.

### 5.2. Stan runtime

ID encji: dodatni, rosnący `int` generowany przez sesję; 0 = brak referencji. Nie używać ponownie ID po śmierci lub zniszczeniu obiektu. W JSON klucze i identyfikatory zapisać jako tekst dziesiętny, dekodować z walidacją zakresu. Po wczytaniu licznik musi być większy od maksymalnego historycznego ID.

| Rekord | Kluczowe pola |
|---|---|
| WorldState | `tick`, `next_id`, `rng_state`, `scenario_id`, rejestry encji, kolejka rozkazów |
| CharacterState | `id`, `archetype_id`, `name`, `faction_id`, `settlement_id`, `position_xz`, `facing`, `hp`, `alive`, `profession_id`, `previous_profession_id`, `assignment`, `strength`, `skills`, `needs`, `inventory_id`, `equipment`, `order_queue`, `active_job_id`, `squad_id` |
| BuildingState | `id`, `def_id`, `owner_id`, `settlement_id`, `cell`, `rotation`, `stage`, `input_inventory_id`, `output_inventory_id`, `worker_ids`, `active_recipe_id`, `production_cycle`, `priority` |
| InventoryState | `id`, `owner_entity_id`, `capacity_units`, `stacks`, `allowed_categories` |
| JobState | `id`, `kind`, `worker_id`, `source_id`, `destination_id`, `item_id`, `amount`, `phase`, `reservation_ids`, `progress`, `failure_reason` |
| ReservationState | `id`, `job_or_cycle_id`, `inventory_id`, `kind`, `item_id`, `amount`, `capacity_units` |
| SquadState | `id`, `member_ids`, `leader_id`, `formation_id`, `anchor_xz`, `facing`, `slot_assignments`, `cohesion`, `stance`, `morale`, `order` |
| SettlementState | `id`, `faction_id`, `region_id`, `policy`, `stock_targets`, `wallet`, `building_ids`, `resident_ids`, `relations` |
| ResourceSourceState | `id`, `kind`, `remaining`, `regrowth_tick`, `cell`, `reservation_id` |
| QuestState | `id`, `def_id`, `stage`, `status`, `progress`, `reward_claimed` |

Stan przechowywać w typowanych rekordach i indeksach `Dictionary` po ID, bez masowego kopiowania na każdą klatkę. Właściciele powiązań (np. `CharacterState.assignment` i indeks miejsc pracy) muszą aktualizować je jedną operacją. Indeksy przestrzenne, ścieżki, agregaty UI i mapowania Node są odtwarzalne i nie są źródłem prawdy.

## 6. Teren, kamera i sterowanie

### 6.1. Układ współrzędnych

Świat: XZ jako płaszczyzna ruchu, Y jako wysokość, 1 jednostka Godot = roboczo 1 m. Siatka logiczna 1 × 1 m, mapa MVP początkowo 256 × 256 komórek (do zmiany po próbie wyprawy). Konwersja `world_to_cell` przez `floor` względem początku mapy, `cell_to_world` do środka komórki; ujemne współrzędne obsługiwać poprawnie. Wysokość z jednolitego `TerrainData.sample_height(xz)`; mesh i kolizja terenu z tych samych danych. Brak mostów nad drogami, pięter i nakładających się powierzchni w MVP. Strome lub zalane komórki niedostępne. Późniejsze warstwy ruchu wymagają nowego backendu nawigacji, nie ukrytego obejścia.

### 6.2. Kamera i picking

`CameraRig`: ortograficzna kamera o stałym yaw 45° i pochyleniu około 45° w dół (robocze); WASD w płaszczyźnie zgodnej z widokiem, scroll zmienia `Camera3D.size`, płynne przesuwanie i ograniczenia mapy. Zoom startowy: wysokość widoku około 20–60 m, do oceny A15. LPM i PPM wykorzystują promień z `Camera3D.project_ray_origin/normal` oraz picking maskami; zapytania do świata fizycznego wykonywać w bezpiecznym momencie callbacku fizyki. Dla ruchu użyć trafienia w teren, dla jednostki/budynku collidera picking. Alternatywny wybór bliskich sprite'ów: najbliższa widoczna pozycja ekranowa. Zasłonięte obiekty rozwiązywać przez reguły widoczności i jawny podgląd, nie przez ignorowanie wszystkich kolizji.

Box select: projekcja punktu stóp własnych jednostek do prostokąta ekranowego, odfiltrowanie martwych, za kamerą i niedostępnych do selekcji; przy przeciąganiu poniżej progu 5 px traktować jako klik. Shift rozszerza/przełącza wybór. Grupy 1–9 przechowują ID, nie Node; martwych filtrować. Drugi wybór grupy centruje kamerę. PPM na jednostkę obcą lub budynek interpretuje kontekst, UI wyświetla spodziewaną akcję; gracz może użyć jawnego rozkazu ruchu. InputMap i `_unhandled_input` oddzielają interakcję UI od świata. Tryby: select, build preview, formation preview, target command; Esc opuszcza tryb. Nie wydawać rozkazów po kliknięciu panelu HUD.

## 7. Nawigacja i ruch jednostek

### 7.1. Backend siatkowy

`NavigationService` jest jedynym modułem korzystającym z `AStarGrid2D`. Siatka zawiera teren, przeszkody stałe, aktualne footprinty, margines bezpiecznego przejścia i opcjonalne koszty dróg. Po utworzeniu regionu i `update()` ustawić niedostępne komórki oraz wagi; zmiany zabudowy aktualizują `set_point_solid` dla zmienionych komórek. Nie przebudowywać całej siatki po każdym ruchu jednostki. `update()` po zmianie parametrów siatki wymaga ponownego nałożenia blokad i wag. Ruch ukośny bez przecinania rogów (oba sąsiednie pola muszą być wolne). Budynki i pola testować zgodnie z rzeczywistym footprintem; wejście leży poza footprintem, na osiągalnej komórce. Komórki jednostek nie są stałymi przeszkodami A*.

Kontrakt wewnętrzny (sygnatury orientacyjne):

```text
request_path(agent_id, start_xz, goal_xz, priority) -> request_id
cancel_request(request_id)
is_walkable(position_xz, radius) -> bool
find_reachable_goal(start_xz, desired_xz, max_radius) -> result
set_footprint(entity_id, cells, blocked)
path_result(request_id, status, waypoints, nav_revision)
```

Zapytania kolejkować i limitować (roboczo do 4 pełnych tras/tick, dodatkowo budżet czasu mierzony; pojedynczego wywołania A* nie można przerwać w połowie). Priorytet: bezpośredni rozkaz i zagrożenie, następnie dostawy i praca; starzenie kolejki zapobiega głodzeniu. Wynik odrzucić, jeśli rozkaz się zmienił lub trasa przechodzi przez nową blokadę. `nav_revision` oraz zestaw zmienionych komórek pozwalają unieważniać tylko dotknięte trasy. Nie pytać o trasę każdej klatki. Osiągnięcie celu z tolerancją, maksymalna liczba prób i kod `no_path` zamiast nieskończonego repathu. Nie używać częściowej ścieżki do oznaczenia dostawy jako zrealizowanej.

### 7.2. Ruch ciągły i tłok

`MovementSystem` przesuwa postać w XZ w stałym kroku; Y odczytuje z terenu. Każdy agent ma promień roboczo 0,3 m, prędkość, ścieżkę i kierunek. Spatial hash z komórkami około 2 m pozwala sprawdzać sąsiadów bez O(N²). Dla każdego kroku: wyznaczyć prędkość ku waypointowi, dodać ograniczoną korektę separacji, sprawdzić odcinek ruchu i promień względem przeszkód (również po korekcie), rozwiązać konflikty agentów w stabilnej kolejności z rotacją priorytetu. Nie przepychać postaci przez nieprzechodnią komórkę. Wąskie wejścia: tymczasowa rezerwacja punktu obsługi, kolejka oczekujących z miejscami poza wejściem. Gdy brak postępu > 2 s symulacji, spróbować ustąpić lub przeliczyć trasę; po kilku próbach zgłosić blokadę i zwolnić zadanie zgodnie z jego regułami. Nigdy nie teleportować jednostek w celu naprawienia tłoku.

W grupowym ruchu bez formacji rozdzielić cele w wolnej przestrzeni, nie kierować wszystkich jednostek w jeden punkt. Dopuszczalne chwilowe zbliżenie w solverze, ale testy nie mogą wykazywać trwałego nakładania ani przenikania przez budynki. Jeśli siatka okaże się niewystarczająca, prototyp porównawczy z `NavigationRegion3D` / `NavigationAgent3D` wymaga strategii aktualizacji NavMesh; nie łączyć obu backendów jako równorzędnych źródeł tras w MVP.

## 8. Charakter postaci i AI pracy

**Kontrakty docelowe D13–D17.** W stanie postaci przechowywać osobne biegłości i doświadczenie według ID umiejętności, w tym odrębne kowalstwo i płatnerstwo. Przydział nauczyciela wymaga poziomu co najmniej 50 w tej samej umiejętności. Dla prac zespołowych indeksować uczestników po ID zadania. Każdy zajmuje własne stanowisko i wykonuje najwyżej jedno zadanie. Sumować wyłącznie wkład obecnych pracowników na wspólnym zegarze. Jedna rezerwacja materiałów i jedno zatwierdzenie wyniku na cykl. Równoległe dostawy w M3-05 pozostają osobnymi zadaniami.

Przed rankingiem dostaw filtruj pracowników po profesji i ID przydzielonego miejsca pracy. Przydział 0 wyklucza automatyczny transport. Indeks `assigned_workers` zachowuje przydział podczas przerwy w pracy.

Jeden `CharacterState` dla bohatera, towarzysza, cywila, żołnierza i NPC. Różnice wynikają z danych, roli i polityki AI, a nie głębokiego dziedziczenia. `CharacterSystem` jest właścicielem HP, roli, przydziału, potrzeb i umiejętności; `InventorySystem` jest właścicielem transferu wyposażenia. `JobSystem` zarządza aktywną pracą. Postać ma najwyżej jedno aktywne zajęcie ruchowo-robocze; ataki i ruch podporządkowane tej samej decyzji.

```text
IDLE -> CLAIM_JOB -> MOVE_TO_SOURCE -> WORK / PICKUP
  ^                                      |
  |                                 MOVE_TO_TARGET
  |                                      |
  +------------ COMPLETE <- WORK / DELIVER

Każda faza: CANCEL / BLOCKED / DEAD -> bezpieczne sprzątanie
Bezpośredni rozkaz -> DIRECT_ORDER -> COMPLETE -> powrót do przydziału
```

Planowanie proste, oparte na stanach (FSM) i priorytecie: jawny rozkaz > zdefiniowana reakcja na bezpośrednie niebezpieczeństwo > pilny głód > przydzielona praca > bezczynność. Gdy postać jest martwa, żadne polecenie nie działa; reakcje wymuszone przez mechanikę morale mogą przerwać rozkaz i są komunikowane. Rozkaz bezpośredni anulujący zadanie transportu musi zachować jego ładunek zgodnie z §11. Po jego zakończeniu planner najpierw obsługuje posiadany ładunek, potem wybiera normalną pracę.

Tablica prac jest wspólna dla osady: indeks wg rodzaju, wymaganej profesji i priorytetu, nie niezależne skanowanie wszystkich budynków przez każdego mieszkańca. `JobScheduler` przydziela zadanie po sprawdzeniu potrzebnych zasobów, miejsca i uprawnień. W obrębie priorytetu wybiera starsze zadanie, potem odległość szacunkową i ID; budżet wyszukiwania ogranicza koszt. Claim ma właściciela, timeout braku postępu (czas symulacji) i jawne zwolnienie. Brak dostępnego zadania = stan idle ze wskazaniem przyczyny, nie gorąca pętla.

Mobilizacja zmienia rolę po zwolnieniu aktywnego zadania, zachowuje poprzedni zawód i doświadczenie; uzbrojenie pobierane z lokalnego źródła. Demobilizacja przywraca zawód, a ewentualny zwrot sprzętu jest fizycznym transferem. W MVP nie ma małżeństw, chorób, starzenia i pełnego harmonogramu snu. Głód aktualizuje jeden system: dzienna potrzeba chleba z GDD, konsumpcja z ekwipunku, brak chleba tworzy zadanie odbioru z magazynu; brak zapasu powoduje karę, nie natychmiastową śmierć.

## 9. Formacje wojskowe

`FormationSystem` posiada `SquadState`, przydział slotów oraz stan spójności. Grupa kontrolna UI ≠ oddział; grupa może wskazywać dowolne jednostki, oddział jest trwałym powiązaniem postaci. Członek może być tylko w jednym oddziale. Po zmianie składu aktualizować sloty podczas przegrupowania. Nie tworzyć oddzielnych kopii żołnierzy jako encji formacji.

### 9.1. Geometria slotów

Dane: środek `anchor`, znormalizowany front `forward` w XZ, wektor `right` prostopadły, liczba członków `n`, rozstaw boczny i głębokość. Przykładowa polityka szerokości (robocza): linia `ceil(sqrt(n*2))`, mur tarcz `ceil(n/2)` (do dwóch rzędów), kolumna max 2 osoby w rzędzie. Postawa broni drzewcowej wykorzystuje linię o szerszym rozstawie. W każdym rzędzie centrować niepełny ostatni szereg.

```text
slot = anchor + right * ((col - (row_count-1)/2) * spacing_x)
              - forward * (row * spacing_depth)
```

Rozstaw musi przekraczać średnicę agenta (test od 0,8–1,2 m). W podglądzie pokazać front, sloty, kolizje i wymagania wyposażenia. Przy wejściu w tryb formacji przydzielić najpierw przedni szereg kwalifikującym się postaciom, następnie pozostałe sloty metodą najbliższego wolnego miejsca, z uporządkowaniem ID. Koszt O(N²) tylko przy zmianie oddziału/formacji; nie optymalizować przydziału co klatkę. Jeżeli nie da się obsadzić całego frontu wymaganym sprzętem, odmówić specjalnej formacji i zaoferować linię, bez bonusów.

### 9.2. Stany i spójność

`forming → formed → moving → loose → regrouping`; stan `broken` przy panice/rozpadzie. W spójności uwzględniać pozycję względem przypisanego slotu oraz kierunek. Początkowa tolerancja: 0,4 m i odchylenie 30°; odsetek żywych spełniających warunek = cohesion. Histereza GDD: wejście w `formed` przy >0,8, wyjście przy <0,6. Bonus defensywny wymaga poprawnej formacji, kwalifikującego się wyposażenia konkretnej jednostki, odpowiedniej pozycji/postawy i kierunku trafienia. Brakującą tarczę wykrywać natychmiast. Morale nie jest tym samym co spójność.

Ruch oddziału: wyznaczyć trasę kotwicy, ograniczyć prędkość do najwolniejszego członka i spójności, aktualizować cele slotów z ograniczoną częstotliwością. Sloty położone poza przechodnią przestrzenią oznaczają konieczność rozluźnienia. W przewężeniu przejście w kolumnę/luźny marsz, indywidualne cele po obu stronach przeszkody i przegrupowanie na wyjściu. Nie dawać bonusu podczas `loose`; nie wymuszać ponownej formacji w niedostępnym miejscu. Zatrzymanie lub rozkaz `hold` blokuje pościg poza szyk, swobodny atak może go przerwać. Strata członka aktualizuje liczebność i morale, ale luki nie znikają przed fizycznym przesunięciem jednostek.

### 9.3. MVP i odłożone funkcje

Linia, kolumna, mur tarcz i stacjonarna postawa długiej broni drzewcowej. Dla postawy na sztorc: wymagane tagi broni, gotowość po zatrzymaniu, kierunek, przerwanie po zmianie pozycji lub utracie spójności; mechaniczny test na syntetycznym celu nacierającym z przodu. Nie implementować jeszcze koni ani klinów. Właściwe długie piki i pełna mechanika szarż są poza MVP zgodnie z GDD. Prototyp postawy nie jest ostatecznym balansem przeciw kawalerii.

## 10. Budowanie i produkcja

### 10.1. Budynki

[DOC] D04–D06, D09–D10. Modernizacja zachowuje ID budynku oraz powiązania z zapasami. Dobudówki i punkty sprzedaży opisują dodatkowe stanowiska, wejścia i funkcje. Plac targowy udostępnia miejsca, dystrybucję realizują stragany. D13 wymaga jednego rozliczenia budowy według równania `dostarczono = zużyto + pozostało`. InventorySystem księguje wyłącznie rzeczywiste zużycie. Pozostałe materiały wymagają fizycznego odbioru. Obecna wersja M3-05 zużywa pełny koszt.

Plac i warsztat wskazują lokalny magazyn. Rozdziel bufor wejścia z docelowym zapasem i bufor wyjścia dostępny do odbioru. Budowniczy najpierw realizuje wykonalną dostawę na swój plac, także przy obecności tragarza.

`BuildingSystem` waliduje koszt planu (pokazany jako wymaganie, nie natychmiastowe odjęcie), granice mapy, nachylenie, footprint, dostępność wejścia oraz brak blokady kluczowych istniejących połączeń (minimum trasa do magazynu osady). Nie blokować komórki zajętej przez postać; gracz musi ją zwolnić. Podgląd nie mutuje świata. Zatwierdzony plan rezerwuje teren i tworzy magazyn budowy; tragarze dostarczają materiały. Stany `planned → waiting_materials → constructing → operational` lub `cancelled / destroyed`.

Materiały pozostają w buforze budowy do zatwierdzenia startu pracy; w MVP zużycie jednorazowe przy ukończeniu konstrukcji, z rezerwacją przez cały cykl. Anulowanie przed ukończeniem zwalnia rezerwacje i kieruje materiały do odzyskania fizycznego; tymczasowy punkt odbioru może pozostać do opróżnienia. Ukończenie zmienia stan istniejącego ID budynku, tworzy docelowe bufory i stanowiska, publikuje zdarzenie. Zniszczenie zamyka zadania, unieważnia cele transportowe i tworzy punkt odzysku towarów (roboczo bez strat w magazynie, brak odzysku materiału zużytego na konstrukcję). Wszystkie straty świadomie oznaczać jako sink. Nie pozostawić zablokowanego footprintu po usunięciu planu.

### 10.2. Produkcja

[DOC] D13, D16–D18. Dla zaawansowanej receptury definicja wskazuje wymaganą umiejętność i próg. Sprawdzać kwalifikacje przy przydziale i rozpoczęciu cyklu. Przy braku wykonawcy podać przyczynę bez blokowania zapasów. Zamówienie specjalne wymaga dodatkowo uprawnionej profesji, dopuszczonego przedmiotu i poziomu co najmniej 75 w wymaganej umiejętności. Rezerwować składniki dodatkowe razem z podstawowymi. Przy zatwierdzeniu cyklu utworzyć jeden egzemplarz z trwałym ID i zapisać wylosowane premie. Odczyt gry nie powtarza losowania.

`ProductionSystem` korzysta z lokalnych buforów i pracowników. Jedna aktywna receptura i jeden cykl na budynek w MVP; wiele stanowisk może wpływać na łączny postęp w ograniczonym zakresie, bez niezależnych cykli. Przydział pracownika w budynku nie wystarcza do naliczania pracy: musi dotrzeć do stanowiska, być żywy i nie wykonywać innego rozkazu.

```text
WAIT_INPUT / WAIT_WORKER / WAIT_OUTPUT
                  ↓
         reserve inputs + output capacity (all or nothing)
                  ↓
         RUNNING (work progress in ticks)
                  ↓
         commit: consume inputs, create outputs, release reservations
                  ↓
         IDLE / next cycle
```

Brak stanowiska, przerwanie cyklu lub zmiana receptury: jawne anulowanie, zwolnienie obu typów rezerwacji i reset postępu zgodnie z GDD. Zwykła aktywna pauza nie anuluje cyklu. Produkcja wydobywcza rezerwuje źródło surowca i pojemność wyjścia; na ukończeniu atomowo zmniejsza stan źródła (lub ustawia odrost) i tworzy towar. Produkcja nie jest funkcją animacji. Parametry receptur importować z tabeli GDD §8.5, kalibrować po testach, osobno modelować czas pracy i czas odrostu. Chleb, drewno, metalurgia z włóczniami mają pełne łańcuchy w MVP, zgodnie z GDD §15.1.

## 11. Magazyn, transakcje i logistyka

### 11.1. Jednostki i niezmienniki

**Katalog D03 / PRD-01.** Drewno (`wood`) i deski (`plank`) to odrębne towary. Receptura tartaku rezerwuje drewno oraz miejsce na deski. Węgiel drzewny i kamienny to odrębne towary. Dopuszczalne paliwa wynikają z konkretnej receptury.

**Migracja M3-07.** W definicjach, scenach i testach identyfikator surowca `log` zastąpiono przez `wood`. Zachowano `plank` i `saw_planks`. Projekt na tym etapie nie ma systemu zapisu. Przy imporcie starszych danych przekształcać kopię stanu z zachowaniem ilości, ładunku, rezerwacji i księgi. Sprawdzić bilans obu towarów oddzielnie.

**Logistyka docelowa D01–D02, D08, D12.** Pojazd przypisany tragarzowi ma własny fizyczny ekwipunek. Transfery przechodzą przez InventorySystem. Indeksować politykę według pary magazyn–towar. „Przyjmuj” i „Nie przyjmuj” sterują nowymi dostawami, „Pozyskaj” i „Pozbądź się” generują zlecenia przy dostępnych źródłach i celach. Zakaz konsumpcji sprawdzać osobno. Zmiana polityki nie usuwa zapasu ani ładunku w drodze. Zob. [ECONOMY_DESIGN.md](ECONOMY_DESIGN.md) §6.6 i §7.1.

LOG04 [Z]. Wolny udźwig surowców wynosi `max(0, floor(STR / 4) - niesione surowce - zarezerwowane przyjęcia surowców)`. Sprzęt nie zużywa tego limitu. Niezależnie obowiązuje fizyczna pojemność każdego magazynu i plecaka.

`InventorySystem` jedyny mutuje ilości, rezerwacje i wyposażenie. Towary jako całkowite liczby sztuk; masa/pojemność jako całkowite umowne jednostki obciążenia. W MVP przedmioty wyposażenia tego samego typu są zamienne (bez indywidualnej trwałości). Slot wyposażenia zawiera fizyczną sztukę wyłączoną z zapasu plecaka. Globalny licznik nie jest ekwipunkiem. Waluta to wyjątek, jawne saldo księgowe.

Dla magazynu i towaru: `available = on_hand - reserved_out >= 0`. Dla pojemności: `used_capacity + reserved_in_capacity <= capacity`. Rezerwacja wyjścia nie zwalnia miejsca do chwili faktycznego pobrania. Rezerwacja wejścia nie tworzy towaru. Wynik cyklu liczyć do projected stock oddzielnie od istniejącego towaru; rezerwacja transportu tego samego towaru nie może zwiększać sumy fizycznej.

Operacje mają walidację, jeden commit na głównym wątku i wynik z kodem błędu; nie emitować zdarzeń w połowie transferu. Nie dopuszczać bezpośredniego `inventory.stacks[item] += amount` poza usługą. Test zachowania masy w sensie liczby sztuk per typ: stan końcowy = stan początkowy + jawne źródła (produkcja, import, nagroda, wydobycie) − jawne ujścia (receptury, konsumpcja, eksport, zniszczenie zgodne z regułą). Transfery i wyposażanie mają bilans zero dla każdego typu.

### 11.2. API domenowe (kontrakty, nie gotowy kod)

Przed rezerwacją ogranicz partię do minimum z wolnego udźwigu, dostępnego zapasu, potrzeby i wolnego miejsca w plecaku oraz celu. Nie rezerwuj zera. Przy pobraniu sprawdź udźwig z uwzględnieniem własnej rezerwacji dokładnie raz. Spadek STR po pobraniu nie usuwa ładunku.

```text
get_available(inventory_id, item_id) -> int
reserve_bundle(owner_job_id, outbound_entries, inbound_entries) -> Result
release_reservations(owner_job_id) -> Result
transfer_reserved(source_id, destination_id, item_id, quantity, reservations) -> Result
commit_recipe(cycle_id) -> Result
consume(inventory_id, item_id, quantity, reason) -> Result
equip(character_id, source_inventory_id, item_id, slot) -> Result
```

`reserve_bundle` jest wszystko-albo-nic: jeżeli któraś pozycja nie może zostać zarezerwowana, żadna nie zostaje zapisana. Przy transferze sprawdzać zgodność właściciela i ilości rezerwacji. Przy cyklu w tym samym magazynie liczyć pojemność konserwatywnie; bufory wejścia i wyjścia oddzielne w MVP. Dla wymiany wyposażenia najpierw zapewnić miejsce na stary przedmiot. Dwuręczna broń wymaga wolnego slotu drugiej ręki lub transakcyjnego odłożenia przedmiotu.

### 11.3. Dostawa fizyczna

`LogisticsSystem` tworzy zapotrzebowanie z braków buforów, planów budowy, nadmiaru wyjść i docelowych zapasów. Powtarzające się zapotrzebowania z tym samym celem/towarem scalić z uwzględnieniem już zarezerwowanych dostaw. Tragarz magazynu odbiera z lokalnych wyjść do własnego magazynu. Tragarz warsztatu lub placu uzupełnia wyłącznie własne wejście. Budowniczy i rzemieślnik korzystają z tej samej transakcji. Rzemieślnik zaopatruje warsztat, gdy brak przypisanego tragarza. W czasie kursu pracownik nie nalicza postępu pracy. Nie obliczać pełnych tras dla wszystkich par magazynów i budynków. W MVP przewozić jeden typ towaru na zadanie, do limitu udźwigu.

| Faza | Operacja na danych |
|---|---|
| CLAIM | Atomowa rezerwacja ilości w źródle, pojemności celu oraz pojemności przewoźnika |
| TO_SOURCE | Trasa do wolnego punktu odbioru; nie przenosi towaru |
| PICKUP | Dopiero w zasięgu interakcji transfer źródło → plecak tragarza; wykorzystać rezerwację źródła i pojemności tragarza |
| TO_DEST | Ładunek fizycznie w plecaku, oznaczony rezerwacją wyjścia dla tej dostawy; cel nadal ma rezerwację wejścia |
| DELIVER | Dopiero przy wejściu do celu transfer plecak → bufor; zużyć właściwe rezerwacje |
| DONE | Zwolnienie ewentualnych reszt i przydziału, zdarzenie dostawy |

Anulowanie przed pobraniem: zwolnić wszystkie rezerwacje. Po pobraniu: zwolnić rezerwację celu, pozostawić towar u tragarza i utworzyć zadanie zwrotu lub dostawy do alternatywnego magazynu; rezerwacja wyjścia ładunku przechodzi do nowego zadania albo kontrolowanego stanu recovery. Jeśli brak miejsca, ładunek pozostaje fizycznie u postaci i UI zgłasza problem. Rozkaz gracza może przerwać transport, ale nie może tworzyć kopii towaru. Śmierć: atomowo zwolnić rezerwacje zadań i przenieść plecak oraz wyposażenie do punktu odzysku w miejscu śmierci; nie liczyć tych rzeczy jako wolnego zapasu magazynu. Zniszczenie źródła/celu: poinformować zadania; jeżeli towar już pobrano, szukać alternatywnego celu, nie zwracać automatycznie do zniszczonego źródła.

### 11.4. Agregaty i diagnostyka

`EconomyReadModel` aktualizuje sumy na zdarzeniach transakcji, okresowo rekoncyliuje z rejestrami. UI rozróżnia: w magazynach, dostępne, zarezerwowane, w drodze, w ekwipunku, przewidywane z produkcji. Dla limitu produkcji używać dostępnego gotowego zapasu w dopuszczonych magazynach i buforach, już wyprodukowanego towaru w dostawach do nich (jednokrotnie) oraz zarezerwowanego wyniku receptur; nie wliczać rezerwacji wejścia transportu jako nowego produktu. Kody przestojów: `no_input`, `no_worker`, `output_full`, `no_carrier`, `no_route`, `stock_target_met`, `disabled`, `under_construction`. UI grupuje alarmy, a debug pokazuje rezerwację, właściciela, ilość i wiek.

## 12. Walka i RPG

### 12.1. CombatSystem

Podstawowe dane broni: obrażenia, zasięg, czas przygotowania, cooldown, wymagane sloty, typ ataku. Zbroja i tarcza definiują redukcję, nie odrębne punkty zdrowia. `CombatSystem` wybiera cel z rozkazu albo polityki, filtruje po nastawieniu, dystansie i dostępności; korzysta z indeksu przestrzennego. W trakcie przygotowania ataku zapisać `attacker_id`, `target_id`, `resolve_tick`. W ticku rozstrzygnięcia ponownie sprawdzić życie, zasięg, widoczność i postawę. Zdarzenie trafienia powstaje dokładnie raz. Animacja synchronizuje się ze zdarzeniem, ale nie jest źródłem obrażeń. Ataki aktywne rozstrzygać z ustaloną kolejnością ID; obrażenia i śmierć przez `CharacterSystem`.

Model MVP: wartości z `ItemDef`, mnożniki umiejętności i sytuacji, redukcja pancerza ograniczona do 0–0,8. Kierunek trafienia: iloczyn skalarny wektora od obrońcy do napastnika i frontu obrońcy porównany z progiem kąta; dla trafienia dystansowego kierunek z miejsca oddania strzału. Efekt muru tarcz wyłącznie w kwalifikujących się warunkach §9; roboczy mnożnik otrzymanych obrażeń 0,7 z GDD. Łucznik w MVP korzysta z logicznego trafienia dystansowego po czasie przygotowania; wizualny pocisk nie zadaje ponownie obrażeń. Sprawdzać przeszkody na linii strzału w siatce (uproszczony model bez balistyki). Amunicja później. Cooldown i przygotowanie nie postępują przy pauzie.

Morale oddziału 0–100, parametry spadku przy stratach i progu odwrotu w `BalanceConfig`. Jeden event śmierci na jednostkę, aktualizacja populacji, miejsca pracy, grup, slotów, rezerwacji i łupu. Odwrót wybiera dostępny punkt zbiórki bez teleportacji. W MVP porażka głównego bohatera zatrzymuje sesję w stanie `defeat`; UI oferuje wczytanie lub nową grę. Zaawansowane AI wojskowe, obrażenia obszarowe, rany, oblężenia i kawaleria nie wchodzą do tego etapu.

### 12.2. Zadania, dialog, handel

`QuestSystem` interpretuje deklaratywne etapy `QuestDef`, np. `not_started → accepted → delivered → completed`. Warunki opierają się na stanie i zdarzeniach (przybycie, dostarczenie, pokonanie wroga), nie na tym, że gracz otworzył okno. `DialogSystem` w MVP wystarczy jako drzewo węzłów tekstowych, wyborów i typowanych komend; nie wykonywać dowolnego kodu wczytanego z danych. Kontakt wymaga żywej postaci w zasięgu NPC. UI może wywołać aktywną pauzę; wybór jest poleceniem zatwierdzanym w ticku. Jeżeli gracz nie wznowi czasu, dialog pokazuje oczekujący wybór, nie pozoruje zakończonej transakcji.

`TradeSystem` sprawdza ofertę, właściciela, dostępność, zasięg punktu wymiany, walutę i pojemność. Zakup tworzy transfer z magazynu kontrahenta do ekwipunku lub lokalnego punktu odbioru; sprzedaż odwrotnie. Waluta i przedmioty zmieniają się w jednym commicie. Nagroda zadania również stanowi transakcję: jeżeli odbiorca nie ma pojemności, użyć wcześniej zwalidowanego punktu odbioru lub odroczyć wydanie, bez ustawiania `reward_claimed`. Flaga nagrody oraz zmiana etapu są zatwierdzane wraz z wydaniem. Dwa kliknięcia i zapis w tym samym momencie nie mogą powielić nagrody.

Scenariusz integracyjny: osada gracza wytwarza chleb, drużyna zabiera partię do sąsiada, przyjmuje zadanie i dostarcza żywność, odbiera rudę, wraca do osady i zasila metalurgię, wytwarza włócznie, mobilizuje i wyposaża oddział, pokonuje przeciwników na trakcie, wraca. Złoże na mapie pozostaje alternatywnym źródłem. Nagrodę zapewnia zapas NPC lub jawne źródło scenariusza, nie niejawna modyfikacja plecaka. W MVP nie implementować edytora zadań, rozbudowanych drzew dialogowych ani pełnego systemu reputacji; używać prostych stanów nastawienia.

## 13. Świat wieloosadowy i poziomy symulacji

MVP: jedna ręcznie przygotowana mapa, obie osady w jednym `WorldState`. Osada gracza działa również podczas przebywania kamery i drużyny w drugiej osadzie. Sąsiad ma mieszkańców/NPC, lokalne zapasy, ofertę i nastawienie; nie musi implementować odrębnej zaawansowanej gospodarki AI. Kamera nie decyduje o aktywności symulacji. Ukrycie widoku poza ekranem może zmniejszać koszt renderingu, ale nie anuluje zadań.

Każda osada i encja ma przypisanie do regionu; w MVP `region_id` jest stały. `WorldSimulation` posiada rejestr osad, zegar globalny, położenie drużyny i ewentualne zmiany relacji. `SettlementSystem` zarządza lokalną polityką i indeksami. Nie tworzyć osobnej instancji świata przy wejściu do osady lub walce. W MVP zasady odkrycia świata mogą ograniczyć się do oznaczania odkrytych miejsc i dozwolonego obszaru kamery; pełna mgła wojny pozostaje otwarta w GDD.

Docelowa architektura (po M6, nie zadanie do implementacji teraz):

| Poziom | Zakres | Metoda |
|---|---|---|
| L0 — szczegółowy | Osada gracza, drużyna, aktualne starcie i interakcje | Indywidualne postacie i fizyczne dostawy |
| L1 — uproszczony | Pozostałe istotne obszary, bez bezpośredniej interakcji | Rzadsze decyzje AI, stan podróży i zadań zachowany |
| L2 — regionalny | Odległe niezależne osady | Agregaty produkcji, konsumpcji, dostaw i zdarzeń w interwałach |

Przejście między poziomami wymaga zachowania ID, towarów, czasu, roli i ładunków. Nie można jednocześnie symulować tej samej osady agregatem i jednostkami. Przed przejściem spójny snapshot; podczas uproszczenia nie przydzielać indywidualnie tego samego towaru. Odtworzenie widoków nie generuje nowych mieszkańców lub zapasów. Kontrakty, ważne NPC, wojsko i karawany zachowują trwałe identyfikatory. Najpierw pomiary MVP, następnie projekt granic regionów, streamingu, grafu połączeń i reguł catch-up w osobnym ADR/TDD v0.2. Nie obiecywać nieskończonego świata ani ciągłej symulacji wszystkich mieszkańców wszystkich osad.

## 14. Grafika 2.5D i interfejs

### 14.1. Pipeline artystyczno-techniczny

M0 ma dostarczyć scenę referencyjną, nie docelowe assety. Test: teren o kilku wysokościach, dom, drzewo, 3–8 różnych sprite'ów, animacja ruchu, światło kierunkowe i lokalne, selekcja, częściowe zasłonięcie za domem, kilka poziomów zoomu. Używać własnych placeholderów lub assetów z udokumentowaną licencją. Dopiero po zatwierdzeniu sceny rozpocząć produkcję większej liczby sprite'ów.

| Obszar | Punkt wyjścia / test |
|---|---|
| Sprite postaci | 32–64 px wysokości; roboczo 48 px na 1,8 m wysokości (pixel_size ok. 0,0375 m/px) |
| Kierunki | 4 w MVP, docelowo 8; kierunek sprite'a liczony z ruchu/frontu względem kamery |
| Animacje | idle, walk, work, attack, hold, shield_wall, brace, death; placeholder może współdzielić klatki |
| Tekstury | PNG z alfą; nearest dla sprite'ów; test nearest z mipmapami przy oddaleniu, bez automatycznego rozmycia całego obrazu |
| Renderowanie | `Sprite3D` / `AnimatedSprite3D`, test pionowego billboardu, cieniowania i alpha cut; zachować maskę alfa i stabilne stopy |
| Budynki | Graybox 3D, potem test modelu 3D z pikselową teksturą i wielowarstwowego sprite'a; wybór na podstawie okluzji i pracy artystycznej |
| Światło | Jedno `DirectionalLight3D` z cieniem, ograniczona liczba lokalnych świateł; unikać setek świateł przy każdym mieszkańcu |
| Ekran | Bazowy test 1920×1080; UI skalowane niezależnie od świata; dodatkowy test 1280×720 |

Podstawa sylwetki zawsze w punkcie stóp. Pozycja sprite'a i jego offset nie mogą wpływać na promień nawigacji. Testować migotanie przy ruchu i zoomie, przezroczystości, cienie i zasłanianie jednostek. Rozważyć krokowy zoom i niskorozdzielczy SubViewport tylko wtedy, gdy scena referencyjna wykaże potrzebę; nie uzależniać logiki selekcji od wewnętrznej rozdzielczości render targetu (w przypadku SubViewport przeliczać pozycje wejścia). Dwa style kulturowe wybierane przez zestawy danych, palety i assety, bez dwóch równoległych klas gameplay. Sprzęt nakładać warstwami albo kompozytami zależnie od testu sortowania; nie wymagać osobnej animacji dla każdej kombinacji miecza, hełmu i ubrania. Plik `ART_DIRECTION.md` poza tym zadaniem.

### 14.2. UI

`Control` w `CanvasLayer`, sceny małych paneli. HUD odczytuje read modele, wysyła Commands; nie przejmuje logiki domenowej. Górny pasek (zegar, tempo, zapasy, populacja, alarmy), dolny panel (selekcja, rozkazy, formacje), karty postaci/budynku, budowa, prosty widok zawodów, dziennik zadania i handel. Minimapę implementować po podstawowych rozkazach. Na początek funkcjonalna grafika, ikony z podpisami. Szczegóły estetyki po A15.

Odświeżanie zmieniających się wartości maksymalnie kilka razy/s lub zdarzeniowo; zaznaczenie i feedback rozkazu natychmiast. Nie odtwarzać całej listy 200 postaci na każdą klatkę. Przy błędzie polecenia komunikat z przyczyną. Dla budowy i formacji podgląd pokazuje warunki jeszcze przed zatwierdzeniem. InputMap z możliwością remapowania, skalowanie interfejsu, tekstowy opis stanu niezależny od koloru. Teksty przez `tr()` i stabilne klucze tłumaczeń; polski język roboczy, później angielski. Audio reaguje na zagregowane zdarzenia, nie na każdą zmianę zapasu; nie odtwarzać jednocześnie 200 identycznych odgłosów kroków.

## 15. Zapis i odczyt

[DOC] Wraz z wdrażaniem decyzji [D01–D18](INTEGRATION.md) rozszerzać wersjonowany snapshot o relacje tragarz–pojazd, polityki, stan gospodarstw i dobudówek, umiejętności, relacje mistrz–uczeń, uczestników wspólnej pracy i instancje specjalnego wyposażenia. Walidować trwałe ID, spójność rezerwacji i jednorazowe rozliczenie zadania. Odtwarzać indeksy z WorldState. Reguły migracji drewna opisuje §11.1.

### 15.1. Format

Ręczny zapis jednego slotu w `user://saves/slot_01.json`. Schemat wersjonowany; tekst UTF-8. `SaveCodec` jawnie konwertuje typowane rekordy do JSON, `Vector2` jako `[x, z]`, komórki jako `[x, z]` liczb całkowitych; identyfikatory i stan RNG jako tekst, aby uniknąć utraty precyzji. Nie serializować całego drzewa scen ani obiektów przez `var_to_bytes` z włączonymi obiektami. Przykład struktury, nie pełny fixture:

```json
{
  "schema_version": 1,
  "game_version": "0.1.0-dev",
  "scenario_id": "scenario.mvp_valley",
  "content_revision": "mvp-001",
  "simulation": {"tick": 3600, "next_id": "104", "rng_state": "123456", "speed": 1},
  "world": {
    "characters": [], "buildings": [], "inventories": [], "sources": [],
    "jobs": [], "reservations": [], "squads": [], "settlements": [], "quests": [],
    "pending_commands": [], "discovered_locations": []
  },
  "ui": {"camera_xz": [24.0, 40.0], "camera_size": 35.0, "control_groups": {}}
}
```

W rzeczywistym zapisie uwzględnić wszystkie pola stanu §5, aktywne cykle, stan ataków, transportów i oczekujące wybory dialogu. Ścieżki A* można odtworzyć z celu, ale zachować logiczne zlecenie, pozycję, zajęcie i fizyczny ładunek. Zegar zapisuje tick i prędkość, a nie czas systemowy. Akumulator ułamka ticku można zresetować, bez naliczania dodatkowego kroku. W MVP nie gwarantować zgodności zapisów z późniejszymi wersjami schematu.

### 15.2. Zapis

Snapshot na końcu ticku (albo przy bezpiecznej pauzie bez trwającej transakcji). `SaveService` waliduje niezmienniki, zapisuje plik tymczasowy przez `FileAccess`, zamyka, sprawdza wynik zapisu i ponownie odczytuje/parsuje. Dopiero po udanej walidacji zamienia zapis: poprzedni plik zachować jako `.bak`; w razie błędu zmiany nazwy przywrócić backup, pokazać komunikat. Używać ścieżek `user://`, operacji `DirAccess`, sprawdzać zwracane błędy. Procedura nie jest gwarancją atomowości na wszystkich systemach plików; test przerwanego zapisu ma potwierdzić możliwość odzyskania ostatniego poprawnego pliku. Nie zapisywać do repozytorium i nie nadpisywać poprawnego slotu niezwalidowanymi danymi.

### 15.3. Wczytanie

1. Odczytać do odrębnego snapshotu; sprawdzić typy, rozmiar, wersję, content i referencje. Brakująca definicja lub nieobsługiwana wersja = czytelna odmowa, nie cichy reset przedmiotów.
2. Zrekonstruować stan, rejestry i powiązania; odtworzyć footprinty, nawigację, indeks przestrzenny, rezerwacje i przydziały. Zweryfikować bilans rezerwacji oraz zgodność właścicieli.
3. Wznowić zadania od zapisanej fazy; jeżeli trasa stała się niedostępna, standardowa procedura anulowania/odzysku z §11, bez utraty lub duplikacji ładunku.
4. Zbudować widoki z istniejących ID, odtworzyć kamerę i grupy, zamienić aktywną sesję dopiero po powodzeniu. Wczytanie nie jest nową grą i nie uruchamia przydzielania zapasów startowych.

Uszkodzony plik nie niszczy aktywnej sesji. Testy: zapis przed pobraniem, w drodze, po dostawie, podczas produkcji, w pauzie z komendą i po odebraniu nagrody. Weryfikować stan przed i po wczytaniu bez uwzględniania odtwarzalnych indeksów i interpolacji; przeprowadzić też dalszą symulację, by wykryć powtórzenie zdarzenia.

## 16. Wydajność, instrumentacja i skalowanie

### 16.1. Budżety robocze

Konfiguracja odniesienia do M0 (propozycja, nie minimalne wymagania gry): procesor klasy Ryzen 5 5600 / Core i5-12400, 16 GB RAM, GPU klasy GTX 1660 / RX 6600, 1080p, Forward+. Jeżeli właściciel posiada inny sprzęt, zapisać rzeczywiste parametry i uzgodnić próg. Mierzyć na tym samym sprzęcie, buildzie, mapie i ustawieniach; oddzielić headless od renderingu. Przed pomiarem rozgrzać 30 s, mierzyć 120 s przy 1× i osobno przy 4×. Wyłączyć VSync/limit FPS dla pomiaru maksymalnej wydajności, jawnie opisać ustawienia i profil builda. Poniższe wartości są celami do walidacji, nie wynikami.

| Metryka | Cel dla 50 autonomicznych postaci | Cel dla 200 autonomicznych postaci |
|---|---:|---:|
| Średni FPS, 1×, scena reprezentatywna | ≥ 60 | ≥ 60 |
| 95. percentyl czasu klatki, 1× | ≤ 20 ms | ≤ 25 ms |
| 95. percentyl czasu jednego kroku symulacji | ≤ 2 ms | ≤ 4 ms |
| Opóźnienie startu ruchu ostatniej jednostki z grupy 20, 1×, bez blokad | ≤ 250 ms | ≤ 500 ms |
| 4×: postęp zegara w 120 s | ≥ 95% oczekiwanego | ≥ 95% oczekiwanego |
| Integralność stanu | zero duplikacji i nieprawidłowych rezerwacji | zero duplikacji i nieprawidłowych rezerwacji |

Opóźnienie rozkazu mierzyć od wejścia do pierwszego fizycznego ruchu jednostki, nie do zakończenia trasy. Osobno raportować p50/p95/p99 czasu klatki i kroków, liczbę ścieżek/s, długość kolejki i liczbę nieudanych tras. Nie uznawać testu 200 bezczynnych sprite'ów za A13. W scenariuszu obciążeniowym uwzględnić 50/200 rzeczywistych postaci z pracą i ruchem, w tym przynajmniej 40% przemieszczających się w reprezentatywnej fazie pomiaru, budynki, transport, 20 jednostek testujących rozkaz grupowy oraz drugi wariant z przeszkodą/wąskim przejściem. Jeśli cel nie jest osiągnięty, zapisać wyniki i wąskie gardła oraz zablokować deklarację gotowości do rozbudowy populacji do czasu uzgodnienia korekty.

### 16.2. Kolejność optymalizacji

Najpierw profiler Godot i własne liczniki czasu systemów (`Time.get_ticks_usec()` wyłącznie do pomiaru, nie gameplay). Typowe kierunki: rozłożenie AI na ticki, limity pathfindingu, indeksy zadań, spatial hash, grupowanie UI i alertów, ograniczenie liczby cieni/świateł, culling widoków. Nie usuwać fizycznej logistyki ani nie redukować populacji bez decyzji projektowej. `MultiMeshInstance3D` rozważyć dla dekoracji, nie wdrażać automatycznie dla każdej postaci z unikatową animacją. Wielowątkowość, natywne rozszerzenia i zmiana backendu nawigacji wymagają pomiaru i osobnego ADR.

### 16.3. Debug HUD

W trybie developerskim: liczba aktywnych jednostek i zadań, tick i tempo, budżet czasu każdego systemu, długość kolejki ścieżek, blokady footprintów, ścieżka zaznaczonej jednostki, sloty i spójność oddziału, stan magazynu i rezerwacji, powód przestoju. Log zdarzeń z tickiem, typem, ID i kodem błędu, ograniczony rozmiarem. Debug tools mogą ustawiać scenariusz i seed, ale nie są konieczne do A14. W eksporcie normalnym wyłączyć narzędzia zmieniające stan bez walidacji.

## 17. Testy i automatyzacja

### 17.1. Strategia

Bez dodatkowego frameworka w M0: prosty `tests/run_tests.gd` dziedziczący po `SceneTree`, uruchamiany headless, z własnymi asercjami i kodem wyjścia 0/1. Runner implementować dopiero w M0. Testy jednostkowe logiki bez renderowania; testy integracyjne na `SimulationRunner.step()` i stałych fixtures; testy scenowe/picking/grafika ręcznie w edytorze i buildzie desktopowym. Nie używać sleep jako warunku zaliczenia testu domenowego. Każdy test otrzymuje nowy stan i seed, zwalnia sceny oraz pliki tymczasowe. Testy save używają katalogu tymczasowego dla testów, nigdy normalnego slotu użytkownika. Dodanie GUT lub innego test frameworka dopiero po potrzebie i zatwierdzeniu.

Przykładowe polecenia, zakładające binarkę edytora w PATH pod nazwą `godot`; w Windows zastąpić ją ścieżką do odpowiedniego `.exe` (w PowerShell użyć operatora `&` przy ścieżce w cudzysłowie):

```sh
godot --version
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path .
```

Pierwszy commit z runnerem powinien potwierdzić, że sztucznie niezaliczony test kończy się kodem różnym od 0, a po przywróceniu asercji kodem 0. CI (później) używa przypiętej wersji Godot, importuje zasoby w czystym checkout, uruchamia testy z timeoutem i zapisuje log. Headless nie weryfikuje cieni, okluzji, animacji ani rzeczywistego FPS GPU.

### 17.2. Macierz GDD → walidacja

| GDD | Etap | Scenariusz / oczekiwany wynik techniczny |
|---|---|---|
| A01 | M1 | 20 jednostek; zaznaczenie prostokątem, Ctrl+1, 1, PPM, Shift+PPM; poprawne ID i kolejka; brak akcji pod HUD |
| A02 | M1 | Ścieżka wokół domu i wąskie przejście; wszystkie cele osiągnięte lub jawny `no_path`; żadnych trwałych blokad na trasie wykonalnej, żadnej teleportacji |
| A03 | M2 | 8 osób: linia, kolumna, obrót, przejście przez przewężenie i odtworzenie szyku; unikatowe sloty, spójność >0,8 po formowaniu |
| A04 | M2 | Mur tarcz i brace na poprawnym wyposażeniu; odmowa bez niego; utrata warunku wyłącza efekt. W M4 retest z obrażeniami |
| A05 | M3 | Plan bez materiałów nie postępuje; dostawa, praca, ukończenie; anulowanie i odzysk materiałów przed ukończeniem |
| A06 | M3 | Zboże → mąka → chleb: ≥3 cykle po przydziale pracy i tragarzy; wejścia zużyte, wyjścia w rzeczywistych magazynach |
| A07 | M3 | Dwa zadania rezerwują ostatnią sztukę: dokładnie jedno sukces; anulowanie przed/po pobraniu, pełny cel i zniszczenie celu, bilans ilości bez błędu |
| A08 | M4 | Fizyczna dostawa chleba do sąsiada, dialog, nagroda raz; ponowienie komendy nie zmienia zapasów drugi raz |
| A09 | M4 | Mobilizacja 4 mieszkańców, pobranie wyposażenia, zachowanie ID, demobilizacja i przywrócenie zawodu |
| A10 | M4 | Walka, atak z boku vs przód, śmierć pracownika w transporcie, aktualizacja populacji, oddziału, łupu i pracy |
| A11 | M5 | Drużyna przy sąsiedniej osadzie, produkcja w domu nadal postępuje; pauza nie zmienia ticku ani zapasów; 1× i 4× zgodne po tej samej liczbie kroków |
| A12 | M5 | Snapshot w trakcie transportu i produkcji, wczytanie, dalsza dostawa dokładnie raz; uszkodzony zapis odrzucony bez zniszczenia sesji |
| A13 | M6 (wstępnie M1, M3) | Profil 50 i 200 autonomicznych postaci zgodnie z §16; wyniki i sprzęt zapisane w `docs/benchmarks/` |
| A14 | M5 | Pełna pętla z GDD od nowej gry do powrotu po starciu, bez debug menu i konsoli; playtest ręczny |
| A15 | M0 | Scena 2.5D z budynkiem, wysokością, cieniami, sprite'ami i selekcją; udokumentowane ustawienia i screeny przy kilku zoomach |

Dodatkowe testy regresji: wczytanie dwa razy bez zduplikowanych Node; dwuręczna broń z pełnym plecakiem i tarczą; pracownik mobilizowany w połowie dostawy; zmiana receptury w połowie cyklu; surowce odnawialne; rezerwacja przekraczająca pojemność; formacja z 1, 2, 7, 8 i 24 postaciami; budowa na granicy mapy; brak wejścia; wielokrotny zapis po śmierci NPC. Nie ukrywać błędów przez usuwanie asercji, przekładanie progu lub automatyczne przyznawanie zasobów.

## 18. Plan implementacji dla Codex

Każdy kamień milowy to małe, testowalne zadania z osobnymi commitami. Poniższa kolejność odpowiada GDD. Techniczne elementy niezbędne na później (ID, czas, stany danych) wprowadzać wcześniej tylko w minimalnym zakresie. Nie generować pustych klas wszystkich przyszłych systemów i nie realizować M7 przed zaliczeniem MVP.

| Etap | Kolejne prace | Bramka |
|---|---|---|
| M0 | Inwentaryzacja repozytorium i builda → konfiguracja projektu/ignore → main i test runner → kamera, teren, scena artystyczna | Import i uruchomienie, A15 |
| M1 | ID i rejestr postaci → zegar/komendy → wybór/grupy → siatka i trasy → ruch, tłok, test obciążenia | A01–A02 |
| M2 | Model wyposażenia i minimalny transfer → oddziały → sloty/formacje → spójność, przegrupowanie, test postaw | A03–A04 |
| M3 | Transakcje zapasu → plany budowy → scheduler → transport → receptury i łańcuchy → UI stanów produkcji | A05–A07 |
| M4 | NPC i punkt handlu → zadanie/dialog → mobilizacja → walka, morale, śmierć i porażka | A08–A10 |
| M5 | Dwie osady na jednej mapie, pełne dane scenariusza → aktywna pauza i tempa w całej grze → save/load → playtest | A11–A12, A14 |
| M6 | Profile 50/200 → usunięcie zatorów i błędów → kalibracja ekonomii, sterowania i UX | A13, ponowne A01–A15 |
| M7 | Rozszerzenia dopiero po decyzji właściciela | Osobny backlog i TDD |

### 18.1. Pierwsze zadanie (M0-01)

Cel: uruchamialny fundament, bez implementacji ekonomii i RPG.

- Sprawdź bieżący katalog, status Git, istniejące `project.godot` i sceny, `GDD.md`, `TDD.md`, `AGENTS.md` jeżeli istnieje. Nie zmieniaj pracy użytkownika bez potrzeby. Ustal faktyczny build Godot i sposób wywołania binarki. Brak binarki w środowisku agenta nie oznacza braku instalacji na komputerze właściciela.
- Jeżeli projekt istnieje, rozszerz go, nie inicjalizuj drugiego projektu w środku. W przeciwnym razie utwórz minimalny projekt w uzgodnionym katalogu. Zapisz podstawową konfigurację i wykluczenia Git.
- Dodaj uruchamialną scenę `main.tscn` z terenem, kamerą ortograficzną i oświetleniem oraz prosty test uruchomienia. Szczegółowa scena A15 jest następnym zadaniem M0, nie musi wejść do tego commitu.
- Wykonaj import i test headless, jeżeli środowisko pozwala; odnotuj polecenia, wyniki, znane ograniczenia i instrukcję ręcznego uruchomienia. Nie deklaruj zaliczenia testu, którego nie uruchomiłeś.
- Zakończ po spełnieniu celu M0-01. Nie implementuj formacji, AI, questów ani zapisu. Proponowany commit: `feat: initialize Godot project foundation` (gdy projekt istnieje, dopasować nazwę do rzeczywistych zmian).

### 18.2. Definition of Done

Zadanie jest wykonane, kiedy kod jest importowalny w przypiętej wersji silnika, ma odpowiednią walidację, test automatyczny lub powtarzalną instrukcję ręczną, nie psuje wcześniej zaliczonych testów i nie wychodzi poza bieżący zakres. Opis zmian: pliki, sposób uruchomienia, rzeczywiście wykonane testy, wyniki, ograniczenia i propozycje kolejnych kroków. Zmiana reguł gry wymaga aktualizacji GDD po uzgodnieniu; zmiana architektury TDD/ADR. Nie usuwać istniejących assetów, nie wprowadzać zależności sieciowych, sekretów, usług zewnętrznych ani zmian silnika w ramach przypadkowego refaktoru.

## 19. Ryzyka i decyzje do walidacji

| Ryzyko / decyzja | Test / plan awaryjny | Najpóźniej |
|---|---|---|
| Godot 4.8 i renderer na komputerze użytkownika | Ustalenie dokładnego builda, GPU, minimalnej sceny; uzgodnienie zmiany renderera, jeśli potrzebna | M0 |
| Niestabilne piksele i błędy okluzji | A15, porównanie trybów filtrowania/alpha cut i techniki budynków | M0 |
| Siatka zbyt sztywna dla terenu | Test 1 m, ewentualnie mniejsze komórki, adapter NavMesh po benchmarku | M1–M2 |
| Tłok i kolizje w szyku | Scenariusze wąskich przejść, rezerwacja wejść, loose/regroup, ograniczenie repathu | M2 |
| Zbyt skomplikowany cykl zadań | Jedno zajęcie na postać, jawne przejścia stanów, brak planera GOAP | M3 |
| Duplikacja towaru lub blokady rezerwacji | Niezmienniki i testy anulowania, zgonu, pełnego celu i odczytu | M3–M5 |
| Produkcja i potrzeby mają złe tempo | Parametry danych, zapas startowy, pomiar pierwszego chleba i pełnej pętli | M3–M6 |
| Zbyt duży koszt 200 autonomicznych postaci | Wczesne profile M1/M3, docelowy M6, optymalizacja wg pomiarów | M6 |
| Zmiana formatu zapisów | Numer schematu, backup, jawna odmowa nieobsługiwanej wersji | M5 |
| Streaming i odległe osady | Pełny MVP na jednej mapie, dopiero potem LOD symulacji | Po M6 |
| Rozrost projektu | Bramy GDD, osobny backlog, przegląd zakresu przed każdym etapem | Stale |

Otwarte kwestie projektowe pozostają w GDD §19. TDD przyjmuje roboczo: 50–200 mieszkańców głównej osady, PC/single-player, 3D + sprite'y, ukrytą siatkę 1 m, symulację 30 Hz, prostą FSM, jednego protagonistę i uproszczoną postawę broni drzewcowej. Nie są to potwierdzone rezultaty testów. Szczególnie rozmiar mapy, tempo zegara, sposób omijania jednostek, renderowanie sprite'ów, konfiguracja sprzętowa, progi wydajności i zakres poziomów LOD mają być zweryfikowane przed utrwaleniem ich w produkcji.

## 20. Referencje techniczne

Dokumentacja i oficjalna strona Godot sprawdzone przy opracowaniu TDD. Podczas implementacji używać dokumentacji odpowiadającej dokładnemu buildowi; adres `stable` może z czasem zmienić wersję. Specyfikacje modułów powyżej są autorskimi propozycjami dla Marchii, nie gotowymi funkcjami silnika.

- Godot 4.8 — wydanie i archiwum: https://godotengine.org/releases/?cache=4.8 oraz https://godotengine.org/download/archive/
- AStarGrid2D — parametry, blokady i ścieżki: https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html
- Alternatywna nawigacja 3D i koszty: https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_optimizing_performance.html
- Sprite3D i ustawienia bazowe sprite'ów: https://docs.godotengine.org/en/stable/classes/class_sprite3d.html oraz https://docs.godotengine.org/en/stable/classes/class_spritebase3d.html
- Zapis i odczyt: https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html
- Tryb pauzy silnika (dla porównania z własnym zegarem): https://docs.godotengine.org/en/stable/tutorials/scripting/pausing_games.html
- Polecenia CLI i headless: https://docs.godotengine.org/en/stable/tutorials/editor/command_line_tutorial.html

## 21. Historia dokumentu

| Wersja | Data | Zmiana |
|---|---|---|
| 0.1 | 2026-12-12 | Pierwsza architektura techniczna na podstawie GDD v0.1, z kryteriami testów, ryzykami oraz handoffem do Codex. |

**Koniec TDD v0.1.**
