# Generator AGENTS.md: składa plik reguł repozytorium ze wspólnych bloków (Claude_Skills/reguly/)
# i z pliku projektu AGENTS.projekt.md. Format i polecenia opisuje reguly/README.md.
#   python reguly.py --generuj --repo <repo>        zapisuje AGENTS.md
#   python reguly.py --check --repo <repo>          porównuje AGENTS.md ze źródłem (kod 0 / 1 / 2)
#   python reguly.py --sha-z-naglowka --repo <repo> wypisuje SHA źródła z nagłówka AGENTS.md
# Tylko biblioteka standardowa.
import argparse
import difflib
import hashlib
import itertools
import os
import re
import subprocess
import sys
import tempfile
from dataclasses import dataclass
from pathlib import Path

REPO_ZRODLA = "DTCodePL/Claude_Skills"
KORZEN_DOMYSLNY = Path(r"D:\projects\DTCode")
ZRODLO_DOMYSLNE = Path(__file__).resolve().parents[2] / "reguly"
SKRYPT = Path(__file__).resolve()

LIMIT_OSTRZEZENIA = 24000  # Antigravity może ucinać plik reguł dalej niż tu
LIMIT_BLEDU = 64000  # Muse nie czyta pliku reguł większego niż tu
MAX_LINII_DIFFU = 40
MAX_LINII_DIFFU_SEKCJI = 30

STOSY = ("fe", "be")
WSTEP = "Wstęp"
WSPOLNE = "Wspólne dla produktu"
FAKTY = "Fakty projektu"
WYJATKI = "Wyjątki"
KONTENERY_PROJEKTU = (WSTEP, WSPOLNE, FAKTY, WYJATKI)  # nagłówki `# …` w AGENTS.projekt.md
POLA_PROJEKTU = ("tytul", "stos", "produkt", "pomin", "zastap")


class BladReguly(Exception):
    """Błąd w danych wejściowych (blok, plik projektu, git); main pokazuje go bez śladu stosu."""


@dataclass
class Projekt:
    tytul: str
    stos: str
    produkt: str | None
    pomin: list
    zastap: dict  # nazwa bloku wspólnego -> ścieżka pliku w repo
    sekcje: dict  # nazwa kontenera (np. "Fakty projektu") -> jego treść bez linii kontenera


# ---------------------------------------------------------------- czytanie tekstu i sekcji

def czytaj_tekst(sciezka):
    """Czyta UTF-8 (bez względu na BOM) i zamienia CRLF na LF."""
    return Path(sciezka).read_bytes().decode("utf-8-sig").replace("\r\n", "\n")


def plotek_kodu(linia):
    """Znak i długość płotka bloku kodu (``` albo ~~~) na początku linii; None, gdy linia nie jest płotkiem."""
    znalezione = re.match(r"\s*(`{3,}|~{3,})", linia)
    if not znalezione:
        return None
    return znalezione.group(1)[0], len(znalezione.group(1))


def indeksy_naglowkow(linie, prefiks="## "):
    """Numery linii z nagłówkiem zaczynającym się od `prefiks` (`## ` albo `# `) poza blokami kodu."""
    indeksy = []
    otwarty = None  # (znak, długość) płotka, który otworzył blok kodu
    for numer, linia in enumerate(linie):
        plotek = plotek_kodu(linia)
        if otwarty is None:
            if plotek:
                otwarty = plotek
            elif linia.startswith(prefiks):
                indeksy.append(numer)
            continue
        # Blok zamyka dopiero płotek tego samego znaku, co najmniej tak długi i bez tekstu po nim:
        # ``` wewnątrz bloku otwartego przez ```` jest zwykłą treścią.
        znak, dlugosc = otwarty
        if plotek and plotek[0] == znak and plotek[1] >= dlugosc and linia.strip() == znak * len(linia.strip()):
            otwarty = None
    return indeksy


def podziel_na_sekcje(tekst, prefiks="## "):
    """Zwraca (tekst przed pierwszą sekcją, [(nagłówek, pełny tekst sekcji z nagłówkiem), ...])."""
    linie = tekst.split("\n")
    indeksy = indeksy_naglowkow(linie, prefiks)
    przed = "\n".join(linie[: indeksy[0]] if indeksy else linie).strip()
    sekcje = []
    for i, start in enumerate(indeksy):
        koniec = indeksy[i + 1] if i + 1 < len(indeksy) else len(linie)
        sekcje.append((linie[start].rstrip(), "\n".join(linie[start:koniec]).rstrip()))
    return przed, sekcje


# ---------------------------------------------------------------- plik projektu

