# Marchia — interfejs zarządzania miastem

**Moduł:** City Management UI  
**Status:** ustalenia projektowe; propozycje i otwarte decyzje oznaczono osobno.  
**Powiązane dokumenty:** `UNIT_MANAGEMENT_DESIGN.md`, `BUILDING_MANAGEMENT_DESIGN.md`, `BUILDING_DESIGN.md`, `CHARACTER_DESIGN.md`, `ECONOMY_DESIGN.md`.

## 1. Założenia i układ HUD

Po lewej stronie ekranu znajduje się pionowy panel ikon-przycisków, umożliwiający dostęp do zbiorczych informacji i funkcji zarządzania miastem:

1. Spis ludności.
2. Menu budowy.
3. Spis towarów.

Panel jest odrębny od dolnego HUD, który odpowiada za zarządzanie zaznaczonymi jednostkami i budynkami. Kliknięcie ikony otwiera odpowiadające jej menu. Dokładne rozmiary, położenie otwieranych okien i zachowanie innych okien pozostają do ustalenia.

```text
┌─────────────────────────────────────────────────────────────────────┐
│ [L] │                                                               │
│ [B] │                         ŚWIAT GRY                             │
│ [T] │                                                               │
│     │                                                               │
├─────┴──────────────┬──────────────────┬─────────────────────────────┤
│ Lewa część HUD     │ Zaznaczenie      │ Ekwipunek / │ Szczegóły       │
│                    │                  │ Magazyn     │                │
└────────────────────┴──────────────────┴─────────────┴───────────────┘
L — Spis ludności; B — Menu budowy; T — Spis towarów.
```

Schemat poglądowy, nie specyfikacja wymiarów.

## 2. Spis ludności

### 2.1. Funkcjonalność zatwierdzona

Spis przedstawia wszystkich mieszkańców miasta. Gracz może filtrować listę według:

- zawodu (aktualnej profesji);
- wieku;
- umiejętności;
- statusu zamieszkania.

### 2.2. Proponowana prezentacja danych

| Kolumna | Zawartość |
|---|---|
| Mieszkaniec | Imię i identyfikacja postaci |
| Wiek | Wiek postaci |
| Profesja | Aktualna profesja lub brak profesji |
| Umiejętności | Umiejętność i jej poziom, zależnie od wybranego filtra |
| Zamieszkanie | Przypisany budynek mieszkalny lub brak miejsca zamieszkania |

Proponuje się filtrowanie wieku i poziomu umiejętności według zakresu, możliwość łączenia filtrów, sortowanie kolumn oraz przejście do jednostki po kliknięciu jej rekordu. Umiejętności nie są utożsamiane z aktualną profesją.

## 3. Menu budowy

### 3.1. Funkcjonalność zatwierdzona

Menu przedstawia listę wszystkich budynków wraz z kosztami ich budowy. Gracz może filtrować budynki według przeznaczenia.

Koszty i dostępność budynków powinny korzystać z istniejących definicji systemu budownictwa; interfejs nie ustanawia odrębnych receptur ani kosztów.

### 3.2. Proponowana prezentacja danych

Każda pozycja zawiera ikonę, nazwę, przeznaczenie i wykaz wymaganych materiałów wraz z ich ilością.

Przykładowe kategorie (do zatwierdzenia): mieszkalne, produkcyjne, wydobywcze, magazynowe i logistyczne, wojskowe, usługowe, infrastruktura, dekoracje.

Proponuje się wyróżnianie brakujących materiałów oraz wyświetlanie przyczyny niedostępności budynku, jeśli ograniczenia takie wynikają z systemu budownictwa.

## 4. Spis towarów

Zbiorczy panel gospodarki miasta posiada trzy zakładki ułożone horyzontalnie, nad wspólnym obszarem zawartości:

```text
┌───────────────────────────────────────────────────────────┐
│ SPIS TOWARÓW                                              │
├───────────────────┬───────────────────┬───────────────────┤
│ Towary            │ Magazyny          │ Produkcja         │
├───────────────────┴───────────────────┴───────────────────┤
│ Zawartość aktywnej zakładki                               │
└───────────────────────────────────────────────────────────┘
```

### 4.1. Towary

**Ustalenie:** zbiorcza lista wszystkich towarów w mieście, z możliwością filtrowania i sortowania.

