---
name: ""
metadata: 
  node_type: memory
  originSessionId: 6652d863-f6f2-4406-92df-e016dd51bbf6
---

DONE (2026-07-05): design funkcji „Przeskanuj ponownie" (pełny re-skan aktu) odzwierciedlony w Figmie, plik UstawoŻerca (fileKey `NF2sMo5czLt2RCVpVHDDnb`), strona **62-263** ("Logged/JournalList").

- **Modal potwierdzenia** — frame **372:508** „Modal / Ponowny skan aktu" (klon delete-dialog **333:501**, ~x=1100/y=1241, pod modalem usuwania). Ostrzeżenie jak przy usuwaniu: lista skutków (pomysły/trafienia AI, tablica „Obiecujące", stan recenzji) + info o koszcie; przycisk potwierdzenia Danger „Przeskanuj ponownie".
- **Warianty menu** — frame „Akcje — warianty" **108-239** rozszerzony: w „Skan zakończony" (108:250) dodano item „Przeskanuj ponownie"; w „Skan zakończony błędem" (108:331) „Ponów skan"→„Przeskanuj ponownie"; dołożono 5. kolumnę „Skan odfiltrowany" (var 375:516, ikona filter-slash) z akcją „Przeskanuj ponownie".

Kod: [[ustawozerca-ai-pipeline-progress]] — FE `act-confirm-dialog` (wspólny dla delete+rescan), `ActAction.Rescan`, BE `RescanActCommand`/`ResetScanForRescanAsync`. Wzorzec analogiczny do [[pbi-1099-figma-delete-dialog-frame]]. Reguła: [[ux-changes-update-figma]].
