// Testy limity-gemini.mjs - node:assert, bez sieci, bez prawdziwego ~/.claude.
// Uruchomienie: node limity-gemini.tests.mjs
import assert from 'node:assert';
import { writeFileSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { geminiKontaPath, geminiPart, geminiSegment } from './limity-gemini.mjs';

let total = 0;
let passed = 0;
const failures = [];

function check(name, fn) {
  total++;
  try {
    fn();
    passed++;
  } catch (e) {
    failures.push(`${name}: ${e.message}`);
  }
}

// Staly czas lokalny 2026-11-02 12:00 - odporny na polnoc i strefy.
const nowDate = new Date(2026, 10, 2, 12, 0, 0);
const now = Math.floor(nowDate.getTime() / 1000);
const isoTodayFuture = new Date(2026, 10, 2, 13, 30, 0).toISOString();
const isoOtherFuture = new Date(2026, 10, 3, 10, 15, 0).toISOString();
const isoPast = new Date(2026, 10, 2, 11, 0, 0).toISOString();
const isoPastYesterday = new Date(2026, 10, 1, 22, 45, 0).toISOString();
const isoOkToday = new Date(2026, 10, 2, 9, 20, 0).toISOString();
const isoOkOther = new Date(2026, 9, 30, 15, 0, 0).toISOString();

const BRAK = 'brak sygnału';

// --- geminiPart: kazdy stan dla A (windows) i B (wsl) ---
check('A blokada dzis', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: isoTodayFuture }, wsl: {} }, now), `Gemini: A zablokowane do 13:30, B ${BRAK}`);
});
check('B blokada dzis', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { blockedUntil: isoTodayFuture } }, now), `Gemini: A ${BRAK}, B zablokowane do 13:30`);
});
check('A blokada nie-dzis', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: isoOtherFuture }, wsl: {} }, now), `Gemini: A zablokowane do 03.11 10:15, B ${BRAK}`);
});
check('B blokada nie-dzis', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { blockedUntil: isoOtherFuture } }, now), `Gemini: A ${BRAK}, B zablokowane do 03.11 10:15`);
});
check('A po resecie', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: isoPast }, wsl: {} }, now), `Gemini: A po resecie 11:00, B ${BRAK}`);
});
check('B po resecie', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { blockedUntil: isoPast } }, now), `Gemini: A ${BRAK}, B po resecie 11:00`);
});
check('A po resecie wczoraj', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: isoPastYesterday }, wsl: {} }, now), `Gemini: A po resecie 01.11 22:45, B ${BRAK}`);
});
check('B po resecie wczoraj', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { blockedUntil: isoPastYesterday } }, now), `Gemini: A ${BRAK}, B po resecie 01.11 22:45`);
});
check('A 429 bez czasu', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: null, blockedMessage: 'Individual quota reached.' }, wsl: {} }, now), `Gemini: A 429 bez czasu resetu, B ${BRAK}`);
});
check('B 429 bez czasu', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { blockedUntil: null, blockedMessage: 'x' } }, now), `Gemini: A ${BRAK}, B 429 bez czasu resetu`);
});
check('A ok dzis', () => {
  assert.strictEqual(geminiPart({ windows: { lastOkAt: isoOkToday }, wsl: {} }, now), `Gemini: A ok 09:20, B ${BRAK}`);
});
check('B ok dzis', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { lastOkAt: isoOkToday } }, now), `Gemini: A ${BRAK}, B ok 09:20`);
});
check('A ok nie-dzis', () => {
  assert.strictEqual(geminiPart({ windows: { lastOkAt: isoOkOther }, wsl: {} }, now), `Gemini: A ok 30.10, B ${BRAK}`);
});
check('B ok nie-dzis', () => {
  assert.strictEqual(geminiPart({ windows: {}, wsl: { lastOkAt: isoOkOther } }, now), `Gemini: A ${BRAK}, B ok 30.10`);
});
check('brak sekcji', () => {
  assert.strictEqual(geminiPart({}, now), `Gemini: A ${BRAK}, B ${BRAK}`);
});
check('blokada wygrywa z ok', () => {
  assert.strictEqual(
    geminiPart({ windows: { blockedUntil: isoTodayFuture, lastOkAt: isoOkToday }, wsl: { lastOkAt: isoOkToday } }, now),
    `Gemini: A zablokowane do 13:30, B ok 09:20`
  );
});
check('nieparsowalna blokada to brak', () => {
  assert.strictEqual(geminiPart({ windows: { blockedUntil: 'nie-data' }, wsl: {} }, now), `Gemini: A ${BRAK}, B ${BRAK}`);
});

// --- geminiKontaPath ---
check('kontaPath z env', () => {
  const prev = process.env.LIMITY_GEMINI_KONTA_PATH;
  process.env.LIMITY_GEMINI_KONTA_PATH = 'X:\\tmp\\k.json';
  try {
    assert.strictEqual(geminiKontaPath(), 'X:\\tmp\\k.json');
  } finally {
    if (prev === undefined) delete process.env.LIMITY_GEMINI_KONTA_PATH;
    else process.env.LIMITY_GEMINI_KONTA_PATH = prev;
  }
});
check('kontaPath domyslna', () => {
  const prev = process.env.LIMITY_GEMINI_KONTA_PATH;
  delete process.env.LIMITY_GEMINI_KONTA_PATH;
  try {
    assert.ok(geminiKontaPath().endsWith('gemini-konta.json'));
  } finally {
    if (prev !== undefined) process.env.LIMITY_GEMINI_KONTA_PATH = prev;
  }
});

// --- geminiSegment: plik tymczasowy przez env, nigdy prawdziwy ~/.claude ---
const prevPath = process.env.LIMITY_GEMINI_KONTA_PATH;
const tmpDir = mkdtempSync(join(tmpdir(), 'limity-gemini-'));
try {
  const missing = join(tmpDir, 'nie-ma.json');
  check('brak pliku to brak sygnalu', () => {
    process.env.LIMITY_GEMINI_KONTA_PATH = missing;
    assert.strictEqual(geminiSegment(now), `Gemini: A ${BRAK}, B ${BRAK}`);
  });

  const bad = join(tmpDir, 'zly.json');
  writeFileSync(bad, '{nie-json', 'utf8');
  check('uszkodzony JSON to pusty segment', () => {
    process.env.LIMITY_GEMINI_KONTA_PATH = bad;
    assert.strictEqual(geminiSegment(now), '');
  });

  const good = join(tmpDir, 'ok.json');
  writeFileSync(good, JSON.stringify({ schemaVersion: 1, windows: { lastOkAt: isoOkToday }, wsl: { blockedUntil: isoOtherFuture } }), 'utf8');
  check('poprawny plik', () => {
    process.env.LIMITY_GEMINI_KONTA_PATH = good;
    assert.strictEqual(geminiSegment(now), 'Gemini: A ok 09:20, B zablokowane do 03.11 10:15');
  });
} finally {
  if (prevPath === undefined) delete process.env.LIMITY_GEMINI_KONTA_PATH;
  else process.env.LIMITY_GEMINI_KONTA_PATH = prevPath;
  rmSync(tmpDir, { recursive: true, force: true });
}

if (failures.length > 0) {
  for (const f of failures) console.log(`BLAD: ${f}`);
  console.log(`BLAD ${failures.length} z ${total}`);
  process.exit(1);
}
console.log(`OK ${passed}/${total}`);
