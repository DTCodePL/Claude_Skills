"""Pula Claude'a w tygodniach limitu: ile pp tygodniowego limitu zużyła każda grupa sesji.

Tydzień limitu zaczyna się w niedzielę o 04:00 czasu lokalnego komputera.
Każdą odpowiedź modelu liczę raz (po message.id) i wyceniam stawkami API
z tabeli CENY, potem przeliczam na punkty procentowe tygodnia (--stawka).
"""
import argparse
import glob
import json
import os
import re
import sys
from collections import defaultdict
from datetime import datetime, timedelta

# Stawki API w $ za 1M tokenów: wejście, wyjście, odczyt cache,
# zapis cache 5-minutowego, zapis cache godzinowego.
CENY = {
    'opus': (4, 20, 0.20, 5, 8),
    'sonnet': (2, 10, 0.10, 2.5, 4),
    'haiku': (0.10, 0.50, 0.01, 0.125, 0.20),
}

# $ za 1 pp tygodnia. Plan Ultra ma dwa razy większy limit tygodnia niż Max, na którym
# zmierzyliśmy 12,2 $. Wszystkie tygodnie liczę tą samą stawką, żeby dały się porównać.
STAWKA = 24.4
DTCODE_RE = re.compile(r'projects-DTCode', re.I)


def poczatek_biezacego_tygodnia(teraz):
    # Tydzień zaczyna się w niedzielę o 04:00. W niedzielę przed 04:00
    # wciąż trwają ostatnie godziny tygodnia zaczętego 7 dni wcześniej.
    start = teraz.replace(hour=4, minute=0, second=0, microsecond=0)
    start -= timedelta(days=(teraz.weekday() + 1) % 7)
    if start > teraz:
        start -= timedelta(days=7)
    return start


def tydzien_transkryptu(ts, poczatki):
    # Ostatnia kolumna to bieżący, niepełny tydzień, więc nie ma górnej granicy.
    for i in range(len(poczatki) - 1):
        if poczatki[i] <= ts < poczatki[i + 1]:
            return i
    if ts >= poczatki[-1]:
        return len(poczatki) - 1
    return None


def koszt(usage, cena):
    # Starsze wpisy nie mają rozbicia cache na 5m/1h, tylko jedną liczbę.
    pamiec = usage.get('cache_creation') or {}
    pieciomin = pamiec.get('ephemeral_5m_input_tokens', 0)
    godzinna = pamiec.get('ephemeral_1h_input_tokens', 0)
    if not (pieciomin or godzinna):
        godzinna = usage.get('cache_creation_input_tokens', 0)
    return (usage.get('input_tokens', 0) * cena[0]
            + usage.get('output_tokens', 0) * cena[1]
            + usage.get('cache_read_input_tokens', 0) * cena[2]
            + pieciomin * cena[3] + godzinna * cena[4]) / 1e6


def skanuj(sciezka, poczatki):
    # Zwraca listę (tydzień, $) dla każdej odpowiedzi oraz liczbę wywołań Figmy w pliku.
    pozycje, znane, figma = [], set(), 0
    for linia in open(sciezka, encoding='utf-8'):
        if '"assistant"' not in linia:
            continue
        try:
            wpis = json.loads(linia)
        except ValueError:
            continue
        if wpis.get('type') != 'assistant':
            continue
        msg = wpis.get('message') or {}
        for blok in msg.get('content') or []:
            if isinstance(blok, dict) and blok.get('type') == 'tool_use' and 'figma' in blok.get('name', '').lower():
                figma += 1
        mid, u = msg.get('id'), msg.get('usage')
        model = (msg.get('model') or '').lower()
        cena = next((v for k, v in CENY.items() if k in model), None)
        if not (mid and u and cena) or mid in znane:
            continue
        znane.add(mid)
        ts = datetime.fromisoformat(wpis['timestamp'].replace('Z', '+00:00')).astimezone().replace(tzinfo=None)
        w = tydzien_transkryptu(ts, poczatki)
        if w is None:
            continue
        pozycje.append((w, koszt(u, cena)))
    return pozycje, figma


