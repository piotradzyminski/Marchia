# Marchia — budynki, rozbudowa i urbanistyka

**Wersja:** 0.1 | **Data:** 2026-12-13

[Z] — zatwierdzone; [P] — propozycja; [OPEN] — otwarte; [MVP] — sugerowany prototyp; [DOC] — rozszerzenie docelowe.

## 1. BLD-01 — modernizacja [Z]

Budynek może podnosić swój standard bez burzenia i stawiania od nowa. Modernizacja jest odrębna od rozszerzania funkcji i pojemności. Powinna wymagać dostarczenia materiałów i wykonania pracy budowlanej.

[P] Modernizacja zachowuje identyfikator obiektu, przypisania mieszkańców i pracowników oraz zapasy, chyba że konkretna modernizacja wymaga relokacji. W czasie prac można częściowo ograniczyć funkcje budynku; sposób tymczasowego zakwaterowania i zamykania stanowisk jest otwarty. Nie teleportować ani nie usuwać towarów podczas zmiany modelu budynku.

## 2. BLD-02 — standard materiałowy [Z / P]

[Z] Drewno i deski z tartaku to odrębne materiały. Koszt planu wskazuje właściwy towar. Ciosany kamień, cegły, dachówki i materiały premium, np. marmur, pozwalają na bardziej zaawansowane budownictwo.

[P] Robocze cztery poziomy standardu fizycznego:

| Standard | Przykładowe materiały |
|---|---|
| I | Drewno, glina, słoma |
| II | Drewno, kamień |
| III | Ciosany kamień, cegły, dachówki |
| IV | Materiały premium, np. marmur |

To propozycja klasyfikacji, nie obowiązkowy liniowy rozwój każdego budynku. Liczba poziomów domów nie jest zatwierdzona i nie musi odpowiadać sześciu tierom diety.

## 3. BLD-03 — dobudówki [Z, DOC]

W dalszej przyszłości budynki mogą otrzymywać moduły zwiększające możliwości. Przykład użytkownika: dodatkowy magazyn i stanowisko pracy kamieniarza. Dobudówka nie musi podnosić standardu fizycznego całego budynku.

| Budynek | Moduły |
|---|---|
| Kamieniarz | Magazyn, dodatkowe stanowisko [Z] |
| Warsztat miejski | Sklep, stragan, okienko handlowe [Z] |
| Kuźnia | Dodatkowe stanowisko, składzik [P] |
| Karczma | Kuchnia, dodatkowa sala, pokoje gościnne [P] |
| Magazyn | Dodatkowa pojemność [P] |

[P] Moduł ma własny koszt, czas budowy, wymagania miejsca i zestaw funkcji. Stanowiska nie powinny powstawać przed ukończeniem modułu. Osobna pojemność lub wejście tylko wtedy, gdy moduł tego wymaga. Zasady dopuszczalnej geometrii, przebudowy, usuwania i kolizji otwarte.

## 4. BLD-04 — budynki wielofunkcyjne [Z, DOC]

Budynek może łączyć funkcję mieszkalną, produkcyjną, handlową i magazynową. Ustalony przykład: miejski jubiler posiada warsztat na parterze i mieszkanie na piętrze. Sklep przy warsztacie umożliwia sprzedaż bezpośrednią.

```text
Budynek jubilera
├── Parter: warsztat + punkt sprzedaży
├── Piętro: mieszkanie rodziny
└── Opcjonalnie: magazyn, stanowisko ucznia
```

[P] Model logiczny: budynek ma trwałą tożsamość i zestaw komponentów funkcjonalnych (`Residence`, `Workplace`, `Storage`, `RetailOutlet`, `Inn` — nazwy robocze). Nie wymaga to pełnej symulacji wnętrz lub widocznych pięter w pierwszym prototypie. Wspólna fasada nie oznacza wspólnego ekwipunku wszystkich funkcji; transfer między komponentami rozliczać jawnie. Dodatkowe stanowisko pozwala na pracę ucznia lub drugiego pracownika zależnie od receptury.

## 5. BLD-05 — targowisko [Z, DOC]

Targowisko jest placem przeznaczonym pod stragany. Nie jest pojedynczym budynkiem, który magicznie dystrybuuje towary. Aby handlować, gracz stawia rzeczywiste stragany na placu.

[P] Targowisko definiuje obszar zabudowy handlowej i dostęp komunikacyjny. Każdy stragan ma własną pojemność, stan zaopatrzenia, stanowisko sprzedawcy i opcjonalnego tragarza. Pusty plac, nieobsadzone lub puste stragany nie zapewniają dostaw. Sprzedaż wymaga dotarcia do straganu przez odbiorcę, tragarza lub domokrążcę.

| Typ straganu [P] | Przykładowa oferta |
|---|---|
| Spożywczy | Chleb, kasza, warzywa, nabiał |
| Mięsny i rybny | Mięso, ryby, owoce morza |
| Użytkowy | Ceramika, meble |
| Odzieżowy | Odzież, obuwie |
| Opałowy | Drewno, węgiel |
| Luksusowy | Miód, przyprawy, biżuteria |

Nie ustalono, czy specjalizacja jest sztywna, konfigurowalna czy zależna od poziomu straganu. Bruk, zadaszenia, studnie i dekoracje mogą rozwijać wygląd placu oraz jego estetykę [P].

## 6. BLD-06 — punkty sprzedaży warsztatowej [Z, DOC]

Warsztaty mogą otrzymać dobudówkę umożliwiającą sprzedaż własnych produktów bezpośrednio mieszkańcom. Przykład: garncarnia w mieście sprzedaje ceramikę przez własne okienko zamiast wysyłać ją na targ.

