# MARCHIA — ECONOMY DESIGN

**Wersja:** 0.1  
**Data:** 2026-12-13  
**Status:** zatwierdzone zasady logistyki i udźwigu; pozostałe szczegóły według oznaczeń  
**Lokalizacja:** główny katalog repozytorium  
**Powiązania:** `GDD.md` §7–8, §15; `TDD.md` §5, §8, §10–11; `CHARACTER_DESIGN.md` v0.2; `ROADMAP.md` M3–M7; `AGENTS.md`.

## 0. Kontrakt dokumentu

Ekonomia Marchii jest fizyczną symulacją pracy, produkcji, konsumpcji i transportu w świecie RPG / City Builder. Dokument rozwija istniejący GDD i TDD, nie zastępuje ich w pozostałych domenach.

- **[Z]** — zatwierdzona decyzja właściciela, w tym decyzje z wcześniejszego GDD i CHARACTER_DESIGN oraz najnowsze zasady transportu.
- **[MVP]** — funkcja lub kontrakt mieszczący się w aktualnym zakresie prototypu; nie jest poleceniem implementacji poza kolejnością ROADMAP.
- **[DOC]** — kierunek docelowy po MVP, zgodny z dotychczasową wizją.
- **[P]** — propozycja szczegółowa do akceptacji lub walidacji; nie jest zatwierdzoną mechaniką.
- **[OPEN]** — kwestia nierozstrzygnięta.

W sprawie przydziału przewoźników i liczbowego udźwigu nowe decyzje [Z] są nowsze niż TDD v0.1. Zachować techniczną integralność transakcji opisaną w TDD. Rozbieżności i minimalne wymagane korekty zebrano w §16; nie należy ich ignorować ani wdrażać dawnych reguł wbrew decyzji właściciela.

## 1. Filary ekonomii

1. Każdy fizyczny towar ma jedno konkretne miejsce: źródło, bufor, magazyn, ekwipunek lub punkt odzysku.
2. Praca wymaga realnej postaci obecnej przy stanowisku. Transport i produkcja zajmują czas oraz konkurują o tę samą siłę roboczą.
3. Logistyka jest zdecentralizowana według miejsca pracy. Centralny scheduler jest narzędziem technicznym, nie globalną pulą wolnych tragarzy.
4. Atrybuty i biegłości mieszkańców mają znaczenie gospodarcze: przede wszystkim STR wyznacza liczbę jednostek surowca w jednym kursie.
5. Łańcuchy produkcyjne tworzą sprzęt, żywność i materiały potrzebne w RPG, wojsku i budownictwie. Mobilizacja ogranicza liczbę dostępnych pracowników.
6. Gracz ustala przydziały i priorytety, a nie musi ręcznie zlecać każdej dostawy.

## 2. Rejestr nowych decyzji

| ID | Status | Reguła |
|---|---|---|
| LOG-Z01 | [Z] | Budowniczy w pierwszej kolejności dostarcza brakujące materiały z magazynu na przydzielony plac budowy. |
| LOG-Z02 | [Z] | Tragarz przypisany do magazynu odbiera zgromadzone surowce i produkty z otoczenia i przynosi je do własnego magazynu. |
| LOG-Z03 | [Z] | Tragarz przypisany do warsztatu lub placu budowy dostarcza materiały do własnego miejsca pracy. |
| LOG-Z04 | [Z] | Jeżeli miejsce pracy nie ma własnego tragarza, rzemieślnicy sami przynoszą potrzebne materiały. |
| LOG04 | [Z] | Bazowy udźwig surowców: `floor(STR / 4)` jednostek. Dotyczy wszystkich pracowników. |

Identyfikatory LOG-Z01–04 nadano w tym dokumencie dla zasad słownych. LOG04 oznacza najnowszą regułę liczbową i zastępuje wcześniejszą propozycję ustalania udźwigu według wagi i objętości. Pozostałe propozycje LOG01–LOG19 nie zostały automatycznie zatwierdzone (§15).

## 3. Miejsce pracy i struktura zatrudnienia

Każde miejsce pracy posiada trwałe ID, określone stanowiska, lokalne zapasy, priorytet oraz listę przypisanych postaci. Plac budowy jest również miejscem pracy. Zawód tragarza jest jeden; funkcja transportowa zależy od miejsca przydziału, a nie od osobnych klas postaci.

| Miejsce pracy | Obsada | Funkcja logistyczna |
|---|---|---|
| Magazyn | Tragarze | Odbierają dostępne towary ze źródeł i składów w okolicy, dostarczają do własnego magazynu. |
| Warsztat | Rzemieślnicy i opcjonalnie tragarze | Tragarze dostarczają wejścia; bez nich rzemieślnicy samodzielnie się zaopatrują. |
| Plac budowy | Budowniczowie i opcjonalnie tragarze | Obie role dostarczają materiały zgodnie z potrzebami tej budowy. |
| Miejsce wydobycia / zbioru | Pracownicy wydobywczy | Pozyskują surowiec; odkładają go w lokalnym buforze wyjścia. |

