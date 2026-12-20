---
name: powershell-tostring-format-daty-zalezy-od-kultury
description: W PowerShell `$date.ToString('yyyy/MM/dd')` w kulturze pl-PL daje `2026.09.21` — `/` to separator zależny od kultury; ścieżki budowane z daty cicho nie istnieją
metadata:
  type: feedback
---

`[datetime]::Now.ToString('yyyy/MM/dd')` pod polską kulturą zwraca `2026.09.21`,
bo `/` w formacie .NET oznacza „separator daty bieżącej kultury”, nie literalny
ukośnik. `Test-Path` na tak zbudowanej ścieżce zwraca `False` mimo istniejącego
pliku (smoke test raportu tokenów, 2026-09-21). `'yyyy\MM\dd'` działa tylko
dlatego, że `\` jest escape'owany.

**Why:** przez ten błąd instrukcja testowa raportowała brak katalogu sesji muse,
którego szukało się poprawną datą — fałszywy FAIL narzędzia, które działało.

**How to apply:** w PowerShell zawsze
`ToString('yyyy/MM/dd', [Globalization.CultureInfo]::InvariantCulture)` albo
`-f` z `[cultureinfo]::InvariantCulture`; w Pythonie `strftime` nie ma tego
problemu. Zob. [[zuzycie-tokenow-trzech-silnikow-na-dysku]].
