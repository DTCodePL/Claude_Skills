import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, zbudujScenariusz } from './helpers/scenariusz.mjs';

// Błąd scenariusza ma dać kod 2, komunikat ze ścieżką klucza i żadnego zrzutu, bo przeglądarka nie powinna startować.
function oczekujBleduScenariusza(wynik, sciezkaKlucza) {
  const komunikat = wynik.stdout + wynik.stderr;
  assert.equal(wynik.kod, 2, komunikat);
  assert.ok(komunikat.includes(sciezkaKlucza), `komunikat nie zawiera „${sciezkaKlucza}”:\n${komunikat}`);
  assert.doesNotMatch(wynik.stdout, /^SHOT /m, 'przeglądarka wystartowała mimo błędu scenariusza');
}

// Klucz jest znany, a odrzucona jest tylko jego wartość albo kształt. Zgłoszenie go jako „nieznany klucz”
// oznaczałoby zły powód odrzucenia, nawet gdy ścieżka w komunikacie się zgadza.
function oczekujBleduWartosci(wynik, sciezkaKlucza) {
  oczekujBleduScenariusza(wynik, sciezkaKlucza);
  assert.doesNotMatch(wynik.stdout + wynik.stderr, /nieznany klucz/, 'znany klucz zgłoszony jako nieznany');
}

describe('błędy scenariusza wykrywane przed startem przeglądarki', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  function scenariuszZTrasa(pola) {
    return zbudujScenariusz({ baseUrl: serwer.baseUrl, matrix: [trasa('trasa', '/measure.html', pola)] });
  }

  it('nieznany klucz w pozycji measure wskazuje tę pozycję', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      expect: { measure: [{ target: { css: '#duzy' }, height: 48, kolor: 'czerwony' }] },
    }));
    oczekujBleduScenariusza(wynik, 'matrix[0].expect.measure[0]');
  });

  it('pozycja measure bez żadnej wielkości jest błędem', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      expect: { measure: [{ target: { css: '#duzy' } }] },
    }));
    oczekujBleduWartosci(wynik, 'matrix[0].expect.measure[0]');
  });

  it('gapBelow bez px jest błędem', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      expect: { measure: [{ target: { css: '#a' }, gapBelow: { to: { css: '#b' } } }] },
    }));
    oczekujBleduWartosci(wynik, 'matrix[0].expect.measure[0].gapBelow');
  });

  it('atrapa z respond i delayMs naraz jest błędem', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      network: [{ url: '**/api/data', respond: 503, delayMs: 100 }],
    }));
    oczekujBleduWartosci(wynik, 'matrix[0].network[0]');
  });

  it('keyboard.maxTabs równe 0 jest błędem', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      keyboard: { maxTabs: 0 },
    }));
    oczekujBleduWartosci(wynik, 'matrix[0].keyboard');
  });

  it('targetSize.viewports z nieistniejącą nazwą viewportu jest błędem', async () => {
    const wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      matrix: [trasa('trasa', '/measure.html')],
      dodatkowe: { targetSize: { min: 44, viewports: ['mobile', 'tablet'] } },
    }));
    oczekujBleduWartosci(wynik, 'targetSize.viewports');
  });

  it('motion inne niż reduce jest błędem', async () => {
    const wynik = await sledzenie.uruchom(scenariuszZTrasa({
      motion: 'full',
    }));
    oczekujBleduWartosci(wynik, 'matrix[0].motion');
  });

  // Kod 2 sam w sobie nie dowodzi poprawności, bo CLI z błędną obsługą nowych kluczy też go zwraca.
  // Dlatego test wymaga, by poprawny scenariusz z każdym nowym kluczem w ogóle wystartował i zapisał raport.
  it('poprawny scenariusz ze wszystkimi nowymi kluczami nie kończy się błędem walidacji', async () => {
    const wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      dodatkowe: {
        targetSize: { min: 44, viewports: ['mobile', 'desktop'], exclude: [{ css: '#mapa' }] },
      },
      matrix: [
        trasa('wszystkie-klucze', '/retry.html', {
          network: [
            { url: '**/api/data', respond: 503, times: 1 },
            { url: '**/api/lista', delayMs: 10 },
            { url: '**/api/plik/**', respond: 'abort' },
            { url: '**/api/mapa/**', respond: 'hang' },
          ],
          steps: [{ action: 'click', target: { role: 'button', name: 'Spróbuj ponownie' }, optional: true }],
          expect: {
            focus: { role: 'button', name: 'Spróbuj ponownie' },
            visible: [{ text: 'Nie udało się wczytać' }, { role: 'button', name: 'Spróbuj ponownie' }],
            measure: [{
              target: { css: 'h1' },
              viewports: ['desktop'],
              tolerance: 2,
              width: 10,
              height: 10,
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              gapBelow: { to: { css: 'p' }, px: 8 },
              gapRight: { to: { css: 'h1' }, px: 0 },
              style: { 'font-family': 'Inter, sans-serif', 'outline-offset': '2px' },
            }],
          },
          keyboard: { maxTabs: 60, reverse: true, settleMs: 150 },
        }),
        trasa('wylaczone-sprawdzenia', '/motion-ok.html', {
          motion: 'reduce',
          targetSize: false,
          keyboard: true,
          expect: { visible: [{ css: 'h1' }] },
        }),
      ],
    }));

    assert.notEqual(wynik.kod, 2, wynik.stdout + wynik.stderr);
    assert.ok(wynik.raport, 'brak report.json: scenariusz nie wystartował');
  });
});
