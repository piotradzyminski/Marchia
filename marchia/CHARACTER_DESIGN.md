# MARCHIA — CHARACTER DESIGN

**Wersja:** 0.3  
**Data:** 2026-12-13  
**Status:** model projektowy zatwierdzony przez właściciela; szczegóły balansu i implementacji do walidacji  
**Lokalizacja:** główny katalog repozytorium, obok `GDD.md`  
**Dokumenty powiązane:** `GDD.md`, `TDD.md`, `AGENTS.md`, `ROADMAP.md`, `ART_DIRECTION.md` (v0.1), `ECONOMY_DESIGN.md` (v0.2), `PRODUCTION_DESIGN.md`, `BUILDING_DESIGN.md`, `RPG_DESIGN.md`, `INTEGRATION.md`

## 0. Kontrakt dokumentu

Dokument uszczegóławia wspólny model postaci Marchii: mieszkańców, protagonistę, towarzyszy, żołnierzy oraz niezależnych NPC. Łączy rozwój RPG, autonomiczne życie, gospodarkę i służbę wojskową. Nie jest poleceniem natychmiastowej implementacji wszystkich opisanych mechanik.

- **[Z]** — decyzja projektowa zatwierdzona przez właściciela 13 grudnia 2026 r., w tym rekomendacje CH01–CH18.
- **[MVP]** — realizacja w granicach istniejącego GDD/TDD i ROADMAP; bez poszerzania zakresu aktualnego zadania.
- **[DOC]** — zatwierdzony kierunek docelowy, rozwijany po MVP.
- **[P]** — proponowana reguła szczegółowa, liczba, struktura lub rozwiązanie do walidacji; nie jest dodatkowym zatwierdzonym wymaganiem.
- **[OPEN]** — decyzja wciąż otwarta.

W sprawach projektowych dotyczących postaci niniejszy dokument rejestruje nowsze decyzje właściciela względem GDD v0.1. TDD pozostaje źródłem kontraktów technicznych, ROADMAP wyznacza kolejność implementacji, a AGENTS zasady pracy agenta. W razie konfliktu Codex wskazuje go i nie zmienia architektury ani zakresu MVP bez uzgodnienia. Dokumenty bazowe nie zostały automatycznie zmodyfikowane. Wersja 0.3 zachowuje decyzje CH01–CH18, LOG-Z01–04 oraz LOG04 i integruje decyzje CHR-A01–08 z 13 grudnia 2026 r. Identyfikatory CHR-A zachowano dla zgodności z rejestrem INTEGRATION. Współpraca, kwalifikacje, malejące tempo EXP i wpływ biegłości są zatwierdzonymi kierunkami; szczegóły MVP wymagają synchronizacji ROADMAP. Szczegóły gospodarcze, rezerwacje i otwarte propozycje opisuje `ECONOMY_DESIGN.md`.

## 1. Wizja i filary

**Każdy mieszkaniec jest człowiekiem o trwałej tożsamości, historii, umiejętnościach i własnym życiu — nie anonimową jednostką siły roboczej.**

Marchia zachowuje równowagę 50% RPG / 50% City Builder. Gracz dowodzi postaciami w stylu Warcraft III i Polan II, a jednocześnie organizuje fizyczne łańcuchy produkcyjne inspirowane Ósmym Cudem Świata i Cesarzem: Narodziny Państwa Środka.

Filary systemu:

1. **Ciągłość tożsamości.** Kowal zmobilizowany do wojska pozostaje tym samym człowiekiem; zmienia rolę, nie encję.
2. **Rozwój przez doświadczenie.** Umiejętności zawodowe i bojowe mają wartość niezależnie od aktualnej profesji.
3. **Autonomia z kontrolą.** Mieszkańcy samodzielnie pracują i żyją; gracz może przejąć ich sterowanie bez konieczności ciągłego mikrozarządzania.
4. **Materialna gospodarka.** Potrzeby generują realny popyt, praca przetwarza rzeczywiste zasoby, wyposażenie pochodzi z produkcji lub handlu.
5. **Konsekwencje.** Rany, utrata ludzi, mobilizacja i migracja wpływają na możliwości osady, drużyny i armii.
6. **Skala.** Główna osada liczy docelowo 50–200 mieszkańców; złożoność interfejsu i koszt symulacji nie powinny rosnąć proporcjonalnie do liczby wymaganych ręcznych poleceń.

Nie zakłada się odrębnych klas encji dla cywilów, bohaterów i wojowników, konieczności ręcznego odgrywania każdej czynności ani pełnych fabularnych dialogów dla każdego NPC. Głębia symulacji ma wspierać rozgrywkę, a nie stanowić cel sam w sobie.

## 2. Rejestr zatwierdzonych decyzji

| ID | Obszar | Decyzja [Z] | Etap |
|---|---|---|---|
| CH01 | Główny bohater | Jeden protagonista | MVP |
| CH02 | Progresja | Hybryda poziomów RPG i rozwoju przez działanie | Podstawa MVP, pełny model DOC |
| CH03 | Klasy | Swobodne profesje, bez sztywnych klas RPG | MVP |
| CH04 | Starzenie | Pełny cykl życia | DOC |
| CH05 | Rodziny | Rodziny i dzieci | DOC |
| CH06 | Pozyskiwanie ludzi | Migracja, rekrutacja i narodziny | Rekrutacja ograniczona w MVP; pełny model DOC |
| CH07 | Gospodarka osobista | Hybrydowa: zasoby osady i prywatny majątek | Centralna w MVP; hybryda DOC |
| CH08 | Domy | Własność mieszana | DOC |
| CH09 | Społeczeństwo | Klasy i status społeczny | DOC |
| CH10 | Autonomia | Możliwość odmowy rozkazu w określonych sytuacjach | Walidacja i morale MVP; pełny model DOC |
| CH11 | Śmierć | Permanentna w bieżącym stanie świata | MVP |
| CH12 | Rany | Szczegółowy system obrażeń | HP w MVP; rany DOC |
| CH13 | Osobowość | Cechy charakteru | DOC |
| CH14 | Dziedziczenie | Majątek i predyspozycje | DOC |
| CH15 | Nauka | Praktyka oraz mistrz–uczeń | Praktyka MVP; szkolenie DOC |
| CH16 | Populacja | 50–200 w jednej głównej osadzie gracza | Cel produktu |
| CH17 | NPC | Wspólny model; uproszczona symulacja na odległość | Model MVP; LOD świata DOC |
| CH18 | Towarzysze | Postacie fabularne i rekrutowani mieszkańcy | Ograniczony zestaw MVP; pełna swoboda DOC |

Dodatkowe decyzje zatwierdzone 13 grudnia 2026 r. (identyfikatory zgodne z ECONOMY_DESIGN §2):

| ID | Decyzja [Z] | Etap |
|---|---|---|
| LOG-Z01 | Budowniczy priorytetowo dostarcza materiały z magazynu na własną budowę. | M3 |
| LOG-Z02 | Tragarz magazynu zbiera towary z otoczenia do przypisanego magazynu. | M3 |
| LOG-Z03 | Tragarz warsztatu lub budowy zaopatruje własne miejsce pracy. | M3 |
| LOG-Z04 | Warsztat bez tragarza zaopatrują jego rzemieślnicy. | M3 |
| LOG04 | Bazowy udźwig surowców wynosi `floor(STR / 4)` jednostek. | M3 |

Dodatkowe decyzje [Z] (identyfikatory zachowane z aneksu, który został włączony do niniejszego dokumentu):

| ID | Decyzja | Sekcja / etap |
|---|---|---|
| CHR-A01 | Biegłość wpływa na szybkość i jakość pracy; najlepsi budowniczowie odzyskują materiały. | §9.1; balans [P] |
| CHR-A02 | Tempo zdobywania EXP maleje wraz z biegłością. | §4.3; pełny balans DOC |
| CHR-A03 | Nauczyciel od 50 w danej umiejętności może mieć ucznia z premią podczas wspólnej pracy. | §4.4 DOC |
| CHR-A04 | Wybrane zadania, np. budowa, dopuszczają współpracę przyspieszającą postęp. | §8.6; zakres MVP do uzgodnienia |
| CHR-A05 | Receptury wymagają kwalifikacji; kowalstwo i płatnerstwo są odrębne. Zamówienia specjalne od 75 w wybranych profesjach. | §4.5; RPG_DESIGN DOC |
| CHR-A06 | Utrata lub mobilizacja specjalisty ogranicza możliwości produkcyjne osady. | §12.2 |
| CHR-A07 | Dom preferowanym miejscem posiłku; karczma alternatywą z premiami społecznymi. | §5.4 DOC |
| CHR-A08 | Dom zaopatrują kobiety i dzieci, przydzielony tragarz lub domokrążca. | §7.3 DOC |

## 3. Tożsamość i model mieszkańca

### 3.1. Dane postaci

| Grupa | Przykładowe dane | Znaczenie |
|---|---|---|
| Tożsamość | ID, imię, nazwisko/przydomek, data urodzenia | Rozpoznawalność i trwałość |
| Pochodzenie | Kultura, miejsce urodzenia, frakcja | Wygląd, nazewnictwo, historia, uprawnienia |
| Przynależność | Osada, gospodarstwo domowe, bieżące miejsce pobytu | Zamieszkanie niezależne od fizycznej lokalizacji |
| Rozwój | Atrybuty, poziom RPG, umiejętności, doświadczenie | Potencjał i biegłość |
| Stan | Zdrowie, potrzeby, rany, morale, osobowość | Zdolność do działania |
| Praca | Profesja, przydział, stanowisko, aktywne zajęcie | Funkcja gospodarcza |
| Wojsko | Status służby, oddział, rola bojowa, dyscyplina | Funkcja militarna |
| Majątek | Ekwipunek, wyposażenie, portfel, prawa własności | Fizyczna i ekonomiczna ciągłość |
| Relacje | Rodzina, przyjaciele, mistrz, lojalność | Funkcja społeczna |
| Historia | Istotne wydarzenia, awanse, rany, wyprawy | Biografia i konsekwencje |

ID jest niezmienne i nieużywane ponownie. Zmiana imienia, osady, lojalności, stroju, profesji czy roli nie tworzy nowej encji. Płeć i wygląd są elementami tożsamości; kultura wpływa na content i organizację społeczną, nie narzuca automatycznych biologicznych modyfikatorów zdolności.

