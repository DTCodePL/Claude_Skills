// Podaje do kontekstu sesji, czy harness i reguły repozytorium są zgodne z kopiami (SessionStart).
//
// Źródłem harnessu jest repozytorium Claude_Skills, a ~/.claude dostaje kopie. Hook przy
// starcie sesji uruchamia sprawdzenie i odzywa się tylko wtedy, gdy coś się rozjechało.
// Obie kontrole dzielą jeden budżet czasu. Błąd sprawdzania nigdy nie blokuje sesji,
// w najgorszym razie wraca komunikat "nie sprawdzono".
import { spawnSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

const ZRODLO_DOMYSLNE = 'D:\\projects\\DTCode\\Claude_Skills\\harness';
const LIMIT_DOMYSLNY_MS = 5000;

function limitMs() {
  return Number(process.env.HARNESS_LIMIT_MS) || LIMIT_DOMYSLNY_MS;
}

// Uruchamia skrypt Pythona w czasie, który został do chwili `koniec` (wspólnej dla obu kontroli).
// Zmienna HARNESS_PYTHON pozwala w testach podstawić atrapę.
function uruchomSkrypt(skrypt, argumenty, koniec) {
  const pozostalo = koniec - Date.now();
  if (pozostalo <= 0) return { error: { code: 'BRAK_CZASU' } };
  return spawnSync(process.env.HARNESS_PYTHON ?? 'python', [skrypt, ...argumenty], {
    timeout: pozostalo,
    encoding: 'utf-8',
    windowsHide: true,
  });
}

function pierwszaLinia(tekst) {
  return (tekst ?? '').trim().split(/\r?\n/)[0];
}

function ostatniaLinia(tekst) {
  const linie = (tekst ?? '').trim().split(/\r?\n/);
  return linie[linie.length - 1];
}

function powodBledu(wynik) {
  if (wynik.error?.code === 'BRAK_CZASU') return 'wyczerpano limit czasu poprzedniej kontroli';
  if (wynik.error?.code === 'ETIMEDOUT') return `przekroczono limit ${limitMs() / 1000} s`;
  if (wynik.error?.code === 'ENOENT') return 'brak Pythona';
  if (wynik.error) return wynik.error.message;
  return ostatniaLinia(wynik.stderr) || `kod wyjścia ${wynik.status}`;
}

// Zgodność to pusty wynik. Kod 1 z linią opisu to różnica. Cokolwiek innego to błąd sprawdzania.
function sprawdzHarness(skrypt, koniec) {
  const wynik = uruchomSkrypt(skrypt, ['--sprawdz', '--krotko'], koniec);
  const opis = pierwszaLinia(wynik.stdout);
  if (wynik.error || (wynik.status !== 0 && !opis)) return `[harness] nie sprawdzono: ${powodBledu(wynik)}`;
  return opis ? `[harness] ${opis}` : '';
}

// Kontrakt reguly.py: kod 0 zgodne, 1 różnice (jedna linia opisu), 2 repo nieobjęte (cisza).
// Skrypt dopiero powstaje, więc jego brak to też cisza.
function sprawdzReguly(skrypt, repo, koniec) {
  if (!repo || !existsSync(skrypt)) return '';
  const wynik = uruchomSkrypt(skrypt, ['--check', '--repo', repo, '--krotko'], koniec);
  if (wynik.error) return `[reguly] nie sprawdzono: ${powodBledu(wynik)}`;
  if (wynik.status === 0 || wynik.status === 2) return '';
  const opis = pierwszaLinia(wynik.stdout);
  if (wynik.status === 1 && opis) return `[reguly] ${opis}`;
  return `[reguly] nie sprawdzono: ${powodBledu(wynik)}`;
}

// Sesja może startować w podkatalogu repozytorium, a reguly.py oczekuje jego korzenia:
// idziemy w górę do katalogu z AGENTS.projekt.md albo .git. Bez znalezienia zostaje cwd.
function korzenRepozytorium(cwd) {
  if (!cwd) return cwd;
  let katalog = resolve(cwd);
  while (!existsSync(join(katalog, 'AGENTS.projekt.md')) && !existsSync(join(katalog, '.git'))) {
    const wyzej = dirname(katalog);
    if (wyzej === katalog) return cwd;
    katalog = wyzej;
  }
  return katalog;
}

// Zwraca JSON dla hooka albo pusty napis, gdy nie ma nic do zgłoszenia.
export function main(input) {
  if (input?.hook_event_name !== 'SessionStart') return '';
  if (input?.agent_id) return '';
  const zrodlo = process.env.DTCODE_HARNESS ?? ZRODLO_DOMYSLNE;
  const repo = resolve(zrodlo, '..');
  const koniec = Date.now() + limitMs();
  const komunikaty = [
    sprawdzHarness(join(repo, 'narzedzia', 'harness', 'harness.py'), koniec),
    sprawdzReguly(join(repo, 'narzedzia', 'reguly', 'reguly.py'), korzenRepozytorium(input.cwd), koniec),
  ].filter(Boolean);
  if (komunikaty.length === 0) return '';
  // Zawsze jedna linia, żeby kontekst sesji nie rósł o kolejne wiersze.
  return JSON.stringify({
    hookSpecificOutput: { hookEventName: 'SessionStart', additionalContext: komunikaty.join(' · ') },
  });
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
