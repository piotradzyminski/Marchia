# MARCHIA — ART DIRECTION

**Wersja:** 0.1 · 2026-12-12  
**Dokumenty bazowe:** [GDD.md](GDD.md), [TDD.md](TDD.md), [AGENTS.md](AGENTS.md), [ROADMAP.md](ROADMAP.md)  
**Przeznaczenie:** przewodnik dla właściciela projektu, twórców assetów i Codex; specyfikacja do sceny referencyjnej M0-04 oraz dalszej produkcji grafiki.

## 1. Wizja artystyczna

Marchia ma wyglądać jak żywa, ręcznie wykonana diorama wczesnośredniowiecznego pogranicza. Pikselowe postacie i przedmioty funkcjonują w przestrzennym krajobrazie, w którym światło, wysokość terenu, ruch i praca mieszkańców tworzą poczucie rzeczywistego miejsca. Obraz powinien zachęcać zarówno do eksplorowania świata z drużyną, jak i obserwowania funkcjonującej osady.

**Hasło kierunkowe:** malarski pixel art, materialny świat, czytelna taktyka.

### 1.1. Status decyzji

- **[Z] — zatwierdzony kierunek:** grafika 2.5D inspirowana Songs of Conquest; low fantasy; współistniejące konwencje anglosaska (Wessex) i germańska (z inspiracją Rohanem); czytelne zarządzanie jednostkami i rzeczywiste formacje bojowe.
- **[P] — propozycja artystyczna:** palety, geometria kamery, skala assetów, architektura, proporcje, interfejs i technika wykonania. Wszystkie liczby w tym dokumencie mają ten status, o ile nie wynikają wprost z zatwierdzonych wymagań.
- **[MVP] — zakres potrzebny do prototypu:** wybrane próbki i placeholdery, zgodnie z roadmapą.
- **[Później] — produkcja docelowa:** rozwinięta biblioteka assetów, warianty sezonowe, pełne animacje i udźwiękowienie.

W konflikcie mechanicznym obowiązuje GDD; w technicznym TDD i procedura zmian z AGENTS. ART_DIRECTION nie zmienia mechanik, nie rozszerza MVP i nie zatwierdza zmiany renderera. Przyjęte palety i próbki należy ocenić na rzeczywistym obrazie w Godot.

### 1.2. Filary wizualne

| Filar | Konsekwencja |
|---|---|
| Żywa diorama | Widoczna głębia, stopy osadzone w terenie, światło i ruch budują przestrzeń. |
| Materialność | Drewno wygląda jak drewno, żelazo jak żelazo, wełna jak wełna. Stan budowy i przenoszone towary są widoczne. |
| Czytelna sylwetka | Rozpoznawalny mieszkaniec, żołnierz, zawód, broń i funkcja budynku także bez otwierania panelu. |
| Dwie tradycje | Kultury różnią się formą, ornamentem, materiałami i akcentami, ale należą do jednego świata. |
| Powściągliwe low fantasy | Magia i niesamowitość kontrastują z przyziemnością otoczenia. |
| Spójność | Jedna gramatyka pikseli, oświetlenia, perspektywy i efektów dla RPG, gospodarki oraz walki. |

Unikać: fotorealizmu, plastiku i nadmiernej gładkości modeli, losowego szumu tekstur, neonu, wszechobecnego bloom, ciężkiego obrysu wszystkich obiektów, przesadnie wielkich broni i naramienników, jednolitego brązowego filtra, stałego zasłaniania postaci dekoracjami. Nie stosować dekoracji średniowiecznych przypadkowo mieszanych z późniejszą płytową zbroją czy monumentalnymi gotyckimi zamkami bez uzasadnienia w świecie.

## 2. Referencje i granice inspiracji

| Referencja | Co przenieść jako zasadę | Czego nie kopiować |
|---|---|---|
| Songs of Conquest | Pikselowe sylwetki, malarskie plamy koloru, głębia sceny, kontrast ciepłego i chłodnego światła | Sprite'ów, animacji, konkretnych kompozycji, ikon, UI i charakterystycznych postaci |
| Warcraft III / Polanie II | Czytelność jednostek i kierunku działania, informacja o selekcji i rozkazie | Modeli, symboli ras, interfejsu i proporcji charakterystycznych dla tych gier |
| Ósmy Cud Świata / Cesarz | Widoczne etapy pracy, funkcje budynków, przepływ produktów i życie ulic | Konkretnych assetów, architektury spoza settingu oraz układów ekranów |
| Wessex | Forma drewnianych zabudowań, wczesnośredniowieczne stroje, przeploty i umocnione osady | Wymogu odtwarzania konkretnego królestwa historycznego |
| Rohan / inspiracje germańskie | Hale na wzgórzach, snycerka, motywy zwierzęce, hodowla i jeździecka tożsamość | Heraldyki, nazw, postaci, scenografii i innych rozpoznawalnych elementów Śródziemia |

Moodboard właściciela może zawierać referencje zewnętrzne, ale materiały referencyjne nie są automatycznie assetami produkcyjnymi. Powyższa tabela opisuje zamierzony efekt Marchii, nie twierdzenia o technicznej implementacji cudzych gier ani rekonstrukcję historyczną. Nie dołączono zewnętrznych grafik do tej wersji dokumentu.

## 3. Kamera, perspektywa i gramatyka pikseli

### 3.1. Punkt wyjścia [P]

| Parametr | Wartość testowa |
|---|---|
| Przestrzeń | 3D, XZ = podłoże, Y = wysokość |
| Kamera | Ortograficzna, stały azymut 45°, pochylenie ok. 45° w dół |
| Zoom | Wysokość widoku 20 / 40 / 60 m jako trzy próbki A15 |
| Jednostka świata | 1 jednostka Godot ≈ 1 m |
| Logiczna siatka budowy | 1 × 1 m; widoczna wyłącznie w odpowiednim trybie |
| Rozdzielczość bazowa testów | 1920 × 1080; dodatkowo 1280 × 720 |
| Wysokość stojącej postaci | 1,8 m; ok. 48 px nieprzezroczystej sylwetki źródłowej |
| Bazowy pixel_size | 0,0375 m/px dla sprite'a postaci |
| Filtracja | Nearest, warianty z mipmapami do testu przy oddaleniu |
| Kierunki animacji | 4 w MVP, 8 docelowo; test dopuszczalnych odbić lustrzanych |

