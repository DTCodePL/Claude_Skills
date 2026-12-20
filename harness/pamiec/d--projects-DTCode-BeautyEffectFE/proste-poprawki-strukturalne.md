---
name: proste-poprawki-strukturalne
description: For visual glitches prefer a simple structural fix (move/overlap an element) over long numeric investigation of rendering
metadata:
  node_type: memory
  type: feedback
  originSessionId: 401e7a1a-e422-44de-9143-960655cc44fb
  modified: 2026-10-11T12:42:04.157Z
---

For a visual glitch, look first for a simple structural fix in the layout (which element owns which background, what overlaps what) before measuring pixels, fitting blur profiles or emulating gradients.

**Why:** on 2026-10-11 (BeautyEffect home hero, gradient breaking in the bottom corners) I spent a long time measuring blob profiles and blur contours; the user said „twoje fixy nie zadziałały” and pointed out the real cause: the offer band's arch corners showed the page background. Their fix — let the arch overlap the end of the previous section so the corners show its gradient — was one SCSS mixin.

**How to apply:** start a visual bug by inspecting the box structure in devtools terms (whose background shows through, transparent corners, clipping boxes), and propose the structural fix first; keep numeric measurement as the second step, only if the structure is right.
