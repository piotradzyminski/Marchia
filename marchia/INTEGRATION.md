# Marchia — integracja ustaleń z dokumentacją i Codexem

**Data:** 2026-12-13 | **Status:** zintegrowane specyfikacje domenowe; dokumenty bazowe repozytorium do synchronizacji

## 1. Zawartość i instrukcja użycia

Paczka obejmuje ustalenia po ostatniej znanej aktualizacji dokumentacji gospodarki i postaci, do zamówień specjalnych włącznie. Po otrzymaniu oryginałów ECONOMY_DESIGN v0.1 i CHARACTER_DESIGN v0.2 scalono je z aneksami, zachowując istniejące sekcje, decyzje i identyfikatory. Aneksy nie są już potrzebne. Trzy specyfikacje towarzyszące mają zaktualizowane odwołania. Nie zmieniono repozytorium ani kodu Godot; GDD, TDD, ROADMAP, AGENTS i ART_DIRECTION nie zostały udostępnione.

| Plik | Sposób użycia |
|---|---|
| `ECONOMY_DESIGN.md` | Zastępuje v0.1: scalona v0.2, zachowane LOG i ECO-T, dodane ECO-A. |
| `CHARACTER_DESIGN.md` | Zastępuje v0.2: scalona v0.3, zachowane CH01–18 i CHR-T, dodane CHR-A. |
| `PRODUCTION_DESIGN.md` | Nowy dokument: zasoby, receptury, profesje i kwalifikacje. |
| `BUILDING_DESIGN.md` | Nowy dokument: modernizacje, dobudówki, handel, karczmy, estetyka. |
| `RPG_DESIGN.md` | Nowy dokument częściowy: wyposażenie i zamówienia specjalne. |
| `INTEGRATION.md` | Ten plik: kolejność integracji i lista zmian do dokumentów bazowych. |

[Z] — zatwierdzone wymaganie; [P] — propozycja wymagająca dopracowania; [OPEN] — otwarte pytanie. Przykładowe liczby nie są wymaganiami, poza wyraźnie zatwierdzonymi progami (m.in. 50 dla nauczyciela, 75 dla zamówień specjalnych, STR/4 z zaokrągleniem w dół, maksymalny tier diety 6). Przykładowe 15% premii pracy zespołowej jest robocze.

## 2. Rejestr nowych decyzji [Z]

| ID | Ustalenie | Identyfikator decyzji w specyfikacji |
|---|---|---|
| D01 | Środek transportu przypisany tragarzowi jako mobilny magazyn. | ECO-A01 |
| D02 | Cztery polityki magazynowe per towar. | ECO-A02 |
| D03 | Drewno (`wood`) → tartak → deski (`plank`). Węgiel kamienny i drzewny jako paliwa. | PRD-01 |
| D04 | Ciosany kamień, cegły, dachówki i materiały premium, np. marmur. | PRD-02 |
| D05 | Modernizacja bez wyburzenia; docelowe dobudówki i budynki wielofunkcyjne. | BLD-01–04 |
| D06 | Estetyka i większe wymagania domów wyższych tierów. | BLD-08–09 |
| D07 | Sześć kategorii diety; woda i zboża obowiązkowe; luksusowe +1 tier. | ECO-A07 |
| D08 | Gracz może wyłączyć dystrybucję towaru do konsumpcji. | ECO-A03 |
| D09 | Targowisko jest placem; dystrybucja przez zbudowane stragany. | BLD-05 |
| D10 | Warsztat może mieć punkt sprzedaży własnych produktów. | BLD-06 |
| D11 | Preferowany posiłek w domu; karczma alternatywą z korzyściami społecznymi. | CHR-A07 |
| D12 | Dom zaopatrują kobiety i dzieci, przydzielony tragarz lub domokrążca. | ECO-A05 |
| D13 | Biegłość wpływa na szybkość i jakość pracy; mistrz budowy odzyskuje materiały. | CHR-A01, PRD-06 |
| D14 | Rozwój umiejętności zwalnia wraz z poziomem; nauczyciel od 50 może mieć ucznia. | CHR-A02–03 |
| D15 | Wybrane czynności umożliwiają wspólną pracę, zwiększając tempo. | CHR-A04 |
| D16 | Minimalne kwalifikacje zawodowe dla zaawansowanych receptur. | CHR-A05, PRD-04 |
| D17 | Kowal i płatnerz jako odrębne profesje i umiejętności. | PRD-03 |
| D18 | Zamówienia specjalne od 75 dla wybranych profesji; wybór przedmiotu, dodatkowe składniki, losowane premie i większa wartość. | RPG-01–04 |

