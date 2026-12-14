// Sprawdzenie rozmiaru celów dotyku: widoczne elementy interaktywne mniejsze niż `min` px.
import { toLocator } from '../locators.mjs';
import { inPage } from './in-page.mjs';
import { makeCheck } from './result.mjs';

const MAX_PROBLEMS = 20;
const INTERACTIVE_SELECTOR = [
  'a[href]', 'button', 'input:not([type="hidden"])', 'select', 'textarea', 'summary',
  '[role="button"]', '[role="link"]', '[role="tab"]', '[role="option"]', '[role="switch"]', '[role="checkbox"]',
  '[role="radio"]', '[role="menuitem"]', '[role="slider"]', '[tabindex]:not([tabindex="-1"])',
].join(', ');

/**
 * Zwraca wszystkie problemy; przycięcie do `MAX_PROBLEMS` robi wywołujący. Element z za małym prostokątem dostaje drugą
 * szansę: jego pole klikalne bywa powiększone pseudo-elementem, którego `getBoundingClientRect` nie widzi. Dlatego sprawdzamy,
 * czy punkty oddalone od środka o pół `min` (minus 1 px) nadal trafiają w element — tylko w osi, w której prostokąt jest za mały.
 * Sprawdzenie przewija stronę, więc na końcu przywraca przewinięcie okna.
 */
function findSmallTargets(helpers, { min, excluded, selector }) {
  const TOLERANCE_PX = 0.5;
  const originalScroll = { left: window.scrollX, top: window.scrollY };

  // Pole wewnątrz `<label>` przełącza się także kliknięciem w etykietę, więc polem klikalnym jest cała etykieta.
  function clickTarget(el) {
    return [...(el.labels ?? [])].find((label) => label.contains(el)) ?? el;
  }

  function clickAreaIsLargeEnough(target, tooNarrow, tooShort) {
    target.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
    const rect = target.getBoundingClientRect();
    const centerX = rect.left + rect.width / 2;
    const centerY = rect.top + rect.height / 2;
    const reach = min / 2 - 1;
    const points = [];
    if (tooNarrow) points.push([centerX - reach, centerY], [centerX + reach, centerY]);
    if (tooShort) points.push([centerX, centerY - reach], [centerX, centerY + reach]);
    return points.every(([x, y]) => {
      const hit = document.elementFromPoint(x, y);
      return hit !== null && (hit === target || target.contains(hit));
    });
  }

  const problems = [];
  try {
    for (const el of document.querySelectorAll(selector)) {
      if (!el.checkVisibility({ visibilityProperty: true })) continue;
      const rect = el.getBoundingClientRect();
      // Elementy o rozmiarze 1 px to zwykle ukryte odnośniki "przejdź do treści".
      if (rect.width <= 1 || rect.height <= 1) continue;
      if (el.matches(':disabled') || el.getAttribute('aria-disabled') === 'true') continue;
      // Odnośnik wewnątrz tekstu jest zwolniony z minimalnego rozmiaru (WCAG 2.5.8).
      if (getComputedStyle(el).display === 'inline') continue;
      if (excluded.some((area) => area === el || area.contains(el))) continue;

      const target = clickTarget(el);
      const area = target.getBoundingClientRect();
      const tooNarrow = area.width < min - TOLERANCE_PX;
      const tooShort = area.height < min - TOLERANCE_PX;
      if (!tooNarrow && !tooShort) continue;
      if (clickAreaIsLargeEnough(target, tooNarrow, tooShort)) continue;
      const size = `${helpers.round(area.width)} × ${helpers.round(area.height)} px (min ${min})`;
      problems.push(`${helpers.describeElement(el)}: ${size}, pole klikalne mniejsze niż ${min} px`);
    }
  } finally {
    window.scrollTo({ ...originalScroll, behavior: 'instant' });
  }
  return problems;
}

export async function checkTargetSize(page, { min, exclude }) {
  const excluded = [];
  for (const target of exclude) excluded.push(...(await toLocator(page, target).elementHandles()));

  let found;
  try {
    found = await page.evaluate(inPage(findSmallTargets), { min, excluded, selector: INTERACTIVE_SELECTOR });
  } finally {
    await Promise.all(excluded.map((handle) => handle.dispose().catch(() => {})));
  }

  const problems = found.slice(0, MAX_PROBLEMS);
  if (found.length > MAX_PROBLEMS) problems.push(`… i jeszcze ${found.length - MAX_PROBLEMS}`);
  return makeCheck('targetSize', `min ${min} px`, problems);
}