def wydziel_frontmatter(tekst):
    """Zwraca (linie frontmattera, reszta pliku)."""
    linie = tekst.split("\n")
    if linie[0].strip() != "---":
        raise BladReguly("AGENTS.projekt.md: plik musi zaczynać się od frontmattera (linia ---)")
    for numer in range(1, len(linie)):
        if linie[numer].strip() == "---":
            return linie[1:numer], "\n".join(linie[numer + 1:])
    raise BladReguly("AGENTS.projekt.md: frontmatter nie ma zamykającej linii ---")


def bez_komentarza(linia):
    """Odcina komentarz `# …` zaczynający się na początku linii albo po spacji (`C# 12` zostaje)."""
    return re.sub(r"(^|\s)#.*$", "", linia).rstrip()


def parsuj_frontmatter(linie):
    """Czyta `klucz: wartość` i listy `- element`; zwraca słownik tekstów i list."""
    pola = {}
    klucz = None
    for surowa in linie:
        linia = bez_komentarza(surowa)
        if not linia.strip():
            continue
        tekst = linia.strip()
        if tekst.startswith("- "):
            if klucz is None or not isinstance(pola[klucz], list):
                raise BladReguly(f"AGENTS.projekt.md: element listy bez pola listy: {tekst}")
            pola[klucz].append(tekst[2:].strip())
            continue
        if linia[0] in " \t" or ":" not in tekst:
            raise BladReguly(f"AGENTS.projekt.md: nieczytelna linia frontmattera: {surowa.strip()}")
        klucz, wartosc = (czesc.strip() for czesc in tekst.split(":", 1))
        if klucz not in POLA_PROJEKTU:
            raise BladReguly(f"AGENTS.projekt.md: nieznane pole „{klucz}” (dozwolone: {', '.join(POLA_PROJEKTU)})")
        if klucz in pola:
            raise BladReguly(f"AGENTS.projekt.md: pole „{klucz}” występuje dwa razy")
        pola[klucz] = wartosc if wartosc else []
    return pola


def pole_tekstowe(pola, klucz, wymagane):
    wartosc = pola.get(klucz)
    if wartosc is None or wartosc == []:
        if wymagane:
            raise BladReguly(f"AGENTS.projekt.md: brak pola „{klucz}”")
        return None
    if isinstance(wartosc, list):
        raise BladReguly(f"AGENTS.projekt.md: pole „{klucz}” ma mieć jedną wartość, nie listę")
    return wartosc


def pole_listy(pola, klucz):
    wartosc = pola.get(klucz, [])
    if not isinstance(wartosc, list):
        raise BladReguly(f"AGENTS.projekt.md: pole „{klucz}” ma być listą (`- element`)")
    return wartosc


def sprawdz_sciezke_zastap(blok, plik):
    """Warianty projektu leżą tylko w `.reguly/` repozytorium, żeby nie sięgać do dowolnych plików."""
    czesci = plik.replace("\\", "/").split("/")
    w_katalogu_reguly = czesci[0] == ".reguly" and len(czesci) >= 2
    if not w_katalogu_reguly or any(czesc in ("", ".", "..") for czesc in czesci):
        raise BladReguly(f"AGENTS.projekt.md: pole „zastap” — plik dla {blok} musi leżeć w katalogu .reguly/ "
                         f"repozytorium (jest: {plik})")


def bez_pustych_linii_na_brzegach(tekst):
    linie = tekst.split("\n")
    while linie and not linie[0].strip():
        linie.pop(0)
    while linie and not linie[-1].strip():
        linie.pop()
    return "\n".join(linie).rstrip()


def wczytaj_kontenery(reszta):
    """Dzieli treść pliku projektu na kontenery `# Wstęp`, `# Fakty projektu` itd.; zwraca {nazwa: treść}."""
    dozwolone = ", ".join(f"„# {nazwa}”" for nazwa in KONTENERY_PROJEKTU)
    przed, kontenery_tekst = podziel_na_sekcje(reszta, "# ")
    if przed:
        raise BladReguly(f"AGENTS.projekt.md: tekst przed pierwszym kontenerem „# …” (dozwolone kontenery: {dozwolone})")
    kontenery = {}
    for naglowek, tresc in kontenery_tekst:
        nazwa = naglowek[2:].strip()
        if nazwa not in KONTENERY_PROJEKTU:
            raise BladReguly(f"AGENTS.projekt.md: niedozwolony nagłówek „{naglowek}” (dozwolone kontenery: {dozwolone})")
        if nazwa in kontenery:
            raise BladReguly(f"AGENTS.projekt.md: kontener „# {nazwa}” występuje dwa razy")
        kontenery[nazwa] = bez_pustych_linii_na_brzegach(tresc.partition("\n")[2])
        if not kontenery[nazwa]:
            raise BladReguly(f"AGENTS.projekt.md: kontener „# {nazwa}” jest pusty")
    return kontenery