[MVP] Pracownik ma najwyżej jedno aktywne zajęcie ruchowo-robocze. Zmiana zawodu, bezpośredni rozkaz i mobilizacja stosują zasady przerwania z CHARACTER_DESIGN §8. Przypisanie do budynku nie przyznaje automatycznego dostępu do zapasów innych osad.

[P] Oddzielne limity stanowisk produkcyjnych i tragarzy w definicji budynku. Przykładowo kuźnia: 1–3 rzemieślników i 0–2 tragarzy; magazyn: 1–8 tragarzy; budowa: 1–8 budowniczych i 0–4 tragarzy. Limity nie są wartościami zatwierdzonymi.

## 4. Ekwipunki i własność

Każdy typ zapasu ma jawnego właściciela stanu w `InventorySystem`. Nazwy poniżej są rolami logicznymi, nie obowiązkiem tworzenia osobnej klasy dla każdej z nich.

| Rola ekwipunku | Zawartość | Etap |
|---|---|---|
| `CargoInventory` | Ładunek przewożony przez postać, także odzyskiwany po anulowaniu | MVP |
| `Equipment` | Założona broń, pancerz, narzędzia | MVP |
| `PersonalInventory` | Przedmioty użytkowe i osobiste, niezależne od dostaw | Prosty ekwipunek MVP; prywatna własność DOC |
| `InputInventory` | Materiały dostępne do produkcji | MVP |
| `OutputInventory` | Wyprodukowane lub wydobyte towary czekające na odbiór | MVP |
| `ConstructionInventory` | Materiały zgromadzone na danej budowie | MVP |
| `WarehouseInventory` | Lokalny zapas dystrybucyjny | MVP |
| `RecoveryInventory` | Odłożony ładunek, odzysk, łup | MVP |
| `HouseholdInventory` | Zapasy gospodarstwa domowego | DOC |

[P] Rozdzielić ładunek służbowy od przedmiotów osobistych co najmniej logicznie. Można wykorzystać istniejące `inventory_id`, indeks ról i jeden dodatkowy identyfikator ładunku, bez przepisywania działającego systemu. Jedna sztuka nie może jednocześnie występować w obu ekwipunkach ani w slocie wyposażenia i w stosie.

[Z] Model ekonomiczny centralny w MVP (osada dysponuje zasobami) i hybrydowy docelowo (prywatny majątek plus zasoby osady). Centralna własność nie oznacza centralnego, teleportującego magazynu. Przewożenie cudzego towaru nie zmienia jego właściciela prawnego. Zapas zarezerwowany nadal istnieje w miejscu źródłowym do chwili pobrania.

## 5. Udźwig zależny od STR [Z]

Bazowa liczba jednostek surowca, które pracownik może transportować równocześnie:

```text
X = floor(STR / 4)
```

Zaokrąglenie w dół wynika z przykładu właściciela: STR 10 daje 2, a STR 20 daje 5 jednostek. Nie stosować zaokrąglenia do najbliższej liczby ani sufitu. Zawód nie daje dodatkowego wrodzonego udźwigu. Dotyczy to tragarzy, budowniczych, rzemieślników i innych pracowników realizujących dostawę surowców.

| STR | X |
|---:|---:|
| 1–3 | 0 |
| 4–7 | 1 |
| 8–11 | 2 |
| 12–15 | 3 |
| 16–19 | 4 |
| 20 | 5 |

Minimalny udźwig 1 dla słabych postaci był osobną propozycją (LOG13), nie został zatwierdzony. Do czasu zmiany obowiązuje literalny wzór: STR poniżej 4 nie pozwala rozpocząć kursu z surowcem; nie tworzyć pustej dostawy. Przykładowy powód bezczynności: `insufficient_carry_capacity`.

### 5.1. Obliczanie partii dostawy

[MVP] Jeden rodzaj towaru na zadanie (istniejący kontrakt TDD). Dla surowca liczba pobieranych sztuk jest ograniczona przez udźwig, już posiadany ładunek, rezerwacje, dostępność źródła, pozostałą potrzebę celu oraz jego wolną pojemność. Nie pobierać więcej tylko dlatego, że pracownik może więcej unieść.

```text
available_cargo = max(0, floor(STR / 4) - cargo_on_hand - cargo_reserved_in)
quantity = min(available_cargo,
               available_source_units,
               unreserved_destination_demand,
               unreserved_destination_space_in_item_units)
```

