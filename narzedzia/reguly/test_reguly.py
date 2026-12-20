# Testy generatora AGENTS.md na fikcyjnych blokach w katalogach tymczasowych.
# Uruchomienie: python -m unittest test_reguly (z katalogu narzedzia/reguly) albo podanie ścieżki pliku.
import contextlib
import hashlib
import io
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))  # import działa przy uruchomieniu z dowolnego katalogu
import reguly

SHA = "a" * 40

KONTRAKT = "## Kontrakt\n\nWykonawca nie commituje."
BLOKI_FE = {
    "10-zasady.md": "## Zasady\n\nTreść zasad.",
    "14-primeng.md": "## PrimeNG\n\nKomponenty PrimeNG.",
    "16-styling.md": "## Styling\n\nWspólny styling.",
}
PROJEKT_FE = """---
tytul: Project Standards — Frontend
stos: fe            # fe | be
produkt: zebrani
---
# Wstęp
Wstęp FE.

# Wspólne dla produktu
## Wspólne
Wspólna treść produktu.

# Fakty projektu
## Project Facts for Executors (both stacks)
Fakt FE.

# Wyjątki
## Wyjątki
Wyjątek FE.
"""


def zapisz(sciezka, tekst):
    sciezka.parent.mkdir(parents=True, exist_ok=True)
    sciezka.write_bytes(tekst.encode("utf-8"))


def uruchom(*argumenty):
    """Uruchamia reguly.main i zwraca (kod wyjścia, wypisany tekst, tekst błędów)."""
    wyjscie, bledy = io.StringIO(), io.StringIO()
    with contextlib.redirect_stdout(wyjscie), contextlib.redirect_stderr(bledy):
        kod = reguly.main(list(argumenty))
    return kod, wyjscie.getvalue(), bledy.getvalue()