def wczytaj_projekt(repo):
    tekst = czytaj_tekst(repo / "AGENTS.projekt.md")
    linie_pol, reszta = wydziel_frontmatter(tekst)
    pola = parsuj_frontmatter(linie_pol)

    stos = pole_tekstowe(pola, "stos", wymagane=True)
    if stos not in STOSY:
        raise BladReguly(f"AGENTS.projekt.md: pole „stos” ma być jednym z: {', '.join(STOSY)} (jest: {stos})")

    zastap = {}
    for element in pole_listy(pola, "zastap"):
        if ":" not in element:
            raise BladReguly(f"AGENTS.projekt.md: element „zastap” ma postać `blok: plik` (jest: {element})")
        blok, plik = (czesc.strip() for czesc in element.split(":", 1))
        sprawdz_sciezke_zastap(blok, plik)
        zastap[blok] = plik

    sekcje = wczytaj_kontenery(reszta)

    produkt = pole_tekstowe(pola, "produkt", wymagane=False)
    if WSPOLNE in sekcje and produkt is None:
        raise BladReguly(f"AGENTS.projekt.md: kontener „# {WSPOLNE}” wymaga pola „produkt”")

    return Projekt(
        tytul=pole_tekstowe(pola, "tytul", wymagane=True),
        stos=stos,
        produkt=produkt,
        pomin=pole_listy(pola, "pomin"),
        zastap=zastap,
        sekcje=sekcje,
    )


# ---------------------------------------------------------------- bloki wspólne

def wczytaj_blok(sciezka, nazwa):
    """Czyta blok i sprawdza, że zaczyna się od nagłówka `## `."""
    if not sciezka.is_file():
        raise BladReguly(f"Brak bloku {nazwa} ({sciezka})")
    tresc = czytaj_tekst(sciezka).strip("\n").rstrip()
    if not tresc.startswith("## "):
        raise BladReguly(f"Blok {nazwa} musi zaczynać się od nagłówka „## …”")
    return tresc


def wczytaj_bloki(zrodlo, stos):
    """Zwraca (kontrakt wykonawcy, {nazwa bloku stosu: treść}) w kolejności NN."""
    kontrakt = wczytaj_blok(zrodlo / "kontrakt-wykonawcy.md", "kontrakt-wykonawcy.md")
    katalog = zrodlo / stos
    if not katalog.is_dir():
        raise BladReguly(f"Brak katalogu bloków stosu: {katalog}")
    bloki = {}
    for plik in sorted(katalog.glob("*.md")):
        if not re.fullmatch(r"\d\d-.+\.md", plik.name):
            raise BladReguly(f"Blok {stos}/{plik.name}: nazwa musi mieć postać NN-<temat>.md (NN to dwie cyfry)")
        nazwa = f"{stos}/{plik.name}"
        bloki[nazwa] = wczytaj_blok(plik, nazwa)
    return kontrakt, bloki


# ---------------------------------------------------------------- składanie pliku

def sprawdz_pomin_i_zastap(projekt, bloki):
    for nazwa in projekt.pomin:
        if nazwa not in bloki:
            raise BladReguly(f"AGENTS.projekt.md: „pomin” wskazuje nieistniejący blok {nazwa}")
    for nazwa in projekt.zastap:
        if nazwa not in bloki:
            raise BladReguly(f"AGENTS.projekt.md: „zastap” wskazuje nieistniejący blok {nazwa}")
        if nazwa in projekt.pomin:
            raise BladReguly(f"AGENTS.projekt.md: blok {nazwa} jest jednocześnie w „pomin” i „zastap”")


def zloz_tresc(repo, zrodlo):
    """Składa treść AGENTS.md bez nagłówka z SHA, w kolejności z README."""
    projekt = wczytaj_projekt(repo)
    kontrakt, bloki = wczytaj_bloki(zrodlo, projekt.stos)
    sprawdz_pomin_i_zastap(projekt, bloki)

    czesci = [f"# {projekt.tytul}"]
    if WSTEP in projekt.sekcje:
        czesci.append(projekt.sekcje[WSTEP])
    czesci.append(kontrakt)
    for nazwa in (WSPOLNE, FAKTY):
        if nazwa in projekt.sekcje:
            czesci.append(projekt.sekcje[nazwa])
    for nazwa, tresc in bloki.items():
        if nazwa in projekt.pomin:
            continue
        if nazwa in projekt.zastap:
            tresc = wczytaj_blok(repo / projekt.zastap[nazwa], projekt.zastap[nazwa])
        czesci.append(tresc)
    if WYJATKI in projekt.sekcje:
        czesci.append(projekt.sekcje[WYJATKI])
    tresc = "\n\n".join(czesci) + "\n"
    sprawdz_unikalne_naglowki(tresc)
    return tresc


