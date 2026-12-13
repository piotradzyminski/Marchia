# MARCHIA
## Game Design Document — v0.1

| Metadane | Wartość |
|---|---|
| Nazwa robocza | Marchia |
| Wersja | 0.1 — koncepcja i specyfikacja prototypu |
| Data | 12 grudnia 2026 |
| Gatunek | RPG drużynowe / City Builder / taktyczny RTS |
| Platforma | PC (propozycja) |
| Tryb | Single-player (propozycja) |
| Silnik | Godot 4.8 (wersja podana przez właściciela projektu) |
| Status | Dokument roboczy do zatwierdzenia; nie jest specyfikacją ukończonej gry |

---

## 0. Jak korzystać z dokumentu

GDD jest nadrzędnym opisem doświadczenia gracza, mechanik i zależności między systemami. Powinien znajdować się w głównym katalogu repozytorium i stanowić punkt odniesienia dla właściciela projektu i agentów programistycznych. Architektura kodu, wybór algorytmów, struktura scen i testy wydajności należą do osobnego `TDD.md`.

Oznaczenia:

- **[Z]** — założenie przekazane wprost przez właściciela projektu.
- **[P]** — propozycja projektowa; obowiązuje jako roboczy kierunek, nie jako zatwierdzona decyzja.
- **[MVP]** — proponowany zakres pierwszej grywalnej wersji.
- **[Później]** — funkcjonalność poza MVP, możliwa do odłożenia lub usunięcia.

O ile nie oznaczono inaczej, szczegółowe reguły, wartości liczbowe, nazwy własne i zakresy w rozdziałach 3–19 mają status **[P]**. Liczby są hipotezami do playtestów, nie wynikiem pomiarów. Agent nie powinien samodzielnie rozszerzać zakresu MVP ani uznawać propozycji fabularnych za kanon.

## 1. Wizja gry

### 1.1. High concept

Marchia to gra RPG z zarządzaniem osadą, w której gracz bezpośrednio dowodzi bohaterami i mieszkańcami, organizuje gospodarkę oraz wyrusza na wyprawy po otwartym świecie wczesnośredniowiecznego low fantasy. Rozwój ludzi, osady i jej pozycji w świecie jest jednym wspólnym procesem: zaplecze gospodarcze umożliwia ekspedycje i obronę, a wyprawy otwierają nowe możliwości produkcji, handlu i rozwoju postaci.

**Obietnica gry:** zbuduj osadę, rozwiń jej mieszkańców, wyekwipuj drużynę, eksploruj świat i broń tego, co stworzyłeś.

### 1.2. Założenia nadrzędne

| Obszar | Założenie | Status |
|---|---|---|
| Grafika | 2.5D, kierunek artystyczny Songs of Conquest | [Z] |
| Świat | Otwarty świat z wieloma osadami | [Z] |
| Uniwersum | Low fantasy, przenikanie konwencji anglosaskiej (Wessex) i germańskiej (Rohan) zależnie od frakcji | [Z] |
| Sterowanie | Jednostki i grupy sterowane na wzór Warcraft III i Polanie II | [Z] |
| Gospodarka | Łańcuchy produkcyjne inspirowane Ósmym Cudem Świata i Cesarzem: Narodziny Państwa Środka | [Z] |
| Walka | Formacje wojskowe, m.in. mur tarcz i piki na sztorc | [Z] |
| Skala | 50–200 mieszkańców; roboczo liczba mieszkańców osady gracza, nie całego świata | [Z] / interpretacja [P] |
| Proporcje | 50% RPG / 50% City Builder | [Z] |
| Czas | Rozgrywka w czasie rzeczywistym z aktywną pauzą i regulacją tempa | [P] |
| Perspektywa | Kamera ortograficzna z wysokiego kąta, środowisko 3D i pikselowe sprite'y | [P] |

### 1.3. Filary projektowe

1. **Każdy człowiek ma znaczenie.** Mieszkańcy mają trwałą tożsamość; są pracownikami, żołnierzami lub towarzyszami, a nie anonimowymi licznikami populacji.
2. **Gospodarka jest widoczna.** Produkcja wymaga surowców, ludzi, czasu i transportu; towary nie teleportują się między budynkami.
3. **RPG i osada są współzależne.** Wyprawy mają konsekwencje gospodarcze; rozwój osady poszerza możliwości drużyny.
4. **Taktyka ponad liczbą kliknięć.** Ustawienie, wyposażenie, morale i formacje są ważniejsze niż ciągłe mikrozarządzanie każdym ciosem.
5. **Wiarygodne low fantasy.** Magia pozostaje rzadka; świat opiera się na pracy, polityce, lokalnych konfliktach i materialnych ograniczeniach.
6. **Kontrola bez przeciążenia.** Gracz może wydać rozkaz pojedynczej postaci, ale przy 200 mieszkańcach większość rutynowych czynności wykonuje AI.

### 1.4. Czego gra nie ma robić

Nie jest klasycznym RTS-em z szybkim tworzeniem jednorazowych jednostek, abstrakcyjną gospodarką ani wyścigiem technologicznym. Nie jest też RPG, w którym osada stanowi wyłącznie dekorację. Nie zakłada na start masowych bitew, wieloosobowości, generowania nieskończonego świata ani pełnej rekonstrukcji historycznej.

## 2. Inspiracje i ich zastosowanie

| Gra / konwencja | Co przejmujemy na poziomie projektu | Czego nie kopiujemy |
|---|---|---|
| Songs of Conquest | Pikselowa diorama, głębia sceny, światło, czytelność obiektów | Assety, UI, frakcje, walka turowa |
| Warcraft III | Zaznaczanie, grupy kontrolne, polecenia kontekstowe, czytelność walki | Masowa produkcja jednostek i konieczność wysokiego APM |
| Polanie II | Przygodowy charakter RTS/RPG, sterowanie postaciami w świecie | Fabuła, postacie, konkretne zasady kampanii |
| Ósmy Cud Świata / Cultures | Indywidualni pracownicy, zawody, fizyczna logistyka | Konieczność ręcznego obsługiwania każdej rutyny |
| Cesarz: Narodziny Państwa Środka | Wieloetapowe łańcuchy, dystrybucja, zapotrzebowanie osad | Bezpośrednie kopiowanie budynków i reguł dystrybucji |
| Wessex / Rohan | Język wizualny, struktury społeczne, kultura materialna | Nazwy, heraldyka i elementy chronionych fikcyjnych uniwersów |

## 3. Doświadczenie gracza i główna pętla

### 3.1. Rola gracza

Gracz rozpoczyna jako przywódca niewielkiej grupy osadników lub drużyny, dysponujący ograniczonym zapasem wyposażenia. Kontroluje bohatera i pozostałe własne jednostki z perspektywy RTS. Rozbudowuje osadę, nawiązuje relacje z sąsiadami, a z czasem może stać się lokalnym możnowładcą, niezależnym gospodarzem, kupcem lub dowódcą.

Bohater jest głównym nośnikiem fabuły i rozwoju RPG, ale gracz nie traci dostępu do interfejsu osady, gdy bohater przebywa poza nią. Śmierć głównego bohatera i zasady sukcesji pozostają do ustalenia; w MVP porażka bohatera kończy próbę lub pozwala wczytać zapis.