Kamera daje wrażenie izometrii, lecz nie zakładamy matematycznie ścisłej projekcji izometrycznej ani klasycznej kafelkowej grafiki 2:1. Przyjęty kąt jest zgodny z TDD i wymaga testu. Nie projektować tekstur kafli na sztywno w perspektywie 2:1 dla geometrii świata 3D.

W pikselach źródłowych wysokość postaci nie jest wysokością ekranową. Projekcja, orientacja sprite'a, rozdzielczość i zoom zmieniają rozmiar obrazu. Przy 1080p i wysokości widoku 40 m metr przestrzeni w płaszczyźnie kamery odpowiada w przybliżeniu 27 pikselom ekranu; rzut pionowej sylwetki może być mniejszy. Sprawdzać rzeczywisty render, nie gwarantować idealnej zgodności piksel do piksela.

### 3.2. Zasady rysowania

- Projektować w rozdzielczości natywnej, bez półprzezroczystego wygładzania konturu; podgląd w powiększeniu całkowitoliczbowym.
- Budować formę grupami pikseli (clusters), ograniczać przypadkowe pojedyncze punkty i dithering. Drobny detal ma wspierać materiał, nie maskować sylwetki.
- Stosować 3–5 bazowych tonów na materiał jako punkt wyjścia. Nie narzucać globalnego limitu barw całej sceny.
- Światło malowane w sprite'ach ma sugerować miękkie oświetlenie z góry; nie wypalać w obrazie mocnego cienia w jednym kierunku, jeśli światło świata może się zmieniać.
- Punkt stóp i pivot pozostają stabilne we wszystkich klatkach. Kolizja, nawigacja i rzeczywiste położenie encji są niezależne od rozmiaru grafiki.
- Warianty dużych i małych assetów utrzymują porównywalną gęstość detalu. Ikony i portrety mają oddzielną skalę.

### 3.3. Integracja w Godot

Punkt startowy: `Sprite3D` / `AnimatedSprite3D`, renderer Forward+ według TDD. Porównać pionowy billboard (obrót wokół Y) z billboardem pełnym i ze stałą orientacją; ocenić stopy, perspektywę, światło i zasłanianie. Kierunek animacji ustalać względem kamery na podstawie frontu/ruchu postaci, nie na podstawie przypadkowego obrotu grafiki.

Modele 3D z pikselowymi teksturami są pierwszym kandydatem dla budynków. Wielowarstwowe sprite'y budynków to wariant do porównania, jeśli modele nie dają właściwego charakteru. Sprawdzić nearest, wariant nearest z mipmapami, tryb odcięcia alfa, sposób cieniowania, stabilność krawędzi i sortowanie. Nie wprowadzać globalnego SubViewport, specjalnego shadera, obracanej kamery ani nowej techniki renderowania bez potrzeby wykazanej przez A15. Jeśli testujemy niski render target, UI pozostaje ostre, a picking poprawnie przelicza współrzędne.

## 4. Kolor i materiały

Poniższe wartości HEX to proponowane kolory bazowe sRGB do tworzenia próbek. Nie są finalnym LUT ani wymaganiem, aby każdy piksel należał do palety. Wygląd na ekranie zależy od światła i tonemappingu. Wspólne materiały muszą być spójne między kulturami.

### 4.1. Paleta wspólna

| Materiał | Cień | Ton bazowy | Światło |
|---|---|---|---|
| Drewno | `#46352B` | `#77543C` | `#B28A58` |
| Strzecha | `#65513A` | `#A38A53` | `#D3B978` |
| Kamień | `#41474A` | `#777C78` | `#B0B1A2` |
| Żelazo | `#303D45` | `#657780` | `#B3C4C8` |
| Skóra | `#51352E` | `#87563F` | `#C28B5D` |
| Len | `#777064` | `#B9AE91` | `#E5D9B6` |
| Gleba | `#473B30` | `#806749` | `#AE9063` |
| Trawa | `#354C39` | `#64824B` | `#A0B46C` |
| Woda | `#264A53` | `#497C80` | `#88B3AE` |

Stosować chłodne cienie i cieplejsze światła jako tendencję, nie obowiązkowy filtr. Unikać czystej czerni i bieli na dużych powierzchniach. Metal ma ostrzejsze kontrasty niż drewno; tkanina ma szersze, miękkie plamy; strzecha rytm kęp zamiast pojedynczych włókien.

### 4.2. Akcenty tradycji

| Rola | Zachodnia — anglosaska | Wschodnia — germańska |
|---|---|---|
| Kolor wyróżniający | Burgund `#803D43` | Zieleń `#466545` |
| Akcent wtórny | Błękit `#526C83` | Stare złoto `#B28A45` |
| Tkaniny jasne | Len `#D1C2A0` | Krem `#DDD2AC` |
| Ornament | Ochra `#C39B58` | Mosiądz `#A67C49` |
| Drewno zdobione | `#6A4D3B` | `#75543A` |

Reguła orientacyjna dla budynku/ubioru: większość powierzchni zajmują naturalne materiały, barwy kultury skupiają się na tkaninach, belkach, tarczach, chorągwiach i detalach. Kolor kultury nie zastępuje symbolu przynależności politycznej. Gracz, sojusznik i wróg muszą być rozróżnialni niezależnie od tego, jaką kulturę reprezentują.

### 4.3. Skóra i włosy

Przygotować wiele neutralnych zestawów odcieni skóry i włosów, wspólnych dla obu tradycji. Nie przypisywać wyglądu biologicznego kulturze ani profesji. Rozróżnienie mieszkańców opierać na ubiorze, wyposażeniu, sylwetce i portrecie, bez konieczności tworzenia unikalnego kompletu animacji dla każdej osoby.

