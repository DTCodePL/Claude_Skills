// Wspólne ustawienia scenariuszy kontraktu: jeden motyw, krótka pauza, Chrome bez okna.
export const VIEWPORTY = [
  { name: 'mobile', width: 360, height: 560 },
  { name: 'desktop', width: 1280, height: 720 },
];

export function zbudujScenariusz({ baseUrl, matrix, viewports = VIEWPORTY, dodatkowe = {} }) {
  return {
    baseUrl,
    timeoutMs: 240000,
    settleMs: 100,
    browser: { channel: 'chrome', headless: true },
    themes: ['light'],
    viewports,
    matrix,
    ...dodatkowe,
  };
}

// Każda strona atrapy ma nagłówek h1, więc czekamy na niego; pola trasy idą obok.
export function trasa(nazwa, sciezka, pola = {}) {
  return { name: nazwa, path: sciezka, waitFor: { css: 'h1' }, ...pola };
}
