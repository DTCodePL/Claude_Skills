// Sprawdzenia `expect`: fokus, widoczność i wymiary względem makiety.
import { describeTarget, toLocator } from '../locators.mjs';
import { inPage } from './in-page.mjs';
import { makeCheck, round } from './result.mjs';

const NOT_FOUND = 'nie znaleziono elementu';

/** Sprawdzenie, w którym funkcja z przeglądarki zwraca tekst problemu albo null dla pierwszego elementu Targetu. */
async function checkElement(kind, page, target, pageFunction) {
  const locator = toLocator(page, target).first();
  let problem = NOT_FOUND;
  if ((await locator.count()) > 0) problem = await locator.evaluate(inPage(pageFunction));
  return makeCheck(kind, describeTarget(target), problem ? [problem] : []);
}

function focusProblem(helpers, el) {
  const active = document.activeElement;
  if (active === null || active === document.body || active === document.documentElement) return 'fokus na body';
  if (active !== el && !el.contains(active)) return `fokus na ${helpers.describeElement(active)}`;
  return helpers.visibilityProblem(active);
}

export function checkFocus(page, target) {
  return checkElement('focus', page, target, focusProblem);
}

export function checkVisible(page, target) {
  return checkElement('visible', page, target, (helpers, el) => helpers.visibilityProblem(el));
}

/** Prostokąt elementu i rozmiar okna — dane, z których liczone są wszystkie wymiary. */
function readBox(el) {
  const rect = el.getBoundingClientRect();
  return {
    top: rect.top,
    left: rect.left,
    right: rect.right,
    bottom: rect.bottom,
    width: rect.width,
    height: rect.height,
    windowWidth: document.documentElement.clientWidth,
    windowHeight: document.documentElement.clientHeight,
  };
}

function readStyle(el, name) {
  return getComputedStyle(el).getPropertyValue(name).trim();
}

async function readBoxOfTarget(page, target) {
  const locator = toLocator(page, target).first();
  if ((await locator.count()) === 0) return null;
  return locator.evaluate(readBox);
}

/** Porównuje liczbę z oczekiwaną; zwraca tekst problemu albo `null`. */
function compareNumber(name, actual, expected, tolerance) {
  if (Math.abs(actual - expected) <= tolerance) return null;
  return `${name} ${round(actual)} (oczekiwane ${expected} ± ${tolerance})`;
}

async function measureItem(page, item) {
  const subject = describeTarget(item.target);
  const box = await readBoxOfTarget(page, item.target);
  if (box === null) return makeCheck('measure', subject, [NOT_FOUND]);

  const measured = {
    width: box.width,
    height: box.height,
    top: box.top,
    left: box.left,
    right: box.windowWidth - box.right,
    bottom: box.windowHeight - box.bottom,
  };
  const problems = [];
  for (const [name, actual] of Object.entries(measured)) {
    if (item[name] === undefined) continue;
    problems.push(compareNumber(name, actual, item[name], item.tolerance));
  }

  const gaps = [
    ['gapBelow', item.gapBelow, (other) => other.top - box.bottom],
    ['gapRight', item.gapRight, (other) => other.left - box.right],
  ];
  for (const [name, gap, distance] of gaps) {
    if (gap === undefined) continue;
    const other = await readBoxOfTarget(page, gap.to);
    if (other === null) problems.push(`${name}: ${NOT_FOUND} ${describeTarget(gap.to)}`);
    else problems.push(compareNumber(name, distance(other), gap.px, item.tolerance));
  }

  for (const [name, expected] of Object.entries(item.style ?? {})) {
    const actual = await toLocator(page, item.target).first().evaluate(readStyle, name);
    if (actual !== expected.trim()) problems.push(`style ${name}: "${actual}" (oczekiwane "${expected.trim()}")`);
  }
  return makeCheck('measure', subject, problems.filter(Boolean));
}

/** Pozycje z `viewports` bez bieżącego viewportu są pomijane i nie trafiają do raportu. */
export async function checkMeasure(page, items, viewportName) {
  const checks = [];
  for (const item of items) {
    if (item.viewports !== undefined && !item.viewports.includes(viewportName)) continue;
    checks.push(await measureItem(page, item));
  }
  return checks;
}
