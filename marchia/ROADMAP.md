# MARCHIA — ROADMAP

**Wersja:** 0.1 · 2026-12-12  
**Dokumenty bazowe:** [GDD.md](GDD.md) v0.1, [TDD.md](TDD.md) v0.1, [AGENTS.md](AGENTS.md) v0.1  
**Cel:** doprowadzenie projektu Godot do pierwszej kompletnej, grywalnej wersji MVP, a następnie zweryfikowanie skalowania do 50–200 mieszkańców.

## 1. Jak korzystać z roadmapy

Roadmapa jest operacyjną listą zadań dla właściciela projektu i Codex, nie kalendarzem produkcji. GDD określa mechaniki i kryteria A01–A15, TDD określa architekturę i kontrakty techniczne, AGENTS określa sposób pracy. ROADMAP nie zmienia tych dokumentów ani nie zatwierdza samodzielnie nowych mechanik. W razie konfliktu zastosować zasady z AGENTS §1.

- Jeden identyfikator zadania = jeden ograniczony, testowalny zakres pracy. Agent realizuje wskazane zadanie, nie całą tabelę.
- Zależności oznaczają wymagane zadania lub bramki poprzednich etapów. W obrębie etapu kolejność można zmienić tylko przy zachowaniu zależności i kontraktów.
- Priorytet **P0** oznacza fundament lub warunek MVP, **P1** niezbędną walidację, integrację lub użyteczność w danym etapie, **P2** rozszerzenie po MVP. P1 nie oznacza, że można pominąć zadanie w bramce etapu.
- Statusy: `TODO` – planowane, jeszcze bez dowodu realizacji; `IN_PROGRESS` – w trakcie; `VERIFY` – implementacja istnieje, wymagana kontrola nie została wykonana lub zakończyła się błędem; `BLOCKED` – nie można kontynuować; `DONE` – spełniono zakres i kryteria, zapisano dowody. Statusy `VERIFY` i `BLOCKED` nie odblokowują zależnych prac, które wymagają brakującego wyniku.
- Po każdym zadaniu agent aktualizuje tylko właściwy wiersz oraz dziennik postępu (§13), podając testy, dowody, ograniczenia i następne zadanie. Commity/pushe tylko zgodnie z AGENTS.
- Nie rozpoczynać M7 bez osobnej decyzji właściciela po M6. Nie tworzyć pustych modułów na zapas ani gotowych assetów zamiast testowania mechanik.

**Stan początkowy:** GDD, TDD i AGENTS przygotowane. Godot 4.8 według deklaracji właściciela. Stan kodu, repozytorium i dostępność binarki w środowisku Codex niezweryfikowane. Wszystkie zadania startują jako TODO; M0-01 ma ustalić faktyczny stan i uwzględnić już istniejącą pracę.

## 2. Mapa kamieni milowych

| Etap | Rezultat | Bramka | Status |
|---|---|---|---|
| M0 — Fundament | Uruchamialny projekt, testy, kamera i próbka grafiki 2.5D | Import, uruchomienie, A15 | DONE |
| M1 — Jednostki | 20 indywidualnych postaci sterowanych jak w RTS | A01–A02 | DONE |
| M2 — Formacje | Oddział 8 osób porusza się i formuje rzeczywiste szyki | A03–A04 (test postaw, retest w M4) | DONE |
| M3 — Gospodarka | Budowanie, praca, fizyczne dostawy i trzy łańcuchy produkcji | A05–A07 | IN_PROGRESS |
| M4 — RPG i walka | Zadanie u sąsiada, handel, mobilizacja i starcie | A08–A10 | TODO |
| M5 — Integracja | Grywalna pętla dwóch osad, czas i zapis | A11–A12, A14 | TODO |
| M6 — Walidacja | Benchmark 50/200, balans, regresje | A13, ponownie A01–A15 | TODO |
| M7 — Rozbudowa | Otwarty świat, dodatkowe kulturowe treści i systemy | Osobna specyfikacja i zgoda | Nieuruchomiony |

**Ścieżka główna:** M0 → M1 → M2 → M3 → M4 → M5 → M6.  
**Pierwsze zadanie:** `M0-01`.  
**Pierwszy grywalny vertical slice:** M5.  
**MVP zwalidowane do rozbudowy:** M6, po przejściu wszystkich bramek.  
Nie ustalono terminów ani budżetu; nie należy traktować liczby zadań jako oszacowania czasu pracy.

## 3. M0 — Fundament i kierunek techniczno-artystyczny

Źródła: TDD §1–3, §6, §14, §17–18; GDD §12, §15.2.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M0-01 | P0 | Inwentaryzacja repozytorium i minimalny projekt; sprawdzenie Godot, Git, konfiguracji i ignorowanych plików; `main.tscn` z terenem, kamerą i światłem oraz smoke test | — | Zidentyfikowany katalog projektu i build Godot; brak drugiego projektu wewnątrz istniejącego; import i uruchomienie sceny; raport testu i ewentualnych blockerów | DONE |
| M0-02 | P0 | Runner testów headless i fixtures | M0-01 | `tests/run_tests.gd` lub istniejący runner: sztucznie niezaliczona asercja daje niezerowy kod wyjścia, poprawiona daje 0; bez nowych zależności | DONE |
| M0-03 | P0 | Kamera RTS, zoom, granice mapy i prototyp picking | M0-01, M0-02 | Przesuwanie i zoom kamery ortograficznej; wskazywanie terenu nie działa przez UI; ręczny scenariusz i testy obliczeń | DONE |
| M0-04 | P0 | Scena referencyjna 2.5D: teren z wysokością, sprite, budynek, cień, zasłanianie i wizualny marker selekcji | M0-03 | A15: czytelność przy min./średnim/maks. roboczym zoomie; screenshoty i parametry renderingu; marker to próbka, nie pełny system selekcji | DONE |
| M0-05 | P1 | Walidacja fundamentu i dokumentacja uruchomienia | M0-02, M0-04 | Import, smoke test, test runner i A15 zaliczone; zanotowana konfiguracja sprzętu, wersji i renderera, instrukcja F5/headless | DONE |

**Granica etapu:** żadnego pełnego systemu postaci, formacji, AI, ekonomii, questów ani zapisu. `M0-01` nie obejmuje całego M0. Renderer Forward+ i technika sprite'ów są hipotezami do walidacji, nie wynikami pomiaru.

## 4. M1 — Postacie, sterowanie i nawigacja

