# AGENTS.md — Marchia

Instrukcje dla agentów programistycznych pracujących w repozytorium. Obowiązują w całym projekcie. Wersja 0.1, zgodna z `GDD.md` i `TDD.md` v0.1 (2026-12-12).

## 1. Cel i źródła prawdy

- Specyfikacje domenowe to [CHARACTER_DESIGN.md](CHARACTER_DESIGN.md) v0.3, [ECONOMY_DESIGN.md](ECONOMY_DESIGN.md) v0.2, [PRODUCTION_DESIGN.md](PRODUCTION_DESIGN.md), [BUILDING_DESIGN.md](BUILDING_DESIGN.md) i [RPG_DESIGN.md](RPG_DESIGN.md). [INTEGRATION.md](INTEGRATION.md) §2 mapuje decyzje D01–D18 na ich identyfikatory. Dla transportu obowiązują LOG-Z01–04 oraz LOG04. Zachowuj rozróżnienie decyzji [Z], propozycji [P] i kwestii otwartych.

- PRD-01 rozróżnia drewno (`wood`, dawniej `log`) i deski (`plank`). Tartak przetwarza drewno na deski. Przy migracji zachowaj zapasy, rezerwacje i bilans transakcji zgodnie z TDD §11.1. Zachowuj wyniki historyczne. Status [Z] nie przyspiesza rozszerzeń [DOC] do MVP.

- Marchia to jednoosobowe RPG / City Builder / taktyczny RTS (PC i single-player są roboczymi założeniami). Zachowaj równowagę 50% RPG / 50% City Builder, indywidualnych mieszkańców (docelowo 50–200), otwarty świat wielu osad, low fantasy o konwencjach Wessex i Rohan, pixel art 2.5D, bezpośrednie sterowanie RTS, fizyczne łańcuchy produkcyjne oraz rzeczywiste formacje wojskowe.
- `GDD.md` opisuje mechaniki, zakres MVP i kryteria A01–A15. Wymagania `[Z]` są decyzjami właściciela; `[P]` to robocze propozycje, `[MVP]` to zakres prototypu, `[Później]` to backlog. Nie zamieniaj propozycji w kanon. Nie kopiuj zawartości gier referencyjnych.
- `TDD.md` definiuje architekturę, kontrakty, niezmienniki, walidację i kolejność prac M0–M7. Jego wybory technologiczne podlegają walidacji. Jeżeli istnieje `ROADMAP.md`, używaj go do śledzenia postępu, a `ART_DIRECTION.md` do decyzji artystycznych. Nie zakładaj istnienia tych plików.
- Najnowsza jawna decyzja właściciela może zmienić dokumentację. Przy konflikcie z zatwierdzonym wymaganiem lub istotnej zmianie architektury wskaż konflikt, zaproponuj rozwiązanie i uzyskaj zgodę przed wdrożeniem tej zmiany. Kontynuuj niezależne, bezpieczne części zadania. Nie modyfikuj GDD/TDD po cichu, aby uzasadnić własny kod.

## 2. Sposób pracy

1. Sprawdź bieżący katalog, status Git, istniejące pliki, testy i lokalne instrukcje. Ustal faktyczny katalog `project.godot`; `res://` nie musi pokrywać się z katalogiem głównym Git.
2. Przed implementacją funkcjonalności przeczytaj właściwe sekcje GDD i TDD, aktualny kamień milowy i kryteria akceptacji. Przy drobnej poprawce wystarczy kontekst dotyczący zmiany. Nie czytaj całego repozytorium bez potrzeby.
3. Przy większym zadaniu przedstaw krótki plan i realizuj go w tej samej sesji. Wprowadzaj najmniejszą kompletną, testowalną zmianę zgodną z zakresem. Drobne odwracalne decyzje techniczne podejmuj samodzielnie i odnotuj istotne założenia.
4. Zaimplementuj funkcjonalność, sprawdź przypadki brzegowe i uruchom odpowiednie testy. Napraw regresje spowodowane przez własną zmianę. Przejrzyj diff przed zakończeniem.
5. Zatrzymaj się na granicy zadania. Nie wdrażaj kolejnego kamienia milowego, dużych refaktorów ani funkcji z backlogu tylko dlatego, że są opisane w dokumentacji.