Wcześniejsze zasady transportu budowniczych i tragarzy oraz udźwigu zostały powtórzone, ponieważ są zależnościami nowych mechanik. Nie są nowymi decyzjami.

## 3. Zmiany w istniejących plikach — do wykonania po uzyskaniu repozytorium

| Dokument | Zmiana |
|---|---|
| `GDD.md` | Rozróżnić drewno i deski z tartaku. Opisać zależność kwalifikacji, gospodarki i RPG; docelowe kanały konsumpcji, modernizacje, specjalizacje i zamówienia specjalne. Nie zmieniać proporcji RPG/City Builder ani zakresu świata bez polecenia. |
| `TDD.md` | Ujednolicić definicje towarów; dopuścić fizyczne ekwipunki mobilne, polityki, zadania z wieloma uczestnikami, wymagania receptur, zapis umiejętności, relacji mistrz–uczeń i instancji specjalnego wyposażenia. Zachować centralny stan symulacji i dotychczasowe wymagania wydajności. |
| `ROADMAP.md` | Przejrzeć zadania M3-06–09 w kontekście receptur; M3-07 uwzględnić produkcję desek w tartaku. Przejrzeć zależność M3-04 i M3-05 od STR oraz M3-06 od modelu umiejętności (pierwotnie M4-01). Dodać nowe mechaniki do backlogu, nie oznaczać ich jako wykonanych. |
| `ART_DIRECTION.md` | Uwzględnić zróżnicowanie materiałów i standardów budynków, place targowe, stragany, warsztatowe okienka/sklepy oraz późniejsze dobudówki; nie zmieniać uzgodnionego stylu wizualnego. |
| `AGENTS.md` | Po scaleniu dopisać nowe specyfikacje do źródeł prawdy, zachowując dotychczasowe zasady pracy Codexa. Nie traktować propozycji balansu jako zatwierdzonych wymagań. |

Powyższe polecenia bazują na znanym streszczeniu wcześniejszych plików; konkretne numery zadań i wersje potwierdzić na podstawie rzeczywistego repozytorium. Zachować deski i tartak. Przy zmianie nazwy `log` na `wood` zachować ilości i rezerwacje surowca.

## 4. Rekomendowany porządek wdrożenia [P]

| Etap | Minimalne zadanie | Zależności |
|---|---|---|
| A | Synchronizacja dokumentów bazowych, katalog `wood` i `plank`, podstawowe paliwa | Specyfikacje domenowe scalone |
| B | Biegłość zawodowa, progi receptur i prosty EXP | Model mieszkańca i czasu pracy |
| C | Fizyczna logistyka, budowa, wspólny postęp i bilans materiałów | Ekwipunki, rezerwacje, STR, harmonogram |
| D | Podstawowe łańcuchy produkcyjne i kwalifikacje specjalistów | B–C |
| E | Mistrz–uczeń, oszczędność materiałowa, mobilne magazyny | Stabilne zadania i produkcja |
| F | Domowe zapasy, polityka konsumpcji, stragany, karczmy, zaopatrzenie | Gospodarka i potrzeby mieszkańców |
| G | Tiery diety, estetyka, modernizacje, dobudówki i budynki wielofunkcyjne | Działające budynki i dystrybucja |
| H | Zamówienia specjalne i wyjątkowe egzemplarze wyposażenia | Kwalifikacje, ekwipunek RPG, zapis, produkcja |