Wszystkie wartości są nieujemnymi liczbami całkowitymi. `quantity = 0` oznacza brak nowego zadania. Rezerwację wchodzącą do przewoźnika konsumuje się przy pobraniu; nie liczyć ponownie własnej rezerwacji przy walidacji tej samej dostawy. Równolegle zachować ograniczenie pojemności fizycznych ekwipunków z TDD.

[P] Dla scenariuszy MVP ustawić koszt jednostki surowca w ładunku na 1 umowną jednostkę pojemności, tak aby reguła X nie została przypadkowo osłabiona przez zróżnicowane `weight_units`. Pojemność magazynu może mieć odrębną jednostkę, a przelicznik miejsca celu musi być jawny. Wzór nie rozstrzyga jeszcze udźwigu indywidualnych broni, pancerzy, bagażu osobistego, wozów ani zwierząt. Nie stosować go jako limitu liczby założonych przedmiotów.

### 5.2. Przykład: dostawa 20 jednostek drewna

| STR | Maksymalna partia | Minimalna liczba kursów* |
|---:|---:|---:|
| 6 | 1 | 20 |
| 10 | 2 | 10 |
| 14 | 3 | 7 |
| 18 | 4 | 5 |
| 20 | 5 | 4 |

*Przy pełnej dostępności towaru i miejsca docelowego, pustym ładunku początkowym oraz bez przerw. Ostatni kurs może być niepełny (np. 6 × 3 + 2 = 20). Liczba kursów nie jest bezpośrednim mnożnikiem wydajności produkcji; zależy również od długości trasy, czasu interakcji i dostępności zapasów.

### 5.3. Rozwój i zmiany STR

CHARACTER_DESIGN definiuje atrybuty w skali 1–20. Na potrzeby M3 należy udostępnić STR przed pełną progresją RPG z M4, najlepiej jako minimalne pole stanu postaci i wartość startową w danych archetypu. Nie tworzyć osobnego atrybutu siły tragarza.

[OPEN] Czy w obliczeniu używać STR bazowego, czy efektywnego po ranach i modyfikatorach; czy praca fizyczna rozwija siłę; czy sprzęt zwiększa udźwig. [P] W MVP używać bieżącej zapisanej wartości STR bez dodatkowych modyfikatorów; do testów przyjąć 10 dla przeciętnego archetypu. Jeżeli w przyszłości limit zmniejszy się podczas kursu, nie usuwać nadmiaru towaru. Zablokować dalsze pobieranie i zaplanować fizyczne rozliczenie ładunku; zasady spowolnienia pozostają otwarte.

## 6. Reguły wyboru zadań logistycznych

Poniższe priorytety dotyczą normalnego czasu pracy po uwzględnieniu nadrzędnych rozkazów, bezpieczeństwa i pilnych potrzeb według CHARACTER_DESIGN §8 i TDD §8. Nie nakazują przerwania niebezpiecznego ani niewykonalnego działania.

### 6.1. Budowniczy

1. Jeżeli niesie wcześniej pobrany ładunek, rozlicza go zgodnie z aktywnym zadaniem.
2. Jeżeli jego plac budowy wymaga jeszcze materiałów, w pierwszej kolejności podejmuje możliwą dostawę z magazynu.
3. Jeżeli materiały są dostępne na budowie i etap pozwala na pracę, buduje.
4. Jeżeli brakuje materiałów i nie istnieje wykonalna dostawa ani praca budowlana, oczekuje z jawnym powodem.

[Z] Obecność własnego tragarza nie odbiera budowniczemu obowiązku priorytetowego dostarczania brakujących materiałów. [P] Brak niezarezerwowanego zapotrzebowania po przydzieleniu dostawy innemu pracownikowi oznacza, że nie należy tworzyć dodatkowego kursu; jeśli budowa czeka na komplet, budowniczy oczekuje na dostawę. Nie oznacza to fizycznego dostarczenia materiałów.

### 6.2. Tragarz magazynowy

Jego cel dostawy to przypisany magazyn. Wybiera dostępne, zgromadzone towary w okolicy z dopuszczonych źródeł, w tym lokalnych buforów wyjścia miejsc wydobycia i warsztatów. Odbiera je i odkłada w swoim magazynie. Nie pobiera wejść z warsztatów ani zapasów zastrzeżonych dla produkcji. Nie staje się automatycznie dostawcą dla dowolnej budowy.

[P] Zdefiniować obszar obsługi poprzez indeks przestrzenny i konfigurowalny zasięg; preferencję dla pełnych lub prawie pełnych składów uwzględniać w priorytecie. Zasięg, jednostka odległości i możliwość regulacji wymagają akceptacji. W MVP można skorzystać z konfiguracji małego scenariusza zamiast rozbudowanego edytora stref.