### 3.2. Core gameplay loop

```text
Eksploracja i zadania RPG
          ↓
Kontakty, informacje, zasoby, receptury, rekruci
          ↓
Rozbudowa osady → produkcja → transport → wyposażenie
          ↓
Rozwój postaci i szkolenie oddziałów
          ↓
Nowe wyprawy, handel, obrona i wpływy
          ↺
```

Na krótką metę gracz wydaje rozkazy, reaguje na zagrożenia i rozwiązuje problemy produkcyjne. W perspektywie jednej sesji realizuje cel wyprawy, rozbudowuje branżę lub poprawia bezpieczeństwo. Długoterminowo specjalizuje osadę, rozwija postacie i buduje relacje z frakcjami.

### 3.3. Równowaga 50/50

Proporcja nie oznacza obowiązkowego odmierzania czasu spędzonego w każdym trybie. Oznacza równorzędną sprawczość i progresję: żadna warstwa nie powinna stać się zbędna po opanowaniu drugiej. Zadania RPG powinny regularnie otwierać możliwości gospodarcze, a rozwój gospodarki powinien realnie wpływać na wyprawy. Handel stanowi alternatywę dla samowystarczalności, a dyplomacja dla części konfliktów.

## 4. Uniwersum i narracja

### 4.1. Setting

Fikcyjne pogranicze inspirowane wczesnośredniowieczną północno-zachodnią Europą. Dawna władza słabnie, lokalne rody i osady rywalizują o bezpieczeństwo dróg, ziemię, rzeki oraz złoża. Ruiny starszej cywilizacji i opowieści o zjawiskach nadnaturalnych tworzą warstwę tajemnicy.

Nie jest to alternatywna historia Wessex ani adaptacja Śródziemia. Dwie konwencje kulturowe są kierunkami artystycznymi, mogą się mieszać na obszarach handlowych i pogranicznych. Nie należy utożsamiać kultury z moralnością ani determinować osobowości postaci jej pochodzeniem.

### 4.2. Dwie tradycje kulturowe

| Aspekt | Zachodnia — anglosaska / Wessex | Wschodnia — germańska / Rohan |
|---|---|---|
| Architektura | Drewniane domy, strzechy, hale, ufortyfikowane osady, kamienne sanktuaria | Długie domy, zdobione hale na wzgórzach, stajnie, drewniane grody |
| Krajobraz | Mozaika pól, żywopłotów, lasów i dolin rzecznych | Otwarte pastwiska, grzbiety wzgórz, przełęcze i lasy |
| Motywy | Przeploty, ptaki, smoki, geometryczne okucia | Konie, wilki, snycerka, motywy runiczne i solarne |
| Paleta | Ochra, burgund, przygaszony błękit, żelazo | Zieleń, stare złoto, brąz, krem |
| Gospodarka | Zboża, młynarstwo, sukiennictwo, handel | Hodowla, konie, skóry, drewno, metalurgia |
| Organizacja | Lokalne wspólnoty, władza terytorialna, drużyny możnych | Więzi rodowe, osobista lojalność, zgromadzenia, drużyny wodzów |
| Preferencje wojskowe | Piechota, włócznie, mur tarcz | Mobilna piechota, jazda, kliny |

Są to stylizowane archetypy, nie twierdzenia o wyłącznych cechach rzeczywistych ludów. Obie tradycje mają dostęp do podstawowych mechanik i mogą stosować różne formacje. W początkowej wersji różnice dotyczą przede wszystkim wyglądu i lokalnej dostępności towarów; osobne drzewa technologii nie są konieczne.

### 4.3. Frakcje

Kultura i frakcja to osobne pojęcia: kilka frakcji może należeć do jednej tradycji, a osada mieszana może podlegać dowolnej frakcji. Robocze archetypy polityczne: korona, lokalni możni, wolne osady, gildia kupiecka, wspólnota religijna i banici. W MVP wystarczy osada gracza, jedna sąsiednia osada i jedna wroga grupa. Nazwy i kanon fabuły są otwarte.

### 4.4. Magia

Magia jest rzadka i nie zastępuje zwykłego rzemiosła. Potencjalne elementy: rytuały, klątwy, artefakty, duchy i tajemnicze miejsca. Lecznictwo ziołowe nie musi być magią. Powszechne zaklęcia ofensywne i magiczne źródła darmowych zasobów są sprzeczne z podstawową wizją. **[MVP]** bez aktywnego systemu magii; dopuszczalne sugestie narracyjne.

## 5. Świat, czas i osady

Świat jest przestrzennie ciągły z perspektywy gracza, nawet jeśli wewnętrznie składa się z ładowanych obszarów. Osady, trakty, brody, złoża, lasy, ruiny i obozy znajdują się na tej samej mapie rozgrywki. Wyprawa nie przełącza gry do osobnej instancji bitewnej. Projekt nie wymaga na początek proceduralnego generowania świata.

- Region docelowy: roboczo 4–8 osad, z których część może być małymi przysiółkami.
- Osady niezależne mają magazyny, lokalną ofertę handlową, mieszkańców i nastawienie do gracza; ich szczegółowość może być mniejsza niż osady gracza.
- Miejscowości poza aktywnym obszarem aktualizują gospodarkę i zdarzenia w sposób uproszczony. Stan nie jest resetowany po powrocie.
- Kamera jest ograniczona do odkrytej przestrzeni lub widocznych obszarów kontrolowanych przez gracza; osobno należy ustalić mgłę wojny.
- Czas płynie równolegle dla drużyny i osady. Pauza zatrzymuje wszystkie systemy symulacji, pozwalając planować polecenia. Tempo robocze: pauza, 1×, 2×, 4×; szybkie tempo nie zmienia zasad ekonomii.
- **[Później]** pory roku, pogoda wpływająca na gospodarkę, zmiana kontroli terytoriów, migracje i pełna symulacja niezależnych wojen.

**[MVP]** Jedna ręcznie przygotowana mapa z dwiema osadami, lasem, polem uprawnym, złożem rudy, drogą i obozem przeciwników. Prototyp ma sprawdzić, czy wyprawa i gospodarka mogą działać w jednym świecie.

## 6. Postacie i sterowanie

### 6.1. Wspólny model postaci

[Z] Od M3 każdy pracownik ma siłę (STR 1–20). Limit surowców na kurs wynosi `floor(STR / 4)` niezależnie od zawodu. STR poniżej 4 wyklucza pobranie surowca. [P] W prototypie mieszkaniec zaczyna z STR 10.

Każda własna postać ma trwały identyfikator, imię, wygląd, miejsce pobytu, stan zdrowia, ekwipunek, zawód, przydział i doświadczenie. Bohaterowie i towarzysze mają dodatkowo dialogi i rozwój fabularny. Pozostali mieszkańcy używają lżejszego zestawu danych, bez konieczności tworzenia indywidualnych wątków dla wszystkich 200 osób.

