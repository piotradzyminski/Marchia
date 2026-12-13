# Marchia — zarządzanie budynkami

**Status:** specyfikacja funkcjonalna w trakcie projektowania  
**Powiązane systemy:** budynki, gospodarka, magazynowanie, logistyka, profesje, produkcja, zarządzanie jednostkami.  
**Dokument powiązany:** `UNIT_MANAGEMENT_DESIGN.md`.

## 1. Założenia zatwierdzone

Interfejs zarządzania budynkami wykorzystuje ten sam układ dolnego HUD co interfejs zarządzania jednostkami. Po zaznaczeniu budynku zawartość paneli zostaje dostosowana do wybranego obiektu.

- Środkowy panel: zaznaczone budynki.
- Prawy środkowy panel: **Magazyn**, zastępujący ekwipunek jednostki, z listą zasobów przechowywanych w budynku.
- Skrajny prawy panel: horyzontalnie ułożone zakładki **Mieszkańcy | Pracownicy | Produkcja**.
- Zakładka **Mieszkańcy** jest dostępna tylko w budynkach umożliwiających zamieszkanie.

Przeznaczenie lewej części dolnego HUD pozostaje niezdefiniowane, zgodnie ze specyfikacją zarządzania jednostkami.

## 2. Układ interfejsu (HUD)

```text
┌─────────────────────────────────────────────────────────────────────────────────────┐
│                                    ŚWIAT GRY                                        │
├──────────────┬───────────────────┬───────────────────┬──────────────────────────────┤
│              │ ZAZNACZONE        │ Magazyn           │Mieszkańcy│Pracownicy│Produkcja│
│ Obszar       │ BUDYNKI           ├───────────────────┼──────────────────────────────┤
│ niezdefin.   │                   │ Drewno       20   │ Zawartość aktywnej zakładki  │
│              │ [01] [02] [03]    │ Kamień       12   │                              │
│              │                   │ Żelazo        5   │                              │
│              │                   │ Pojemność 37/100  │                              │
└──────────────┴───────────────────┴───────────────────┴──────────────────────────────┘
```

Schemat jest poglądowy. Ilości surowców, pojemność magazynu, proporcje paneli i liczba widocznych budynków są przykładowe.

## 3. Panel zaznaczonych budynków

Proponowana logika, analogiczna do panelu jednostek:

- Wyświetlanie ikon lub miniaturek zaznaczonych budynków.
- Wyróżnienie aktywnego budynku, którego magazyn i szczegóły są aktualnie wyświetlane.
- Kliknięcie miniatury zmienia aktywny budynek bez utraty zaznaczenia pozostałych budynków, jeżeli zaznaczanie grup budynków zostanie wdrożone.
- Opcjonalne wskaźniki stanu, np. brak pracowników, brak surowców lub pełny magazyn.

Zakres zaznaczania grup budynków oraz operacji grupowych pozostaje do ustalenia.

## 4. Magazyn

Panel magazynu zastępuje panel ekwipunku jednostki. Wyświetla listę zasobów przechowywanych w aktywnym budynku.

### 4.1. Proponowana zawartość

- Ikona i nazwa zasobu.
- Aktualna ilość zasobu w magazynie.
- Wykorzystana i maksymalna pojemność magazynu, jeżeli budynek posiada limit pojemności.

Panel przedstawia zasoby danego budynku, a nie globalny stan zapasów osady.

### 4.2. Proponowane powiązanie z logistyką

Interfejs może umożliwiać ustawianie polityki magazynowej osobno dla każdego rodzaju zasobu, zgodnie z wcześniej omawianym systemem logistycznym:

| Status | Znaczenie robocze |
|---|---|
| Przyjmuj | Zezwala na dostarczanie danego zasobu do magazynu. |
| Nie przyjmuj | Blokuje nowe dostawy danego zasobu. |
| Pozyskaj | Zleca pozyskiwanie zasobu z innych dostępnych magazynów. |
| Pozbądź się | Zleca usunięcie zasobu z magazynu poprzez jego przekazanie do innego odpowiedniego miejsca. |

Dostępność tych ustawień w poszczególnych typach budynków, szczegółowe reguły transportu i priorytety dostaw wynikają z systemu gospodarki i logistyki. Powyższa tabela nie ustanawia odrębnego algorytmu transportu.

## 5. Zakładki zarządzania budynkiem

Zakładki są ułożone horyzontalnie w kolejności:

**Mieszkańcy | Pracownicy | Produkcja**