### 6.3. Tragarz warsztatowy i budowlany

Celem jest własny warsztat lub własny plac budowy. Pobiera brakujące materiały z dostępnego magazynu i dostarcza je do odpowiedniego bufora. Nie zajmuje slotu produkcyjnego i nie wytwarza produktów, chyba że gracz jawnie zmieni przydział.

[P] Podstawowy przepływ MVP prowadzić przez magazyn. Dostawy bezpośrednie z bufora innego warsztatu oraz odwożenie produktów przez tragarza warsztatowego stanowią osobne propozycje; nie są konieczne do podstawowej pętli. Nie tworzyć arbitralnego transportu magazyn → magazyn bez potrzeby lub zadania, aby zapobiec oscylacjom zapasów.

### 6.4. Rzemieślnik bez własnego tragarza

[Z] Gdy warsztat nie ma przypisanego tragarza, rzemieślnik sam przynosi potrzebne materiały. Nie pobiera ich zdalnie. Wykonuje zwykłe zadanie transportowe, odkłada towar do wejścia warsztatu i wraca do produkcji. Czas na transport nie jest czasem produkcji.

Jeżeli materiały są dostępne, może realizować produkcję bez dodatkowego kursu. Jeżeli warsztat ma własnego tragarza, domyślnie to tragarz dostarcza surowce, a rzemieślnik wykonuje produkcję lub oczekuje na wejścia. Chwilowa nieobecność tragarza (sen, głód, choroba, rozkaz) nie jest tym samym co brak przydzielonego tragarza. Automatyczne zastępstwo przy czasowej nieobecności jest propozycją LOG12. Śmierć, demobilizacja z funkcji pracy lub jawna zmiana przydziału powinny aktualizować listę aktywnych stanowisk zgodnie z CHARACTER_DESIGN; jeśli tragarz nie jest już przypisany, działa zatwierdzona reguła samodzielnego zaopatrzenia.

### 6.5. Scheduler i konkurencja

Zachować wspólną, indeksowaną tablicę zadań osady z TDD. Zadanie posiada miejsce obsługiwane (`service_workplace_id` — nazwa [P]) oraz dopuszczalną rolę. Scheduler filtruje kandydatów według ich przydziału i funkcji; priorytet nie daje uprawnień poza tym przydziałem. Dla budowniczego i tragarza budowy może istnieć ta sama pula zadań dostaw do tego placu, ale każda konkretna partia jest rezerwowana tylko raz.

W obrębie dopuszczonych zadań stosować dotychczasowy porządek TDD: priorytet, wiek zadania, szacowany koszt drogi i stabilne ID. Nie wykonywać pełnego pathfindingu dla każdej kombinacji pracownika i źródła. Nie generować powtórnie tego samego zapotrzebowania na już zarezerwowane ilości. Bezrobotny mieszkaniec nie staje się globalnym tragarzem bez przydziału.

## 7. Transakcje, rezerwacje i sytuacje wyjątkowe

Obowiązują niezmienniki TDD §11:

```text
available = on_hand - reserved_out >= 0
used_capacity + reserved_in_capacity <= capacity
```

Dodatkowo rezerwacje na potrzeby dostawy nie mogą przekroczyć rzeczywistego niezaspokojonego zapotrzebowania. Od tej samej potrzeby odjąć każdą aktywną dostawę dokładnie raz, niezależnie od tego, czy ładunek nadal jest u źródła, czy w drodze. Fizycznie dostarczony towar wchodzi do `on_hand`, a jego rezerwacja dostawy wygasa. Nie liczyć jednocześnie obu jako zaspokojenia.

| Faza | Zachowanie |
|---|---|
| CLAIM | Atomowa rezerwacja źródła, miejsca w ładunku, pojemności celu oraz konkretnej potrzeby. Nie zmienia ilości fizycznych. |
| TO_SOURCE | Pracownik dociera do punktu odbioru. |
| PICKUP | Fizyczny transfer z lokalnego źródła do ładunku w zasięgu interakcji. |
| TO_DEST | Transport z zachowaniem rezerwacji celu; towar znajduje się u postaci. |
| DELIVER | Fizyczny transfer do docelowego bufora lub magazynu. |
| DONE | Rozliczenie dostawy, zwolnienie reszt rezerwacji, aktualizacja zapotrzebowania, powrót do wyboru pracy. |

Nie wolno wykonywać transferu poprzez zmianę globalnego licznika. Produkcja, konsumpcja, wydobycie i handel są jawnymi źródłami lub ujściami; zwykły transport ma zerowy bilans sztuk każdego typu.