Osoba może być mieszkańcem osady, czasowo przebywać poza nią i jednocześnie należeć do drużyny gracza. Miejsce zamieszkania, pozycja w świecie i uprawnienia do sterowania są niezależnymi danymi. Licznik ludności rozróżnia rezydentów, obecnych, pracujących, zmobilizowanych i czasowo nieobecnych; kategorie mogą się nakładać i nie wolno ich sumować bez deduplikacji.

### 3.2. Profesja, umiejętność, rola i zajęcie

| Pojęcie | Przykład | Zasada |
|---|---|---|
| Umiejętność | Kowalstwo 78/100 | Trwała biegłość |
| Wyuczona profesja | Kowal, stolarz | Może być więcej niż jedna |
| Główna profesja | Kowal | Jeden bieżący przydział zawodowy |
| Stanowisko | Kuźnia nr 2 | Konkretne miejsce pracy |
| Zajęcie | Wykuwanie grotu | Jedna aktywna czynność ruchowo-robocza |
| Status/rola | Milicjant, towarzysz, dowódca | Funkcja społeczna lub wojskowa |
| Tryb sterowania | Autonomiczny, bezpośredni, wojskowy, drużynowy | Źródło bieżącej decyzji |

Jedna postać może posiadać kilka kwalifikacji i ról, ale nie może jednocześnie produkować w kuźni i walczyć na wyprawie. Przydział zawodowy może być zachowany jako informacja do powrotu po mobilizacji; nie oznacza aktywnej pracy.

## 4. Atrybuty i rozwój RPG

### 4.1. Atrybuty podstawowe [Z]

Skala robocza 1–20, gdzie 10 oznacza przeciętnego dorosłego człowieka. Atrybuty zmieniają się wolniej niż umiejętności. Szczegółowe przeliczniki pozostają [P], z wyjątkiem zatwierdzonego udźwigu surowców LOG04 (§10.1).

| ID | Atrybut | Zastosowanie |
|---|---|---|
| STR | Siła | Udźwig, wysiłek fizyczny, siła ataku wręcz |
| DEX | Zręczność | Precyzja manualna, obsługa narzędzi i broni |
| CON | Wytrzymałość | Maksymalne zdrowie, odporność i długotrwały wysiłek |
| PER | Percepcja | Zwiad, wykrywanie, celność, tropienie |
| INT | Inteligencja | Nauka, wiedza, medycyna |
| CHA | Charyzma | Handel, perswazja, dowodzenie |
| WIL | Siła woli | Odporność na stres, strach i presję |
| AGI | Zwinność | Mobilność, uniki i sprawność ruchowa |

Wartość bazowa opisuje predyspozycje, wartość efektywna uwzględnia wiek, stan zdrowia i czasowe modyfikatory. Rany nie usuwają wyuczonej wiedzy. Wydajność lub trafienie nie powinny wielokrotnie premiować tego samego czynnika (np. DEX za precyzję, umiejętność kowalstwa za fachowość, nie dwa identyczne bonusy).

[MVP] Zgodnie z GDD wystarczą podstawowe wartości zdrowia, zdolności bojowej, ruchu i umiejętności zawodowej; pełny model ośmiu atrybutów jest kierunkiem docelowym, nie obowiązkowym refaktorem M1. Wyjątek logistyczny: rzeczywisty atrybut STR musi być dostępny najpóźniej w M3-04, przed pełnym systemem progresji M4-01. [P] Wartość startowa przeciętnego archetypu: 10. Nie tworzyć osobnej siły dla profesji tragarza.

### 4.2. Umiejętności

| Kategoria | Umiejętności docelowe |
|---|---|
| Bojowe | Miecze, topory, włócznie, broń obuchowa, łuki, tarcze |
| Wojskowe | Dyscyplina, dowodzenie, jazda konna |
| Wydobywcze | Drwalstwo, górnictwo, kamieniarstwo |
| Rolnicze | Rolnictwo, hodowla, łowiectwo, rybołówstwo |
| Rzemieślnicze | Kowalstwo, płatnerstwo, stolarstwo, garbarstwo, tkactwo |
| Produkcyjne | Młynarstwo, piekarstwo, gotowanie, piwowarstwo |
| Społeczne | Handel, perswazja, zarządzanie; domokrążcy jako profesja dystrybucyjna |
| Specjalistyczne | Medycyna, alchemia, budownictwo |
| Survivalowe | Tropienie, skradanie, orientacja w terenie |

| Biegłość | Zakres roboczy [P] |
|---|---:|
| Niedoświadczony | 0–9 |
| Uczeń | 10–24 |
| Czeladnik | 25–49 |
| Fachowiec | 50–74 |
| Mistrz | 75–94 |
| Wybitny specjalista | 95–100 |

Nazwy progów opisują biegłość, nie automatycznie formalny tytuł cechowy ani status społeczny. Umiejętności mogą być przechowywane jako rzadka mapa ID → wartość, z domyślną wartością 0. Zmiana profesji nie resetuje umiejętności. Brak praktyki nie powoduje w MVP ich zaniku.

### 4.3. Hybrydowa progresja [Z]

Dwie osie: biegłość rozwijana przez działanie oraz poziom RPG wynikający z doświadczenia ogólnego. Protagonista i towarzysze otrzymują dodatkowo doświadczenie związane z zadaniami i wyprawami. Model danych pozwala rozwijać także zwykłych mieszkańców.

[P] Biegłość wzrasta przez ukończone, znaczące czynności i szkolenie. Poziom ogólny rozwija się za osiągnięcia, istotne etapy nauki, walkę i zadania. Nie przyznaje automatycznie biegłości w nieużywanej profesji. Na wyższych poziomach może udostępniać wybór talentu lub rzadki wzrost atrybutu; dokładna krzywa XP, progi i katalog talentów są otwarte.

Reguły integralności progresji:

- XP nalicza się za faktyczny postęp, nie kliknięcie rozkazu, samo czekanie lub animację.
- Anulowane zadanie nie daje nagrody za ukończenie. Jeśli za pracę częściową przewidziano XP, rozlicza się ją tylko raz, według wykonanej pracy.
- Ponowny odczyt zapisu nie może powtórzyć nagrody za już rozliczone wydarzenie.
- Praktyka musi wymagać czasu lub zasobów; nie premiować zapętlonego przełączania ról ani bezkosztowych działań.
- Wyższa biegłość ma malejące tempo zdobywania EXP [Z, CHR-A02], by zachować znaczenie specjalistów.

[MVP] Podstawowy zapis umiejętności i doświadczenia; poziomy i talenty poza minimalnym zakresem M4, chyba że osobno zatwierdzono ich wdrożenie.

#### CHR-A02 — krzywa EXP

Im wyższa biegłość, tym wolniej zdobywane jest doświadczenie w danej umiejętności. Początkujący pracownik rozwija się szybciej niż mistrz, a osiągnięcie poziomu 100 wymaga znacznie więcej praktyki.

[P] Robocze mnożniki:

| Poziom | Mnożnik EXP |
|---:|---:|
| 0–9 | 2,00 |
| 10–24 | 1,50 |
| 25–49 | 1,00 |
| 50–74 | 0,65 |
| 75–94 | 0,30 |
| 95–99 | 0,10 |
| 100 | 0,00 |

`EXP = bazowe_EXP_za_pracę × mnożnik_biegłości × mnożnik_szkolenia`

[P] Utrzymywać ułamkowe doświadczenie lub użyć skalowanych liczb całkowitych; nie tracić małych porcji EXP przez zaokrąglanie każdej czynności. Przyznawać doświadczenie za realną wykonaną pracę, nie za bezczynne przypisanie do stanowiska. Nie mnożyć całego doświadczenia za zadanie przez liczbę uczestników: bazowe EXP każdego uczestnika wynika z jego aktywności. Szczegółowa krzywa progów EXP, wpływ atrybutów i tempo kalendarza są otwarte.

### 4.4. Nauka i mistrz–uczeń [Z, DOC] — CHR-A03

Od poziomu 50 w konkretnej umiejętności pracownik może otrzymać ucznia. Uczeń dostaje premię podczas wspólnego wykonywania zawodu. Relacja dotyczy konkretnej umiejętności, a nie wszystkich profesji nauczyciela.

[P] Premia interpretowana jako dodatkowy EXP, zgodnie z wcześniejszą propozycją. Ewentualna osobna premia do bieżącej szybkości lub jakości pracy ucznia wymaga decyzji.

| Biegłość nauczyciela | Premia EXP ucznia [P] |
|---:|---:|
| 50–59 | +20% |
| 60–69 | +30% |
| 70–79 | +40% |
| 80–89 | +50% |
| 90–99 | +75% |
| 100 | +100% |

Przykład: nauczyciel 92, uczeń 20, bazowe EXP 10: `10 × 1,50 × 1,75 = 26,25 EXP`; bez nauczyciela 15 EXP.

[P] Jeden uczeń na nauczyciela w pierwszej implementacji; para pracuje przy tym samym zadaniu lub kompatybilnym stanowisku. Nie naliczać premii podczas nieobecności, odpoczynku, transportu niezwiązanego z nauką ani mobilizacji nauczyciela. Uczeń zachowuje wiedzę po utracie nauczyciela. Po zrównaniu poziomu uczeń przestaje korzystać z jego bonusu; nadal może uczyć się samodzielnie. Pomoc przy recepturze ponad kwalifikacje ucznia możliwa pod nadzorem uprawnionego nauczyciela, jeżeli receptura to dopuszcza (propozycja). Uczeń nie może sam kontynuować niedostępnej receptury po odejściu nauczyciela.

[P] Odrębne ćwiczenia szkoleniowe mogą wymagać czasu obu osób, stanowiska i materiałów treningowych. Wspólna produkcja to jedno zadanie, nie równoległa pełna produkcja i odrębne szkolenie; relacja może zostać zachowana po zmianie zawodu, ale premia wymaga wspólnej pracy w odpowiednim fachu.

### 4.5. Kwalifikacje zawodowe [Z] — CHR-A05

Receptura lub czynność może mieć minimalny poziom umiejętności. Początkujący kowal wykonuje podkowy, narzędzia i topory, lecz nie miecze ani zaawansowaną broń. Samo wyposażenie warsztatu nie zastępuje kwalifikacji. Kowal i płatnerz są odrębnymi profesjami i umiejętnościami. Katalog oraz progi robocze znajdują się w `PRODUCTION_DESIGN.md`.

Odblokowanie receptury nie gwarantuje wysokiej jakości wyrobu. Wydajność, kwalifikacja i jakość są niezależnymi aspektami umiejętności. Zamówienia specjalne od 75 w uprawnionych profesjach są opisane w `RPG_DESIGN.md`.