def sprawdz_unikalne_naglowki(tresc):
    """Każdy nagłówek „## …” występuje raz: wykonawca i architekt szukają sekcji po nagłówku i czytają pierwszą."""
    linie = tresc.split("\n")
    widziane = set()
    for numer in indeksy_naglowkow(linie):
        naglowek = linie[numer].rstrip()
        if naglowek in widziane:
            raise BladReguly(f"Nagłówek „{naglowek}” występuje w AGENTS.md więcej niż raz — "
                             "fakty i wyjątki projektu nie mogą używać nagłówków bloków (użyj „### …” albo „zastap”)")
        widziane.add(naglowek)


def zloz_plik(tresc, sha):
    skrot = hashlib.sha256(tresc.encode("utf-8")).hexdigest()
    naglowek = (
        f"<!-- PLIK GENEROWANY — nie edytuj ręcznie. Źródło: {REPO_ZRODLA}@{sha} (reguly/) + AGENTS.projekt.md. "
        f"Regeneracja: python <Claude_Skills>/narzedzia/reguly/reguly.py --generuj --repo . | skrót: {skrot} -->"
    )
    return naglowek + "\n\n" + tresc


def sha_z_naglowka(tekst):
    """SHA źródła z pierwszej linii AGENTS.md albo None, gdy nagłówka nie ma."""
    pierwsza = tekst.split("\n", 1)[0]
    if not pierwsza.startswith("<!-- PLIK GENEROWANY"):
        return None
    znaleziony = re.search(re.escape(REPO_ZRODLA) + r"@(\S+)", pierwsza)
    return znaleziony.group(1) if znaleziony else None


# ---------------------------------------------------------------- SHA źródła (git, tylko odczyt)

def git(zrodlo, *argumenty):
    try:
        wynik = subprocess.run(["git", "-C", str(zrodlo), *argumenty], capture_output=True, text=True, encoding="utf-8")
    except FileNotFoundError:
        raise BladReguly("Nie znaleziono polecenia git (potrzebne do ustalenia SHA źródła; można podać --sha)")
    if wynik.returncode != 0:
        raise BladReguly(f"git {' '.join(argumenty)} w {zrodlo} nie powiodło się: {wynik.stderr.strip()}"
                         " (źródło nie jest repozytorium git? można podać --sha)")
    return wynik.stdout.strip()


def ustal_sha(zrodlo):
    """Zwraca (SHA, czy źródło ma niezatwierdzone zmiany)."""
    sha = git(zrodlo, "rev-parse", "HEAD")
    zmiany = git(zrodlo, "status", "--porcelain", "--", ".")
    return sha, bool(zmiany)


# ---------------------------------------------------------------- rozmiar

def sekcja_na_granicy(tekst, granica):
    """Nagłówek sekcji `##`, w której wypada bajt o numerze `granica`."""
    linie = tekst.split("\n")
    naglowki = set(indeksy_naglowkow(linie))
    bajty = 0
    sekcja = None
    for numer, linia in enumerate(linie):
        if bajty >= granica:
            break
        if numer in naglowki:
            sekcja = linia
        bajty += len(linia.encode("utf-8")) + 1
    return sekcja or "(przed pierwszą sekcją)"


def sprawdz_rozmiar(tekst, nazwa, co="AGENTS.md"):
    """Wypisuje ostrzeżenie albo błąd rozmiaru; zwraca True, gdy tekst jest za duży.

    `tekst` ma zachować końce linii z dysku, bo rozmiar liczymy w bajtach (CRLF to o bajt więcej na linię).
    """
    rozmiar = len(tekst.encode("utf-8"))
    if rozmiar > LIMIT_OSTRZEZENIA:
        sekcja = sekcja_na_granicy(tekst, LIMIT_OSTRZEZENIA)
        print(f"{nazwa}: UWAGA — {co} ma {rozmiar} B; granicę {LIMIT_OSTRZEZENIA} B "
              f"(Antigravity może ucinać dalszą część) przekracza sekcja „{sekcja}”")
    if rozmiar > LIMIT_BLEDU:
        print(f"{nazwa}: BŁĄD — {co} ma {rozmiar} B, a Muse nie czyta plików większych niż {LIMIT_BLEDU} B")
        return True
    return False


# ---------------------------------------------------------------- polecenia

