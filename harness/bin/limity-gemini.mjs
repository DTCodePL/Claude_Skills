// Segment Gemini do linii [pule] w limity-hook.mjs (od 2026-11-02).
// Czyta %USERPROFILE%\.claude\limity\gemini-konta.json (pisany przez worker-run.ps1
// po przebiegach gemini) i zwraca krotki stan kont A (windows) i B (wsl).
// ESM, bez zaleznosci. Nigdy nie rzuca z geminiSegment.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

export function geminiKontaPath() {
  return process.env.LIMITY_GEMINI_KONTA_PATH || join(process.env.USERPROFILE || '', '.claude', 'limity', 'gemini-konta.json');
}

function hhmm(epochSeconds) {
  const d = new Date(epochSeconds * 1000);
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

function ddmm(epochSeconds) {
  const d = new Date(epochSeconds * 1000);
  return `${String(d.getDate()).padStart(2, '0')}.${String(d.getMonth() + 1).padStart(2, '0')}`;
}

function isSameLocalDay(aSec, bSec) {
  const a = new Date(aSec * 1000);
  const b = new Date(bSec * 1000);
  return a.getFullYear() === b.getFullYear() && a.getMonth() === b.getMonth() && a.getDate() === b.getDate();
}

function parseEpochSec(value) {
  if (typeof value !== 'string') return null;
  const ms = Date.parse(value);
  if (Number.isNaN(ms)) return null;
  return Math.floor(ms / 1000);
}

function sectionState(section, now) {
  const blockedSec = parseEpochSec(section?.blockedUntil);
  if (blockedSec !== null) {
    if (blockedSec > now) {
      if (isSameLocalDay(blockedSec, now)) return `zablokowane do ${hhmm(blockedSec)}`;
      return `zablokowane do ${ddmm(blockedSec)} ${hhmm(blockedSec)}`;
    }
    if (isSameLocalDay(blockedSec, now)) return `po resecie ${hhmm(blockedSec)}`;
    return `po resecie ${ddmm(blockedSec)} ${hhmm(blockedSec)}`;
  }
  const msg = section?.blockedMessage;
  if (typeof msg === 'string' && msg.trim() !== '') {
    return '429 bez czasu resetu';
  }
  const okSec = parseEpochSec(section?.lastOkAt);
  if (okSec !== null) {
    if (isSameLocalDay(okSec, now)) return `ok ${hhmm(okSec)}`;
    return `ok ${ddmm(okSec)}`;
  }
  return 'brak sygnału';
}

// now w sekundach epoch. Zwraca "Gemini: A <stan>, B <stan>".
export function geminiPart(data, now) {
  const a = sectionState(data?.windows, now);
  const b = sectionState(data?.wsl, now);
  return `Gemini: A ${a}, B ${b}`;
}

// Czyta plik kont. Brak pliku to brak sygnalu (jak puste dane); kazdy inny
// blad (JSON, odczyt) to pusty segment. Nigdy nie rzuca.
export function geminiSegment(now) {
  try {
    const raw = readFileSync(geminiKontaPath(), 'utf8');
    const data = JSON.parse(raw);
    return geminiPart(data, now);
  } catch (e) {
    if (e && e.code === 'ENOENT') {
      try {
        return geminiPart({}, now);
      } catch {
        return '';
      }
    }
    return '';
  }
}