Źródła: TDD §4–8, §16–17; GDD §6. Wymaga bramki M0.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M1-01 | P0 | Minimalny `WorldState`, `GameSession`, trwałe ID i rejestr postaci | M0 | Utworzenie/usunięcie postaci z unikatowymi ID; ponowne utworzenie nie używa starego ID; widok 3D odtwarza stan, nie jest jego źródłem | DONE |
| M1-02 | P0 | Zegar i runner symulacji, kolejka `Command`, walidacja | M1-01 | Krok roboczo 30 Hz; rozkazy FIFO, jawne odrzucenie nieprawidłowego ID/właściciela; test kroków niezależny od renderowania; kontrakt pauzy/tempa przygotowany | DONE |
| M1-03 | P0 | Selekcja RTS i grupy kontrolne | M1-01, M0-03 | Klik, prostokąt, Shift, Ctrl+1 i 1; selekcja oparta na ID; brak wyboru przez UI i martwych/nieuprawnionych jednostek | DONE |
| M1-04 | P0 | Siatka nawigacji XZ, footprinty przeszkód, `AStarGrid2D` i budżet tras | M1-01, M1-02 | Trasa omija przeszkodę; cel zablokowany zwraca jawny wynik; ograniczona kolejka zapytań i aktualizacja zajętych pól | DONE |
| M1-05 | P0 | Ruch ciągły, omijanie lokalne, dotarcie i rozwiązanie zatorów | M1-04 | Jednostki bez teleportacji osiągają wykonalne cele; niewykonalne rozkazy kończą się kodem błędu; powtarzalny test wąskiego przejścia | DONE |
| M1-06 | P0 | PPM, Shift+PPM, stop/hold i wizualizacja celów rozkazów | M1-02, M1-03, M1-05 | Grupowy marsz do kolejnych celów; zastąpienie kolejki i zatrzymanie działają zgodnie z kontraktem; UI nie mutuje świata bezpośrednio | DONE |
| M1-07 | P1 | Scenariusz 20 jednostek i wstępny profil ruchu 50/200 | M1-06 | A01 i A02; zapisane metryki czasu kroków, opóźnienia rozkazów, kolejki ścieżek i zatorów; profil bez gospodarki nie zalicza A13 | DONE |

**Granica etapu:** nie tworzyć oddziału z grupy kontrolnej. Wspólny model postaci jest minimalny; rozbudowane cechy i rozwój zawodowy dopiero wtedy, gdy są używane.

## 5. M2 — Oddziały, formacje i minimalny ekwipunek

Źródła: TDD §5, §9, §11; GDD §9. Wymaga bramki M1.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M2-01 | P0 | Definicje przedmiotów, sloty wyposażenia i minimalny `InventorySystem` | M1 | Tarcza i broń drzewcowa to rzeczywiste przedmioty; wyposażanie przez jeden system, nie tworzy ani nie gubi sztuk; odmowa konfliktu slotów | DONE |
| M2-02 | P0 | Trwałe oddziały, członkostwo i rozkazy grupowe | M2-01 | Jedna postać należy najwyżej do jednego oddziału; zmiana składu zachowuje ID; grupa kontrolna pozostaje osobnym pojęciem | DONE |
| M2-03 | P0 | Geometria slotów, front, podgląd i przydział pozycji | M2-02 | Linia i kolumna z unikatowymi slotami, poprawny obrót, niepełne rzędy wycentrowane; test n=1,2,7,8,24 | DONE |
| M2-04 | P0 | Marsz w szyku, spójność, przejście w luźny marsz, przegrupowanie | M2-03 | Oddział 8 osób pokonuje przewężenie i odtwarza szyk; `formed` przy cohesion >0,8, opuszczenie przy <0,6 według TDD; brak wymuszania slotów poza mapą | DONE |
| M2-05 | P0 | Mur tarcz i stacjonarna postawa broni drzewcowej | M2-04 | Obsadzony wymaganym sprzętem front, gotowość i kierunek; odmowa bez wyposażenia; ruch/utrata warunku wyłącza efekt postawy; test syntetycznego celu | DONE |
| M2-06 | P1 | Panel oddziału, rozkazy formacji i retest | M2-05 | Gracz może wybrać szyk, skierować oddział i przegrupować go bez debug konsoli; A03–A04; widoczne powody odmowy | DONE |

**Granica etapu:** pełne piki, kawaleria, kliny i zaawansowane szarże w backlogu. W M2 sprawdzamy kontrakt gotowości do obrony; faktyczne skutki trafień i strat w M4. Minimalny InventorySystem rozwijamy w M3, bez równoległego drugiego właściciela zapasów.

## 6. M3 — Budownictwo, ekonomia i logistyka

**Aktualizacja 2026-12-13.** [INTEGRATION.md](INTEGRATION.md) §2 zawiera rejestr D01–D18. Poniższe powiązania określają zakres przeglądu. Statusy DONE dotyczą wyłącznie funkcji sprawdzonych w chwili zamknięcia zadania.

- M3-04 i M3-05 korzystają z STR oraz lokalnych przydziałów. M3-05 potwierdza równoczesny transport. Wspólne naliczanie pracy i odzysk mistrzowski wymagają osobnych testów PRD-T05–06.
- M3-06 potwierdza produkcję i samozaopatrzenie. W M3-07 zachować oba towary oraz recepturę tartaku zgodnie z TDD §11.1.
- M3-08 zachowuje A06. M3-09 korzysta z drewna i węgla drzewnego. Przed wprowadzeniem zaawansowanych receptur ocenić wydzielenie minimalnej biegłości z M4-01. Nie dodawać zależności M3 od całego M4-01, który już wymaga M3. Progi receptur pozostają otwarte.