| Atrybut | Zastosowanie |
|---|---|
| Siła | Praca fizyczna, udźwig, walka wręcz |
| Zręczność | Precyzja, broń dystansowa, rzemiosło |
| Wytrzymałość | Zdrowie, odporność na zmęczenie |
| Percepcja | Zwiad, polowanie, wykrywanie zagrożeń |
| Inteligencja | Nauka, wiedza, medycyna |
| Charyzma | Dowodzenie, handel, dialogi |

Atrybuty nie mogą dublować każdej umiejętności zawodowej. Przykład: siła wpływa na udźwig, a doświadczenie drwala na wydajność ścinki. Na start wystarczą zdrowie, podstawowa siła bojowa, zawód, umiejętność zawodowa i wyposażenie; pełne sześć atrybutów można odłożyć do etapu RPG.

### 6.2. Role, rozwój i potrzeby

[Z] D13–D17. Biegłość wpływa na tempo i jakość pracy. Wraz z poziomem rozwój zwalnia. Nauczyciel może przyjąć ucznia od poziomu 50 w nauczanej umiejętności. Receptury zaawansowane wymagają odrębnych kwalifikacji. Kowalstwo i płatnerstwo rozwijają się osobno. Przy wybranych pracach zespół przyspiesza jedno wspólne zadanie. Szczegóły opisuje [CHARACTER_DESIGN.md](CHARACTER_DESIGN.md) §4 i §8.6. Krzywa doświadczenia i premie pozostają otwarte.

Postać może być cywilem, członkiem milicji, zawodowym wojownikiem, towarzyszem lub zarządcą. Są to role i przydziały, nie odrębne gatunki jednostek. Zmiana zawodu zachowuje tożsamość, zdrowie, doświadczenie i przedmioty. Umiejętności rosną dzięki wykonywaniu pracy, szkoleniu i wyprawom. Bohater dodatkowo otrzymuje rozwój przez zadania i wybory (szczegółowa krzywa XP do ustalenia).

Potrzeby podstawowe to żywność, odpoczynek i dostęp do schronienia; w MVP aktywna jest tylko potrzeba żywności oraz zdrowie. Niedobory obniżają efektywność i morale, zamiast natychmiast zabijać mieszkańców. Rodziny, wiek, choroby, relacje i rozbudowana psychologia są poza MVP.

### 6.3. Sterowanie RTS

[Z] Po zaznaczeniu mieszkańca gracz wybiera profesję i klika LPM miejsce pracy. Budowniczy zaopatruje i realizuje plan, tragarz dostarcza lub odbiera materiały zgodnie z przydziałem, a drwal pozyskuje drewno w obozie lub produkuje deski w tartaku.

| Wejście | Działanie |
|---|---|
| LPM | Zaznaczenie jednostki lub obiektu |
| LPM + przeciągnięcie | Zaznaczenie wielu własnych jednostek |
| Shift + wybór | Dodanie/usunięcie zaznaczenia |
| PPM na terenie | Ruch |
| PPM na celu | Rozkaz kontekstowy: atak, praca, rozmowa, interakcja |
| Shift + rozkaz | Dodanie do kolejki poleceń |
| Ctrl + 1–9 | Zapis grupy kontrolnej |
| 1–9 | Wybór grupy kontrolnej |
| Dwukrotne użycie numeru grupy | Wycentrowanie kamery |
| Spacja | Aktywna pauza |
| Scroll | Zoom kamery |
| WASD / krawędzie ekranu | Przesuwanie kamery; przewijanie krawędziowe opcjonalne |

Rozkazy są kontekstowe, ale nie mogą zmuszać gracza do niezamierzonych działań. Gracz ma podgląd rozkazu i możliwość jego anulowania. Przy zaznaczeniu mieszanej grupy dostępne akcje zależą od wyposażenia i roli.

### 6.4. Autonomia i priorytety

Jednostki bez rozkazów wykonują przydzielone obowiązki. Bezpośredni rozkaz gracza przerywa rutynę; po zakończeniu polecenia postać wraca do pracy, o ile nie ma zmienionego przydziału. Polecenie nie powinno być natychmiast anulowane przez AI. Przykładowa hierarchia: rozkaz bezpośredni → stan awaryjny / zdefiniowana reakcja na zagrożenie → pilna potrzeba → praca → odpoczynek. Niebezpieczeństwo podczas pracy skutkuje ostrzeżeniem, ucieczką lub reakcją straży zgodnie z polityką osady.

## 7. Budownictwo i osadnictwo

[Z, DOC] D04–D06. Budynek można modernizować bez wyburzenia. Dobudówki rozszerzają jego funkcje. Ciosany kamień, cegły, dachówki i materiały premium pozwalają podnosić standard. Domy wyższych poziomów mają większe wymagania estetyczne. Liczba poziomów pozostaje otwarta. Zob. [BUILDING_DESIGN.md](BUILDING_DESIGN.md) §1–4 i §8–9.

[Z] D13, PRD-06. Mistrz budowy może zaoszczędzić część dostarczonych materiałów. Niewykorzystany zapas pozostaje na placu do odbioru. Zespół rozlicza go raz. Progi i sposób obliczenia są otwarte.

Gracz rozmieszcza budynki, wyznacza drogi, pola, strefy magazynowe i miejsca obrony. Proponowany model: teren z ukrytą siatką logiczną, swobodnie wyglądające położenie budynków z przyciąganiem do siatki, obrót skokowy i kontrola dostępności wejścia.

Budowa przebiega etapowo: wybór lokalizacji → zatwierdzenie planu → dostarczenie materiałów → praca budowniczego → uruchomienie. Budynek nie powstaje bez wymaganych materiałów. Plan można anulować, a niedostarczone materiały pozostają w magazynie; już dostarczone odzyskuje się poprzez transport. Reguła odzysku materiałów użytych do budowy zostanie ustalona przy balansowaniu.

| Kategoria | Przykłady docelowe |
|---|---|
| Mieszkalne | Chata, dom, hala wspólnoty |
| Wydobywcze | Obóz drwali, kamieniołom, kopalnia |
| Rolnicze | Pole, gospodarstwo, pastwisko |
| Przetwórcze | Tartak, młyn, piekarnia, garbarnia, huta |
| Rzemieślnicze | Warsztat, kuźnia, szwalnia, płatnerz |
| Logistyczne | Skład, spichlerz, magazyn, targ |
| Usługowe | Studnia, karczma, lecznica, sanktuarium |
| Wojskowe | Plac ćwiczeń, strażnica, stajnia, palisada, brama |

Budynki mają miejsce pracy, wejście, ograniczone bufory wejściowe i wyjściowe, liczbę stanowisk, recepturę oraz priorytet. Rozwój osady wynika z jakości infrastruktury, dostępności specjalistów, zasobów i relacji, a nie sztywnej ery technologicznej. Pracownicy są przypisywani bezpośrednio lub przez panel zawodów.

## 8. Ekonomia, produkcja i logistyka

### 8.1. Zasady

[Z] D03, [PRODUCTION_DESIGN.md](PRODUCTION_DESIGN.md) §1. Drwal pozyskuje drewno (`wood`). Tartak przerabia je na deski (`plank`). Oba towary mają osobne zapasy i rezerwacje. Drewno, węgiel drzewny i węgiel kamienny są paliwami. Każda receptura określa dopuszczalne paliwa. §8.5 podaje liczby robocze, bez ustalania przelicznika dawnych zapasów.

