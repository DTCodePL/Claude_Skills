// Statusline Claude Code (sesje terminalowe): pokazuje zużycie okna 5 h i tygodnia i zasila wspólny
// plik stanu limitów (limity-stan.mjs), z którego czyta hook limity-hook.mjs — reguła 2 w ~/.claude/CLAUDE.md.
// Claude Code podaje rate_limits tylko abonentom Pro/Max i dopiero po pierwszej odpowiedzi API w sesji.
import { readFileSync } from 'node:fs';
import { writeState } from './limity-stan.mjs';

function readStdin() {
  try {
    return JSON.parse(readFileSync(0, 'utf8'));
  } catch {
    return {};
  }
}

function pickWindow(w) {
  if (!w || typeof w.used_percentage !== 'number') return null;
  return { used_percentage: w.used_percentage, resets_at: w.resets_at ?? null };
}

function hhmm(epochSeconds) {
  if (!epochSeconds) return '?';
  const d = new Date(epochSeconds * 1000);
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

const input = readStdin();
const now = Math.floor(Date.now() / 1000);
const rl = input.rate_limits;
const parts = [];

if (rl) {
  const state = {
    updated_at: now,
    source: 'statusline',
    five_hour: pickWindow(rl.five_hour),
    seven_day: pickWindow(rl.seven_day),
  };
  writeState(state);
  if (state.five_hour) parts.push(`5h ${Math.round(state.five_hour.used_percentage)}% ↻${hhmm(state.five_hour.resets_at)}`);
  if (state.seven_day) parts.push(`tydz. ${Math.round(state.seven_day.used_percentage)}%`);
} else {
  parts.push('limity: brak danych');
}

const ctx = input.context_window?.used_percentage;
if (typeof ctx === 'number') parts.push(`kontekst ${Math.round(ctx)}%`);
if (input.model?.display_name) parts.unshift(input.model.display_name);

process.stdout.write(parts.join(' · '));