## 5. Potrzeby, kondycja i codzienne życie

### 5.1. Potrzeby

[P] Potrzeby wyrażane są na skali 0–100, gdzie 100 oznacza pełne zaspokojenie; HP jest osobną wielkością zdrowia. Interfejs konsekwentnie używa tego samego kierunku skali. Wzrost niedoboru wynika z czasu świata, wysiłku i warunków, nie liczby klatek.

| Potrzeba | Sposób zaspokojenia | Konsekwencje niedoboru | Etap |
|---|---|---|---|
| Głód | Posiłek z realnego zapasu | Słabsza wydajność, osłabienie | MVP |
| Zdrowie | Regeneracja i leczenie | Ograniczenie zdolności do działania | MVP: HP |
| Pragnienie | Woda, napoje | Osłabienie | DOC |
| Sen | Odpoczynek w miejscu do spania | Zmęczenie, spadek koncentracji | DOC |
| Ciepło | Opał, ubranie, schronienie | Wychłodzenie i choroby | DOC |
| Schronienie | Dostęp do domu lub noclegu | Gorsza regeneracja | DOC; prosta chata/odpoczynek w M3-10 |
| Higiena | Woda, usługi i warunki sanitarne | Ryzyko chorób | DOC |
| Bezpieczeństwo | Ochrona, bezpieczna okolica | Lęk i niezadowolenie | DOC |
| Kontakty społeczne | Rodzina, znajomi, wspólne zajęcia | Samotność | DOC |
| Rozrywka | Karczma, odpoczynek, święta | Niezadowolenie | DOC |
| Duchowość | Obrzędy i miejsca kultu | Gorsze samopoczucie | DOC |

[MVP] Przykładowa uproszczona pętla potrzeby (przed wdrożeniem domów i karczm; docelowo obowiązuje §5.4): spadek sytości → sprawdzenie własnego ekwipunku → zarezerwowanie żywności w dostępnym magazynie → fizyczne pobranie → konsumpcja → powrót do zajęcia. Jeśli brak zapasu lub trasy, postać wyświetla przyczynę i ponawia próbę po zmianie warunków lub upływie kontrolowanego interwału. Nie tworzy chleba z powietrza.

[P] Progi potrzeb: normalna 61–100, obniżona 31–60, pilna 11–30, krytyczna 0–10. Próg powrotu do pracy powinien być wyższy od progu przerwania (histereza), aby uniknąć ciągłego przełączania. Wartości wymagają playtestów. W MVP niedobór żywności obniża wydajność, nie powoduje natychmiastowej śmierci; szczegółowe skutki długotrwałego głodu są DOC.

### 5.2. Dzienny harmonogram [DOC]

Przykład rytmu dorosłego kowala [P]: 06:00 pobudka, 06:30 posiłek, 07:00 droga do pracy, 07:30 praca, 12:00 posiłek, 13:00 praca, 18:00 koniec pracy, 19:00 czas prywatny, 22:00 sen. Są to preferowane bloki aktywności, nie sztywne skrypty. Zależnie od pory roku, dostępności towarów, pracy zmianowej i zagrożeń plan się zmienia. Podróż, służba wartownicza i walka korzystają z odmiennych priorytetów.

Nie implementować osobnego zegara dla każdego mieszkańca. Harmonogram, potrzeby i procesy demograficzne korzystają z zegara symulacji TDD. Pauza zatrzymuje wszystkie procesy życiowe. Przyspieszenie zmienia tempo upływu świata, a nie zapotrzebowanie na jednostkę czasu świata.

### 5.3. Morale, zadowolenie i lojalność

Rozróżniać trzy pojęcia: krótkoterminowe morale (strach, wynik walki, wsparcie grupy), długoterminowe zadowolenie (warunki życia) i lojalność (stosunek do władcy, osady lub frakcji). W MVP morale bojowe pozostaje w zakresie M4. Pełny system społeczny jest DOC. Nie używać jednej wartości jako uniwersalnego zamiennika wszystkich trzech.

### 5.4. Konsumpcja w domu i karczmie [Z, DOC] — CHR-A07

Dom to preferowane miejsce posiłku. Działająca karczma jest alternatywnym miejscem zaspokojenia głodu i okazją do socjalizacji oraz zwiększenia zadowolenia. W domu posiłek jest wydajniejszy i zapewnia dłuższą sytość. Karczma skraca drogę, kiedy mieszkaniec pracuje lub przebywa daleko od domu.

[P] Decyzja autonomiczna: po przekroczeniu progu głodu sprawdzić dostępność domowego posiłku i działających karczm; preferować dom, a karczmę wybrać przy odpowiedniej oszczędności czasu, braku domowych zapasów, pilnym głodzie lub potrzebie społecznej. Jeśli żadna opcja nie jest dostępna, zgłosić niezaspokojony głód, zamiast tworzyć jedzenie. Progi i wagi wymagają balansu. Rezerwować porcję i ewentualne miejsce przed podróżą, aby wiele osób nie konsumowało tej samej żywności. Po zmianie dostępności ponownie zaplanować zadanie. Po posiłku wrócić do pracy zgodnie z dotychczasową logiką harmonogramu.

[P] Sytość: dom = 1,00 bazowego efektu, karczma = 0,75. Karczma może zwiększać potrzeby społeczne w pozytywnym kierunku oraz zadowolenie i relacje. Konkretne wartości nie są zatwierdzone. Nie przyznawać bonusu z samego wejścia do nieczynnej karczmy.

## 6. Osobowość i relacje [DOC]

Każda postać otrzymuje 3–5 cech charakteru [P]. Cechy wpływają na preferencje, reakcje i rozwój; nie są sztywną klasą postaci ani całkowitą determinacją zachowania.

| Cecha | Przykładowy efekt |
|---|---|
| Pracowity / leniwy | Preferencja pracy lub odpoczynku, wydajność |
| Odważny / tchórzliwy | Reakcja na zagrożenie i morale |
| Ambitny | Wybór szkoleń, aspiracje społeczne |
| Towarzyski / samotnik | Znaczenie kontaktów społecznych |
| Lojalny | Odporność na dezercję i konflikty lojalności |
| Chciwy | Większe oczekiwania materialne |
| Pobożny | Znaczenie duchowości i rytuałów |
| Dociekliwy | Preferencja nauki i szybsze zdobywanie wiedzy |
| Agresywny | Większa skłonność do konfliktu |

[P] Definicje cech określają wzajemne wykluczenia, zakres modyfikatorów i warunki zastosowania. Nie należy kumulować nieograniczonych bonusów do produkcji lub walki. Ewentualna zmiana cechy jest rzadka i wynika z istotnego wydarzenia.

Relacje: rodzicielstwo i pokrewieństwo, małżeństwo, przyjaźń, rywalizacja, mistrz–uczeń, towarzysze broni, lojalność wobec władcy. Relacja może być wzajemna lub kierunkowa; przykładowo A ufa B bardziej niż B ufa A. Pokrewieństwo jest faktem, a sympatia zmiennym stanem. Śmierć bliskiej osoby może zmienić morale i zachowanie, ale nie resetuje historii.

[P] Powstawanie relacji wynika ze wspólnych wydarzeń, gospodarstwa domowego, miejsca pracy lub służby. Przechowywać istniejące istotne relacje, nie pełną macierz każdej pary NPC. Nie wykonywać kosztownego przeliczenia wszystkich relacji co tick.

## 7. Cykl życia, rodziny i demografia [DOC]

### 7.1. Etapy życia

| Etap | Wiek roboczy [P] | Funkcjonowanie |
|---|---:|---|
| Niemowlę | 0–3 | Zależność od opiekunów |
| Dziecko | 4–11 | Nauka, zabawa, rozwój |
| Młodzieniec | 12–17 | Nauka zawodu, ograniczone obowiązki cywilne |
| Dorosły | 18–44 | Pełna aktywność gospodarcza i możliwość służby |
| Dojrzały | 45–59 | Doświadczenie, stopniowa zmiana sprawności |
| Senior | 60+ | Zależnie od zdrowia praca, nauczanie i odpoczynek |

[P] Dzieci i młodzież nie są rekrutowane do wojska. Przejście do nowej grupy wieku zachowuje ID, rodzinę i zgromadzone doświadczenie; zmienia dostępne obowiązki i efektywną sprawność. Nie odbiera nagle wszystkich umiejętności z chwilą przekroczenia granicy wieku.

### 7.2. Kalendarz

[OPEN] TDD przyjmuje roboczo jedną sekundę symulacji równą jednej minucie świata, co daje 24 minuty rzeczywiste na dobę przy 1×. Przy 365 takich dobach rok trwałby 146 godzin przy 1×. Pełny naturalny cykl życia byłby zatem bardzo powolny w typowej sesji. Przed wdrożeniem rodzin i starzenia trzeba ustalić kalendarz gry, ewentualny jawny mechanizm upływu lat oraz relację między porami roku i ekonomią. Nie wolno po cichu dodawać osobnego mnożnika biologicznego, który rozjeżdża wiek z datami wydarzeń.

### 7.3. Gospodarstwo domowe i wzrost populacji

Gospodarstwo domowe to grupa mieszkająca razem, niekoniecznie wyłącznie krewni. Dom, jego właściciel i jego mieszkańcy stanowią niezależne relacje. Rodziny mogą powstawać w trakcie rozgrywki, mieć dzieci i zmieniać miejsce zamieszkania. Potrzeby dzieci tworzą popyt na żywność, schronienie i opiekę, a nie natychmiastową dodatkową siłę roboczą.

Kanały wzrostu: narodziny, migracja oraz rekrutacja istniejących osób. Narodziny tworzą nową tożsamość; migracja i rekrutacja przenoszą istniejącą, chyba że na granicy świata generator tworzy jawnie nowego przybysza. Odpływ ludności obejmuje śmierć i emigrację. Rekrutacja człowieka z innej osady wpływa na jej populację, jeśli był tam rezydentem.

[P] Decyzje migracyjne uwzględniają mieszkania, dostęp do żywności, bezpieczeństwo, zatrudnienie i reputację. Nie gwarantować przyrostu ludności za samo wybudowanie domu. Kontrola tempa wzrostu musi zapobiegać nieczytelnej eksplozji populacji. 50–200 to docelowa skala głównej osady, a nie sztywny limit biologiczny; zachowanie powyżej 200 osób wymaga odrębnej decyzji wydajnościowej i balansowej.