Wszystkie fizyczne towary są przypisane do lokalizacji: złoża, budynku, magazynu, ekwipunku jednostki lub transportu. Globalny licznik prezentuje agregat, ale nie jest magazynem. Po rezerwacji surowca przez zadanie transportowe nie może on zostać przydzielony drugiemu zadaniu. Przeniesienie materiałów jest zmianą właściciela/lokalizacji, nie tworzeniem kopii.

Produkcja działa na recepturach opisujących wejścia, wyjścia, czas pracy, stanowisko, wymagania zawodowe i pojemność buforów. Cykl rozpoczyna się po rezerwacji wejść i miejsca na wynik; w trakcie pracy wejścia są niedostępne dla innych zadań, a na końcu zostają zużyte i powstaje produkt. Przerwanie cyklu zwalnia rezerwacje lub zachowuje postęp zgodnie z regułą receptury; MVP zwalnia rezerwację i resetuje postęp bez duplikacji.

### 8.2. Docelowe łańcuchy

| Branża | Przepływ |
|---|---|
| Drewno | Drwal → drewno → tartak → deski → budowa / warsztat |
| Żywność | Pole → zboże → młyn → mąka → piekarnia → chleb → konsumpcja |
| Metalurgia | Kopalnia → ruda; drewno → węgiel drzewny; ruda + paliwo → huta → żelazo → kuźnia |
| Zbrojenia | Drewno + żelazo → włócznie; drewno + skóra + żelazo → tarcze |
| Włókiennictwo | Len → przędza → tkanina → ubrania / przeszywanice |
| Łowiectwo | Zwierzyna → mięso + surowe skóry → garbarnia → skóra |
| Budownictwo | Kamień + deski; glina → cegły (opcjonalnie dla wybranych budynków) |
| Hodowla | Pasza → zwierzęta → mięso, skóry, wełna lub konie |
| Alchemia | Zioła → ekstrakty → środki lecznicze |

### 8.3. Transport

[Z] Kilku pracowników może równocześnie przenosić materiały na ten sam plac. Każdy rezerwuje własną partię. Suma dostarczonych i zarezerwowanych materiałów nie przekracza zapotrzebowania.

Transport stanowi osobny rodzaj pracy. Tragarz pobiera zarezerwowany towar z dostępnego źródła, fizycznie przenosi go po mapie i dostarcza do celu. Magazyn może przyjmować tylko wybrane kategorie towarów; gracz ustawia minimalny zapas, limit oraz priorytet. Ładowność i droga wpływają na wydajność. Wozy i złożone szlaki handlowe pojawiają się później.

[Z] Tragarz magazynu odbiera lokalne produkty do własnego magazynu. Tragarz warsztatu lub placu zaopatruje wyłącznie swoje miejsce pracy. Budowniczy najpierw dostarcza brakujące materiały na własny plac, jeśli kurs jest wykonalny. W warsztacie bez przypisanego tragarza materiały przynoszą sami rzemieślnicy. Chwilowa nieobecność tragarza nie zmienia przydziału.

Przykładowo mąkę do piekarni przynosi jej tragarz lub, przy braku przydziału, piekarz. Jeśli cel jest pełny, transport nie zostaje rozpoczęty; jeśli cel przestaje istnieć w trakcie, ładunek jest przekierowany lub zwracany. Brak drogi, pracownika albo zapasów generuje komunikat o przyczynie przestoju.

### 8.4. Sterowanie gospodarką

[Z, DOC] D01–D02. Środek transportu tragarza stanowi mobilny magazyn. Dla każdego towaru magazyn ma jedną z polityk „Przyjmuj”, „Nie przyjmuj”, „Pozyskaj” lub „Pozbądź się”. Gracz osobno decyduje, czy towar wolno dostarczać do konsumpcji.

[Z, DOC] D07–D12. Stragany na placu targowym i punkty sprzedaży warsztatów rozprowadzają towary. Dom zaopatrują kobiety i dzieci, przydzielony tragarz lub domokrążca. Mieszkańcy preferują posiłek w domu. Karczma sprzyja kontaktom społecznym. Dieta obejmuje sześć kategorii, wymaga wody i zbóż. Dobra luksusowe podnoszą poprawną dietę łącznie o jeden poziom, najwyżej do 6. Zob. [ECONOMY_DESIGN.md](ECONOMY_DESIGN.md) §6.6 i §11.

Gracz wybiera recepturę i priorytet, przypisuje pracowników, ustala docelowy zapas i może wstrzymać produkcję. Docelowy zapas obejmuje gotowe produkty w dostępnych magazynach oraz zarezerwowany wynik produkcji, żeby nie uruchamiać nadmiernej liczby cykli. Towary zablokowane na potrzeby kontraktów lub transportu są widoczne osobno.

Proponowane poziomy priorytetu: niski, normalny, wysoki, pilny. Wśród zadań tego samego priorytetu system preferuje starsze zadania i sensowną odległość. Produkcja, która nie ma wejść lub miejsca na wynik, nie blokuje innych dostępnych prac.

### 8.5. Przykładowe receptury do testów

Jednostki są umowne, a czas podany w minutach symulacji. Receptury mają służyć do sprawdzenia przepływu zasobów, nie odtwarzać historycznej wydajności.

| Stanowisko | Wejście | Wyjście | Czas |
|---|---|---|---:|
| Obóz drwali | Dostępne drzewo | 2 drewna | 10 min |
| Tartak | 2 drewna | 4 deski | 10 min |
| Pole | Dojrzała uprawa | 4 zboża | 20 min zbioru |
| Młyn | 4 zboża | 4 mąki | 10 min |
| Piekarnia | 2 mąki | 4 chleby | 10 min |
| Kopalnia | Dostępne złoże | 2 rudy | 15 min |
| Węglarz | 2 drewna | 2 węgle drzewne | 10 min |
| Huta | 2 rudy + 1 węgiel drzewny | 2 żelaza | 20 min |
| Kuźnia | 1 drewno + 1 żelazo | 1 włócznia | 15 min |

W MVP woda i opał piekarni są abstrahowane. Pole jest odnawialnym źródłem zboża z prostym czasem odrostu; nasiona, sezonowość, żyzność, zaawansowane paliwa i zużycie narzędzi są późniejsze. Roboczo 1 chleb pokrywa dzienną potrzebę jednej postaci; zapasy początkowe i długość doby należy skalibrować z czasem transportu, wzrostem upraw i tempem gry. Zasady zużycia żywności powinny być jednakowe niezależnie od prędkości symulacji.

### 8.6. Handel

Towary mogą być sprzedawane i kupowane między osadami. W MVP handel odbywa się w punkcie handlowym po dostarczeniu towaru przez drużynę; otrzymany ekwipunek lub surowce znajdują się fizycznie w punkcie odbioru albo u postaci. Waluta może być abstrakcyjnym licznikiem dostępnym graczowi. Późniejsze rozszerzenia: dynamiczne ceny, karawany, kontrakty, cła, reputacja, ryzyko zerwania dostaw.

## 9. Wojsko i walka

### 9.1. Rekrutacja i wyposażenie

