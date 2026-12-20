---
name: ado-mcp-niedostepny-w-claude-code
description: Naprawione i POTWIERDZONE 2026-08-29 w nowej sesji — PERSONAL_ACCESS_TOKEN musi być base64(":"+PAT), nie surowy PAT. core_list_projects zwraca 200 z pełną listą projektów.
metadata:
  node_type: memory
  type: reference
  originSessionId: 9bda1d95-2934-4c18-9f82-74db730885e6
  modified: 2026-11-02T11:19:57.270Z
---

**POTWIERDZONE w nowej sesji 2026-08-29:** `mcp__azure-devops__core_list_projects` zwrócił `200` z listą 4 projektów (DTCode, TachoPing, Zebrani.pl, UstawoŻerca). Naprawa base64(":"+PAT) opisana niżej działa — MCP azure-devops jest w pełni sprawny, można z niego normalnie korzystać bez fallbacku przez REST.

**Prawdziwa przyczyna znaleziona 2026-08-29, czytając źródło pakietu `@azure-devops/mcp@2.9.0`** (`node_modules` po `npx`, ścieżka jak `.../_npx/<hash>/node_modules/@azure-devops/mcp/dist/{auth,index}.js`) — wcześniejsze "naprawy" tego dnia strzelały na ślepo i były błędne w obie strony:

- `auth.js` (typ `pat`) czyta `process.env.PERSONAL_ACCESS_TOKEN` i **zwraca go jako gotowy blob base64** bez własnego kodowania (komentarz w kodzie: "Return base64 value as-is — caller uses it directly as the Basic auth credential").
- `index.js:63` robi `Buffer.from(accessToken, "base64").toString("utf8").split(":").slice(1).join(":")` i wynik podaje do `getPersonalAccessTokenHandler(...)`, który sam dokleja `":"` i sam koduje base64 do właściwego nagłówka `Authorization: Basic`.

Efekt: `PERSONAL_ACCESS_TOKEN` w env **musi być** `base64(":" + PAT)` — dokładnie tym samym blobem, którego używa się w ręcznym REST (`Authorization: Basic base64(":"+PAT)`), NIE:
- surowym/zdekodowanym PAT (poprzednia "druga naprawa" tego dnia — **błędna**, właśnie stąd 401 mimo "poprawnie zdekodowanego" tokenu),
- ani samym `base64(PAT)` bez wiodącego dwukropka.

Policz go tak (bash):
```
B64=$(printf ":%s" "$PAT" | base64 -w0)
claude mcp remove azure-devops -s user
claude mcp add azure-devops -s user --env PERSONAL_ACCESS_TOKEN="$B64" --env NODE_OPTIONS="--use-system-ca" -- npx -y @azure-devops/mcp dtcode --authentication pat
```

**Status na koniec sesji 2026-08-29 (bieżąca naprawa):** `.claude.json` zaktualizowany z poprawnym blobem. **Nieprzetestowane w nowej sesji** — podproces stdio bieżącej sesji wystartował ze STARYM (błędnym, surowym-PAT) env przed tą naprawą i nadal zwracał `401` po zapisie configu (patrz pułapka niżej). Pierwsza rzecz do zrobienia w kolejnej nowej sesji: wywołać `mcp__azure-devops__core_list_projects` i potwierdzić `200`. Jeśli nadal `401` mimo faktycznie nowej sesji — dopiero wtedy podejrzewać wygasły/unieważniony PAT (zweryfikuj przez REST v7.1 poniżej) i wygenerować nowy.

**Pułapka do pamiętania — nie zmienia się:** dodanie/naprawienie serwera w trakcie sesji NIE odświeża tej sesji — ani listy narzędzi (`ToolSearch` jej nie widzi), ani samego połączenia (podproces stdio wystartował ze STARYM env i żyje do końca sesji). Reload okna VS Code NIE wystarcza — to nie ubija procesu sesji Claude Code ani podprocesu `npx @azure-devops/mcp`. Trzeba realnie zamknąć konwersację i zacząć nową.

**`claude mcp get azure-devops` pokazujące ✔ Connected nic nie dowodzi** — potwierdza tylko, że proces stdio wystartował, nie że PAT (czy jego kodowanie) jest poprawne wobec API ADO.

Fallback przez REST v7.1 (zawsze działa, niezależnie od stanu MCP/sesji; 2026-11-02 MCP padł na CONNECT_TIMEOUT, a REST z blobem odczytanym w Pythonie z `~/.claude.json` → `mcpServers.azure-devops.env.PERSONAL_ACCESS_TOKEN` działał bez wypisywania tokenu):