Źródła: TDD §8, §10–11, §16; GDD §7–8, §15.1. Wymaga bramki M2.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M3-01 | P0 | Rozszerzenie InventorySystem: lokalne magazyny, pojemność, rezerwacje i atomowe transfery | M2 | Dwie rezerwacje ostatniej sztuki: jedna wygrywa; brak ujemnego dostępnego stanu i przekroczonej pojemności; księga jawnych źródeł/ujść i testy bilansu | DONE |
| M3-02 | P0 | Definicje budynków, footprinty, wejścia i plany budowy | M3-01 | Podgląd bez mutacji; odmowa budowy na zajętym polu, poza mapą lub bez wejścia; zatwierdzony plan tworzy bufor materiałów i blokuje teren | DONE |
| M3-03 | P0 | Profesje, przydział pracy, FSM i scheduler zadań | M3-01 | Jedno aktywne zajęcie na postać; przydzielony pracownik dociera do stanowiska; bezpośredni rozkaz przerywa lub odracza pracę zgodnie z kontraktem. Indeks przydziałów według miejsca pracy | DONE |
| M3-04 | P0 | Fizyczna logistyka: rezerwuj, idź, pobierz, przenieś, oddaj | M3-01, M3-03 | Towar znajduje się w źródle, ekwipunku lub celu, nigdy w dwóch miejscach naraz; pełny cel, anulowanie, brak trasy i utrata celu obsłużone bez duplikacji. STR i transport lokalny według ECO-T01–05 | DONE |
| M3-05 | P0 | Praca budowniczego, ukończenie i anulowanie budowy | M3-02, M3-04 | A05: bez dostawy i pracy brak ukończenia; zużycie materiałów przy ukończeniu; przed ukończeniem fizyczny odzysk, zwolnienie footprintu. ECO-T06–07, budowniczowie dostarczają przed pracą i współdzielą zapotrzebowanie | DONE |
| M3-06 | P0 | `ProductionSystem`, definicje receptur i węzły zasobów | M3-03, M3-04 | Rezerwacja wejść i pojemności wyjścia razem; rzeczywisty pracownik nalicza postęp; przerwanie zwalnia rezerwacje; surowiec źródłowy rozliczony. ECO-T08–09, samozaopatrzenie przy braku przypisanego tragarza | DONE |
| M3-07 | P0 | Łańcuch drewna: drwal → drewno → tartak → deski | M3-05, M3-06 | PRD-T01. Rozpocząć bez drewna i desek w magazynie. Pozyskać drewno, zasilić tartak, dostarczyć deski i ukończyć budowę. Zweryfikować osobne bilanse, ECO-T08–10 oraz A05. | DONE |
| M3-08 | P0 | Łańcuch żywności: pole → zboże → młyn → mąka → piekarnia → chleb | M3-05, M3-06 | A06: co najmniej trzy kompletne cykle po przydziale pracy i transportu; jawne wejścia/wyjścia i transport do magazynu. Sprawdzić ECO-T08–09 w młynie i piekarni | DONE |
| M3-09 | P0 | Łańcuch metalurgii: kopalnia, węglarz, huta, kuźnia | M3-06, M3-07 | Ruda i węgiel drzewny → żelazo, następnie włócznia z drewnem; półprodukty i uzbrojenie w fizycznych zapasach | DONE |
| M3-10 | P0 | Podstawowe potrzeby, konsumpcja chleba, odpoczynek i chata | M3-03, M3-08 | Konsumpcja rozliczana jako ujście; pracownik pobiera żywność, zmienia zajęcie i wraca do pracy; brak darmowego odtworzenia zapasów | DONE |
| M3-11 | P1 | UI budowy, zawodów, receptur, priorytetów i docelowych zapasów | M3-05, M3-07, M3-08, M3-09, M3-10 | Wybór profesji i przydział PPM lub przez panel budynku. Bez konsoli można zbudować i uruchomić łańcuchy; panel pokazuje prawdziwe zapasy, rezerwacje i przyczynę przestoju | DONE |
| M3-12 | P1 | Testy integralności, wczesny profil 50/200 i bramka gospodarki | M3-11 | A05–A07; testy wyczerpania zasobu, anulowania, pełnego celu, zniszczenia celu i konkurencji zadań; profil autonomicznej pracy zapisany, ale A13 pozostaje w M6 | TODO |

**Granica etapu:** brak abstrakcyjnego globalnego magazynu. Na tym etapie licznik towarów jest sumą zapasów, nie alternatywną ścieżką wydawania. Pełne receptury tarcz, mieczy, łuków i pancerzy poza podstawowym MVP. Szczegóły receptur w GDD §8.5.

## 7. M4 — RPG, mobilizacja i walka

Źródła: TDD §8–9, §11–12; GDD §9–11. Wymaga bramki M3.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M4-01 | P0 | Atrybuty postaci, zdrowie, podstawowe doświadczenie, drużyna RPG i NPC | M3 | Bohater i towarzysze korzystają ze wspólnego modelu postaci; doświadczenie naliczane za faktyczne działania, definicje balansu poza logiką | TODO |
| M4-02 | P0 | Punkt handlowy, zapasy sprzedawcy, ceny i waluta | M3, M4-01 | Handel atomowo rozlicza zapas, miejsce i walutę; błędna lub powtórzona transakcja nie powoduje duplikacji | TODO |
| M4-03 | P0 | Dialog i `QuestSystem`: dostawa chleba do sąsiada | M4-02 | A08: rozmowa, warunek faktycznej dostawy, jednorazowa nagroda; NPC i punkt handlu w testowym miejscu na aktywnej mapie | TODO |
| M4-04 | P0 | Mobilizacja, demobilizacja, przydział sprzętu i powrót do profesji | M4-01, M3-12 | A09: 4 osadników zmienia rolę, zachowuje ID, pobiera fizyczne wyposażenie; przerwane dostawy rozliczone; demobilizacja przywraca pracę | TODO |
| M4-05 | P0 | Atak, zasięg, obrażenia, pancerz, kierunek trafienia, wrogie AI | M4-04, M2-05 | Prawidłowa walka w czasie rzeczywistym; tarcze chronią w wymaganej postawie i kierunku; porównanie ataku frontalnego i z boku; retest A04 z obrażeniami | TODO |
| M4-06 | P0 | Morale, odwrót, śmierć, łup i skutki gospodarcze | M4-05 | A10: śmierć zwalnia zadania i rezerwacje, aktualizuje populację i szyk, sprzęt i ładunek rozliczane; przegrane starcie ma jawny rezultat | TODO |
| M4-07 | P1 | Interfejs postaci, dialogu, zadania, handlu, ekwipunku i walki | M4-03, M4-04, M4-06 | Wszystkie operacje dostępne bez debug konsoli; informacja o błędach, stanie zadania, zdrowiu i morale | TODO |
| M4-08 | P1 | Test zintegrowanego scenariusza RPG i walki | M4-07 | A08–A10 i ponownie A04; nagroda dokładnie raz, demobilizacja po starciu, test śmierci tragarza w trakcie dostawy | TODO |

**Granica etapu:** jeden kompletny wątek testowy, prosty obóz przeciwników i ograniczona progresja. Żadnej rozbudowanej kampanii, drzew talentów, kawalerii, zaawansowanej dyplomacji ani generowania świata.

## 8. M5 — Integracja, czas i zapis gry

Źródła: TDD §4, §13, §15; GDD §5, §14–15. Wymaga bramki M4.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M5-01 | P0 | Dwie osady na jednej aktywnej mapie: przypisania, właściciele, punkty handlu, połączenia i obóz | M4 | Postacie, budynki, zapasy i zadania mają prawidłowe identyfikatory oraz przynależność; drużyna dociera do sąsiada bez zmiany trybu gry; gospodarka macierzysta nadal działa | TODO |
| M5-02 | P0 | Nowa gra i kompletne dane scenariusza MVP | M5-01 | Bohater, dwóch towarzyszy, 12 osadników, magazyn, chata i zapasy startowe wg GDD; 10–12 archetypów budynków, trzy łańcuchy, zadanie i przeciwnicy; możliwy start bez debug menu | TODO |
| M5-03 | P0 | Integracja pauzy i tempa 1×, 2×, 4× we wszystkich systemach | M5-02, M1-02 | A11: pauza zatrzymuje tick, ruch, produkcję i walkę, ale nie UI/kamerę; rozkazy czekają na wznowienie; 1× i 4× dają zgodny stan po równej liczbie kroków w kontrolowanym teście | TODO |
| M5-04 | P0 | Wersjonowany snapshot JSON, walidacja i bezpieczny zapis | M5-03 | Zapis stanu postaci, obiektów, RNG, rozkazów, produkcji, rezerwacji i zadań; atomowa publikacja pliku z backupem zgodnie z TDD; brak zależności od węzłów sceny | TODO |
| M5-05 | P0 | Odczyt zapisu, rekonstrukcja sesji i regresje | M5-04 | A12: odczyt w trakcie transportu i produkcji, wykonanie dostawy dokładnie raz; dwukrotny odczyt nie mnoży węzłów; uszkodzony lub nieobsługiwany snapshot nie niszczy aktywnej sesji | TODO |
| M5-06 | P1 | UI nowej gry, czasu, zapisu/odczytu oraz podstawowy onboarding i komunikat porażki | M5-02, M5-03, M5-05 | Użytkownik samodzielnie rozpoczyna grę, wydaje polecenia, zapisuje i wczytuje; brak konieczności użycia edytora lub konsoli po uruchomieniu sceny | TODO |
| M5-07 | P1 | Pierwszy vertical slice i playtest od początku do końca | M5-06 | A11–A12 i A14: produkcja chleba → zadanie/handel → włócznie → oddział → starcie → powrót; raport playtestu, zatory i problemy UX zapisane | TODO |