#### CHR-A08 — zaopatrzenie i standard gospodarstwa

Kobiety i dzieci mogą wykonywać zaopatrzenie własnego domu; alternatywnie dom obsługuje przydzielony tragarz lub domokrążca. Praca domowa ma rzeczywisty koszt czasu i wymaga dostępu do towarów. Dzieci muszą mieścić się w dozwolonej grupie wiekowej (próg otwarty). Nie oznacza to ograniczenia innych profesji kobiet ani automatycznego zatrudnienia wszystkich dzieci.

Domownicy korzystają ze wspólnych zapasów. Im wyższy standard domu, tym większe wymagania dotyczące jakości i różnorodności diety, wyposażenia oraz otoczenia. Szczegóły: `ECONOMY_DESIGN.md` i `BUILDING_DESIGN.md`.

### 7.4. Dziedziczenie

Dziedziczony jest majątek oraz predyspozycje, nie gotowa biegłość zawodowa. [P] Predyspozycje dziecka mogą być losowane w granicach wynikających częściowo z rodziców i częściowo z niezależnej zmienności; nie kopiować pełnych statystyk. Prawo dziedziczenia może zależeć od kultury. Majątek zmarłego przechodzi przez jawny stan spadku i transakcje, z uwzględnieniem rzeczy prywatnych i powierzonych przez osadę. Reguły kolejności spadkobierców, braku rodziny i własności domu są [OPEN]. Nie oznacza to automatycznej sukcesji protagonisty: gra nie jest projektem dynastycznym.

## 8. Autonomia i sterowanie

### 8.1. Tryby zachowania

| Tryb | Źródło decyzji | Przykład |
|---|---|---|
| Autonomiczny | Planner i przydział zawodowy | Kowal pracuje i pobiera posiłek |
| Bezpośredni | Rozkaz gracza | Mieszkaniec przechodzi do wskazanego miejsca |
| Wojskowy | Rozkaz oddziału i polityka bojowa | Żołnierz utrzymuje pozycję w formacji |
| Drużynowy | Polecenia drużyny i zachowanie towarzysza | Towarzysz podąża za protagonistą |

Tryby są źródłami sterowania, a nie odrębnymi klasami postaci. Bezpośredni rozkaz może czasowo przejąć jednostkę z innego trybu; jeśli jest członkiem oddziału, rozkaz indywidualny musi jawnie określić, czy opuszcza szyk, czy jest rozkazem dopuszczonym przez oddział. Kontrola grupowa nie tworzy sama oddziału wojskowego. Po zakończeniu bezpośredniej akcji postać wraca do właściwego trybu.

### 8.2. Priorytety decyzji

Zgodnie z TDD §8: zwalidowany rozkaz bezpośredni → zdefiniowana reakcja na bezpośrednie niebezpieczeństwo → pilna potrzeba → praca / rozkaz rutynowy oddziału → odpoczynek lub bezczynność. Martwa postać nie realizuje żadnej akcji. Przypadki wymuszonej niezdolności do działania i paniki są wyjątkami, które mogą unieważnić już wykonywany rozkaz. Niebezpieczeństwo i potrzeby nie powinny powodować arbitralnego anulowania co chwila.

[P] Rozdzielić priorytet wyboru zadania od warunków jego ważności. Jeśli rozkaz pozostaje ważny, nie wybierać nowego działania tylko dlatego, że inny cel uzyskał podobny priorytet. Przerwania muszą mieć jawny powód, bezpieczną obsługę ładunku i ograniczony koszt ponownego planowania.

### 8.3. Odmowa i przerwanie rozkazu

| Przyczyna | Zachowanie |
|---|---|
| Brak prawa do kontroli, cel nieistniejący | Odrzucenie podczas walidacji |
| Brak drogi, sprzętu lub dostępnego miejsca | Jawny powód blokady; ponowna próba tylko w określonych warunkach |
| Śmierć lub fizyczna niezdolność | Anulowanie; nie podejmować ponownie |
| Panika, załamanie morale | Wymuszona reakcja przewidziana w mechanice walki |
| Krytyczna potrzeba, konflikt lojalności [DOC] | Odmowa, ostrzeżenie lub przerwanie zgodnie z polityką i stanem |

[Z] Mieszkańcy nie są bezwarunkowo posłuszni, ale odmowa ma być czytelna i przewidywalna. [P] W normalnych warunkach zdrowy, lojalny mieszkaniec wykonuje prawidłowy rozkaz; cecha „leniwy” nie daje losowej odmowy każdego polecenia. UI pokazuje przyczynę, możliwość ponowienia i warunek jej usunięcia. Szczegółowe progi lojalności, wyczerpania i odmowy pozostają do ustalenia.

### 8.4. Praca i zmiana zajęcia

```text
IDLE -> CLAIM_JOB -> MOVE_TO_SOURCE -> WORK / PICKUP
   ^                                     |
   |                              MOVE_TO_TARGET
   +--------- COMPLETE <- WORK / DELIVER

Każda faza: CANCEL / BLOCKED / DEAD -> bezpieczne sprzątanie
Bezpośredni rozkaz -> DIRECT_ORDER -> COMPLETE -> rozliczenie ładunku -> rutyna
```

Tablica prac osady i scheduler (TDD §8) są wspólną infrastrukturą techniczną, ale nie globalną pulą pracowników. Postać nie skanuje samodzielnie całego świata. Przydział uwzględnia zawód, konkretne miejsce pracy, uprawnienie do obsługi zadania, priorytet, dostępność stanowiska, zasobów i trasy. Przewoźnik nie jest automatycznie wysyłany do dowolnego budynku. Reguły kwalifikacji zadań logistycznych określa ECONOMY_DESIGN §6. W MVP zachować kolejność wyboru z TDD: starsze zadanie w obrębie priorytetu, potem szacowana odległość i ID. Docelowe preferencje i dopasowanie do biegłości można dodać po testach, bez wprowadzania głodzenia mniej doświadczonych pracowników.

Przykład: tragarz niosący mąkę otrzymuje rozkaz mobilizacji. Zadanie transportu zostaje bezpiecznie przerwane, rezerwacje zbędne zwolnione, mąka pozostaje w jego ekwipunku do jawnego dostarczenia, zwrotu lub odłożenia. Nie wolno usunąć ładunku ani jednocześnie przypisać go drugiemu tragarzowi. Po zmianie roli postać przestaje zajmować aktywny slot pracy.

### 8.5. Autonomia logistyczna [Z]

| Przydział postaci | Domyślne zachowanie w czasie pracy |
|---|---|
| Budowniczy | Jeżeli własna budowa wymaga materiałów i istnieje możliwa dostawa, najpierw transport z magazynu; następnie konstrukcja. |
| Tragarz magazynowy | Odbiera zgromadzone surowce i produkty z otoczenia do własnego magazynu. |
| Tragarz warsztatowy / budowlany | Zaopatruje własny warsztat lub plac budowy. |
| Rzemieślnik bez tragarza | Samodzielnie przynosi wymagane materiały, odkłada w buforze wejścia i wraca do produkcji. |
| Rzemieślnik z tragarzem | Wykonuje produkcję lub oczekuje na dostawę; zaopatrzenie wykonuje przypisany tragarz. |

Tragarz jest jedną profesją; jego aktualne miejsce pracy determinuje funkcję logistyczną. Budowniczy zachowuje priorytet dostawy także wtedy, gdy budowa ma własnego tragarza. Nie tworzyć nadmiarowych zadań, gdy potrzebne materiały są już objęte rezerwacjami innych dostaw.

Nieobecność tragarza nadal przypisanego do warsztatu nie jest automatycznie równoznaczna z brakiem tragarza. Czasowe przejęcie transportu przez rzemieślnika w takiej sytuacji pozostaje [P] (LOG12). Nadrzędne priorytety decyzji i bezpieczna obsługa posiadanego ładunku pozostają zgodne z §8.2–8.4. Jedna postać nie może naliczać pracy produkcyjnej podczas kursu.

### 8.6. Praca zespołowa [Z] — CHR-A04

Wybrane czynności, w szczególności budowanie, mogą być wykonywane jednocześnie przez kilka osób. Każdy dodatkowy pracownik zwiększa tempo realizacji zadania. Użytkownik podał 15% jako przykładową premię; nie jest to finalny balans.

[P] Model addytywny z pracownikiem prowadzącym:

```text
szybkość = baza × (wydajność_prowadzącego + 0,15 × suma(wydajność_pomocników))
```

Przy identycznej biegłości i wydajności 1,00: 1 pracownik = 100%, 2 = 115%, 3 = 130%, 5 = 160%, 8 = 205%. Czas zadania = ilość pracy / szybkość. Przykład: fachowiec 1,20 jako dodatkowy budowniczy dodaje 18 punktów procentowych bazowego tempa; niedoświadczony 0,70 dodaje 10,5.

[P] Uwzględniać jedynie osoby, które są na miejscu i wykonują właściwą pracę. Dostarczanie materiałów, posiłek czy odpoczynek nie liczą się jako aktywny postęp budowy. Limit stanowisk zależy od zadania i budynku. Pracownik ma nadal jedno aktywne zadanie; wiele osób może dzielić identyfikator wspólnego zadania, bez wielu niezależnych instancji produkcji tego samego przedmiotu.

Kandydaci [P]: rozbiórka, naprawa, żniwa, górnictwo, wycinka dużych drzew, obróbka dużych bloków i załadunek pojazdów. Kowalstwo może dopuszczać pomocnika/ucznia; precyzyjne jubilerstwo może pozostać indywidualne. Nie stosować automatycznie 15% do wszystkich profesji.

## 9. Gospodarka mieszkańca

### 9.1. Profesje i wydajność

Docelowo 25–40 zawodów, w MVP 8–10 (możliwe łączenie funkcji). Przykładowe rodziny: rolnicy, drwale, górnicy, kamieniarze, tragarze, budowniczowie, młynarze, piekarze, węglarze, hutnicy, kowale, płatnerze, stolarze, garbarze, tkacze, kupcy, medycy i zarządcy. Faktyczna lista i wymagania receptur wynikają z GDD i contentu.

[P] Wydajność pracy jest wynikiem bazowej wartości profesji, dopasowanej umiejętności, narzędzi, kondycji i warunków stanowiska. Przykładowy model do kalibracji:

```text
postęp = czas_rzeczywistej_pracy × wydajność_bazowa
        × modyfikator_biegłości × modyfikator_narzędzia
        × modyfikator_kondycji × modyfikator_stanowiska
```