## 5. Język wizualny dwóch kultur

Nazwy Zachodnia i Wschodnia są roboczymi identyfikatorami, nie zatwierdzonymi nazwami państw. Obie tradycje współistnieją w jednym świecie, a osady graniczne i handlowe mogą zawierać ich mieszankę. Różnice kulturowe są przede wszystkim wizualne; nie wymuszają zmian parametrów budynków, przepisów ani dostępności formacji.

| Element | Zachodnia — inspiracja Wessex | Wschodnia — inspiracja Rohanem i kulturami germańskimi |
|---|---|---|
| Bryła osady | Skupiska zagród, pola, dziedzińce, umocnione centra | Długie budynki, otwarte przestrzenie, hale na wyniesieniach, stajnie |
| Dom | Zwarta bryła, prosta konstrukcja, strzechy, plecionkowe ściany | Wydłużona bryła, wyeksponowane szczyty, drewniane słupy, snycerka |
| Hala reprezentacyjna | Solidna, z rytmem słupów i tkaninami | Długi dach, dekorowane wejście, rzeźbione zakończenia belek |
| Ornament | Przeploty geometryczne, ptasie i smocze motywy | Konie, wilki, rozety, geometryczne nacięcia |
| Ubiór | Krótsze i dłuższe tuniki, krajki, płaszcze, pasy | Tuniki, płaszcze spinane zapinką, skórzane pasy i zdobione obszycia |
| Wyposażenie | Okrągłe tarcze, włócznie, miecze, hełmy, kolczugi | Okrągłe tarcze, włócznie, topory, miecze, wyposażenie jeździeckie |
| Umocnienia | Palisada, nasyp, brama o zwartej bryle | Drewniany gród, brama z wysokimi słupami, wieże strażnicze |
| Rzemiosło | Widoczne worki, kosze, krosna, beczki | Widoczne skóry, drewno, kowalskie stanowiska i wyposażenie hodowlane |

Materiały nie są wyłączne dla jednej tradycji. Obydwie wykorzystują drewno, kamień, strzechę, skórę, len i metal. Różnica ma być rozpoznawalna także po usunięciu barw: w proporcjach dachów, kształtach szczytów, ornamentyce, ubraniach i organizacji zabudowy. Wspólne neutralne elementy można łączyć z wymiennymi zestawami dekoracji, co ogranicza koszt assetów.

Heraldyka: tworzyć własne znaki z 2–3 prostych figur, czytelnych przy małym rozmiarze. Nie wykorzystywać wprost białego konia na zielonym tle Rohanu ani gotowej heraldyki znanych gier. Symbole religijne i polityczne wymagają późniejszego ustalenia kanonu; na etapie MVP stosować neutralne ornamenty.

## 6. Postacie i wyposażenie

### 6.1. Sylwetka i proporcje

Stylizowane proporcje ludzkie, z nieznacznie powiększonymi głową, dłońmi oraz ważnymi narzędziami, jeśli poprawia to czytelność. Unikać karykaturalnego chibi i masywnych sylwetek high fantasy. Wysokość referencyjna: 48 px na stojącą osobę; bazowy canvas klatki 96 × 96 px jako propozycja dla animacji z narzędziami. Większe uzbrojenie może wymagać szerszej klatki, lecz nie innego rozmiaru piksela. Anchor roboczy na klatce 96 × 96: (48, 80) w układzie pikselowym od lewego górnego rogu; rzeczywisty pivot w Godot zweryfikować. Przestrzeń nad głową i po bokach przeznaczyć na broń i animację. Nie automatyzować przycinania klatek bez zachowania metadanych pivotu.

| Typ postaci | Dominanta sylwetki / identyfikator |
|---|---|
| Mieszkaniec | Tunika, pas, proste obuwie, brak stałej broni |
| Rolnik | Motyka lub sierp, worek albo kosz w czasie pracy |
| Drwal | Topór roboczy, prosta odzież, kłoda w transporcie |
| Rzemieślnik | Fartuch, młot, charakterystyczne stanowisko |
| Tragarz | Widoczny ładunek, kosz, worek albo skrzynia |
| Górnik | Kilof, torba lub kosz na rudę |
| Wojownik | Tarcza i typ broni, hełm tylko gdy wyposażony |
| Towarzysz RPG | Indywidualna twarz/portret i jeden rozpoznawalny akcent stroju |

Postać zachowuje identyfikowalność po zmianie zawodu i mobilizacji. Narzędzie i broń pokazują aktualny sprzęt lub faktyczny stan czynności, nie sztywną klasę. W MVP można używać uproszczonego wariantu wizualnego, który nadal komunikuje kluczową różnicę (np. posiadanie tarczy).

### 6.2. Warstwy wyglądu [P]

Proponowany model danych artystycznych: ciało i włosy → strój bazowy → pancerz/płaszcz → hełm → narzędzie/broń/tarcza → ładunek → oznaczenie selekcji. Kolejność przednich i tylnych warstw zmienia się zależnie od kierunku, dlatego nie stosować jednego stałego z-index do wszystkich klatek. Podczas A15 porównać osobne warstwy z gotowymi kompozytami. W produkcji nie tworzyć kombinatorycznie wszystkich wariantów broni, ubioru i skóry. Wspólny szablon ciała, anchorów i animacji ma umożliwiać wymianę wyposażenia.

### 6.3. Kierunki i animacje

MVP: cztery kierunki widokowe (NE, SE, SW, NW w układzie ekranu; konwencja mapowania do wektora świata do ustalenia przy kamerze), docelowo osiem. Przy lustrzanym odbiciu sprawdzać rękę trzymającą tarczę, orientację broni, napisy i asymetryczne ozdoby. Nie odwracać wprost asymetrycznego wyposażenia, jeśli zmienia faktyczną rękę lub orientację postawy bojowej.