def zapisz_atomowo(sciezka, bajty):
    """Zapisuje plik przez tymczasowy plik obok i `os.replace`, żeby przerwanie nie zostawiło ściętego pliku."""
    uprawnienia = sciezka.stat().st_mode & 0o777 if sciezka.exists() else 0o644
    deskryptor, nazwa_tymczasowa = tempfile.mkstemp(dir=sciezka.parent, prefix=f".{sciezka.name}.", suffix=".tmp")
    try:
        with os.fdopen(deskryptor, "wb") as plik:
            plik.write(bajty)
        os.chmod(nazwa_tymczasowa, uprawnienia)  # mkstemp tworzy plik z uprawnieniami 0600
        os.replace(nazwa_tymczasowa, sciezka)
    except BaseException:
        Path(nazwa_tymczasowa).unlink(missing_ok=True)
        raise


def generuj_repo(repo, zrodlo, sha):
    if not (repo / "AGENTS.projekt.md").is_file():
        print(f"{repo.name}: brak AGENTS.projekt.md — repozytorium nie jest objęte generatorem")
        return 2
    plik = zloz_plik(zloz_tresc(repo, zrodlo), sha)
    # Za duży wynik nie trafia na dysk: poprzedni AGENTS.md zostaje, dopóki źródło się nie zmieści w limicie.
    if sprawdz_rozmiar(plik, repo.name, co="wynik generatora"):
        print(f"{repo.name}: AGENTS.md nie został zapisany")
        return 1
    zapisz_atomowo(repo / "AGENTS.md", plik.encode("utf-8"))
    print(f"{repo.name}: zapisano AGENTS.md, {len(plik.encode('utf-8'))} B")
    return 0


def tekst_roznic(stary, nowy, nazwa_starego, nazwa_nowego, max_linii):
    """Unified diff dwóch tekstów, skrócony do `max_linii` linii (razem z znacznikiem skrócenia)."""
    roznice = list(difflib.unified_diff(
        stary.split("\n"), nowy.split("\n"), nazwa_starego, nazwa_nowego, lineterm=""))
    if len(roznice) > max_linii:
        roznice = roznice[: max_linii - 1] + ["… (dalsze różnice pominięto)"]
    return "\n".join(roznice)


def komunikat_krotki(rozni_sie, rozmiar):
    """Jedna linia dla hooka SessionStart (hook bierze pierwszą linię): rozmiar i/lub różnica z poleceniem regeneracji."""
    za_duzy = rozmiar > LIMIT_BLEDU
    polecenie = f"python {SKRYPT} --generuj --repo ."
    if za_duzy and rozni_sie:
        return f"AGENTS.md: za duży ({rozmiar} B) i różni się od źródła — {polecenie}"
    if rozni_sie:
        return f"AGENTS.md różni się od źródła — {polecenie}"
    if za_duzy:
        return f"AGENTS.md: za duży ({rozmiar} B, limit {LIMIT_BLEDU} B)"
    return None


def sprawdz_repo(repo, zrodlo, sha, krotko):
    """Kod wyjścia: 0 zgodne, 1 różnica albo za duży plik, 2 repo nieobjęte."""
    if not (repo / "AGENTS.projekt.md").is_file():
        return 2
    plik_agents = repo / "AGENTS.md"
    istniejacy = czytaj_tekst(plik_agents) if plik_agents.is_file() else ""
    # Gdy nie podano SHA, bierzemy go z nagłówka: samo przesunięcie HEAD w Claude_Skills nie jest różnicą.
    sha = sha or sha_z_naglowka(istniejacy) or "brak-naglowka"
    oczekiwany = zloz_plik(zloz_tresc(repo, zrodlo), sha)
    rozni_sie = istniejacy != oczekiwany

    # Rozmiar liczymy na prawdziwym pliku z dysku (z CRLF po checkoucie na Windows), nie na tekście po normalizacji.
    na_dysku = plik_agents.read_bytes().decode("utf-8") if plik_agents.is_file() else ""

    if krotko:
        # Tryb krótki: dokładnie jedna linia i bez ostrzeżeń o 24 000 B; liczy się większy z dwóch rozmiarów.
        rozmiar = max(len(na_dysku.encode("utf-8")), len(oczekiwany.encode("utf-8")))
        komunikat = komunikat_krotki(rozni_sie, rozmiar)
        if komunikat:
            print(komunikat)
        return 1 if komunikat else 0

    za_duzy = sprawdz_rozmiar(na_dysku, repo.name, co="AGENTS.md na dysku") if na_dysku else False
    if rozni_sie:
        # Plik z dysku jest inny niż wynik generatora, więc ten drugi też musi się mieścić w limicie.
        sprawdz_rozmiar(oczekiwany, repo.name, co="wynik generatora")
        print(f"{repo.name}: AGENTS.md różni się od źródła")
        print(tekst_roznic(istniejacy, oczekiwany, "AGENTS.md", "ze źródła", MAX_LINII_DIFFU))
        return 1
    if za_duzy:
        return 1
    print(f"{repo.name}: AGENTS.md zgodny ze źródłem")
    return 0


