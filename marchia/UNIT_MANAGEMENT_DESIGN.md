# Marchia — zarządzanie jednostkami

**Status:** specyfikacja funkcjonalna w trakcie projektowania  
**Powiązane systemy:** postacie, profesje, umiejętności, potrzeby, ekwipunek, transport.

## 1. Założenia

Interfejs zarządzania jednostkami łączy panel zaznaczenia grupy znany z Warcraft III z zakładkami szczegółów postaci wzorowanymi na The Sims.

Po zaznaczeniu jednostki lub grupy jednostek dolny panel interfejsu udostępnia trzy główne obszary:

1. Panel zaznaczonych jednostek — środkowa część ekranu.
2. Panel ekwipunku — po prawej stronie panelu zaznaczenia.
3. Panel szczegółów postaci — skrajna prawa część ekranu.

Przeznaczenie lewej części dolnego panelu nie zostało jeszcze ustalone.

## 2. Układ interfejsu (HUD)

Wszystkie zakładki w obrębie danego panelu są ułożone horyzontalnie, obok siebie. Każdy panel ma własny obszar zawartości.

```text
┌──────────────────┬──────────────────────────┬─────────────────────────────────┐
│ ZAZNACZONE       │ Ekwipunek | Plecak       │ HP  [pasek]  85/100              │
│ JEDNOSTKI        ├──────────────────────────┼─────────────────────────────────┤
│                  │         [Głowa]          │ Potrzeby | Profesja | Umiej. | Inf.│
│ [01] [02] [03]   │ [L. ręka][Tułów][P. ręka]├─────────────────────────────────┤
│ [04] [05] [06]   │         [Nogi]           │ Zawartość aktywnej zakładki     │
└──────────────────┴──────────────────────────┴─────────────────────────────────┘
```

Schemat jest poglądowy. Nie określa docelowych proporcji paneli, liczby widocznych portretów ani stylistyki graficznej.

## 3. Panel zaznaczonych jednostek

Panel przedstawia aktualnie zaznaczoną jednostkę lub wszystkie jednostki należące do zaznaczonej grupy.

### 3.1. Proponowane elementy portretu

- Portret postaci.
- Pasek zdrowia.
- Ikona aktualnej profesji.
- Ikony ostrzegawcze informujące o istotnych problemach (np. głód, choroba, brak narzędzi).
- Wyróżnienie aktywnej jednostki.

### 3.2. Proponowana logika zaznaczenia

- Zaznaczenie pojedynczej jednostki ustanawia ją aktywną jednostką.
- Przy zaznaczeniu grupy jedna jednostka jest aktywna na potrzeby podglądu szczegółów.
- Kliknięcie portretu zmienia aktywną jednostkę bez usuwania pozostałych jednostek z zaznaczenia.
- Ekwipunek i szczegóły przedstawiają aktywną jednostkę, nie sumę danych całej grupy.
- Rozkazy grupowe odnoszą się do zaznaczonej grupy, o ile dany typ rozkazu dopuszcza wykonanie grupowe.

## 4. Panel ekwipunku

Panel ma dwie niezależne, horyzontalne zakładki: **Ekwipunek | Plecak**.

### 4.1. Ekwipunek

Zakładka pokazuje wyposażenie założone przez postać. Każda jednostka ma pięć slotów wyposażenia:

| Slot | Przykładowe wyposażenie |
|---|---|
| Głowa | Hełm, kaptur, czapka |
| Tułów | Ubranie, tunika, pancerz |
| Lewa ręka | Broń, tarcza, narzędzie |
| Prawa ręka | Broń, tarcza, narzędzie |
| Nogi | Spodnie, nagolenniki |

Układ zatwierdzony: pięć graficznych okienek rozmieszczonych anatomicznie.

```text
            [Głowa]
[Lewa ręka] [Tułów] [Prawa ręka]
            [Nogi]
```

W wersji roboczej okienko prezentuje nazwę części ciała i założony przedmiot. Puste pole ma znak `—`. Istniejąca blokada lewej ręki przez broń dwuręczną jest oznaczona wizualnie, bez duplikacji przedmiotu w stanie ekwipunku. Ikony docelowych przedmiotów, sylwetka i przeciąganie pozostają otwarte.

### 4.2. Plecak

Dwa odrębne obszary: siatka plecaka domyślnie 2 kolumny × 3 wiersze (6 kratek) oraz osobne okienko trzymanego przedmiotu.

```text
[ ][ ]   Trzymany
[ ][ ]   [ przedmiot ]
[ ][ ]
```

Plecak pokazuje rzeczywiste stosy, z licznikiem ilości przy więcej niż jednej sztuce. Aktualnie niesiony ładunek jest odjęty tylko od widoku stosu w plecaku, a pokazany w osobnym okienku; stan zapasów nie zmienia się. Układ 6 kratek nie ustanawia nowej pojemności ani limitu udźwigu. Dla większych istniejących plecaków dodatkowe wiersze mogą być przewijane. Większe przedmioty wielokratkowe, zasady stosów, zmiana rozmiaru plecaka przez wyposażenie i ręczne przenoszenie pozostają do ustalenia.

### 4.3. Powiązanie z transportem

Panel powinien umożliwiać prezentację przedmiotów i ilości surowców aktualnie przenoszonych przez postać. Zasady udźwigu, pobierania i dostarczania surowców wynikają z systemów postaci, ekwipunku oraz gospodarki. Interfejs nie ustanawia odrębnych reguł transportu.