Jeżeli potrzebujesz decyzji właściciela (zmiana mechaniki, zakresu MVP, silnika, renderera, zależności, formatu zapisów bez migracji lub nieodwracalna operacja), wyjaśnij konsekwencje i zaproponuj opcje. Nie pytaj o standardowe szczegóły implementacji, które da się rozstrzygnąć na podstawie kodu i dokumentacji.

## 3. Technologia i standard kodu

- Godot 4.8 (wersja podana przez właściciela); sprawdź dokładny build oraz ścieżkę binarki. Nie aktualizuj silnika ani nie zmieniaj renderera bez uzgodnienia. Wstępnie Forward+, GDScript 2.0, świat 3D i kamera ortograficzna.
- Używaj typowanego GDScript w logice domenowej i jawnych kontraktów metod. Pliki, metody i zmienne: `snake_case`; klasy i węzły: `PascalCase`; stałe: `UPPER_SNAKE_CASE`. Identyfikatory contentu i nazwy kodowe po angielsku; komunikacja z właścicielem i UI roboczo po polsku, teksty UI przez klucze tłumaczeń i `tr()`.
- Rozwijaj istniejące moduły, zamiast tworzyć ich duplikaty. Katalogi i klasy twórz dopiero, gdy mają zastosowanie. Stosuj małe, spójne klasy, kompozycję i jawne zależności. Nie wprowadzaj ECS, rozbudowanego DI, GDExtension, wielowątkowości ani pluginów na zapas.
- Wartości balansu, definicje postaci, przedmiotów, budynków, receptur, profesji i frakcji oddzielaj od logiki. Definicje contentu w Godot Resources (`.tres`), o ile TDD nie stanowi inaczej. Nie mutuj współdzielonych definicji w runtime. Nie umieszczaj sekretów w kodzie.

## 4. Nienaruszalne kontrakty implementacyjne

Szczegóły i wyjątki: odpowiednie sekcje TDD. Nie wdrażaj tych systemów wcześniej tylko dlatego, że są tu wymienione.

- **Stan i prezentacja:** `WorldState` jest autorytatywnym stanem gry. UI i widoki 3D nie zapisują bezpośrednio HP, zapasów, postępu ani pozycji logicznej; wysyłają polecenia i odczytują stan. `GameSession` konstruuje moduły. Każda encja ma trwałe, nieużywane ponownie ID; nie używaj nazwy Node jako ID. W zapisie nie przechowuj Node, RID ani Callable.
- **Czas:** jeden zegar symulacji, roboczo 30 Hz; wolniejsze systemy według harmonogramu TDD §4. Aktywna pauza zatrzymuje postęp świata, ale nie kamerę i UI. Rozkazy w pauzie trafiają do kolejki na wznowienie. Nie używaj czasu ściennego, osobnych Timerów postaci ani `_process(delta)` do produkcji; nie implementuj pauzy przez globalne `Engine.time_scale` lub `SceneTree.paused`.
- **Postacie i nawigacja:** mieszkaniec, żołnierz i towarzysz korzystają ze wspólnego modelu postaci. Zmiana zawodu, mobilizacja i demobilizacja zachowują tożsamość. Ścieżki roboczo `AStarGrid2D` na XZ; ograniczaj koszt zapytań i zapewnij jawny wynik braku trasy. Nie maskuj blokad teleportacją. Selekcja i grupy kontrolne pracują na ID; wejście UI nie może przenikać do świata.
- **Formacje:** grupa kontrolna UI nie jest oddziałem. Formacja to fizyczne sloty, kierunek, spójność i wymagania wyposażenia, nie sam buff. Jeden żołnierz należy najwyżej do jednego oddziału. Nie przyznawaj efektów specjalnych przy braku sprzętu, utracie warunków postawy lub rozluźnieniu szyku. MVP: linia, kolumna, mur tarcz, stacjonarna postawa broni drzewcowej; pełne piki, kawaleria i kliny później.
- **Gospodarka:** `InventorySystem` jest jedynym właścicielem mutacji ilości, rezerwacji i wyposażenia. Rezerwacje i transfery są atomowe; `on_hand - reserved_out >= 0`, `used_capacity + reserved_in_capacity <= capacity`. Dostawa wymaga fizycznego pobrania, ruchu i oddania towaru. Przerwanie zadania, śmierć lub zniszczenie celu nie może duplikować ani bez uzasadnienia usuwać zapasu. Produkcja, konsumpcja, handel i nagrody to jawne źródła lub ujścia; transfer i wyposażanie mają zerowy bilans sztuk danego typu. Globalne liczniki są agregatami, nie zapasem do wydawania (waluta jest wyjątkiem księgowym).
- **Walka i RPG:** walka zachowuje indywidualność postaci, ekwipunek, morale i skutki śmierci. Nagrody questów i handel zatwierdzaj dokładnie raz. Nie przyznawaj wyników przez ukryte skróty debugowe w normalnej rozgrywce.
- **Świat i zapis:** MVP obejmuje jedną aktywną mapę z dwiema osadami; symulacja nie zatrzymuje się po wyjściu drużyny poza osadę. Zapis wersjonowany JSON musi uwzględniać trwające zadania i kolejkę rozkazów. Waliduj snapshot przed zastąpieniem sesji. Nie uszkadzaj istniejących zapisów. Streaming świata i symulacja odległych regionów dopiero zgodnie z roadmapą.