| Zdarzenie | Obsługa |
|---|---|
| Pełny cel / brak materiału | Nie rozpoczynać zadania bez możliwej dodatniej partii. |
| Anulowanie przed pobraniem | Zwolnić wszystkie rezerwacje; zapas zostaje u źródła. |
| Anulowanie po pobraniu | Zachować ładunek u postaci, rozliczyć potrzebę celu i skierować do fizycznego zwrotu lub odzysku. |
| Zmiana przydziału lub mobilizacja | Zachować ładunek i tożsamość; obsłużyć go przed normalną pracą po zakończeniu bezpośredniego rozkazu. |
| Zniszczenie celu | Zwolnić jego rezerwację, skierować towar do dopuszczonego alternatywnego miejsca lub stanu odzysku. |
| Brak trasy | Zgłosić blokadę, spróbować innego dopuszczonego źródła lub rozliczyć posiadany towar. |
| Śmierć | Jednorazowo zwolnić rezerwacje i przenieść fizyczne rzeczy do punktu odzysku w miejscu śmierci. |
| Zapis / wczytanie | Zachować STR, przydział, ładunek, fazę zadania i ważne rezerwacje; nie powtarzać pobrania. |

Jeżeli nie ma alternatywnego miejsca, towar pozostaje fizycznie w kontrolowanym stanie odzysku; nie znika. Rezerwacje odzysku nie mogą być automatycznie przejęte przez niepowiązane zadanie.

## 8. Katalog towarów i łańcuchy produkcyjne

### 8.1. Zakres MVP

| Kategoria | Towary |
|---|---|
| Drewno | Kłody, deski |
| Żywność | Zboże, mąka, chleb |
| Metalurgia | Ruda, węgiel drzewny, żelazo |
| Uzbrojenie | Włócznia; tarcza, broń jednoręczna, łuk, pancerz dostępne początkowo lub przez handel |
| Waluta | Saldo księgowe, wyjątek od fizycznego transportu |

Stanowiska MVP zgodne z GDD §15.1: magazyn, chata, obóz drwali, tartak, pole/gospodarstwo, młyn, piekarnia, kopalnia, węglarz, huta, kuźnia, punkt handlowy. Plac ćwiczeń może być strefą.

### 8.2. Receptury testowe [P]

Wartości przeniesione z GDD §8.5; są parametrami do kalibracji, nie nowym balansem. Czas w minutach symulacji.

| Stanowisko | Wejście | Wyjście | Czas |
|---|---|---|---:|
| Obóz drwali | Dostępne drzewo | 2 kłody | 10 |
| Tartak | 2 kłody | 4 deski | 10 |
| Pole | Dojrzała uprawa | 4 zboża | 20 |
| Młyn | 4 zboża | 4 mąki | 10 |
| Piekarnia | 2 mąki | 4 chleby | 10 |
| Kopalnia | Dostępne złoże | 2 rudy | 15 |
| Węglarz | 2 kłody | 2 węgle drzewne | 10 |
| Huta | 2 rudy + 1 węgiel | 2 żelaza | 20 |
| Kuźnia | 1 deska + 1 żelazo | 1 włócznia | 15 |

### 8.3. Docelowe branże [DOC/P]

| Branża | Przepływ koncepcyjny |
|---|---|
| Włókiennictwo | Len → przędza → tkanina → odzież, przeszywanice |
| Garbarstwo | Zwierzyna / hodowla → skóry → wyprawiona skóra → sprzęt |
| Uzbrojenie | Żelazo, drewno, skóra → broń, tarcze, pancerze |
| Budownictwo | Kamień, deski; glina → cegły |
| Hodowla | Pasza → zwierzęta → mięso, skóry, wełna, konie |
| Alchemia i medycyna | Zioła → ekstrakty → środki lecznicze |
| Transport | Drewno, tkaniny, skóra, okucia → pojemniki i pojazdy |

Nie wdrażać od razu wszystkich półproduktów. Liczba receptur, wymagania technologiczne, lokalne odmiany kulturowe i koszty pozostają do opracowania wraz z BUILDING_DESIGN oraz balansowaniem.

## 9. Cykl produkcyjny i budowa

`ProductionSystem` korzysta z istniejących buforów. Przed cyklem rezerwuje wszystkie wejścia i miejsce na cały wynik. Jeden aktywny cykl na budynek w MVP. Postęp jest naliczany wyłącznie, gdy właściwy pracownik pracuje fizycznie na stanowisku; sam przydział lub animacja nie wystarcza. Przerwanie cyklu zwalnia rezerwacje i resetuje postęp zgodnie z TDD; materiały są zużywane, a produkt tworzony w jednym commicie przy ukończeniu.

Wydobycie musi rozliczyć stan drzewa, złoża lub uprawy. Zapełnienie bufora wyjścia uniemożliwia uruchomienie kolejnego cyklu, co tworzy rzeczywistą potrzebę odbioru przez logistykę.

