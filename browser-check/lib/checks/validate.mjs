// Walidacja i normalizacja kluczy sprawdzeń: `targetSize` na najwyższym poziomie oraz
// `network`, `motion`, `expect`, `keyboard` i `targetSize: false` w pozycjach `matrix[]`.
import { checkKeys, checkTarget, fail, isObject } from '../validation.mjs';

export const ROUTE_CHECK_KEYS = ['network', 'motion', 'expect', 'keyboard', 'targetSize'];

const TARGET_SIZE_KEYS = ['min', 'viewports', 'exclude'];
const NETWORK_KEYS = ['url', 'respond', 'delayMs', 'times'];
const EXPECT_KEYS = ['focus', 'visible', 'measure'];
const MEASURE_KEYS = ['target', 'viewports', 'tolerance', 'width', 'height', 'top', 'left', 'right', 'bottom', 'gapBelow', 'gapRight', 'style'];
const MEASURE_SIZE_KEYS = ['width', 'height', 'top', 'left', 'right', 'bottom', 'gapBelow', 'gapRight', 'style'];
const GAP_KEYS = ['to', 'px'];
const KEYBOARD_KEYS = ['maxTabs', 'reverse', 'settleMs'];

const DEFAULT_TOLERANCE_PX = 1;
const DEFAULT_KEYBOARD = { maxTabs: 60, reverse: false, settleMs: 150 };

function isFiniteNumber(value) {
  return typeof value === 'number' && Number.isFinite(value);
}

function checkInteger(value, where, min, max = Infinity) {
  if (!Number.isInteger(value) || value < min || value > max) {
    const range = max === Infinity ? `>= ${min}` : `od ${min} do ${max}`;
    fail(where, `musi być liczbą całkowitą ${range}`);
  }
}

function checkNonEmptyArray(value, where) {
  if (!Array.isArray(value) || value.length === 0) fail(where, 'musi być niepustą tablicą');
}

function checkViewportNames(value, where, viewports) {
  checkNonEmptyArray(value, where);
  value.forEach((name, index) => {
    if (!viewports.some((viewport) => viewport.name === name)) fail(`${where}[${index}]`, `nie ma takiego viewportu: ${JSON.stringify(name)}`);
  });
}

/** Klucz `targetSize` na najwyższym poziomie scenariusza. Zwraca `null`, gdy go nie ma. */
export function normalizeTargetSize(raw, viewports) {
  if (raw === undefined) return null;
  if (!isObject(raw)) fail('targetSize', 'musi być obiektem');
  checkKeys(raw, TARGET_SIZE_KEYS, 'targetSize');
  if (!isFiniteNumber(raw.min) || raw.min <= 0) fail('targetSize.min', 'wymagane, liczba > 0 (px)');
  if (raw.viewports === undefined) fail('targetSize.viewports', 'wymagane');
  checkViewportNames(raw.viewports, 'targetSize.viewports', viewports);
  if (raw.exclude !== undefined) {
    checkNonEmptyArray(raw.exclude, 'targetSize.exclude');
    raw.exclude.forEach((target, index) => checkTarget(target, `targetSize.exclude[${index}]`));
  }
  return { min: raw.min, viewports: raw.viewports, exclude: raw.exclude ?? [] };
}

function checkNetworkStub(stub, where) {
  if (!isObject(stub)) fail(where, 'musi być obiektem');
  checkKeys(stub, NETWORK_KEYS, where);
  if (typeof stub.url !== 'string' || stub.url === '') fail(`${where}.url`, 'wymagane, niepusty glob');
  const hasRespond = stub.respond !== undefined;
  const hasDelay = stub.delayMs !== undefined;
  if (hasRespond === hasDelay) fail(where, 'podaj dokładnie jedno z: "respond", "delayMs"');
  if (stub.respond !== undefined && stub.respond !== 'abort' && stub.respond !== 'hang') {
    if (typeof stub.respond !== 'number') fail(`${where}.respond`, 'dozwolone: "abort", "hang" albo kod HTTP 100-599');
    checkInteger(stub.respond, `${where}.respond`, 100, 599);
  }
  if (stub.delayMs !== undefined) checkInteger(stub.delayMs, `${where}.delayMs`, 1);
  if (stub.times !== undefined) checkInteger(stub.times, `${where}.times`, 1);
}

function checkGap(gap, where) {
  if (!isObject(gap)) fail(where, 'musi być obiektem {to, px}');
  checkKeys(gap, GAP_KEYS, where);
  if (gap.to === undefined) fail(`${where}.to`, 'wymagane');
  checkTarget(gap.to, `${where}.to`);
  if (!isFiniteNumber(gap.px)) fail(`${where}.px`, 'wymagane, liczba');
}

