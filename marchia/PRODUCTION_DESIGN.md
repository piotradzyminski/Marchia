# Marchia — surowce, produkcja i rzemiosło

**Wersja:** 0.1 | **Data:** 2026-12-13 | **Status:** projekt do integracji

[Z] — zatwierdzone; [P] — propozycja; [OPEN] — otwarte; [MVP] — rekomendowany zakres prototypu; [DOC] — rozszerzenie docelowe. Katalog i wartości liczbowe nie są finalnym balansem. Dokument opisuje system produkcji; dystrybucja jest w `ECONOMY_DESIGN.md`, umiejętności w `CHARACTER_DESIGN.md`, a zamówienia specjalne w `RPG_DESIGN.md`.

## 1. PRD-01 — zasady surowców [Z]

Łańcuchy powinny być krótkie. Drewno (`wood`) to surowiec, z którego tartak wytwarza deski (`plank`). Oba towary są ewidencjonowane osobno. Kamień i glina mogą być przetworzone na materiały wyższego standardu. Istnieją też materiały premium, np. marmur. Opał obejmuje drewno, węgiel kamienny i węgiel drzewny.

[P] Surowiec nie musi mieć przetworzonego odpowiednika, jeśli nie daje to sensownej decyzji graczowi. Jeden warsztat może wykonywać wiele receptur; nie tworzyć osobnego budynku dla każdego wyrobu. Docelowy katalog rozwijać w miarę potrzeb, nie zakładać kilkudziesięciu obowiązkowych łańcuchów w MVP.

## 2. Katalog roboczy [P, chyba że zaznaczono Z]

| Grupa | Towary |
|---|---|
| Budowlane podstawowe | Drewno [Z], deski [Z], kamień [Z], glina [Z], słoma |
| Budowlane przetworzone | Ciosany kamień [Z], cegły [Z], dachówki [Z] |
| Premium | Marmur [Z], kamienie szlachetne jako składniki zamówień specjalnych [Z]; złoto, srebro, bursztyn [P] |
| Paliwa | Drewno [Z], węgiel kamienny [Z], węgiel drzewny [Z] |
| Metalurgia | Ruda żelaza, żelazo, stal; rudy metali szlachetnych opcjonalnie |
| Zboża i półprodukty | Pszenica, jęczmień, proso, mąka, kasza, chleb |
| Żywność | Mięso hodowlane, dziczyzna, ryby, owoce morza, warzywa, owoce, grzyby, mleko, sery, jaja, miód, importowane przyprawy |
| Inne zasoby | Woda, sól, zioła, len, wełna, surowe skóry, siano |
| Półprodukty rzemieślnicze | Tkanina, skóra wyprawiona |
| Dobra użytkowe | Ceramika, meble, odzież, obuwie, narzędzia, podkowy |
| Wyposażenie | Broń, uzbrojenie ochronne, wyposażenie transportowe, biżuteria |
| Napoje | Piwo, miód pitny |

Klasy żywności (w tym woda i zboża jako podstawa) są zatwierdzone; konkretne indeksy produktów w katalogu pozostają do ustalenia. Współdzielony `wood` pojawia się w dwóch grupach zastosowań, lecz nie jest dwoma towarami. Wyposażenie RPG katalogować niezależnie od prostych zasobów masowych.

## 3. PRD-02 — łańcuchy produkcyjne

| Wejście | Stanowisko / zawód [P] | Wyjście | Status |
|---|---|---|---|
| Drzewa | Drwal | Drewno | Z: pozyskanie surowca |
| Drewno | Drwal lub rzemieślnik w tartaku | Deski | Z: osobny produkt |
| Drewno | Węglarz | Węgiel drzewny | Z: towar; P: proces |
| Złoże węgla | Górnik | Węgiel kamienny | Z: towar; P: proces |
| Złoże kamienia | Kamieniarz / wydobycie | Kamień | P |
| Kamień | Kamieniarz | Ciosany kamień | Z: przetworzenie |
| Złoże gliny | Wydobycie | Glina | P |
| Glina + opał | Cegielnia | Cegły lub dachówki | Z: produkty; P: receptura |
| Glina + opał | Garncarz | Ceramika | P |
| Złoże marmuru | Kamieniołom | Marmur | Z: materiał premium; P: proces |
| Zboże | Młynarz | Mąka | P |
| Mąka + opał | Piekarz | Chleb | P |
| Mięso / ryby + sól | Przetwórca | Żywność konserwowana | P, opcjonalne |
| Mleko | Przetwórca | Ser | P |
| Jęczmień + woda | Browarnik | Piwo | P |
| Miód + woda | Piwowar / miodosytnik | Miód pitny | P |
| Ruda żelaza + opał | Hutnik | Żelazo | P |
| Żelazo + węgiel drzewny | Hutnik | Stal | P |
| Drewno | Stolarz | Meble, drewniane tarcze | P |
| Żelazo + drewno | Kowal | Narzędzia, broń | P |
| Żelazo / stal + inne materiały | Płatnerz | Uzbrojenie ochronne | P |
| Len / wełna | Tkacz | Tkanina | P |
| Tkanina | Krawiec | Odzież | P |
| Skóry surowe | Garbarz | Skóra | P |
| Skóra | Rymarz / szewc | Wyposażenie, obuwie | P |
| Drewno + żelazo | Kołodziej | Wózek / wóz | P |

