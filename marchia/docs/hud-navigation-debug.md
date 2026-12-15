# Nawigacja HUD i tryb DEBUG

Baza: `patch` / `aa5b984fb4b072d850724141a7525597a18d300e` (fix Chaty II). Status: implementacja do walidacji.

## Nawigacja

- Mieszkańcy operacyjnego domu mają klikalne przyciski z imionami na przewijanej liście. Licznik miejsc i zapasy zachowują zasady Chaty I/II. Lista jest aktualizowana po zmianie składu lub nazwy; nie jest tworzona na nowo co klatkę.
- Kliknięcie pracownika w zakładce Pracownicy wybiera postać i przesuwa kamerę do jej bieżącej pozycji. Nie zmieniono przycisków zatrudniania i odwoływania.
- W zakładce Potrzeby aktywny przycisk Dom prowadzi do przypisanej, operacyjnej chaty. W Profesji przycisk miejsca pracy prowadzi do faktycznego przypisania (także magazynu startowego; przy automatycznym zaopatrzeniu domu — do domu). Nie pokazuje się linków do nieistniejących celów. Nie uwzględnia jeszcze oczekujących rozkazów zmiany zatrudnienia.
- Aktywacja mieszkańca ze spisu ludności również centruje kamerę. Zwykła selekcja na mapie i skróty grup nie zmieniają działania.
- Nawigacja używa istniejącego ograniczenia kamery do mapy; przesunięcie jest natychmiastowe i zachowuje zoom. Dla budynku wybiera środek zajmowanych pól. Nie przerywa pracy, nie wysyła rozkazów, działa w pauzie. Brak lub śmierć celu nie zmienia zaznaczenia.

## DEBUG

Pod trzema ikonami lewego panelu sandboxa znajduje się odznaczony domyślnie checkbox DEBUG. Przełącza lokalną prezentację mapy. Normalny widok zachowuje nazwę typu budynku i poziom I/II oraz ogólny stan budowy/ulepszenia, bez ID, ilości towarów i procentów postępu. DEBUG przywraca podpisy techniczne i ID budynków. Magazyn startowy, odzysk oraz komunikaty techniczne kontroli/transportu także mają uproszczone podpisy lub są ukryte w normalnym widoku. Zachowano obrysy, pola i wejścia (aktualne reprezentacje graficzne budynków), podgląd planowania i jego koszty, HUD zapasów oraz istniejące sceny debug. Nie dodano wizualizacji ścieżek nawigacji ani trwałego zapisu ustawienia.

## Walidacja

Dodano trzy przypadki w runnerze: przejście dom ↔ mieszkaniec, praca ↔ pracownik i DEBUG w rzeczywistym sandboxie. Testy korzystają z kliknięć UI, sprawdzają selekcję, kamerę, zachowanie zoomu, brak zmian rozkazów, pauzę oraz czysty podpis budynku. Poprzednie testy Chaty II i pozostałe testy zachowano. Pięć zmienianych plików bazowych porównano z SHA GitHub na wskazanym commicie.

W katalogu `marchia/`:

```sh
godot --headless --path . --import
godot --headless --path . --script res://tests/run_tests.gd
```

W środowisku przygotowania nie ma binarki Godot. Kompilacja, testy wykonawcze i rozkład HUD w oknie wymagają sprawdzenia lokalnego. Brak zmian w symulacji, EXP, zasobach i ROADMAP.