Wojsko powstaje przez przydzielenie roli istniejącym postaciom, szkolenie i wydanie wyposażenia z rzeczywistego zapasu. Mobilizacja pracowników zmniejsza dostępną siłę roboczą, a demobilizacja przywraca poprzedni zawód bez utraty zdobytych umiejętności. Straty wojskowe są również stratami gospodarczymi. Zawodowi wojownicy i milicjanci różnią się czasem szkolenia, kosztem utrzymania i dyscypliną.

Podstawowe sloty wyposażenia: broń główna, druga ręka (np. tarcza), pancerz, hełm, wyposażenie użytkowe. Broń dwuręczna blokuje slot drugiej ręki. Rola bojowa wynika z wyposażenia i wyszkolenia, nie z konieczności wymiany postaci na inną klasę jednostki.

W MVP: włócznik, tarczownik z bronią jednoręczną, łucznik. Długie piki, kawaleria i rozbudowana amunicja po potwierdzeniu podstawowej walki; mechanika piki na sztorc zostaje sprawdzona z długą bronią drzewcową w technicznym prototypie. Wygląd broni i tarczy musi odpowiadać rzeczywistemu wyposażeniu.

### 9.2. Oddział i formacje

Oddział jest grupą rzeczywistych postaci. Gracz zaznacza jednostki, wybiera formację, kierunek frontu i cel. Każdy członek otrzymuje własne miejsce w szyku; jednostki nie teleportują się do pozycji ani nie przenikają celowo przez inne jednostki. Po dojściu do miejsc oddział przyjmuje postawę właściwą dla formacji. Polecenie ruchu zachowuje szyk w miarę możliwości; przeszkody mogą wymusić przejście w luźniejszy szyk i ponowne sformowanie.

| Formacja | Warunek / działanie | Kompromis | Etap |
|---|---|---|---|
| Linia | Dowolna piechota; równoległy front | Mała głębokość | MVP |
| Kolumna | Dowolny oddział; wąski front | Słaba gotowość do starcia | MVP |
| Mur tarcz | Przedni szereg wyposażony w tarcze; zwarta pozycja | Wolniejszy ruch, słabsza osłona boków | MVP |
| Piki na sztorc | Przedni szereg wyposażony w odpowiednią broń drzewcową; postawa obronna | Mała mobilność, wymaga utrzymania kierunku | MVP: uproszczona postawa |
| Szyk rozproszony | Większe odstępy | Mniejsza spójność | Później |
| Klin piechoty / jazdy | Ustawienie z wysuniętym środkiem | Trudniejsze utrzymanie spójności | Później |
| Krąg obronny | Osłona wielu kierunków | Ograniczony ruch | Później |
| Szyk mieszany | Tarczownicy z przodu, broń drzewcowa i strzelcy w kolejnych szeregach | Większe wymagania organizacyjne | Później |

Formacje są ogólnodostępnymi mechanikami, a kultura może wpływać na preferencje i dostępność szkolenia, nie na arbitralną blokadę. Jeśli brakuje odpowiednio wyposażonych jednostek, UI wyjaśnia problem i proponuje zwykłą linię. Nie przyznaje pełnego efektu formacji niekwalifikującemu się oddziałowi.

### 9.3. Spójność i rozkazy

Spójność jest stanem oddziału wynikającym z odsetka żywych członków znajdujących się odpowiednio blisko swoich pozycji i ustawionych we właściwym kierunku. Uproszczony model MVP: spójność 0–1, stan sformowany po przekroczeniu 0,8, utrata stanu po spadku poniżej 0,6. Progi są robocze. Bonus formacji działa tylko w odpowiednim stanie i dla kwalifikujących się jednostek; efekt frontalny nie obowiązuje przy trafieniu z boku lub tyłu. Straty powodują uzupełnianie luk podczas przegrupowania, nie natychmiastowe przesuwanie postaci.

Rozkazy: ruch, atak, zatrzymaj, utrzymaj pozycję, przyjmij formację, przegrupuj się, odwrót. W rozkazie utrzymania pozycji jednostki nie ścigają wroga poza szykiem. Swobodny atak pozwala zerwać szyk. Interfejs pokazuje kierunek frontu, podgląd rozstawienia i stan spójności. Gracz może zmienić szerokość szyku później; w MVP jest dobierana automatycznie do liczebności.

### 9.4. Model walki

Walka odbywa się w czasie rzeczywistym i korzysta z czasu symulacji, nie liczby klatek na sekundę. Każda jednostka ma zdrowie, obrażenia, czas między atakami, zasięg i wartość ochrony. Atak jest możliwy tylko na kwalifikujący się cel w zasięgu. Animacja sygnalizuje akcję, a wynik wynika z reguł walki. MVP stosuje deterministyczne obrażenia z modyfikatorami, bez konieczności implementacji losowych trafień i skomplikowanych stref ran.

Przykładowy model do testów: obrażenia bazowe × modyfikator wyszkolenia × modyfikator sytuacji × (1 − redukcja pancerza). Redukcja jest ograniczona do przedziału 0–0,8. Frontalna ochrona muru tarcz może dodatkowo mnożyć otrzymane obrażenia przez 0,7; wartość wyłącznie do kalibracji. Obrona bronią drzewcową ma mieć własny warunek gotowości i kierunku, zamiast uniwersalnego bonusu przeciw wszystkim przeciwnikom. Pełne starcia z jazdą są poza MVP.

Morale i zmęczenie ograniczają zdolność oddziałów do długiej walki. MVP: prosty wskaźnik morale oddziału reagujący na straty; niski poziom może wywołać odwrót. Docelowo uwzględnia obecność dowódcy, zaopatrzenie, zmęczenie, zwycięstwa, straty i oskrzydlenie. Efekty dowódców nie mogą zastępować wyszkolenia ani wyposażenia. Zaawansowane rany, medycyna pola walki i bitwy oblężnicze są późniejsze.

## 10. RPG, zadania i progresja

[Z, DOC] D18. Wybrane profesje mogą przyjąć zamówienie specjalne od poziomu 75 w odpowiedniej umiejętności i po spełnieniu wymagań receptury. Gracz wybiera przedmiot i może dodać składniki specjalne. Wykonawca tworzy indywidualny egzemplarz o większej wartości i losowanych premiach. Zob. [RPG_DESIGN.md](RPG_DESIGN.md) §1–4.

### 10.1. Drużyna

Drużyna RPG to wybrana grupa złożona z bohatera i towarzyszy, roboczo 1–8 postaci. Używa tego samego sterowania co wojsko i może walczyć w formacji. Każdy towarzysz posiada indywidualne predyspozycje, doświadczenie i wyposażenie; w dalszych etapach także osobistą historię i poglądy. Oddzielny panel wyprawy umożliwia szybki dostęp do członków grupy, bez odcinania zarządzania osadą.

### 10.2. Rozwój

Rozwój ma trzy równoległe osie: postać (atrybuty, umiejętności, ekwipunek), osada (infrastruktura, produkcja, populacja) i pozycja w świecie (reputacja, kontakty, umowy). Nagrody z jednej osi powinny otwierać możliwości na pozostałych. Przykład: zaprzyjaźniony kowal udostępnia recepturę, a nie magicznie tworzy wyposażenie dla całej armii.

