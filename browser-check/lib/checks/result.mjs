// Pozycja pola `checks` w raporcie zrzutu.

/** `extra`: dodatkowe pola pozycji (np. `stops` przebiegu klawiaturą). */
export function makeCheck(kind, subject, problems, extra = {}) {
  return { kind, subject, ok: problems.length === 0, problems, ...extra };
}

/** Liczba do komunikatu: zaokrąglona do 0,1 px. */
export function round(value) {
  return Math.round(value * 10) / 10;
}