def repozytoria_z_projektem(korzen):
    return sorted(p for p in korzen.iterdir() if p.is_dir() and (p / "AGENTS.projekt.md").is_file())


def sprawdz_sekcje_produktow(repozytoria):
    """Treść kontenera „Wspólne dla produktu” musi być bajt w bajt taka sama w repozytoriach jednego produktu."""
    grupy = {}
    for repo in repozytoria:
        try:
            projekt = wczytaj_projekt(repo)
        except BladReguly:
            continue  # błąd pliku projektu zgłosiło już sprawdzenie samego repozytorium
        if projekt.produkt:
            grupy.setdefault(projekt.produkt, []).append((repo.name, projekt.sekcje.get(WSPOLNE, "")))

    rozjazd = False
    for produkt, repozytoria_produktu in grupy.items():
        for (nazwa_a, tekst_a), (nazwa_b, tekst_b) in itertools.combinations(repozytoria_produktu, 2):
            if tekst_a == tekst_b:
                continue
            rozjazd = True
            print(f"Produkt {produkt}: treść kontenera „# {WSPOLNE}” różni się między {nazwa_a} a {nazwa_b}")
            print(tekst_roznic(tekst_a, tekst_b, nazwa_a, nazwa_b, 10))
    return rozjazd


def sprawdz_wszystkie(korzen, zrodlo, sha, krotko):
    repozytoria = repozytoria_z_projektem(korzen)
    if not repozytoria:
        print(f"Brak repozytoriów z AGENTS.projekt.md w {korzen}")
        return 2
    kod = 0
    for repo in repozytoria:
        try:
            wynik = sprawdz_repo(repo, zrodlo, sha, krotko)
        except BladReguly as blad:
            print(f"{repo.name}: BŁĄD — {blad}")
            wynik = 1
        kod = max(kod, wynik)
    if sprawdz_sekcje_produktow(repozytoria):
        kod = 1
    return kod


def generuj_wszystkie(korzen, zrodlo, sha):
    repozytoria = repozytoria_z_projektem(korzen)
    if not repozytoria:
        print(f"Brak repozytoriów z AGENTS.projekt.md w {korzen}")
        return 2
    kod = 0
    for repo in repozytoria:
        try:
            kod = max(kod, generuj_repo(repo, zrodlo, sha))
        except BladReguly as blad:
            print(f"{repo.name}: BŁĄD — {blad}")
            kod = 1
    return kod


# ---------------------------------------------------------------- porównanie ze starym AGENTS.md (migracja)

IDENTYCZNA = "identyczna"
ZMIENIONA = "zmieniona"
TYLKO_W_STARYM = "tylko w starym"
TYLKO_W_NOWYM = "tylko w nowym"
NAGLOWEK_PREAMBULY = "(preambuła)"  # tekst między `# tytuł` a pierwszym `##`
NAGLOWEK_TYTULU = "(tytuł)"


def sekcje_do_porownania(sekcje):
    """Zwraca {klucz: (nagłówek, tekst sekcji)}; klucz to nagłówek bez wielkości liter i spacji na końcu.

    Powtórzony nagłówek dostaje numer wystąpienia, żeby żadna sekcja nie zniknęła z porównania.
    """
    wynik = {}
    for naglowek, tresc in sekcje:
        klucz = naglowek[3:].rstrip().lower()
        numer = 2
        while klucz in wynik:
            klucz = f"{naglowek[3:].rstrip().lower()} #{numer}"
            numer += 1
        wynik[klucz] = (naglowek, tresc)
    return wynik


def bez_bialych_znakow_na_koncach(tresc):
    """Treść do porównania: bez różnic w spacjach na końcach linii i pustych linii na końcu."""
    return "\n".join(linia.rstrip() for linia in tresc.split("\n")).strip()


def rozmiar_sekcji(sekcja):
    return "-" if sekcja is None else str(len(sekcja[1].encode("utf-8")))


def tytul_i_preambula(przed):
    """Dzieli tekst przed pierwszą sekcją `##` na linię `# tytuł` i preambułę (resztę).

    Komentarz HTML z nagłówkiem generatora nie należy do żadnej z nich.
    """
    linie = przed.split("\n")
    if linie[0].startswith("<!-- PLIK GENEROWANY"):
        linie = linie[1:]
    tekst = bez_pustych_linii_na_brzegach("\n".join(linie))
    if not tekst.startswith("# "):
        return "", tekst
    tytul, _, preambula = tekst.partition("\n")
    return tytul.rstrip(), bez_pustych_linii_na_brzegach(preambula)


