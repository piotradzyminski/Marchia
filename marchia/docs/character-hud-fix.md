# Poprawki HUD postaci i potrzeby — przed M4-01D

Baza: gałąź `patch`, commit `4ac086a1cda57b51b5d7813057d7e27e1bdce203` (Skills). Status: implementacja robocza, testy wykonawcze Godot nieuruchomione.

## Zmiany

- Umiejętności: tylko poziom > 0, format `56 - Kowalstwo`, dwa przyciski odwracające kierunek sortowania (alfabetycznie, według wartości). Domyślnie malejąco, remis alfabetycznie, zachowanie sortowania przy zmianie aktywnej jednostki. Bez zmiany EXP i biegłości w stanie gry. Oddzielny przewijany widok zapobiega resetowaniu przewijania przez bazowy panel.
- Jeden pasek HP nad czterema zakładkami, z aktualną/maksymalną wartością aktywnej postaci. Brak HP w treści Potrzeb i Informacji. Przy budynku pasek oraz wszystkie nowe kontrolki postaci są ukryte.
- Ekwipunek: pięć anatomicznych okienek, aktualne przedmioty i stan obu rąk; na razie tekstowe oznaczenia, bez nowych assetów i przeciągania. Plecak: dwie kolumny × trzy wiersze jako widok, osobne okienko ładunku aktualnej dostawy. Dodatkowe wiersze dla większych istniejących plecaków, bez zmian reguł pojemności, stosów i STR. Dane są odczytywane ze stanu ekwipunku, nie tworzą drugiego zapasu.
- Potrzeby: trzy paski Jedzenie, Pragnienie, Sen; istniejący głód i odpoczynek bez zmiany tempa. Pragnienie maleje o 1 na minutę świata. Roboczo jedna porcja wody zaspokaja 1440 minut (`CharacterDef.drink_minutes`, `resident.tres`). Próg 0 i ponowna próba po 10 minutach świata. Woda najpierw z dostępnego własnego plecaka, potem z własnej chaty, magazynów albo rzeczywiście wyprodukowanej wody ze studni. Ta sama rezerwacja, fizyczna droga i konsumpcja co przy chlebie; `JobState.item_id` rozróżnia jedzenie od napoju. Osobne pola stanu i powtórki pragnienia nie zastępują stanu głodu. Brak dodatkowej kary za pragnienie do uzgodnienia balansu; zachowany bezpieczny moment zmiany zadania, między czynnościami, bez porzucania ładunku. Nie wdrożono piwa ani nowych receptur.
- `UNIT_MANAGEMENT_DESIGN.md` zaktualizowany zgodnie z nowymi decyzjami. Roadmap, mechanika automatycznego EXP i DEX pozostają bez zmian. Brak deklaracji zaliczenia M3-12 / M4-01.

## Walidacja

Paczka zawiera kompletne pliki; istniejące podstawy zweryfikowano przez Git blob SHA na wskazanym commicie. `job_system.gd`: tylko warunek aktywacji potrzeby również u bezrobotnej postaci. Zmienione oczekiwania testów HUD odpowiadają nowemu formatowi (nie usunięto wcześniejszych testów domenowych). Cztery nowe testy w `hud_fix_tests.gd` obejmują siatkę i rozdzielenie ładunku, pauzę i konsumpcję z plecaka, konkurencję o ostatnią wodę i przerwanie rezerwacji, wodę ze studni. Rozszerzone testy CharacterTests.hud i SkillTests.hud sprawdzają HP, trzy potrzeby i cztery kierunki sortowania.

Po rozpakowaniu do katalogu głównego repozytorium i imporcie:

```sh
godot --headless --path marchia --import
godot --headless --path marchia --script res://tests/run_tests.gd
```

Można użyć dotychczasowego `marchia/validate_m3_12.cmd` po zakończeniu bieżącej regresji. Ręcznie: F5, wybrać mieszkańca, przełączać zakładki, sprawdzić HP, trzy potrzeby, puste umiejętności i sześć okienek plecaka; po wyborze budynku sprawdzić, że jego magazyn i zakładki pozostały czytelne i nie wyświetlają kontrolek postaci. W symulacji sprawdzić, czy po wyczerpaniu pragnienia mieszkańcy fizycznie pobierają wodę i wracają do pracy; tempo i wpływ na gospodarkę wymagają playtestu. Nie sprawdzono renderingu, rozmiarów panelu, parsowania GDScript ani wyników testów w Godot, ponieważ silnik nie jest dostępny w środowisku przygotowania paczki.