**Granica etapu:** pełny MVP odbywa się na jednej mapie, bez streamingu chunków i symulacji odległych regionów. Docelowy otwarty świat pozostaje wymaganiem produktu, ale nie jest warunkiem implementacji streamingu w prototypie.

## 9. M6 — Wydajność, balans i gotowość MVP

Źródła: TDD §16–17; GDD §17–18. Wymaga bramki M5.

| ID | Priorytet | Zadanie | Zależności | Kryterium akceptacji | Status |
|---|---|---|---|---|---|
| M6-01 | P0 | Instrumentacja i reprezentatywne fixtures 50/200 autonomicznych postaci | M5 | 50/200 rzeczywistych postaci z pracą, transportem, budynkami, ruchem (co najmniej 40% w reprezentatywnej fazie); test rozkazu 20 jednostek i przewężenia; debug HUD/metadane profilu | TODO |
| M6-02 | P0 | Benchmark bazowy CPU/GPU, 1× i 4× | M6-01 | Pomiar na zdefiniowanym sprzęcie i buildzie wg TDD §16.1; wyniki w `docs/benchmarks/`, odrębne pomiary headless i desktop; rzeczywiste wartości vs cele | TODO |
| M6-03 | P0 | Optymalizacja zmierzonych wąskich gardeł i retest | M6-02 | Poprawa udokumentowana tym samym scenariuszem; brak regresji w zachowaniu i integralności; niespełnione cele pozostają jawnie zablokowaną bramką lub wymagają uzgodnionej zmiany celu | TODO |
| M6-04 | P1 | Kalibracja ekonomii, tempa, walki i dostępności zasobów | M5-07 | Pełna pętla możliwa bez sztucznego nadawania towarów; wyniki pierwszego chleba, przestojów, mobilizacji i walki odnotowane; balans zmieniany w danych | TODO |
| M6-05 | P1 | Użyteczność, czytelność 2.5D, dwie próbki kulturowe i podstawowe audio | M6-03, M6-04 | Ponowny A15 przy różnych zoomach; czytelne postacie i rozkazy; próbki Wessex i Rohan jako własne, legalne assety; poprawki UI nie zmieniają kontraktów domeny | TODO |
| M6-06 | P0 | Pełna regresja A01–A15, desktopowy build MVP i raport końcowy | M6-03, M6-04, M6-05 | Każde Axx ma wynik i dowód; benchmark A13 spełnia uzgodnione progi; build uruchamia się i pozwala przejść A14; jawna lista znanych problemów oraz decyzja go/no-go | TODO |

### 9.1. Cele benchmarku (TDD §16.1)

| Metryka | 50 postaci | 200 postaci |
|---|---:|---:|
| Średni FPS, 1× | ≥ 60 | ≥ 60 |
| p95 czasu klatki | ≤ 20 ms | ≤ 25 ms |
| p95 kroku symulacji | ≤ 2 ms | ≤ 4 ms |
| Rozpoczęcie ruchu ostatniej jednostki z grupy 20, bez blokad | ≤ 250 ms | ≤ 500 ms |
| Postęp zegara przy 4× | ≥ 95% oczekiwanego | ≥ 95% oczekiwanego |
| Błędy integralności zapasów | 0 | 0 |

To cele robocze, nie zmierzone rezultaty. Rozgrzewka 30 s i pomiar 120 s dla każdego tempa; 1080p i ustawienia uzgodnione w M0. Raportować p50/p95/p99 czasu klatek i kroków, ścieżki/s, długość kolejki i nieudane trasy, sprzęt, wersję Godot, seed, ustawienia, build i commit. Nie wolno zastąpić testu autonomicznej populacji testem 200 nieruchomych sprite'ów.

## 10. M7 — Backlog po MVP

Zadania poniżej są propozycjami do priorytetyzacji po M6, nie poleceniami implementacji. Każde wymaga doprecyzowania zakresu, zależności i własnych kryteriów akceptacji w osobnej iteracji GDD/TDD.

| ID | Priorytet | Obszar | Warunek rozpoczęcia / oczekiwany efekt |
|---|---|---|---|
| M7-01 | P2 | Otwarty świat i streaming regionów, LOD symulacji | M6 + zgoda; trwały stan osad podczas oddalenia i ponownego wejścia, test bilansu towarów i czasu |
| M7-02 | P2 | Rozwinięcie obu kultur, frakcje i reputacja | M6 + zgoda; zróżnicowana treść i własna identyfikacja wizualna przy wspólnych systemach |
| M7-03 | P2 | Dalsze łańcuchy produkcyjne, transport wozami, karawany | M6 + zgoda; zachowanie fizycznych zapasów w skali świata |
| M7-04 | P2 | Kawaleria, pełne piki, kliny i formacje mieszane | M6 + zgoda; test spójności, kolizji, warunków szarży i kontrformacji |
| M7-05 | P2 | Towarzysze, rozwój RPG, rozbudowane zadania i dialogi | M6 + zgoda; konsekwencje wyborów, progresja i trwałość stanu |
| M7-06 | P2 | Rytuały, zjawiska nadnaturalne i low fantasy | M6 + zgoda; ustalenie granic magii przed implementacją |
| M7-07 | P2 | Pory roku, pogoda, społeczeństwo i zarządcy | M6 + zgoda; wpływ na gospodarkę bez nadmiernego mikrozarządzania |
| M7-08 | P2 | Produkcja docelowych assetów, animacji i audio | M6 + zgoda; spójna biblioteka assetów zgodna z osobnym ART_DIRECTION.md i testami czytelności |

### 10.1. Decyzje domenowe i zależności

Wszystkie pozycje poniżej oczekują na wdrożenie lub weryfikację w nowym modelu. Poza korektą D03 w M3-07 nie zmieniają harmonogramu ani bramek. Etapy A–H z INTEGRATION §4 są propozycją kolejności.