Budowa: zatwierdzenie planu tworzy plac i listę wymagań, bez natychmiastowego odjęcia materiałów z globalnego zapasu. Budowniczowie i przypisani tragarze dostarczają materiały. W MVP konstrukcja wymaga pełnego kompletu zarezerwowanego na placu, następnie rzeczywistej pracy; zużycie następuje przy ukończeniu zgodnie z TDD §10.1. Anulowanie wymaga fizycznego odzysku materiałów. Późniejsze etapowe zużycie materiałów wymaga odrębnego projektu.

## 10. Przykład funkcjonowania osady

Magazyn M posiada dwóch tragarzy. Młyn posiada jednego młynarza bez tragarza. Piekarnia posiada piekarza i tragarza. Plac budowy posiada budowniczego. Zboże z pola trafia do jego lokalnego bufora. Tragarz M odbiera zboże i odkłada je w M. Młynarz sam przynosi zboże do młyna, mieli je, odkłada mąkę do bufora wyjścia. Tragarz M odbiera mąkę. Tragarz piekarni dostarcza mąkę z M; piekarz wypieka chleb. Tragarz M odbiera chleb, mieszkańcy pobierają żywność zgodnie z potrzebami. Budowniczy sam przynosi deski z M na swój plac.

Przy STR 10 młynarz musi wykonać dwa pełne kursy po 2 jednostki zboża na recepturę wymagającą 4. Tragarz o STR 20 mógłby dostarczyć potrzebne 4 jednym kursem, ale nie powinien brać piątej jednostki bez innego zdefiniowanego zapotrzebowania. Jeżeli gracz zatrudni tragarza młyna, młynarz odzyska czas na produkcję, a nowy tragarz zniknie z innej potencjalnej pracy. Nie dodawać sztucznej premii do produkcji tylko za obsadzenie stanowiska transportowego.

## 11. Konsumpcja, rozwój i wojsko

[MVP/P] Utrzymać dotychczasowe robocze założenie GDD: 1 jednostka chleba na dobę symulacji na postać. Konsumpcja usuwa rzeczywisty towar z dostępnego ekwipunku; brak zapasu powoduje konsekwencje głodu. Tempo produkcji i zapas startowy kalibrować z czasem dostaw. Nie wiązać zużycia żywności z FPS ani prędkością odtwarzania.

[DOC] Odzież, opał, usługi medyczne, mieszkanie, rozrywka i duchowość tworzą dodatkowy popyt, zgodnie z CHARACTER_DESIGN. Popyt musi być obsługiwany przez rzeczywistą infrastrukturę i dostęp do towarów.

Rekrutacja wojskowa korzysta z tych samych postaci. Włócznia przekazana żołnierzowi znika z zapasu dostępnego do innych zadań i staje się jego wyposażeniem. Mobilizacja budowniczego lub tragarza zmniejsza obsadę miejsca pracy i może wywołać przestój. Demobilizacja przywraca przydział według zasad CHARACTER_DESIGN. Docelowo koszty armii obejmują żywność, wynagrodzenie, wyposażenie, naprawy i utraconą pracę.

## 12. Handel i prywatna gospodarka

[MVP] Punkt handlowy w sąsiedniej osadzie realizuje transakcję po fizycznym dostarczeniu towaru. Waluta jest księgowa. Przed przyjęciem zakupu sprawdzić dostępność towaru, saldo, miejsce na otrzymany ładunek i prawo do sprzedaży. Towar zakupiony pojawia się w rzeczywistym miejscu odbioru albo u postaci, nie automatycznie w odległym magazynie gracza. Nagrody i handel rozliczać dokładnie raz.

[DOC] Gospodarka hybrydowa: mieszkańcy posiadają własne przedmioty i majątek, osada dysponuje strategicznymi zasobami. Karawany łączą osady, transport jest fizyczny, a zapasy odległych regionów mogą być aktualizowane przez uproszczoną symulację bez utraty bilansu. Prywatne płace, ceny, rynki, podatki, cła, umowy i własność nieruchomości pozostają otwarte. Nie implementować osobnej waluty dla każdej kultury ani dynamicznych cen przed ustaleniem zasad gospodarki osobistej.

## 13. Interfejs i diagnostyka

Panel miejsca pracy pokazuje przydzielonych pracowników według ról, ich obecne zadanie, stan wejść i wyjść, potrzeby, dostawy zarezerwowane i fizycznie otrzymane, przyczynę przestoju i priorytet. Panel postaci pokazuje STR, limit jednostek surowca, aktualny ładunek, źródło i cel dostawy. Gracz może przypisać lub odwołać tragarza bez utraty jego doświadczenia ani teleportowania ładunku.