## 5. Panel szczegółów postaci

Panel posiada cztery horyzontalnie ułożone zakładki w następującej kolejności:

**Potrzeby | Profesja | Umiejętności | Informacje**

Nad zakładkami znajduje się jeden stały pasek HP z aktualną i maksymalną wartością zdrowia aktywnej jednostki. Jest widoczny we wszystkich czterech zakładkach; nie powielamy HP w Potrzebach ani Informacjach. Przy zaznaczeniu grupy pasek odpowiada aktualnie aktywnej postaci.

Kliknięcie zakładki przełącza zawartość panelu. Poniższe zakresy danych stanowią roboczą specyfikację zawartości, a przykładowe pola nie ustanawiają nowych mechanik gry.

### 5.1. Potrzeby

Prezentacja aktualnego stanu potrzeb postaci.

Zatwierdzone wskaźniki w bieżącym HUD: **Jedzenie | Pragnienie | Sen**, każdy z osobnym paskiem 0–100%. Jedzenie zastępuje Sytość, Sen zastępuje Energię. Pragnienie zaspokajają napoje (obecnie tylko woda). Jedzenie i woda są fizycznie pobierane i konsumowane z zapasów; sen używa istniejącego odpoczynku w chacie. HP pozostaje nad zakładkami.

Robocza implementacja pragnienia: 1440 minut świata na jedną porcję wody, próg pobierania 0, osobna ponowna próba po 10 minutach, własny plecak przed pobraniem, następnie własna chata i dostępne zapasy osady (magazyn lub gotowa woda w studni). Zadanie konsumpcji używa istniejącego systemu rezerwacji i ruchu. Potrzeba jest obsługiwana między zadaniami, bez przerywania załadowanej dostawy. Brak nowych kar wydajności lub HP za pragnienie do czasu ustalenia balansu.

### 5.2. Profesja

Prezentacja aktualnej aktywności zawodowej postaci.

Proponowane informacje:

- Aktualna profesja.
- Przypisane miejsce pracy.
- Aktualnie wykonywana czynność.
- Przydzielone zadania.

### 5.3. Umiejętności

Prezentacja kompetencji postaci, niezależnie od aktualnie wykonywanej profesji.

Wyłącznie umiejętności o poziomie większym niż 0. Format pojedynczego wiersza: `56 - Kowalstwo`. Bez procentów, mianownika `/100` i informacji o EXP. Brak umiejętności daje pustą listę.

Dwa przyciski sortowania: A–Z / Z–A i Wartość ↓ / Wartość ↑. Ponowne kliknięcie aktywnego przycisku odwraca kierunek. Roboczo domyślne sortowanie malejąco według wartości, remisy alfabetycznie; wybrany sposób pozostaje przy zmianie aktywnej jednostki. Dane XP i mechanika rozwoju pozostają bez zmian. Zmiana profesji nie powoduje utraty wcześniej zdobytych umiejętności.

### 5.4. Informacje

Prezentacja ogólnych danych i właściwości postaci.

Proponowane informacje:

- Imię i wiek.
- Atrybuty.
- Cechy charakteru.
- Aktualne premie i kary.

## 6. Proponowane zachowanie interfejsu

- Aktywne zakładki są wizualnie wyróżnione.
- Zakładki ekwipunku i szczegółów można przełączać niezależnie od siebie.
- Zmiana aktywnej jednostki zachowuje otwartą zakładkę, ułatwiając porównywanie postaci.
- Dane są aktualizowane wraz ze zmianami stanu jednostki.
- Przeglądanie paneli nie zatrzymuje automatycznie symulacji.
- Krytyczne potrzeby mogą być sygnalizowane bezpośrednio na portretach jednostek.

## 7. Otwarte decyzje projektowe

- Przeznaczenie lewej części HUD (propozycja: minimapa).
- Fizyczna pojemność plecaka, limity stosów i przedmioty wielokratkowe (układ widoku 2×3 jest ustalony).
- Zasady wyposażania przedmiotów dwuręcznych.
- Zależność między trzymanym przedmiotem a slotami rąk.
- Sposób prezentacji udźwigu i liczby przenoszonych jednostek surowca.
- Ręczne przekazywanie przedmiotów między postaciami oraz ich zakładanie i zdejmowanie.
- Domyślna aktywna jednostka przy zaznaczeniu grupy.
- Zachowanie paneli przy braku zaznaczenia oraz przy zaznaczeniu większej liczby jednostek niż mieści się w panelu.
- Dalsze potrzeby, tempo ich spadku i kary za pragnienie oraz zakres interakcji w zakładce Profesja.
- Sterowanie klawiaturą, skróty, przeciąganie przedmiotów i obsługa rozkazów grupowych.

## 8. Zakres zatwierdzonych ustaleń

Za ustalone uznaje się rozmieszczenie trzech głównych obszarów interfejsu, horyzontalny układ zakładek, podział ekwipunku na Ekwipunek i Plecak, pięć slotów wyposażenia, odrębną prezentację plecaka i trzymanego przedmiotu oraz cztery zakładki szczegółów postaci. Ponadto zatwierdzono anatomiczne okienka ekwipunku, domyślną siatkę plecaka 2×3, HP nad zakładkami, trzy potrzeby i format oraz sortowanie umiejętności według aktualizacji powyżej. Pozostałe propozycje wymagają zatwierdzenia przed traktowaniem ich jako wiążących wymagań implementacyjnych.
