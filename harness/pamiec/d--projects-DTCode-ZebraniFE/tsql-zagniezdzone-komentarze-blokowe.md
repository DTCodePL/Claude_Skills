---
name: tsql-zagniezdzone-komentarze-blokowe
description: T-SQL zagnieżdża komentarze blokowe — „Scripts/*.sql” w komentarzu nagłówka wywala „Missing end comment mark”; Spark pisze to odruchowo
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 7631eb59-f1c1-48de-94c2-89c41e8d26c9
  modified: 2026-09-20T08:52:33.330Z
---

Spark w dwóch seedach z rzędu (2026-09-19, Script950003 i Script950005) wpisał w komentarz
nagłówka literał `Scripts/*.sql` — `/*` otwiera w T-SQL ZAGNIEŻDŻONY komentarz blokowy, którego
nic nie zamyka; DbUp pada na całym batchu 0 („Missing end comment mark '*/'”, blok linii = pierwsze
`GO`), a `dotnet run --no-build` wykonuje STARY zasób osadzony w assembly — po edycji SQL zawsze
`dotnet build` przed ponowną migracją.

**Why:** `grep -c '/\*' == grep -c '\*/'` nie wykrywa problemu (liczby się zgadzają), a błąd
pojawia się dopiero przy wykonaniu.

**How to apply:** w każdym briefie BE z SQL dopisz zakaz sekwencji `/*` wewnątrz komentarzy
(pisz „wszystkie pliki Scripts”); przed migracją `grep -n '/\*' plik.sql | grep -v '^[0-9]*:/\*'`
(otwarcie nie na początku linii = podejrzane). Patrz [[spark-nie-zbuduje-dotnet-w-wsl]].
