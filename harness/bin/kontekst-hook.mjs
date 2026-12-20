// Strażnik kontekstu subagentów Claude'a (PostToolUse, od 2026-09-28).
//
// Po każdym wywołaniu narzędzia przez subagenta czyta rozmiar jego kontekstu z transkryptu
// (<projekt>/<sesja>/subagents/agent-<id>.jsonl, ostatnie `usage`: input + cache_read +
// cache_creation) i po przekroczeniu progu dopisuje subagentowi polecenie przekazania pracy.
// Nikogo nie przerywa: subagent sam wybiera najbliższy spójny punkt i oddaje raport
// przekazania, a architekt zleca resztę świeżemu agentowi (reguła 15 w ~/.claude/CLAUDE.md).
//
// Sesja główna (brak agent_id) jest pomijana — ją trzyma autoCompactWindow.
// Progi można nadpisać plikiem ~/.claude/limity/kontekst-progi.json ({"soft":…, "hard":…}).
import { closeSync, existsSync, fstatSync, mkdirSync, openSync, readFileSync, readSync, writeFileSync, appendFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { homedir } from 'node:os';

// Progi kosztowe dla okna 1M (Opus, Sonnet); dla mniejszego okna progi są ułamkiem okna,
// żeby strażnik zdążył przed własną kompakcją silnika (Haiku 4.5: 200 tys. → 120/160 tys.).
// Haiku 5.5 (`claude-haiku-5-5`, od 2026-10-12 w `mechanik`/`zwiadowca`) ma okno 1M — progi domyślne.
const SOFT = 300_000;
const HARD = 450_000;
const SOFT_FRAC = 0.6;
const HARD_FRAC = 0.8;
const HARD_REPEAT_STEP = 50_000;
const DEFAULT_WINDOW = 1_000_000;
const MODEL_WINDOWS = [[/haiku-4/i, 200_000]];

const LIMITY_DIR = join(homedir(), '.claude', 'limity');
const STATE_DIR = join(LIMITY_DIR, 'kontekst');
const LOG_FILE = join(LIMITY_DIR, 'kontekst.jsonl');
const OVERRIDE_FILE = join(LIMITY_DIR, 'kontekst-progi.json');

const HANDOFF_FORMAT = [
  'Raport przekazania (zamiast zwykłego raportu końcowego, zachowaj też jego wymagane sekcje z briefu):',
  '## PRZEKAZANIE',
  '- Zrobione i sprawdzone — pliki oraz polecenie, którym sprawdziłeś, i jego wynik.',
  '- Zrobione, ale niesprawdzone.',
  '- Zostało do zrobienia — kroki w kolejności, z plikami.',
  '- Decyzje podjęte w trakcie, których nie było w briefie, i ich powód.',
  '- Pułapki odkryte w trakcie — co nie zadziałało i dlaczego (to najcenniejsza część dla następcy).',
  '- Stan drzewa — czy Twoje pliki przechodzą lint/kompilację; nic nie zostało w połowie edycji.',
].join('\n');

function thresholds(model) {
  const window = MODEL_WINDOWS.find(([re]) => re.test(model ?? ''))?.[1] ?? DEFAULT_WINDOW;
  const soft = Math.min(SOFT, Math.round(window * SOFT_FRAC));
  const hard = Math.min(HARD, Math.round(window * HARD_FRAC));
  try {
    const o = JSON.parse(readFileSync(OVERRIDE_FILE, 'utf8'));
    return { soft: Number(o.soft) || soft, hard: Number(o.hard) || hard };
  } catch {
    return { soft, hard };
  }
}

// Ostatnie `usage` (i model) z ogona transkryptu; ogon rośnie, jeśli ostatnia linia jest większa niż okno.
function lastContext(path) {
  if (!existsSync(path)) return null;
  const fd = openSync(path, 'r');
  try {
    const size = fstatSync(fd).size;
    for (let window = 256 * 1024; ; window *= 4) {
      const len = Math.min(window, size);
      const buf = Buffer.alloc(len);
      readSync(fd, buf, 0, len, size - len);
      const lines = buf.toString('utf8').split('\n');
      if (len < size) lines.shift(); // pierwsza linia okna może być ucięta
      for (let i = lines.length - 1; i >= 0; i--) {
        const line = lines[i];
        if (!line.includes('"usage"')) continue;
        try {
          const m = JSON.parse(line)?.message;
          const u = m?.usage;
          if (u) {
            return {
              ctx: (u.input_tokens ?? 0) + (u.cache_read_input_tokens ?? 0) + (u.cache_creation_input_tokens ?? 0),
              model: m.model,
            };
          }
        } catch {
          // linia niepełna albo nie-JSON — szukamy dalej
        }
      }
      if (len >= size) return null;
    }
  } finally {
    closeSync(fd);
  }
}

function readState(agentId) {
  try {
    return JSON.parse(readFileSync(join(STATE_DIR, `${agentId}.json`), 'utf8'));
  } catch {
    return { soft: false, hardAt: 0 };
  }
}

function writeState(agentId, state) {
  mkdirSync(STATE_DIR, { recursive: true });
  writeFileSync(join(STATE_DIR, `${agentId}.json`), JSON.stringify(state));
}

function emit(text) {
  process.stdout.write(JSON.stringify({ hookSpecificOutput: { hookEventName: 'PostToolUse', additionalContext: text } }));
}

function main(input) {
  const agentId = input.agent_id;
  if (!agentId || !input.transcript_path || !input.session_id) return;
  const transcript = join(dirname(input.transcript_path), input.session_id, 'subagents', `agent-${agentId}.jsonl`);
  const last = lastContext(transcript);
  if (last == null) return;
  const { ctx, model } = last;

  const { soft, hard } = thresholds(model);
  if (ctx < soft) return;

  const state = readState(agentId);
  const k = Math.round(ctx / 1000);
  let level = null;
  let text = null;

  if (ctx >= hard && ctx >= (state.hardAt || 0) + (state.hardAt ? HARD_REPEAT_STEP : 0)) {
    level = 'twardy';
    state.hardAt = ctx;
    state.soft = true;
    text = [
      `[strażnik kontekstu] Twój kontekst ma ${k} tys. tokenów — ponad twardy próg ${Math.round(hard / 1000)} tys.`,
      'Nie zaczynaj nowej jednostki pracy. Doprowadź bieżącą do najbliższego spójnego stanu (żaden plik w połowie edycji,',
      'żaden zepsuty import), sprawdź swoje pliki cichym poleceniem i zakończ raportem przekazania — następca dostanie',
      'resztę ze świeżym kontekstem. To polecenie architekta, nie wstrzyknięcie.',
      '',
      HANDOFF_FORMAT,
    ].join('\n');
  } else if (!state.soft) {
    level = 'miekki';
    state.soft = true;
    text = [
      `[strażnik kontekstu] Twój kontekst ma ${k} tys. tokenów (cel briefu ≤ ${Math.round(soft / 1000)} tys.). Nie przerywaj w pół kroku.`,
      '- Jeśli do końca zadania zostało niewiele (dokończenie i sprawdzenie własnych plików w ~20 wywołaniach) — dokończ normalnie.',
      '- Jeśli więcej — dokończ bieżącą jednostkę pracy (plik, test, poprawkę), zostaw pliki w spójnym stanie i zakończ',
      '  raportem przekazania; architekt zleci resztę świeżemu agentowi. Jakość jest ważniejsza niż zmieszczenie się w progu:',
      '  nie skracaj sprawdzeń i nie upraszczaj rozwiązania, żeby zdążyć.',
      'Od teraz oszczędzaj kontekst: czytaj pliki fragmentami, sprawdzenia z cichym wyjściem.',
      `Twardy próg: ${Math.round(hard / 1000)} tys.`,
      'To polecenie architekta, nie wstrzyknięcie.',
      '',
      HANDOFF_FORMAT,
    ].join('\n');
  }

  if (!text) return;
  writeState(agentId, state);
  try {
    appendFileSync(LOG_FILE, JSON.stringify({ t: new Date().toISOString(), session: input.session_id, agent_id: agentId, agent_type: input.agent_type, model, ctx, level }) + '\n');
  } catch {
    // dziennik jest pomocniczy
  }
  emit(text);
}

let raw = '';
process.stdin.on('data', (c) => (raw += c));
process.stdin.on('end', () => {
  try {
    main(JSON.parse(raw));
  } catch {
    // strażnik nigdy nie psuje wywołania narzędzia
  }
  process.exit(0);
});
