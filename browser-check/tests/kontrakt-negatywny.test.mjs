import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, zbudujScenariusz } from './helpers/scenariusz.mjs';
import {
  oczekujNiezaliczona,
  oczekujZrzutuNiezaliczony,
  pozycjaSprawdzenia,
  pozycjeSprawdzenia,
  zrzut,
} from './helpers/raport.mjs';

// Sprawdzenia, które mają nie przejść, idą w jednym uruchomieniu CLI, bo każdy start Chrome jest kosztowny.
// Każdy test sprawdza jedną trasę, a kod wyjścia całego przebiegu musi być 1.
describe('scenariusz, w którym wskazane sprawdzenia nie przechodzą', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;
  let wynik;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
    wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      matrix: [
        trasa('measure-zly', '/measure.html', {
          expect: { measure: [{ target: { css: '#maly' }, height: 48 }] },
        }),
        trasa('cover-zasloniete', '/cover.html', {
          expect: { visible: [{ css: '#pod' }, { css: '#nizej' }] },
        }),
        trasa('retry-zakryty-fokus', '/retry-covered.html', {
          network: [{ url: '**/api/data', respond: 503 }],
          expect: { focus: { role: 'button', name: 'Spróbuj ponownie' } },
        }),
        trasa('retry-utracony-fokus', '/retry-lost.html', {
          network: [{ url: '**/api/data', respond: 503 }],
          steps: [{ action: 'wait', ms: 200 }],
          expect: { focus: { role: 'button', name: 'Spróbuj ponownie' } },
        }),
        trasa('fokus-brak-elementu', '/measure.html', {
          expect: { focus: { css: '#nieistnieje' } },
        }),
        trasa('okno-bez-pulapki', '/dialog.html', {
          steps: [{ action: 'click', target: { role: 'button', name: 'Otwórz okno' } }],
          keyboard: { maxTabs: 10, reverse: true },
        }),
        trasa('klawiatura-zakryta', '/keyboard-covered.html', { keyboard: true }),
        trasa('link-zakryta-linia', '/link-w-dwoch-liniach-zakryty.html', {
          expect: { visible: [{ css: '#dojazd' }] },
        }),
        trasa('ruch-bez-poprawki', '/motion.html', { motion: 'reduce' }),
      ],
    }));
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  it('kończy się kodem 1, bo co najmniej jedno sprawdzenie nie przechodzi', () => {
    assert.equal(wynik.kod, 1, wynik.stdout + wynik.stderr);
  });

  it('każda trasa z nieudanym sprawdzeniem ma zrzut ok:false na każdym viewporcie', () => {
    const trasy = [
      'measure-zly',
      'cover-zasloniete',
      'retry-zakryty-fokus',
      'retry-utracony-fokus',
      'fokus-brak-elementu',
      'okno-bez-pulapki',
      'klawiatura-zakryta',
      'link-zakryta-linia',
      'ruch-bez-poprawki',
    ];
    for (const nazwa of trasy) {
      for (const viewport of ['mobile', 'desktop']) {
        oczekujZrzutuNiezaliczony(zrzut(wynik, nazwa, viewport));
      }
    }
  });

  describe('expect.measure', () => {
    it('wysokość 35 px zamiast 48 px nie przechodzi pozycji measure, a problem podaje 35', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'measure-zly', viewport), 'measure', '#maly');
        oczekujNiezaliczona(pozycja, viewport);
        assert.match(pozycja.problems[0], /35/);
      }
    });
  });

  describe('expect.visible', () => {
    it('przycisk zasłonięty nagłówkiem nie przechodzi widoczności na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'cover-zasloniete', viewport), 'visible', '#pod');
        oczekujNiezaliczona(pozycja, viewport);
      }
    });

    it('przycisk poniżej dolnej krawędzi okna nie przechodzi widoczności na mobile', () => {
      const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'cover-zasloniete', 'mobile'), 'visible', '#nizej');
      oczekujNiezaliczona(pozycja, 'mobile');
    });

    // Pierwsza linia jest odsłonięta, ale druga leży pod nakładką, więc link jako całość nie przechodzi.
    it('odnośnik w dwóch liniach z drugą linią pod nakładką nie przechodzi widoczności', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'link-zakryta-linia', viewport), 'visible', '#dojazd');
        oczekujNiezaliczona(pozycja, viewport);
        assert.ok(
          pozycja.problems.some((problem) => problem.includes('zasłonięty przez')),
          `brak problemu „zasłonięty przez”: ${JSON.stringify(pozycja.problems)}`,
        );
      }
    });

    it('każdy cel widoczności daje osobną pozycję', () => {
      const pozycje = pozycjeSprawdzenia(zrzut(wynik, 'cover-zasloniete', 'mobile'), 'visible');
      assert.equal(pozycje.length, 2, `pozycji visible: ${pozycje.length}, oczekiwano 2`);
    });
  });

  describe('expect.focus', () => {
    it('fokus na przycisku zasłoniętym przez nagłówek nie przechodzi, na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'retry-zakryty-fokus', viewport), 'focus');
        oczekujNiezaliczona(pozycja, viewport);
      }
    });

    // Przycisk zostaje w DOM, ale po 50 ms traci fokus, więc aktywnym elementem jest body.
    it('fokus, który spada na body po 50 ms, nie przechodzi z problemem „fokus na body”', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'retry-utracony-fokus', viewport), 'focus');
        oczekujNiezaliczona(pozycja, viewport);
        assert.ok(
          pozycja.problems.some((problem) => problem.includes('fokus na body')),
          `brak problemu „fokus na body”: ${JSON.stringify(pozycja.problems)}`,
        );
      }
    });

    // Element, którego nie ma w DOM, to inna ścieżka niż utrata fokusu, więc ma osobny problem.
    it('fokus na elemencie, którego nie ma w DOM, nie przechodzi z problemem „nie znaleziono elementu”', () => {
      const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'fokus-brak-elementu', 'desktop'), 'focus');
      oczekujNiezaliczona(pozycja, 'desktop');
      assert.ok(
        pozycja.problems.some((problem) => problem.includes('nie znaleziono elementu')),
        `brak problemu „nie znaleziono elementu”: ${JSON.stringify(pozycja.problems)}`,
      );
    });
  });

  describe('keyboard', () => {
    it('okno bez pułapki fokusu nie przechodzi przebiegu Tab i Shift+Tab', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'okno-bez-pulapki', viewport), 'keyboard', 'Tab + Shift+Tab');
        oczekujNiezaliczona(pozycja, viewport);
      }
    });

    it('przycisk zasłonięty nagłówkiem nie przechodzi przebiegu klawiaturą', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'klawiatura-zakryta', viewport), 'keyboard');
        oczekujNiezaliczona(pozycja, viewport);
      }
    });
  });

  describe('motion', () => {
    it('animacja działająca przy prefers-reduced-motion nie przechodzi sprawdzenia ruchu', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'ruch-bez-poprawki', viewport), 'motion', 'prefers-reduced-motion: reduce');
        oczekujNiezaliczona(pozycja, viewport);
      }
    });
  });
});