| Animacja (klucz) | Klatki na kierunek [P] | Tempo źródłowe [P] | Zasada |
|---|---:|---:|---|
| `idle` | 4 | 4–6 fps | Delikatny ruch, brak przesuwania stóp |
| `walk` | 6 | 8–12 fps | Częstotliwość dostosowana do ruchu, ograniczyć ślizg |
| `work` | 4–6 | 6–10 fps | Czytelny kontakt narzędzia ze stanowiskiem |
| `attack` | 6 | 10–12 fps | Przygotowanie, kontakt i powrót |
| `hold` | 2–4 | 4–6 fps | Gotowość bojowa, neutralny szyk |
| `shield_wall` | 4 | 6–8 fps | Tarcza wyraźnie przed ciałem, front zgodny z szykiem |
| `brace` | 4 | 6–8 fps | Broń drzewcowa opuszczona w kierunku frontu |
| `death` | 6 | 8–10 fps | Jednorazowe przejście; grafika zgodna ze stanem gry |
| `carry` | 6 | 8–12 fps | Wariant walk z ładunkiem; może współdzielić klatki |

M0 potrzebuje tylko próbki idle/walk. Kolejne animacje realizować wtedy, gdy wymagają ich systemy ROADMAP. W szczególności `brace` przedstawia w MVP włócznię/bronię drzewcową w postawie stacjonarnej, nie wdraża osobnej mechaniki długich pik. Śmierć, obrażenia i wykonanie pracy wynikają z autorytatywnego stanu symulacji. Klatka animacji może pokazać moment kontaktu, ale nie może samodzielnie naliczać obrażeń ani tworzyć towaru. Animacje można synchronizować z logicznym postępem czynności i zdarzeniami domenowymi.

Portrety RPG: proponowany master 128 × 128 px z możliwością prezentacji w 64 × 64 px; większy detal niż sprite świata, ta sama postać, ubiór i język kolorów. MVP może użyć wspólnych portretów archetypów i imienia, bez generatora portretów.

## 7. Budynki, skala i praca

**D04–D06, D09–D10 [DOC].** Zachować skalę dioramy i czytelność obu kultur. Modernizację pokazywać zmianą pokrycia dachu, ścian i detalu z zachowaniem rozpoznawalnego wejścia. Rozróżniać drewno, ciosany kamień, cegłę, dachówkę i materiały premium fakturą oraz sylwetką. Liczba standardów materiałowych nie określa liczby poziomów domu.

Na placu targowym pokazać wolne miejsca i zbudowane stragany. Punkt sprzedaży warsztatu wyróżnić okienkiem lub ladą przy dojściu dla klientów. Dobudówki łączyć z bryłą gospodarza, pozostawiając widoczne stopy pracowników i pola wejściowe. Sprawdzać czytelność przy skrajnym oddaleniu. Szczegóły funkcji opisuje [BUILDING_DESIGN.md](BUILDING_DESIGN.md).

Budynki mają funkcjonalną sylwetkę, czytelne wejścia i miejsca pracy. Stosować hierarchię brył: fundament i ściany, dach, element funkcjonalny, niewielka dekoracja. Nie tworzyć każdego obiektu jako identycznej chaty z inną ikoną. Drobne rekwizyty mogą wychodzić wizualnie poza footprint wyłącznie, gdy nie zasłaniają ścieżek i nie sugerują fałszywych przeszkód. Wymiary z TDD/danych budynków są nadrzędne nad poniższą próbą artystyczną.

| Budynek MVP | Proponowana sylwetka i znaki funkcji |
|---|---|
| Chata | Mały dach, drzwi, komin lub otwór dymny, drewno opałowe |
| Magazyn | Szerokie wejście, zadaszenie, skrzynie i worki |
| Obóz drwali | Wiata, pień roboczy, kłody |
| Tartak | Wydłużone stanowisko, stos drewna na wejściu i równo ułożone deski na wyjściu |
| Pole/gospodarstwo | Rzędy upraw, płot lub miedza, kosze |
| Młyn | Charakterystyczny mechanizm mielenia; napęd nie narzuca dodatkowego zasobu MVP |
| Piekarnia | Piec, otwór roboczy, blaty i kosze chleba |
| Kopalnia | Wejście w zboczu lub szyb, drewno zabezpieczające, ruda |
| Węglarz | Kopiec węglarski, ciemne drewno, kontrolowany dym |
| Huta | Piec, żar, miejsce na rudę i paliwo |
| Kuźnia | Kowadło, miech, palenisko, stojak z narzędziami |
| Punkt handlowy | Zadaszony stragan, bele, skrzynie, znak handlu |

### 7.1. Próby skali [P]

Dla sceny referencyjnej: postać 1,8 m; drzwi około 2 m wysokości; mała chata około 4 × 5 m, okap ok. 2,5 m, kalenica ok. 4 m; drzewo średnie 5–7 m. To miary testowe widoku, nie nowe footprinty ani wymagania ekonomiczne. W gotowej grze dopuszczalne jest skrócenie odległości i umiarkowane powiększenie ważnych elementów, lecz drzwi, okna i postacie powinny zachować wiarygodną relację.

### 7.2. Stany wizualne

- Podgląd budowy: przezroczysta bryła, footprint i sygnał ważności; dopuszczalność pochodzi z walidacji systemu budowy.
- Fundament i budowa: konstrukcja rośnie etapami, bez konieczności tworzenia unikalnego assetu każdego procentu postępu.
- Gotowy: normalna bryła, oznaczenie wejścia i funkcji.
- Praca: ruch narzędzi, kontrolowany dym, towar lub animacja pracownika wtedy, gdy system potwierdza stan.
- Przestój: czytelna ikona/tooltip przyczyny (brak surowca, pracownika, miejsca itp.); nie stosować identycznego migającego alarmu dla każdej sytuacji.
- Uszkodzenie/zniszczenie: wariant docelowy po wdrożeniu właściwej mechaniki; nie dodawać systemu degradacji na potrzeby grafiki.

W MVP wystarczy graybox i podstawowe oznaczenia stanów. Nie budować od razu dwóch pełnych zestawów 12 budynków. Najpierw jedna chata w dwóch konwencjach, później wspólne assety funkcjonalne i wymienne elementy dekoracyjne.

