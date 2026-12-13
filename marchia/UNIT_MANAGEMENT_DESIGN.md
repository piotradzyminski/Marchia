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
┌──────────────────────────────────────────────────────────────────────────────────────────┐
│                                        ŚWIAT GRY                                         │
├──────────────┬───────────────────┬─────────────────────┬─────────────────────────────────┤
│              │ ZAZNACZONE        │ Sloty │ Plecak      │ Potrzeby│Profesja│Umiej.│Inform. │
│              │ JEDNOSTKI         ├─────────────────────┼─────────────────────────────────┤
│ Obszar       │                   │                     │                                 │
│ niezdefin.   │ [01] [02] [03]    │ Zawartość aktywnej  │ Zawartość aktywnej zakładki    │
│              │ [04] [05] [06]    │ zakładki ekwipunku  │ szczegółów postaci              │
│              │                   │                     │                                 │
└──────────────┴───────────────────┴─────────────────────┴─────────────────────────────────┘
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

Panel ma dwie niezależne, horyzontalne zakładki: **Sloty | Plecak**.

### 4.1. Sloty

Zakładka pokazuje wyposażenie założone przez postać. Każda jednostka ma pięć slotów wyposażenia:

| Slot | Przykładowe wyposażenie |
|---|---|
| Głowa | Hełm, kaptur, czapka |
| Tułów | Ubranie, tunika, pancerz |
| Lewa ręka | Broń, tarcza, narzędzie |
| Prawa ręka | Broń, tarcza, narzędzie |
| Nogi | Spodnie, nagolenniki |

Przykładowy układ:

```text
┌─────────────────────┐
│ Sloty │ Plecak      │
├─────────────────────┤
│       [Głowa]       │
│       [Tułów]       │
│ [L. ręka] [P. ręka] │
│       [Nogi]        │
└─────────────────────┘
```

Przykłady wyposażenia nie stanowią zamkniętej listy dopuszczalnych przedmiotów. Rozmieszczenie graficzne slotów jest poglądowe.

### 4.2. Plecak

Zakładka zawiera dwa odrębne obszary:

- **Plecak** — przedmioty przechowywane przez postać, np. zapasy i dodatkowe narzędzia.
- **Trzymany przedmiot** — aktualnie przenoszony przedmiot lub surowiec, np. drewno, kamień, worek zboża.

```text
┌─────────────────────┐
│ Sloty │ Plecak      │
├─────────────────────┤
│ Plecak              │
│ [ ] [ ] [ ] ...     │
│                     │
│ Trzymany przedmiot  │
│ [ przedmiot ]       │
└─────────────────────┘
```

Trzymany przedmiot jest prezentowany oddzielnie od plecaka. Nie przesądza to, czy jego przenoszenie blokuje jeden lub oba sloty rąk.

### 4.3. Powiązanie z transportem

Panel powinien umożliwiać prezentację przedmiotów i ilości surowców aktualnie przenoszonych przez postać. Zasady udźwigu, pobierania i dostarczania surowców wynikają z systemów postaci, ekwipunku oraz gospodarki. Interfejs nie ustanawia odrębnych reguł transportu.

## 5. Panel szczegółów postaci

Panel posiada cztery horyzontalnie ułożone zakładki w następującej kolejności:

**Potrzeby | Profesja | Umiejętności | Informacje**

Kliknięcie zakładki przełącza zawartość panelu. Poniższe zakresy danych stanowią roboczą specyfikację zawartości, a przykładowe pola nie ustanawiają nowych mechanik gry.

### 5.1. Potrzeby

Prezentacja aktualnego stanu potrzeb postaci.

Przykładowe wskaźniki: głód, pragnienie, odpoczynek, zdrowie i morale. Docelowy zestaw wskaźników musi być zgodny z systemem postaci.

### 5.2. Profesja

Prezentacja aktualnej aktywności zawodowej postaci.

Proponowane informacje:

- Aktualna profesja.
- Przypisane miejsce pracy.
- Aktualnie wykonywana czynność.
- Przydzielone zadania.

### 5.3. Umiejętności

Prezentacja kompetencji postaci, niezależnie od aktualnie wykonywanej profesji.

Proponowane informacje dla każdej umiejętności:

- Nazwa umiejętności.
- Aktualny poziom.
- Postęp doświadczenia do następnego poziomu.

Proponowana zasada: zmiana profesji nie powoduje utraty wcześniej zdobytych umiejętności. Reguły rozwoju, wymagania poziomów i tempo zdobywania doświadczenia pozostają w systemie postaci.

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
- Pojemność i sposób organizacji plecaka.
- Zasady wyposażania przedmiotów dwuręcznych.
- Zależność między trzymanym przedmiotem a slotami rąk.
- Sposób prezentacji udźwigu i liczby przenoszonych jednostek surowca.
- Ręczne przekazywanie przedmiotów między postaciami oraz ich zakładanie i zdejmowanie.
- Domyślna aktywna jednostka przy zaznaczeniu grupy.
- Zachowanie paneli przy braku zaznaczenia oraz przy zaznaczeniu większej liczby jednostek niż mieści się w panelu.
- Docelowy zestaw wskaźników potrzeb i zakres interakcji w zakładce Profesja.
- Sterowanie klawiaturą, skróty, przeciąganie przedmiotów i obsługa rozkazów grupowych.

## 8. Zakres zatwierdzonych ustaleń

Za ustalone uznaje się rozmieszczenie trzech głównych obszarów interfejsu, horyzontalny układ zakładek, podział ekwipunku na Sloty i Plecak, pięć slotów wyposażenia, odrębną prezentację plecaka i trzymanego przedmiotu oraz cztery zakładki szczegółów postaci. Pozostałe propozycje wymagają zatwierdzenia przed traktowaniem ich jako wiążących wymagań implementacyjnych.
