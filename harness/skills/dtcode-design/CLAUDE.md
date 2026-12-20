# DTCode Design System — project conventions

## Use PrimeNG components as-is — recolor only
Build **every** UI element from the PrimeNG Community library components (the Figma asset *"Primeng
Design system (Community)"* / PrimeNG in code). **Do not restyle, reshape, redraw, fork or override
them** — keep PrimeNG's anatomy, geometry, spacing, sizing and states exactly as shipped. The **only**
permitted customization is applying **DTCode brand colors** (the DTCode color theme). Never build
custom/alternative components or hand-tweak individual instances beyond color.

## Always design at two resolutions
Every artifact (mock, screen, slide, marketing frame, UI-kit view) is designed at **both**:
- **1280×720px** — full / desktop size
- **530×360px** — compact / small size

Produce and check the design at both dimensions, not just one.

## Always design in two color versions
Every artifact ships in **both** color themes:
- **Light** (default)
- **Dark** — add the `dt-dark` class on a wrapper / `<html>`

Never deliver a single theme only; show light and dark.