Proponowane kryteria: nazwa, kategoria i ilość. Ilość towaru jest agregowana dla miasta, a nie prezentowana jako osobne rekordy dla każdego magazynu.

Przykład (dane fikcyjne):

| Towar | Kategoria | Łączna ilość |
|---|---|---:|
| Drewno | Surowiec | 240 |
| Kamień | Surowiec | 120 |
| Żelazo | Materiał | 12 |
| Chleb | Żywność | 32 |

Zakres agregacji (m.in. towary w transporcie, plecakach, magazynach produkcyjnych i rezerwacjach) pozostaje do ustalenia. Ten sam towar nie powinien być liczony dwukrotnie.

### 4.2. Magazyny

**Ustalenie:** wykaz towarów z podziałem na magazyny wraz z procentem zapełnienia każdego magazynu.

Proponowana prezentacja:

```text
Magazyn nr 1                              84%
  Drewno                                  120
  Kamień                                   48

Spichlerz nr 1                            60%
  Zboże                                   180
```

Dane przykładowe. Procent zapełnienia powinien wynikać z reguł pojemności danego magazynu, a nie z niezależnej kalkulacji interfejsu. Jeżeli pojemność jest wyrażana w jednej jednostce, procent wynosi `wykorzystana pojemność / całkowita pojemność × 100%`.

Do ustalenia: czy widok obejmuje również magazyny wewnętrzne warsztatów, magazyny mieszkalne i magazyny mobilne oraz jak prezentować obiekty o zerowej lub nieokreślonej pojemności.

### 4.3. Produkcja

**Ustalenie:** lista wszystkich budynków produkcyjnych znajdujących się w mieście. Dla każdego budynku wyświetlane są ilości towarów w jego magazynach oraz informacje o stanie produkcji, w szczególności przyczyny problemów.

Wymagane komunikaty:

| Komunikat | Znaczenie |
|---|---|
| Brak miejsca w magazynie | Brak przestrzeni potrzebnej do kontynuowania produkcji lub składowania produktu. |
| Brak pracownika | Brak pracownika wymaganego do wykonywania produkcji. |
| Brak surowców | Brak materiałów niezbędnych do realizacji produkcji. |

Proponowane dodatkowe statusy: Produkcja aktywna, Produkcja wstrzymana, Brak zamówień, Brak narzędzi. Ich dostępność zależy od zasad systemu produkcji.

Przykład (dane fikcyjne):

| Budynek | Towary w magazynie | Informacje o produkcji |
|---|---|---|
| Kuźnia nr 1 | Żelazo: 0; węgiel: 12 | Brak surowców |
| Tartak nr 1 | Drewno: 20; deski: 80 | Brak miejsca w magazynie |
| Piekarnia nr 1 | Mąka: 15; chleb: 8 | Brak pracownika |
| Młyn nr 1 | Zboże: 20; mąka: 12 | Produkcja aktywna |

Proponuje się możliwość jednoczesnego wyświetlania kilku przyczyn wstrzymania produkcji, filtrowanie budynków z problemami oraz przejście do panelu konkretnego budynku. Statusy powinny pochodzić z rzeczywistego stanu systemu produkcyjnego.

## 5. Integracja z istniejącymi systemami

| System | Powiązanie |
|---|---|
| Zarządzanie jednostkami | Dane mieszkańców, profesje, umiejętności, status zamieszkania. |
| Zarządzanie budynkami | Dane magazynów, pracowników i produkcji konkretnego budynku. |
| Budownictwo | Definicje budynków, kategorie oraz koszty budowy. |
| Gospodarka i logistyka | Ilości towarów, pojemność magazynów, przepływ zasobów. |
| Produkcja | Stan realizacji receptur i przyczyny zatrzymania pracy. |

## 6. Dodatkowe propozycje — niezatwierdzone

- Kliknięcie rekordu mieszkańca lub budynku zaznacza właściwy obiekt i otwiera odpowiedni panel dolnego HUD.
- Ikony bocznego panelu mogą posiadać liczniki problemów, np. bezdomnych mieszkańców lub budynków z zatrzymaną produkcją.
- Otwarte listy aktualizują się wraz ze zmianami stanu gry; szczegóły częstotliwości aktualizacji pozostają decyzją implementacyjną.
- Filtry i sortowanie mogą być zapamiętywane między otwarciami danego menu.