def parsuj_argumenty():
    parser = argparse.ArgumentParser(
        description="Pula Claude'a w tygodniach limitu (reset: niedziela 04:00 czasu lokalnego).")
    parser.add_argument('--tygodnie', type=int, default=2,
                        help='ile ostatnich zakończonych tygodni pokazać (plus bieżący, niepełny)')
    parser.add_argument('--stawka', type=float, default=STAWKA,
                        help='$ za 1 pp tygodnia (domyślnie %(default)s)')
    parser.add_argument('--do-tygodnia', metavar='YYYY-MM-DD', default=None,
                        help='traktuj ten dzień jako dziś (dla testów)')
    return parser.parse_args()


def main():
    sys.stdout.reconfigure(encoding='utf-8')
    args = parsuj_argumenty()
    # Cały skrypt liczy na naiwnym czasie lokalnym, więc nie potrzebuje bazy stref
    # czasowych (której Python na Windows i tak nie ma).
    if args.do_tygodnia:
        # Południe, żeby pora dnia nie decydowała o tym, który tydzień jest bieżący.
        teraz = datetime.strptime(args.do_tygodnia, '%Y-%m-%d').replace(hour=12)
    else:
        teraz = datetime.now()
    biezacy = poczatek_biezacego_tygodnia(teraz)
    poczatki = [biezacy - timedelta(days=7 * (args.tygodnie - i)) for i in range(args.tygodnie + 1)]

    root = os.environ.get('PULA_PROJECTS_DIR', os.path.expanduser('~/.claude/projects'))
    od = poczatki[0].timestamp()
    dolary = defaultdict(float)
    przebiegi = defaultdict(int)
    for f in glob.glob(os.path.join(root, '*', '*.jsonl')):
        if os.path.getmtime(f) < od:
            continue
        proj = os.path.basename(os.path.dirname(f))
        kto = 'architekt (DTCode)' if DTCODE_RE.search(proj) else 'inne sesje (poza DTCode)'
        for w, usd in skanuj(f, poczatki)[0]:
            dolary[(kto, w)] += usd

    for f in glob.glob(os.path.join(root, '*', '*', 'subagents', '*.jsonl')):
        if os.path.getmtime(f) < od:
            continue
        rodzaj = '?'
        meta = f[:-len('.jsonl')] + '.meta.json'
        if os.path.exists(meta):
            try:
                rodzaj = json.load(open(meta, encoding='utf-8')).get('agentType', '?')
            except ValueError:
                pass
        pozycje, figma = skanuj(f, poczatki)
        if rodzaj == 'wykonawca':
            rodzaj = 'wykonawca z Figmą' if figma else 'wykonawca bez Figmy'
        for w, usd in pozycje:
            dolary[(rodzaj, w)] += usd
        if pozycje:
            przebiegi[(rodzaj, pozycje[0][0])] += 1

    kolumn = args.tygodnie + 1
    naglowki = []
    for i in range(kolumn):
        start = poczatki[i]
        naglowek = f'{start:%d.%m}–{start + timedelta(days=7):%d.%m}'
        if i == kolumn - 1:
            naglowek += ' (niepełny)'
        naglowki.append(naglowek)
    nazwy = sorted({k for k, _ in dolary}, key=lambda k: -sum(dolary[(k, w)] for w in range(kolumn)))
    z_przebiegami = {k for k, _ in przebiegi}
    komorki = {}
    for k in nazwy:
        for w in range(kolumn):
            pp = dolary[(k, w)] / args.stawka
            if k in z_przebiegami:
                komorki[(k, w)] = f'{pp:5.1f} pp ({przebiegi[(k, w)] or "-":>3} przeb.)'
            else:
                komorki[(k, w)] = f'{pp:5.1f} pp'
    razem = [f'{sum(dolary[(k, w)] for k in nazwy) / args.stawka:5.1f} pp' for w in range(kolumn)]
    szer = [max([len(naglowki[w]), len(razem[w])] + [len(komorki[(k, w)]) for k in nazwy])
            for w in range(kolumn)]
    imie = max([len('grupa'), len('razem')] + [len(k) for k in nazwy])
    print(f'{"grupa":<{imie}}  ' + '   '.join(f'{naglowki[w]:>{szer[w]}}' for w in range(kolumn)))
    for k in nazwy:
        print(f'{k:<{imie}}  ' + '   '.join(f'{komorki[(k, w)]:>{szer[w]}}' for w in range(kolumn)))
    print(f'{"razem":<{imie}}  ' + '   '.join(f'{razem[w]:>{szer[w]}}' for w in range(kolumn)))


if __name__ == '__main__':
    main()
