// Układa instrukcję streszczenia kompakcji (PreCompact).
//
// Stdout tego hooka Claude Code dokleja do polecenia streszczania — także przy
// kompakcji automatycznej — więc pilnujemy, żeby w streszczeniu zostały fakty
// potrzebne do dalszej pracy, a nie treść plików, którą da się doczytać.
import { pathToFileURL } from 'node:url';

export const TEKST_ARCHITEKT = "To streszczenie sesji architekta. Zachowaj dosłownie: (1) polecenia i decyzje właściciela z tej sesji, z datą; (2) numer, tytuł i cel bieżącej pracy (PBI, feature, zadanie), etap i falę planu; (3) każdy brief w toku albo czekający na odbiór: identyfikator workera lub agenta, linię, model i effort, status oraz ścieżkę raportu; (4) recenzje: recenzenta i znaleziska P0/P1 ze statusem (potwierdzone, obalone, do sprawdzenia); (5) zmienione pliki i polecenia walidacji z ostatnim wynikiem; (6) otwarte pytania do właściciela i następny krok. Pomiń treść przeczytanych plików, diffów i surowe wyjścia narzędzi; zostaw same ścieżki (z numerami linii, gdy były istotne), żeby dało się je doczytać. Nie streszczaj reguł z CLAUDE.md ani treści skilli, wczytują się same.";

export const TEKST_WYKONAWCA = "To streszczenie pracy wykonawcy. Zachowaj dosłownie: cel i ograniczenia briefu (zakazy, pliki w zakresie, wymagane sprawdzenia, format raportu końcowego), co jest zrobione i sprawdzone (pliki, polecenie, wynik), co zostało do zrobienia, decyzje podjęte w trakcie z powodem oraz odkryte pułapki. Pomiń treść przeczytanych plików i surowe wyjścia narzędzi; zostaw ścieżki.";

// Czysta decyzja: tekst instrukcji albo pusty napis, gdy zdarzenie nas nie dotyczy.
export function decide(input) {
  if (input?.hook_event_name !== 'PreCompact') return '';
  const base = input.agent_id ? TEKST_WYKONAWCA : TEKST_ARCHITEKT;
  const extra = input.custom_instructions;
  if (typeof extra === 'string' && extra.trim() !== '') return `${base}\n\nDodatkowo od użytkownika: ${extra}`;
  return base;
}

function main(input) {
  const text = decide(input);
  if (text) process.stdout.write(text);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  let raw = '';
  process.stdin.on('data', (chunk) => (raw += chunk));
  process.stdin.on('end', () => {
    try {
      main(JSON.parse(raw));
    } catch {
      // hook nigdy nie psuje kompakcji
    }
    process.exit(0);
  });
}
