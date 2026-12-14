// Wspólne elementy walidacji scenariusza: błąd z nazwą klucza, ścisłe klucze, poprawność Targetu.
// Korzystają z nich `scenario.mjs` i `checks/validate.mjs`.
import { validateTarget } from './locators.mjs';

export class ScenarioError extends Error {
  constructor(message) {
    super(message);
    this.name = 'ScenarioError';
  }
}

export function fail(where, message) {
  throw new ScenarioError(`${where}: ${message}`);
}

export function isObject(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value);
}

/** Ścisłe klucze: nieznany klucz to błąd z jego pełną ścieżką (np. `matrix[0].fulPage`). */
export function checkKeys(object, allowed, where) {
  for (const key of Object.keys(object)) {
    if (!allowed.includes(key)) fail(where === '' ? key : `${where}.${key}`, `nieznany klucz (dozwolone: ${allowed.join(', ')})`);
  }
}

export function checkTarget(target, where) {
  try {
    validateTarget(target);
  } catch (error) {
    fail(where, error.message);
  }
}