## 8. Krajobraz i środowisko

Świat jest naturalny, lecz zaprojektowany pod czytelność ruchu. Krajobraz powinien mieć plany: czytelny pierwszy plan rozgrywki, warstwę obiektów średnich i dalsze sylwetki. Różnice między biomy realizować przez paletę, typy roślin, kształt skał, gęstość zabudowy i ukształtowanie przestrzeni, a nie przez zmianę stylu rysowania.

| Obszar | Kierunek |
|---|---|
| Równiny i pola | Mozaika zieleni, słomy i ziemi; otwarte, czytelne drogi |
| Lasy | Kępy koron i chłodniejsze cienie, prześwity ścieżek, ograniczona gęstość dekoracji |
| Wzgórza | Duże plamy trawy, skały, czytelne krawędzie nachylenia |
| Doliny rzeczne | Chłodna woda, trzciny, płaskie strefy nadrzeczne, czytelne brody |
| Ruiny i kurhany | Stary kamień, porosty, odmienny rytm kształtów, subtelna atmosfera |
| Osady | Ziemne ścieżki, drobne ślady pracy, plamy materiałów przy warsztatach |

Teren wizualny i logiczny muszą być zgodne: niedostępne zbocze powinno wyglądać na niedostępne, a brodowi nie wolno nadawać wyglądu głębokiej rzeki. Drogi nie powinny kończyć się w dekoracjach wyglądających jak przeszkody, jeśli przejście jest możliwe. Rekwizyty bez kolizji mają pozostawać czytelne jako małe dekoracje.

### 8.1. Zasłanianie obiektów

Przetestować postać przechodzącą za domem, drzewem i na zboczu. Preferować lokalny zarys zaznaczonej postaci lub częściowe wygaszenie konkretnego zasłaniającego obiektu, jeśli efekt okaże się stabilny. Nie ujawniać wrogów ukrytych logicznie przez mgłę wojny za pomocą outline'u. Sam efekt okluzji nie zmienia nawigacji, widoczności taktycznej ani zasad wyboru. Długotrwałe zasłonięcie gracza i jego oddziału jest usterką użyteczności.

### 8.2. Zasoby fizyczne

Każdy podstawowy produkt MVP potrzebuje ikony UI i uproszczonej reprezentacji ładunku, np. drewno (`wood`, kłoda), deski (`plank`, płaski stos), zboże, mąka, chleb, ruda, węgiel, żelazo i wyposażenie. Towar przenoszony przez mieszkańca znika lub zmienia formę dopiero po zmianie rzeczywistego stanu transportu. Dekoracyjne stosy nie są źródłem danych o zapasie. Jeśli stos pokazuje ilość, powinien używać kilku dyskretnych progów wyprowadzonych z odczytu magazynu; szczegółową liczbę pokazuje panel. Przykładowy towar nie może sugerować dostępności produktu, którego faktycznie nie ma.

## 9. Światło, atmosfera i efekty

Punkt startowy A15: jedno światło kierunkowe z cieniem i ograniczone światło otoczenia; lokalne światło przy palenisku, bez pełnego cyklu dobowego. Porównać warunki neutralne i zmierzch na tej samej scenie. Nie wymuszać kosztownego pełnego GI, volumetric fog ani setek dynamicznych źródeł. Próbki kolorów poniżej dotyczą zamierzonego efektu, nie gotowych wartości energii świateł Godot.

| Warunek | Zamierzony efekt |
|---|---|
| Dzień | Ciepłe światło `#F4D6A4`, chłodniejsze cienie, czytelne detale |
| Pochmurno | Rozproszone światło, mniejszy kontrast, bez szarej zasłony UI |
| Zmierzch | Złociste krawędzie i chłodniejsze otoczenie |
| Noc | Granatowe otoczenie, czytelne jednostki, lokalne bursztynowe źródła |
| Ogień | Skupiony kontrast `#F4A65B`, subtelne wahania, bez przepalonej plamy |
| Nadnaturalność | Rzadkie odchylenie barw, światła i rytmu animacji; zwykle mała intensywność |

Cienie osadzają sprite'y w świecie; jeśli dynamiczny cień sprite'a jest niestabilny, sprawdzić uproszczony cień kontaktowy. Nie dublować ciemnych plam wypalonych w assetach i cienia renderera. Oświetlenie nie może decydować o interakcji z obiektem, chyba że przyszła mechanika jawnie to określi.

Efekty: dym, iskry, pył, krople, ruch trawy i liści, zmarszczki wody, ślady stóp. W MVP wystarczą pojedyncze próbki. Efekty powtarzalne używają limitowanej liczby emiterów i prostych tekstur. Przyspieszenie gry nie powinno powodować lawiny efektów; w aktywnej pauzie efekty zależne od czynności świata powinny zostać wstrzymane lub nie sugerować kontynuacji produkcji. Opcja ograniczenia migotania, błysków i drgań kamery przewidziana na etap użyteczności.

## 10. Formacje i czytelność walki

Kluczowa zasada: gracz ma widzieć rzeczywisty szyk i kierunek jednostek. Formacja nie jest ilustracją nakładaną na luźną grupę. Rysowanie i animacja odzwierciedlają sloty i spójność z `FormationSystem`, a efekty specjalne tylko rzeczywiście spełnione warunki.

| Formacja | Wygląd |
|---|---|
| Linia | Regularny front; widoczny kierunek ustawienia żołnierzy |
| Kolumna | Wydłużony szyk marszowy; nie mylić z luźną grupą |
| Mur tarcz | Tarcze przed ciałem, zwarta linia, odpowiednio bliskie pozycje logiczne |
| Postawa broni drzewcowej | Obniżony środek ciężkości, groty wskazują front, żołnierze stoją |
| Pełne piki / kliny / jazda [Później] | Odrębne sylwetki broni i szyków, po zatwierdzeniu odpowiednich mechanik |