def status_pary(stara, nowa):
    """Status pary (stara sekcja, nowa sekcja); brak po obu stronach to nic do porównania, czyli identyczna."""
    if stara is None and nowa is None:
        return IDENTYCZNA
    if stara is None:
        return TYLKO_W_NOWYM
    if nowa is None:
        return TYLKO_W_STARYM
    if bez_bialych_znakow_na_koncach(stara[1]) == bez_bialych_znakow_na_koncach(nowa[1]):
        return IDENTYCZNA
    return ZMIENIONA


def pozycja_lub_none(naglowek, tresc):
    return (naglowek, tresc) if tresc else None


def porownaj_sekcje(stary_tekst, nowy_tekst):
    """Lista (nagłówek, status, stara sekcja, nowa sekcja).

    Najpierw „(preambuła)”, potem „(tytuł)” (tylko gdy się różni), potem sekcje starego pliku, na końcu nowe.
    """
    stary_przed, stare_sekcje = podziel_na_sekcje(stary_tekst)
    nowy_przed, nowe_sekcje = podziel_na_sekcje(nowy_tekst)
    stary_tytul, stara_preambula = tytul_i_preambula(stary_przed)
    nowy_tytul, nowa_preambula = tytul_i_preambula(nowy_przed)

    wiersze = []
    stara = pozycja_lub_none(NAGLOWEK_PREAMBULY, stara_preambula)
    nowa = pozycja_lub_none(NAGLOWEK_PREAMBULY, nowa_preambula)
    wiersze.append((NAGLOWEK_PREAMBULY, status_pary(stara, nowa), stara, nowa))

    stara = pozycja_lub_none(NAGLOWEK_TYTULU, stary_tytul)
    nowa = pozycja_lub_none(NAGLOWEK_TYTULU, nowy_tytul)
    if status_pary(stara, nowa) != IDENTYCZNA:
        wiersze.append((NAGLOWEK_TYTULU, status_pary(stara, nowa), stara, nowa))

    stare = sekcje_do_porownania(stare_sekcje)
    nowe = sekcje_do_porownania(nowe_sekcje)
    for klucz, stara in stare.items():
        nowa = nowe.get(klucz)
        wiersze.append((stara[0], status_pary(stara, nowa), stara, nowa))
    for klucz, nowa in nowe.items():
        if klucz not in stare:
            wiersze.append((nowa[0], TYLKO_W_NOWYM, None, nowa))
    return wiersze


def porownaj_repo(repo, zrodlo, stary_plik, szczegoly):
    """Składa AGENTS.md jak --generuj, ale go nie zapisuje; wypisuje tabelę sekcji (z preambułą) stary → nowy.

    Kod wyjścia: 0 wszystkie sekcje identyczne, 1 są różnice.
    """
    if not (repo / "AGENTS.projekt.md").is_file():
        raise BladReguly(f"{repo.name}: brak AGENTS.projekt.md — repozytorium nie jest objęte generatorem")
    if not stary_plik.is_file():
        raise BladReguly(f"Brak starego pliku do porównania: {stary_plik}")
    stary_tekst = czytaj_tekst(stary_plik)
    nowy_tekst = zloz_tresc(repo, zrodlo)
    wiersze = porownaj_sekcje(stary_tekst, nowy_tekst)

    print("| Nagłówek | Status | Rozmiar stary → nowy [B] |")
    print("|---|---|---|")
    for naglowek, status, stara, nowa in wiersze:
        print(f"| {naglowek} | {status} | {rozmiar_sekcji(stara)} → {rozmiar_sekcji(nowa)} |")
    liczby = {status: sum(1 for wiersz in wiersze if wiersz[1] == status)
              for status in (IDENTYCZNA, ZMIENIONA, TYLKO_W_STARYM, TYLKO_W_NOWYM)}
    print(f"Sekcje: {liczby[IDENTYCZNA]} identyczne, {liczby[ZMIENIONA]} zmienione, "
          f"{liczby[TYLKO_W_STARYM]} tylko w starym, {liczby[TYLKO_W_NOWYM]} tylko w nowym; "
          f"plik stary {len(stary_plik.read_bytes())} B, nowy {len(nowy_tekst.encode('utf-8'))} B (bez nagłówka generatora)")

    if szczegoly:
        for naglowek, status, stara, nowa in wiersze:
            if status == ZMIENIONA:
                print(f"\nRóżnice w sekcji {naglowek}:")
                print(tekst_roznic(bez_bialych_znakow_na_koncach(stara[1]), bez_bialych_znakow_na_koncach(nowa[1]),
                                   "stary", "nowy", MAX_LINII_DIFFU_SEKCJI))
    return 0 if all(wiersz[1] == IDENTYCZNA for wiersz in wiersze) else 1