| Decyzja | Specyfikacja | Zakres i warunek sprawdzenia |
|---|---|---|
| D01–D02 | ECO-A01–02 | Pojazdy i cztery polityki magazynowe. Zachować bilans po zmianie przydziału lub odmowie przyjęcia. |
| D03 | PRD-01 | Drewno i deski jako odrębne towary w M3-07. Katalog paliw i dopuszczenie węgla kamiennego w poszczególnych recepturach sprawdzić osobno. |
| D04–D06 | PRD-02, BLD-01–04, BLD-08–09 | Standardy materiałowe, estetyka, modernizacje i dobudówki. Zachować ID i zapasy. |
| D07–D08 | ECO-A07, ECO-A03 | Dieta do poziomu 6 i zgoda na dystrybucję do konsumpcji. Ustalić sposób obsługi dostaw w drodze. |
| D09–D12 | BLD-05–07, CHR-A07, ECO-A05 | Stragany, sprzedaż w warsztacie, karczmy i fizyczne zaopatrzenie gospodarstw. |
| D13–D15 | CHR-A01–04, PRD-06 | Tempo i jakość, EXP, nauczyciel od 50, praca zespołowa i oszczędność materiałowa. Jeden wynik na cykl. |
| D16–D17 | CHR-A05, PRD-03–04 | Osobne biegłości kowala i płatnerza. Sprawdzić kwalifikacje oraz powód przestoju według PRD-T03–04 i PRD-T07. |
| D18 | RPG-01–04 | Zamówienia specjalne od 75 i po spełnieniu wymagań receptury. Zapisać indywidualne premie bez ponownego losowania. |

## 11. Rejestr kryteriów akceptacji

Kryteria są skrótem GDD §15.2 i TDD §17.2. Testy poszczególnych zadań nie zastępują bramki całego etapu.

| Kryterium | Pierwsza pełna walidacja | Dowód wymagany | Wynik |
|---|---|---|---|
| A01 — Sterowanie | M1-07 | Testy ID/rozkazów, ręczna selekcja 20 jednostek, grupy i kolejka | PASS · [M1-07](docs/benchmarks/m1-07.md) |
| A02 — Nawigacja | M1-07 | Test przeszkody, przewężenia, braku trasy i dotarcia | PASS · [M1-07](docs/benchmarks/m1-07.md) |
| A03 — Formacje | M2-06 | Test 8 osób, sloty, obrót, marsz i przegrupowanie | PASS · squad_passage, panel_eight |
| A04 — Wyposażenie | M2-06; retest M4-05/08 | Próby z/bez sprzętu; utrata warunku; kierunkowe skutki trafienia | PASS M2 · stance_tests, panel_creation, panel_eight. Obrażenia do retestu M4 |
| A05 — Budowa | M3-12 | Fizyczna dostawa, praca, ukończenie, anulowanie | Zaliczone w M3-05, retest w M3-12 |
| A06 — Produkcja | M3-12 | Co najmniej trzy pełne cykle chleba i bilans | Niewykonane |
| A07 — Integralność towarów | M3-12 | Konkurencja o zapas, pełny cel, anulowanie, zniszczenie celu | Niewykonane |
| A08 — RPG i handel | M4-08 | Dostawa do sąsiada, NPC, jednorazowa nagroda | Niewykonane |
| A09 — Mobilizacja | M4-08 | Cztery osoby, ID, wyposażenie, powrót do zawodu | Niewykonane |
| A10 — Walka | M4-08 | Starcie, śmierć, morale, łup, zwolnienie pracy | Niewykonane |
| A11 — Symulacja równoległa | M5-07 | Wyprawa, produkcja w domu, pauza, równoważność kroków przy różnych tempach | Niewykonane |
| A12 — Zapis | M5-07 | Snapshot w trakcie dostawy, wczytanie, błędny plik, brak duplikacji | Niewykonane |
| A13 — Skalowanie | M6-06 | Raport benchmarków 50/200 i spełnienie uzgodnionych progów | Niewykonane |
| A14 — Pełna pętla | M5-07 | Ręczny playtest bez konsoli | Niewykonane |
| A15 — 2.5D | M0-05 | Screenshoty i ręczny test kilku zoomów | PASS · [walidacja M0-05](README.md) i [kadry](docs/art/a15/review.md) |

W M6-06 powtórzyć A01–A15. Rejestr aktualizować o najnowszy wynik i ścieżkę dowodu. Wyniki dopuszczalne: `PASS`, `FAIL`, `Niewykonane`. Wyniku headless nie przedstawiać jako testu grafiki/FPS; zrzut ekranu nie jest dowodem wydajności symulacji.

## 12. Workflow pracy z Codex

### 12.1. Pierwsze polecenie

Otwórz repozytorium projektu w Codex, w którym znajdują się `GDD.md`, `TDD.md`, `AGENTS.md` i `ROADMAP.md`. Następnie przekaż:

```text
Przeczytaj AGENTS.md, ROADMAP.md oraz właściwe sekcje GDD.md i TDD.md.
Zrealizuj wyłącznie zadanie M0-01 zgodnie z TDD §18.1.
Najpierw sprawdź stan repozytorium, katalog project.godot i faktycznie dostępną wersję Godot.
Zachowaj istniejące zmiany. Nie twórz drugiego projektu wewnątrz istniejącego.
Dodaj lub uzupełnij minimalną uruchamialną scenę main.tscn z terenem,
kamerą ortograficzną i oświetleniem oraz prosty smoke test.
Wykonaj dostępny import i test uruchomienia. Jeżeli nie masz binarki lub GUI,
podaj dokładne instrukcje weryfikacji lokalnej i nie deklaruj nieuruchomionych testów jako zaliczonych.
Zaktualizuj właściwy status oraz dziennik postępu w ROADMAP.md na podstawie dowodów.
Nie implementuj M0-02 ani dalszych etapów. Nie wykonuj commitów i pushów bez mojej zgody.
Na końcu podaj sposób uruchomienia, zmienione pliki, wyniki testów i blokery.
```

### 12.2. Kolejne sesje

```text
Przeczytaj AGENTS.md i aktualny ROADMAP.md oraz sekcje GDD/TDD dotyczące zadania <ID>.
Zweryfikuj zależności i stan poprzednich testów w repozytorium.
Wykonaj wyłącznie <ID>, przetestuj i zaktualizuj status na podstawie dowodów.
Jeżeli brakuje wymaganej walidacji poprzedniego zadania, zgłoś ją i nie omijaj bramki.
Zakończ raportem i rekomendacją jednego następnego kroku.
```

Przykład weryfikacji (dostosować binarkę i ścieżkę projektu; runner dopiero od M0-02):

```sh
godot --version
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path .
```

Właściciel wykonuje testy ręczne w Godot, kiedy agent nie ma GUI, i przekazuje rezultat. Status `DONE` można nadać dopiero po uzyskaniu wymaganych dowodów, a nie po samym wygenerowaniu skryptów.

## 13. Dziennik postępu

