// Sprawdzenia stanu strony: przed zrzutem ekranu (expect, motion) i po nim (targetSize, które przewija stronę).
import { checkFocus, checkMeasure, checkVisible } from './geometry.mjs';
import { checkMotion } from './motion.mjs';
import { checkTargetSize } from './target-size.mjs';

/** Zwraca tablicę pozycji `checks` dla trasy w danym viewporcie (pustą, gdy trasa nic nie zamawia). */
export async function runChecksBeforeScreenshot({ page, scenario, route, viewport }) {
  const checks = [];
  const expected = route.expect ?? {};
  if (expected.focus) checks.push(await checkFocus(page, expected.focus));
  for (const target of expected.visible ?? []) checks.push(await checkVisible(page, target));
  if (expected.measure) checks.push(...(await checkMeasure(page, expected.measure, viewport.name)));
  if (route.motion) checks.push(await checkMotion(page));
  return checks;
}

/** Zwraca tablicę z pozycją `targetSize` albo pustą, gdy sprawdzenie nie dotyczy tej trasy i viewportu. */
export async function runChecksAfterScreenshot({ page, scenario, route, viewport }) {
  const targetSize = scenario.targetSize;
  if (!targetSize || route.targetSize === false || !targetSize.viewports.includes(viewport.name)) return [];
  return [await checkTargetSize(page, targetSize)];
}