Widok osady odróżnia zapasy fizyczne w magazynach, dostępne do pobrania, zarezerwowane, w drodze, lokalne bufory i spodziewany wynik produkcji. Agregat nie uprawnia do wydania towaru.

[P] Kody diagnostyczne uzupełniające TDD: `insufficient_carry_capacity`, `no_assigned_carrier`, `no_eligible_source`, `waiting_delivery`, `cargo_recovery`. Brak własnego tragarza przy możliwym samodzielnym zaopatrzeniu nie powinien być komunikowany jako trwała blokada produkcji. Rozbudowana wizualizacja przepływów i zasięgów może powstać po podstawowym UI M3-11.

## 14. Kontrakt implementacyjny i testy

`CharacterSystem` udostępnia STR i aktualny przydział. `LogisticsSystem` ustala potrzeby oraz dopuszczalne zadania. `JobScheduler` filtruje kandydatów, wybiera zadanie i obsługuje aktywność. `InventorySystem` jest jedynym właścicielem mutacji towarów, pojemności i rezerwacji. `BuildingSystem` i `ProductionSystem` nie pobierają materiałów zdalnie. `EconomyReadModel` wylicza agregaty, nie przechowuje alternatywnego stanu zasobów.

[P] Rozszerzenia danych w istniejącym modelu: `strength` lub `attributes.str`, identyfikator ekwipunku ładunkowego, rodzaj stanowiska przydziału, miejsce obsługiwane przez zadanie oraz rezerwacja potrzeby. Nie utrzymywać dwóch niezależnych pól STR ani nie przechowywać obliczonego X jako niezależnie edytowalnej statystyki. Aktualizacje przydziałów muszą zachować spójność indeksów postaci i budynków.

| Test | Etap | Oczekiwany wynik |
|---|---|---|
| ECO-T01 | M3-04 | Dla STR 1,3,4,7,8,10,11,12,15,16,19,20 wyniki to odpowiednio 0,0,1,1,2,2,2,3,3,4,4,5. |
| ECO-T02 | M3-04 | STR 10, potrzeba 5, zapas 10: kursy 2 + 2 + 1, bez nadwyżki; STR 20 przewozi 5 jednorazowo. |
| ECO-T03 | M3-04 | STR 20 i potrzeba 2 lub dostępne tylko 2: pobranie nie przekracza 2. Pełny cel blokuje nową dostawę. |
| ECO-T04 | M3-04 | Tragarz magazynu A odbiera towar do A; nie jest wysłany do zaopatrzenia obcej kuźni jako wolny przewoźnik. |
| ECO-T05 | M3-04 | Tragarz warsztatu A dostarcza materiały do A, nie do warsztatu B mimo wyższego priorytetu B. |
| ECO-T06 | M3-05 | Budowniczy sam przynosi materiały z magazynu do swojej budowy przed pracą, jeśli jest wykonalna niezaspokojona potrzeba. |
| ECO-T07 | M3-05 | Dwóch budowniczych i tragarz nie rezerwują łącznie więcej materiałów niż potrzeba na jednej budowie. |
| ECO-T08 | M3-06–08 | Warsztat bez tragarza realizuje produkcję dzięki fizycznym dostawom rzemieślnika; brak postępu pracy podczas kursu. |
| ECO-T09 | M3-06–08 | Warsztat z przypisanym tragarzem otrzymuje materiały przez niego; rzemieślnik w normalnej sytuacji skupia się na produkcji. |
| ECO-T10 | M3-06 | Pełny bufor wyjściowy blokuje cykl; odbiór produktu umożliwia kolejną produkcję. |
| ECO-T11 | M3-12 | Dwie konkurencyjne dostawy, anulowanie, brak trasy i zniszczenie celu: brak duplikacji, brak utraty ładunku. |
| ECO-T12 | M4-08 | Mobilizacja przewoźnika zachowuje towar i zwalnia stanowisko; śmierć pozostawia odzyskiwalny ładunek dokładnie raz. |
| ECO-T13 | M5 | Zapis w każdej fazie dostawy i odczyt zachowują STR, limit, przydział, ładunek oraz rezerwacje. |
| ECO-T14 | M6 | Profile 50/200 mieszkańców bez pełnego skanowania świata przez każdego pracownika i bez nieskończonych pustych zadań. |

Są to testy uzupełniające istniejące A05–A07, A09–A14 i ROADMAP; nie zastępują bramek. Nie oznaczają wykonania ani zaliczenia testów w Godot.

## 15. Otwarte decyzje logistyczne

