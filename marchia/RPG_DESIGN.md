# Marchia — RPG: wyposażenie i zamówienia specjalne

**Wersja:** 0.1 | **Data:** 2026-12-13 | **Zakres:** rzemiosło i indywidualne wyposażenie, nie pełna specyfikacja RPG

[Z] — zatwierdzone; [P] — propozycja; [OPEN] — otwarte; [DOC] — rozszerzenie docelowe. Dotychczasowe zasady bohatera, towarzyszy, atrybutów, walki i rozwoju postaci pozostają bez zmian. Dokument uzupełnia `CHARACTER_DESIGN.md`, nie zastępuje jego modelu postaci.

## 1. RPG-01 — zamówienie specjalne [Z, DOC]

Od poziomu 75 w konkretnej umiejętności niektóre profesje mogą wykonywać zamówienia specjalne. Gracz wybiera typ przedmiotu (np. miecz dla bohatera), może dodać składniki specjalne (np. kamień szlachetny), a gra losuje dodatkowe premie. Gotowy przedmiot ma wyższą wartość i daje premie posiadaczowi. Jest to mechanika łącząca rozwój osady z wyposażeniem bohatera i jego drużyny.

Próg 75 jest warunkiem dostępu do tej funkcji, nie automatyczną kwalifikacją do wszystkich receptur. Kowalstwo i płatnerstwo są odrębnymi umiejętnościami. Zamówienia specjalne dotyczą tylko wybranych profesji i przedmiotów, nie wszystkich towarów masowych.

## 2. RPG-02 — przebieg zamówienia

[Z] Gracz wskazuje typ przedmiotu i dodatkowe materiały, po czym następuje losowanie premii związane z realizacją zamówienia.

[P] Przebieg techniczny:

1. Wybrać uprawniony warsztat i rzemieślnika (co najmniej 75 w wymaganej umiejętności oraz spełniony próg receptury).
2. Wybrać typ przedmiotu z dopuszczonych receptur.
3. Wybrać opcjonalne składniki z kompatybilnych kategorii; interfejs pokazuje koszt i możliwe pule efektów, bez gwarantowania konkretnego wyniku.
4. Zatwierdzić zamówienie; zarezerwować materiały oraz miejsce na wynik, dostarczyć składniki fizycznie.
5. Wykonać pracę rzemieślniczą. W tym czasie rzemieślnik nie wykonuje równolegle zwykłej produkcji.
6. Rozliczyć koszt i raz wylosować premie zgodnie z konfiguracją zamówienia.
7. Umieścić gotowy przedmiot w ekwipunku warsztatu, skąd odbierze go bohater, towarzysz lub inny uprawniony odbiorca.

[OPEN] Czy można złożyć zamówienie bez dodatkowych składników, ile składników może zawierać i czy dopuszcza się wielokrotność tego samego składnika. Rekomendacja: dopuszczać bez składników dodatkowych, a ich liczbę ograniczać przez recepturę.

## 3. RPG-03 — profesje i materiały

| Profesja [P] | Kandydaci na przedmioty specjalne |
|---|---|
| Kowal | Miecze, topory, inne bronie i wybrane narzędzia |
| Płatnerz | Pancerze, hełmy |
| Jubiler | Pierścienie, amulety |
| Łuczarz | Łuki |
| Stolarz | Tarcze, zdobione wyposażenie |
| Krawiec | Szaty i stroje |
| Rymarz | Siodła, wyposażenie skórzane |

[Z] Kamienie szlachetne mogą być dodatkowymi składnikami. Ich konkretne premie, zgodność z typem przedmiotu i pula efektów są do ustalenia.

| Składnik [P] | Przykładowa pula efektów, nie gwarantowany wynik |
|---|---|
| Stal wysokiej jakości | Obrażenia, trwałość |
| Rubin | STR, obrażenia |
| Szafir | WIL, odporność |
| Szmaragd | DEX |
| Bursztyn | CHA |
| Złoto | Prestiż, wartość |
| Srebro | Odporność na zjawiska nadnaturalne (jeśli dopuszcza to lore) |

W świecie low fantasy charakter premii musi być zgodny z kierunkiem artystycznym i systemem RPG. Nie zakładać, że każdy kamień daje magiczną zdolność. Ustalić kompatybilność materiałów per przedmiot, żeby gracz nie musiał poznawać zakazów metodą marnowania surowców.

## 4. RPG-04 — jakość i losowanie

[Z] Zamówienie specjalne losuje dodatkowe premie, zwiększa wartość i zapewnia korzyść użytkownikowi przedmiotu.

[P] Biegłość wpływa na szanse jakości i liczbę lub zakres premii. Nie gwarantuje najlepszego wyniku nawet przy poziomie 100.

| Biegłość | Propozycja |
|---:|---|
| 0–74 | Brak dostępu do zamówień specjalnych |
| 75–84 | Dostęp, jedna dodatkowa premia |
| 85–94 | Szansa na dwie premie, wyższa szansa jakości |
| 95–99 | Szansa na przedmiot wyjątkowy |
| 100 | Najwyższa szansa na wynik mistrzowski |

