// Kod wykonywany w przeglądarce, wspólny dla sprawdzeń: opis elementu i algorytm "widoczny i niezasłonięty".

/**
 * Funkcje przekazane do `evaluate` są serializowane i nie widzą zakresu modułu, więc `inPage(main)` dołącza do `main`
 * pomocników (pierwszy argument; dalej element i argument jak w Playwrighcie). Ciało powstaje z tekstu, bo `evaluate(tekst)`
 * nie wywołuje funkcji z argumentami; do tekstu trafia tylko kod narzędzia, nigdy dane ze scenariusza ani ze strony.
 */
export function inPage(main) {
  return new Function('...args', `const helpers = (${pageHelpers})(); return (${main})(helpers, ...args);`);
}

// Ta funkcja działa w przeglądarce: nie wolno jej używać niczego spoza własnego ciała.
function pageHelpers() {
  const WINDOW_TOLERANCE_PX = 0.5;
  const MAX_NAME_LENGTH = 40;

  function round(value) {
    return Math.round(value * 10) / 10;
  }

  /** Np. `button#save.primary "Zapisz"`: tag, id, pierwsza klasa i nazwa (aria-label albo początek tekstu). */
  function describeElement(el) {
    let text = el.tagName.toLowerCase();
    if (el.id) text += `#${el.id}`;
    if (el.classList.length > 0) text += `.${el.classList[0]}`;
    const name = el.getAttribute('aria-label') || (el.textContent ?? '').replace(/\s+/g, ' ').trim().slice(0, MAX_NAME_LENGTH);
    if (name) text += ` "${name}"`;
    return text;
  }

  function outsideWindowProblem(rect) {
    const width = document.documentElement.clientWidth;
    const height = document.documentElement.clientHeight;
    const reasons = [];
    if (rect.left < -WINDOW_TOLERANCE_PX) reasons.push(`left ${round(rect.left)} < 0`);
    if (rect.top < -WINDOW_TOLERANCE_PX) reasons.push(`top ${round(rect.top)} < 0`);
    if (rect.right > width + WINDOW_TOLERANCE_PX) reasons.push(`right ${round(rect.right)} > ${width}`);
    if (rect.bottom > height + WINDOW_TOLERANCE_PX) reasons.push(`bottom ${round(rect.bottom)} > ${height}`);
    return reasons.length > 0 ? `poza oknem: ${reasons.join(', ')}` : null;
  }

  /**
   * Środek i punkty w 25% i 75% szerokości i wysokości. Brzegi i narożniki są pomijane celowo: zaokrąglony róg
   * (`border-radius`) przepuszcza trafienie do elementu pod spodem, a pudełka sąsiadów bywają o kilka pikseli większe niż tekst.
   */
  function samplePoints(rect) {
    const fractions = [[0.5, 0.5], [0.25, 0.25], [0.75, 0.25], [0.25, 0.75], [0.75, 0.75]];
    return fractions.map(([x, y]) => [rect.left + rect.width * x, rect.top + rect.height * y]);
  }

  /**
   * Tekst problemu albo `null`, gdy element jest w oknie, ma rozmiar i żaden punkt nie jest zasłonięty. Tekst złamany
   * na kilka linii ma osobne prostokąty i każdy jest sprawdzany osobno, bo wspólny prostokąt obejmuje też cudzą treść obok.
   */
  function visibilityProblem(el) {
    const rect = el.getBoundingClientRect();
    if (rect.width === 0 || rect.height === 0) return 'element ma zerowy rozmiar';
    const fragments = Array.from(el.getClientRects()).filter((fragment) => fragment.width > 0 && fragment.height > 0);
    // Jeden fragment to zwykły element: sprawdzany jest wspólny prostokąt jak dotąd.
    const boxes = fragments.length > 1 ? fragments : [rect];
    for (const box of boxes) {
      const outside = outsideWindowProblem(box);
      if (outside) return outside;
      for (const [x, y] of samplePoints(box)) {
        const hit = document.elementFromPoint(x, y);
        // Punkt tuż za krawędzią okna (w granicach tolerancji) nie trafia w żaden element — nie jest to zasłonięcie.
        if (hit === null) continue;
        if (!el.contains(hit) && !hit.contains(el)) return `zasłonięty przez ${describeElement(hit)}`;
      }
    }
    return null;
  }

  return { round, describeElement, visibilityProblem };
}
