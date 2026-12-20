import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { decide } from './brief-hook.mjs';

const SKRYPT = fileURLToPath(new URL('./brief-hook.mjs', import.meta.url));

function wejscie({ zdarzenie = 'PreToolUse', narzedzie = 'Task', typ, prompt = '' } = {}) {
  return {
    hook_event_name: zdarzenie,
    session_id: 'sesja-testowa',
    tool_name: narzedzie,
    tool_input: { subagent_type: typ, prompt },
  };
}

function powod(wynik) {
  return wynik.hookSpecificOutput.permissionDecisionReason;
}

describe('brief-hook', () => {
  it('przepuszcza wykonawcę bez linku do Figmy i bez powodu', () => {
    const wynik = decide(wejscie({ typ: 'wykonawca', prompt: 'Zaimplementuj ekran logowania.' }));

    assert.deepEqual(wynik, {});
  });

  it('przepuszcza opusowca, gdy brief wymienia pliki niezmiennika', () => {
    const liczbaMnoga = decide(
      wejscie({ typ: 'wykonawca-opus', prompt: '## Pliki niezmiennika\n- src/auth.ts: kontrakt logowania' }),
    );
    const liczbaPojedyncza = decide(
      wejscie({ typ: 'wykonawca-opus', prompt: 'Plik niezmiennika: src/auth.ts, bo kontrakt.' }),
    );

    assert.deepEqual(liczbaMnoga, {});
    assert.deepEqual(liczbaPojedyncza, {});
  });

  it('odmawia wykonawcy-opus bez sekcji, z typem w tekście', () => {
    const wynik = decide(wejscie({ typ: 'wykonawca-opus', prompt: 'Zrób audyt warstwy wizualnej.' }));

    assert.equal(wynik.hookSpecificOutput.permissionDecision, 'deny');
    assert.ok(powod(wynik).includes('wykonawca-opus'));
    assert.ok(!powod(wynik).includes('{typ}'));
  });

  it('przepuszcza opusowca ze znacznikiem za trudny dla Sonneta', () => {
    const wynik = decide(
      wejscie({ typ: 'wykonawca-opus', prompt: 'Przebuduj kolejkę. [za trudny dla Sonneta: współbieżność]' }),
    );

    assert.deepEqual(wynik, {});
  });

  it('odmawia opusowca z pustym znacznikiem', () => {
    const wynik = decide(wejscie({ typ: 'wykonawca-opus', prompt: 'Przebuduj kolejkę. [za trudny dla Sonneta: ]' }));

    assert.equal(wynik.hookSpecificOutput.permissionDecision, 'deny');
  });

  it('odmawia wykonawcy-sonnet-xhigh bez sekcji, z typem w tekście', () => {
    const wynik = decide(wejscie({ typ: 'wykonawca-sonnet-xhigh', prompt: 'Zrób recenzję ekranu.' }));

    assert.equal(wynik.hookSpecificOutput.permissionDecision, 'deny');
    assert.ok(powod(wynik).includes('wykonawca-sonnet-xhigh'));
  });

  it('przepuszcza zwiadowcę i brak typu', () => {
    assert.deepEqual(decide(wejscie({ typ: 'zwiadowca', prompt: 'Znajdź definicje.' })), {});
    assert.deepEqual(decide(wejscie({ prompt: 'Zrób cokolwiek.' })), {});
  });

  it('przepuszcza narzędzia inne niż Agent i Task', () => {
    const wynik = decide(wejscie({ narzedzie: 'Bash', typ: 'wykonawca-opus', prompt: 'Zaimplementuj ekran.' }));

    assert.deepEqual(wynik, {});
  });

  it('pilnuje też narzędzia Agent', () => {
    const wynik = decide(wejscie({ narzedzie: 'Agent', typ: 'wykonawca-opus', prompt: 'Zaimplementuj ekran.' }));

    assert.equal(wynik.hookSpecificOutput.permissionDecision, 'deny');
  });

  it('ignoruje zdarzenia inne niż PreToolUse', () => {
    const wynik = decide(wejscie({ zdarzenie: 'PostToolUse', typ: 'wykonawca-opus', prompt: 'Zaimplementuj ekran.' }));

    assert.deepEqual(wynik, {});
  });

  it('end-to-end: odmawia, dopisuje dziennik i kończy z kodem 0', () => {
    const dir = mkdtempSync(join(tmpdir(), 'brief-hook-'));
    const odpal = (obiekt) =>
      spawnSync(process.execPath, [SKRYPT], {
        input: JSON.stringify(obiekt),
        encoding: 'utf8',
        env: { ...process.env, HOOK_DATA_DIR: dir },
      });

    const pierwsze = odpal({ ...wejscie({ typ: 'wykonawca-sonnet-xhigh', prompt: 'Zrób to.' }), session_id: 's1' });
    assert.equal(pierwsze.status, 0);
    assert.equal(JSON.parse(pierwsze.stdout).hookSpecificOutput.permissionDecision, 'deny');

    const drugie = odpal({
      ...wejscie({ typ: 'wykonawca-opus', prompt: 'Zrób to.' }),
      session_id: 's2',
      agent_type: 'wykonawca',
    });
    assert.equal(drugie.status, 0);
    assert.equal(JSON.parse(drugie.stdout).hookSpecificOutput.permissionDecision, 'deny');

    const linie = readFileSync(join(dir, 'brief-hook.jsonl'), 'utf8')
      .trim()
      .split('\n')
      .map((linia) => JSON.parse(linia));
    assert.equal(linie.length, 2);
    assert.equal(linie[0].regula, 'opus-bez-niezmiennika');
    assert.equal(linie[0].zleca, 'architekt');
    assert.equal(linie[0].session, 's1');
    assert.equal(linie[0].subagent_type, 'wykonawca-sonnet-xhigh');
    assert.equal(linie[1].regula, 'opus-bez-niezmiennika');
    assert.equal(linie[1].zleca, 'wykonawca');
    assert.ok(!Number.isNaN(Date.parse(linie[0].t)));
  });

  it('end-to-end: niepoprawny JSON kończy się kodem 0', () => {
    const dir = mkdtempSync(join(tmpdir(), 'brief-hook-'));

    const wynik = spawnSync(process.execPath, [SKRYPT], {
      input: 'to nie jest JSON {{{',
      encoding: 'utf8',
      env: { ...process.env, HOOK_DATA_DIR: dir },
    });

    assert.equal(wynik.status, 0);
    assert.equal(wynik.stdout, '');
  });
});