Unikać skalowania wszystkich przeciwników automatycznie do poziomu bohatera. Siłę zagrożeń komunikować przez wygląd wyposażenia, zwiad i opis zadania. Gracz może wrócić do trudnego miejsca po przeszkoleniu i wyposażeniu ludzi.

### 10.3. Zadania i dialogi

Zadania mogą mieć cele eksploracyjne, gospodarcze, dyplomatyczne i bojowe. System zadania przechowuje stan, warunki ukończenia i konsekwencje; cele reagują na rzeczywiste zmiany świata. Nagroda zostaje przyznana tylko raz. Dialogi mogą zawierać wybory i sprawdzanie umiejętności lub reputacji, ale w MVP wystarczy prosty wybór przyjęcia lub odrzucenia zadania oraz jeden dialog zakończenia.

| Przykładowy typ zadania | Powiązanie z osadą |
|---|---|
| Dostawa żywności | Wymaga produkcji i fizycznego przewiezienia zapasu |
| Oczyszczenie traktu | Odblokowuje bezpieczniejszą trasę do sąsiada |
| Poszukiwanie specjalisty | Pozwala rekrutować pracownika i uruchomić nową branżę |
| Obrona sąsiadów | Wzmacnia relacje i dostęp do handlu |
| Eksploracja ruin | Dostarcza wiedzy, receptur lub rzadkiego wyposażenia |

**[MVP]** Jedno pełne zadanie: sąsiednia osada zamawia chleb; po dostarczeniu nagradza gracza rudą żelaza lub walutą, za którą można ją kupić. Gracz uruchamia produkcję włóczni, wyposaża i formuje oddział, pokonuje przeciwników na trakcie i wraca do własnej osady. Opcjonalne dodatkowe zadanie nie może blokować ukończenia prototypu. Fabuła właściwa powstanie po potwierdzeniu mechanik.

## 11. Frakcje, reputacja i polityka

Każda osada należy do frakcji lub pozostaje niezależna. Gracz może utrzymywać relacje z osadami i frakcjami. Robocza skala nastawienia: wrogie, nieufne, neutralne, przyjazne, sojusznicze. Reputacja wpływa na dostęp do usług, ceny, zadania i ewentualny dostęp do ziemi. Konflikty mają konsekwencje, ale pojedynczy incydent nie powinien automatycznie tworzyć globalnej wojny bez czytelnej informacji.

**[MVP]** Jedna neutralna osada z ofertą handlową i zadaniem oraz grupa wrogich postaci. Bez pełnej dyplomacji, symulacji królestw, podatków, polityki wewnętrznej i wojen NPC. W dalszej produkcji frakcje otrzymują własne cele, zasoby, interesy i reakcje na działania gracza.

## 12. Kierunek artystyczny i audio

### 12.1. Grafika

Docelowy efekt: animowana pikselowa diorama inspirowana Songs of Conquest, nie kopia jego assetów. Warstwa wizualna łączy sprite'y o wyrazistych sylwetkach z przestrzennym terenem, światłem, cieniem i atmosferą. Propozycja techniki: ortograficzna kamera nad światem 3D, sprite'y postaci ustawione w przestrzeni, budynki jako sprite'y wielowarstwowe lub stylizowane modele z pikselowymi teksturami. Dokładna metoda budynków zależy od testu sortowania, cieni i pipeline'u assetów.

| Element | Wytyczna |
|---|---|
| Sylwetki | Zawód i wyposażenie czytelne bez otwierania karty postaci |
| Sprite'y | Spójna skala i gęstość pikseli; test 32–64 px wysokości postaci jako punkt wyjścia |
| Animacja | Docelowo 8 kierunków; MVP 4 lub lustrzane klatki, jeśli zapewniają czytelność |
| Kamera | Stały kąt i kierunek jako domyślny; zoom w ograniczonym zakresie |
| Budynki | Czytelne wejścia, funkcja i obszar zajętości; efekt zasłonięcia postaci rozwiązany wizualnie |
| Paleta | Naturalne, wyraziste barwy, zróżnicowanie kultur i biomów |
| Oświetlenie | Światło słoneczne, cienie, ciepłe lokalne źródła, mgła i atmosfera |
| Efekty | Dym, kurz, iskry, ruch traw, woda; nie mogą utrudniać selekcji |
| Interfejs | Funkcjonalne panele o prostych ramach inspirowanych pergaminem, drewnem i metalem |

Priorytet: czytelność nad detalem, stabilny obraz bez migotania pikseli, brak niezamierzonego rozmycia i dobra widoczność formacji. Na początku należy przygotować małą scenę referencyjną z kilkoma sprite'ami, budynkiem, drzewami i oświetleniem. Nie produkować pełnego zestawu assetów przed zatwierdzeniem efektu graficznego.

### 12.2. Audio

Warstwa środowiskowa: wiatr, ptaki, deszcz, odgłosy pracy, kroki, targ i ognisko. Muzyka instrumentalna inspirowana brzmieniami dawnych instrumentów, z oddzielną intensywnością eksploracji i zagrożenia. Czytelne sygnały rozkazów, ukończenia produkcji, braku zasobów i ataku. MVP może używać licencjonowanych zastępczych efektów; nagrania dialogów poza zakresem.

## 13. UX i interfejs

Jedna warstwa sterowania dla RPG i osady — nie dwa rozłączne tryby gry. Informacje kontekstowe pojawiają się w zależności od zaznaczenia.

| Panel | Funkcja |
|---|---|
| Górny pasek | Czas, tempo gry, dostępne zapasy, populacja, alarmy |
| Dolny panel | Zaznaczenie, portrety, rozkazy, formacje, zdrowie |
| Karta postaci | Atrybuty, umiejętności, ekwipunek, przydział |
| Karta budynku | Receptura, wejścia/wyjścia, pracownicy, status i priorytet |
| Zarządzanie osadą | Lista zawodów, przydziały, bezrobotni, priorytety pracy |
| Gospodarka | Dostępne / zarezerwowane zapasy, produkcja, konsumpcja, przestoje |
| Budowa | Kategorie, koszty, podgląd i obrót budynku |
| Dziennik RPG | Cele zadań, informacje o frakcjach i historia dialogów |
| Mapa / minimapa | Odkryty teren, osady, własne jednostki i ostrzeżenia |

Przy skalowaniu populacji gracz może masowo przydzielać zawody, wyszukiwać postacie, zapisywać grupy i ustalać limity produkcji. Alarmy powinny być grupowane (np. „3 budynki bez mąki”), z możliwością przejścia do przyczyny. Panel zasobów musi wyjaśniać, dlaczego towar istnieje, lecz nie jest dostępny (np. rezerwacja, transport, lokalizacja). Powiadomienia bojowe są nadrzędne wobec rutynowych informacji.

Dostępność: skalowanie UI, możliwość zmiany skrótów, czytelny kontrast, ikony wraz z tekstem i informacje nieoparte wyłącznie na kolorze. Aktywna pauza pozwala podejmować decyzje bez presji zręcznościowej. Język roboczy gry: polski; angielski jako późniejsza lokalizacja. Teksty i nazwy powinny być oddzielone od logiki gry.