## 5. Grafika i wydajność

- Zachowaj kierunek Songs of Conquest: czytelna pikselowa diorama, 2D sprite'y w świecie 3D, kamera ortograficzna, światło i głębia. Próbki własne lub z udokumentowaną licencją; żadnych skopiowanych assetów z gier referencyjnych. Używaj grayboxu do walidacji mechanik, zanim powstaną finalne assety.
- Początkowo `Sprite3D` / `AnimatedSprite3D`, filtracja nearest, 4 kierunki animacji MVP (8 docelowo), stabilny punkt stóp. Dwie kultury realizuj przez content i palety, nie dwa niezależne systemy gameplay. Warianty renderingu, occlusion i zoom zweryfikuj w A15 na rzeczywistym obrazie.
- Projektuj pod 50–200 mieszkańców, ale mierz zamiast zgadywać. Unikaj pełnych przeszukiwań wszystkich par encji i kosztownego planowania co klatkę. Używaj ograniczonych częstotliwości aktualizacji, indeksów i budżetów pracy zgodnie z TDD. Profiluj przed dużą optymalizacją. Nie deklaruj 60 FPS ani obsługi 200 autonomicznych postaci bez pomiarów i specyfikacji sprzętu.

## 6. Testy i walidacja

Używaj istniejącego runnera, a jeżeli nie istnieje, utwórz prosty `tests/run_tests.gd` zgodnie z TDD §17 w ramach M0. Nie instaluj dodatkowego frameworka bez uzgodnienia. Przykładowe polecenia (dostosuj do faktycznej binarki i katalogu projektu):

```sh
godot --version
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
godot --path .
```

- Uruchamiaj testy z ograniczeniem czasu wykonania; sprawdzaj log i kod wyjścia. Jeśli runner nie istnieje, nie przedstawiaj jego niewykonania jako sukcesu. Pierwszy runner musi wykazać niezerowy kod wyjścia dla sztucznie niezaliczonej asercji i zero po jej przywróceniu.
- Dodawaj adekwatne testy domenowe, integracyjne i regresyjne (w tym przypadki błędów). Używaj kontrolowanego seedu, nowego stanu dla każdego testu, jawnego kroku symulacji zamiast sleep oraz odrębnych plików tymczasowych zamiast zapisów gracza.
- Używaj kryteriów A01–A15 z GDD §15 i macierzy TDD §17. Test headless nie zalicza grafiki, cieni, okluzji, animacji ani FPS GPU. W razie braku GUI podaj dokładny ręczny scenariusz do wykonania przez właściciela; oznacz go jako niezweryfikowany.
- Jeśli Godot nie jest dostępny w środowisku agenta, zgłoś to, wykonaj dostępne kontrole statyczne i podaj polecenia weryfikacji lokalnej. Nie myl środowiska agenta z komputerem użytkownika. Nie usuwaj testów, nie osłabiaj asercji ani progów, aby uzyskać zielony wynik.

## 7. Git i ochrona projektu

