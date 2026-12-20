// Hook SessionStart: usuwa z D:\projects\DTCode\_robocze foldery zadań nieruszane dłużej niż N dni.
//
// Konwencja (od 2026-10-19): pliki pracy, których nie da się trzymać w scratchpadzie sesji (brief i diff
// dla workera — `agy` czyta tylko D:\projects\DTCode; katalog QA Sphere, który musi przeżyć sesję), leżą
// w D:\projects\DTCode\_robocze\<nr>-<rodzaj>\. Skille sprzątają je przy zamknięciu zadania; ten hook jest
// siatką bezpieczeństwa dla zadań przerwanych przed zamknięciem.
//
// - „Nieruszany” = najnowszy plik w drzewie folderu starszy niż N dni (nie data samego folderu).
// - Folder z plikiem `.zachowaj` w korzeniu jest pomijany.
// - Dowiązania i junction nie są śledzone ani usuwane przez cel — usuwany jest tylko sam wpis.
// - Nigdy nie przerywa startu sesji: każdy błąd kończy się exit 0.
//
// Zmienne: SPRZATANIE_ROBOCZE_DIR (domyślnie D:\projects\DTCode\_robocze), SPRZATANIE_ROBOCZE_DNI (14).
// Argument --dry-run: tylko wypisuje, co by usunął.

import { lstatSync, readdirSync, rmSync, existsSync, appendFileSync, mkdirSync } from 'node:fs';
import { join, resolve, sep } from 'node:path';
import { homedir } from 'node:os';

const ROOT = resolve(process.env.SPRZATANIE_ROBOCZE_DIR || 'D:\\projects\\DTCode\\_robocze');
const DAYS = Number(process.env.SPRZATANIE_ROBOCZE_DNI || 14);
const DRY = process.argv.includes('--dry-run');
const LOG_DIR = join(homedir(), '.claude', 'limity');
const cutoff = Date.now() - DAYS * 24 * 60 * 60 * 1000;

// true, gdy w drzewie jest cokolwiek nowszego niż cutoff — przerywa przy pierwszym trafieniu.
function hasRecent(dir) {
  let entries;
  try {
    entries = readdirSync(dir, { withFileTypes: true });
  } catch {
    return true; // nie da się przeczytać → nie ruszamy
  }
  for (const e of entries) {
    const p = join(dir, e.name);
    let st;
    try {
      st = lstatSync(p);
    } catch {
      return true;
    }
    if (st.mtimeMs > cutoff) return true;
    if (st.isDirectory() && !st.isSymbolicLink() && hasRecent(p)) return true;
  }
  return false;
}

function main() {
  if (!Number.isFinite(DAYS) || DAYS < 1) return;
  if (!existsSync(ROOT)) return;

  const removed = [];
  for (const e of readdirSync(ROOT, { withFileTypes: true })) {
    const p = join(ROOT, e.name);
    if (!resolve(p).startsWith(ROOT + sep)) continue;
    let st;
    try {
      st = lstatSync(p);
    } catch {
      continue;
    }
    if (!st.isDirectory() || st.isSymbolicLink()) continue;
    if (existsSync(join(p, '.zachowaj'))) continue;
    if (st.mtimeMs > cutoff || hasRecent(p)) continue;

    if (DRY) {
      removed.push(e.name);
      continue;
    }
    try {
      rmSync(p, { recursive: true, force: true, maxRetries: 2 });
      removed.push(e.name);
    } catch {
      // zablokowany plik — spróbuje przy następnym starcie sesji
    }
  }

  if (removed.length === 0) return;

  if (!DRY) {
    try {
      mkdirSync(LOG_DIR, { recursive: true });
      appendFileSync(
        join(LOG_DIR, 'sprzatanie-robocze.jsonl'),
        JSON.stringify({ ts: new Date().toISOString(), root: ROOT, days: DAYS, removed }) + '\n',
      );
    } catch {
      // dziennik jest pomocniczy
    }
  }

  const verb = DRY ? 'Do usunięcia' : 'Usunięto';
  const msg = `[sprzątanie _robocze] ${verb} ${removed.length} (nieruszane > ${DAYS} dni): ${removed.join(', ')}`;
  process.stdout.write(DRY ? msg + '\n' : JSON.stringify({ systemMessage: msg }) + '\n');
}

try {
  main();
} catch {
  // nigdy nie blokuj startu sesji
}
process.exit(0);
