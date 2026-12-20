"""Instalacja, sprawdzanie i kopia pamięci harnessu Claude Code.

Źródłem prawdy jest katalog `harness` w repozytorium Claude_Skills. Pliki z niego
instalują się do `~/.claude` i `~/.gemini`. Pamięć projektów płynie w drugą stronę,
bo pisze ją Claude. Repozytorium jest publiczne, więc każda kopia z `~` do repo
przechodzi skan sekretów.

Polecenia:
  --sprawdz [--krotko]        porównanie harnessu z ~/.claude i ~/.gemini
  --instaluj [--na-sucho]     kopia harness -> ~/.claude i ~/.gemini
  --zbierz [--wszystko]       kopia pamięci projektów -> harness/pamiec
  --skanuj [ścieżka ...]      skan sekretów (domyślnie cały harness)
"""

import argparse
import codecs
import datetime
import fnmatch
import json
import os
import re
import shutil
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

ZRODLO_DOMYSLNE = Path(r"D:\projects\DTCode\Claude_Skills\harness")

# Sposoby porównywania katalogu z jego kopią w ~:
#   KATALOG_PELNY    - liczą się pliki z obu stron (nowy plik w ~ to "brak w harness"),
#   KATALOG_ZRODLOWY - liczą się tylko pliki z harness (w ~/.claude/bin leżą też kopie .bak).
PLIK = "plik"
KATALOG_PELNY = "katalog pełny"
KATALOG_ZRODLOWY = "katalog źródłowy"

# Jedyna tabela mapowania: (ścieżka w harness, ścieżka względem domu, sposób).
# Klucz "hooks" z settings.json i pamięć projektów obsługują osobne funkcje poniżej.
MAPOWANIE = [
    ("CLAUDE.md", ".claude/CLAUDE.md", PLIK),
    ("agents", ".claude/agents", KATALOG_PELNY),
    ("skills/external-workers", ".claude/skills/external-workers", KATALOG_PELNY),
    ("skills/zebrani-design", ".claude/skills/zebrani-design", KATALOG_PELNY),
    ("skills/dtcode-design", ".claude/skills/dtcode-design", KATALOG_PELNY),
    ("bin", ".claude/bin", KATALOG_ZRODLOWY),
    ("gemini/konto-a/hooks.json", ".gemini/config/hooks.json", PLIK),
    ("gemini/konto-a/hooks/dtcode-guard.ps1", ".gemini/config/hooks/dtcode-guard.ps1", PLIK),
]
PLIK_HOOKOW = "settings-hooks.json"
PLIK_USTAWIEN = ".claude/settings.json"

# Binarne porównujemy bajt w bajt. Reszta to tekst, w którym CRLF i LF są równe.
ROZSZERZENIA_BINARNE = {
    ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".eps", ".pdf",
    ".woff", ".woff2", ".ttf", ".otf", ".thumbnail",
}
# Skan pomija tylko binarne. SVG to XML, więc czytamy go jak tekst.
ROZSZERZENIA_POMIJANE_W_SKANIE = ROZSZERZENIA_BINARNE

WZORCE_IGNOROWANYCH = ["__pycache__", ".git", "*.bak*", "*.pyc"]
DNI_BEZ_OSTRZEZENIA_O_PAMIECI = 7
PLIK_WYJATKOW = "skan-dozwolone.txt"
PLIK_WYKLUCZONYCH = "pamiec/WYKLUCZONE.md"

PRZYPOMNIENIE_KONTO_B = (
    "Konto B (WSL gemini2) instaluje się ręcznie jako root: harness/gemini/konto-b/instaluj.sh."
)


class BladKonfiguracji(Exception):
    """Błąd, po którym nie wolno kopiować dalej: zły plik ustawień, plik wyjątków albo cel kopiowania."""


# --- Pliki i porównywanie -------------------------------------------------------


def czy_ignorowany(sciezka_wzgledna):
    for czesc in Path(sciezka_wzgledna).parts:
        for wzorzec in WZORCE_IGNOROWANYCH:
            if fnmatch.fnmatch(czesc, wzorzec):
                return True
    return False


def jest_dowiazaniem(sciezka):
    return sciezka.is_symlink() or sciezka.is_junction()


def lista_plikow(katalog, pominiete_dowiazania=None):
    """Zwraca ścieżki względne (z ukośnikami) wszystkich plików katalogu, bez ignorowanych.

    Dowiązania do plików i katalogów (także junction) nie są śledzone, żeby nie czytać tego,
    na co wskazują. Jeśli podano listę, trafiają do niej ścieżki względne pominiętych dowiązań.
    """
    if not katalog.is_dir():
        return set()
    wynik = set()
    for korzen, podkatalogi, nazwy_plikow in os.walk(katalog):
        korzen = Path(korzen)
        for nazwa in list(podkatalogi):
            if jest_dowiazaniem(korzen / nazwa):
                podkatalogi.remove(nazwa)  # nie wchodzimy do dowiązanego katalogu
                zapamietaj_dowiazanie((korzen / nazwa).relative_to(katalog), pominiete_dowiazania)
        for nazwa in nazwy_plikow:
            wzgledna = (korzen / nazwa).relative_to(katalog)
            if czy_ignorowany(wzgledna):
                continue
            if jest_dowiazaniem(korzen / nazwa):
                zapamietaj_dowiazanie(wzgledna, pominiete_dowiazania)
            else:
                wynik.add(wzgledna.as_posix())
    return wynik


