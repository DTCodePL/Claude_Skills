---
name: nazwy-zmiennych-kontenera
description: "Listing env var NAMES of a Docker container on Mikrus — never printenv|cut, use docker inspect with split template"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cefddfdc-b280-44e7-b455-ba90d37ce00d
  modified: 2026-12-01T11:49:59.759Z
---

To list only the names of a container's environment variables, use
`docker inspect <c> -f '{{range .Config.Env}}{{index (split . "=") 0}}{{println}}{{end}}'`.
Never `printenv | cut -d= -f1` or `.Config.Env | cut`: lines of a multi-line value (PEM keys) have no `=` and are printed whole.

**Why:** 2026-12-01 such a command on `zebranibe-preprod` leaked 3 lines of the Apple sign-in private key into the session; the owner was told to rotate it.

**How to apply:** any server-side read where only names are needed; copy secret values only into shell variables and files on the server, never to output. Related: [[lokalne-runnery-github]].