- Zachowaj niezatwierdzone zmiany właściciela. Nie resetuj, nie nadpisuj, nie stashuj ani nie usuwaj cudzej pracy bez zgody. Nie inicjalizuj drugiego projektu Godot wewnątrz istniejącego.
- W repozytorium trzymaj `project.godot`, sceny `.tscn`, skrypty `.gd`, zasoby `.tres`, pliki `.uid`, ustawienia importu, testy i dokumentację. Ignoruj cache `.godot/`, buildy/eksporty, lokalne zapisy i sekrety. Nie dodawaj masowo plików do commita bez przejrzenia diffu.
- Proponuj małe commity z prefiksami `feat:`, `fix:`, `test:`, `docs:`, `refactor:`. Wykonuj commit lub push tylko w ramach jawnego polecenia/uzgodnionego workflow. Nie wykonuj force-push, reset --hard ani destrukcyjnego clean. Nie zmieniaj zdalnych repozytoriów, uprawnień lub usług CI bez zgody.
- Bez nieuzgodnionych zależności zewnętrznych, telemetrii, usług sieciowych, pobierania nieznanego kodu lub wysyłania danych projektu. Zapisuj źródła i licencje assetów. Duże pliki i Git LFS wymagają uzgodnienia.

## 8. Kolejność prac i bramki

Źródło: GDD §16, TDD §18. Status ustal z repozytorium i rzeczywistych wyników; tabela nie deklaruje ukończenia żadnego etapu.

| Etap | Zakres | Bramka |
|---|---|---|
| M0 | Fundament, scena, kamera, test runner, próbka 2.5D | Import, uruchomienie, A15 |
| M1 | Postacie, selekcja, rozkazy, grupy, nawigacja | A01–A02 |
| M2 | Ekwipunek minimalny, oddziały, formacje, spójność | A03–A04 |
| M3 | Budowa, transakcje, praca, transport, produkcja | A05–A07 |
| M4 | Zadanie, handel, mobilizacja, walka | A08–A10 |
| M5 | Integracja dwóch osad, czas, zapis, pełna pętla | A11–A12, A14 |
| M6 | Profile 50/200, balans, regresje | A13 i retest A01–A15 |
| M7 | Rozszerzenia po zgodzie właściciela | Osobna specyfikacja |

Jeżeli fundament nie istnieje i właściciel poleca rozpocząć implementację, pierwsze zadanie to **M0-01 (TDD §18.1)**: inwentaryzacja, minimalna konfiguracja, scena `main.tscn` z terenem, kamerą ortograficzną i oświetleniem oraz test uruchomienia. Szczegółowa scena A15 jest następnym zadaniem M0. Nie wdrażaj w M0-01 jednostek, formacji, AI, gospodarki, fabuły ani zapisu. Nie uruchamiaj prac tylko dlatego, że odczytałeś ten plik.

## 9. Definition of Done i raport końcowy

Zadanie jest ukończone po spełnieniu jego zakresu i odpowiednich kryteriów, poprawnym imporcie w ustalonej wersji Godot, walidacji błędnych danych oraz adekwatnych testach i braku znanych regresji w sprawdzonym zakresie. Jeśli wymaganej kontroli nie można wykonać, oznacz zadanie jako częściowo zweryfikowane, nie jako w pełni zaliczone. Nie zatwierdzaj kolejnego etapu na podstawie samych deklaracji.

Na końcu zadania podaj po polsku, zwięźle:

- co faktycznie zaimplementowano i jak uruchomić/sprawdzić rezultat w Godot;
- najważniejsze zmienione pliki;
- wykonane polecenia i wyniki testów (zaliczone / niezaliczone / niewykonane), odpowiednie Axx, jeśli dotyczy;
- blokery, regresje, ograniczenia i decyzje podjęte bez jawnych wskazówek;
- status zadania i jeden rekomendowany następny krok.

Jeśli `ROADMAP.md` istnieje, aktualizuj tylko status wynikający z dowodów. Zmiany mechanik wpisuj do GDD po uzgodnieniu, a zmianę architektury do TDD lub `docs/adr/` po uzgodnieniu. Jeżeli `CHANGELOG.md` istnieje, odnotuj istotne zmiany w zachowaniu gry. Nie twórz dokumentacji statusowej poza zakresem zadania.
