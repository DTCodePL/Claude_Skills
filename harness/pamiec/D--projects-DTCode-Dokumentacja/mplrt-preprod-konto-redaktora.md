---
name: mplrt-preprod-konto-redaktora
description: "Where the MPLRT pre-prod editor account credentials live (file path only, never the password itself)"
metadata:
  node_type: memory
  type: reference
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-01T14:49:31.782Z
---

Damian's editor account on MPLRT pre-prod (https://pre.mplrt.eu/panel) was activated on 2026-12-01. Login and password are in `C:\Users\Damian\.claude\sekrety\mplrt-preprod-redaktor.env` (`MPLRT_PREPROD_EMAIL`, `MPLRT_PREPROD_PASSWORD`; ACL: Damian only).

**Why:** Damian wants me to check pre-prod myself through Playwright ("żebyś mógł sprawdzać przez PW"), logged in, without asking him.

**How to apply:** load the file into env vars in PowerShell (`Get-Content … | % { $n,$v = $_ -split '=',2; Set-Item "Env:$n" $v }`), run `browser-check` with a scenario whose `login` uses `${env:MPLRT_PREPROD_EMAIL}` / `${env:MPLRT_PREPROD_PASSWORD}` (it masks them), then `Remove-Item Env:\MPLRT_PREPROD_*`. Working login block (2026-12-01): `url /panel/logowanie`, fields label „E-mail” and `{target:{label:"Hasło",exact:true}}`, submit button „Zaloguj się”, `successUrl "**/panel"`; start heading „Co chcesz zmienić?”. If the home Pi-hole returns the old SEOHOST address (188.210.221.221, cert `*.seohost.pl`), that is the local network, not the server. Never copy the password into briefs, QA Sphere cases, repos, ADO or chat output; external workers get it only as an environment variable when a brief really needs a login. Piotr has his own invitation. Related: [[lokalne-runnery-github]]