function normalizeMeasureItem(item, where, viewports) {
  if (!isObject(item)) fail(where, 'musi być obiektem');
  checkKeys(item, MEASURE_KEYS, where);
  if (item.target === undefined) fail(`${where}.target`, 'wymagane');
  checkTarget(item.target, `${where}.target`);
  if (item.viewports !== undefined) checkViewportNames(item.viewports, `${where}.viewports`, viewports);
  if (item.tolerance !== undefined && (!isFiniteNumber(item.tolerance) || item.tolerance < 0)) {
    fail(`${where}.tolerance`, 'musi być liczbą >= 0');
  }
  if (!MEASURE_SIZE_KEYS.some((key) => item[key] !== undefined)) {
    fail(where, `podaj co najmniej jedno z: ${MEASURE_SIZE_KEYS.join(', ')}`);
  }
  for (const key of ['width', 'height']) {
    if (item[key] !== undefined && (!isFiniteNumber(item[key]) || item[key] < 0)) fail(`${where}.${key}`, 'musi być liczbą >= 0');
  }
  for (const key of ['top', 'left', 'right', 'bottom']) {
    if (item[key] !== undefined && !isFiniteNumber(item[key])) fail(`${where}.${key}`, 'musi być liczbą');
  }
  if (item.gapBelow !== undefined) checkGap(item.gapBelow, `${where}.gapBelow`);
  if (item.gapRight !== undefined) checkGap(item.gapRight, `${where}.gapRight`);
  if (item.style !== undefined) {
    if (!isObject(item.style) || Object.keys(item.style).length === 0) fail(`${where}.style`, 'musi być niepustym obiektem {właściwość CSS: wartość}');
    for (const [name, value] of Object.entries(item.style)) {
      if (typeof value !== 'string') fail(`${where}.style.${name}`, 'oczekiwana wartość musi być łańcuchem');
    }
  }
  return { ...item, tolerance: item.tolerance ?? DEFAULT_TOLERANCE_PX };
}

function normalizeExpect(raw, where, viewports) {
  if (!isObject(raw)) fail(where, 'musi być obiektem');
  checkKeys(raw, EXPECT_KEYS, where);
  if (!EXPECT_KEYS.some((key) => raw[key] !== undefined)) fail(where, `podaj co najmniej jedno z: ${EXPECT_KEYS.join(', ')}`);
  const result = {};
  if (raw.focus !== undefined) {
    checkTarget(raw.focus, `${where}.focus`);
    result.focus = raw.focus;
  }
  if (raw.visible !== undefined) {
    checkNonEmptyArray(raw.visible, `${where}.visible`);
    raw.visible.forEach((target, index) => checkTarget(target, `${where}.visible[${index}]`));
    result.visible = raw.visible;
  }
  if (raw.measure !== undefined) {
    checkNonEmptyArray(raw.measure, `${where}.measure`);
    result.measure = raw.measure.map((item, index) => normalizeMeasureItem(item, `${where}.measure[${index}]`, viewports));
  }
  return result;
}

function normalizeKeyboard(raw, where) {
  if (raw === true) return { ...DEFAULT_KEYBOARD };
  if (!isObject(raw)) fail(where, 'musi być true albo obiektem {maxTabs, reverse, settleMs}');
  checkKeys(raw, KEYBOARD_KEYS, where);
  const keyboard = { ...DEFAULT_KEYBOARD, ...raw };
  checkInteger(keyboard.maxTabs, `${where}.maxTabs`, 1, 500);
  if (typeof keyboard.reverse !== 'boolean') fail(`${where}.reverse`, 'musi być true/false');
  checkInteger(keyboard.settleMs, `${where}.settleMs`, 0);
  return keyboard;
}

/** Klucze sprawdzeń jednej pozycji `matrix[]`; zwraca tylko te, które w niej występują (znormalizowane). */
export function normalizeRouteChecks(route, where, viewports) {
  const checks = {};
  if (route.network !== undefined) {
    checkNonEmptyArray(route.network, `${where}.network`);
    route.network.forEach((stub, index) => checkNetworkStub(stub, `${where}.network[${index}]`));
    checks.network = route.network;
  }
  if (route.motion !== undefined) {
    if (route.motion !== 'reduce') fail(`${where}.motion`, 'dozwolone wyłącznie "reduce"');
    checks.motion = route.motion;
  }
  if (route.expect !== undefined) checks.expect = normalizeExpect(route.expect, `${where}.expect`, viewports);
  if (route.keyboard !== undefined) checks.keyboard = normalizeKeyboard(route.keyboard, `${where}.keyboard`);
  if (route.targetSize !== undefined) {
    if (route.targetSize !== false) fail(`${where}.targetSize`, 'dozwolone wyłącznie false (wyłącza sprawdzenie z najwyższego poziomu)');
    checks.targetSize = false;
  }
  return checks;
}