class TestReguly(unittest.TestCase):
    def setUp(self):
        self.katalog = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.katalog, ignore_errors=True)
        self.zrodlo = self.katalog / "reguly"
        zapisz(self.zrodlo / "kontrakt-wykonawcy.md", KONTRAKT)
        for nazwa, tresc in BLOKI_FE.items():
            zapisz(self.zrodlo / "fe" / nazwa, tresc)
        zapisz(self.zrodlo / "be" / "10-be.md", "## Backend\n\nTreść BE.")

    def zrob_repo(self, nazwa="RepoFE", projekt=PROJEKT_FE):
        repo = self.katalog / nazwa
        zapisz(repo / "AGENTS.projekt.md", projekt)
        return repo

    def generuj(self, repo):
        return uruchom("--generuj", "--repo", str(repo), "--zrodlo", str(self.zrodlo), "--sha", SHA)

    def sprawdz(self, repo, *dodatkowe):
        return uruchom("--check", "--repo", str(repo), "--zrodlo", str(self.zrodlo), *dodatkowe)

    def wygenerowany(self, repo):
        return (repo / "AGENTS.md").read_text(encoding="utf-8")

    # ---- składanie

    def test_sklada_sekcje_w_ustalonej_kolejnosci(self):
        repo = self.zrob_repo()

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        kolejnosc = ["# Project Standards", "Wstęp FE.", "## Kontrakt", "## Wspólne",
                     "## Project Facts for Executors (both stacks)", "## Zasady", "## PrimeNG", "## Styling",
                     "## Wyjątki"]
        pozycje = [tekst.index(naglowek) for naglowek in kolejnosc]
        self.assertEqual(pozycje, sorted(pozycje))

    def test_kolejnosc_kontenerow_w_pliku_projektu_nie_wplywa_na_wynik(self):
        odwrocony = ("---\ntytul: Project Standards — Frontend\nstos: fe\nprodukt: zebrani\n---\n"
                     "# Wyjątki\n## Wyjątki\nWyjątek FE.\n\n# Fakty projektu\n## Fakty\nFakt FE.\n\n"
                     "# Wspólne dla produktu\n## Wspólne\nWspólna.\n\n# Wstęp\nWstęp FE.\n")
        repo = self.zrob_repo(projekt=odwrocony)

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        kolejnosc = ["# Project Standards", "Wstęp FE.", "## Kontrakt", "## Wspólne", "## Fakty", "## Zasady",
                     "## Wyjątki"]
        pozycje = [tekst.index(naglowek) for naglowek in kolejnosc]
        self.assertEqual(pozycje, sorted(pozycje))

    def test_naglowki_w_kontenerze_trafiaja_do_wyniku_doslownie(self):
        fakty = ("# Fakty projektu\n\n## Project Facts for Executors (both stacks)\nPierwszy fakt.\n"
                 "### Podsekcja\nSzczegół.\n\n## FE · CRM UI\nDrugi fakt.\n\n\n")
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\n" + fakty + "# Wyjątki\n## Wyjątki\nx\n")

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        self.assertIn("\n\n## Project Facts for Executors (both stacks)\nPierwszy fakt.\n### Podsekcja\nSzczegół.\n\n"
                      "## FE · CRM UI\nDrugi fakt.\n\n## Zasady", tekst)
        self.assertNotIn("# Fakty projektu", tekst)

    def test_bloki_stosu_ida_wedlug_numeru_nn_a_nie_alfabetu_tematu(self):
        zapisz(self.zrodlo / "fe" / "05-pierwszy.md", "## Pierwszy\n\nx")
        zapisz(self.zrodlo / "fe" / "99-ostatni.md", "## Ostatni\n\nx")
        repo = self.zrob_repo()

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        self.assertLess(tekst.index("## Pierwszy"), tekst.index("## Zasady"))
        self.assertLess(tekst.index("## Styling"), tekst.index("## Ostatni"))

    def test_miedzy_blokami_jest_jedna_pusta_linia(self):
        repo = self.zrob_repo()

        self.generuj(repo)

        self.assertIn("Treść zasad.\n\n## PrimeNG", self.wygenerowany(repo))

    def test_pomin_wycina_blok_stosu(self):
        projekt = PROJEKT_FE.replace("produkt: zebrani", "produkt: zebrani\npomin:\n  - fe/14-primeng.md")
        repo = self.zrob_repo(projekt=projekt)

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        self.assertNotIn("PrimeNG", tekst)
        self.assertIn("## Zasady", tekst)

    def test_zastap_podmienia_blok_wariantem_z_repo_w_tym_samym_miejscu(self):
        projekt = PROJEKT_FE.replace("produkt: zebrani", "produkt: zebrani\nzastap:\n  - fe/16-styling.md: .reguly/styling.md")
        repo = self.zrob_repo(projekt=projekt)
        zapisz(repo / ".reguly" / "styling.md", "## Styling\n\nWariant projektu.")

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        self.assertIn("Wariant projektu.", tekst)
        self.assertNotIn("Wspólny styling.", tekst)
        self.assertLess(tekst.index("## PrimeNG"), tekst.index("Wariant projektu."))

    def test_pomin_nieistniejacego_bloku_to_blad(self):
        projekt = PROJEKT_FE.replace("produkt: zebrani", "produkt: zebrani\npomin:\n  - fe/77-literowka.md")
        repo = self.zrob_repo(projekt=projekt)

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("fe/77-literowka.md", bledy)

    def test_wyjatek_pod_naglowkiem_bloku_to_blad(self):
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\n# Wyjątki\n## Styling\nWyjątek.\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("## Styling", bledy)

    def test_sekcje_projektu_sa_opcjonalne(self):
        repo = self.zrob_repo(projekt="---\ntytul: Minimalny\nstos: fe\n---\n")

        kod, _, _ = self.generuj(repo)

        self.assertEqual(kod, 0)
        self.assertTrue(self.wygenerowany(repo).startswith("<!--"))

    def test_stos_be_bierze_bloki_be(self):
        repo = self.zrob_repo(projekt="---\ntytul: Backend\nstos: be\n---\n")

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        self.assertIn("## Backend", tekst)
        self.assertNotIn("## Zasady", tekst)

    # ---- nagłówek

    def test_naglowek_ma_sha_zrodla_i_skrot_tresci_ponizej(self):
        repo = self.zrob_repo()

        self.generuj(repo)

        tekst = self.wygenerowany(repo)
        naglowek, _, tresc = tekst.partition("\n\n")
        self.assertIn(f"Źródło: DTCodePL/Claude_Skills@{SHA} (reguly/) + AGENTS.projekt.md", naglowek)
        self.assertIn("skrót: " + hashlib.sha256(tresc.encode("utf-8")).hexdigest(), naglowek)

    def test_sha_z_naglowka_wypisuje_samo_sha(self):
        repo = self.zrob_repo()
        self.generuj(repo)

        kod, wyjscie, _ = uruchom("--sha-z-naglowka", "--repo", str(repo))

        self.assertEqual((kod, wyjscie.strip()), (0, SHA))

    def test_sha_z_naglowka_bez_naglowka_to_blad(self):
        repo = self.zrob_repo()
        zapisz(repo / "AGENTS.md", "# Ręczny plik\n")

        kod, _, _ = uruchom("--sha-z-naglowka", "--repo", str(repo))

        self.assertEqual(kod, 1)

    def test_wynik_ma_konce_linii_lf_i_utf8_bez_bom(self):
        repo = self.zrob_repo()

        self.generuj(repo)

        surowe = (repo / "AGENTS.md").read_bytes()
        self.assertNotIn(b"\r", surowe)
        self.assertFalse(surowe.startswith(b"\xef\xbb\xbf"))
        self.assertTrue(surowe.endswith(b"\n") and not surowe.endswith(b"\n\n"))

    def test_crlf_w_bloku_i_w_pliku_projektu_daje_lf_w_wyniku(self):
        zapisz(self.zrodlo / "fe" / "10-zasady.md", "## Zasady\r\n\r\nLinia 1\r\nLinia 2\r\n")
        repo = self.zrob_repo(projekt=PROJEKT_FE.replace("\n", "\r\n"))

        self.generuj(repo)

        surowe = (repo / "AGENTS.md").read_bytes()
        self.assertNotIn(b"\r", surowe)
        self.assertIn(b"Linia 1\nLinia 2\n", surowe)

    # ---- check

    def test_check_po_generuj_daje_zero(self):
        repo = self.zrob_repo()
        self.generuj(repo)

        kod, _, _ = self.sprawdz(repo)

        self.assertEqual(kod, 0)

    def test_check_po_recznej_zmianie_linii_daje_jeden_i_diff(self):
        repo = self.zrob_repo()
        self.generuj(repo)
        plik = repo / "AGENTS.md"
        zapisz(plik, self.wygenerowany(repo).replace("Treść zasad.", "Treść zasad (ręcznie)."))

        kod, wyjscie, _ = self.sprawdz(repo)

        self.assertEqual(kod, 1)
        self.assertIn("-Treść zasad (ręcznie).", wyjscie)
        self.assertIn("+Treść zasad.", wyjscie)

    def test_check_krotko_wypisuje_jedna_linie_z_poleceniem_regeneracji(self):
        repo = self.zrob_repo()
        self.generuj(repo)
        zapisz(repo / "AGENTS.md", self.wygenerowany(repo) + "dopisek\n")

        kod, wyjscie, _ = self.sprawdz(repo, "--krotko")

        self.assertEqual(kod, 1)
        self.assertEqual(len(wyjscie.strip().split("\n")), 1)
        self.assertTrue(wyjscie.startswith("AGENTS.md różni się od źródła — python "))
        self.assertIn("reguly.py --generuj --repo .", wyjscie)

    def test_check_krotko_przy_zgodnym_pliku_milczy(self):
        repo = self.zrob_repo()
        self.generuj(repo)

        kod, wyjscie, bledy = self.sprawdz(repo, "--krotko")

        self.assertEqual((kod, wyjscie, bledy), (0, "", ""))

    def test_check_diff_ma_najwyzej_40_linii(self):
        repo = self.zrob_repo()
        zapisz(repo / "AGENTS.md", "\n".join(f"stara linia {i}" for i in range(200)))

        kod, wyjscie, _ = self.sprawdz(repo)

        self.assertEqual(kod, 1)
        diff = wyjscie.split("\n", 1)[1]  # pierwsza linia to zdanie o różnicy
        self.assertLessEqual(len(diff.strip().split("\n")), 40)

    def test_check_bez_agents_projekt_daje_dwa_i_cisze_przy_krotko(self):
        repo = self.katalog / "BezProjektu"
        repo.mkdir()

        kod, wyjscie, bledy = self.sprawdz(repo, "--krotko")

        self.assertEqual((kod, wyjscie, bledy), (2, "", ""))

    def test_check_z_sha_porownuje_z_podanym_sha(self):
        repo = self.zrob_repo()
        self.generuj(repo)

        kod, _, _ = self.sprawdz(repo, "--sha", SHA)
        kod_inny, _, _ = self.sprawdz(repo, "--sha", "b" * 40)

        self.assertEqual((kod, kod_inny), (0, 1))

    def test_check_nie_zglasza_roznicy_gdy_zmienil_sie_tylko_head_zrodla(self):
        # Bez --sha porównanie bierze SHA z nagłówka, więc nowy commit w Claude_Skills bez zmian reguł nie jest różnicą.
        repo = self.zrob_repo()
        self.generuj(repo)

        kod, _, _ = self.sprawdz(repo)

        self.assertEqual(kod, 0)

    def test_check_zgodny_plik_z_crlf_po_checkoucie_na_windows_jest_zgodny(self):
        repo = self.zrob_repo()
        self.generuj(repo)
        zapisz(repo / "AGENTS.md", self.wygenerowany(repo).replace("\n", "\r\n"))

        kod, _, _ = self.sprawdz(repo)

        self.assertEqual(kod, 0)

    # ---- plik projektu

    def test_nieznany_naglowek_pierwszego_poziomu_w_pliku_projektu_daje_blad_z_nazwa(self):
        repo = self.zrob_repo(projekt=PROJEKT_FE + "\n# Moje reguły\nCoś.\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("niedozwolony nagłówek", bledy)
        self.assertIn("# Moje reguły", bledy)
        self.assertFalse((repo / "AGENTS.md").exists())

    def test_tekst_przed_pierwszym_kontenerem_to_blad(self):
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\nLuźny tekst.\n# Fakty projektu\nx\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("tekst przed pierwszym kontenerem", bledy)

    def test_dawna_skladnia_sekcji_drugiego_poziomu_przed_kontenerem_to_blad(self):
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\n## Fakty projektu\nx\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("tekst przed pierwszym kontenerem", bledy)

    def test_pusty_kontener_to_blad_z_nazwa(self):
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\n# Fakty projektu\n\n# Wyjątki\nx\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("kontener „# Fakty projektu” jest pusty", bledy)

    def test_kontener_dwa_razy_to_blad(self):
        repo = self.zrob_repo(projekt="---\ntytul: T\nstos: fe\n---\n# Fakty projektu\na\n# Fakty projektu\nb\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("występuje dwa razy", bledy)

    def test_naglowek_w_bloku_kodu_nie_jest_kontenerem_ani_sekcja(self):
        projekt = PROJEKT_FE.replace("Fakt FE.", "```bash\n# Komentarz w skrypcie\n## Przykład w kodzie\n```")
        repo = self.zrob_repo(projekt=projekt)

        kod, _, _ = self.generuj(repo)

        self.assertEqual(kod, 0)

    def test_dluzszy_plotek_kodu_nie_konczy_sie_na_krotszym(self):
        fakty = "````md\n```\n# Wewnątrz krótkiego płotka\n```\n# Nadal w kodzie\n````"
        repo = self.zrob_repo(projekt=PROJEKT_FE.replace("Fakt FE.", fakty))

        kod, _, bledy = self.generuj(repo)

        self.assertEqual((kod, bledy), (0, ""))

    def test_plotek_tyldy_nie_zamyka_bloku_otwartego_przez_backticki(self):
        fakty = "```\n~~~\n# W kodzie\n```"
        repo = self.zrob_repo(projekt=PROJEKT_FE.replace("Fakt FE.", fakty))

        kod, _, _ = self.generuj(repo)

        self.assertEqual(kod, 0)

    def test_naglowek_po_zamknieciu_bloku_kodu_jest_znowu_kontenerem(self):
        fakty = "```\n# W kodzie\n```\n# Prawdziwy kontener"
        repo = self.zrob_repo(projekt=PROJEKT_FE.replace("Fakt FE.", fakty))

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("# Prawdziwy kontener", bledy)

    def test_zastap_poza_katalogiem_reguly_to_blad_z_nazwa_pola(self):
        for sciezka in ("docs/styling.md", "../styling.md", ".reguly/../styling.md", "C:/styling.md", ".reguly"):
            with self.subTest(sciezka=sciezka):
                projekt = PROJEKT_FE.replace("produkt: zebrani", f"produkt: zebrani\nzastap:\n  - fe/16-styling.md: {sciezka}")
                repo = self.zrob_repo(projekt=projekt)

                kod, _, bledy = self.generuj(repo)

                self.assertEqual(kod, 1)
                self.assertIn("pole „zastap”", bledy)
                self.assertIn(".reguly/", bledy)

    def test_nieznane_pole_frontmattera_to_blad(self):
        repo = self.zrob_repo(projekt="---\ntytul: X\nstos: fe\nstosy: be\n---\n")

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("nieznane pole „stosy”", bledy)

    def test_sekcja_produktu_bez_pola_produkt_to_blad(self):
        repo = self.zrob_repo(projekt=PROJEKT_FE.replace("produkt: zebrani\n", ""))

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("wymaga pola „produkt”", bledy)

    def test_blok_bez_naglowka_drugiego_poziomu_to_blad(self):
        zapisz(self.zrodlo / "fe" / "10-zasady.md", "Tekst bez nagłówka.\n")
        repo = self.zrob_repo()

        kod, _, bledy = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertIn("fe/10-zasady.md", bledy)

    # ---- --wszystkie i produkty

    def test_check_wszystkie_wykrywa_rozjazd_sekcji_produktu_miedzy_repo(self):
        repo_a = self.zrob_repo("ZebraniFE")
        repo_b = self.zrob_repo("ZebraniBE", PROJEKT_FE.replace("stos: fe", "stos: be")
                                .replace("Wspólna treść produktu.", "Inna treść produktu."))
        self.generuj(repo_a)
        self.generuj(repo_b)

        kod, wyjscie, _ = uruchom("--check", "--wszystkie", "--korzen", str(self.katalog), "--zrodlo", str(self.zrodlo))

        self.assertEqual(kod, 1)
        self.assertIn("Produkt zebrani", wyjscie)
        self.assertIn("ZebraniBE a ZebraniFE", wyjscie)

    def test_check_wszystkie_przy_zgodnych_repo_daje_zero(self):
        self.generuj(self.zrob_repo("ZebraniFE"))
        self.generuj(self.zrob_repo("ZebraniBE", PROJEKT_FE.replace("stos: fe", "stos: be")))

        kod, _, _ = uruchom("--check", "--wszystkie", "--korzen", str(self.katalog), "--zrodlo", str(self.zrodlo))

        self.assertEqual(kod, 0)

    def test_check_wszystkie_pomija_katalogi_bez_agents_projekt(self):
        self.generuj(self.zrob_repo("ZebraniFE"))
        (self.katalog / "Obce").mkdir()

        kod, wyjscie, _ = uruchom("--check", "--wszystkie", "--korzen", str(self.katalog), "--zrodlo", str(self.zrodlo))

        self.assertEqual(kod, 0)
        self.assertNotIn("Obce", wyjscie)

    def test_generuj_wszystkie_zapisuje_agents_md_w_kazdym_repo(self):
        repo_a = self.zrob_repo("ZebraniFE")
        repo_b = self.zrob_repo("ZebraniBE", PROJEKT_FE.replace("stos: fe", "stos: be"))

        kod, _, _ = uruchom("--generuj", "--wszystkie", "--korzen", str(self.katalog),
                            "--zrodlo", str(self.zrodlo), "--sha", SHA)

        self.assertEqual(kod, 0)
        self.assertTrue((repo_a / "AGENTS.md").is_file())
        self.assertTrue((repo_b / "AGENTS.md").is_file())

    # ---- rozmiar

    def zrob_repo_z_blokiem_o_rozmiarze(self, bajty):
        """Repo z jednym dużym blokiem „Wielki”; zwraca repo."""
        zapisz(self.zrodlo / "fe" / "50-wielki.md", "## Wielki\n\n" + ("x" * 99 + "\n") * (bajty // 100))
        return self.zrob_repo()

    def test_ostrzega_powyzej_24000_b_i_podaje_sekcje_na_granicy(self):
        repo = self.zrob_repo_z_blokiem_o_rozmiarze(25000)

        kod, wyjscie, _ = self.generuj(repo)

        self.assertEqual(kod, 0)
        self.assertIn("UWAGA", wyjscie)
        self.assertIn("granicę 24000 B", wyjscie)
        self.assertIn("sekcja „## Wielki”", wyjscie)

    def test_nie_ostrzega_ponizej_24000_b(self):
        repo = self.zrob_repo()

        kod, wyjscie, _ = self.generuj(repo)

        self.assertEqual(kod, 0)
        self.assertNotIn("UWAGA", wyjscie)

    def test_blad_powyzej_64000_b_przy_generuj_i_check(self):
        repo = self.zrob_repo_z_blokiem_o_rozmiarze(65000)

        kod_generuj, wyjscie_generuj, _ = self.generuj(repo)
        kod_check, wyjscie_check, _ = self.sprawdz(repo)

        self.assertEqual((kod_generuj, kod_check), (1, 1))
        self.assertIn("BŁĄD", wyjscie_generuj)
        self.assertIn("64000 B", wyjscie_check)

    def test_za_duzy_wynik_nie_nadpisuje_istniejacego_agents_md(self):
        repo = self.zrob_repo()
        zapisz(repo / "AGENTS.md", "# Poprzedni plik\n")
        zapisz(self.zrodlo / "fe" / "50-wielki.md", "## Wielki\n\n" + ("x" * 99 + "\n") * 650)

        kod, wyjscie, _ = self.generuj(repo)

        self.assertEqual(kod, 1)
        self.assertEqual(self.wygenerowany(repo), "# Poprzedni plik\n")
        self.assertIn("nie został zapisany", wyjscie)

    def test_check_liczy_rozmiar_prawdziwego_pliku_z_crlf(self):
        # Treść ma ok. 63 000 B z LF, ale ten sam plik z CRLF (checkout na Windows) przekracza 64 000 B.
        zapisz(self.zrodlo / "fe" / "50-wielki.md", "## Wielki\n\n" + ("x" * 8 + "\n") * 7000)
        repo = self.zrob_repo()
        self.generuj(repo)
        self.assertEqual(self.sprawdz(repo)[0], 0)
        zapisz(repo / "AGENTS.md", self.wygenerowany(repo).replace("\n", "\r\n"))

        kod, wyjscie, _ = self.sprawdz(repo)

        self.assertEqual(kod, 1)
        self.assertIn("AGENTS.md na dysku ma", wyjscie)
        self.assertIn("64000 B", wyjscie)

    def test_granica_24000_b_liczona_jest_w_bajtach_a_nie_znakach(self):
        # „ł” ma w UTF-8 dwa bajty: 12 000 znaków to już 24 000 B, więc granica wypada w sekcji „Bajty”.
        zapisz(self.zrodlo / "fe" / "50-bajty.md", "## Bajty\n\n" + "ł" * 12000 + "\n")
        zapisz(self.zrodlo / "fe" / "60-po.md", "## Po granicy\n\nx")
        repo = self.zrob_repo()

        _, wyjscie, _ = self.generuj(repo)

        self.assertIn("sekcja „## Bajty”", wyjscie)

    def test_check_krotko_za_duzy_i_rozny_plik_to_jedna_linia_z_poleceniem_regeneracji(self):
        repo = self.zrob_repo()
        self.generuj(repo)
        zapisz(repo / "AGENTS.md", "x" * 65000)

        kod, wyjscie, bledy = self.sprawdz(repo, "--krotko")

        self.assertEqual(kod, 1)
        self.assertEqual(bledy, "")
        linie = wyjscie.strip().split("\n")
        self.assertEqual(len(linie), 1)
        self.assertIn("AGENTS.md: za duży (65000 B) i różni się od źródła — python ", linie[0])
        self.assertIn("reguly.py --generuj --repo .", linie[0])

    def test_check_krotko_za_duzy_ale_zgodny_plik_to_jedna_linia_bez_polecenia(self):
        zapisz(self.zrodlo / "fe" / "50-wielki.md", "## Wielki\n\n" + ("x" * 8 + "\n") * 7000)
        repo = self.zrob_repo()
        self.generuj(repo)
        zapisz(repo / "AGENTS.md", self.wygenerowany(repo).replace("\n", "\r\n"))

        kod, wyjscie, _ = self.sprawdz(repo, "--krotko")

        self.assertEqual(kod, 1)
        self.assertEqual(len(wyjscie.strip().split("\n")), 1)
        self.assertIn("za duży (", wyjscie)
        self.assertNotIn("różni się", wyjscie)

    def test_check_krotko_za_duzy_wynik_generatora_przy_rozniacym_sie_pliku_to_jedna_linia(self):
        repo = self.zrob_repo_z_blokiem_o_rozmiarze(65000)
        zapisz(repo / "AGENTS.md", "# Stary\n")

        kod, wyjscie, _ = self.sprawdz(repo, "--krotko")

        self.assertEqual(kod, 1)
        self.assertEqual(len(wyjscie.strip().split("\n")), 1)
        self.assertIn("za duży (", wyjscie)
        self.assertIn("i różni się od źródła", wyjscie)

    def test_check_krotko_miedzy_24000_a_64000_b_milczy(self):
        repo = self.zrob_repo_z_blokiem_o_rozmiarze(25000)
        self.generuj(repo)

        kod, wyjscie, _ = self.sprawdz(repo, "--krotko")

        self.assertEqual((kod, wyjscie), (0, ""))

    # ---- zapis atomowy

    def test_generuj_nie_zostawia_plikow_tymczasowych(self):
        repo = self.zrob_repo()

        self.generuj(repo)

        self.assertEqual(sorted(p.name for p in repo.iterdir()), ["AGENTS.md", "AGENTS.projekt.md"])

    def test_przerwany_zapis_zostawia_poprzedni_plik_i_sprzata_tymczasowy(self):
        repo = self.zrob_repo()
        zapisz(repo / "AGENTS.md", "# Poprzedni plik\n")

        with mock.patch.object(reguly.os, "replace", side_effect=OSError("przerwano")):
            with self.assertRaises(OSError):
                reguly.generuj_repo(repo, self.zrodlo, SHA)

        self.assertEqual(self.wygenerowany(repo), "# Poprzedni plik\n")
        self.assertEqual(sorted(p.name for p in repo.iterdir()), ["AGENTS.md", "AGENTS.projekt.md"])

    @unittest.skipIf(os.name == "nt", "uprawnienia POSIX")
    def test_zapis_atomowy_zachowuje_uprawnienia_istniejacego_pliku(self):
        repo = self.zrob_repo()
        zapisz(repo / "AGENTS.md", "stary\n")
        os.chmod(repo / "AGENTS.md", 0o664)

        self.generuj(repo)

        self.assertEqual((repo / "AGENTS.md").stat().st_mode & 0o777, 0o664)

    # ---- nieistniejący --korzen

    def test_wszystkie_z_nieistniejacym_korzeniem_to_czytelny_blad_i_kod_2(self):
        brak = self.katalog / "nie-ma-takiego"
        for polecenie in (["--check"], ["--generuj", "--sha", SHA]):
            with self.subTest(polecenie=polecenie[0]):
                kod, wyjscie, bledy = uruchom(*polecenie, "--wszystkie", "--korzen", str(brak), "--zrodlo", str(self.zrodlo))

                self.assertEqual(kod, 2)
                self.assertIn("--korzen nie istnieje", bledy)
                self.assertIn("nie-ma-takiego", bledy)

    # ---- SHA źródła z gita

    def zrob_repo_git_ze_zrodlem(self):
        """Przekształca katalog źródła w repozytorium git z jednym commitem (tylko w katalogu tymczasowym)."""
        def git(*argumenty):
            subprocess.run(["git", "-C", str(self.katalog), "-c", "user.name=test", "-c", "user.email=t@example.com",
                            "-c", "commit.gpgsign=false", *argumenty], check=True, capture_output=True)
        git("init", "-q")
        git("add", "reguly")
        git("commit", "-q", "-m", "bloki")
        return subprocess.run(["git", "-C", str(self.katalog), "rev-parse", "HEAD"],
                              capture_output=True, text=True, check=True).stdout.strip()

    @unittest.skipUnless(shutil.which("git"), "brak git")
    def test_generuj_bez_sha_bierze_head_zrodla(self):
        sha = self.zrob_repo_git_ze_zrodlem()
        repo = self.zrob_repo()

        uruchom("--generuj", "--repo", str(repo), "--zrodlo", str(self.zrodlo))

        self.assertEqual(reguly.sha_z_naglowka(self.wygenerowany(repo)), sha)

    @unittest.skipUnless(shutil.which("git"), "brak git")
    def test_zmiany_w_zrodle_daja_sha_ze_zmiany_i_ostrzezenie(self):
        sha = self.zrob_repo_git_ze_zrodlem()
        zapisz(self.zrodlo / "fe" / "10-zasady.md", "## Zasady\n\nZmieniona, niezatwierdzona.")
        repo = self.zrob_repo()

        kod, wyjscie, _ = uruchom("--generuj", "--repo", str(repo), "--zrodlo", str(self.zrodlo))

        self.assertEqual(kod, 0)
        self.assertEqual(reguly.sha_z_naglowka(self.wygenerowany(repo)), sha + "+zmiany")
        self.assertIn("wypchnij DTCodePL/Claude_Skills", wyjscie)

    def test_generuj_bez_sha_ze_zrodla_spoza_gita_to_blad(self):
        repo = self.zrob_repo()

        kod, _, bledy = uruchom("--generuj", "--repo", str(repo), "--zrodlo", str(self.zrodlo))

        self.assertEqual(kod, 1)
        self.assertIn("--sha", bledy)


class TestPorownaj(unittest.TestCase):
    """--porownaj: tabela sekcji stary → nowy bez zapisu AGENTS.md."""

    def setUp(self):
        self.katalog = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.katalog, ignore_errors=True)
        self.zrodlo = self.katalog / "reguly"
        zapisz(self.zrodlo / "kontrakt-wykonawcy.md", KONTRAKT)
        zapisz(self.zrodlo / "fe" / "10-zasady.md", "## Zasady\n\nTreść zasad.")
        zapisz(self.zrodlo / "fe" / "14-primeng.md", "## PrimeNG\n\nKomponenty PrimeNG.")
        self.repo = self.katalog / "RepoFE"
        zapisz(self.repo / "AGENTS.projekt.md", "---\ntytul: Test\nstos: fe\n---\n")
        self.stary = self.katalog / "stary-AGENTS.md"

    def porownaj(self, *dodatkowe):
        return uruchom("--porownaj", str(self.stary), "--repo", str(self.repo), "--zrodlo", str(self.zrodlo), *dodatkowe)

    def test_identyczne_sekcje_daja_zero_i_tabele(self):
        zapisz(self.stary, "# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n"
                           "## PrimeNG\n\nKomponenty PrimeNG.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 0)
        self.assertIn("| ## Zasady | identyczna |", wyjscie)
        self.assertIn("4 identyczne, 0 zmienione, 0 tylko w starym, 0 tylko w nowym", wyjscie)

    def test_zmieniona_sekcja_daje_jeden_i_pokazuje_rozmiary(self):
        zapisz(self.stary, "# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nStara treść.\n\n"
                           "## PrimeNG\n\nKomponenty PrimeNG.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 1)
        stara, nowa = len("## Zasady\n\nStara treść.".encode()), len("## Zasady\n\nTreść zasad.".encode())
        self.assertIn(f"| ## Zasady | zmieniona | {stara} → {nowa} |", wyjscie)

    def test_sekcje_tylko_w_jednym_pliku_maja_swoje_statusy(self):
        zapisz(self.stary, "# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n## Stara reguła\n\nx\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 1)
        self.assertIn(f"| ## Stara reguła | tylko w starym | {len('## Stara reguła\n\nx'.encode())} → - |", wyjscie)
        self.assertIn("| ## PrimeNG | tylko w nowym | - → ", wyjscie)

    def test_naglowek_dopasowany_bez_wielkosci_liter_i_spacji_na_koncu(self):
        zapisz(self.stary, "# Test\n\n## KONTRAKT   \n\nWykonawca nie commituje.\n\n## zasady\n\nTreść zasad.\n\n"
                           "## primeng\n\nKomponenty PrimeNG.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 1)  # treść „KONTRAKT” ma inny nagłówek w treści sekcji, więc to różnica, ale sekcja się dopasowała
        self.assertIn("| ## KONTRAKT | zmieniona |", wyjscie)
        self.assertNotIn("tylko w", wyjscie.split("Sekcje:")[0])

    def test_ignoruje_crlf_i_spacje_na_koncach_linii(self):
        zapisz(self.stary, "# Test\r\n\r\n## Kontrakt  \r\n\r\nWykonawca nie commituje.   \r\n\r\n## Zasady\r\n\r\nTreść zasad.\r\n\r\n"
                           "## PrimeNG\r\n\r\nKomponenty PrimeNG.\r\n")

        kod, _, _ = self.porownaj()

        self.assertEqual(kod, 0)

    def test_naglowek_w_bloku_kodu_nie_dzieli_starego_pliku(self):
        zapisz(self.stary, "# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n"
                           "```\n## Nie sekcja\n```\n\n## PrimeNG\n\nKomponenty PrimeNG.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertNotIn("Nie sekcja |", wyjscie)
        self.assertEqual(kod, 1)  # blok kodu dopisany do „Zasady” to różnica w tej sekcji
        self.assertIn("| ## Zasady | zmieniona |", wyjscie)

    def test_powtorzony_naglowek_nie_znika_z_porownania(self):
        zapisz(self.stary, "# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n"
                           "## PrimeNG\n\nKomponenty PrimeNG.\n\n## Zasady\n\nDruga.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 1)
        self.assertEqual(wyjscie.count("## Zasady"), 2)
        self.assertIn("tylko w starym", wyjscie)

    def test_szczegoly_dokladaja_diff_zmienionej_sekcji_do_30_linii(self):
        dluga = "\n".join(f"linia {i}" for i in range(100))
        zapisz(self.stary, f"# Test\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\n{dluga}\n\n## PrimeNG\n\nKomponenty PrimeNG.\n")

        _, bez, _ = self.porownaj()
        _, ze, _ = self.porownaj("--szczegoly")

        self.assertNotIn("Różnice w sekcji", bez)
        diff = ze.split("Różnice w sekcji ## Zasady:\n", 1)[1].strip().split("\n")
        self.assertEqual(len(diff), 30)
        self.assertIn("-linia 0", diff)

    def projekt_z_wstepem(self, wstep="Tekst wstępu."):
        zapisz(self.repo / "AGENTS.projekt.md", f"---\ntytul: Test\nstos: fe\n---\n# Wstęp\n{wstep}\n")

    STARY_PO_WSTEPIE = "\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n## PrimeNG\n\nKomponenty PrimeNG.\n"

    def test_preambula_jest_pierwszym_wierszem_tabeli_i_moze_byc_identyczna(self):
        self.projekt_z_wstepem()
        zapisz(self.stary, "# Test\n\nTekst wstępu." + self.STARY_PO_WSTEPIE)

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 0)
        pierwszy_wiersz = wyjscie.split("\n")[2]
        self.assertEqual(pierwszy_wiersz, f"| (preambuła) | identyczna | {len('Tekst wstępu.'.encode())} → {len('Tekst wstępu.'.encode())} |")

    def test_zmieniona_preambula_daje_jeden_i_diff_ze_szczegolami(self):
        self.projekt_z_wstepem()
        zapisz(self.stary, "# Test\n\nStary wstęp." + self.STARY_PO_WSTEPIE)

        kod, wyjscie, _ = self.porownaj("--szczegoly")

        self.assertEqual(kod, 1)
        self.assertIn("| (preambuła) | zmieniona |", wyjscie)
        diff = wyjscie.split("Różnice w sekcji (preambuła):\n", 1)[1]
        self.assertIn("-Stary wstęp.", diff)
        self.assertIn("+Tekst wstępu.", diff)

    def test_preambula_tylko_w_starym_albo_tylko_w_nowym(self):
        zapisz(self.stary, "# Test\n\nStary wstęp." + self.STARY_PO_WSTEPIE)
        kod_stary, wyjscie_stary, _ = self.porownaj()
        self.projekt_z_wstepem()
        zapisz(self.stary, "# Test" + self.STARY_PO_WSTEPIE)
        kod_nowy, wyjscie_nowy, _ = self.porownaj()

        self.assertEqual((kod_stary, kod_nowy), (1, 1))
        self.assertIn("| (preambuła) | tylko w starym |", wyjscie_stary)
        self.assertIn("| (preambuła) | tylko w nowym |", wyjscie_nowy)

    def test_komentarz_naglowka_generatora_nie_jest_czescia_preambuly(self):
        self.projekt_z_wstepem()
        naglowek = "<!-- PLIK GENEROWANY — nie edytuj ręcznie. Źródło: DTCodePL/Claude_Skills@abc (reguly/) -->"
        zapisz(self.stary, naglowek + "\n\n# Test\n\nTekst wstępu." + self.STARY_PO_WSTEPIE)

        kod, _, _ = self.porownaj()

        self.assertEqual(kod, 0)

    def test_inny_tytul_to_wiersz_tytul_ze_statusem_zmieniona(self):
        zapisz(self.stary, "# Stary tytuł\n\n## Kontrakt\n\nWykonawca nie commituje.\n\n## Zasady\n\nTreść zasad.\n\n"
                           "## PrimeNG\n\nKomponenty PrimeNG.\n")

        kod, wyjscie, _ = self.porownaj()

        self.assertEqual(kod, 1)
        self.assertIn(f"| (tytuł) | zmieniona | {len('# Stary tytuł'.encode())} → {len('# Test'.encode())} |", wyjscie)

    def test_identyczny_tytul_nie_ma_wiersza(self):
        zapisz(self.stary, "# Test" + self.STARY_PO_WSTEPIE)

        _, wyjscie, _ = self.porownaj()

        self.assertNotIn("(tytuł)", wyjscie)

    def test_nie_zapisuje_agents_md(self):
        zapisz(self.stary, "## Zasady\n\nx\n")

        self.porownaj("--szczegoly")

        self.assertFalse((self.repo / "AGENTS.md").exists())

    def test_brak_starego_pliku_to_kod_2(self):
        kod, _, bledy = self.porownaj()

        self.assertEqual(kod, 2)
        self.assertIn("Brak starego pliku", bledy)

    def test_zly_plik_projektu_to_kod_2(self):
        zapisz(self.stary, "## Zasady\n\nx\n")
        zapisz(self.repo / "AGENTS.projekt.md", "---\ntytul: X\nstos: fe\n---\n# Cudzy kontener\nx\n")

        kod, _, bledy = self.porownaj()

        self.assertEqual(kod, 2)
        self.assertIn("niedozwolony nagłówek", bledy)

    def test_szczegoly_bez_porownaj_to_blad_uzycia(self):
        with self.assertRaises(SystemExit):
            with contextlib.redirect_stderr(io.StringIO()):
                reguly.main(["--check", "--repo", str(self.repo), "--szczegoly"])


if __name__ == "__main__":
    unittest.main()