Brak materiałów, stanowiska, wymaganych narzędzi lub miejsca na wynik oznacza blokadę cyklu zgodnie z recepturą, nie produkcję z niższą wydajnością bez wejścia. Praca jest naliczana tylko w czasie faktycznego wykonywania zadania; droga do pracy i transport pozostają osobnymi czynnościami. [Z] Biegłość zawodowa wpływa na szybkość i jakość pracy; szczegółowe mnożniki i reguły jakości pozostają do balansu. Wymagania receptur: §4.5. Tragarz zwiększa rzeczywistą wydajność warsztatu przez przejęcie kursów, a nie przez automatyczny bonus procentowy. Wyższe STR zwiększa wielkość partii surowców zgodnie z §10.1; nie przesądza samo o tempie pracy rzemieślniczej.

#### CHR-A01 — efekty biegłości

Mieszkaniec rozwija umiejętności poprzez wykonywanie czynności. Umiejętność jest cechą osoby, niezależną od obecnego stanowiska i profesji. Zmiana zawodu, mobilizacja i ponowne zatrudnienie nie kasują nabytej biegłości.

Biegłość ma cztery możliwe skutki: zwiększenie szybkości pracy, poprawa jakości, odblokowanie czynności wymagających kwalifikacji oraz specjalne korzyści profesji na wysokich poziomach. Przykładem ostatniej zasady jest odzyskanie części materiałów budowlanych przez doświadczonego budowniczego.

[P] Skala 0–100 zgodna z wcześniejszym projektem; poniższe wartości są roboczym balansem. Wartości szybkości oznaczają mnożnik tempa, a nie czasu zadania.

| Biegłość | Nazwa | Szybkość [P] | Dodatkowe możliwości |
|---:|---|---:|---|
| 0–9 | Niedoświadczony | 0,70 | Podstawy |
| 10–24 | Uczeń | 0,85 | Podstawy |
| 25–49 | Czeladnik | 1,00 | Więcej receptur |
| 50–74 | Fachowiec | 1,20 | Możliwość posiadania ucznia [Z] |
| 75–94 | Mistrz | 1,40 | Zamówienia specjalne w wybranych profesjach [Z] |
| 95–100 | Wybitny specjalista | 1,60 | Najwyższa efektywność [P] |

Nie wszystkie profesje muszą otrzymywać te same mnożniki ani bonusy. Udźwig zależy od `floor(STR / 4)`, a nie umiejętności tragarza. Specjalizacja może wpływać na szybkość załadunku.

Odzysk materiałów budowlanych: `PRODUCTION_DESIGN.md` §7 (PRD-06).

### 9.2. Model centralny i hybrydowy

[MVP] Osada zarządza zasobami centralnie w sensie prawa do dysponowania, nie poprzez teleportujący globalny magazyn. Towary mają fizyczną lokalizację. Portfel handlowy osady jest księgowy. Wyposażenie przydziela się z rzeczywistych zapasów. Nie wdrażać podatków, wynagrodzeń i prywatnego handlu wszystkich mieszkańców przed zatwierdzeniem rozszerzenia.

[DOC] Model hybrydowy: osada kontroluje strategiczne zapasy, budownictwo publiczne oraz wojskowy sprzęt służbowy; mieszkańcy posiadają własne pieniądze, przedmioty osobiste, odzież, dobra luksusowe i potencjalnie prywatne nieruchomości. [P] Wynagrodzenia, lokalne zakupy, opłaty i podatki tworzą przepływy pieniężne, a ceny zależą od dostępności oraz reguł handlu. Dokładne mechanizmy wyceny, wynagrodzeń i opodatkowania wymagają osobnego Economy Design.

Rozróżniać:

- **Właściciela prawnego** przedmiotu (osada, osoba, gospodarstwo lub inna organizacja).
- **Posiadacza i fizyczną lokalizację** (magazyn, plecak, slot wyposażenia, odłożony ładunek).
- **Uprawnienie do użycia, sprzedaży i przekazania** (np. powierzony miecz nie staje się automatycznie własnością żołnierza).

Przekazanie prawa własności nie jest automatycznym transferem fizycznym. Każda transakcja rozlicza towary i pieniądze dokładnie raz. Nie przyznawać prywatnej własności przez samo podniesienie transportowanego ładunku.

### 9.3. Mieszkanie i status społeczny [DOC]

Model mieszany własności domów: budynki publiczne lub należące do osady oraz domy prywatne. Właściciel nie musi w nich mieszkać. Gospodarstwo może zajmować lokal bez posiadania go. Pojemność mieszkalna ogranicza liczbę osób mających dostęp do schronienia; brak mieszkania nie oznacza natychmiastowej utraty rezydencji. Zasady przydziału, czynszu, zmiany lokalu i dziedziczenia pozostają otwarte.

Status społeczny wpływa na oczekiwania, dostęp do funkcji i obowiązki, nie zastępuje profesji. Przykładowe statusy do dopracowania: zwykły wolny mieszkaniec, ceniony rzemieślnik, członek drużyny władcy, urzędnik i lokalna elita. Nazewnictwo i hierarchia różnią się między kulturami inspirowanymi Wessex i Rohanem. Dokładna struktura prawna i zasady awansu wymagają osobnego projektu społeczeństwa; nie zakładać automatycznie jednego modelu feudalizmu dla obu kultur.

[Z, DOC] Wyższy standard domu zwiększa wymagania wobec diety, wyposażenia i estetyki otoczenia. Dieta ma maksymalnie sześć tierów, obowiązkowe zboża i wodę; zasady w ECONOMY_DESIGN §11.3. Rozdzielenie fizycznego standardu budynku od bieżącego zadowolenia pozostaje [P]; szczegóły w BUILDING_DESIGN.

## 10. Ekwipunek, wyposażenie i wygląd

| Slot / grupa | Przykład | Etap |
|---|---|---|
| Główna ręka | Miecz, topór, włócznia, młotek | MVP |
| Druga ręka | Tarcza, pochodnia | MVP |
| Głowa | Hełm, kaptur | Minimalny MVP |
| Tułów | Tunika, przeszywanica, kolczuga | Minimalny MVP |
| Wyposażenie użytkowe | Narzędzie | MVP zależnie od receptury |
| Nogi, stopy, dłonie | Spodnie, buty, rękawice | DOC |
| Płaszcz | Płaszcz wełniany | DOC |
| Pas, plecak | Sakiewka, nóż, pojemnik | DOC; prosta pojemność ekwipunku MVP |
| Biżuteria | Amulet, pierścień | DOC |

Broń dwuręczna blokuje drugą rękę. Przedmioty użytkowe są odrębne od stosów transportowanych towarów; jeden przedmiot nie może jednocześnie znajdować się w magazynie i w slocie postaci. Pojemność i transakcje zachowują niezmienniki TDD §11, z nowym zatwierdzonym limitem liczby jednostek surowców według §10.1. Dodatkowe sloty nie znoszą ograniczeń transportu.

Docelowe cechy przedmiotu: definicja typu, materiał, jakość, trwałość, masa, wartość i ewentualne cechy indywidualne. [P] Stosy towarów mogą zawierać tylko zgodne jednostki; indywidualne egzemplarze z różną trwałością i jakością potrzebują rozróżnienia danych w przyszłym InventorySystem. Nie nadawać unikalnego ID każdej porcji zboża bez potrzeby. Rozbudowa schematu wymaga walidacji i migracji zapisów.

Wygląd pozostaje zgodny z `ART_DIRECTION.md` §6 i §10: sylwetka i wyposażenie czytelne w izometrii, warstwy sprite'ów zsynchronizowane z animacją, tarcza i broń widoczne wtedy, kiedy są faktycznie używane. Nie duplikować stanu sprzętu w warstwie prezentacji. Pełne kombinacje strojów można realizować etapami, bez konieczności produkcji każdego wariantu dla MVP.

### 10.1. Ładunek i udźwig surowców [Z]

Bazowa liczba jednostek surowca, jakie może jednocześnie przenosić pracownik:

```text
X = floor(STR / 4)
```

| STR | Maksymalna liczba jednostek surowca |
|---:|---:|
| 1–3 | 0 |
| 4–7 | 1 |
| 8–11 | 2 |
| 12–15 | 3 |
| 16–19 | 4 |
| 20 | 5 |

Przeciętna postać z STR 10 przenosi 2 jednostki, wyjątkowo silna z STR 20 przenosi 5. Zasada dotyczy wszystkich pracowników, niezależnie od profesji. Tragarz nie otrzymuje wrodzonego bonusu zawodowego. Pracownik pobiera nie więcej niż jego wolny udźwig, dostępny zapas, niezarezerwowane zapotrzebowanie i wolna pojemność celu. Już posiadany ładunek i rezerwacje miejsca ograniczają kolejne pobrania. Szczegóły obliczeń i transakcji: ECONOMY_DESIGN §5–7.

[OPEN] Minimalny udźwig 1 pozostaje propozycją LOG13; dopóki nie zostanie zatwierdzony, STR 1–3 daje 0 i blokuje kurs z surowcem. Nie wymuszać po cichu `max(1, floor(STR/4))`. Wpływ sprzętu, ran, obciążenia, rozwoju siły i różnych mas przedmiotów jest otwarty. [P] W MVP używać bieżącej zapisanej wartości STR bez dodatkowych modyfikatorów. Jeżeli w przyszłości STR spadnie podczas transportu, nie usuwać towaru; zablokować nowe pobrania i umożliwić bezpieczne rozliczenie posiadanego ładunku.

### 10.2. Rozdzielenie ekwipunków

[P/MVP] Utrzymać logiczne rozróżnienie `CargoInventory` (transport), `PersonalInventory` (przedmioty użytkowe i osobiste) oraz `Equipment` (założony sprzęt). Własność prywatna i rozbudowana masa osobistego ekwipunku pozostają docelowe. Rozdzielenie może zostać zrealizowane w istniejącym InventorySystem; nie wymaga odrębnych właścicieli stanu ani dublowania stosów. Liczbowego limitu surowców nie traktować jako limitu liczby slotów sprzętu.

W czasie pobrania towar zmienia fizyczną lokalizację ze źródła na ekwipunek transportowy, a następnie na docelowy bufor. Zmiana zawodu, przerwanie dostawy, mobilizacja i śmierć nie mogą usunąć ładunku bez jawnego rozliczenia. Założenie wyposażenia nie tworzy kopii przedmiotu. Wzór STR/4 nie przesądza o przyszłej masie broni, pancerzy, bagażu, wozów ani zwierząt jucznych.