To nie jest lista pełnych ilościowych receptur ani pełne odwzorowanie historyczne. Opał może być grupą alternatywnych składników. Dopuszczone paliwa zależą od procesu (np. węgiel drzewny do określonej metalurgii); proporcje, wartość opałowa i czas produkcji pozostają otwarte. Nie traktować wszystkich paliw jako identycznych we wszystkich procesach. Wodę w recepturach uwzględniać, jeśli jest potrzebna do mechaniki; jej obowiązkowość w diecie nie przesądza o każdej recepturze.

## 4. PRD-03 — kowal i płatnerz [Z]

Dwie niezależne profesje, dwie odrębne umiejętności zawodowe. Kowal wytwarza metalowe przedmioty, narzędzia i broń. Płatnerz specjalizuje się w uzbrojeniu ochronnym. Przypisanie fachowca do warsztatu drugiej profesji nie przenosi automatycznie jego kwalifikacji.

| Produkt kowala | Próg [P] | Produkt płatnerza | Próg [P] |
|---|---:|---|---:|
| Gwoździe, okucia | 0 | Proste elementy ochronne | 0 |
| Podkowy | 0 | Okucia tarcz | 5 |
| Podstawowe narzędzia | 0 | Proste hełmy | 15 |
| Topory | 5 | Zaawansowane hełmy | 30 |
| Włócznie | 10 | Kolczugi | 40 |
| Buławy | 20 | Pancerze łuskowe | 50 |
| Miecze | 35 | Pancerze lamelkowe | 60 |
| Zaawansowana broń | 60 | Zaawansowane pancerze | do ustalenia |

[Z] Początkujący kowal potrafi wytwarzać podstawowe narzędzia, podkowy i topory, lecz nie miecze ani zaawansowaną broń. Próg 5 dla topora jest przykładowy, nie zatwierdzony. Poziom 75 uprawnia do zamówień specjalnych tylko tam, gdzie dana profesja i typ przedmiotu są dopuszczone; nie zastępuje wymagań konkretnej receptury. Mistrzowska jakość nie jest tu osobnym obowiązkowym typem przedmiotu.

[P] Kuźnia i warsztat płatnerski jako osobne stanowiska; późniejszy warsztat płatnerski może być modułem większego budynku. Synergia EXP obróbki metalu jest opcją, bez automatycznego odblokowania receptur. Stolarz, krawiec, łuczarz i rymarz uzupełniają łańcuch wyposażenia; dokładna własność receptur złożonych do ustalenia.

## 5. PRD-04 — kwalifikacje, jakość i czas [Z]

Każda receptura może wymagać minimalnego poziomu umiejętności. Jeżeli osada utraci jedynego uprawnionego specjalistę, receptura pozostaje zablokowana do czasu pozyskania lub wyszkolenia zastępcy. Wyższa biegłość przyspiesza pracę, poprawia jakość i może zapewniać specjalne korzyści zależne od profesji.

[P] Dane receptury powinny zawierać stabilny ID, wymagany typ stanowiska, identyfikator umiejętności, minimalną biegłość, składniki (w tym grupy alternatywne), wyniki, ilość pracy, liczbę stanowisk, wymagane narzędzia, opcjonalną kwalifikację do zamówień specjalnych i parametry jakości. Nie kodować receptur w AI postaci. Odróżnić jakość trwałego wyposażenia od ilości towarów masowych; nie tworzyć wielu osobnych stosów każdego zboża tylko dlatego, że zbierali je różni rolnicy.

[P] Przykładowe korzyści: kowal — jakość broni i narzędzi; płatnerz — jakość ochrony; kamieniarz — mniej strat; rolnik — plony; garncarz — jakość ceramiki; tragarz — obsługa ładunku; karczmarz — obsługa i zadowolenie. Każda profesja może mieć inną konfigurację. Nie wprowadzać wszystkich bonusów do MVP.