A–D są kandydatami na integrację z istniejącym MVP; E–H to rozszerzenia docelowe, nie nowy obowiązkowy zakres MVP. Można implementować H przed F–G, jeśli rdzeń RPG już działa. Nie zmieniać harmonogramu bez oceny aktualnego stanu repozytorium.

## 5. Otwarte decyzje do zatwierdzenia przed balansem

- Katalog docelowych towarów, ilości receptur i dopuszczalne paliwa.
- Pojemności pojazdów, minimalny udźwig i obsługa chwilowej nieobecności tragarza.
- Polityka konsumpcji wobec istniejących zapasów i dostaw w drodze; handel prywatny, ceny i własność.
- Progi głodu, wybór karczmy, wartości sytości i socjalizacji; okno pomiaru tieru diety.
- Liczba tierów domów i wymagania estetyczne; klasy straganów i zasady ich obsady.
- Krzywa EXP, premie ucznia (EXP vs bieżąca wydajność), limity uczniów i uczestników zespołu.
- Wpływ biegłości na materiały i jakość; algorytm odzysku przy wspólnej budowie.
- Progi receptur, zakres płatnerstwa i ewentualna synergia umiejętności.
- Pula i limity efektów wyposażenia, szanse RNG, liczba składników, koszt i czas zamówień.

Rozstrzygnięcia redakcyjne zastosowane w paczce: ryby są osobną kategorią owoców morza, a luksusowe podnoszą poprawną dietę o jeden tier, zgodnie z końcową klasyfikacją. Proponowane cztery standardy materiałowe budynków nie przesądzają liczby tierów domu. Premia ucznia została roboczo zinterpretowana jako EXP; nie zatwierdzono dodatkowego mnożnika bieżącej pracy.

## 6. Polecenie dla Codexa (do użycia w repozytorium)

```text
Przeczytaj AGENTS.md i istniejące dokumenty projektowe. Następnie przeczytaj
INTEGRATION.md i pozostałe pięć plików z paczki. Na tym etapie wykonaj
wyłącznie aktualizację dokumentacji, nie implementuj mechanik w Godot.

Włącz scalone ECONOMY_DESIGN.md v0.2 i CHARACTER_DESIGN.md v0.3.
Sprawdź, czy repo nie zawiera nowszych lokalnych zmian; nie nadpisuj ich
bez uzgodnienia. Nie scalaj ponownie starych aneksów. Włącz PRODUCTION_DESIGN.md, BUILDING_DESIGN.md
oraz RPG_DESIGN.md, sprawdzając, czy w repo nie istnieją już takie pliki.
Uaktualnij GDD.md, TDD.md, ROADMAP.md, ART_DIRECTION.md i AGENTS.md zgodnie
z listą zmian, ale nie rozszerzaj automatycznie MVP. Zachowaj istniejące
identyfikatory, dopisz mapowanie nowych decyzji i zaktualizuj odwołania.

[Z] traktuj jako wymagania. [P] jako propozycje, [OPEN] jako otwarte decyzje.
Nie zamieniaj roboczych liczb w finalny balans. Zidentyfikuj konflikty
z wcześniejszą dokumentacją i rozstrzygnij jedynie te, dla których istnieje
jednoznaczne nowsze ustalenie. Pozostałe wypisz w raporcie.

Sprawdź spójność odwołań, statusów, katalogu drewna i progów 50/75.
Nie zmieniaj kodu, scen, konfiguracji Godot ani historii Git. Na końcu
przedstaw listę zmienionych plików, decyzje i otwarte konflikty.
```

## 7. Status kontroli

Dokumenty zawierają kryteria akceptacyjne do późniejszego wdrożenia. Nie wykonano testów silnika, nie sprawdzono repozytorium. Scalono dwa otrzymane pliki z poprzednimi aneksami; sprawdzono odwołania w sześciu plikach paczki, zachowanie identyfikatorów i odrębność drewna i desek. Wartości receptur drewna pozostają robocze; dawne ilości zachowano bez przelicznika do czasu balansu. Paczka nie jest deklaracją gotowości implementacji.