Liczba efektów i szanse nie są zatwierdzone. Nie przyjmować progów jako odrębnych receptur „miecz mistrzowski”. Zwykła receptura określa typ przedmiotu; jakość i premie są parametrami egzemplarza.

[P] Przykładowy algorytm: zweryfikować typ, składniki i biegłość; utworzyć ograniczoną pulę kompatybilnych bonusów; wylosować jakość, liczbę efektów i ich wartości; zastosować ograniczenia balansu; zapisać rezultat. Minimalny efekt i zwiększona wartość powinny zachować sens zamówienia. Dodatkowy składnik może zmieniać szanse lub pulę, nie musi determinować jednej konkretnej premii.

[P] Stan losowania lub jego gotowy rezultat zapisać w stanie zamówienia, aby zapis/odczyt gry nie powodował przypadkowego ponownego losowania ani duplikacji przedmiotu. Moment utrwalenia wyniku (zatwierdzenie czy ukończenie) pozostaje do ustalenia. Anulowanie nie może generować darmowych prób. Brak uzgodnionych procentowych szans oznacza brak podstaw do hardkodowania tabel RNG.

## 5. RPG-05 — przykład roboczy [P]

| Pole | Wartość |
|---|---|
| Typ | Miecz jednoręczny bohatera |
| Biegłość kowala | 92 |
| Materiały podstawowe | 3 stal, 1 drewno, 1 skóra |
| Składniki dodatkowe | Rubin, srebro |
| Czas produkcji | 250% zwykłego miecza |
| Przykładowa wylosowana jakość | Mistrzowska |
| Efekty przykładowego wyniku | +12% obrażeń, +1 STR, +15% trwałości |
| Wartość przykładowa | 320% ceny zwykłego miecza |

Przykład ilustruje mechanikę, nie gwarancję ani zaakceptowaną recepturę. Premia jakościowa do obrażeń/trwałości może być odrębna od losowanych dodatkowych efektów. Konkretna ekonomia cen nie została ustalona.

## 6. RPG-06 — model indywidualnego przedmiotu [P]

Każdy specjalny egzemplarz ma trwały identyfikator oraz odwołanie do definicji bazowej. Rekomendowane pola: typ, jakość, efekty, trwałość (jeśli implementowana), użyte materiały, identyfikator twórcy, wartość i aktualny ekwipunek. Oddzielić definicję przedmiotu od jego instancji. Przeniesienie między postaciami lub magazynami nie zmienia parametrów ani nie losuje efektów ponownie.

Premie do atrybutów lub walki działają po prawidłowym wyposażeniu przedmiotu, nie po samym umieszczeniu go w magazynie. Zdjęcie wyposażenia usuwa jego efekty. Nie nadpisywać bazowego atrybutu postaci; rozliczać premię jako modyfikator. Limity nakładania efektów i interakcje z istniejącą skalą atrybutów 1–20 są otwarte.

[P] Opcjonalne rozwinięcia: nazwa nadana przez gracza, podpis twórcy, historia właścicieli, dziedziczenie, sprzedaż unikatowych egzemplarzy. Nie zakładać automatycznego dziedziczenia przedmiotu bez systemu własności i fizycznego transferu.

## 7. RPG-07 — zależności i zakres

Zamówienia specjalne wymagają wcześniej działających receptur, biegłości zawodowych, ekwipunku indywidualnego, fizycznej produkcji, wyposażania postaci i zapisu stanu. UI powinien pokazać brak uprawnień, materiałów lub stanowiska. Nie wdrażać pełnego losowania przed rdzeniem produkcji i RPG. Specjalne zamówienia należą do backlogu po MVP [P].

## 8. Kryteria akceptacyjne

| ID | Scenariusz | Oczekiwany wynik |
|---|---|---|
| RPG-T01 | Uprawniona profesja, biegłość 74 vs 75 | Dostęp dopiero od 75, przy spełnieniu wymagań receptury. |
| RPG-T02 | Dodanie składnika specjalnego | Zarezerwowany i zużyty zgodnie z recepturą; wpływa na losowanie zgodnie z konfiguracją. |
| RPG-T03 | Ukończenie zamówienia | Jeden indywidualny przedmiot o wyższej wartości, z premią. |
| RPG-T04 | Zapis/odczyt i przeniesienie | Utrwalony wynik pozostaje niezmienny; brak duplikacji. |
| RPG-T05 | Założenie i zdjęcie przedmiotu | Premie poprawnie dodane i usunięte. |
| RPG-T06 | Brak specjalisty lub materiału | Brak nowego przedmiotu, jednoznaczny stan blokady. |

Testy są projektowane, nie wykonane. Pełny system łupów, walki, magii, atrybutów i cen wymaga dalszych specyfikacji.
