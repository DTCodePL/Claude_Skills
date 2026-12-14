import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const KATALOG_ATRAP = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', 'fixtures');

// Serwer stron-atrap na wolnym porcie. Podaje pliki z tests/fixtures oraz odpowiedź
// /api/data, po którą sięgają strony atrap przy starcie.
export async function uruchomSerwerAtrap() {
  const serwer = createServer(obsluzZadanie);
  await new Promise((resolve) => serwer.listen(0, '127.0.0.1', resolve));
  const { port } = serwer.address();

  return {
    baseUrl: `http://127.0.0.1:${port}`,
    async zamknij() {
      // Połączenia keep-alive z Chrome nie kończą się same, więc zamykamy je jawnie.
      serwer.closeAllConnections();
      await new Promise((resolve) => serwer.close(resolve));
    },
  };
}

async function obsluzZadanie(zadanie, odpowiedz) {
  const sciezka = new URL(zadanie.url, 'http://localhost').pathname;

  if (sciezka === '/api/data') {
    wyslij(odpowiedz, 200, 'application/json; charset=utf-8', JSON.stringify({ ok: true }));
    return;
  }

  // Tylko płaskie nazwy plików .html z katalogu atrap, nic więcej.
  if (!/^\/[a-z0-9-]+\.html$/.test(sciezka)) {
    wyslij(odpowiedz, 404, 'text/plain; charset=utf-8', 'nie ma takiej strony');
    return;
  }

  try {
    const tresc = await readFile(path.join(KATALOG_ATRAP, sciezka.slice(1)));
    wyslij(odpowiedz, 200, 'text/html; charset=utf-8', tresc);
  } catch {
    wyslij(odpowiedz, 404, 'text/plain; charset=utf-8', 'nie ma takiej strony');
  }
}

function wyslij(odpowiedz, status, typ, tresc) {
  odpowiedz.writeHead(status, { 'Content-Type': typ, 'Cache-Control': 'no-store' });
  odpowiedz.end(tresc);
}
