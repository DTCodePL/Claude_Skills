---
name: zebrani-wskaznik-ma-rzucac-sie-w-oczy
description: "Informacja o wczytywaniu strony ma być widoczna bez szukania, przez całą szerokość okna; dyskretne etykiety w nagłówku odrzucone"
metadata:
  node_type: memory
  type: feedback
  originSessionId: b09e7739-d7c5-4286-b278-ada3d46673bc
  modified: 2026-12-31T08:03:19.159Z
---

Właściciel 2026-12-31 odrzucił trzy dyskretne propozycje informacji o wczytywaniu strony (etykieta z trzema kreskami, krótki pasek pod nagłówkiem, bilet z pieczątką): „jeżeli nie wiesz, że czegoś szukasz na stronie, to w ogóle nie rzuca się to w oczy. Najbliżej mi do opcji B, tylko na całą szerokość okna”. Zgodził się od razu na pobieranie stron z menu w tle po zalogowaniu.

Tego samego dnia wybrał „Pieczątkę Z”: paski przez całe okno i duży bilet z nazwą strony na środku, z półprzezroczystym tłem („żeby było widać co jest pod spodem”). Gdy przy okazji zmieniłem kolor pręg w tle, poprawił: „tak jak był ładnie zaprojektowany, brakowało tylko półprzeźroczystości”.

**Why:** osoba po kliknięciu patrzy w menu albo na środek strony, nie na nagłówek. Wskaźnik, którego trzeba szukać, nie rozwiązuje problemu „strona się zacięła”.

**How to apply:** element, który ma powiedzieć „coś się dzieje”, projektuj na całą szerokość albo w środku ekranu i sprawdź na zrzucie zmniejszonym do 300 px, czy różnicę widać od razu. Nie polecaj wersji „najspokojniejszej” tylko dlatego, że jest spokojna. Gdy właściciel prosi o jedną zmianę w zaakceptowanym projekcie, zmień tylko ją, bez poprawiania barw i kształtów obok. Materiały: `D:\projects\DTCode\_robocze\zebrani-wczytywanie-stron\`. Zob. [[zebrani-koncepcje-wygladu-tylko-astra]], [[wybor-wygladu-obrazy-nie-ascii]], [[zebrani-pola-jasne-i-dopracowany-ruch]].

**Stan 2026-12-31:** wdrożone na PRE w 1.52.0 (PBI #4223): paski przez całe okno po 0,15 s, bilet z nazwą strony po 0,3 s, tło 80%, strony z menu pobierane w tle. Zasady: `Dokumentacja/Zebrani/wymagania-przekrojowe/wczytywanie-strony.md`.