| Wariant [Z] | Obsługa [P] |
|---|---|
| Okienko handlowe | Rzemieślnik może przerywać pracę na czas obsługi |
| Stragan | Rzemieślnik lub dodatkowy sprzedawca |
| Sklep | Dedykowany sprzedawca, możliwy odrębny zapas |

[P] Wszystkie warianty respektują politykę dystrybucji osady; dostępność produktu w warsztacie nie omija zakazu konsumpcji. Bezpośrednia sprzedaż oszczędza kursy magazynowe, lecz wymaga dogodnej lokalizacji i dostępu klientów. Nie narzucać obowiązku budowania tych modułów we wszystkich warsztatach. Receptury w `PRODUCTION_DESIGN.md`, logistyka w `ECONOMY_DESIGN.md`.

## 7. BLD-07 — karczma [Z, DOC]

Działająca karczma stanowi alternatywne miejsce konsumpcji żywności wobec domu oraz miejsce socjalizacji i zwiększania zadowolenia. Karczmy są szczególnie użyteczne przy odległych miejscach pracy.

[P] Wymagania operacyjne: dostępna obsługa, zapasy, wolne miejsca dla gości i dostępna trasa. Stanowisko karczmarza i opcjonalny tragarz. Karczma pobiera żywność z realnych zapasów; nie tworzy jej samym istnieniem. Rozbudowa może zwiększać pojemność, jakość usług i liczbę stanowisk. Mechanika posiłków w `CHARACTER_DESIGN.md`.

## 8. BLD-08 — standard życia i awans domu [Z, DOC]

Domy o wyższym tierze mają większe wymagania, m.in. różnorodność diety, dobra użytkowe (np. ceramika) i estetykę otoczenia. Awans nie wynika wyłącznie z dostarczenia materiałów budowlanych.

[P] Rozdzielić fizyczny standard budynku od bieżącego zaspokojenia potrzeb mieszkańców. Brak przypraw nie zmienia murowanego domu w drewnianą chatę. Długotrwałe niespełnianie potrzeb może obniżyć zadowolenie, skłonić do przeprowadzki lub uniemożliwić awans; szczegółowe konsekwencje otwarte.

[P] Przykładowe warunki awansu: materiały, kwalifikacje budowniczego, wymagany tier diety, dobra użytkowe, estetyka i utrzymanie wymagań przez określony okres. Dom ma własne zapasy, a ich dostępność wynika z fizycznych dostaw. Nie wymagać wszystkich sześciu grup żywności dla każdego domu. Progi i liczba poziomów pozostają otwarte.

## 9. BLD-09 — estetyka lokalna [Z: zasada; P: szczegóły]

Atrakcyjność otoczenia wpływa na możliwości rozwoju i standard zamieszkania. System inspirowany mechaniką estetyki w Cesarzu.

| Wpływ pozytywny [P] | Wpływ negatywny [P] |
|---|---|
| Ogrody, ozdobne drzewa | Kopalnie, huty |
| Brukowane ulice | Garbarnie |
| Fontanny, posągi | Uciążliwy przemysł |
| Reprezentacyjna zabudowa | Ruiny, zaniedbanie |

[P] Każdy obiekt może mieć lokalny wpływ estetyczny z zasięgiem i funkcją spadku. Agregacja powinna wspierać podział miasta na dzielnice, bez konieczności ręcznego liczenia każdego pola. Zaktualizować wpływ po budowie, rozbiórce lub modernizacji obiektu. Nie obliczać całej mapy co klatkę. Promienie, wartości, efekt dróg, limity nakładania i czas stabilizacji są otwarte.

## 10. BLD-10 — wspólna budowa [Z]

Kilku budowniczych może pracować na tym samym placu. Umiejętności wpływają na tempo i jakość pracy; najlepsi mogą odzyskiwać materiały. Proponowany model +15% za pomocnika oraz rozliczenie oszczędności opisano w `CHARACTER_DESIGN.md` i dokumencie produkcji. Plac budowy to jeden stan postępu i jeden bilans materiałowy, a nie osobne budowy każdego pracownika.

## 11. Etapy i kryteria akceptacyjne

[MVP, P] Plac budowy, fizyczne materiały, podstawowy dom, magazyn, warsztat i pojedyncza funkcja na budynek. Przetestować zachowanie tożsamości budynku i możliwość pracy wielu osób. Modernizacje, dobudówki, pełne potrzeby, estetyka, handel i karczmy rozwijać po rdzeniu symulacji. Zaprojektować dane w sposób umożliwiający rozszerzenia, nie implementować od razu wszystkich modułów.

| ID | Scenariusz | Wynik |
|---|---|---|
| BLD-T01 | Modernizacja domu | Brak konieczności wyburzenia; zachowana tożsamość. |
| BLD-T02 | Dobudowa stanowiska kamieniarza | Dodatkowe stanowisko dostępne po ukończeniu prac. |
| BLD-T03 | Dom z warsztatem | Obie funkcje działają w obrębie jednego budynku. |
| BLD-T04 | Plac bez straganów | Nie ma dystrybucji detalicznej. |
| BLD-T05 | Garncarnia ze sklepem | Sprzedaż bez pośredniego magazynu centralnego. |
| BLD-T06 | Karczma bez żywności | Brak możliwości posiłku. |
| BLD-T07 | Dom o wyższych wymaganiach | Sam materiał budowlany nie zastępuje zaopatrzenia i estetyki. |
| BLD-T08 | Wspólna budowa | Jeden postęp i brak duplikacji materiałów. |

Scenariusze projektowe; nie wykonano testów silnika.
