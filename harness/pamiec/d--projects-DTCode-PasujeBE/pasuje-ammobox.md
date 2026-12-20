---
name: pasuje-ammobox
description: Nowa witryna ammobox.pasu.je (skrzynki na amunicję) na wspólnym zapleczu pasu.je — ustalenia właściciela i gdzie leżą fakty o produkcie
metadata:
  node_type: memory
  type: project
  originSessionId: 29f0ceaa-9e5e-42a6-8f5a-f25b8604b227
  modified: 2026-11-23T10:06:10.221Z
---

Od 2026-11-21 projektujemy witrynę ammobox.pasu.je: sprzedaż skrzynek AmmoBox (walizka aluminiowa droższa, skrzynka z tworzywa tańsza; wkład pod kaliber + higrometr; opcjonalny zestaw znaczników z pudełkiem). Zaplecze wspólne z korkami (zamówienia, Stripe, Fakturownia, CRM, Allegro) — zmienia się tylko publiczna witryna i jej wygląd.

Ustalenia właściciela (2026-11-22):
- kody rabatowe zakłada się i wyłącza w CRM;
- „druga rzecz taniej” jak przy korkach (droższa w pełnej cenie, druga po cenie dodatkowej) ma być też w AmmoBox, bez pełnego koszyka;
- zdjęcia na start tymczasowe (rendery i zdjęcia robocze), na koniec wymiana na porządne;
- wyróżniki wobec konkurencji (właściciel): walizka aluminiowa (premium, produkt główny), kolorowe nakładki na partie, miękka wyściółka z gniazdami (naboje nie obijają się w drodze), higrometr, mapa sekcji w skrzynce, po której pisze się zmazywalnym markerem wiele razy; nabój opiera się na łusce, nie na pocisku;
- przekaz szeroki, nie niszowy: myśliwi, strzelcy sportowi, kolekcjonerzy, prezent; elaboracja to jeden z argumentów, nie grupa docelowa (hasła „pod elaboratorów” właściciel odrzucił);
- w tekstach dla klienta NIGDY nie wspominamy o druku 3D ani o materiałach i technologii (TPU, PETG, „mata TPU”, „bark łuski”) — „każdy może to zrobić”, wyróżniamy się korzyściami; nie piszemy też potocznie („nie dzwoni” odrzucone jako nieprofesjonalne); wierzch wkładu jest gumowy, więc „gumowana nakładka” i „miękka wyściółka” są prawdziwe i dozwolone (właściciel 2026-11-23: „nie chcemy zdradzać szczegółów produkcji”); komunikujemy „polski produkt, produkowany i składany w Polsce” i chwalimy się tym;
- bez „ceny za gniazdo” (właściciel uznał za dziwne).

Decyzje 2026-11-22 (po wyborach w artefakcie — wszystkie warianty A):
- budowa: JEDNA aplikacja PasujeFE/PasujeBE rozpoznaje domenę (ammobox.pasu.je → osobne trasy, motyw, SEO); checkout, status, CRM i zaplecze wspólne;
- sprzedawca: PTQuality — AmmoBox to kolejny produkt pasu.je (ten sam Stripe, Fakturownia, Allegro, regulamin);
- katalog w CRM: dodawanie nowych skrzynek (obudów), kalibry dostępne per skrzynka, ceny (podstawowa + dodatkowa za drugą sztukę), termin wysyłki ręcznie per obudowa;
- kod rabatowy: kwota albo %, ważność, łączny limit użyć, jeden na zamówienie, liczony po rabacie za drugą sztukę, przypisany do sklepu;
- witryna AmmoBox w dwóch językach: polskim i angielskim (właściciel 2026-11-22); wiążący regulamin PL, angielski informacyjny;
- dostawa od startu: paczkomat (nowa droga nadania — InPost Mini to tylko gabaryt D) i kurier w PL; cała UE kurierem nadawanym ręcznie, płatność zawsze w PLN, faktury automatycznie;
- zestaw znaczników (nakładki + pudełko + mapa sekcji — mapa TYLKO w zestawie) do kupienia osobno, ale drożej niż razem ze skrzynką; przy propozycji dodania pokazujemy oszczędność;
- promocje procentowe na cały asortyment z CRM (jedna naraz) z najniższą ceną z 30 dni (Omnibus → historia cen od 1. dnia); dopłata UE jedna kwota z CRM; VAT 23% dla wszystkich (także firmy UE);
- projekt: `PasujeBE/docs/superpowers/specs/2026-11-22-ammobox-design.md`, makiety `PasujeBE/docs/ammobox/makiety/`;
- tworzywo na start tylko 308 Win. (reszta „Powiadom mnie”); znaczniki także osobno na /znaczniki; sekcja opinii włącza się po pierwszych opiniach (nie pokazujemy oceny korków).

**Why:** cel to maksymalna sprzedaż i najmniej tarcia; kalibry i obudowy różnią się dostępnością (tworzywo na razie tylko .308).

**How to apply:** propozycja z wariantami do wyboru: https://claude.ai/artifact/R1Bc25g9tzWCRhwYyAFVVD (wybory w bazie artefaktu, kolekcja `wybory`). Fakty o produkcie (liczby gniazd, koszty, znaczniki, czasy druku) zna sesja Claude Desktop „Rysunek techniczny skrzynki amunicji 3D”; pliki: `C:\Users\Damian\Desktop\Skrzyki\` (komplety, koszty) i `D:\projects\DTCode\Dokumentacja\Wklad-308\v4\` (generatory, rendery). Kody rabatowe i wycena drugiej sztuki to wysoka stawka (kwota Stripe, faktura, straż price_tampering). Powiązane: [[pasuje-prosty-projekt]], [[pasuje-wdrozenie-pre-i-prod]].
