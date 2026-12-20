---
name: project_dev_server_stale_new_files
description: Angular dev server may not pick up newly-created component files — silent stale bundle
metadata: 
  node_type: memory
  type: project
  originSessionId: 6713814c-424c-4f36-b3d3-5956d1de0aff
---

The Angular dev server (`npm start`, esbuild/@angular/build) sometimes does **NOT** pick up **newly-created** component files via HMR — it keeps serving the last good bundle.

**Symptom:** a freshly-added standalone component is absent from the rendered DOM (`document.querySelector('tp-x')` → 0 nodes) even though it is correctly imported and in the template, with **0 console errors**. `lint:fix` + `format` pass (the source is fine). Easy to misdiagnose as a code bug.

**Fix:** force a recompile so the watcher re-reads the new files — touch mtime of the new files **and** the files that import them, then re-check:
```powershell
(Get-Item $file).LastWriteTime = Get-Date   # per file
```
(or just restart `ng serve`). The esbuild request blocks until the rebuild finishes, so navigating right after the touch serves the fresh bundle.

**Debugging rule:** when a just-added component doesn't appear, verify the **served DOM via Playwright** (`querySelector` count + first-child tag) before re-reading the code — if the source has it but the DOM doesn't and console is clean, it's this stale-bundle issue, not the code. Confirmed 2026-06-08 (SettingsProfileCard header missing on desktop). See [[project_settings_page_layout]], [[project_tacho_ping]].
