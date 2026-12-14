import { after, afterEach, before, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { uruchomSerwerAtrap } from './helpers/fixture-server.mjs';
import { sledzeniePrzebiegu } from './helpers/sprzatanie.mjs';
import { trasa, zbudujScenariusz } from './helpers/scenariusz.mjs';
import { oczekujNiezaliczona, oczekujZaliczona, pozycjaSprawdzenia, pozycjeSprawdzenia, zrzut } from './helpers/raport.mjs';

// Sprawdzenie rozmiaru celu dotyku jest ustawione na poziomie scenariusza, więc cała grupa idzie w jednym uruchomieniu.
describe('rozmiar celu dotyku na mobile', () => {
  const sledzenie = sledzeniePrzebiegu();
  let serwer;
  let wynik;

  afterEach((test) => sledzenie.zapiszWynikTestu(test));

  before(async () => {
    serwer = await uruchomSerwerAtrap();
    wynik = await sledzenie.uruchom(zbudujScenariusz({
      baseUrl: serwer.baseUrl,
      dodatkowe: {
        targetSize: { min: 44, viewports: ['mobile'], exclude: [{ css: '#pominiety' }] },
      },
      matrix: [
        trasa('cele', '/targets.html'),
        trasa('cele-ok', '/targets-ok.html'),
        trasa('cele-wylaczone', '/targets.html', { targetSize: false }),
        trasa('pole-klikalne', '/pole-klikalne.html'),
        trasa('etykieta-pole', '/etykieta-pole.html'),
      ],
    }));
  });

  after(async () => {
    await serwer.zamknij();
    await sledzenie.posprzataj();
  });

  it('scenariusz z celem poniżej 44 px kończy się kodem 1', () => {
    assert.equal(wynik.kod, 1, wynik.stdout + wynik.stderr);
  });

  it('na mobile jedynym problemem jest cel 30 × 30 px, a wyłączony i wykluczony cel nie są liczone', () => {
    const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'cele', 'mobile'), 'targetSize', 'min 44 px');
    oczekujNiezaliczona(pozycja, 'mobile');
    assert.equal(pozycja.problems.length, 1, `problemów: ${pozycja.problems.length}, oczekiwano 1`);
    assert.match(pozycja.problems[0], /#maly/);
  });

  it('na desktopie nie ma żadnej pozycji targetSize', () => {
    const pozycje = pozycjeSprawdzenia(zrzut(wynik, 'cele', 'desktop'), 'targetSize');
    assert.equal(pozycje.length, 0, 'pozycja targetSize pojawiła się poza viewportem mobile');
  });

  it('cele co najmniej 44 px przechodzą targetSize', () => {
    const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'cele-ok', 'mobile'), 'targetSize', 'min 44 px');
    oczekujZaliczona(pozycja, 'mobile');
  });

  it('trasa z targetSize false nie ma pozycji targetSize', () => {
    const pozycje = pozycjeSprawdzenia(zrzut(wynik, 'cele-wylaczone', 'mobile'), 'targetSize');
    assert.equal(pozycje.length, 0, 'trasa z targetSize: false ma pozycję targetSize');
  });

  // Przycisk ma 32 × 32 px, ale pole klikalne 44 × 44 px tworzy pseudo-element poza jego prostokątem.
  it('przycisk 32 × 32 px z powiększonym polem klikalnym przechodzi targetSize', () => {
    const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'pole-klikalne', 'mobile'), 'targetSize', 'min 44 px');
    oczekujZaliczona(pozycja, 'mobile');
  });

  // Kliknięcie w etykietę przełącza pole, więc miarą celu jest cała etykieta, a nie samo pole w jej środku.
  it('na mobile etykieta z polem liczy się jak cała etykieta: zgłaszana jest tylko etykieta 30 × 30 px', () => {
    const pozycja = pozycjaSprawdzenia(zrzut(wynik, 'etykieta-pole', 'mobile'), 'targetSize', 'min 44 px');
    oczekujNiezaliczona(pozycja, 'mobile');
    assert.equal(
      pozycja.problems.length,
      1,
      `problemów: ${pozycja.problems.length}, oczekiwano 1:\n${pozycja.problems.join('\n')}`,
    );
    assert.match(pozycja.problems[0], /^input#pole-male: 30 × 30 px/);
  });
});
