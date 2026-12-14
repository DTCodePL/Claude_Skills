// Przebieg klawiaturą: kolejne Tab (i opcjonalnie Shift+Tab) z kontrolą, czy fokus jest widoczny
// i nie ucieka z okna dialogowego.
import { inPage } from './in-page.mjs';
import { makeCheck } from './result.mjs';

// Rejestr odwiedzonych elementów żyje w stronie (element nie przechodzi przez granicę protokołu), pod kluczem spoza kodu strony.
const REGISTRY_KEY = 'browser-check.focus-pass';

function findDialog() {
  const dialogs = [...document.querySelectorAll('[role="dialog"][aria-modal="true"], dialog[open]')];
  return dialogs.filter((dialog) => dialog.checkVisibility({ visibilityProperty: true })).at(-1) ?? null;
}

/** Odczyt fokusu po jednym naciśnięciu klawisza. `newPass` zaczyna nowy zbiór odwiedzonych elementów. */
function readFocus(helpers, { dialog, newPass, registryKey }) {
  if (newPass) window[Symbol.for(registryKey)] = new Set();
  const visited = window[Symbol.for(registryKey)];
  const active = document.activeElement;

  if (active === null || active === document.body || active === document.documentElement) return { boundary: true };
  if (visited.has(active)) return { revisit: true };
  visited.add(active);

  const stops = visited.size;
  if (dialog !== null && !dialog.contains(active)) return { stops, problem: `fokus poza oknem dialogowym: ${helpers.describeElement(active)}` };
  const reason = helpers.visibilityProblem(active);
  if (reason) return { stops, problem: `fokus niewidoczny: ${helpers.describeElement(active)}: ${reason}` };
  return { stops, problem: null };
}

/** Jeden przebieg (`dialog`: JSHandle okna dialogowego albo uchwyt na null): do `maxTabs` naciśnięć `key`. Zwraca problemy, liczbę różnych elementów i czy był pełny obieg. */
async function walk(page, dialog, key, { maxTabs, settleMs }) {
  const hasDialog = dialog.asElement() !== null;
  const problems = [];
  let stops = 0;
  let boundariesInRow = 0;
  let escapeReported = false;

  for (let press = 1; press <= maxTabs; press++) {
    await page.keyboard.press(key);
    await page.waitForTimeout(settleMs);
    const focus = await page.evaluate(inPage(readFocus), { dialog, newPass: press === 1, registryKey: REGISTRY_KEY });

    if (focus.revisit) return { problems, stops, completed: true };

    if (focus.boundary) {
      boundariesInRow++;
      if (hasDialog && !escapeReported) {
        problems.push(`fokus wyszedł z okna dialogowego (${key} ${press})`);
        escapeReported = true;
      }
      // Dwie granice z rzędu: na stronie nie ma nic, co przyjmuje fokus.
      if (!hasDialog && boundariesInRow === 2) return { problems, stops, completed: true };
      continue;
    }

    boundariesInRow = 0;
    stops = focus.stops;
    if (focus.problem) problems.push(`${focus.problem} (${key} ${press})`);
  }
  return { problems, stops, completed: false };
}

/** Zwraca `{ check, warnings }`: pozycję raportu i ostrzeżenia o przebiegach bez pełnego obiegu. */
export async function checkKeyboard(page, options) {
  const dialog = await page.evaluateHandle(findDialog);
  const problems = [];
  const warnings = [];
  let stops = 0;
  const keys = options.reverse ? ['Tab', 'Shift+Tab'] : ['Tab'];

  try {
    for (const key of keys) {
      const result = await walk(page, dialog, key, options);
      problems.push(...result.problems);
      if (key === 'Tab') stops = result.stops;
      if (!result.completed) warnings.push(`keyboard: ${options.maxTabs} × ${key} bez pełnego obiegu`);
    }
  } finally {
    await dialog.dispose().catch(() => {});
    await page.evaluate((key) => delete window[Symbol.for(key)], REGISTRY_KEY).catch(() => {});
  }
  return { check: makeCheck('keyboard', keys.join(' + '), problems, { stops }), warnings };
}