## 6. PRD-05 — wspólna produkcja i nauka [Z]

Wybrane zadania mogą mieć wielu aktywnych uczestników, ale pozostają jednym zadaniem produkcyjnym. Budowa jest podstawowym przykładem. Uczeń może być przypisany od poziomu 50 nauczyciela. Szczegóły mnożników EXP i współpracy: `CHARACTER_DESIGN.md`.

[P] Prowadzący musi spełniać próg receptury. Pomocnik o niższej kwalifikacji wykonuje tylko dozwoloną część zadania; produkcja ponad jego kwalifikacje jest możliwa wyłącznie pod nadzorem i dla receptur, które to dopuszczają. Przerwanie nadzoru wstrzymuje pracę wymagającą kwalifikacji. Rezultat powstaje raz niezależnie od liczby osób.

## 7. PRD-06 — efektywność materiałowa budowy [Z]

Najbardziej doświadczeni budowniczowie mogą odzyskiwać część dostarczonych materiałów. To oszczędność materiałowa, nie generowanie nowych zasobów.

[P] Przykład: budowa 40 drewna + 20 kamienia; poziomy 75–94 odzyskują 10% (4 drewna + 2 kamienia), poziomy 95–100 odzyskują 20% (8 + 4). Wynik fizycznie pozostaje na placu i podlega odbiorowi. Rozliczenie per rzeczywiście dostarczony materiał: `dostarczono = zużyto + pozostało`. Wspólna budowa rozlicza jedną oszczędność dla całego zadania, bez wielokrotnego zwrotu z każdej osoby. [OPEN] Czy decyduje biegłość prowadzącego, średnia ważona wkładem, czy inna zasada. Nie zwracać zasobów już nieodwracalnie zużytych.

## 8. PRD-07 — cykl receptury [P]

1. Wybierz recepturę i znajdź uprawnionego pracownika/stanowisko.
2. Zarezerwuj wejścia i pojemność na wynik.
3. Dostarcz materiały fizycznie.
4. Zapisuj postęp jednego zadania, aktualizując aktywnych uczestników.
5. Rozlicz wejścia, odzysk i wynik atomowo według zdefiniowanej fazy zużycia.
6. Udostępnij wynik do odbioru z ekwipunku warsztatu.

Brak materiałów lub pracownika wstrzymuje produkcję; nie tworzy ujemnych stanów ani gotowych wyrobów bez pracy. Polityka konsumpcji nie blokuje receptury tylko dlatego, że jej składnik jest niedostępny dla mieszkańców.

## 9. Zakres MVP [P]

- Drwal → drewno → tartak → deski → magazyn i budowa.
- Jeden prosty łańcuch żywności (zboże, mąka, chleb), jeden metalurgiczny (ruda, paliwo, żelazo, prosta broń/narzędzie).
- Umiejętności i minimalne kwalifikacje w danych receptury; co najmniej dwa różne poziomy biegłości do demonstracji.
- Jeden rodzaj pracy zespołowej (budowa), jeżeli mieści się w harmonogramie; docelowo dalsze zadania.
- Nie rozszerzać MVP automatycznie o jubilerstwo, pełne płatnerstwo, system jakości wszystkich towarów, uczniów i zamówienia specjalne. Zapewnić możliwość późniejszego rozszerzenia danych.

## 10. Kryteria akceptacyjne

| ID | Scenariusz | Oczekiwany wynik |
|---|---|---|
| PRD-T01 | Pozyskano drewno | Tartak zużywa drewno i wytwarza deski. Budowa wymagająca desek nie może zużyć surowego drewna. |
| PRD-T02 | Kamień / glina w warsztacie | Dostępne odpowiednie produkty przetworzone po spełnieniu wymagań. |
| PRD-T03 | Kowal bez kwalifikacji do miecza | Podstawowa produkcja dostępna; miecz zablokowany. |
| PRD-T04 | Wysoki poziom kowalstwa, brak płatnerstwa | Brak automatycznej kwalifikacji płatnerskiej. |
| PRD-T05 | Dwóch budowniczych | Jedno zadanie, wspólny postęp, brak podwójnego zużycia. |
| PRD-T06 | Mistrzowski odzysk | Materiały wracają jako niewykorzystana część rzeczywistej dostawy. |
| PRD-T07 | Brak uprawnionego pracownika | Wstrzymanie receptury, jasny powód w UI. |

Scenariusze do wdrożenia i wykonania; nie są raportem z działającej gry.
