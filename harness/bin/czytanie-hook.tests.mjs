import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { existsSync, mkdtempSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { decide } from './czytanie-hook.mjs';

const SKRYPT = fileURLToPath(new URL('./czytanie-hook.mjs', import.meta.url));
const MINUTA = 60 * 1000;
const T0 = 1_750_000_000_000;
const CWD_DTCODE = 'D:\\projects\\DTCode\\sklep';

function wejscie({ narzedzie = 'Read', cwd = CWD_DTCODE, odpowiedz = 'x', sciezka, polecenie, agent } = {}) {
  const input = {
    hook_event_name: 'PostToolUse',
    session_id: 'sesja-testowa',
    cwd,
    tool_name: narzedzie,
    tool_input: {},
    tool_response: odpowiedz,
  };
  if (sciezka !== undefined) input.tool_input.file_path = sciezka;
  if (polecenie !== undefined) input.tool_input.command = polecenie;
  if (agent !== undefined) input.agent_id = agent;
  return input;
}

// Odpowiedź o dokładnym rozmiarze w sensie hooka: JSON.stringify dokleja cudzysłowy.
function tresc(znakow) {
  return 'x'.repeat(znakow - 2);
}

describe('czytanie-hook', () => {
  it('pomija wywołania subagentów', () => {
    const wynik = decide(wejscie({ odpowiedz: tresc(90_000), agent: 'a1' }), T0, undefined);

    assert.equal(wynik, null);
  });

  it('pomija projekty spoza DTCode', () => {
    const wynik = decide(
      wejscie({ odpowiedz: tresc(90_000), cwd: 'D:\\projects\\Inne\\sklep' }),
      T0,
      undefined,
    );

    assert.equal(wynik, null);
  });

  it('przypomina dopiero przy trzecim dużym odczycie w 10 minutach', () => {
    const pierwsze = decide(wejscie({ odpowiedz: tresc(30_000) }), T0, undefined);
    assert.equal(pierwsze.text, null);

    const drugie = decide(wejscie({ odpowiedz: tresc(30_000) }), T0 + 5 * MINUTA, pierwsze.state);
    assert.equal(drugie.text, null);

    const trzecie = decide(wejscie({ odpowiedz: tresc(30_000) }), T0 + 10 * MINUTA, drugie.state);
    assert.ok(trzecie.text.includes('90 tys. znaków'));
    assert.ok(trzecie.text.includes('~27 tys. tokenów'));
  });

  it('nie przypomina ponownie w ciągu 30 minut od przypomnienia', () => {
    const pierwsze = decide(wejscie({ odpowiedz: tresc(80_000) }), T0, undefined);
    assert.ok(pierwsze.text.includes('80 tys. znaków'));

    const drugie = decide(wejscie({ odpowiedz: tresc(80_000) }), T0 + 10 * MINUTA, pierwsze.state);
    assert.equal(drugie.text, null);
  });

  it('przypomina ponownie po 31 minutach przy nowych 80 tysiącach znaków', () => {
    const stan = { odczyty: [], ostatniePrzypomnienie: T0 };

    const wynik = decide(wejscie({ odpowiedz: tresc(80_000) }), T0 + 31 * MINUTA, stan);

    assert.ok(wynik.text.includes('80 tys. znaków'));
  });

  it('nie wlicza odczytów starszych niż 30 minut', () => {
    const stan = { odczyty: [[T0, 79_000]], ostatniePrzypomnienie: null };

    const wynik = decide(wejscie({ odpowiedz: tresc(30_000) }), T0 + 31 * MINUTA, stan);

    assert.equal(wynik.text, null);
    assert.equal(wynik.state.odczyty.length, 1);
  });

  it('nie liczy poleceń gita', () => {
    const diff = decide(
      wejscie({ narzedzie: 'Bash', polecenie: 'git diff --stat', odpowiedz: tresc(90_000) }),
      T0,
      undefined,
    );
    const zeSlowemOdczytu = decide(
      wejscie({ narzedzie: 'Bash', polecenie: 'git show HEAD | head -50', odpowiedz: tresc(90_000) }),
      T0,
      undefined,
    );

    assert.equal(diff, null);
    assert.equal(zeSlowemOdczytu, null);
  });

  it('liczy odczyt przez powłokę', () => {
    const sed = decide(
      wejscie({ narzedzie: 'Bash', polecenie: 'sed -n 1,200p plik.ts', odpowiedz: tresc(80_000) }),
      T0,
      undefined,
    );
    const powershell = decide(
      wejscie({ narzedzie: 'PowerShell', polecenie: 'Get-Content plik.ts', odpowiedz: tresc(80_000) }),
      T0,
      undefined,
    );

    assert.ok(sed.text.includes('80 tys. znaków'));
    assert.ok(powershell.text.includes('80 tys. znaków'));
  });

  it('nie liczy raportów workerów', () => {
    const odczyt = decide(
      wejscie({ sciezka: 'D:\\projects\\DTCode\\sklep\\tasks\\abc.output', odpowiedz: tresc(90_000) }),
      T0,
      undefined,
    );
    const status = decide(
      wejscie({ sciezka: 'D:\\projects\\DTCode\\sklep\\worker-status\\fala.json', odpowiedz: tresc(90_000) }),
      T0,
      undefined,
    );
    const polecenie = decide(
      wejscie({
        narzedzie: 'Bash',
        polecenie: 'cat D:/projects/DTCode/sklep/tasks/abc.output',
        odpowiedz: tresc(90_000),
      }),
      T0,
      undefined,
    );

    assert.equal(odczyt, null);
    assert.equal(status, null);
    assert.equal(polecenie, null);
  });

  it('liczy Grepa i Globa', () => {
    const grep = decide(wejscie({ narzedzie: 'Grep', odpowiedz: tresc(80_000) }), T0, undefined);
    const glob = decide(wejscie({ narzedzie: 'Glob', odpowiedz: tresc(80_000) }), T0, undefined);

    assert.ok(grep.text.includes('80 tys. znaków'));
    assert.ok(glob.text.includes('80 tys. znaków'));
  });

  it('end-to-end: stan zapisuje się do pliku i przeżywa między uruchomieniami', () => {
    const dir = mkdtempSync(join(tmpdir(), 'czytanie-hook-'));
    const odpal = (obiekt) =>
      spawnSync(process.execPath, [SKRYPT], {
        input: JSON.stringify(obiekt),
        encoding: 'utf8',
        env: { ...process.env, HOOK_DATA_DIR: dir },
      });
    const plikStanu = join(dir, 'czytanie', 's1.json');

    const pierwsze = odpal({ ...wejscie({ odpowiedz: tresc(45_000) }), session_id: 's1' });
    assert.equal(pierwsze.status, 0);
    assert.equal(pierwsze.stdout, '');
    assert.ok(existsSync(plikStanu));

    const drugie = odpal({ ...wejscie({ odpowiedz: tresc(45_000) }), session_id: 's1' });
    assert.equal(drugie.status, 0);
    const wynik = JSON.parse(drugie.stdout);
    assert.equal(wynik.hookSpecificOutput.hookEventName, 'PostToolUse');
    assert.ok(wynik.hookSpecificOutput.additionalContext.includes('90 tys. znaków'));

    const zapis = JSON.parse(readFileSync(plikStanu, 'utf8'));
    assert.equal(zapis.odczyty.length, 2);
    assert.ok(typeof zapis.ostatniePrzypomnienie === 'number');
  });
});
