// Przypomina architektowi, że czyta za dużo sam (PostToolUse).
//
// Każdy wczytany znak zostaje w kontekście architekta do kompakcji i jest
// czytany w każdej turze, więc zbieranie faktów z kilku plików ma zlecać
// tańszym liniom (reguła 15). Liczy tylko sesję główną w projektach DTCode,
// a raporty workerów pomija, bo ich odbiór to obowiązek, nie samodzielne czytanie.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

const OKNO_MS = 30 * 60 * 1000;
const LIMIT_ZNAKOW = 80_000;

const DTCODE_RE = /[\\/]projects[\\/]DTCode([\\/]|$)/i;
// Czytanie przez powłokę: podgląd, stronicowanie, szukanie, listowanie.
const ODCZYT_RE = /\b(cat|sed|head|tail|grep|rg|less|type|Get-Content|Select-String|gc|ls|dir|find|Get-ChildItem|wc)\b/i;
// Polecenia robocze z dużym wyjściem to praca, nie samodzielne czytanie.
const ROBOCZE_RE = /worker-run|fala-odbior|ado-wi|\bgit\b|\bnpm\b|\bnpx\b|\bng\b|dotnet|vitest|eslint|prettier|python|node\b/i;
const RAPORT_RE = /[\\/](tasks|worker-status)[\\/]/i;

function isRead(input) {
  const tool = input.tool_name;
  if (tool === 'Read' || tool === 'Grep' || tool === 'Glob') return true;
  if (tool === 'Bash' || tool === 'PowerShell') {
    const command = input.tool_input?.command ?? '';
    return ODCZYT_RE.test(command) && !ROBOCZE_RE.test(command);
  }
  return false;
}

function isWorkerReport(input) {
  if (RAPORT_RE.test(input.tool_input?.file_path ?? '')) return true;
  return RAPORT_RE.test(input.tool_input?.command ?? '');
}

function reminder(total) {
  const k = Math.round(total / 1000);
  const t = Math.round(total / 3300);
  return `[czytanie] W ostatnich 30 min wczytałeś sam ok. ${k} tys. znaków (~${t} tys. tokenów). Każdy zostaje w kontekście do kompakcji i jest czytany w każdej turze. Fakty z kilku plików zleć \`zwiadowca\` (Haiku, praktycznie bez kosztu puli) albo Gemini Helium \`low\`, żeby wróciły ścieżki z cytatami linii. Sam czytaj fragmenty (offset/limit, grep -n), a szkic dokumentu zleć wykonawcy. Reguła 15.`;
}

// Czysta decyzja: null, gdy wywołania nie liczymy; inaczej tekst przypomnienia
// (albo null, gdy próg lub cooldown nie pozwala) i nowy stan do zapisania.
// Stan: { odczyty: [[czas_ms, znaki], …], ostatniePrzypomnienie: ms albo null }.
export function decide(input, nowMs, prev) {
  if (input?.agent_id) return null;
  if (!DTCODE_RE.test(input?.cwd ?? '')) return null;
  if (!isRead(input)) return null;
  if (isWorkerReport(input)) return null;

  const size = JSON.stringify(input.tool_response ?? '').length;
  const prevReads = Array.isArray(prev?.odczyty) ? prev.odczyty : [];
  const reads = prevReads.filter(([ms]) => nowMs - ms <= OKNO_MS);
  reads.push([nowMs, size]);
  let total = 0;
  for (const [, chars] of reads) total += chars;
  const lastReminder = prev?.ostatniePrzypomnienie ?? null;
  if (total >= LIMIT_ZNAKOW && (lastReminder === null || nowMs - lastReminder >= OKNO_MS)) {
    return { text: reminder(total), state: { odczyty: reads, ostatniePrzypomnienie: nowMs } };
  }
  return { text: null, state: { odczyty: reads, ostatniePrzypomnienie: lastReminder } };
}

function dataDir() {
  return process.env.HOOK_DATA_DIR || join(homedir(), '.claude', 'limity');
}

function readState(file) {
  try {
    return JSON.parse(readFileSync(file, 'utf8'));
  } catch {
    return { odczyty: [], ostatniePrzypomnienie: null };
  }
}

function main(input) {
  if (!input?.session_id) return;
  const dir = dataDir();
  const file = join(dir, 'czytanie', `${input.session_id}.json`);
  const result = decide(input, Date.now(), readState(file));
  if (!result) return;
  try {
    mkdirSync(join(dir, 'czytanie'), { recursive: true });
    writeFileSync(file, JSON.stringify(result.state));
  } catch {
    // stan jest pomocniczy
  }
  if (result.text) {
    process.stdout.write(
      JSON.stringify({ hookSpecificOutput: { hookEventName: 'PostToolUse', additionalContext: result.text } }),
    );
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
