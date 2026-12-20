// Wspólny stan limitów Claude'a dla limity-hook.mjs i limity-statusline.mjs.
// Źródła, w kolejności: świeży plik stanu (≤ MAX_AGE_S) → endpoint /api/oauth/usage (ten sam, z którego
// korzysta /usage; token OAuth z ~/.claude/.credentials.json, tylko odczyt, nigdy nie logowany) →
// ostatni zapisany stan oznaczony jako nieświeży. Statusline zasila plik w sesjach terminalowych;
// w rozszerzeniu VS Code statusline się nie uruchamia, więc tam stan pobiera hook.
import { readFileSync, writeFileSync, renameSync, mkdirSync, appendFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const DIR = join(homedir(), '.claude', 'limity');
const STATE = join(DIR, 'stan.json');
const HISTORY = join(DIR, 'historia.jsonl');
const CREDENTIALS = join(homedir(), '.claude', '.credentials.json');
const USAGE_URL = 'https://api.anthropic.com/api/oauth/usage';

export const MAX_AGE_S = 90;

function readJson(path) {
  try {
    return JSON.parse(readFileSync(path, 'utf8'));
  } catch {
    return null;
  }
}

export function readRawState() {
  return readJson(STATE);
}

function floorPct(w) {
  return Math.floor(w?.used_percentage ?? -1);
}

export function writeState(state) {
  try {
    mkdirSync(DIR, { recursive: true });
    const previous = readRawState();
    const tmp = `${STATE}.${process.pid}.tmp`;
    writeFileSync(tmp, JSON.stringify(state));
    renameSync(tmp, STATE);
    const changed =
      !previous ||
      floorPct(previous.five_hour) !== floorPct(state.five_hour) ||
      floorPct(previous.seven_day) !== floorPct(state.seven_day) ||
      previous.five_hour?.resets_at !== state.five_hour?.resets_at;
    if (changed) {
      appendFileSync(
        HISTORY,
        JSON.stringify({ t: state.updated_at, src: state.source, h5: state.five_hour, d7: state.seven_day }) + '\n',
      );
    }
  } catch {
    // Brak zapisu oznacza tylko brak sygnału — nigdy nie wywraca statusline'a ani hooka.
  }
}

function fromApiWindow(w) {
  if (!w || typeof w.utilization !== 'number') return null;
  const resets = w.resets_at ? Math.floor(Date.parse(w.resets_at) / 1000) : null;
  return { used_percentage: w.utilization, resets_at: Number.isFinite(resets) ? resets : null };
}

async function fetchUsage(now) {
  const cred = readJson(CREDENTIALS)?.claudeAiOauth;
  if (!cred?.accessToken || (cred.expiresAt && cred.expiresAt <= Date.now())) return null;
  try {
    const res = await fetch(USAGE_URL, {
      headers: {
        Authorization: `Bearer ${cred.accessToken}`,
        'anthropic-beta': 'oauth-2025-04-20',
        'Content-Type': 'application/json',
      },
      signal: AbortSignal.timeout(4000),
    });
    if (!res.ok) return null;
    const body = await res.json();
    return {
      updated_at: now,
      source: 'api',
      five_hour: fromApiWindow(body.five_hour),
      seven_day: fromApiWindow(body.seven_day),
    };
  } catch {
    return null;
  }
}

// Zwraca { state, fresh } albo null, gdy nigdy nie było odczytu.
export async function currentState(now) {
  const saved = readRawState();
  if (saved?.updated_at && now - saved.updated_at <= MAX_AGE_S) return { state: saved, fresh: true };
  const fetched = await fetchUsage(now);
  if (fetched) {
    writeState(fetched);
    return { state: fetched, fresh: true };
  }
  return saved ? { state: saved, fresh: false } : null;
}
