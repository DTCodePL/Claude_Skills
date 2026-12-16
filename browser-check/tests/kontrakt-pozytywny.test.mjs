import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, zbudujScenariusz } from './helpers/scenariusz.mjs';
import {
  oczekujZaliczona,
  oczekujZrzutuZaliczony,
  pozycjaSprawdzenia,
  pozycjeSprawdzenia,
  wierszStdout,
  zrzut,
} from './helpers/raport.mjs';

// Wszystkie sprawdzenia, które mają przejść, idą w jednym uruchomieniu CLI, bo każdy start Chrome jest kosztowny.
// Poszczególne testy czytają pozycje z tego samego raportu.
describe('scenariusz, w którym wszystkie sprawdzenia przechodzą', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;
  let wynik;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
    wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      matrix: [
        trasa('measure-pozytywny', '/measure.html', {
          expect: {
            measure: [
              { target: { css: '#duzy' }, width: 120, height: 48, left: 16 },
              { target: { css: '#a' }, right: 16, gapBelow: { to: { css: '#b' }, px: 24 } },
              { target: { css: 'h2' }, style: { 'font-family': 'Georgia, serif' } },
              { target: { css: '#b' }, viewports: ['desktop'], height: 40 },
            ],
          },
        }),
        trasa('widocznosc-ok', '/cover.html', {
          expect: { visible: [{ css: '#ok' }] },
        }),
        trasa('retry-fokus', '/retry.html', {
          network: [{ url: '**/api/data', respond: 503 }],
          expect: { focus: { role: 'button', name: 'Spróbuj ponownie' } },
        }),
        trasa('retry-ponownie', '/retry.html', {
          network: [{ url: '**/api/data', respond: 503, times: 1 }],
          steps: [
            { action: 'click', target: { role: 'button', name: 'Spróbuj ponownie' } },
            { action: 'wait', target: { text: 'Dane wczytane' } },
          ],
          expect: { visible: [{ text: 'Dane wczytane' }] },
        }),
        trasa('retry-zawieszenie', '/retry.html', {
          network: [{ url: '**/api/data', respond: 'hang' }],
          steps: [{ action: 'wait', target: { text: 'Przekroczono czas oczekiwania' } }],
        }),
        trasa('retry-przerwanie', '/retry.html', {
          network: [{ url: '**/api/data', respond: 'abort' }],
          expect: { visible: [{ text: 'Nie udało się wczytać' }] },
        }),
        trasa('retry-opoznienie', '/retry.html', {
          network: [{ url: '**/api/data', delayMs: 1500 }],
          expect: { visible: [{ text: 'Ładowanie' }] },
        }),
        trasa('klawiatura-ok', '/keyboard-ok.html', { keyboard: true }),
        trasa('link-w-dwoch-liniach', '/link-w-dwoch-liniach.html', { keyboard: true }),
        trasa('okno-z-pulapka', '/dialog-ok.html', {
          steps: [{ action: 'click', target: { role: 'button', name: 'Otwórz okno' } }],
          keyboard: { maxTabs: 10, reverse: true },
        }),
        trasa('ruch-z-poprawka', '/motion-ok.html', { motion: 'reduce' }),
        trasa('zaokraglony-naglowek', '/zaokraglony-naglowek.html', {
          expect: { visible: [{ role: 'button', name: 'Zamknij' }] },
          keyboard: true,
        }),
        trasa('linki-zachodza', '/linki-zachodza.html', { keyboard: true }),
        trasa('pasek-w-rogu', '/pasek-w-rogu.html', {
          expect: { visible: [{ role: 'link', name: 'Przejdź do sekcji' }] },
        }),
      ],
    }));
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  it('kończy się kodem 0', () => {
    assert.equal(wynik.kod, 0, wynik.stdout + wynik.stderr);
  });

  describe('expect.measure', () => {
    it('wymiary przycisku zgadzają się z makietą na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'measure-pozytywny', viewport), 'measure', '#duzy');
        oczekujZaliczona(pozycja, viewport);
      }
    });

    it('odstęp 24 px do bloku #b i prawy margines 16 px są zgodne na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'measure-pozytywny', viewport), 'measure', '#a');
        oczekujZaliczona(pozycja, viewport);
      }
    });

    it('font-family nagłówka h2 jest zgodny z makietą na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'measure-pozytywny', viewport), 'measure', 'h2');
        oczekujZaliczona(pozycja, viewport);
      }
    });

    it('pozycja z viewports tylko desktop jest sprawdzana na desktopie', () => {
      const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'measure-pozytywny', 'desktop'), 'measure', '#b');
      oczekujZaliczona(pozycja, 'desktop');
    });

    it('pozycja z viewports tylko desktop nie pojawia się w zrzucie mobile', () => {
      const pozycje = pozycjeSprawdzenia(zrzut(wynik, 'measure-pozytywny', 'mobile'), 'measure', '#b');
      assert.equal(pozycje.length, 0, 'pozycja z viewports: ["desktop"] wystąpiła w zrzucie mobile');
    });
  });

  describe('expect.visible', () => {
    it('przycisk z dala od nagłówka przechodzi sprawdzenie widoczności na obu viewportach', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'widocznosc-ok', viewport), 'visible', '#ok');
        oczekujZaliczona(pozycja, viewport);
      }
    });
  });

  describe('expect.focus i atrapy sieci', () => {
    it('po błędzie 503 fokus trafia na przycisk „Spróbuj ponownie”', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'retry-fokus', viewport), 'focus');
        oczekujZaliczona(pozycja, viewport);
      }
    });

    it('atrapa 503 z times 1: klik ponawia pobranie i pojawia się „Dane wczytane”', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const zrzutTrasy = zrzut(wynik, 'retry-ponownie', viewport);
        oczekujZrzutuZaliczony(zrzutTrasy);
        oczekujZaliczona(pozycjaSprawdzenia(zrzutTrasy, 'visible', 'Dane wczytane'), viewport);
      }
    });

    it('atrapa z zawieszeniem kończy się komunikatem „Przekroczono czas oczekiwania”', () => {
      for (const viewport of ['mobile', 'desktop']) {
        oczekujZrzutuZaliczony(zrzut(wynik, 'retry-zawieszenie', viewport));
      }
    });

    it('atrapa z przerwaniem połączenia pokazuje „Nie udało się wczytać”', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'retry-przerwanie', viewport), 'visible', 'Nie udało się wczytać');
        oczekujZaliczona(pozycja, viewport);
      }
    });

    it('atrapa z opóźnieniem 1500 ms pokazuje „Ładowanie” w trakcie pobierania', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'retry-opoznienie', viewport), 'visible', 'Ładowanie');
        oczekujZaliczona(pozycja, viewport);
      }
    });
  });

  describe('keyboard', () => {
    it('przebieg Tab na stronie bez okna przechodzi i liczy zatrzymania', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'klawiatura-ok', viewport), 'keyboard');
        oczekujZaliczona(pozycja, viewport);
        assert.ok(pozycja.stops >= 1, `stops ${pozycja.stops}, oczekiwano co najmniej 1`);
      }
    });

    // Wspólny prostokąt linku obejmuje też sąsiedni tekst, więc sprawdzenie patrzy na każdy fragment linii osobno.
    it('odnośnik łamany na dwie linie przechodzi przebieg klawiaturą bez fałszywego zasłonięcia', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'link-w-dwoch-liniach', viewport), 'keyboard');
        oczekujZaliczona(pozycja, viewport);
        assert.equal(pozycja.stops, 2, `stops ${pozycja.stops}, oczekiwano 2`);
      }
    });

    it('okno z pułapką fokusu przechodzi przebieg Tab i Shift+Tab', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'okno-z-pulapka', viewport), 'keyboard', 'Tab + Shift+Tab');
        oczekujZaliczona(pozycja, viewport);
      }
    });
  });

  describe('motion', () => {
    it('animacja wyłączona przy prefers-reduced-motion przechodzi sprawdzenie ruchu', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'ruch-z-poprawka', viewport), 'motion');
        oczekujZaliczona(pozycja, viewport);
      }
    });
  });

  // Przypadki z przebiegu na pre-prod: sprawdzenie zasłonięcia nie może dawać fałszywych alarmów.
  describe('zasłonięcie przy zaokrągleniach, zachodzących pudełkach i pływającym pasku', () => {
    // Narożniki zaokrąglonego przycisku leżą poza elementem, a próbki w 25 % i 75 % już nie.
    it('zaokrąglony przycisk nad przyklejonym nagłówkiem przechodzi widoczność i klawiaturę', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const zrzutTrasy = zrzut(wynik, 'zaokraglony-naglowek', viewport);
        oczekujZaliczona(pozycjaSprawdzenia(zrzutTrasy, 'visible', 'Zamknij'), viewport);
        const pozycja = pozycjaSprawdzenia(zrzutTrasy, 'keyboard');
        oczekujZaliczona(pozycja, viewport);
        assert.equal(pozycja.stops, 1, `stops ${pozycja.stops}, oczekiwano 1`);
      }
    });

    // Drugi link wchodzi o 3 px na pierwszy, ale tekst się nie nakłada, więc oba linki są widoczne dla fokusu.
    it('dwa linki z zachodzącymi pudełkami przechodzą przebieg klawiaturą i obu dosięga fokus', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'linki-zachodza', viewport), 'keyboard');
        oczekujZaliczona(pozycja, viewport);
        assert.equal(pozycja.stops, 2, `stops ${pozycja.stops}, oczekiwano 2`);
      }
    });

    // Pływający pasek przykrywa tylko róg 20 × 20 px pełnoszerokiego linku.
    it('pełnoszerokie linki z pływającym paskiem w rogu przechodzą widoczność', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'pasek-w-rogu', viewport), 'visible', 'Przejdź do sekcji');
        oczekujZaliczona(pozycja, viewport);
      }
    });
  });

  describe('linia stdout', () => {
    it('zrzut ze sprawdzeniami ma licznik checks, w którym wszystkie przechodzą', () => {
      for (const viewport of ['mobile', 'desktop']) {
        const linia = wierszStdout(wynik, 'measure-pozytywny', viewport);
        const licznik = linia.match(/checks:(\d+)\/(\d+)/);
        assert.ok(licznik, `brak checks:N/M w linii: ${linia}`);
        const wszystkie = zrzut(wynik, 'measure-pozytywny', viewport).checks.length;
        assert.equal(licznik[1], String(wszystkie), `zaliczone w linii: ${linia}`);
        assert.equal(licznik[2], String(wszystkie), `wszystkie w linii: ${linia}`);
      }
    });
  });
});
