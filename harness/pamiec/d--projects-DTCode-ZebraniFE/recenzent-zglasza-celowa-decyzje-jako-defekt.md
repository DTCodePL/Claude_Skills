---
name: recenzent-zglasza-celowa-decyzje-jako-defekt
description: "Recenzent krzyżowy zgłosił jako P2 zachowanie, które repo opisuje jako celową decyzję (odstęp SMS po odrzuceniu); architekt przyjął bez sprawdzenia i trzeba było cofać — przed przyjęciem P2/P3 zmieniającego wspólną ścieżkę szukaj udokumentowanej intencji"
metadata:
  node_type: memory
  type: feedback
  originSessionId: 98fce4c8-40a3-4770-ab18-b65d7ba241b8
  modified: 2026-09-26T18:59:33.917Z
---

2026-09-26, Feature 1755 (PBI #1756): Spark w recenzji BE zgłosił [P2] „nieudana wysyłka (503) i tak
uruchamia 60 s odstępu” i zaproponował liczenie odstępu tylko po wierszach wysłanych/w locie. Przyjąłem to
do briefu poprawki bez sprawdzenia. Wykonawca (Opus) zrobił zmianę, ale w raporcie wskazał, że repo w trzech
miejscach opisuje odstęp po samym `CreatedAt` jako CELOWĄ ochronę bramki przed zalewem żądań (notatka indeksu
`IX_PhoneVerifications_Phone_Created` w `DbDiagram.dbml`, komentarz SQL, test) — `resend-code` nie ma Turnstile,
więc po zmianie numer odrzucany przez bramkę dało się zamawiać bez odstępu. P2 cofnięte drugą rundą.

**Why:** reguła „obalam jednym poleceniem” obejmowała tylko P0/P1, a P2 zmieniające zachowanie WSPÓLNEJ
ścieżki (tu SQL dzielony z rejestracją i zakupem) przeszło bez weryfikacji. Recenzent widzi kod, nie historię
decyzji; „zachowanie wygląda na karę dla użytkownika” to hipoteza, nie defekt.

**How to apply:** zanim przyjmiesz znalezisko (dowolny priorytet), które zmienia zachowanie kodu
współdzielonego albo stan zastany, jednym poleceniem szukaj udokumentowanej intencji: `git show HEAD:DbDiagram.dbml`
(notatki indeksów/kolumn), komentarz nad plikiem `.sql`/metodą, test nazwany od tego zachowania, katalog decyzji
w dokumentacji. Jest intencja → odrzuć znalezisko albo zapytaj właściciela, nie zlecaj poprawki.
Pokrewne: [[recenzje-sol-astra-spark-dane-i-proba]], [[parafraza-pbi-nie-zastepuje-dokumentu]].