def zapamietaj_dowiazanie(wzgledna, pominiete_dowiazania):
    if pominiete_dowiazania is not None and not czy_ignorowany(wzgledna):
        pominiete_dowiazania.append(wzgledna.as_posix())


def rozszerzenie(plik):
    """Rozszerzenie małymi literami. Dla pliku z kropką na początku (".thumbnail") to cała nazwa."""
    return (plik.suffix or plik.name).lower()


def tresc_do_porownania(plik):
    bajty = plik.read_bytes()
    if rozszerzenie(plik) in ROZSZERZENIA_BINARNE:
        return bajty
    return bajty.replace(b"\r\n", b"\n")


def pliki_sie_roznia(plik_a, plik_b):
    return tresc_do_porownania(plik_a) != tresc_do_porownania(plik_b)


def sprawdz_cel_kopiowania(dokad, korzen):
    """Odrzuca cel będący katalogiem lub dowiązaniem oraz taki, który przez junction wychodzi poza korzeń."""
    if dokad.is_symlink() or dokad.is_dir():
        raise BladKonfiguracji(f"cel kopiowania jest katalogiem albo dowiązaniem: {dokad}")
    if not dokad.parent.resolve().is_relative_to(korzen.resolve()):
        raise BladKonfiguracji(f"cel kopiowania leży poza {korzen}: {dokad}")


def kopiuj_plik(skad, dokad, korzen):
    sprawdz_cel_kopiowania(dokad, korzen)
    dokad.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(skad, dokad)


def zapisz_atomowo(sciezka, tekst):
    """Zapis przez własny plik tymczasowy obok celu, żeby przerwanie nie zostawiło uciętego pliku."""
    deskryptor, nazwa = tempfile.mkstemp(dir=sciezka.parent, prefix=sciezka.name + ".", suffix=".tmp")
    tymczasowy = Path(nazwa)
    try:
        with os.fdopen(deskryptor, "w", encoding="utf-8", newline="\n") as plik:
            plik.write(tekst)
        os.replace(tymczasowy, sciezka)
    except BaseException:
        tymczasowy.unlink(missing_ok=True)
        raise


def json_do_tekstu(dane):
    return json.dumps(dane, indent=2, ensure_ascii=False) + "\n"


def wczytaj_obiekt_json(plik, opis):
    """Wczytuje plik JSON, który ma być obiektem. Pusty, uszkodzony albo inny JSON to błąd konfiguracji."""
    try:
        dane = json.loads(plik.read_text(encoding="utf-8-sig"))
    except (json.JSONDecodeError, UnicodeDecodeError) as blad:
        raise BladKonfiguracji(f"{opis} jest nieczytelny: {blad}") from blad
    if not isinstance(dane, dict):
        raise BladKonfiguracji(f"{opis} nie zawiera obiektu JSON")
    return dane


# --- Mapowanie harness <-> dom --------------------------------------------------


@dataclass
class Para:
    """Jeden zarządzany plik. Brakująca strona to None."""

    wzgledna_od_domu: str
    w_harness: Path
    w_domu: Path

    @property
    def zrodlo(self):
        return self.w_harness if self.w_harness.is_file() else None

    @property
    def kopia(self):
        return self.w_domu if self.w_domu.is_file() else None


def pary_plikow(zrodlo, dom):
    pary = []
    for w_harness, w_domu, sposob in MAPOWANIE:
        if sposob == PLIK:
            pary.append(Para(w_domu, zrodlo / w_harness, dom / w_domu))
            continue
        pliki = lista_plikow(zrodlo / w_harness)
        if sposob == KATALOG_PELNY:
            pliki |= lista_plikow(dom / w_domu)
        for plik in sorted(pliki):
            pary.append(Para(f"{w_domu}/{plik}", zrodlo / w_harness / plik, dom / w_domu / plik))
    return [para for para in pary if para.zrodlo or para.kopia]


def korzen_domowy(wzgledna_od_domu):
    """'.claude/bin/x' -> '~/.claude', żeby komunikat mówił, po której stronie brakuje pliku."""
    return "~/" + wzgledna_od_domu.split("/")[0]


def hooki_ze_zrodla(zrodlo):
    plik = zrodlo / PLIK_HOOKOW
    return wczytaj_obiekt_json(plik, PLIK_HOOKOW) if plik.is_file() else None


def wczytaj_ustawienia(dom):
    """Brak settings.json to puste ustawienia. Plik uszkodzony przerywa pracę, zanim cokolwiek skopiujemy."""
    plik = dom / PLIK_USTAWIEN
    return wczytaj_obiekt_json(plik, PLIK_USTAWIEN) if plik.is_file() else {}


