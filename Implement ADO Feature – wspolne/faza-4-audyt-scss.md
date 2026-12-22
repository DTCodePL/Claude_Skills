## Faza 4 — Audyt SCSS przed zgłoszeniem gotowości

Czytasz ten plik przed bramą, gdy diff zawiera SCSS, razem z sekcją «Faza 4» z `fazy-projektu.md`.


Zanim zgłosisz zadanie jako gotowe do mojej akceptacji, zlecasz przegląd
**wszystkich zmodyfikowanych plików SCSS** wykonawcy audytu dobranemu
wg kroków 1–2 Fazy 2. Muse (Spark 1.3 `max` wg tabeli w `routing-szczegoly.md`, § Reguła 8; próba była na Sparku 1.3) pozostaje
preferencją na podstawie dotychczasowej próby, nie wyłącznym przydziałem. Audyt: tylko odczyt,
jeden przebieg bez pominiętego pliku; jawny model/native effort,
uzasadnienie, pewność i alternatywy. Jeśli audyt pełni także rolę recenzji
z Fazy 4b, wymaga innej rodziny niż autor; sam audyt jej nie zastępuje.
Listę plików SCSS zbierasz z `git diff --name-only HEAD` i z nowych,
nieśledzonych wpisów `git status --porcelain -uall`. Brief zawiera tę listę
(Muse nie uruchamia gita), kryteria dosłownie, zakaz modyfikacji
i raport „co zastąpić / co wydzielić / co zostawić i dlaczego” na stdout;
po przebiegu `git status`. Gdy raport pominie plik, audyt nie jest odebrany:
ponownie kwalifikujesz i wybierasz linię do pełnego przeglądu.
Decyzję o wydzieleniu mixinu albo komponentu podejmujesz Ty na podstawie
raportu — nie czytasz sam każdego SCSS. Kryteria:

- Co da się zastąpić już zvendorowanym gridem/klasami Bootstrapa? Sprawdź
  realnie, nie zakładaj — jeśli zamiana rozbija jedną regułę na dwa miejsca
  bez realnego zysku (np. bo klasa której potrzebujesz, jak `.gap-*`, nie jest
  w ogóle zvendorowana), to nie jest to zysk i nie rób tego.
- To, czego nie da się zastąpić, a **powtarza się w kilku komponentach**,
  wydziel do wspólnego, reużywalnego kodu: mixin SCSS jako punkt wyjścia,
  a jeśli duplikacja jest strukturalna (to samo zachowanie/API, nie tylko
  wygląd — np. ta sama nakładka rozwijanej listy) — osobny współdzielony
  komponent Angulara, nie tylko style.
