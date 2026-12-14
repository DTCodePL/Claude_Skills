import assert from 'node:assert/strict';

// Zrzut trasy z report.json. Pola route, viewport i theme to nazwy z scenariusza.
export function zrzut(wynik, nazwaTrasy, viewport, motyw = 'light') {
  assert.ok(wynik.raport, `brak report.json, wyjście CLI:\n${wynik.stdout}${wynik.stderr}`);
  const znaleziony = wynik.raport.matrix.find((z) => z.route === nazwaTrasy && z.viewport === viewport && z.theme === motyw);
  assert.ok(znaleziony, `brak zrzutu ${nazwaTrasy} / ${viewport} / ${motyw} w report.json`);
  return znaleziony;
}

// Opis celu w raporcie zawiera selektor albo tekst, więc pozycje szukamy po fragmencie.
export function pozycjeSprawdzenia(zrzutTrasy, rodzaj, fragment) {
  return (zrzutTrasy.checks ?? []).filter((pozycja) => pozycja.kind === rodzaj
    && (fragment === undefined || String(pozycja.subject).includes(fragment)));
}

// Dokładnie jedna pozycja danego rodzaju; zero albo kilka to błąd testu, nie wynik.
export function pozycjaSprawdzenia(zrzutTrasy, rodzaj, fragment) {
  const znalezione = pozycjeSprawdzenia(zrzutTrasy, rodzaj, fragment);
  const opis = fragment === undefined ? rodzaj : `${rodzaj} „${fragment}”`;
  assert.equal(znalezione.length, 1, `oczekiwano jednej pozycji ${opis}, jest ${znalezione.length}`);
  return znalezione[0];
}

export function oczekujZaliczona(pozycja, kontekst = '') {
  assert.equal(
    pozycja.ok,
    true,
    `${kontekst} pozycja ${pozycja.kind} (${pozycja.subject}) nie przeszła: ${JSON.stringify(pozycja.problems)}`,
  );
}

export function oczekujNiezaliczona(pozycja, kontekst = '') {
  assert.equal(pozycja.ok, false, `${kontekst} pozycja ${pozycja.kind} (${pozycja.subject}) przeszła, a miała nie przejść`);
  assert.ok(Array.isArray(pozycja.problems) && pozycja.problems.length > 0, `${kontekst} ok:false bez opisu problemu`);
}

export function oczekujZrzutuZaliczony(zrzutTrasy) {
  assert.equal(zrzutTrasy.ok, true, `zrzut ${zrzutTrasy.route} / ${zrzutTrasy.viewport} / ${zrzutTrasy.theme} nie przeszedł: ${zrzutTrasy.error}`);
}

export function oczekujZrzutuNiezaliczony(zrzutTrasy) {
  assert.equal(zrzutTrasy.ok, false, `zrzut ${zrzutTrasy.route} / ${zrzutTrasy.viewport} / ${zrzutTrasy.theme} przeszedł, a miał nie przejść`);
}

// Linia stdout zrzutu zaczyna się od nazwy trasy i viewportu/motywu (np. „cover mobile/light”).
export function wierszStdout(wynik, nazwaTrasy, viewport, motyw = 'light') {
  const wiersz = wynik.stdout.split('\n').find((linia) => linia.includes(` ${nazwaTrasy} ${viewport}/${motyw}`));
  assert.ok(wiersz, `brak linii stdout dla ${nazwaTrasy} / ${viewport} / ${motyw}:\n${wynik.stdout}`);
  return wiersz;
}
