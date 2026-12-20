import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { decide, TEKST_ARCHITEKT, TEKST_WYKONAWCA } from './kompakcja-hook.mjs';

function wejscie({ zdarzenie = 'PreCompact', agent, instrukcje } = {}) {
  const input = { hook_event_name: zdarzenie, session_id: 'sesja-testowa', trigger: 'auto' };
  if (agent !== undefined) input.agent_id = agent;
  if (instrukcje !== undefined) input.custom_instructions = instrukcje;
  return input;
}

describe('kompakcja-hook', () => {
  it('daje instrukcję architekta w sesji głównej', () => {
    assert.equal(decide(wejscie({})), TEKST_ARCHITEKT);
  });

  it('daje instrukcję wykonawcy u subagenta', () => {
    assert.equal(decide(wejscie({ agent: 'a1' })), TEKST_WYKONAWCA);
  });

  it('dokleja instrukcję użytkownika po pustej linii', () => {
    const wynik = decide(wejscie({ instrukcje: 'pamiętaj o migracji bazy' }));

    assert.equal(wynik, `${TEKST_ARCHITEKT}\n\nDodatkowo od użytkownika: pamiętaj o migracji bazy`);
  });

  it('pomija pustą instrukcję użytkownika', () => {
    assert.equal(decide(wejscie({ instrukcje: '' })), TEKST_ARCHITEKT);
  });

  it('mieści teksty w limicie 10 tysięcy znaków', () => {
    assert.ok(TEKST_ARCHITEKT.length < 10_000);
    assert.ok(TEKST_WYKONAWCA.length < 10_000);
  });

  it('nic nie zwraca dla innych zdarzeń', () => {
    assert.equal(decide(wejscie({ zdarzenie: 'PreToolUse' })), '');
    assert.equal(decide({}), '');
  });
});
