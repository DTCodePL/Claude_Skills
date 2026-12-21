// Podaje do kontekstu sesji wynik zużycia tygodniowego limitu Claude'a (SessionStart).
//
// Pomiar ma się robić sam raz na zakończony tydzień, więc hook przy starcie
// sesji głównej sprawdza, czy od ostatniego zgłoszenia skończył się nowy tydzień
// limitu (reset: niedziela 04:00 czasu lokalnego). Jeśli tak, liczy tabelę
// skryptem pula-tygodnie.py, zapisuje ją do pliku i dopina wynik do sesji.
//
// Liczenie trwa kilkadziesiąt sekund, więc settings-hooks.json uruchamia ten hook
// w tle ("async"). Sesja startuje od razu, a wynik dociera przy następnej wiadomości.
import { execSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

export const DTCODE_RE = /[\\/]projects[\\/]DTCode([\\/]|$)/i;

const BAZA =
  'Punkty liczone od limitu planu Ultra (od 10.12), także dla wcześniejszych tygodni. ' +
  'Baza sprzed zmian routingu z 2.12 (tydzień 22–29.11): architekt 30,5 pp, wykonawca bez Figmy 6,4 pp, ' +
  'wykonawca z Figmą 2,6 pp, wykonawca-opus 9,6 pp, razem 51 pp. Porównaj, dopisz krótki wpis do ' +
  'D:\\projects\\DTCode\\Claude_Skills\\docs\\routing-historia.md (sekcja „Pula Claude\'a”) i sprawdź ' +
  'w rejestrze rundy korekt. Jeśli rundy albo potwierdzone defekty wzrosły po zmianach z 2.12, ' +
  'zgłoś właścicielowi, którą zmianę cofnąć.';

function dwa(n) {
  return String(n).padStart(2, '0');
}

// Najbliższa niedziela 04:00 czasu lokalnego, która już minęła (początek bieżącego tygodnia).
function poczatekBiezacegoTygodnia(teraz) {
  const start = new Date(teraz);
  start.setHours(4, 0, 0, 0);
  start.setDate(start.getDate() - start.getDay());
  if (start > teraz) start.setDate(start.getDate() - 7);
  return start;
}

// Czysta decyzja: dane zgłaszanego tygodnia albo null, gdy nie ma czego zgłaszać.
export function decide(input, teraz, stan) {
  if (input?.hook_event_name !== 'SessionStart') return null;
  if (input?.agent_id) return null;
  if (!DTCODE_RE.test(input?.cwd ?? '')) return null;
  const start = poczatekBiezacegoTygodnia(teraz);
  start.setDate(start.getDate() - 7);
  const poczatek = `${start.getFullYear()}-${dwa(start.getMonth() + 1)}-${dwa(start.getDate())}`;
  if (stan?.ostatniZgloszony && stan.ostatniZgloszony >= poczatek) return null;
  const koniec = new Date(start);
  koniec.setDate(koniec.getDate() + 7);
  return { poczatek, od: `${dwa(start.getDate())}.${dwa(start.getMonth() + 1)}`, do: `${dwa(koniec.getDate())}.${dwa(koniec.getMonth() + 1)}` };
}

// Liczy tabelę, zapisuje pliki i zwraca JSON dla hooka albo pusty napis, gdy nic nie zgłasza.
export function main(input, teraz = new Date()) {
  const katalog = process.env.HOOK_DATA_DIR ?? join(homedir(), '.claude', 'limity');
  let stan = null;
  try {
    stan = JSON.parse(readFileSync(join(katalog, 'pomiar-tygodnia.json'), 'utf-8'));
  } catch {
    stan = null;
  }
  const decyzja = decide(input, teraz, stan);
  if (!decyzja) return '';
  const skrypt = join(dirname(fileURLToPath(import.meta.url)), 'pula-tygodnie.py');
  let tabela;
  try {
    // Jedna linia polecenia, żeby PULA_PYTHON mógł wskazać też atrapę testową (.cmd).
    tabela = execSync(`"${process.env.PULA_PYTHON ?? 'python'}" "${skrypt}" --tygodnie 2`, {
      timeout: 60_000,
      encoding: 'utf-8',
      stdio: ['ignore', 'pipe', 'ignore'],
    });
  } catch {
    // Bez wyniku nie zapisuję stanu, żeby pomiar spróbował przy następnym starcie sesji.
    return '';
  }
  const sciezka = join(katalog, 'pomiar-tygodnia', `${decyzja.poczatek}.txt`);
  mkdirSync(dirname(sciezka), { recursive: true });
  writeFileSync(sciezka, tabela, 'utf-8');
  writeFileSync(join(katalog, 'pomiar-tygodnia.json'), JSON.stringify({ ostatniZgloszony: decyzja.poczatek }) + '\n', 'utf-8');
  const tekst =
    `[pomiar tygodnia] Skończył się tydzień limitu ${decyzja.od}–${decyzja.do}. ` +
    `Wynik (pp tygodnia, stawka 24,4 $/pp; plik: ${sciezka}):\n${tabela.trimEnd()}\n${BAZA}`;
  return JSON.stringify({ hookSpecificOutput: { hookEventName: 'SessionStart', additionalContext: tekst } });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  let raw = '';
  process.stdin.on('data', (chunk) => (raw += chunk));
  process.stdin.on('end', () => {
    try {
      const out = main(JSON.parse(raw));
      if (out) process.stdout.write(out);
    } catch {
      // hook nigdy nie psuje startu sesji
    }
    process.exit(0);
  });
}
