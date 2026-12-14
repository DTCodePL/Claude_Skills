import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, zbudujScenariusz } from './helpers/scenariusz.mjs';
import { zrzut } from './helpers/raport.mjs';

// Scenariusz bez nowych kluczy: raport ma pustą listę checks, a kod wyjścia się nie zmienia.
describe('raport scenariusza bez nowych kluczy', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;
  let wynik;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
    wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      matrix: [trasa('bez-nowych-kluczy', '/measure.html')],
    }));
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  it('scenariusz bez nowych kluczy nadal kończy się kodem 0', () => {
    assert.equal(wynik.kod, 0, wynik.stdout + wynik.stderr);
  });

  it('zrzut trasy bez nowych kluczy ma pustą tablicę checks na każdym viewporcie', () => {
    for (const viewport of ['mobile', 'desktop']) {
      assert.deepEqual(zrzut(wynik, 'bez-nowych-kluczy', viewport).checks, []);
    }
  });
});
