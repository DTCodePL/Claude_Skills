import { describe, it } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { decide, main } from './pomiar-tygodnia-hook.mjs';

// Środa 2.12.2026, południe czasu lokalnego: ostatni zakończony tydzień to 22–29.11.
const SRODA = new Date(2026, 11, 2, 12, 0, 0);
const CWD = 'D:\\projects\\DTCode\\apka';

function wejscie({ agent, cwd = CWD, zdarzenie = 'SessionStart' } = {}) {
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

// Atrapa Pythona: ignoruje argumenty i wypisuje stałą tabelę.
function atrapaPythona(katalog) {
  const sciezka = join(katalog, 'atrapa.cmd');
  writeFileSync(sciezka, '@echo off\r\necho GRUPA  PP\r\necho architekt  61.0 pp\r\n');
  return sciezka;
}

describe('pomiar-tygodnia-hook decide', () => {
  it('nic nie zgłasza u subagenta', () => {
    assert.equal(decide(wejscie({ agent: 'a1' }), SRODA, null), null);
  });

  it('nic nie zgłasza poza katalogiem DTCode', () => {
    assert.equal(decide(wejscie({ cwd: 'D:\\projects\\Inne\\apka' }), SRODA, null), null);
  });

  it('nic nie zgłasza dla innych zdarzeń', () => {
    assert.equal(decide(wejscie({ zdarzenie: 'PreToolUse' }), SRODA, null), null);
  });

  it('nic nie zgłasza, gdy tydzień jest już zgłoszony', () => {
    const stan = { ostatniZgloszony: '2026-11-22' };

    assert.equal(decide(wejscie({}), SRODA, stan), null);
  });

  it('zgłasza nowy zakończony tydzień z datami', () => {
    const stan = { ostatniZgloszony: '2026-11-15' };

    assert.deepEqual(decide(wejscie({}), SRODA, stan), { poczatek: '2026-11-22', od: '22.11', do: '29.11' });
  });

  it('zgłasza przy braku pliku stanu', () => {
    assert.deepEqual(decide(wejscie({}), SRODA, null), { poczatek: '2026-11-22', od: '22.11', do: '29.11' });
  });
});

describe('pomiar-tygodnia-hook main', () => {
  it('zapisuje tabelę, stan i zwraca tekst z datami i ścieżką pliku', () => {
    // Przygotowanie: tymczasowy katalog danych i atrapa Pythona.
    const dane = mkdtempSync(join(tmpdir(), 'pomiar-'));
    const python = atrapaPythona(dane);

    // Działanie.
    const out = zeZmiennymi({ HOOK_DATA_DIR: dane, PULA_PYTHON: python }, () => main(wejscie({}), SRODA));

    // Sprawdzenie.
    const json = JSON.parse(out);
    assert.equal(json.hookSpecificOutput.hookEventName, 'SessionStart');
    const tekst = json.hookSpecificOutput.additionalContext;
    const plik = join(dane, 'pomiar-tygodnia', '2026-11-22.txt');
    assert.ok(tekst.includes('22.11–29.11'));
    assert.ok(tekst.includes('61.0 pp'));
    assert.ok(tekst.includes(plik));
    assert.ok(readFileSync(plik, 'utf-8').includes('61.0 pp'));
    assert.deepEqual(JSON.parse(readFileSync(join(dane, 'pomiar-tygodnia.json'), 'utf-8')), {
      ostatniZgloszony: '2026-11-22',
    });
  });

  it('nie uruchamia Pythona, gdy tydzień jest już zgłoszony', () => {
    // Przygotowanie: stan z bieżącym tygodniem i nieistniejący Python.
    const dane = mkdtempSync(join(tmpdir(), 'pomiar-'));
    writeFileSync(join(dane, 'pomiar-tygodnia.json'), JSON.stringify({ ostatniZgloszony: '2026-11-22' }));

    // Działanie.
    const out = zeZmiennymi({ HOOK_DATA_DIR: dane, PULA_PYTHON: join(dane, 'nie-ma-takiego.cmd') }, () =>
      main(wejscie({}), SRODA),
    );

    // Sprawdzenie: pusty wynik, czyli Python w ogóle nie wystartował.
    assert.equal(out, '');
  });

  it('przy błędzie Pythona nic nie zwraca i nie zapisuje stanu', () => {
    // Przygotowanie: nowy tydzień do zgłoszenia, ale Python nie istnieje.
    const dane = mkdtempSync(join(tmpdir(), 'pomiar-'));

    // Działanie.
    const out = zeZmiennymi({ HOOK_DATA_DIR: dane, PULA_PYTHON: join(dane, 'nie-ma-takiego.cmd') }, () =>
      main(wejscie({}), SRODA),
    );

    // Sprawdzenie.
    assert.equal(out, '');
    assert.throws(() => readFileSync(join(dane, 'pomiar-tygodnia.json')));
  });
});