| Data | ID | Status | Dowody / zmiany / blokery | Następny krok |
|---|---|---|---|---|
| 2026-12-12 | DOC-01 | DONE (dokumentacja) | Utworzono roadmapę na podstawie GDD/TDD/AGENTS v0.1. Nie sprawdzono repozytorium ani nie uruchomiono silnika. | M0-01 |
| 2026-12-12 | M0-01 | DONE | Jeden projekt w `marchia/` względem Git. Uzupełniono `.gitignore` i ustawiono `scenes/main/main.tscn` jako scenę startową (F5). Godot `X:\godot\Godot_v4.8-stable_win64_console.exe` (`4.8.stable.official.6b1d9928d`), z katalogu projektu `--headless --path .` z opcjami kolejno `--import`, `--quit-after 5`, `--script res://tests/smoke_main.gd` → 0/0/0. Import powtórzono poza piaskownicą po błędzie zapisu. Test z wymuszoną perspektywą → 1 zgodnie z oczekiwaniem. Sprawdzono kadr terenu, brył i cieni w Forward+ / D3D12 (RTX 4090). Lokalne logi i podgląd w `.godot/m0-01-*`. A15 pozostaje do M0-04. Bez commita. | M0-02 |
| 2026-12-12 | M0-02 | DONE | Godot 4.8, import headless 0. Runner `--headless --path . --script res://tests/run_tests.gd` tworzy nową scenę dla każdego testu (seed 42). Celowo błędne oczekiwanie projekcji → kod 1, pozostałe dwa testy przeszły. Po przywróceniu asercji runner i `tests/smoke_main.gd` → 3/3, kod 0. Logi lokalne `.godot/m0-02-*.log`. Bez nowych zależności i commita. | M0-03 |
| 2026-12-12 | M0-03 | DONE | Kamera RTS, ograniczenie środka widoku do terenu, wskazywanie XZ. Godot 4.8, import 0, run_tests.gd 6/6, smoke_main.gd 3/3, sprawdzono kadr Forward+ (.godot/m0-03-*). Scenariusz do ręcznego powtórzenia po F5 — WASD do granic, kółko 20–60 m, LPM/PPM na gruncie pokazuje XZ, poza planszą czyści odczyt, nad panelem klik i scroll nie zmieniają odczytu ani zoomu. Wejście myszy sprawdzono syntetycznie, bez ręcznego playtestu. | M0-04 |
| 2026-12-12 | M0-04 | DONE | Osobna scena art_reference.tscn (F6), [ocena A15 i siedem kadrów](docs/art/a15/review.md). Godot 4.8, import i start 0, runner 6/6, smoke 3/3, render 0. Techniczny przegląd 20/40/60 m wykonany. Widoczny poślizg dwuklatkowego chodu. Akceptacja stylu pozostaje otwarta. | M0-05 |
| 2026-12-12 | M0-05 | DONE | [Uruchomienie i konfiguracja](README.md). Import i oba tryby startu 0, smoke 3/3, runner 6/6. A15 PASS po oględzinach trzech zoomów, 7/7 PNG zgodnych z M0-04. Akceptacja stylu osobno. Bez commita. | M1-01 |
| 2026-12-12 | M1-01 | DONE | WorldState, GameSession i WorldView. F5 pokazuje trzy nieruchome postacie. Import i render 0, run_tests.gd 10/10 (w tym ID, błędne dane, rekonstrukcja i reset), smoke_main.gd 3/3. Regresja A15 7/7 PNG zgodnych. Lokalne logi .godot/m1-01-*.log. ID obowiązują w obrębie świata. Bez zapisu na dysk i commita. | M1-02 |
| 2026-12-12 | M1-02 | DONE | SimulationRunner 30 Hz, limit 4 kroków, tempo 0/1/2/4, FIFO i ponowna walidacja grupy w ticku. Polecenie move trafia do kolejki postaci bez zmiany pozycji. Godot 4.8, import i start graficzny 0, run_tests.gd 16/16, smoke_main.gd 3/3. Logi .godot/m1-02-*.log. Sterowanie tempem tylko przez API. | M1-03 |
| 2026-12-12 | M1-03 | DONE | F5, LPM i prostokąt od 5 px, Shift przełącza, Ctrl+1–9 zapisuje ID, dwukrotne przywołanie do 400 ms centruje widok. Testy wejścia syntetyczne. Godot 4.8, import 0, runner 20/20, smoke 3/3, oględziny prostokąta i znaczników, A15 7/7 PNG zgodnych. Lokalne logi .godot/m1-03-*.log. A01 pozostaje otwarte. | M1-04 |
| 2026-12-13 | M1-04 | DONE | NavigationService, AStarGrid2D na 24 × 24 polach, blokady skał, aktualizacje zajętości i unieważnianie tras. Kolejka 256, do 4 zapytań na krok, roboczy budżet 1 ms sprawdzany po zapytaniu. Godot 4.8, import i start obu scen 0, runner 26/26, smoke 3/3. Testy obejmują obejście, zamknięcie przejścia, no_path, priorytet i pauzę. Logi .godot/m1-04-*.log. A02 czeka na ruch. | M1-05 |
| 2026-12-13 | M1-05 | DONE | MovementSystem, krok 30 Hz, promień 0,3 m, roboczo 2,4 m/s. Lokalne omijanie, rezerwacje przewężeń, dwa ponowienia, wyniki arrived/no_path/blocked. Godot 4.8, import i start 0, runner 32/32, smoke 3/3. Próby przejścia w obu kierunkach, blokady, zmiana trasy, pauza i grupa. Cztery klatki obejścia skał po podaniu polecenia z testu oraz logi w .godot/m1-05-*. PPM w M1-06, pełne A02 w M1-07. | M1-06 |
| 2026-12-13 | M1-06 | DONE | F5, PPM zastępuje marsz, Shift+PPM dodaje cel, X zatrzymuje, H utrzymuje pozycję. Znaczniki celów i podgląd kolejki. Godot 4.8, import 0, runner 35/35, smoke 3/3, graficzna próba marszu i H z aktywnym zegarem, A15 7/7 PNG zgodnych. Lokalne logi .godot/m1-06-*.log. Test trzech mieszkańców, A01–A02 pozostają do M1-07. | M1-07 |
| 2026-12-13 | M1-07 | DONE | [Scena 20, A01–A02 i profil ruchu](docs/benchmarks/m1-07.md). Godot 4.8, import 0, runner 37/37, smoke 3/3, 20/20 postaci przy obu celach. Profile 50/200 przy 1× i 4× bez końcowych blokad. A13 otwarte. | M2-01 |
| 2026-12-13 | M2-01 | DONE | ItemDef i trzy zasoby w resources/items, InventorySystem oraz stan plecaków i slotów. Godot 4.8, import i start 0, runner 41/41, smoke 3/3. Testy bilansu, konfliktów rąk, własności, pojemności i resetu w tests/inventory_tests.gd. Robocze masy i limity stosów. Sprzęt inicjalizowany przez scenariusz, bez panelu. Usunięcie postaci z przedmiotami zablokowane do czasu obsługi odzysku. Logi .godot/m2-01-*.log. | M2-02 |
| 2026-12-13 | M2-02 | DONE | Oddziały w WorldState, FormationSystem i submit_squad. Pierwszy członek dowodzi, po odejściu zastępuje go pierwszy pozostały. Zmiana składu unieważnia oczekujący rozkaz przed przekazaniem postaciom. Testy członkostwa, pauzy i niezależności Ctrl+1 w tests/squad_tests.gd. Godot 4.8, import i start 0, runner 44/44, smoke 3/3. Bez panelu oddziałów. | M2-03 |
| 2026-12-13 | M2-03 | DONE | Linia i kolumna, rozstaw 1 m, przydział najbliższych wolnych pozycji według ID. F6 scenes/debug/formation_preview.tscn, mysz, Tab, R. Sprawdzono kadr linii, blokady terenu i obrót w testach dla n=1,2,7,8,24. Godot 4.8, import i start 0, runner 46/46, smoke 3/3. A03 otwarte. | M2-04 |
| 2026-12-13 | M2-04 | DONE | Marsz według najwolniejszego członka, luźne przejście i przegrupowanie. Test 8/8 przez korytarz szerokości 1 m, powrót spójności do 1,0, po zamknięciu przejścia no_path. Kontrola progów, pauzy, kolejki i hold w tests/formation_tests.gd. Godot 4.8, import i start bez błędów, runner 49/49, smoke 3/3. Sterowanie przez submit_squad, panel i A03 do M2-06. | M2-05 |
| 2026-12-13 | M2-05 | DONE | Mur tarcz i brace, wymagania wyposażenia frontu, kontrola kierunku i gotowości. F6 formation_preview.tscn, Tab zmienia szyk i pokazuje braki. Robocze wartości w resources/formations. Testy syntetyczne, wymiana przedmiotów, marsz i utrata spójności w tests/stance_tests.gd. Godot 4.8, import i obie sceny 0, runner 52/52, smoke 3/3. A04 do M2-06 i ponownie z obrażeniami w M4. | M2-06 |
| 2026-12-13 | M2-06 | DONE | F5 tworzenie oddziału z zaznaczenia. F6 scenes/debug/squad_eight.tscn, wybór szyku, R obrót, PPM ustawienie, Esc anulowanie, przegrupowanie. Sprawdzono cztery szyki, powrót członka, odmowę bez wyposażenia, pauzę i separację UI. Poprawiono przydział miejsc i lokalne omijanie zajętego szeregu. Godot 4.8, import i start 0, runner 54/54 headless i Forward+, smoke 3/3. Logi .godot/m2-06-*.log. A03 i A04 w zakresie M2 zaliczone, obrażenia do retestu w M4. | M3-01 |
| 2026-12-13 | M3-01 | DONE | InventorySystem, lokalne magazyny i filtry kategorii, rezerwacje wyjścia i pojemności, atomowe transfery, księga według typu i przyczyny. Deski z roboczą masą 1 i limitem stosu 100. tests/storage_tests.gd sprawdza ostatnią sztukę, odrzucanie pakietu, ponowienie transferu, sprzęt, pojemność i bilans. Godot 4.8, import i start 0, runner 58/58, smoke 3/3. Logi .godot/m3-01-*.log. Fizyczne dostawy w M3-04. | M3-02 |
| 2026-12-13 | M3-02 | DONE | F5 i B lub F6 w oknie gry z edytora, także F6 na scenes/debug/building_plans.tscn, Tab wybór, R obrót, LPM plan, Esc wyjście, B powrót. Chata i magazyn, roboczo 4 i 8 desek. Płaski teren, walidacja obrysu, postaci, wejść i połączeń z magazynem. Plan blokuje teren i tworzy pusty bufor bez pobrania materiałów. Godot 4.8, import i start 0, runner 63/63 headless i Forward+, smoke 3/3, tests/building_tests.gd, logi .godot/m3-02-f6-*.log. A05 otwarte. | M3-03 |
| 2026-12-13 | M3-03 | DONE | JobSystem, profesje budowniczego i tragarza, kolejka, dojście, praca i przerwania. F5, B, LPM na wolnym terenie, J zleca kontrolę ostatniego placu. Test trwa 150 ticków po dojściu, bez budowy i zużycia materiałów. Godot 4.8, import i start 0, runner 69/69 headless i Forward+, smoke 3/3. tests/job_tests.gd, logi .godot/m3-03-*.log. A05 otwarte. | M3-04 |
| 2026-12-13 | M3-04 | DONE | F5, B, LPM ustaw plan, T przydziel tragarza. Rezerwacja w magazynie, plecaku i buforze, fizyczne pobranie i dostawa, zwrot po przerwaniu, punkt odzysku po śmierci. Jeden magazyn startowy, nowy plecak na 4 deski. tests/logistics_tests.gd, dwa kursy po 4, testy pełnego celu, odcięcia trasy, konkurencji, anulowania i bilansu. Godot 4.8, import i start 0, runner 77/77 headless i Forward+, smoke 3/3. Logi .godot/m3-04-*.log. A05 otwarte. | M3-05 |
| 2026-12-13 | M3-04 | DONE | Rewizja LOG04, LOG-Z02–03. STR 10 i plecak 5 [P] zastępują plecak zawodowy. T przypisuje do ostatniego planu, Shift+T do magazynu. ECO-T01–05 w tests/economy_tests.gd, warsztaty testowe bez produkcji. Godot 4.8, import i start 0, 82/82 headless i Forward+, smoke 3/3. Logi .godot/m3-04-local-*.log. A05 otwarte. | M3-05 |
| 2026-12-13 | M3-05 | DONE | A05, ECO-T06–07. Równoległe kursy na jeden plac, rezerwacja kompletu, praca na miejscu, przerwanie i wznowienie, ukończenie oraz anulowanie z odzyskiem. F5 → B → LPM → K (zaznaczeni lub dwóch budowniczych), T dla tragarzy, Del anuluje ostatni otwarty plan, Shift+T zleca odbiór do magazynu. Roboczo 150/300 ticków pracy, jedno stanowisko konstrukcji. Godot 4.8, import i start 0, headless i Forward+ 88/88, smoke 3/3. tests/construction_tests.gd, logi .godot/m3-05-*.log. | M3-06 |
| 2026-12-13 | M3-06 | DONE | ProductionSystem, receptury obozu drwali i tartaku, współdzielone wyczerpywalne źródło, rezerwacje i atomowe rozliczenie. ECO-T08–10, przerwanie, pauza, zmiana źródła, odbiór i wznowienie. F6 w scenes/debug/production_lab.tscn, T zaopatrzenie, Shift+T odbiór, U zwolnienie. Gotowe zakłady, 3 drzewa i 6 kłód startowych. Godot 4.8, import i start 0, headless i Forward+ 95/95, smoke 3/3. tests/production_tests.gd, logi .godot/m3-06-*.log. A06–07 otwarte. | M3-07 |
| 2026-12-13 | M3-07 | DONE | F6 w scenes/debug/wood_chain.tscn. Pusty magazyn, gotowy obóz i tartak, plan chaty. PRD-T01, A05, ECO-T08–10. Przydziały myszą w pauzie i w trakcie pracy. 3 drzewa → 6 drewna → 12 desek, 4 zużyte i 8 w magazynie. Godot 4.8, import i start 0, headless i Forward+ 99/99, smoke 3/3. tests/wood_chain_tests.gd, logi .godot/m3-07-*.log. | M3-08 |
| 2026-12-13 | M3-11 | IN_PROGRESS | Dolny HUD według [UNIT_MANAGEMENT_DESIGN.md](UNIT_MANAGEMENT_DESIGN.md) i [BUILDING_MANAGEMENT_DESIGN.md](BUILDING_MANAGEMENT_DESIGN.md). LPM otwiera szczegóły. Wybranie profesji przed kliknięciem zleca pracę. Portrety, wyposażenie, ładunek, lokalne zapasy, przydziały personelu i podgląd produkcji. Potrzeby, poziomy umiejętności i zamieszkanie czekają na dane symulacji. Godot 4.8, tests/management_tests.gd, 103/103 headless i Forward+, smoke 3/3. Logi .godot/management-*.log. | M3-08 |
| 2026-12-13 | M3-11 | IN_PROGRESS | Zakładka Produkcja pozwala wstrzymać i wznowić cykl z zachowaniem postępu i rezerwacji oraz ustawić jeden z czterech priorytetów budynku. Sprawdzono kolejkę w pauzie i wznowienie bez nadrabiania czasu. Godot 4.8, 103/103 headless i w oknie. | Docelowe zapasy |
| 2026-12-13 | M3-11 | IN_PROGRESS | Docelowy zapas produktu ustawiany w panelu budynku. Próg dotyczy rozpoczęcia pełnej partii. Testy obejmują dwa tartaki, rezerwacje, przewóz, wznowienie po zużyciu i zmianę celu podczas pauzy. Godot 4.8, import OK, 105/105 headless i w oknie. | M3-08 |
| 2026-12-13 | M3-08 | DONE | A06, ECO-T08–09. Pole, młyn, piekarnia i studnia. Scena food_chain.tscn startuje z pustym magazynem. Testy potwierdziły 24 chleby i 10 wody w magazynie, samozaopatrzenie i dostawy tragarza w obu warsztatach, trzy układy mapy oraz zwrot wody po odwołaniu nosiwody. Godot 4.8, import OK, 110/110 headless i w oknie, smoke 3/3. | M3-09 |
| 2026-12-14 | M3-09 | DONE | Kopalnia, węglarnia, huta i kuźnia. Testy potwierdziły dostawę czterech włóczni, współdzielenie ostatniej partii złoża i odbiór przez tragarza magazynu. Godot 4.8, import OK, 126/126 headless i w oknie. | M3-10 |
| 2026-12-15 | M3-10 | DONE | Chleb z plecaka lub magazynu, rezerwacja i konsumpcja, przerwy w chacie i powrót do pracy. Scena needs.tscn. Godot 4.8, import OK, 132/132 headless i w oknie. | M3-11 |
| 2026-12-15 | M3-10 | DONE | Prywatne zapasy chat, pierwszeństwo domowego posiłku i automatyczne zaopatrzenie przez mieszkanki. Godot 4.8, import OK, 134/134 headless i w oknie. | M3-11 |
| 2026-12-13 | M3-11 | IN_PROGRESS | F5 uruchamia scenes/main/sandbox.tscn. 20 wolnych mieszkańców, 100 desek, wspólny las z 64 drzewami, panel dostępnych zapasów i prędkości. Test sandbox obejmuje obrót, plan w pauzie, budowę i wyrąb. Godot 4.8, import OK, 111/111 headless i w oknie, smoke 3/3. | Test swobodnej rozbudowy |
| 2026-12-14 | M3-11 | IN_PROGRESS | Bufory trzech cykli, bezpośrednia dostawa z pola do młyna, wybór między studnią a magazynem i spichlerz. Piekarnia zużywa 2 mąki i 1 wodę na chleb. Godot 4.8, import i 116/116 testów headless oraz w oknie, A06. | Test rozbudowy osady |
| 2026-12-14 | M3-11 | IN_PROGRESS | Przycisk ulepszenia chaty, magazynu i młyna do II. Prace wymagają dostaw i budowniczych. Sprawdzono anulowanie, zachowanie zapasów, 750 miejsc oraz wspólną pracę dwóch młynarzy. Godot 4.8, import i 120/120 headless oraz w oknie. | Ustalenie funkcji Chaty II |
| 2026-12-14 | M3-11 | IN_PROGRESS | Odbiór przy braku miejsca na partię. Tragarz ma pierwszeństwo, pracownik zastępuje zajętego tragarza. Sprawdzono spichlerz i dostawę bezpośrednią przy pełnym magazynie. Godot 4.8, 123/123 headless i w oknie. | Obserwacja dostaw w sandboxie |
| 2026-12-15 | M3-11 | DONE | Dostawy, rezerwacje, braki receptury, koszt i anulowanie zaznaczonej budowy. Testy myszy obejmują anulowanie w pauzie i zwrot ładunku, limity, priorytet i pauzę produkcji. Import Godot 4.8 i 138/138 headless oraz w oknie. | M3-12 |