| ID | Propozycja | Status / uwaga |
|---|---|---|
| LOG01 | Bezpośrednie dostawy warsztat → warsztat | [P] Bazowy przepływ przez magazyn jest wystarczający w MVP. |
| LOG02 | Regulowany przez gracza zasięg magazynów | [P] Zbieranie z okolicy jest zatwierdzone; konkretny zasięg nie. |
| LOG03 | Filtry towarów magazynu | [P] Zgodne z istniejącym kierunkiem GDD. |
| LOG04 | Udźwig `floor(STR / 4)` | [Z] Zastępuje wcześniejszą propozycję wagi i objętości dla transportu surowców. |
| LOG05 | Drogi zwiększają prędkość | [P] Parametry i sposób budowy dróg otwarte. |
| LOG06 | Dostawy częściowe | [P] Przyjęte jako robocza konsekwencja istniejących zadań i limitu X; ostatnia partia nie może przekraczać potrzeby. |
| LOG07 | Pięć poziomów priorytetu | [P] GDD obecnie proponuje cztery; bez zmiany do akceptacji. |
| LOG08 | Minimalny i maksymalny zapas warsztatu | [P] Podstawowa potrzeba receptury działa niezależnie. |
| LOG09 | Wozy, zwierzęta juczne i karawany | [DOC/P] Szczegóły osobnego modelu transportu do ustalenia. |
| LOG10 | Przeciążenie spowalnia i męczy | [P] Koliduje z LOG17; nie wdrażać obu jednocześnie. |
| LOG11 | Pełny skład produktów zatrzymuje produkcję | Istniejący kontrakt TDD, bez nowej mechaniki. |
| LOG12 | Zastępowanie czasowo nieobecnego tragarza | [P] Nie mylić z zatwierdzonym brakiem przydziału. |
| LOG13 | Minimalny udźwig 1 | [OPEN] Aktualny wzór daje 0 dla STR 1–3. |
| LOG14 | Jednakowy koszt pojemności jednostek surowców | [P] Jednostkowy koszt w scenariuszu testowym; nie rozstrzyga masy ekwipunku RPG. |
| LOG15 | Worki, kosze, nosidła i wozy zwiększają udźwig | [P] Brak zatwierdzonych modyfikatorów. |
| LOG16 | Mieszany ładunek wielu typów surowca | [P] W MVP jeden typ na zadanie zgodnie z TDD. |
| LOG17 | Zakaz przeciążenia | [P] Nowe pobrania nie mogą przekraczać zatwierdzonego limitu; specjalne przypadki zmiany STR do ustalenia. |
| LOG18 | Praca fizyczna rozwija STR | [P] Tempo i zasady niezatwierdzone. |
| LOG19 | Prędkość zależy od AGI, niezależnie od ładunku | [P] Wpływ obciążenia i wyposażenia otwarty. |

Pozostałe decyzje: wielkość buforów, konkretne ilości materiałów budowlanych, waga przedmiotów użytkowych, ceny, wynagrodzenia, podatki i liczba zawodów. Testować przepływ zanim powstaną rozbudowane drzewa receptur i prywatne rynki.

## 16. Synchronizacja dokumentacji i kolejność prac

| Dokument / zadanie | Wymagana synchronizacja |
|---|---|
| GDD §6.1, §8.3 | Wprowadzić jawny wzór udźwigu i lokalny przydział transportu. |
| TDD §5.1–2, §8, §10.1, §11.1–3 | Uwzględnić STR przed pełnym RPG, filtrowanie zadań po miejscu pracy, budowniczych i rzemieślników jako przewoźników; rozróżnić liczbowy limit surowców od pojemności magazynów. |
| CHARACTER_DESIGN v0.2 | Zaktualizowano atrybuty, autonomię, ekwipunek, testy i powiązania. |
| ROADMAP M3-03–04 | STR i przydział miejsca pracy potrzebne najpóźniej w M3-04; nie czekać na pełne atrybuty M4-01. |
| ROADMAP M3-05–08 | Włączyć test samodzielnego zaopatrywania budowniczych i rzemieślników. |
| AGENTS | Wskazać ECONOMY_DESIGN i CHARACTER_DESIGN jako specyfikacje domenowe. |

W tej dostawie nie edytowano GDD, TDD, ROADMAP ani AGENTS. Codex powinien przeczytać niniejsze rozbieżności przed implementacją logistyki i uzgodnić konieczną aktualizację kontraktów według AGENTS. Nie jest potrzebny pełny refaktor ani rozbudowa wszystkich systemów RPG przed M3. Zachować aktualny zakres MVP, statusy zadań i kolejność kamieni milowych.

## 17. Historia dokumentu

| Wersja | Data | Zmiana |
|---|---|---|
| 0.1 | 2026-12-13 | Pierwsza specyfikacja ekonomii: zatwierdzone lokalne przydziały logistyczne, reguła STR/4, fizyczne ekwipunki, rezerwacje, istniejące receptury, testy i otwarte decyzje. |