## 7. Otwarte decyzje

- Forma i rozmiar okien oraz możliwość równoczesnego otwarcia kilku menu.
- Dokładna lista kategorii budynków i kryteriów sortowania.
- Zakres towarów zaliczanych do zbiorczego stanu miasta, w tym towarów w transporcie i zarezerwowanych.
- Zakres typów magazynów prezentowanych w zakładce Magazyny.
- Szczegółowa lista statusów produkcji, ich priorytety i warunki aktywacji.
- Zachowanie menu po wybraniu obiektu lub rozpoczęciu budowy.

## 8. Minimalny zakres wdrożenia (propozycja)

- Pionowy panel z trzema działającymi przyciskami.
- Spis mieszkańców z czterema wymaganymi kryteriami filtrowania.
- Menu budowy z kosztami i filtrem przeznaczenia budynków.
- Spis towarów z trzema horyzontalnymi zakładkami, agregacją towarów, wykazem magazynów i procentem zapełnienia.
- Lista budynków produkcyjnych z zawartością magazynów i trzema wymaganymi komunikatami o problemach produkcji.

Dokument opisuje interfejs i jego powiązania z istniejącą logiką gry. Nie zmienia zasad profesji, budownictwa, magazynowania ani produkcji.


## 9. Implementacja robocza — 2026-12-15

Zakres przygotowany względem `9e1f93888d61d869cc6c25814057f3dbc38f6b39`; **bez potwierdzenia wykonania w Godot**.

- Panel `CityManagement` w scenie F5 (`sandbox.tscn`), trzy przyciski z ikonami, jedno okno naraz; zamknięcie przez przycisk lub Esc. Otwarcie panelu kończy niezłożony podgląd planu. Menu budowy korzysta z istniejącego mechanizmu planowania; sceny debug pozostają bez zmian funkcjonalnych.
- Lista mieszkańców: identyfikatory zamiast imion, rzeczywiste profesje i zamieszkanie. Filtry wieku i umiejętności są jawnie nieaktywne: `CharacterState` nie ma jeszcze tych danych. Nie dodano nowych mechanik postaci.
- Katalog: klasyfikacja istniejących definicji (robocza), koszty bezpośrednio z `construction_cost`. Nie zmieniono kosztów ani receptur.
- Towary: zapasy fizyczne gracza w magazynie startowym, magazynach budynków, buforach budowy i modernizacji, odzysku budowlanym, plecakach oraz założonym wyposażeniu. Rezerwacje nie zwiększają ani nie zmniejszają fizycznej ilości; ładunek jest już w plecaku. Punkty odzysku bez przypisanego właściciela nie są doliczane. Widok obejmuje aktualną jedną osadę gracza, nie przyszłe osady lub regiony. Kategoria to aktualna kategoria `ItemDef`.
- Magazyny: magazyn startowy, magazyny i spichlerze (także dotychczasowe zapasy podczas modernizacji); fizyczne zapełnienie `used_capacity / capacity`, miejsce zarezerwowane osobno. Wewnętrzne bufory warsztatów pokazuje zakładka Produkcja.
- Produkcja: wszystkie istniejące budynki, których typ jest obsługiwany przez receptury; budowa i modernizacja mają osobne statusy. Brak pracownika sprawdzany oddzielnie od pierwszej przyczyny zwróconej przez `ProductionSystem.readiness()`. Aktywna lub wstrzymana produkcja nie jest błędnie diagnozowana na podstawie jej własnych rezerwacji.
- Odświeżanie tylko otwartego okna co 0,25 s czasu prezentacji; nie przesuwa czasu symulacji i nie zmienia stanu domeny. Wybranie rekordu mieszkańca przez dwuklik przechodzi do dolnego HUD. Pozostałe propozycje (liczniki alarmów, wszystkie jednoczesne przyczyny przestoju, przejście do budynku) nie są zatwierdzonymi wymaganiami i nie zostały wdrożone.

Do walidacji: import Godot 4.8, pełny istniejący runner z dodanymi testami `CityTests.views` i `CityTests.projections`, ręczny test układu i interakcji. Nie zmieniono statusów M3-11 ani M3-12.