def zbuduj_parser():
    parser = argparse.ArgumentParser(description="Generator AGENTS.md ze wspólnych bloków reguł i AGENTS.projekt.md.")
    tryb = parser.add_mutually_exclusive_group(required=True)
    tryb.add_argument("--generuj", action="store_true", help="zapisz AGENTS.md")
    tryb.add_argument("--check", action="store_true", help="porównaj AGENTS.md ze źródłem (kod 0 / 1 / 2)")
    tryb.add_argument("--sha-z-naglowka", action="store_true", help="wypisz SHA źródła z nagłówka AGENTS.md")
    tryb.add_argument("--porownaj", metavar="STARY_AGENTS_MD",
                      help="porównaj sekcje starego AGENTS.md z wynikiem generatora (bez zapisu); kod 0 / 1 / 2")
    parser.add_argument("--repo", help="ścieżka repozytorium")
    parser.add_argument("--wszystkie", action="store_true", help="wszystkie repozytoria z AGENTS.projekt.md w korzeniu")
    parser.add_argument("--korzen", default=str(KORZEN_DOMYSLNY), help="korzeń dla --wszystkie")
    parser.add_argument("--zrodlo", default=str(ZRODLO_DOMYSLNE), help="katalog wspólnych bloków")
    parser.add_argument("--sha", help="SHA źródła; bez niego: z nagłówka AGENTS.md (--check) albo z git (--generuj)")
    parser.add_argument("--krotko", action="store_true", help="--check: jedna linia przy różnicy, cisza przy kodzie 2")
    parser.add_argument("--szczegoly", action="store_true", help="--porownaj: diff każdej zmienionej sekcji")
    return parser


def uruchom_porownanie(args):
    """Błąd danych (brak pliku, zły plik projektu) to kod 2, żeby odróżnić go od zwykłej różnicy (kod 1)."""
    try:
        return porownaj_repo(Path(args.repo).resolve(), Path(args.zrodlo).resolve(),
                             Path(args.porownaj).resolve(), args.szczegoly)
    except BladReguly as blad:
        print(f"BŁĄD: {blad}", file=sys.stderr)
        return 2


def uruchom(args, parser):
    if args.sha_z_naglowka:
        if not args.repo:
            parser.error("--sha-z-naglowka wymaga --repo")
        plik = Path(args.repo).resolve() / "AGENTS.md"
        sha = sha_z_naglowka(czytaj_tekst(plik)) if plik.is_file() else None
        if not sha:
            raise BladReguly(f"{plik} nie ma nagłówka generatora z SHA")
        print(sha)
        return 0

    if args.szczegoly and not args.porownaj:
        parser.error("--szczegoly działa tylko z --porownaj")
    if args.porownaj:
        if not args.repo or args.wszystkie:
            parser.error("--porownaj wymaga --repo (i nie działa z --wszystkie)")
        return uruchom_porownanie(args)
    if bool(args.repo) == args.wszystkie:
        parser.error("podaj dokładnie jedno z: --repo <ścieżka>, --wszystkie")
    zrodlo = Path(args.zrodlo).resolve()
    korzen = Path(args.korzen).resolve()

    if args.wszystkie and not korzen.is_dir():
        print(f"BŁĄD: katalog podany w --korzen nie istnieje: {korzen}", file=sys.stderr)
        return 2

    if args.check:
        if args.wszystkie:
            return sprawdz_wszystkie(korzen, zrodlo, args.sha, args.krotko)
        return sprawdz_repo(Path(args.repo).resolve(), zrodlo, args.sha, args.krotko)

    sha = args.sha
    if not sha:
        sha, zmiany = ustal_sha(zrodlo)
        if zmiany:
            sha += "+zmiany"
            print(f"UWAGA: {zrodlo} ma niezatwierdzone zmiany — SHA zapisano jako {sha}. Przed pushem repozytorium "
                  f"wypchnij {REPO_ZRODLA} i wygeneruj AGENTS.md ponownie (CI odrzuca +zmiany).")
    if args.wszystkie:
        return generuj_wszystkie(korzen, zrodlo, sha)
    return generuj_repo(Path(args.repo).resolve(), zrodlo, sha)


def main(argv=None):
    parser = zbuduj_parser()
    args = parser.parse_args(argv)
    try:
        return uruchom(args, parser)
    except BladReguly as blad:
        print(f"BŁĄD: {blad}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")  # konsola Windows (cp1250) nie zna „—” ani „„”
    sys.stderr.reconfigure(encoding="utf-8")
    sys.exit(main())