### 10.3. Zamówienia specjalne [Z, DOC]

Wybrane profesje od biegłości 75 mogą realizować zamówienia specjalne: gracz wybiera przedmiot i dodatkowe składniki, gra losuje premie, a wyrób ma wyższą wartość i efekty dla posiadacza. Szczegóły procesu, identyfikacji egzemplarzy, losowania i balansu: RPG_DESIGN. Nie tworzyć kopii po wyposażeniu lub odczycie zapisu.

## 11. Zdrowie, rany, leczenie i śmierć

[MVP] HP, podstawowe obrażenia, pancerz, morale i śmierć zgodnie z GDD §9.4 i TDD §12. Postać martwa nie pracuje, nie walczy, nie konsumuje i nie może otrzymywać poleceń. Brak wskrzeszenia w bieżącym stanie świata; ręczny odczyt wcześniejszego zapisu pozostaje normalną funkcją gry.

[DOC] Rozbudowany system obejmuje zmęczenie, rany, choroby, trwałe blizny i możliwe ograniczenia sprawności. Rany mają określony rodzaj, nasilenie, wpływ na funkcję i warunki leczenia. [P] Przykładowe stany: powierzchowna rana, złamanie, krwawienie, zakażenie, uraz ograniczający ruch. Szczegółowy podział ciała, prawdopodobieństwa obrażeń i algorytm leczenia wymagają osobnego Combat/Health Design. Nie rozliczać tej samej rany jako niezależnych pełnych obrażeń HP przy każdej aktualizacji.

Leczenie może wymagać medyka, czasu, odpoczynku, ziół i materiałów medycznych. Dostęp do leczenia jest faktyczny, nie globalny. Ranna postać może wrócić do pracy o mniejszych wymaganiach lub zostać instruktorem, jeśli jej stan na to pozwala. Nie resetować przy tym profesji ani doświadczenia.

### 11.1. Procedura śmierci

Operacja musi być jednokrotna i spójna z kolejnością ticku TDD §4.2:

1. Oznaczyć postać jako martwą i wykluczyć ją z dalszych akcji w tym samym ticku.
2. Anulować rozkazy, aktywne zajęcie i rezerwacje; zwolnić slot stanowiska.
3. Rozliczyć ładunek i wyposażenie przez InventorySystem zgodnie z regułą łupu/odzysku TDD §11–12. Nie przyznawać jednocześnie łupu i zwrotu do magazynu.
4. Zaktualizować ludność, drużynę, oddział, spójność szyku, grupy kontrolne i referencje zadań.
5. Zapisać wydarzenie biograficzne; docelowo zaktualizować relacje, gospodarstwo i ewentualny spadek.
6. Usunąć aktywną reprezentację w kontrolowanym punkcie końca kroku, zachowując historyczne ID i niezbędne dane.

Śmierć może obniżyć zdolność produkcyjną osady, przerwać wątek RPG lub pozostawić oddział bez dowódcy. W MVP śmierć protagonisty może kończyć sesję; docelowe warunki porażki pozostają [OPEN]. Nie wprowadzać dziedziczenia sterowania bohaterem bez decyzji właściciela.

## 12. Wojsko i mobilizacja

### 12.1. Status służby

| Status / funkcja | Charakterystyka |
|---|---|
| Cywil | Pracuje i realizuje potrzeby osady |
| Rekrut | Przechodzi szkolenie |
| Milicjant | Cywil z przydziałem mobilizacyjnym |
| Żołnierz | Zawodowo pełni służbę |
| Weteran | Doświadczony wojownik, może wrócić do cywila |
| Drużynnik | Stały lub elitarny wojownik władcy |
| Dowódca | Kieruje oddziałem |
| Najemnik | Służba na podstawie umowy |

Status służby, doświadczenie i dowodzenie nie są jednym liniowym drzewem awansu. Weteran może być dowódcą albo cywilem, milicjant może być doświadczony, a najemnik może dowodzić. [P] Dane rozdzielają typ służby, bieżącą mobilizację, uprawnienie do dowodzenia i biegłość.

### 12.2. Mobilizacja i demobilizacja

- Gracz wybiera istniejących uprawnionych mieszkańców; brak tworzenia gotowego żołnierza w koszarach.
- System sprawdza życie, dostępność, stan postaci i właściwe wyposażenie lub możliwość jego pobrania.
- Zwalnia aktualną pracę i jej rezerwacje, zapisuje przydział powrotny, rozlicza ładunek.
- Postać odbiera fizyczny sprzęt z lokalnego źródła, szkoli się według zakresu danego etapu, otrzymuje rolę i może dołączyć do oddziału.
- Po demobilizacji opuszcza oddział, zwraca przydzielony sprzęt zgodnie z regułami własności, wraca do poprzedniego zawodu i dostępnego stanowiska. Jeśli stanowisko już nie istnieje, szuka nowego przydziału lub jest bezczynna z jawnym powodem.

Czas szkolenia, koszt utrzymania, wynagrodzenie i warunki służby zawodowej będą balansowane oddzielnie. Mobilizacja jest decyzją ekonomiczną: 30 osób powołanych ze stuosobowej osady oznacza nawet 30 mniej dostępnych pracowników, jeśli wszyscy wcześniej wykonywali pracę. Nie oznacza automatycznie zmniejszenia całkowitej produkcji dokładnie o 30%.

#### CHR-A06 — wartość specjalistów

Mieszkaniec o wysokiej sile może być dobrym żołnierzem, ale zarazem niezastąpionym kowalem. Śmierć, zranienie, mobilizacja lub długa nieobecność specjalisty pozbawia osadę jego pracy, a w przypadku braku zastępcy blokuje receptury wymagające jego kwalifikacji. Gracz ma powód, aby chronić rzemieślników i szkolić następców. Nie zapewniać darmowego zastępstwa przez anonimową populację.

[P] UI pokazuje profesję, biegłość oraz dostępność innych kwalifikowanych pracowników podczas wyboru do mobilizacji. Opcjonalne flagi: ochrona przed automatycznym poborem, rezerwa, służba. Ręczne powołanie uprawnionej osoby pozostaje możliwe w granicach wcześniejszych zasad posłuszeństwa i odmowy.

### 12.3. Formacje i rozwój bojowy

Sprawność bojowa wynika z atrybutów, biegłości w broni, dyscypliny, wyposażenia, zdrowia i morale. Formacje pozostają faktyczną geometrią oddziału według GDD §9 i TDD §9. Mur tarcz wymaga odpowiedniego sprzętu w przednim szeregu i spójności szyku; postawa broni drzewcowej wymaga właściwego uzbrojenia i gotowości. Dyscyplina docelowo może wpływać na szybkość formowania, odporność na utratę spójności i zachowanie pod presją [P]. Nie zastępuje warunków geometrycznych ani sprzętowych.

Oddział posiada morale zbiorowe niezależne od osobistych stanów poszczególnych żołnierzy; dokładny sposób agregacji i wpływ dowódcy wymagają Combat Design. Jedna postać należy najwyżej do jednego aktywnego oddziału. Grupy kontrolne UI mogą zawierać te same osoby w różnych zestawach, ale nie są oddziałami.

## 13. Protagonista, towarzysze i niezależni NPC

Jeden protagonista [Z] pełni główną funkcję RPG, ale korzysta z tego samego modelu postaci co inni ludzie. Jego wyróżniki to znaczenie fabularne, zakres dialogów, uprawnienia gracza i dostęp do progresji narracyjnej. Nie jest konieczne ograniczanie sterowania innymi jednostkami tylko dlatego, że istnieje główny bohater.

Towarzysze mogą być przygotowani fabularnie lub rekrutowani spośród mieszkańców [Z]. Postać fabularna może posiadać dodatkowe dane narracyjne bez osobnego systemu zdrowia i ekwipunku. Mieszkaniec dołączający do drużyny zachowuje biografię, profesję, rodzinę i umiejętności; w czasie wyprawy nie generuje jednocześnie pracy w osadzie. Powrót do życia cywilnego nie powoduje utraty zdobytego doświadczenia.

NPC innych osad i frakcji korzystają z identycznego modelu domenowego. Brak uprawnienia do bezpośredniego sterowania nie zmienia formatu danych. Ich autonomia jest regulowana polityką frakcji, przydziałem i zachowaniem lokalnym. Zmiana przynależności aktualizuje uprawnienia, nie tworzy nowej jednostki.

[DOC] Odległe regiony stosują niższy poziom szczegółowości symulacji zgodnie z TDD §13. Nie trzeba obliczać każdej ścieżki poza aktywnym obszarem, ale nie wolno resetować tożsamości, wieku, wyposażenia, relacji i wyników działań. Bilans zasobów i upływ czasu muszą pozostać spójne. Przejście między symulacją szczegółową i uproszczoną wymaga jawnego rozliczenia trwających zadań. W MVP cała mapa testowa pozostaje aktywna.

## 14. Interfejs i ograniczenie mikrozarządzania

| Widok | Najważniejsze informacje i akcje |
|---|---|
| Selekcja RTS | Imię, zdrowie, rola, rozkaz, stan wykonania |
| Karta postaci | Atrybuty, umiejętności, poziom, profesja, wyposażenie, potrzeby |
| Panel populacji | Liczba mieszkańców, status pracy, nieobecni, filtry i przyczyny bezczynności |
| Panel pracy | Profesje, miejsca pracy, priorytety, dostępność pracowników |
| Panel oddziału | Członkowie, sprzęt, spójność, morale, formacja |
| Panel drużyny RPG | Towarzysze, stan wyprawy, ekwipunek, działania |
| Biografia / rodzina [DOC] | Wiek, wydarzenia, relacje, gospodarstwo, majątek |

Karta postaci może pokazywać więcej danych niż interfejs grupowy; przy zaznaczeniu 20 jednostek najważniejsze są zbiorcze statusy i polecenia, nie 20 pełnych kart. Gracz ma otrzymywać przyczynę problemu i możliwość podjęcia działania (np. „brak chleba w dostępnym magazynie”, „brak drogi do kuźni”, „nie ma wymaganej tarczy”). Nie zastępować komunikatów technicznych niejasnym stanem „idle”.

Trzy poziomy zarządzania: indywidualny (rozkazy, ekwipunek), organizacyjny (profesje, stanowiska, limity produkcji, oddziały) i polityka osady (docelowo zarządcy, podatki i zasady dystrybucji). Funkcje grupowe i automatyzacja mają zastępować konieczność powtarzania codziennych poleceń dla każdego mieszkańca.