def hooki_z_domu(dom):
    return wczytaj_ustawienia(dom).get("hooks")


def normalny_json(dane):
    return json.dumps(dane, sort_keys=True)


# --- --sprawdz ------------------------------------------------------------------


def znajdz_roznice(zrodlo, dom):
    roznice = []
    for para in pary_plikow(zrodlo, dom):
        if para.zrodlo is None:
            roznice.append(f"brak w harness: {para.wzgledna_od_domu}")
        elif para.kopia is None:
            roznice.append(f"brak w {korzen_domowy(para.wzgledna_od_domu)}: {para.wzgledna_od_domu}")
        elif pliki_sie_roznia(para.zrodlo, para.kopia):
            roznice.append(f"różni się: {para.wzgledna_od_domu}")

    hooki_zrodlo = hooki_ze_zrodla(zrodlo)
    hooki_dom = hooki_z_domu(dom)
    if hooki_zrodlo is None:
        roznice.append(f"brak w harness: {PLIK_HOOKOW}")
    elif hooki_dom is None:
        roznice.append(f"brak w ~/.claude: klucz hooks w {PLIK_USTAWIEN}")
    elif normalny_json(hooki_zrodlo) != normalny_json(hooki_dom):
        roznice.append(f"różni się: {PLIK_USTAWIEN} (klucz hooks)")
    return roznice


def katalogi_pamieci(dom):
    """Katalogi pamięci projektów DTCode, które mają jakiekolwiek pliki: [(nazwa, ścieżka memory)]."""
    projekty = dom / ".claude" / "projects"
    if not projekty.is_dir():
        return []
    wynik = []
    for katalog in sorted(projekty.iterdir()):
        memory = katalog / "memory"
        if "dtcode" in katalog.name.lower() and lista_plikow(memory):
            wynik.append((katalog.name, memory))
    return wynik


def najnowszy_czas(katalog, pliki):
    czasy = []
    for plik in pliki:
        try:
            czasy.append((katalog / plik).stat().st_mtime)
        except FileNotFoundError:
            continue  # plik zniknął między listą a odczytem, np. zapisała go właśnie sesja Claude'a
    return max(czasy) if czasy else None


