---
name: figma-description-tylko-na-komponentach
description: W Figmie `description` mają tylko komponenty; notatki do zwykłej ramki idą w `annotations`. `resetOverrides()` zdejmuje też warianty
metadata:
  type: reference
---

- `node.description` istnieje tylko na COMPONENT / COMPONENT_SET. Notatkę projektanta przeniesioną z płótna na zwykłą ramkę ekranu zapisuje się w `annotations` (`[{ label: '…' }]`). Ustalone przy porządkach P-15 (PBI #3891, 21.12.2026).
- `instance.resetOverrides()` na `Toggle-Select` zdjęło nie tylko nadpisane kolory, ale też wybrane warianty segmentów (który jest Active). Po resecie trzeba ustawić warianty ponownie albo zdejmować pojedyncze nadpisania.

Pokrewne: [[figma-no-label-above-frame]], [[figma-description-entity-escaping]].