## 15. Kontrakt techniczny i stan danych

Sekcja opisuje rozszerzenia istniejących kontraktów, nie gotowy kod ani nową architekturę.

### 15.1. Właściciele stanu

| System | Odpowiedzialność |
|---|---|
| `WorldState` | Autorytatywne rejestry encji, trwałe ID, tick i zapis |
| `CharacterSystem` | HP, role, przydziały, potrzeby, umiejętności i rozwój postaci |
| `JobSystem` / `JobScheduler` | Aktywne zajęcie, przydział zadań, blokady i przerwania |
| `InventorySystem` | Wyposażenie, zapasy, transfery, rezerwacje i konsumpcja |
| `FormationSystem` / systemy walki | Oddziały, spójność, ataki i wyniki walki przekazywane do właścicieli stanu |
| `SettlementSystem` | Rejestr mieszkańców, polityka i agregaty osady |
| `QuestSystem` | Cele narracyjne, wybory i jednokrotne nagrody |
| Systemy społeczne [DOC] | Gospodarstwa, relacje, demografia i dziedziczenie — granice modułów do przyszłego TDD |

Nie tworzyć równoległego stanu zdrowia lub zapasu w AI, UI ani scenie 3D. Zmiany między systemami odbywają się poprzez walidowane operacje i zdarzenia. Właściciele powiązań aktualizują obie strony relacji atomowo lub odbudowują indeks ze źródła prawdy.

### 15.2. Schemat logiczny

Zachować minimalne `CharacterState` z TDD §5.2. Poniżej pola docelowe (nazwy rozszerzeń [P], nie obowiązek tworzenia pustych pól na zapas):

```text
CharacterState
  id, archetype_id, name, faction_id, settlement_id
  position_xz, facing, hp, alive
  profession_id, previous_profession_id, assignment
  skills, needs, inventory_id, equipment
  order_queue, active_job_id, squad_id
  -- minimalne rozszerzenia logistyczne najpóźniej M3-04 --
  strength, cargo_inventory_id
  -- rozszerzenia według zakresu --
  culture_id, birth_tick, birthplace_id, household_id
  attributes, level, general_xp, skill_progress
  learned_profession_ids, trait_ids, social_status_id
  service_status, mobilization_state, control_mode
  personal_morale, satisfaction, loyalty
  injuries, history_event_ids
  personal_wallet, party_id, narrative_ref
```

`strength` i `cargo_inventory_id` są proponowanymi nazwami pól, a nie wymogiem odrębnych klas. STR ma być jednym źródłem prawdy; po dodaniu `attributes` nie przechowywać drugiej niezależnej wartości siły. Limit transportu obliczać z STR, nie zapisywać jako osobnej modyfikowalnej statystyki. Przydział musi określać miejsce i funkcję pracy. `equipment` zachowuje kontrakt danych TDD, a mutacje wykonuje InventorySystem. Złożone relacje, prawa własności, gospodarstwa i wydarzenia historyczne mogą mieć osobne rejestry. Nie kopiować jednego ID zdarzenia lub towaru do kilku niezależnie edytowalnych struktur. Definicje contentu w `.tres` pozostają niezmienne w runtime. Docelowe `SkillDef`, `TraitDef` i definicje statusów to propozycje do wdrożenia wtedy, gdy są potrzebne, zgodnie z rejestrem contentu TDD §5.1.

### 15.3. Niezmienniki

- Jedna tożsamość → jedno trwałe ID; ID nieużywane ponownie.
- Jedna żywa postać → najwyżej jedno aktywne zajęcie ruchowo-robocze i jeden aktywny oddział.
- Martwa postać → brak wykonywania rozkazów, aktywnej pracy i członkostwa w oddziale.
- Zmiana roli → zachowanie umiejętności, tożsamości i nierozliczonego majątku.
- Każdy przedmiot → jedna fizyczna lokalizacja; brak ujemnych stanów i duplikacji.
- Przerwanie zadania → rozliczenie rezerwacji i ładunku, a nie ich niejawna utrata.
- Nagroda, konsumpcja, śmierć lub spadek → jednokrotna operacja.
- Pauza → brak postępu potrzeb, pracy, walki, wieku i leczenia.
- Rezydencja i miejsce pobytu → niezależne; zmiana obu wymaga jawnych reguł.

### 15.4. Wydajność i zapis

Stosować harmonogram TDD §4.2: planowanie początkowo 5 Hz, potrzeby 1 Hz, ruch 30 Hz, pozostałe systemy według ustalonego budżetu; częstotliwości podlegają profilowaniu. Nie przeliczać osobowości, więzi i demografii w każdej klatce. W przyszłości relacje aktualizować zdarzeniowo, procesy demograficzne na odpowiednich granicach kalendarza. Zachować powtarzalność przy tym samym seedzie i kolejności działań w ramach wspieranego buildu. Weryfikować 50 i 200 autonomicznych postaci według ROADMAP M3 i M6.

Zapis wersjonowany JSON musi zachowywać wszystkie aktywne elementy stanu danego etapu, m.in. potrzeby, umiejętności, wyposażenie, kolejkę poleceń, przydziały, rezerwacje, postęp pracy, stan oddziału oraz stan losowości. W przyszłości również wiek, gospodarstwa, relacje, prywatny majątek i rany. Indeksy odtwarzalne odbudować, a nie traktować jako równoległe źródło danych. Nie dodawać obowiązkowej funkcji migracji zapisów między wydaniami do MVP poza zakresem TDD, ale każda zmiana schematu musi być jawna i nie może po cichu niszczyć starych zapisów.

### 15.5. Rozszerzenia docelowe [P]

Relacja szkoleniowa przechowuje identyfikatory nauczyciela, ucznia i umiejętności. Zadanie zespołowe ma jeden postęp i wiele slotów uczestników; każdy uczestnik zachowuje jedno aktywne zajęcie. Receptura określa wymagane kwalifikacje. Zapis zachowuje postęp EXP i rozliczone nagrody, członkostwo w zadaniu, relację szkoleniową i zapasy domowe; zamówienie specjalne zachowuje wynik losowania zgodnie z RPG_DESIGN. Nie wdrażać nowych pól przed potrzebnym etapem.

## 16. Przykład pełnego życia postaci [P]

Ælfric Żelaznoręki, 34 lata, mieszkaniec osady gracza, kowal z biegłością 78, wyszkolony w obsłudze włóczni. Ma rodzinę, gospodarstwo domowe, osobisty majątek i przydział w kuźni. W zwykłym dniu pobiera żywność, idzie do pracy i wykonuje receptury, rozwijając fach. Przydzielony uczeń zdobywa wiedzę podczas szkolenia.

W razie najazdu Ælfric zostaje zmobilizowany. Zwolniony slot kuźni może pozostać pusty lub zostać zajęty przez innego pracownika. Kowal pobiera włócznię i tarczę z rzeczywistego zapasu osady, dołącza do oddziału i bierze udział w obronie. W trakcie walki otrzymuje ranę. Po demobilizacji odbywa leczenie, a następnie wraca do kuźni z nabytym doświadczeniem bojowym. Jeśli nie może wykonywać ciężkiej pracy, może szkolić uczniów lub zmienić profesję. W przypadku śmierci znika jego zdolność do pracy, a majątek i relacje zostają rozliczone.

Przez cały scenariusz Ælfric posiada to samo ID. Zdarzenia dotyczące rodzin, szkolenia i szczegółowych ran należą do przyszłego zakresu; wariant MVP sprawdza pracę, mobilizację, walkę, HP, demobilizację i trwałość tożsamości.

## 17. Etapy implementacji

Nie wprowadza się nowych zadań ani nie zmienia statusów w ROADMAP. Poniższe mapowanie wskazuje, które części dokumentu czytać przy istniejących zadaniach.

| Etap / zadanie | Zakres charakteru postaci |
|---|---|
| M1 | Minimalny `CharacterState`, wspólna tożsamość, ruch, selekcja, rozkazy, nawigacja |
| M2 | Oddział, podstawowe wyposażenie, wymagania szyku |
| M3-03 | Profesje, lokalne przydziały, scheduler i FSM; przygotowanie STR dla transportu |
| M3-04 | Udźwig STR/4, przenoszenie zasobów, ograniczenie przydziałem miejsca pracy, bezpieczne przerwanie zajęcia |
| M3-05–08 | Samodzielne dostawy budowniczych i rzemieślników; tragarze przypisani do miejsca pracy |
| M3-10 | Głód, konsumpcja, podstawowy odpoczynek i chata bez pełnego systemu snu i mieszkalnictwa |
| M4-01 | Rozszerzenie istniejącego STR o pozostałe podstawowe atrybuty według zakresu, zdrowie, doświadczenie, wspólny model drużyny i NPC |
| M4-04 | Mobilizacja, demobilizacja i zachowanie przydziału |
| M4-05–06 | Walka, morale, śmierć, sprzęt i skutki gospodarcze |
| M4-07–08 | UI postaci i zintegrowane testy |
| M5 | Zapis/odczyt, zegar, integracja RPG z gospodarką |
| M6 | Testy wydajności i balans 50–200 postaci |
| M7-05 / M7-07 | Rozszerzenie progresji, osobowości, relacji, potrzeb, rodziny i gospodarki osobistej |
| M7-01 | Uproszczona symulacja odległych regionów |

Proponowana kolejność po MVP [P]: najpierw pełna progresja i szkolenie, następnie rozszerzone potrzeby oraz cechy charakteru, relacje i mieszkania, gospodarka osobista, wreszcie demografia i dziedziczenie po ustaleniu kalendarza. Szczegółowe rany koordynować z Combat Design. Każdy etap wymaga odrębnej akceptacji zakresu i kontraktów TDD.

[P] Przy planowaniu M3-06 sprawdzić, czy minimalne kwalifikacje i wydajność wymagają wcześniejszego udostępnienia biegłości niż M4-01. Wspólna budowa i pełna krzywa EXP są kandydatami na rozszerzenie prototypu, nie automatycznym zwiększeniem MVP. Uczniowie, karczmy, pełna dystrybucja, estetyka i zamówienia specjalne pozostają DOC. Szczegółowa integracja w INTEGRATION.md.

## 18. Kryteria akceptacji systemu postaci

Poniższe kryteria uzupełniają istniejące A01–A15, nie zastępują ich ani nie tworzą nowych bramek dla funkcji po MVP. Identyfikatory `CHR-T` są lokalne dla tego dokumentu.