def opis_wieku_kopii_pamieci(zrodlo, dom):
    """Zwraca (czy ostrzegać, opis) albo None, gdy nie ma czego porównywać."""
    czasy_zrodla = []
    for _, memory in katalogi_pamieci(dom):
        czasy_zrodla.append(najnowszy_czas(memory, lista_plikow(memory)))
    if not czasy_zrodla:
        return None

    katalog_kopii = zrodlo / "pamiec"
    pliki_kopii = lista_plikow(katalog_kopii) - {"WYKLUCZONE.md"}
    czas_kopii = najnowszy_czas(katalog_kopii, pliki_kopii)
    if czas_kopii is None:
        return (True, "kopia pamięci jeszcze nie została zebrana")

    dni = max(0, int((max(czasy_zrodla) - czas_kopii) // 86400))
    return (dni > DNI_BEZ_OSTRZEZENIA_O_PAMIECI, f"kopia pamięci jest o {dni} dni starsza od pamięci w ~/.claude")


def sprawdz(zrodlo, dom, krotko):
    roznice = znajdz_roznice(zrodlo, dom)
    pamiec = opis_wieku_kopii_pamieci(zrodlo, dom)
    kod = 1 if roznice else 0

    if krotko:
        linie = []
        if roznice:
            linie.append(f"{len(roznice)} różnic względem ~ (np. {roznice[0]}); szczegóły: harness.py --sprawdz")
        if pamiec and pamiec[0]:
            linie.append(f"{pamiec[1]}; zbierz: harness.py --zbierz")
        if linie:
            print("; ".join(linie))
        return kod

    for roznica in roznice:
        print(roznica)
    print("zgodne z ~/.claude i ~/.gemini" if not roznice else f"różnic: {len(roznice)}")
    if pamiec:
        print(pamiec[1])
    return kod


# --- --instaluj -----------------------------------------------------------------


def instaluj(zrodlo, dom, na_sucho):
    # Wszystkie sprawdzenia wejścia są przed pierwszą kopią, także przy --na-sucho.
    hooki = hooki_ze_zrodla(zrodlo)
    ustawienia = wczytaj_ustawienia(dom)
    plan = [para for para in pary_plikow(zrodlo, dom) if trzeba_zainstalowac(para)]
    for para in plan:
        sprawdz_cel_kopiowania(para.w_domu, korzen_w_domu(dom, para))
    sprawdz_cel_kopiowania(dom / PLIK_USTAWIEN, dom / ".claude")

    teraz = datetime.datetime.now().strftime("%Y-%m-%d-%H%M")
    katalog_kopii = dom / ".claude" / "kopie" / f"{teraz}-harness"
    przedrostek = "[na sucho] " if na_sucho else ""
    for para in plan:
        print(f"{przedrostek}kopiuję: {para.wzgledna_od_domu}")
        if na_sucho:
            continue
        zrob_kopie_zapasowa(para.kopia, katalog_kopii / para.wzgledna_od_domu, katalog_kopii)
        kopiuj_plik(para.zrodlo, para.w_domu, korzen_w_domu(dom, para))

    instaluj_hooki(hooki, ustawienia, dom, katalog_kopii, na_sucho)
    print(PRZYPOMNIENIE_KONTO_B)
    return 0


def trzeba_zainstalowac(para):
    if para.zrodlo is None:
        return False
    return para.kopia is None or pliki_sie_roznia(para.zrodlo, para.kopia)


def korzen_w_domu(dom, para):
    """Katalog .claude albo .gemini, w którym ma wylądować plik."""
    return dom / para.wzgledna_od_domu.split("/")[0]


def zrob_kopie_zapasowa(plik, miejsce_kopii, katalog_kopii):
    """Zapisuje poprzednią wersję pliku (jeśli była). Pierwsza kopia z danej minuty zostaje."""
    if plik is None or miejsce_kopii.exists():
        return
    kopiuj_plik(plik, miejsce_kopii, katalog_kopii)


def instaluj_hooki(hooki, ustawienia, dom, katalog_kopii, na_sucho):
    if hooki is None:
        return
    if "hooks" in ustawienia and normalny_json(ustawienia["hooks"]) == normalny_json(hooki):
        return

    print(f"{'[na sucho] ' if na_sucho else ''}podmieniam klucz hooks w {PLIK_USTAWIEN}")
    if na_sucho:
        return
    sciezka = dom / PLIK_USTAWIEN
    zrob_kopie_zapasowa(sciezka if sciezka.is_file() else None, katalog_kopii / PLIK_USTAWIEN, katalog_kopii)
    ustawienia["hooks"] = hooki
    zapisz_atomowo(sciezka, json_do_tekstu(ustawienia))


# --- Skan sekretów --------------------------------------------------------------

# Gołe klucze z rozpoznawalnym przedrostkiem: trafienie nie wymaga słowa kluczowego w linii.
WZORZEC_KLUCZA_API = re.compile(
    r"(?<![A-Za-z0-9])sk-[A-Za-z0-9_-]{20,}"
    r"|(?<![A-Za-z0-9])(?:sk|rk)_(?:live|test)_[A-Za-z0-9]{8,}"
    r"|ghp_[A-Za-z0-9]{20,}"
    r"|gh[ousr]_[A-Za-z0-9]{36,}"
    r"|github_pat_[A-Za-z0-9_]{20,}"
    r"|glpat-[A-Za-z0-9_-]{20,}"
    r"|xox[a-z]-[A-Za-z0-9-]{10,}"
    r"|(?<![A-Za-z0-9])(?:AKIA|ASIA)[0-9A-Z]{16}"
    r"|AIza[0-9A-Za-z_-]{30,}"
    r"|whsec_[A-Za-z0-9]{16,}"
    r"|sq0(?:csp|atp)-[A-Za-z0-9_-]{20,}"
)
WZORZEC_BEARER = re.compile(r"Bearer\s+[A-Za-z0-9._~+/=-]{20,}")
WZORZEC_JWT = re.compile(r"eyJ[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}\.[A-Za-z0-9_-]{5,}")
WZORZEC_KLUCZA_PRYWATNEGO = re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----")

# Nazwa sekretu (z dowolnym przedrostkiem, np. DB_PASSWORD; krótkie pat/pwd/pass tylko jako osobne
# słowo), potem ':' albo '=' i wartość dosłowna. Wartość jest albo cytatem w "...", '...' lub `...`
# (cały cytat, więc znaki specjalne są dozwolone), albo gołym ciągiem bez znaków '$', '<', '{' i
# nawiasów. Connection string z hasłem łapie fragment "Password=...", który jest w środku.
WZORZEC_PRZYPISANIA = re.compile(
    r"(?:api[_-]?key|access[_-]?key|secret[_-]?key|secret|token|password|passwd|passphrase|credentials?"
    r"|hasło|haslo|(?<![A-Za-z0-9])(?:pat|pwd|pass))"
    r"[\"'`*]*\s*[:=][\s*]*"
    r"(?:(?P<q>[\"'`])(?P<cytat>(?:(?!(?P=q))[^\n]){8,})(?P=q)"
    r"|(?P<wartosc>[^\s\"'`,;(){}\[\]<>$]{8,}))",
    re.IGNORECASE,
)
# Cytat, który jest odwołaniem do zmiennej, szablonem albo wywołaniem, nie jest wartością sekretu.
ZNACZNIKI_ODWOLAN = ("${", "$env:", "os.environ", "process.env", "{{")
WZORZEC_WYWOLANIA = re.compile(r"^[\w.]+[(\[]")
# Goły ciąg liter (także polskich), podkreśleń i kropek to nazwa zmiennej albo słowo z opisu
# ("self.password", "token = działający"). Dopiero 16 liter z rzędu wygląda na hasło-frazę.
WZORZEC_NAZWY = re.compile(r"^[^\W\d](?:[^\W\d]|[._])*$")
WZORZEC_SAMYCH_LITER_FRAZY = re.compile(r"^[^\W\d_]{16,}$")

# Konto demo Zebrani: hasła takich kont są dozwolone (decyzja właściciela 2026-12-20).
WZORZEC_KONTA_DEMO = re.compile(r"[A-Za-z0-9._%+-]+\.demo@zebrani\.pl", re.IGNORECASE)

WZORZEC_EMAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}")
DOZWOLONE_DOMENY_EMAIL = {"example.com", "example.org", "test.pl", "seed.local"}
# "logo@2x.png" to nazwa pliku grafiki, nie adres.
WZORZEC_NAZWY_GRAFIK = re.compile(r"^\d+x\.(png|jpe?g|webp|gif|svg)$")


@dataclass
class Trafienie:
    numer_linii: int
    rodzaj: str
    dopasowanie: str  # tylko do dopasowania wyjątków, nigdy do wypisania


@dataclass
class Wyjatek:
    sciezka: str
    rodzaj: str
    fragment: str


def email_dozwolony(adres, w_pamieci):
    """W kopii pamięci przechodzą tylko konta demo. Gdzie indziej także adresy przykładowe i noreply."""
    lokalna, domena = adres.lower().rsplit("@", 1)
    if domena == "zebrani.pl" and lokalna.endswith(".demo"):
        return True
    if w_pamieci:
        return False
    if domena in DOZWOLONE_DOMENY_EMAIL or WZORZEC_NAZWY_GRAFIK.match(domena):
        return True
    return lokalna in ("noreply", "no-reply") or domena.endswith("noreply.github.com")


WZORCE_PROSTE = [
    ("klucz_api", WZORZEC_KLUCZA_API),
    ("bearer", WZORZEC_BEARER),
    ("jwt", WZORZEC_JWT),
    ("klucz_prywatny", WZORZEC_KLUCZA_PRYWATNEGO),
]


def dopasowania_w_linii(linia, w_pamieci):
    """Zwraca listę (rodzaj, tekst dopasowania) wszystkich sekretów w linii."""
    wynik = []
    for rodzaj, wzorzec in WZORCE_PROSTE:
        wynik.extend((rodzaj, dopasowanie.group(0)) for dopasowanie in wzorzec.finditer(linia))
    if not WZORZEC_KONTA_DEMO.search(linia):
        wynik.extend(("przypisanie_sekretu", tekst) for tekst in przypisania_sekretow(linia))
    wynik.extend(("email", adres) for adres in WZORZEC_EMAIL.findall(linia) if not email_dozwolony(adres, w_pamieci))
    return wynik


def jest_odwolaniem(cytat):
    """Odwołanie do zmiennej, szablon, wywołanie albo polecenie ze spacją: nie jest wartością sekretu."""
    if " " in cytat or cytat[0] in "$<{":
        return True
    if any(znacznik in cytat for znacznik in ZNACZNIKI_ODWOLAN):
        return True
    return bool(WZORZEC_WYWOLANIA.match(cytat))


def poczatek_nazwy(linia, poczatek):
    """Cofa się przez przedrostek nazwy (DB_, FAKE_), żeby dopasowanie obejmowało całą nazwę."""
    while poczatek > 0 and (linia[poczatek - 1].isalnum() or linia[poczatek - 1] in "_-"):
        poczatek -= 1
    return poczatek


def wartosc_wyglada_na_sekret(dopasowanie, linia):
    cytat = dopasowanie.group("cytat")
    if cytat is not None:
        return not jest_odwolaniem(cytat)
    wartosc = dopasowanie.group("wartosc")
    nastepny_znak = linia[dopasowanie.end("wartosc"):][:1]
    if nastepny_znak in ("(", "[", "<"):
        return False  # wywołanie funkcji albo indeksowanie, np. get_token(...)
    if wartosc[0] in "=:":
        return False  # operator porównania ("token == x") albo zapis typu "TOKEN=:", nie wartość
    if WZORZEC_NAZWY.match(wartosc):
        return bool(WZORZEC_SAMYCH_LITER_FRAZY.match(wartosc))
    return True


def przypisania_sekretow(linia):
    """Teksty dopasowań (nazwa, znak przypisania, wartość) wyglądających na sekret."""
    teksty = []
    for dopasowanie in WZORZEC_PRZYPISANIA.finditer(linia):
        if wartosc_wyglada_na_sekret(dopasowanie, linia):
            teksty.append(linia[poczatek_nazwy(linia, dopasowanie.start()):dopasowanie.end()])
    return teksty


def znajdz_trafienia(tekst, w_pamieci=False):
    trafienia = []
    for numer, linia in enumerate(tekst.splitlines(), start=1):
        for rodzaj, dopasowanie in dopasowania_w_linii(linia, w_pamieci):
            trafienia.append(Trafienie(numer, rodzaj, dopasowanie))
    return trafienia


def wczytaj_wyjatki(zrodlo):
    """Każdy wyjątek musi mieć fragment wiersza, żeby nie przepuszczał całego pliku."""
    plik = zrodlo / PLIK_WYJATKOW
    if not plik.is_file():
        return []
    wyjatki = []
    for numer, linia in enumerate(plik.read_text(encoding="utf-8").splitlines(), start=1):
        linia = linia.strip()
        if not linia or linia.startswith("#"):
            continue
        czesci = [czesc.strip() for czesc in linia.split("|", 2)]
        if len(czesci) != 3 or not all(czesci):
            raise BladKonfiguracji(
                f"{PLIK_WYJATKOW}:{numer}: wyjątek bez fragmentu (wymagane: ścieżka | rodzaj | fragment wiersza)"
            )
        wyjatki.append(Wyjatek(*czesci))
    return wyjatki


def trafienie_dozwolone(trafienie, sciezka_wzgledna, wyjatki):
    """Wyjątek obejmuje tylko to dopasowanie, które zawiera jego fragment, a nie całą linię."""
    return any(
        wyjatek.sciezka == sciezka_wzgledna
        and wyjatek.rodzaj == trafienie.rodzaj
        and wyjatek.fragment in trafienie.dopasowanie
        for wyjatek in wyjatki
    )


def wczytaj_tekst_do_skanu(plik):
    """Zwraca tekst albo None, gdy kodowanie (UTF-16, bajty zerowe, zły UTF-8) uniemożliwia wiarygodny skan."""
    bajty = plik.read_bytes()
    if bajty.startswith((codecs.BOM_UTF16_LE, codecs.BOM_UTF16_BE)) or b"\x00" in bajty:
        return None
    try:
        return bajty.decode("utf-8-sig")
    except UnicodeDecodeError:
        return None


def skanuj_plik(plik, sciezka_wzgledna, wyjatki):
    """Zwraca trafienia niezatwierdzone wyjątkami (jedno na parę linia-rodzaj). Pliki binarne są pomijane."""
    if rozszerzenie(plik) in ROZSZERZENIA_POMIJANE_W_SKANIE:
        return []
    tekst = wczytaj_tekst_do_skanu(plik)
    if tekst is None:
        return [Trafienie(1, "kodowanie", "")]
    w_pamieci = sciezka_wzgledna.startswith("pamiec/")
    niezatwierdzone = []
    widziane = set()
    for trafienie in znajdz_trafienia(tekst, w_pamieci):
        klucz = (trafienie.numer_linii, trafienie.rodzaj)
        if klucz in widziane or trafienie_dozwolone(trafienie, sciezka_wzgledna, wyjatki):
            continue
        widziane.add(klucz)
        niezatwierdzone.append(trafienie)
    return niezatwierdzone


def sciezka_wzgledna_od_harness(plik, zrodlo):
    try:
        return plik.resolve().relative_to(zrodlo.resolve()).as_posix()
    except ValueError:
        return plik.as_posix()


def pliki_do_skanu(cele):
    pliki = []
    for cel in cele:
        if cel.is_dir():
            pliki.extend(cel / wzgledna for wzgledna in sorted(lista_plikow(cel)))
        else:
            pliki.append(cel)
    return pliki


def skanuj(zrodlo, cele):
    wyjatki = wczytaj_wyjatki(zrodlo)
    liczba = 0
    for plik in pliki_do_skanu(cele):
        wzgledna = sciezka_wzgledna_od_harness(plik, zrodlo)
        for trafienie in skanuj_plik(plik, wzgledna, wyjatki):
            print(f"{wzgledna}:{trafienie.numer_linii}: {trafienie.rodzaj}")
            liczba += 1
    print(f"trafień: {liczba}")
    return 1 if liczba else 0


# --- --zbierz -------------------------------------------------------------------


def zbierz(zrodlo, dom, wszystko):
    wyjatki = wczytaj_wyjatki(zrodlo)
    wykluczone = {}  # ścieżka w harness (z zamaskowanym trafieniem) -> rodzaje trafień
    liczba_plikow = 0
    korzen_kopii = zrodlo / "pamiec"

    for nazwa, memory in projekty_do_uzgodnienia(zrodlo, dom):
        cel = korzen_kopii / nazwa
        zebrane = set()
        dowiazania = []
        pliki = lista_plikow(memory, dowiazania)
        for dowiazanie in sorted(dowiazania):
            print(f"pomijam dowiązanie: pamiec/{nazwa}/{dowiazanie}")
        for plik in sorted(pliki):
            wzgledna = f"pamiec/{nazwa}/{plik}"
            if wyklucz_jesli_sekret(memory / plik, wzgledna, wyjatki, wykluczone):
                continue
            kopiuj_plik(memory / plik, cel / plik, korzen_kopii)
            zebrane.add(plik)
        usun_zbedne_pliki(cel, zebrane)
        liczba_plikow += len(zebrane)

    if wszystko:
        print("UWAGA: --wszystko nadpisuje pliki harnessu wersją z ~/.claude (ścieżka awaryjna).")
        kopiuj_reguly_do_harness(zrodlo, dom, wyjatki, wykluczone)

    zapisz_liste_wykluczonych(zrodlo, wykluczone)
    print(f"zebrano plików pamięci: {liczba_plikow}, wykluczono: {len(wykluczone)}")
    return 0


def projekty_do_uzgodnienia(zrodlo, dom):
    """Projekty DTCode do zsynchronizowania: te z notatkami oraz te, które mają już kopię.

    Projekt, któremu zniknęły wszystkie notatki, wraca z pustym memory i jego kopia zostaje usunięta.
    Katalog memory, którego nie da się odczytać, jest pomijany, żeby nie skasować kopii przez pomyłkę.
    """
    nazwy = {nazwa for nazwa, _ in katalogi_pamieci(dom)}
    katalog_kopii = zrodlo / "pamiec"
    if katalog_kopii.is_dir():
        nazwy |= {k.name for k in katalog_kopii.iterdir() if k.is_dir() and "dtcode" in k.name.lower()}
    projekty = []
    for nazwa in sorted(nazwy):
        memory = dom / ".claude" / "projects" / nazwa / "memory"
        if katalog_czytelny(memory):
            projekty.append((nazwa, memory))
    return projekty


def katalog_czytelny(katalog):
    try:
        next(katalog.iterdir(), None)
    except OSError:
        return False
    return True


def wyklucz_jesli_sekret(plik, wzgledna, wyjatki, wykluczone):
    """Wypisuje trafienia (bez wartości) i zapamiętuje plik jako wykluczony. Zwraca True, gdy wykluczony.

    Sprawdza też samą ścieżkę: adres e-mail w nazwie pliku to taki sam wyciek jak w treści.
    """
    w_nazwie = znajdz_trafienia(wzgledna, w_pamieci=wzgledna.startswith("pamiec/"))
    if w_nazwie:
        maska = zamaskuj_trafienia(wzgledna)
        rodzaje = sorted({trafienie.rodzaj for trafienie in w_nazwie})
        for rodzaj in rodzaje:
            print(f"wykluczony: {maska} ({rodzaj}, w nazwie pliku)")
        wykluczone[maska] = rodzaje
        return True

    trafienia = skanuj_plik(plik, wzgledna, wyjatki)
    for trafienie in trafienia:
        print(f"wykluczony: {wzgledna} ({trafienie.rodzaj}, linia {trafienie.numer_linii})")
    if trafienia:
        wykluczone[wzgledna] = sorted({trafienie.rodzaj for trafienie in trafienia})
    return bool(trafienia)


def zamaskuj_przypisanie(dopasowanie):
    """Zostawia nazwę sekretu i znak przypisania, a wartość zastępuje znakami ***."""
    grupa = "cytat" if dopasowanie.group("cytat") is not None else "wartosc"
    przed_wartoscia = dopasowanie.start(grupa) - dopasowanie.start()
    return dopasowanie.group(0)[:przed_wartoscia] + "***"


def zamaskuj_trafienia(tekst):
    """Zastępuje wartości wyglądające na sekrety znakami ***, żeby ścieżkę dało się zapisać w repo."""
    tekst = WZORZEC_PRZYPISANIA.sub(zamaskuj_przypisanie, tekst)
    for wzorzec in (WZORZEC_EMAIL, WZORZEC_KLUCZA_API, WZORZEC_BEARER, WZORZEC_JWT):
        tekst = wzorzec.sub("***", tekst)
    return tekst


def usun_zbedne_pliki(katalog, zachowane):
    """Kopia ma odpowiadać źródłu: znikają pliki, których już nie ma (albo które wykluczono)."""
    for plik in lista_plikow(katalog) - zachowane:
        (katalog / plik).unlink()
    # Odwrotna kolejność: dziecko (dłuższa ścieżka) jest przed rodzicem, więc rodzic opróżnia się, zanim go sprawdzimy.
    for podkatalog in sorted(katalog.rglob("*"), reverse=True):
        if podkatalog.is_dir() and not any(podkatalog.iterdir()):
            podkatalog.rmdir()
    if katalog.is_dir() and not any(katalog.iterdir()):
        katalog.rmdir()


def zapisz_liste_wykluczonych(zrodlo, wykluczone):
    sciezka = zrodlo / PLIK_WYKLUCZONYCH
    linie = [
        "# Pliki pamięci pominięte w kopii",
        "",
        "Zawierają dane wyglądające na sekrety. Treści tu nie ma, tylko ścieżki i rodzaje trafień.",
        "",
    ]
    if not wykluczone:
        linie.append("Brak.")
    for wzgledna, rodzaje in sorted(wykluczone.items()):
        linie.append(f"- `{wzgledna}` ({', '.join(rodzaje)})")
    sprawdz_cel_kopiowania(sciezka, zrodlo / "pamiec")
    sciezka.parent.mkdir(parents=True, exist_ok=True)
    zapisz_atomowo(sciezka, "\n".join(linie) + "\n")


def kopiuj_reguly_do_harness(zrodlo, dom, wyjatki, wykluczone):
    for para in pary_plikow(zrodlo, dom):
        if para.kopia is None:
            continue
        if para.zrodlo is not None and not pliki_sie_roznia(para.zrodlo, para.kopia):
            continue
        wzgledna = sciezka_wzgledna_od_harness(para.w_harness, zrodlo)
        if wyklucz_jesli_sekret(para.kopia, wzgledna, wyjatki, wykluczone):
            continue
        print(f"kopiuję do harness: {para.wzgledna_od_domu}")
        kopiuj_plik(para.kopia, para.w_harness, zrodlo)

    wypisz_nowe_pliki_w_katalogach_zrodlowych(zrodlo, dom)

    hooki = hooki_z_domu(dom)
    if hooki is None or hooki == hooki_ze_zrodla(zrodlo):
        return
    if znajdz_trafienia(json_do_tekstu(hooki)):
        print(f"wykluczony: {PLIK_HOOKOW} (hooki z ~/.claude zawierają dane wyglądające na sekrety)")
        return
    print(f"kopiuję do harness: {PLIK_HOOKOW}")
    sprawdz_cel_kopiowania(zrodlo / PLIK_HOOKOW, zrodlo)
    zapisz_atomowo(zrodlo / PLIK_HOOKOW, json_do_tekstu(hooki))


def wypisz_nowe_pliki_w_katalogach_zrodlowych(zrodlo, dom):
    """Nowych plików z ~/.claude/bin nie kopiujemy sami, bo leżą tam też pliki stanu. Tylko je wskazujemy."""
    for w_harness, w_domu, sposob in MAPOWANIE:
        if sposob != KATALOG_ZRODLOWY:
            continue
        nowe = lista_plikow(dom / w_domu) - lista_plikow(zrodlo / w_harness)
        for plik in sorted(nowe):
            print(f"nowy w ~/{w_domu}, nieskopiowany: {plik}")


# --- Wiersz poleceń -------------------------------------------------------------


def zbuduj_parser():
    parser = argparse.ArgumentParser(description="Harness Claude Code: instalacja, sprawdzanie, kopia pamięci, skan sekretów.")
    polecenia = parser.add_mutually_exclusive_group(required=True)
    polecenia.add_argument("--sprawdz", action="store_true", help="porównaj harness z ~/.claude i ~/.gemini")
    polecenia.add_argument("--instaluj", action="store_true", help="skopiuj harness do ~/.claude i ~/.gemini")
    polecenia.add_argument("--zbierz", action="store_true", help="zbierz pamięć projektów do harness/pamiec")
    polecenia.add_argument("--skanuj", nargs="*", metavar="ŚCIEŻKA", help="skan sekretów (domyślnie cały harness)")
    parser.add_argument("--krotko", action="store_true", help="z --sprawdz: jedna linia albo nic")
    parser.add_argument("--na-sucho", action="store_true", help="z --instaluj: tylko plan, bez zapisu")
    parser.add_argument("--wszystko", action="store_true", help="z --zbierz: też pliki reguł z ~/.claude")
    parser.add_argument("--zrodlo", help="katalog harness (domyślnie DTCODE_HARNESS albo repo Claude_Skills)")
    parser.add_argument("--dom", help="katalog domowy z .claude i .gemini (domyślnie katalog domowy)")
    return parser


def sprawdz_uzycie_flag(parser, args):
    if args.krotko and not args.sprawdz:
        parser.error("--krotko działa tylko z --sprawdz")
    if args.na_sucho and not args.instaluj:
        parser.error("--na-sucho działa tylko z --instaluj")
    if args.wszystko and not args.zbierz:
        parser.error("--wszystko działa tylko z --zbierz")


def main(argv=None):
    parser = zbuduj_parser()
    args = parser.parse_args(argv)
    sprawdz_uzycie_flag(parser, args)

    zrodlo = Path(args.zrodlo or os.environ.get("DTCODE_HARNESS") or ZRODLO_DOMYSLNE)
    dom = Path(args.dom) if args.dom else Path.home()
    if not zrodlo.is_dir():
        print(f"brak źródła harnessu: {zrodlo}", file=sys.stderr)
        return 2

    try:
        if args.sprawdz:
            return sprawdz(zrodlo, dom, args.krotko)
        if args.instaluj:
            return instaluj(zrodlo, dom, args.na_sucho)
        if args.zbierz:
            return zbierz(zrodlo, dom, args.wszystko)
        cele = [Path(sciezka) for sciezka in args.skanuj] or [zrodlo]
        return skanuj(zrodlo, cele)
    except BladKonfiguracji as blad:
        print(f"błąd: {blad}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    # Konsola Windows bywa w cp1252, a komunikaty mają polskie znaki.
    sys.stdout.reconfigure(encoding="utf-8")
    sys.stderr.reconfigure(encoding="utf-8")
    sys.exit(main())