Brak tarczy lub właściwej broni ma być widoczny. Nie prezentować pełnego muru tarcz, gdy oddział nie spełnia warunków postawy. Przy przegrupowaniu pokazać zmianę pozycji zamiast natychmiastowego przeskoku. Grot broni, tarcza i twarz muszą wskazywać rzeczywistą orientację jednostki; front oddziału i front poszczególnych żołnierzy mogą się różnić podczas formowania szyku.

Podgląd rozkazu: delikatne sloty na gruncie, strzałka frontu, wyraźny punkt docelowy i sygnał nieprawidłowego ustawienia. Stan formacji komunikować ikoną (formuje się / utrzymana / przerwana) i ewentualnie wskaźnikiem spójności. Nie wyświetlać wszystkich siatek, ścieżek i etykiet na raz; pełna diagnostyka dostępna w osobnym debug overlay. Walkę pokazywać krótkimi efektami trafień, odrzutem animacji i dźwiękiem, bez obowiązkowych dużych eksplozji i nieczytelnych liczb nad każdą jednostką.

## 11. UI, ikony i semantyka koloru

HUD ma wyglądać jak funkcjonalne narzędzie zarządcy, a nie ozdobna plansza. Wspólna rama dla obu kultur: ciemne drewno lub metal, powierzchnie w kolorze ciemnego pergaminu/kamienia, cienkie ornamenty, lokalne akcenty frakcji. Tabele gospodarcze i tekst mają być czytelne także przy 200 mieszkańcach.

| Token UI | Propozycja HEX | Funkcja |
|---|---|---|
| `panel_bg` | `#252825` | Tło ciemnych paneli |
| `panel_alt` | `#363831` | Alternatywny wiersz, karta |
| `border` | `#887651` | Obramowania i akcent neutralny |
| `text_primary` | `#E9E1CA` | Tekst i liczby |
| `text_secondary` | `#C0B9A7` | Opisy pomocnicze |
| `selection` | `#E6C878` | Wybrany obiekt, aktywny przycisk |
| `ally` | `#83C4B2` | Sprzymierzeniec |
| `enemy` | `#E37868` | Wróg / zagrożenie (z ikoną) |
| `neutral` | `#B4B8C2` | Neutralny |
| `valid` | `#85B87A` | Dopuszczalny rozkaz / budowa |
| `invalid` | `#E37868` | Niedopuszczalny rozkaz / błąd |
| `warning` | `#E6AF59` | Brak zapasu, przestój |

Kolory semantyczne są niezależne od barw kultury. Nie polegać wyłącznie na czerwieni i zieleni: obrys, ikona, kształt znacznika i tekst powinny powtarzać znaczenie. Selekcja to cienki, dobrze widoczny znacznik gruntu lub obrys, nie trwała aura magiczna. Wskaźniki zdrowia pojawiają się w kontekście selekcji/walki; nie zamieniać całej osady w ekran pełen pasków.

### 11.1. Układ i typografia

- Góra: zapasy, populacja, czas, tempo i alarmy. Dolny panel: zaznaczenie, portrety, rozkazy, formacje. Karty postaci, budynków i ekonomii otwierane kontekstowo zgodnie z GDD.
- Krój tekstowy: prosty i czytelny, z polskimi znakami oraz licencją na dystrybucję w grze. Ozdobny krój nagłówków opcjonalny. Nie używać pisma stylizowanego na runy do tekstów operacyjnych.
- Roboczo tekst podstawowy 16–18 px przy 1080p, podpisy co najmniej 14 px, ikony 24–32 px. Przy 720p przetestować rzeczywistą czytelność, nie skalować tekstu mechanicznie do nieczytelnego rozmiaru.
- Ikony towarów i rozkazów: natywna baza 32 × 32 px, wersje 16 × 16 tylko dla prostych znaków. Przezroczyste tło, kilka tonów, jeden główny przedmiot, kontrastowa sylwetka. Nie opierać różnicy między rudą i żelazem wyłącznie na barwie.
- Cel dla zwykłego tekstu: kontrast przynajmniej 4,5:1 na jego rzeczywistym tle; sprawdzić panel po renderowaniu i skalowaniu. Tooltips wyjaśniają rozkazy i stany, nie zasłaniają stale mapy. Panele przejmują wejście myszy zgodnie z TDD.

UI renderować niezależnie od świata, zgodnie z TDD (`Control` w `CanvasLayer`). Koncepcja wizualna nie zmienia kontraktów odczytu stanu ani wysyłania rozkazów.

## 12. Audio (kierunek uzupełniający)

Dźwięk jest materialny i lokalny: piła, kowadło, kroki, tarcie tarcz, palenisko, wiatr, ptaki i głosy targu. Muzyka instrumentalna oszczędna, z motywami nawiązującymi do dawnych instrumentów strunowych, fletów i bębnów; bez kopiowania tematów filmowych i growych. Obie kultury mogą różnić się instrumentacją i rytmem, pozostając częścią wspólnej ścieżki dźwiękowej.

MVP: prosty dźwięk rozkazu, odmowy, alarmu i kilku zdarzeń środowiskowych; tylko jeśli wymaga tego etap roadmapy. Nie odtwarzać każdego uderzenia narzędzia setek mieszkańców bez limitów. Dźwięki powiadomień mają hierarchię i możliwość regulacji. Pełne nagrania dialogów, osobne ścieżki kulturowe i rozbudowana muzyka adaptacyjna są poza wczesnym zakresem.

## 13. Pipeline assetów i repozytorium

Nie tworzyć wszystkich katalogów i importów z wyprzedzeniem. Poniższe nazwy rozszerzają strukturę TDD, nie wymagają jej reorganizacji. Dokument ART_DIRECTION.md leży w głównym katalogu repozytorium (obok GDD i TDD), niezależnie od lokalizacji pliku `project.godot`.

```text
assets/
  sprites/
    characters/{common,western,eastern}/
    buildings/
    props/
  models/{buildings,environment}/
  textures/{terrain,materials}/
  ui/{icons,portraits,theme}/
  audio/{sfx,ambience,music}/
  LICENSES.md
scenes/debug/               # scena referencyjna
resources/                  # istniejące definicje contentu
docs/art/                  # zrzuty, notatki, decyzje artystyczne
```