| ID | Etap | Scenariusz i wymagany rezultat |
|---|---|---|
| CHR-T01 | MVP | Mieszkaniec zmienia zawód: ID, zdrowie, wyposażenie i dotychczasowe umiejętności pozostają. |
| CHR-T02 | MVP | Bez rozkazów pracownik wykonuje przydział, kończy pracę lub wskazuje przyczynę bezczynności. |
| CHR-T03 | MVP | Bezpośredni rozkaz przerywa rutynę; po zakończeniu postać wraca do pracy, o ile przydział jest nadal dostępny. |
| CHR-T04 | MVP | Dwie osoby próbują pobrać ostatni chleb: konsumpcja dotyczy jednej realnej sztuki, nie dwóch. |
| CHR-T05 | MVP | Przerwanie transportu zachowuje ładunek i zwalnia niepotrzebne rezerwacje. |
| CHR-T06 | MVP | Mobilizacja czterech mieszkańców zmienia role bez tworzenia kopii; zmniejsza dostępną siłę roboczą. |
| CHR-T07 | MVP | Demobilizacja przywraca zawód i dostępny przydział; usunięte stanowisko nie powoduje teleportacji lub błędnej pracy. |
| CHR-T08 | MVP | Śmierć pracownika lub żołnierza zwalnia zadania, rozlicza wyposażenie i aktualizuje stan ludności oraz oddziału. |
| CHR-T09 | MVP | Nieprawidłowy rozkaz i wymuszony odwrót mają jawną przyczynę widoczną graczowi. |
| CHR-T10 | MVP | Zapis podczas pracy lub mobilizacji i ponowny odczyt zachowują tożsamość oraz bilans zasobów. |
| CHR-T11 | MVP | Pauza nie zmienia HP, sytości ani postępu pracy; przy tym samym czasie symulacji wyniki nie zależą od FPS. |
| CHR-T12 | M6 | 50 i 200 autonomicznych postaci są profilowane według TDD/ROADMAP; brak gorących pętli przy zablokowanych zadaniach. |
| CHR-T13 | DOC | Praktyka i nauczanie zwiększają właściwą umiejętność; ponowny odczyt nie powtarza XP. |
| CHR-T14 | DOC | Narodziny tworzą nowe ID, starzenie je zachowuje, migracja przenosi rezydenta bez duplikacji populacji. |
| CHR-T15 | DOC | Własność prywatna, wyposażenie służbowe, zakup i spadek zachowują bilans towarów i waluty. |
| CHR-T16 | DOC | Ranna postać otrzymuje ograniczenie funkcji, może zmienić profesję i odzyskać zdolności zgodnie z leczeniem. |
| CHR-T17 | DOC | NPC po ponownym wejściu do regionu zachowuje tożsamość, stan, upływ czasu i majątek. |
| CHR-T18 | DOC | Towarzysz rekrutowany spośród cywilów przestaje pracować podczas wyprawy i po powrocie zachowuje rozwój. |
| CHR-T19 | DOC | Cechy, relacje i lojalność wpływają na zachowanie bez losowego anulowania poprawnych rozkazów w normalnych warunkach. |
| CHR-T20 | M3 | STR 10 daje udźwig 2, STR 20 daje 5; wszystkie profesje używają tej samej reguły, STR 1–3 nie rozpoczyna dodatniej dostawy. |
| CHR-T21 | M3 | Tragarz dostarcza wyłącznie w ramach przypisanego miejsca pracy; budowniczy priorytetowo dostarcza na własną budowę. |
| CHR-T22 | M3 | Rzemieślnik bez tragarza fizycznie przynosi materiały i nie nalicza produkcji podczas transportu. |

Testy szczegółowe rezerwacji i przepływu zasobów: ECO-T01–ECO-T14 i ECO-A-T01–10 w ECONOMY_DESIGN. Powyższe rozszerzenia nie oznaczają zaliczenia testów ani zmiany statusów ROADMAP.

### 18.1. Dodatkowe kryteria CHR-A

| ID | Scenariusz | Oczekiwany wynik |
|---|---|---|
| CHR-A-T01 | Ta sama czynność, różna biegłość | Wyższa biegłość wpływa na szybkość/jakość zgodnie z konfiguracją. |
| CHR-A-T02 | Ta sama praca, poziom 20 i 95 | Poziom 95 zdobywa mniej EXP. |
| CHR-A-T03 | Nauczyciel 49 i 50 | Możliwość przypisania ucznia od 50 w danej umiejętności. |
| CHR-A-T04 | Nieobecny nauczyciel | Brak premii za wspólną pracę. |
| CHR-A-T05 | Dodatkowy aktywny budowniczy | Wzrost tempa; nieobecny pomocnik nie zwiększa tempa. |
| CHR-A-T06 | Kowal bez kwalifikacji | Brak samodzielnego dostępu do wymagającej receptury. |
| CHR-A-T07 | Mobilizacja jedynego specjalisty | Praca ustaje, jeśli nikt inny nie spełnia wymagań. |
| CHR-A-T08 | Dom i karczma | Dom preferowany, karczma możliwa przy spełnieniu warunków; różny efekt sytości. |
| CHR-A-T09 | Zmiana zawodu / powrót z wojska | Umiejętności postaci zachowane. |

Testy nie zostały wykonane w Godot. Stosować na etapach, na których dana funkcja została wdrożona; nie są nowymi bramkami MVP.

## 19. Otwarte kwestie i synchronizacja dokumentacji

| Obszar | Następna decyzja |
|---|---|
| Czas i demografia | Kalendarz, długość roku, upływ lat oraz tempo narodzin i starzenia |
| Progresja | Dokładne krzywe EXP (malejące tempo zatwierdzone), mnożniki, talenty i wzrost atrybutów |
| Szkolenie i praca | Wielkość i rodzaj premii ucznia, limity, progi receptur, wkład zespołu i odzysk materiałów; 50 i 75 są progami zatwierdzonymi |
| Gospodarstwa i karczmy | Wiek dzieci, wybór miejsca posiłku, sytość, socjalizacja, reguły dostaw i tiery domów |
| Ekonomia | Wynagrodzenia, ceny, podatki, uprawnienia, zasady własności i spadków |
| Logistyka | Minimalny udźwig, wpływ wyposażenia i ran na STR/ładunek, czasowe zastępstwo tragarza, zasięg magazynów; pełny rejestr LOG w ECONOMY_DESIGN §15 |
| Społeczeństwo | Konkretne statusy, hierarchie obu kultur, małżeństwo i gospodarstwa |
| Autonomia | Progi potrzeb, odmowy, lojalności, emigracji i reakcji awaryjnych |
| Zdrowie | Szczegóły ran, chorób, regeneracji i kosztów medycyny |
| Wojsko | Koszty służby, szkolenia, warunki awansu, powołania i umowy najemnicze |
| Protagonista | Docelowe warunki porażki i zakończenia sesji |

Istotne doprecyzowania względem plików v0.1:

- `GDD.md` §6.1 zawiera sześć atrybutów; zatwierdzono osiem docelowych (dodano WIL i AGI). Podstawowy model MVP pozostaje bez zmian.
- `GDD.md` §19 pozostawia protagonistę, skalę populacji, trwałość śmierci i pozyskiwanie mieszkańców jako kwestie otwarte. CH01, CH06, CH11 i CH16 zamykają decyzje dotyczące kierunku, ale nie szczegóły tempa i warunków porażki.
- `TDD.md` §8 i ROADMAP M3-10 różnią się poziomem opisu odpoczynku i chaty: zachować zakres M3-10, nie wdrażać pełnego cyklu snu i mieszkalnictwa.
- TDD §4.1 pozostawia czas do walidacji. Pełna demografia wymaga rozwiązania problemu kalendarza z §7.2 niniejszego dokumentu.
- GDD §8.3 i TDD §8, §10–11 wymagają synchronizacji lokalnych przydziałów oraz udźwigu STR/4; należy zachować fizyczne rezerwacje i wspólną tablicę zadań, lecz nie dobierać dowolnego wolnego tragarza. STR jest potrzebne już w M3-04. Szczegóły w ECONOMY_DESIGN §16.
- `AGENTS.md` powinien wskazywać `CHARACTER_DESIGN.md` i `ECONOMY_DESIGN.md` jako dodatkowe specyfikacje domenowe, a `ROADMAP.md` może odsyłać do nich w M1–M4 i M7. Aktualizacje tych plików nie są częścią niniejszego dokumentu.

## 20. Instrukcja dla Codex

Przed zadaniem dotyczącym postaci przeczytaj właściwe sekcje GDD, TDD, AGENTS, ROADMAP i niniejszego dokumentu. Przy logistyce i ekwipunku obowiązkowo przeczytaj ECONOMY_DESIGN §2–7, §14–16; przy konsumpcji i dystrybucji §11–12. Przy produkcji i kwalifikacjach przeczytaj PRODUCTION_DESIGN, przy budynkach BUILDING_DESIGN, przy zamówieniach RPG_DESIGN; sprawdź INTEGRATION. Implementuj wyłącznie funkcje należące do bieżącego zadania. Zachowuj jeden model postaci i istniejące kontrakty dotyczące identyfikatorów, własności stanu, rezerwacji, czasu oraz zapisu. Nie wdrażaj rozbudowanych rodzin, prywatnej gospodarki, cech charakteru i ran jako warunku rozpoczęcia MVP. Nie twórz pustych systemów ani nie zmieniaj działających modułów tylko po to, by od razu odwzorować docelowy schemat. Zgłaszaj konflikty dokumentacji i wyniki testów zgodnie z AGENTS.md.

## 21. Historia dokumentu

| Wersja | Data | Zmiana |
|---|---|---|
| 0.1 | 2026-12-13 | Zapis zatwierdzonego modelu CH01–CH18, specyfikacja postaci, rozdzielenie MVP i zakresu docelowego, kontrakty i kryteria testów. |
| 0.2 | 2026-12-13 | Zatwierdzone zasady lokalnego przydziału tragarzy i samodzielnego zaopatrzenia pracowników, udźwig STR/4, logiczny ekwipunek transportowy, powiązanie z ECONOMY_DESIGN i testy CHR-T20–22. |
| 0.3 | 2026-12-13 | Scalenie CHR-A01–08: specjalizacja, EXP, nauczyciel od 50, współpraca, kwalifikacje, konsumpcja, zaopatrzenie, zamówienia od 75 i testy CHR-A-T01–09. |