PAT: sprawdź `claude mcp get azure-devops` (env `PERSONAL_ACCESS_TOKEN`, teraz poprawnie base64) albo `claude_desktop_config.json` (Claude Desktop, `C:\Users\Damian\AppData\Local\Packages\Claude_pzs8sxrjxfjjc\LocalCache\Roaming\Claude\claude_desktop_config.json`, ten sam PAT tak samo zakodowany pod `mcpServers.azure-devops.env.PERSONAL_ACCESS_TOKEN`). Nagłówek: `Authorization: Basic <ten blob wprost>` (jeśli masz surowy PAT zamiast blobu, policz `base64(":"+PAT)` najpierw).

```
curl -s -o /dev/null -w "HTTP %{http_code}\n" -H "Authorization: Basic <blob>" "https://dev.azure.com/DTCode/_apis/projects?api-version=7.1"
```

Co działa i było sprawdzone 2026-08-27:

- WIQL: `POST /_apis/wit/wiql?api-version=7.1`
- utworzenie: `POST /_apis/wit/workitems/$Task?api-version=7.1`, `Content-Type: application/json-patch+json`, ciało to tablica operacji
- **rodzic w tym samym wywołaniu** — operacja `add` na `/relations/-` z `{"rel":"System.LinkTypes.Hierarchy-Reverse","url":"<url rodzica>"}`. Nie ma potrzeby dwóch kroków, jak w MCP
- **opis w tym samym wywołaniu też działa** — ograniczenie „nie przekazuj opisu przy tworzeniu" z opisu skilla dotyczy MCP, nie REST-a
- załącznik: `POST /_apis/wit/attachments?fileName=<nazwa>&api-version=7.1` z bajtami; zwrócony URL wstawiasz wprost w `src`

Odpowiedź `203` (strona logowania) albo `401` **z REST-a** = PAT faktycznie wygasł — zgłoś, nie kombinuj. (`401` z samego MCP, gdy REST daje `200`, to config/sesja — patrz wyżej, nie token.)

**Pulapka spoza ADO, ktora tu bije najczesciej:** nie trzymaj tresci HTML w recznie pisanym JSON. Cudzyslow drukarski otwarty znakiem otwierajacym i zamkniety prostym `"` konczy lancuch JSON w srodku wartosci, a parser wskazuje zupelnie inne miejsce niz literowka. Pisz kazdy opis do osobnego pliku `.html` i czytaj go z `-Encoding UTF8`.

Zobacz [[ado-zadanie-musi-byc-samowystarczalne]] i [[rownolegle-sesje-w-jednym-repozytorium]].

**Ręczny REST (2026-11-02):** ścieżka z skilla `azure-devops-zebrani` (`...\Claude_pzs8sxrjxfjjc\...\claude_desktop_config.json`) NIE istnieje. Token bierz z `~/.claude.json` › `mcpServers.azure-devops.env.PERSONAL_ACCESS_TOKEN` i wstaw do nagłówka **bez kodowania**: `Authorization: Basic <wartość>`. Kodowanie jeszcze raz daje `203` (strona logowania, nie JSON). Użyte do podmiany fragmentów długiego opisu PBI (#1756) skryptem z testem `/rev` — bezpieczniej niż przepisywać cały HTML z obrazami w wywołaniu MCP.

**Załączniki — 2026-11-03 (Bugi #2686/#2689/#2559): błąd, który kosztował zrzuty.** Zakodowałem wartość z `~/.claude.json` drugi raz (`base64(":"+wartość)`) → `401 TF400813` na `POST /_apis/wit/attachments`; uznałem kanał za martwy, a potem usunąłem `_robocze` ze zrzutami BEFORE/AFTER — przepadły. `az` nie jest drogą: `az devops invoke` pada wewnętrznie (`'type'`), token AAD z `az account get-access-token` dostaje `403` (konto spoza organizacji). Zasada: załączniki do ADO wysyłaj REST-em z wartością wprost (`-InFile`, `application/octet-stream`, potem PATCH `/relations/-` z `rel: AttachedFile`) **przed** sprzątaniem katalogów roboczych. Narzędzie MCP `wit_work_item_attachment_upload` przyjmuje tylko base64 w argumencie — dla PNG 25–110 KB to za drogo dla kontekstu architekta.