## 14. Zapis, porażka i trwałość świata

Zapis obejmuje czas gry, stan losowości (jeżeli używany), postacie, wyposażenie, przydziały, pozycje, budynki, zasoby, transporty i rezerwacje, odkryty świat, zadania, relacje oraz stan oddziałów. Odczyt nie może duplikować materiałów ani resetować ukończonych zadań. Jeśli zadanie w trakcie nie daje się wznowić, zapis ma zachować towary i bezpiecznie zwolnić rezerwacje. Zapisy powinny posiadać numer wersji schematu.

MVP: ręczny zapis i odczyt jednego slotu w trakcie normalnej rozgrywki, z możliwością rozpoczęcia nowej gry. Test obejmuje również zapis podczas produkcji i transportu. Autosave, wiele slotów i migracja zapisów pomiędzy wydaniami później.

Porażki ekonomiczne powinny być odwracalne w większości sytuacji (handel, demobilizacja, ograniczenie produkcji). Utrata wszystkich zdolnych do działania postaci lub głównego bohatera w MVP może kończyć sesję. Docelowe warunki zwycięstwa, sukcesja i ewentualny tryb sandbox są otwarte.

## 15. Zakres MVP i skala docelowa

MVP ma udowodnić działanie jednej kompletnej pętli RPG–gospodarka–walka. Nie jest pomniejszoną wersją wszystkich docelowych systemów.

| Element | MVP | Docelowa hipoteza |
|---|---|---|
| Świat | 1 mapa, 2 osady i obóz przeciwników | Otwarty świat; 4–8 osad na region |
| Populacja gracza | 12–20; osobny test obciążenia 50 i 200 | 50–200 |
| Drużyna RPG | 1 bohater i 1–3 towarzyszy | 1–8 postaci |
| Przeciwnicy | 4–8 jednostek | Zależnie od regionu i zagrożenia |
| Budynki | 10–12 archetypów funkcjonalnych | 40–60 |
| Towary | Około 12–16 | 80–120 |
| Zawody | 8–10 (możliwe łączenie funkcji) | 25–40 |
| Łańcuchy | Drewno, chleb, włócznie z metalurgią | Zróżnicowane branże |
| Formacje | Linia, kolumna, mur tarcz, postawa broni drzewcowej | Szyk rozproszony, kliny, krąg, szyki mieszane |
| Zadania | 1 kompletny wątek testowy | Sieć lokalnych zadań i historia regionu |
| Kultury | Wspólne mechaniki, 2 wizualne próbki | Dwie rozwinięte tradycje i wiele frakcji |
| Grafika | Graybox i scena referencyjna pixel art 2.5D | Spójny zestaw docelowych assetów |

### 15.1. Minimalny zestaw budynków i danych

Magazyn, chata, obóz drwali, tartak, pole/gospodarstwo, młyn, piekarnia, kopalnia, węglarz, huta, kuźnia, punkt handlowy. Plac ćwiczeń może początkowo być strefą zamiast budynku. Młynarz, piekarz, drwal, rolnik, górnik, rzemieślnik, tragarz, budowniczy i wojownik mogą dzielić wspólny system przydziału; rzemieślnik obsługuje hutę lub węglarnię, a kowal pracuje w kuźni.

Towary minimalne: drewno, deski, zboże, mąka, chleb, ruda, węgiel drzewny, żelazo, włócznia, tarcza, broń jednoręczna, łuk, pancerz. Tarcze, łuki, miecze i pancerze dostępne z zapasu startowego lub handlu; ich własne receptury poza podstawowym MVP. Waluta jako licznik niefizyczny.

Start testowy: bohater, dwóch towarzyszy, dwunastu osadników; magazyn, chata i początkowy zapas drewna, żywności oraz kilku kompletów wyposażenia. Reszta branż wymaga rozbudowy. Współczynniki produkcji i zapas początkowy ustalać tak, by głód nie kończył pierwszego testu przed uruchomieniem piekarni.

### 15.2. Kryteria akceptacji MVP

| ID | Test | Warunek zaliczenia |
|---|---|---|
| A01 | Sterowanie | Gracz zaznacza 20 jednostek prostokątem, tworzy grupę, wydaje i kolejkuje rozkazy. |
| A02 | Nawigacja | Jednostki omijają przeszkodę, docierają do celu i nie pozostają trwale zablokowane. |
| A03 | Formacje | Oddział 8 osób przyjmuje linię i kolumnę, zmienia kierunek oraz ponownie formuje szyk po ruchu. |
| A04 | Wyposażenie | Oddział z wymaganymi tarczami lub bronią drzewcową przyjmuje właściwą postawę; oddział bez wyposażenia nie uzyskuje jej efektu. |
| A05 | Budowa | Plan budynku otrzymuje materiały fizycznie i kończy się dopiero po ich dostarczeniu oraz wykonaniu pracy. |
| A06 | Produkcja | Co najmniej trzy pełne cykle zboże → mąka → chleb przebiegają automatycznie po przydziale pracy i transportu. |
| A07 | Integralność towarów | Dwa zadania nie mogą pobrać tej samej porcji zapasu; przerwanie dostawy nie duplikuje ani bez powodu nie usuwa towaru. |
| A08 | RPG i handel | Drużyna dociera do sąsiedniej osady, rozmawia z NPC, dostarcza chleb i otrzymuje nagrodę dokładnie raz. |
| A09 | Mobilizacja | Co najmniej 4 osadników zmienia rolę na żołnierzy, otrzymuje fizyczne wyposażenie, a po demobilizacji wraca do pracy. |
| A10 | Walka | Oddział pokonuje lub przegrywa starcie; utrata członka aktualizuje populację, wyposażenie i obsadę miejsca pracy. |
| A11 | Symulacja równoległa | Produkcja w osadzie postępuje podczas wyprawy i zatrzymuje się w aktywnej pauzie. |
| A12 | Zapis | Po wczytaniu zachowano stan postaci, zasobów, budynków, zadania i trwającej dostawy; brak duplikacji. |
| A13 | Skalowanie | Osobny scenariusz z 50 i 200 autonomicznymi postaciami mierzy FPS, czas symulacji i opóźnienie rozkazów. Wyniki udokumentowane, próg sprzętowy do TDD. |
| A14 | Pełna pętla | Nowa gra → produkcja chleba → zadanie i handel → włócznie → oddział → starcie → powrót do osady, bez użycia konsoli. |
| A15 | 2.5D | Scena referencyjna pokazuje czytelne sprite'y, wysokość terenu, budynek, cienie i selekcję przy kilku poziomach zoomu. |

## 16. Roadmapa funkcjonalna

