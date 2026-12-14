import { spawn } from 'node:child_process';
import { mkdtemp, readFile, writeFile } from 'node:fs/promises';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KATALOG_NARZEDZIA = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const SKRYPT_CLI = path.join(KATALOG_NARZEDZIA, 'browser-check.mjs');

// Zapisuje scenariusz w katalogu tymczasowym i uruchamia na nim CLI.
// Katalog wyników jest nowy, jeszcze nieistniejący, tak jak przy zwykłym użyciu.
export async function uruchomCli(scenariusz) {
  const katalogTymczasowy = await mkdtemp(path.join(os.tmpdir(), 'browser-check-test-'));
  const plikScenariusza = path.join(katalogTymczasowy, 'scenariusz.json');
  const katalogWyniku = path.join(katalogTymczasowy, 'wynik');
  await writeFile(plikScenariusza, JSON.stringify(scenariusz, null, 2), 'utf8');

  const { kod, stdout, stderr } = await uruchomProces([SKRYPT_CLI, plikScenariusza, '--out', katalogWyniku]);
  return { kod, stdout, stderr, katalogWyniku, raport: await wczytajRaport(katalogWyniku) };
}

function uruchomProces(argumenty) {
  return new Promise((resolve, reject) => {
    const proces = spawn(process.execPath, argumenty, { cwd: KATALOG_NARZEDZIA, windowsHide: true });
    let stdout = '';
    let stderr = '';
    proces.stdout.setEncoding('utf8');
    proces.stderr.setEncoding('utf8');
    proces.stdout.on('data', (fragment) => { stdout += fragment; });
    proces.stderr.on('data', (fragment) => { stderr += fragment; });
    proces.on('error', reject);
    proces.on('close', (kod) => resolve({ kod, stdout, stderr }));
  });
}

// Brak report.json oznacza, że CLI nie doszło do zapisu raportu (np. błąd scenariusza).
async function wczytajRaport(katalogWyniku) {
  try {
    return JSON.parse(await readFile(path.join(katalogWyniku, 'report.json'), 'utf8'));
  } catch (blad) {
    if (blad.code === 'ENOENT') return null;
    throw blad;
  }
}