Wybór zakładki zmienia zawartość wspólnego panelu szczegółów. Zakres danych i interakcji opisany poniżej jest propozycją roboczą.

### 5.1. Mieszkańcy

Zakładka dostępna wyłącznie w budynkach umożliwiających zamieszkanie.

Proponowana zawartość:

- Lista przypisanych mieszkańców.
- Liczba zajętych i dostępnych miejsc mieszkalnych.
- Portrety lub nazwy mieszkańców.

Proponowana interakcja: kliknięcie mieszkańca otwiera panel zarządzania daną jednostką. Zasady przydzielania i zmiany miejsca zamieszkania pozostają do ustalenia.

### 5.2. Pracownicy

Zakładka służy do zarządzania personelem budynku.

Proponowana zawartość:

- Lista przypisanych pracowników.
- Liczba zajętych i dostępnych stanowisk pracy.
- Profesja oraz poziom odpowiedniej umiejętności pracownika.
- Możliwość przydzielania i odwoływania pracowników.

Proponowana interakcja: kliknięcie pracownika otwiera panel zarządzania jednostką. Reguły przypisywania profesji, miejsca pracy oraz wymagań zawodowych wynikają z systemu postaci i gospodarki.

```text
┌───────────────────────────────────┐
│ Mieszkańcy │ Pracownicy │ Produkcja│
├───────────────────────────────────┤
│ Pracownicy: 2/3                   │
│ [01] Jan     Kowalstwo 42         │
│ [02] Adam    Kowalstwo 18         │
│ [ + ] Wolne stanowisko            │
└───────────────────────────────────┘
```

### 5.3. Produkcja

Zakładka przedstawia i umożliwia zarządzanie procesami produkcyjnymi budynku.

Proponowana zawartość:

- Dostępne receptury lub procesy produkcyjne.
- Wymagane surowce i produkty końcowe.
- Kolejka zleceń produkcyjnych.
- Postęp aktualnej produkcji.
- Informacje o brakujących surowcach lub innych niespełnionych wymaganiach.

Reguły receptur, wymagania dotyczące umiejętności, wydajność produkcji i zamówienia specjalne wynikają z systemu gospodarki i profesji. Interfejs nie zastępuje tych mechanik.

## 6. Dostępność paneli według funkcji budynku — propozycja

| Budynek | Magazyn | Mieszkańcy | Pracownicy | Produkcja |
|---|:---:|:---:|:---:|:---:|
| Dom mieszkalny | Tak | Tak | — | — |
| Kuźnia | Tak | — | Tak | Tak |
| Tartak | Tak | — | Tak | Tak |
| Magazyn | Tak | — | Tak | — |
| Kopalnia | Tak | — | Tak | Tak |
| Karczma | Tak | — | Tak | Tak |

Tabela jest przykładowa, nie stanowi zatwierdzonej definicji funkcji konkretnych budynków. Budynek może potencjalnie łączyć funkcję mieszkalną, magazynową i produkcyjną.

## 7. Proponowane zachowanie interfejsu

- Zakładki niedostępne dla danego budynku są ukrywane, a nie wyszarzane.
- Aktywna zakładka jest wizualnie wyróżniona.
- Zmiana aktywnego budynku zachowuje otwartą zakładkę, jeżeli jest ona dostępna dla nowego budynku.
- Dane magazynu, mieszkańców, pracowników i produkcji aktualizują się wraz ze zmianami stanu budynku.
- Przejście z listy mieszkańców lub pracowników do jednostki zastępuje panel budynku panelem jednostki.

## 8. Otwarte decyzje projektowe

- Zasady zaznaczania wielu budynków i wydawania rozkazów grupowych.
- Zachowanie interfejsu przy zaznaczeniu jednocześnie budynków i jednostek.
- Dostępność panelu magazynu dla budynków bez własnej przestrzeni magazynowej.
- Sposób liczenia pojemności oraz organizowania listy zasobów.
- Dostępność polityk magazynowych dla konkretnych typów budynków.
- Reguły przydzielania mieszkańców i pracowników z poziomu HUD.
- Zakres sterowania produkcją (kolejka, priorytety, produkcja ciągła, limity).
- Domyślna zakładka po zaznaczeniu budynku oraz zachowanie po przejściu do budynku, który nie obsługuje aktualnie otwartej zakładki.
- Ostateczna decyzja, czy zakładki niedostępne mają być ukrywane, czy wyszarzane.
