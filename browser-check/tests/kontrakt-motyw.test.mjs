import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, VIEWPORTY, zbudujScenariusz } from './helpers/scenariusz.mjs';
import { oczekujZaliczona, oczekujZrzutuZaliczony, pozycjaSprawdzenia, zrzut } from './helpers/raport.mjs';

// browser-check przełącza motyw kliknięciem i przeładowuje stronę, więc atrapa sieci musi być zainstalowana
// dopiero po tym przeładowaniu. Przy złej kolejności pierwsze pobranie po przełączeniu zużyłoby times, w motywie
// ciemnym przycisk „Spróbuj ponownie” by nie powstał i krok kliknięcia by padł.
describe('atrapa sieci obowiązuje po przeładowaniu przy zmianie motywu', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;
  let wynik;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
    wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      viewports: [VIEWPORTY[1]],
      dodatkowe: {
        themes: ['light', 'dark'],
        theme: {
          toggle: { role: 'button', name: 'Przełącz motyw' },
          darkClass: 'dark',
          settleMs: 200,
        },
      },
      matrix: [
        trasa('motyw-atrapa', '/retry-motyw.html', {
          network: [{ url: '**/api/data', respond: 503, times: 1 }],
          steps: [{ action: 'click', target: { role: 'button', name: 'Spróbuj ponownie' } }],
          expect: { visible: [{ text: 'Dane wczytane' }] },
        }),
      ],
    }));
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  it('kończy się kodem 0 w obu motywach', () => {
    assert.equal(wynik.kod, 0, wynik.stdout + wynik.stderr);
  });

  it('zrzut w motywie ciemnym faktycznie ma klasę dark, więc przełączenie zadziałało', () => {
    const zrzutTrasy = zrzut(wynik, 'motyw-atrapa', 'desktop', 'dark');
    assert.ok(zrzutTrasy.themeEvidence.darkClass, `themeEvidence: ${JSON.stringify(zrzutTrasy.themeEvidence)}`);
  });

  it('krok „Spróbuj ponownie” działa w obu motywach', () => {
    for (const motyw of ['light', 'dark']) {
      oczekujZrzutuZaliczony(zrzut(wynik, 'motyw-atrapa', 'desktop', motyw));
    }
  });

  it('„Dane wczytane” jest widoczne po ponowieniu w obu motywach', () => {
    for (const motyw of ['light', 'dark']) {
      const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'motyw-atrapa', 'desktop', motyw), 'visible', 'Dane wczytane');
      oczekujZaliczona(pozycja, motyw);
    }
  });
});
