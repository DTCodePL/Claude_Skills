"""Testy pula-tygodnie.py na sztucznych transkryptach w katalogu tymczasowym."""
import json
import os
import re
import subprocess
import sys
import tempfile
import unittest
from datetime import datetime, timezone

SKRYPT = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pula-tygodnie.py')

# Tyle tokenów wejścia sonneta kosztuje dokładnie 24,40 $.
SONNET_24_40 = 12_200_000


def wpis(mid, lokalny, tokeny, model='test-sonnet', tresc=None):
    # Transkrypty trzymają czas w UTC, więc lokalną porę przeliczam jak Claude Code.
    utc = lokalny.astimezone().astimezone(timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
    return json.dumps({'type': 'assistant', 'timestamp': utc,
                       'message': {'id': mid, 'model': model,
                                   'usage': {'input_tokens': tokeny, 'output_tokens': 0,
                                             'cache_read_input_tokens': 0,
                                             'cache_creation_input_tokens': 0},
                                   'content': tresc or []}})


class PulaTygodnieTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.dtcode = os.path.join(self.tmp.name, 'D--projects-DTCode-test')
        os.makedirs(self.dtcode)

    def sesja(self, projekt, nazwa, linie):
        with open(os.path.join(projekt, nazwa + '.jsonl'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(linie) + '\n')

    def subagent(self, projekt, sesja, nazwa, linie, typ):
        katalog = os.path.join(projekt, sesja, 'subagents')
        os.makedirs(katalog, exist_ok=True)
        with open(os.path.join(katalog, nazwa + '.jsonl'), 'w', encoding='utf-8') as f:
            f.write('\n'.join(linie) + '\n')
        with open(os.path.join(katalog, nazwa + '.meta.json'), 'w', encoding='utf-8') as f:
            json.dump({'agentType': typ}, f)

    def uruchom(self, *args):
        env = dict(os.environ, PULA_PROJECTS_DIR=self.tmp.name)
        # Skrypt zawsze wypisuje UTF-8, niezależnie od kodowania konsoli.
        wynik = subprocess.run([sys.executable, SKRYPT, *args], capture_output=True,
                               text=True, encoding='utf-8', env=env, timeout=120)
        self.assertEqual(wynik.returncode, 0, msg=wynik.stderr)
        return wynik.stdout

    def wiersz(self, tabela, nazwa):
        for linia in tabela.splitlines():
            if linia.startswith(nazwa):
                return linia
        self.fail(f'brak wiersza {nazwa!r} w:\n{tabela}')

    def pp(self, linia):
        return [float(x) for x in re.findall(r'(\d+\.\d) pp', linia)]

    def test_odpowiedz_o_tym_samym_id_liczona_raz(self):
        # Przygotowanie: ten sam wpis dwa razy w sesji architekta.
        linia = wpis('m1', datetime(2026, 11, 25, 10), SONNET_24_40)
        self.sesja(self.dtcode, 'sesja1', [linia, linia])
        # Działanie.
        tabela = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25')
        # Sprawdzenie: 24,40 $ to 1,0 pp przy domyślnej stawce 24,4 $/pp.
        self.assertEqual(self.pp(self.wiersz(tabela, 'architekt (DTCode)')), [0.0, 1.0])

    def test_podzial_wykonawcy_po_wywolaniach_figmy(self):
        # Przygotowanie: dwóch wykonawców, jeden z wywołaniem narzędzia Figmy.
        zwykly = wpis('m1', datetime(2026, 11, 25, 10), SONNET_24_40)
        figmowy = wpis('m2', datetime(2026, 11, 25, 11), SONNET_24_40,
                       tresc=[{'type': 'tool_use', 'id': 't1',
                               'name': 'mcp__figma__getMetadata', 'input': {}}])
        self.subagent(self.dtcode, 'sesja1', 'agent1', [zwykly], 'wykonawca')
        self.subagent(self.dtcode, 'sesja1', 'agent2', [figmowy], 'wykonawca')
        # Działanie.
        tabela = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25')
        # Sprawdzenie: każdy w swoim wierszu, z liczbą przebiegów.
        bez = self.wiersz(tabela, 'wykonawca bez Figmy')
        z = self.wiersz(tabela, 'wykonawca z Figmą')
        self.assertEqual(self.pp(bez), [0.0, 1.0])
        self.assertEqual(self.pp(z), [0.0, 1.0])
        self.assertIn('1 przeb.', bez)
        self.assertIn('1 przeb.', z)

    def test_granica_resetu_w_niedziele_o_0400(self):
        # Przygotowanie: odpowiedź tuż przed i tuż po niedzielnym resecie.
        przed = wpis('m1', datetime(2026, 11, 22, 3, 59), SONNET_24_40)
        po = wpis('m2', datetime(2026, 11, 22, 4, 1), 2 * SONNET_24_40)
        self.sesja(self.dtcode, 'sesja1', [przed, po])
        # Działanie.
        tabela = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25')
        # Sprawdzenie: każda w swoim tygodniu, bieżący oznaczony.
        self.assertIn('15.11–22.11', tabela)
        self.assertIn('22.11–29.11 (niepełny)', tabela)
        self.assertEqual(self.pp(self.wiersz(tabela, 'architekt (DTCode)')), [1.0, 2.0])

    def test_sesja_spoza_dtcode_trafia_do_innych(self):
        # Przygotowanie: sesja w projekcie bez projects-DTCode w nazwie.
        obce = os.path.join(self.tmp.name, 'D--projects-inne-test')
        os.makedirs(obce)
        self.sesja(obce, 'sesja9', [wpis('m1', datetime(2026, 11, 25, 10), SONNET_24_40)])
        # Działanie.
        tabela = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25')
        # Sprawdzenie.
        self.assertEqual(self.pp(self.wiersz(tabela, 'inne sesje (poza DTCode)')), [0.0, 1.0])

    def test_przeliczenie_stawka(self):
        # Przygotowanie: jedna odpowiedź za 24,40 $.
        self.sesja(self.dtcode, 'sesja1',
                   [wpis('m1', datetime(2026, 11, 25, 10), SONNET_24_40)])
        # Działanie i sprawdzenie: domyślnie 24,4 $/pp, parametr zmienia wynik.
        domyslna = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25')
        self.assertEqual(self.pp(self.wiersz(domyslna, 'architekt (DTCode)')), [0.0, 1.0])
        tabela = self.uruchom('--tygodnie', '1', '--do-tygodnia', '2026-11-25', '--stawka', '12.2')
        self.assertEqual(self.pp(self.wiersz(tabela, 'architekt (DTCode)')), [0.0, 2.0])


if __name__ == '__main__':
    unittest.main(verbosity=2)
