// Pilnuje routingu briefów przy starcie subagenta (PreToolUse).
//
// Brief opusowy bez plików niezmiennika nie startuje, chyba że ma jawny
// znacznik z powodem w treści (reguła 3).
// Każdą odmowę dopisuje do dziennika, żeby dało się policzyć odrzuty.
import { appendFileSync, mkdirSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const TEKST_OPUS = "[reguła 3] Brief {typ} wymienia imiennie pliki niezmiennika z uzasadnieniem dla każdego (sekcja „Pliki niezmiennika”) albo ma znacznik `[za trudny dla Sonneta: …]`. Ekran, style, i18n, warstwa wizualna, audyt ani recenzja bez niezmiennika nie idą na Opusa: wykonawcę kwalifikujesz według reguły 3, recenzenta z innej rodziny niż autor według reguły 13.";

const NIEZMIENNIK_RE = /pliki? niezmiennika/i;
// Znacznik liczy się tylko z treścią (min. 3 znaki), bo pusty
// to próba obejścia reguły bez podania powodu.
const ZA_TRUDNY_RE = /\[za trudny dla Sonneta:\s*[^\]]{3,}\]/i;

function deny(reason) {
  return {
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: 'deny',
      permissionDecisionReason: reason,
    },
  };
}

// Czysta decyzja: `{}` przepuszcza wywołanie, odmowa je blokuje z powodem.
export function decide(input) {
  if (input?.hook_event_name !== 'PreToolUse') return {};
  if (input.tool_name !== 'Agent' && input.tool_name !== 'Task') return {};
  const subagentType = input.tool_input?.subagent_type;
  const prompt = input.tool_input?.prompt ?? '';
  if (subagentType === 'wykonawca-opus' || subagentType === 'wykonawca-sonnet-xhigh') {
    if (NIEZMIENNIK_RE.test(prompt)) return {};
    if (ZA_TRUDNY_RE.test(prompt)) return {};
    return deny(TEKST_OPUS.replace('{typ}', subagentType));
  }
  return {};
}

function dataDir() {
  return process.env.HOOK_DATA_DIR || join(homedir(), '.claude', 'limity');
}

function main(input) {
  const output = decide(input);
  process.stdout.write(JSON.stringify(output));
  if (output.hookSpecificOutput?.permissionDecision !== 'deny') return;
  const subagentType = input.tool_input?.subagent_type;
  try {
    const dir = dataDir();
    mkdirSync(dir, { recursive: true });
    appendFileSync(
      join(dir, 'brief-hook.jsonl'),
      JSON.stringify({
        t: new Date().toISOString(),
        session: input.session_id,
        zleca: input.agent_type ?? 'architekt',
        subagent_type: subagentType,
        regula: 'opus-bez-niezmiennika',
      }) + '\n',
    );
  } catch {
    // dziennik jest pomocniczy
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  let raw = '';
  process.stdin.on('data', (chunk) => (raw += chunk));
  process.stdin.on('end', () => {
    try {
      main(JSON.parse(raw));
    } catch {
      // hook nigdy nie psuje wywołania narzędzia
    }
    process.exit(0);
  });
}