W powyższym schemacie `docs/art/` to katalog w głównym repozytorium, a `assets/`, `scenes/` i `resources/` to katalogi projektu Godot; jeśli korzeń projektu i Git są różne, zachować rzeczywiste ścieżki. Źródła edytowalne można przechowywać w osobnym katalogu `art_source/` poza `res://`, lub wykluczyć ich import przy zachowaniu wersjonowania zgodnego z polityką repozytorium. Nie dodawać Git LFS bez uzgodnienia.

### 13.1. Nazewnictwo i formaty

Nazwy plików po angielsku, małe litery, `snake_case`. Identyfikator kultury roboczo `western`, `eastern` lub `common`. Nie zmieniać kluczy gameplay po zmianie wyglądu lub nazwy kultury.

| Typ | Format źródłowy / eksport | Przykład |
|---|---|---|
| Sprite | `.aseprite`, `.psd` lub równoważny / PNG RGBA | `villager_common_walk_ne.png` |
| Warstwa wyposażenia | źródło warstwowe / PNG RGBA | `shield_round_western_hold_ne.png` |
| Model | `.blend` / `.glb` | `house_western_a.glb` |
| Tekstura | źródło warstwowe / PNG | `wood_oak_basecolor.png` |
| Ikona | plik edytowalny / PNG | `item_iron_ingot.png` |
| Portret | plik edytowalny / PNG | `portrait_companion_01.png` |
| Audio | źródło bezstratne / WAV lub OGG | `sfx_forge_hammer_01.wav` |

Klatki w atlasie o stałej siatce, bez automatycznego cropu, chyba że zachowane metadane. Kolejność klatek i wierszy kierunków dokumentować (dla wspólnego atlasu np. NE, SE, SW, NW od góry, czas od lewej). Przy różnych animacjach osobne atlasy mogą upraszczać import. Stosować odstęp/ekstruzję krawędzi atlasu w razie przeciekania sąsiednich klatek; zweryfikować w docelowym trybie filtrowania.

### 13.2. Metadane i powiązanie ze stanem gry

Każdy asset lub zestaw powinien mieć: unikalny identyfikator wizualny, ścieżkę źródła i eksportu, wymiary, pixel_size/pivot, układ kierunków i klatek (jeśli animowany), zastosowanie, status `placeholder` / `review` / `approved` oraz źródło i licencję. To kontrakt dokumentacji assetów, nie polecenie budowy nowego systemu importu. Współdzielone definicje Godot i istniejące `UnitView`/`BuildingView` wykorzystują dane prezentacyjne; wybór tekstury nie jest właścicielem mechaniki.

### 13.3. Licencje i pochodzenie

Używać materiałów własnych, zamówionych lub z licencją zezwalającą na planowany sposób wykorzystania i dystrybucję. Przy każdym zewnętrznym materiale zapisać autora, źródło, licencję, wymagane uznanie autorstwa, ograniczenia i modyfikacje. W `assets/LICENSES.md` utrzymywać rejestr; nie zakładać, że darmowy asset, screenshot, font lub efekt audio jest dozwolony komercyjnie. Dla assetów wygenerowanych AI rejestrować narzędzie, pochodzenie referencji, datę, wersję i ręczne poprawki, jeśli użyto AI; zweryfikować warunki użycia i podobieństwo do chronionych utworów. Nie wykorzystywać oryginalnych grafik Songs of Conquest, Warcraft III ani Śródziemia jako assetów lub bezpośrednich przeróbek.

## 14. Plan próbek i bramki artystyczne

| Etap | Minimalny zakres artystyczny | Poza zakresem etapu |
|---|---|---|
| M0-01 | Graybox, światło, podstawowa kamera | Finalny styl, system postaci |
| M0-04 | A15: próbki sprite'ów, dom, drzewo, teren, światło, marker | Pełna selekcja, duża biblioteka, cykl dobowy |
| M1 | Czytelne placeholdery jednostek, kierunki ruchu, markery rozkazu | Warianty całej populacji |
| M2 | Wizualizacja czterech postaw/szyków MVP | Kawaleria, pełne piki i kliny |
| M3 | Ikony towarów, stany budynków, widoczny transport | Finalne wersje wszystkich budynków |
| M4–M5 | Podstawowy ekwipunek, panel RPG, reakcje walki, UI dwóch osad | Komplet portretów i dekoracji kulturowych |
| M6-05 | Retest A15, dwie próbki kulturowe, użyteczność i podstawowe audio | Masowa produkcja finalnych assetów |
| M7-08 | Produkcja docelowych assetów po zatwierdzeniu | Rozszerzenia mechaniki bez osobnej specyfikacji |

Docelowa biblioteka powinna być rozwijana modułowo. Każdy nowy budynek lub zestaw animacji trafia najpierw do próbki, potem do sceny rozgrywki; warianty powstają dopiero po akceptacji bazowego wzorca. Nie przypisano budżetu, terminów ani liczby finalnych assetów.

## 15. M0-04 — szczegółowy brief sceny referencyjnej A15

**Cel:** sprawdzić, czy Godot umożliwia estetykę pikselowej dioramy i czy pozostaje ona użyteczna w widoku RTS. To scena techniczno-artystyczna, nie pierwszy pełny level gry. Wykonać dopiero po M0-03, zgodnie z ROADMAP.

### 15.1. Kompozycja

Próbka około 24 × 24 m w terenie z otaczającą przestrzenią dla testu zoomu 60 m. Ścieżka przechodzi ukośnie przez centralny obszar. Po jednej stronie mała chata z widocznym wejściem, po drugiej drzewo, krzewy i niewielki stos drewna. Z tyłu niewielkie wyniesienie terenu. Umieścić 3–8 różnych próbek sprite'ów, w tym przynajmniej jedną poruszającą się, jedną częściowo zasłoniętą i jedną ze znacznikiem selekcji. Punkt lokalnego światła przy wejściu. Przygotować neutralny i cieplejszy wariant oświetlenia. Dwie kultury mogą pojawić się jako proste akcenty, lecz finalna para domów kulturowych nie jest warunkiem M0-04.