| Kamień milowy | Zakres | Warunek przejścia |
|---|---|---|
| M0 — Fundament | Repozytorium, scena testowa, kamera, test kierunku 2.5D | A15 i możliwość uruchomienia projektu |
| M1 — Jednostki | Zaznaczanie, polecenia, nawigacja, grupy, wspólny model postaci | A01–A02 |
| M2 — Formacje | Pozycje w szyku, obrót, spójność, podstawowe wyposażenie, postawy | A03–A04 |
| M3 — Gospodarka | Budowanie, zapasy, receptury, przydziały, tragarze | A05–A07 |
| M4 — RPG i walka | Dialog, zadanie, handel, mobilizacja, obrażenia, podstawowe morale | A08–A10 |
| M5 — Integracja | Druga osada, równoległa symulacja, pauza, zapis | A11–A12 i A14 |
| M6 — Walidacja | Test populacji, użyteczność, poprawa czytelności i balansu | A13; wszystkie wcześniejsze testy ponownie zaliczone |
| M7 — Rozbudowa | Towarzysze, frakcje, nowe branże, szerszy świat, jazda, grafika docelowa | Decyzja po playtestach, osobna specyfikacja |

Nie dodawać następnego dużego systemu, dopóki poprzedni nie ma scenariusza testowego. Wczesne etapy mogą korzystać z szablonów geometrycznych i zastępczych sprite'ów. Terminy i budżet produkcji nie są określone; roadmapa jest sekwencją zależności, nie harmonogramem kalendarzowym.

## 17. Balans i playtesty

Pomiary nie służą wyłącznie wydajności technicznej, lecz przede wszystkim sprawdzeniu, czy dwa filary gry faktycznie są współzależne.

| Obserwacja | Pytanie projektowe |
|---|---|
| Czas do pierwszego chleba | Czy gospodarka uruchamia się bez nadmiernego oczekiwania? |
| Odsetek czasu pracy i transportu | Czy fizyczna logistyka daje decyzje, czy tylko opóźnia produkcję? |
| Przyczyny przestojów | Czy gracz rozumie i potrafi usunąć blokadę? |
| Mobilizacja i demobilizacja | Czy wojna ma widoczny, ale odwracalny koszt gospodarczy? |
| Czas formowania i stan spójności | Czy formacje są responsywne i zrozumiałe? |
| Wpływ szyku na wynik starcia | Czy użycie formacji ma znaczenie przy podobnym wyposażeniu i liczebności? |
| Czynności RPG a gospodarcze | Czy obie warstwy są dobrowolnie używane i wzajemnie się wspierają? |
| Liczba ręcznych interwencji | Czy osada działa w trakcie wyprawy bez ciągłego mikrozarządzania? |

Pierwsze playtesty wykonywać na stałych scenariuszach i zapisywać obserwacje. Nie dobierać arbitralnie dziesiątek parametrów naraz. Preferować korekty receptur, tempa, pojemności i priorytetów poprzez dane bez modyfikacji logiki. Przed rozbudową zawartości należy potwierdzić, że podstawowa pętla jest interesująca.

## 18. Ryzyka i zasady ograniczania zakresu

| Ryzyko | Odpowiedź projektowa |
|---|---|
| 200 postaci i wiele osad przeciąża symulację | Pełna szczegółowość tam, gdzie jest potrzebna; uproszczone odległe osady; wczesny benchmark |
| Nawigacja i formacje blokują się w zabudowie | Test przeszkód i wąskich przejść od M1–M2; możliwość rozluźnienia i odtworzenia szyku |
| Fizyczne towary prowadzą do zatorów i duplikacji | Rezerwacje, pojemności, diagnostyka przestojów, test zachowania zapasów |
| RPG i city builder konkurują o uwagę | Autonomia, aktywna pauza, priorytety i grupowanie alarmów; wspólne cele progresji |
| Postacie wymagają zbyt wielu animacji | Wspólny szkielet sprite'ów, ograniczony zestaw kierunków MVP i test pipeline'u przed masową produkcją |
| Projekt rozrasta się wraz z sugestiami AI | Zamrożony zakres kamienia milowego; nowe pomysły do backlogu, nie do bieżącej implementacji |
| Inspiracja wizualna zbyt bliska pierwowzorom | Własna symbolika, palety, nazewnictwo i assety; kontrola licencji materiałów zewnętrznych |
| Zapis łamie się po kolejnych zmianach | Wersjonowanie formatu i testy odczytu; brak nieuzasadnionej obietnicy zgodności starych zapisów |

## 19. Decyzje otwarte

| Priorytet | Decyzja | Aktualna propozycja |
|---|---|---|
| Wysoki | Czy limit 50–200 oznacza jedną osadę, czy wszystkie osady gracza? | Jedna główna osada, test 200 aktywnych własnych postaci |
| Wysoki | Czy gracz posiada jednego protagonistę, czy kontroluje ród/dynastię? | Jeden bohater i rekrutowani towarzysze |
| Wysoki | Czy świat jest ciągły czy składa się z map regionalnych? | Ciągłe doświadczenie gracza, wewnętrznie możliwy podział na regiony |
| Wysoki | Dokładna implementacja stylu 2.5D | Świat 3D + sprite'y, kamera ortograficzna; do walidacji sceną referencyjną |
| Wysoki | Budowanie siatkowe czy całkowicie swobodne? | Ukryta siatka logiczna |
| Wysoki | Jak bardzo trwałe są śmierć i straty? | Trwałość śmierci NPC, odczyt zapisu po porażce bohatera |
| Średni | System czasu, długość doby, tempo | Pauza i 1×/2×/4×; długość doby do testów |
| Średni | Forma narracji: sandbox, kampania, hybryda | Sandbox z głównym konfliktem i lokalnymi wątkami |
| Średni | Właściwa nazwa gry i kultur | Marchia i robocze określenia geograficzne |
| Średni | Zakres i natura magii | Rzadkie rytuały i artefakty; poza MVP |
| Średni | Pozyskiwanie nowych mieszkańców | Rekrutacja i migracja; rodziny później |
| Średni | Zasady zwycięstwa i zakończenia rozgrywki | Otwarta progresja; do ustalenia po prototypie |
| Średni | Minimalna konfiguracja PC i docelowa wydajność | Ustalenie sprzętu referencyjnego w TDD |

## 20. Handoff dla Codex

1. Umieść `GDD.md` w głównym katalogu projektu Godot jako dokument intencji projektowej.
2. Przed implementacją opracuj `TDD.md` (architektura systemów, dane, nawigacja, symulacja i testy) oraz `AGENTS.md` (reguły pracy w repozytorium). `ROADMAP.md` może śledzić kamienie milowe i kryteria akceptacji z rozdziałów 15–16.
3. Rozpoczynaj implementację wyłącznie od aktualnego kamienia milowego. Propozycje i backlog nie są poleceniami wdrożenia.
4. Zmiany wpływające na mechanikę lub zakres dokumentuj przed wdrożeniem; nie zmieniaj samodzielnie założeń [Z]. Nie zakładaj, że wszystkie funkcjonalności opisane w GDD muszą znaleźć się w MVP.
5. Każdy system ma być możliwy do uruchomienia i sprawdzenia na scenie testowej. Wyniki testów, znane ograniczenia i zmiany w zachowaniu gry należy odnotować.

## 21. Historia dokumentu

| Wersja | Data | Zmiana |
|---|---|---|
| 0.1 | 2026-12-12 | Pierwsza specyfikacja wizji, mechanik, MVP i kryteriów akceptacji na podstawie założeń właściciela projektu. |

**Koniec GDD v0.1.**
