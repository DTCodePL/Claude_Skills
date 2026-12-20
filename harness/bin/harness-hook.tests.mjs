import { afterEach, describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { main } from './harness-hook.mjs';

const KATALOGI_TYMCZASOWE = [];

// Katalogi znikają po każdym teście, także gdy asercja się nie powiedzie.
afterEach(() => {
  while (KATALOGI_TYMCZASOWE.length > 0) {
    rmSync(KATALOGI_TYMCZASOWE.pop(), { recursive: true, force: true });
  }
});

function nowyKatalogTymczasowy() {
  const katalog = mkdtempSync(join(tmpdir(), 'harness-hook-'));
  KATALOGI_TYMCZASOWE.push(katalog);
  return katalog;
}

function wejscie({ agent, cwd, zdarzenie = 'SessionStart' } = {}) {
  const input = { hook_event_name: zdarzenie, session_id: 'sesja-testowa', cwd, source: 'startup' };
  if (agent !== undefined) input.agent_id = agent;
  return input;
}

function zeZmiennymi(zmienne, fn) {
  const stare = {};
  for (const klucz of Object.keys(zmienne)) stare[klucz] = process.env[klucz];
  for (const [klucz, wartosc] of Object.entries(zmienne)) {
    if (wartosc === undefined) delete process.env[klucz];
    else process.env[klucz] = wartosc;
  }
  try {
    return fn();
  } finally {
    for (const [klucz, wartosc] of Object.entries(stare)) {
      if (wartosc === undefined) delete process.env[klucz];
      else process.env[klucz] = wartosc;
    }
  }
}

// Atrapa skryptu Pythona. Hook uruchamia go przez HARNESS_PYTHON, a my podstawiamy tam Node'a,
// więc plik .py zawiera kod JavaScript. Z `argumentyJson` atrapa wypisuje tablicę swoich argumentów.
function atrapa({ wypisz = '', argumentyJson = false, blad = '', kod = 0, spij = 0 }) {
  const wypisanie = argumentyJson
    ? 'process.stdout.write(JSON.stringify(process.argv.slice(2)));'
    : `process.stdout.write(${JSON.stringify(wypisz)});`;
  return [
    wypisanie,
    `process.stderr.write(${JSON.stringify(blad)});`,
    `setTimeout(() => process.exit(${kod}), ${spij});`,
  ].join('\n');
}

// Układa tymczasowe repozytorium: harness/, narzedzia/harness/harness.py i opcjonalnie narzedzia/reguly/reguly.py.
function repozytorium({ harness, reguly }) {
  const korzen = nowyKatalogTymczasowy();
  mkdirSync(join(korzen, 'harness'));
  mkdirSync(join(korzen, 'narzedzia', 'harness'), { recursive: true });
  writeFileSync(join(korzen, 'narzedzia', 'harness', 'harness.py'), atrapa(harness));
  if (reguly) {
    mkdirSync(join(korzen, 'narzedzia', 'reguly'));
    writeFileSync(join(korzen, 'narzedzia', 'reguly', 'reguly.py'), atrapa(reguly));
  }
  return join(korzen, 'harness');
}

// Katalog sesji, który nie istnieje i nie leży w żadnym repozytorium (nie ma .git ani AGENTS.projekt.md).
function katalogSesjiBezRepozytorium() {
  return join(nowyKatalogTymczasowy(), 'nie ma', 'takiego katalogu');
}

function uruchomHook(repo, input, dodatkowe = {}) {
  const zmienne = { DTCODE_HARNESS: repo, HARNESS_PYTHON: process.execPath, ...dodatkowe };
  const out = zeZmiennymi(zmienne, () => main(input ?? wejscie({ cwd: katalogSesjiBezRepozytorium() })));
  return out === '' ? '' : JSON.parse(out).hookSpecificOutput.additionalContext;
}

describe('harness-hook', () => {
  it('milczy, gdy harness i reguły są zgodne', () => {
    const repo = repozytorium({ harness: { kod: 0 }, reguly: { kod: 0 } });

    assert.equal(uruchomHook(repo), '');
  });

  it('podaje linię z prefiksem [harness], gdy są różnice', () => {
    const repo = repozytorium({ harness: { wypisz: '3 różnic względem ~ (np. różni się: .claude/CLAUDE.md)\n', kod: 1 } });

    const tekst = uruchomHook(repo);

    assert.equal(tekst, '[harness] 3 różnic względem ~ (np. różni się: .claude/CLAUDE.md)');
  });

  it('uruchamia harness.py z argumentami --sprawdz --krotko', () => {
    const repo = repozytorium({ harness: { argumentyJson: true, kod: 1 } });

    const tekst = uruchomHook(repo);

    assert.deepEqual(JSON.parse(tekst.replace('[harness] ', '')), ['--sprawdz', '--krotko']);
  });

  it('milczy, gdy nie ma reguly.py', () => {
    const repo = repozytorium({ harness: { kod: 0 } });

    assert.equal(uruchomHook(repo), '');
  });

  it('podaje linię [reguly], gdy reguly.py zgłasza różnice', () => {
    const repo = repozytorium({
      harness: { kod: 0 },
      reguly: { wypisz: 'AGENTS.md różni się od wzorca\n', kod: 1 },
    });

    assert.equal(uruchomHook(repo), '[reguly] AGENTS.md różni się od wzorca');
  });

  it('przekazuje reguly.py dokładnie ten katalog sesji, także ze spacją i polskimi znakami', () => {
    const repo = repozytorium({ harness: { kod: 0 }, reguly: { argumentyJson: true, kod: 1 } });
    const cwd = join(nowyKatalogTymczasowy(), 'Zażółć gęślą jaźń', 'projekt ze spacją');

    const tekst = uruchomHook(repo, wejscie({ cwd }));

    assert.deepEqual(JSON.parse(tekst.replace('[reguly] ', '')), ['--check', '--repo', cwd, '--krotko']);
  });

  it('przy sesji w podkatalogu repozytorium przekazuje reguly.py korzeń repozytorium', () => {
    const repo = repozytorium({ harness: { kod: 0 }, reguly: { argumentyJson: true, kod: 1 } });
    const korzen = join(nowyKatalogTymczasowy(), 'Zażółć gęślą', 'repo ze spacją');
    const podkatalog = join(korzen, 'src', 'app');
    mkdirSync(join(korzen, '.git'), { recursive: true });
    mkdirSync(podkatalog, { recursive: true });

    const tekst = uruchomHook(repo, wejscie({ cwd: podkatalog }));

    assert.deepEqual(JSON.parse(tekst.replace('[reguly] ', '')), ['--check', '--repo', resolve(korzen), '--krotko']);
  });

  it('rozpoznaje korzeń repozytorium także po pliku AGENTS.projekt.md', () => {
    const repo = repozytorium({ harness: { kod: 0 }, reguly: { argumentyJson: true, kod: 1 } });
    const korzen = join(nowyKatalogTymczasowy(), 'repo');
    const podkatalog = join(korzen, 'a', 'b');
    mkdirSync(podkatalog, { recursive: true });
    writeFileSync(join(korzen, 'AGENTS.projekt.md'), '# reguły');

    const tekst = uruchomHook(repo, wejscie({ cwd: podkatalog }));

    assert.deepEqual(JSON.parse(tekst.replace('[reguly] ', '')), ['--check', '--repo', resolve(korzen), '--krotko']);
  });

  it('milczy, gdy reguly.py uznaje repozytorium za nieobjęte (kod 2)', () => {
    const repo = repozytorium({ harness: { kod: 0 }, reguly: { wypisz: 'nieobjęte\n', kod: 2 } });

    assert.equal(uruchomHook(repo), '');
  });

  it('łączy komunikaty harnessu i reguł w jedną linię z separatorem', () => {
    const repo = repozytorium({
      harness: { wypisz: 'różnice harnessu\n', kod: 1 },
      reguly: { wypisz: 'różnice reguł\n', kod: 1 },
    });

    const tekst = uruchomHook(repo);

    assert.equal(tekst, '[harness] różnice harnessu · [reguly] różnice reguł');
    assert.ok(!tekst.includes('\n'));
  });

  it('po przekroczeniu limitu podaje linię "nie sprawdzono"', () => {
    const repo = repozytorium({ harness: { kod: 0, spij: 5000 } });

    const tekst = uruchomHook(repo, undefined, { HARNESS_LIMIT_MS: '300' });

    assert.match(tekst, /^\[harness\] nie sprawdzono: przekroczono limit/);
  });

  it('obie kontrole dzielą jeden budżet czasu i druga zgłasza, że jej nie ukończono', () => {
    const repo = repozytorium({ harness: { kod: 0, spij: 5000 }, reguly: { kod: 1, wypisz: 'różnice\n' } });
    const start = Date.now();

    const tekst = uruchomHook(repo, undefined, { HARNESS_LIMIT_MS: '400' });

    assert.match(tekst, /^\[harness\] nie sprawdzono: przekroczono limit .* · \[reguly\] nie sprawdzono: wyczerpano limit czasu/);
    assert.ok(Date.now() - start < 3000, 'sprawdzenie nie może trwać dłużej niż wspólny budżet');
  });

  it('druga kontrola dostaje tylko to, co zostało z budżetu', () => {
    const repo = repozytorium({ harness: { kod: 0, spij: 600 }, reguly: { kod: 0, spij: 5000 } });
    const start = Date.now();

    const tekst = uruchomHook(repo, undefined, { HARNESS_LIMIT_MS: '1200' });

    assert.match(tekst, /^\[reguly\] nie sprawdzono: przekroczono limit/);
    assert.ok(Date.now() - start < 3000);
  });

  it('bez Pythona podaje linię "nie sprawdzono", a nie błąd', () => {
    const repo = repozytorium({ harness: { kod: 0 } });

    const tekst = uruchomHook(repo, undefined, { HARNESS_PYTHON: join(tmpdir(), 'nie-ma-takiego-pythona.exe') });

    assert.equal(tekst, '[harness] nie sprawdzono: brak Pythona');
  });

  it('przy awarii skryptu podaje ostatnią linię jego błędu', () => {
    const repo = repozytorium({ harness: { blad: 'Traceback\nValueError: zepsute\n', kod: 1 } });

    assert.equal(uruchomHook(repo), '[harness] nie sprawdzono: ValueError: zepsute');
  });

  it('przy braku źródła (kod 2) podaje linię "nie sprawdzono"', () => {
    const repo = repozytorium({ harness: { blad: 'brak źródła harnessu: X\n', kod: 2 } });

    assert.equal(uruchomHook(repo), '[harness] nie sprawdzono: brak źródła harnessu: X');
  });

  it('nic nie robi u subagenta i dla innych zdarzeń', () => {
    const repo = repozytorium({ harness: { wypisz: 'różnice\n', kod: 1 } });
    const cwd = katalogSesjiBezRepozytorium();

    assert.equal(uruchomHook(repo, wejscie({ agent: 'a1', cwd })), '');
    assert.equal(uruchomHook(repo, wejscie({ zdarzenie: 'PreToolUse', cwd })), '');
  });

  it('zwraca JSON z nazwą zdarzenia SessionStart', () => {
    const repo = repozytorium({ harness: { wypisz: 'różnice\n', kod: 1 } });
    const input = wejscie({ cwd: katalogSesjiBezRepozytorium() });

    const out = zeZmiennymi({ DTCODE_HARNESS: repo, HARNESS_PYTHON: process.execPath }, () => main(input));

    assert.equal(JSON.parse(out).hookSpecificOutput.hookEventName, 'SessionStart');
  });
});