Proponowana scena: `scenes/debug/art_reference.tscn` (użyć istniejącej ścieżki, jeśli już zdefiniowana). Debugowe ruchy próbki mogą być prostą prezentacją animacji, jawnie oznaczoną jako test, bez tworzenia przedwcześnie systemów gry.

### 15.2. Macierz testów

| Test | Obserwacja / dowód |
|---|---|
| Trzy zoomy przy 1080p | Zrzuty przy 20, 40 i 60 m; czytelność sylwetek, stóp, domu i markera |
| Widok 720p | Dodatkowy zrzut przy średnim zoomie; UI i jednostki nie giną |
| Ruch kamery i postaci | Krótkie nagranie lub raport obserwacji migotania, rozmycia, skoków i ślizgu stóp |
| Okluzja | Postać przed/za domem i drzewem; stabilna kolejność, identyfikowalność zaznaczonej próbki |
| Teren | Widoczna wysokość, poprawne osadzenie sprite'a na powierzchni |
| Oświetlenie | Zrzut dnia i wariantu lokalnego światła, brak całkowitego zaniku sylwetki |
| Filtracja / billboard | Porównanie co najmniej dwóch uzasadnionych konfiguracji; zapis zalet i wad |
| Wydajność | Informacja o sprzęcie, buildzie, rendererze i ustawieniach; obserwacja kosztu próbki, nie benchmark A13 |

A15 nie wymaga idealnej finalnej grafiki. Wymaga rzeczywistej oceny obrazu, w tym widoczności sprite'ów, wysokości terenu, budynku, cieni i selekcji przy kilku poziomach zoomu. Headless import i smoke test nie dowodzą jakości wizualnej. Jeśli nie ma dostępu do renderowania GUI, oznaczyć brak weryfikacji i zachować status `VERIFY`; nie tworzyć fikcyjnych screenshotów ani wyników.

### 15.3. Pakiet dowodów

Zachować w `docs/art/a15/` (lub równoważnym istniejącym katalogu) plik `review.md` z ustawieniami, wersją silnika, GPU, rozdzielczością, parametrami kamery, `pixel_size`, filtrowaniem, trybem billboardu, cieniowaniem, opisem problemów i rekomendacją. Dołączyć rzeczywiste zrzuty, np. `zoom_near_1080p.png`, `zoom_mid_1080p.png`, `zoom_far_1080p.png`, `zoom_mid_720p.png`, `occlusion.png`, `local_light.png`. Zanotować wybraną konfigurację i odrzucone opcje wraz z przyczyną. Nie traktować tego jako deklaracji osiągnięcia docelowych 60 FPS z 200 autonomicznymi postaciami; A13 pozostaje osobną bramką.

### 15.4. Kryteria przeglądu artystycznego

| Kryterium | Warunek jakości |
|---|---|
| Sylwetka | Właściciel rozpoznaje postać, wyposażenie podstawowe i rodzaj budynku bez etykiety przy normalnym zoomie. |
| Spójność piksela | Brak rażącej różnicy gęstości pikseli i przypadkowego rozmycia między próbkami. |
| Przestrzeń | Postać jest osadzona w terenie, cień i okluzja wzmacniają głębię. |
| Sterowanie | Marker, front jednostki i punkt docelowy są czytelne; w M0 wystarczą wizualne próbki. |
| Styl | Obraz przypomina zamierzoną malarską dioramę, nie przypadkową mieszankę stockowych grafik. |
| Produkcja | Technika ma opisany powtarzalny pipeline, nie wymaga ręcznego poprawiania każdego położenia klatki. |

Akceptację techniczną A15 i akceptację kierunku artystycznego dokumentować oddzielnie. Można iterować graybox bez finalnej palety. Masową produkcję assetów wstrzymać do zatwierdzenia wzorca. W przypadku konfliktu kosztu i jakości przedstawić porównanie opcji zgodnie z AGENTS.

## 16. Decyzje otwarte i następne działania

| Decyzja | Propozycja | Weryfikacja |
|---|---|---|
| Dokładny kąt i zakres zoomu | 45°/45°, 20–60 m | A15 |
| Skala sprite'ów | 48 px / 1,8 m | A15 i test grupy M1 |
| Budynki | 3D z pikselową teksturą; porównanie sprite'ów | A15, próbka kulturowa M6 |
| Warstwy ekwipunku | Wspólny szablon, warstwy lub kompozyty | M1–M4 |
| Palety i ornamenty kultur | Propozycje z §4–5 | Ocena właściciela na dwóch próbkach |
| UI | Ciemne funkcjonalne panele, akcent pergaminu/metalu | M3–M6 |
| Doba, pogoda, magia | Efekty środowiskowe, bez rozszerzenia MVP | Po właściwej specyfikacji mechaniki |
| Docelowy pipeline, biblioteka i budżet | Iteracyjna produkcja po zatwierdzeniu wzorca | M6/M7 |

**Stan dokumentu:** opracowana specyfikacja tekstowa, bez wygenerowanych sprite'ów, modeli, moodboardu, screenshotów i pomiarów. Nie sprawdzono repozytorium Git ani uruchomienia Godot na sprzęcie właściciela. Żadna propozycja wizualna nie jest dowodem zaliczenia A15. Zachować statusy roadmapy bez zmian.

**Instrukcja dla Codex:** przy M0-01 realizuj wyłącznie fundament zgodnie z ROADMAP. Przy M0-04 przeczytaj §3, §9 i §15 niniejszego dokumentu oraz TDD §14. Zbuduj minimalną scenę referencyjną z własnymi lub legalnymi placeholderami, przetestuj i udokumentuj warianty; nie wdrażaj przedwcześnie pełnych systemów jednostek, formacji, gospodarki czy cyklu dobowego. Zgłoś niezweryfikowane elementy i decyzje wymagające akceptacji. Zakończ na granicy zadania.