Wzór wpisu po realizacji zadania (usunąć symbole zastępcze w nowym wpisie):

```text
Data: YYYY-MM-DD
ID: Mx-yy
Status: TODO / IN_PROGRESS / VERIFY / BLOCKED / DONE
Zmiany: ścieżki plików i krótki zakres
Testy: polecenie / scenariusz, wynik, odnośnik do logu lub screena
Axx: PASS / FAIL / Niewykonane (jeśli dotyczy)
Decyzje i ograniczenia: ...
Commit: hash, jeśli istnieje i został uzgodniony; inaczej brak
Następny krok: jeden ID lub konkretna czynność weryfikacyjna
```

## 14. Otwarte kwestie i ryzyka

| Kwestia | Moment rozstrzygnięcia | Zasada |
|---|---|---|
| Rzeczywista wersja/build Godot, renderer i sprzęt | M0-01/M0-05 | Sprawdzić lokalnie; nie zmieniać silnika ani renderera bez uzgodnienia |
| Pipeline pikseli, okluzja, orientacja sprite'ów, skala i zoom | M0-04 | Test A15, dokumentacja ustawień i screenshoty |
| Siatka nawigacji, lokalne omijanie i spójność formacji | M1–M2 | Najpierw testy ruchu i profil, dopiero potem zmiana backendu |
| Integralność zasobów i blokady zadań | M3–M5 | Testy rezerwacji, anulowań, śmierci i zapisów jako bramki |
| Skala świata i złożoność odległych osad | Po M6 | Nie implementować streamingu przed pełnym MVP |
| Wydajność 200 mieszkańców i cele FPS | M1/M3 wstępnie, M6 docelowo | Uzgodnić sprzęt i progi, raportować faktyczne wyniki |
| Nazwa, szczegóły kultur, magia, system progresji | GDD §19, przed odpowiednimi rozszerzeniami | Propozycje pozostają propozycjami; nie rozszerzać samodzielnie zakresu |

## 15. Historia dokumentu

- v0.1 (2026-12-12): pierwsza roadmapa wykonawcza M0–M7, zgodna z zakresem GDD/TDD i instrukcjami AGENTS. Podział na zadania, priorytety, zależności oraz workflow są propozycją organizacji pracy; nie wprowadzono dat wykonania ani zmian w zasadach gry.
