"""Testy harness.py. Uruchamianie: python -m unittest test_harness.py

Każdy test działa na katalogach tymczasowych: "harness" (źródło) i "dom" (zamiast ~).
"""

import contextlib
import io
import json
import os
import subprocess
import sys
import tempfile
import time
import unittest
from pathlib import Path
from unittest import mock

# Test ma działać z dowolnego katalogu, także z korzenia repo, gdzie "harness" to katalog, a nie moduł.
sys.path.insert(0, str(Path(__file__).resolve().parent))
import harness  # noqa: E402

HOOKI = {"SessionStart": [{"hooks": [{"type": "command", "command": "node a.mjs"}]}]}
INNE_HOOKI = {"PreToolUse": [{"hooks": [{"type": "command", "command": "node b.mjs"}]}]}


class HarnessTestCase(unittest.TestCase):
    def setUp(self):
        katalog = tempfile.TemporaryDirectory()
        self.addCleanup(katalog.cleanup)
        self.zrodlo = Path(katalog.name) / "harness"
        self.dom = Path(katalog.name) / "dom"
        self.zrodlo.mkdir()
        (self.dom / ".claude").mkdir(parents=True)
        (self.dom / ".gemini").mkdir()

    def zapisz(self, plik, tresc="x", bajty=False):
        plik.parent.mkdir(parents=True, exist_ok=True)
        if bajty:
            plik.write_bytes(tresc)
        else:
            plik.write_text(tresc, encoding="utf-8", newline="")
        return plik

    def zapisz_hooki(self, w_harness, w_domu, inne_ustawienia=None):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(w_harness))
        ustawienia = dict(inne_ustawienia or {})
        ustawienia["hooks"] = w_domu
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps(ustawienia))

    def uruchom(self, *argumenty):
        wyjscie = io.StringIO()
        bledy = io.StringIO()
        with contextlib.redirect_stdout(wyjscie), contextlib.redirect_stderr(bledy):
            kod = harness.main([*argumenty, "--zrodlo", str(self.zrodlo), "--dom", str(self.dom)])
        return kod, wyjscie.getvalue() + bledy.getvalue()

    def zapisz_pamiec(self, projekt, plik, tresc):
        return self.zapisz(self.dom / ".claude" / "projects" / projekt / "memory" / plik, tresc)

    def utworz_dowiazanie_katalogu(self, dowiazanie, cel):
        """Junction na Windows, dowiązanie symboliczne gdzie indziej. Bez uprawnień test jest pomijany."""
        cel.mkdir(parents=True, exist_ok=True)
        dowiazanie.parent.mkdir(parents=True, exist_ok=True)
        if os.name == "nt":
            wynik = subprocess.run(["cmd", "/c", "mklink", "/J", str(dowiazanie), str(cel)], capture_output=True)
            if wynik.returncode != 0:
                self.skipTest("nie da się utworzyć junction")
            return
        try:
            os.symlink(cel, dowiazanie, target_is_directory=True)
        except OSError:
            self.skipTest("nie da się utworzyć dowiązania symbolicznego")

    def migawka_katalogu(self, katalog):
        return {
            plik.relative_to(katalog).as_posix(): plik.read_bytes()
            for plik in katalog.rglob("*")
            if plik.is_file()
        }


class SprawdzTest(HarnessTestCase):
    def setUp(self):
        super().setUp()
        self.zapisz(self.zrodlo / "CLAUDE.md", "reguly\n")
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "reguly\n")
        self.zapisz_hooki(HOOKI, HOOKI)

    def test_zgodne_pliki_daja_kod_0(self):
        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 0)
        self.assertIn("zgodne", wyjscie)

    def test_wykrywa_inna_tresc_pliku(self):
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "inne reguly\n")

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("różni się: .claude/CLAUDE.md", wyjscie)

    def test_wykrywa_brak_pliku_w_domu(self):
        self.zapisz(self.zrodlo / "agents" / "nowy.md")

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("brak w ~/.claude: .claude/agents/nowy.md", wyjscie)

    def test_wykrywa_brak_pliku_w_harness(self):
        self.zapisz(self.dom / ".claude" / "agents" / "dopisany-recznie.md")

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("brak w harness: .claude/agents/dopisany-recznie.md", wyjscie)

    def test_koniec_linii_crlf_nie_jest_roznica(self):
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "reguly\r\n")

        kod, _ = self.uruchom("--sprawdz")

        self.assertEqual(kod, 0)

    def test_pliki_binarne_porownuje_bajt_w_bajt(self):
        self.zapisz(self.zrodlo / "skills" / "dtcode-design" / "logo.png", b"a\r\nb", bajty=True)
        self.zapisz(self.dom / ".claude" / "skills" / "dtcode-design" / "logo.png", b"a\nb", bajty=True)

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("różni się: .claude/skills/dtcode-design/logo.png", wyjscie)

    def test_w_bin_liczy_sie_tylko_to_co_jest_w_harness(self):
        self.zapisz(self.zrodlo / "bin" / "skrypt.py", "print(1)\n")
        self.zapisz(self.dom / ".claude" / "bin" / "skrypt.py", "print(1)\n")
        self.zapisz(self.dom / ".claude" / "bin" / "skrypt.py.bak-2026-12-01")
        self.zapisz(self.dom / ".claude" / "bin" / "opus-runs.json")

        kod, _ = self.uruchom("--sprawdz")

        self.assertEqual(kod, 0)

    def test_settings_porownuje_tylko_klucz_hooks(self):
        self.zapisz_hooki(HOOKI, HOOKI, inne_ustawienia={"permissions": {"allow": ["Bash"]}, "model": "x"})

        kod, _ = self.uruchom("--sprawdz")

        self.assertEqual(kod, 0)

    def test_wykrywa_inne_hooki_w_settings(self):
        self.zapisz_hooki(HOOKI, INNE_HOOKI)

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("różni się: .claude/settings.json (klucz hooks)", wyjscie)

    def test_brak_zrodla_daje_kod_2(self):
        with contextlib.redirect_stderr(io.StringIO()) as bledy:
            kod = harness.main(["--sprawdz", "--zrodlo", str(self.zrodlo / "nie-ma"), "--dom", str(self.dom)])

        self.assertEqual(kod, 2)
        self.assertIn("brak źródła", bledy.getvalue())

    def test_krotko_milczy_gdy_wszystko_zgodne(self):
        kod, wyjscie = self.uruchom("--sprawdz", "--krotko")

        self.assertEqual((kod, wyjscie), (0, ""))

    def test_krotko_podaje_jedna_linie_przy_roznicy(self):
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "inne\n")

        kod, wyjscie = self.uruchom("--sprawdz", "--krotko")

        self.assertEqual(kod, 1)
        self.assertEqual(len(wyjscie.strip().splitlines()), 1)
        self.assertIn(".claude/CLAUDE.md", wyjscie)

    def test_krotko_ostrzega_gdy_kopia_pamieci_ma_ponad_7_dni(self):
        zrodlowy = self.zapisz_pamiec("d--projects-DTCode-App", "a.md", "nota")
        kopia = self.zapisz(self.zrodlo / "pamiec" / "d--projects-DTCode-App" / "a.md", "nota")
        teraz = time.time()
        os.utime(kopia, (teraz - 10 * 86400, teraz - 10 * 86400))
        os.utime(zrodlowy, (teraz, teraz))

        kod, wyjscie = self.uruchom("--sprawdz", "--krotko")

        self.assertEqual(kod, 0)
        self.assertIn("kopia pamięci jest o 10 dni starsza", wyjscie)

    def test_krotko_milczy_gdy_kopia_pamieci_jest_swieza(self):
        zrodlowy = self.zapisz_pamiec("d--projects-DTCode-App", "a.md", "nota")
        kopia = self.zapisz(self.zrodlo / "pamiec" / "d--projects-DTCode-App" / "a.md", "nota")
        teraz = time.time()
        os.utime(kopia, (teraz - 2 * 86400, teraz - 2 * 86400))
        os.utime(zrodlowy, (teraz, teraz))

        kod, wyjscie = self.uruchom("--sprawdz", "--krotko")

        self.assertEqual((kod, wyjscie), (0, ""))

    def test_pamiec_nie_jest_roznica_w_pelnym_sprawdzeniu(self):
        self.zapisz_pamiec("d--projects-DTCode-App", "a.md", "nota")

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 0)
        self.assertIn("kopia pamięci", wyjscie)

    def test_plik_thumbnail_porownuje_jako_binarny(self):
        self.zapisz(self.zrodlo / "skills" / "dtcode-design" / ".thumbnail", b"a\r\nb", bajty=True)
        self.zapisz(self.dom / ".claude" / "skills" / "dtcode-design" / ".thumbnail", b"a\nb", bajty=True)

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 1)
        self.assertIn("różni się: .claude/skills/dtcode-design/.thumbnail", wyjscie)

    def test_uszkodzony_settings_daje_kod_2_i_komunikat(self):
        self.zapisz(self.dom / ".claude" / "settings.json", "{ to nie jest json")

        kod, wyjscie = self.uruchom("--sprawdz")

        self.assertEqual(kod, 2)
        self.assertIn("settings.json jest nieczytelny", wyjscie)

    def test_plik_ktory_zniknal_przed_odczytem_czasu_jest_pomijany(self):
        self.zapisz(self.zrodlo / "a.md", "treść")

        czas = harness.najnowszy_czas(self.zrodlo, {"a.md", "zniknal.md"})

        self.assertEqual(czas, (self.zrodlo / "a.md").stat().st_mtime)
        self.assertIsNone(harness.najnowszy_czas(self.zrodlo, {"zniknal.md"}))


class InstalujTest(HarnessTestCase):
    def test_kopiuje_nowy_plik_do_domu(self):
        self.zapisz(self.zrodlo / "agents" / "nowy.md", "agent\n")
        self.zapisz(self.zrodlo / "gemini" / "konto-a" / "hooks.json", "{}\n")

        kod, _ = self.uruchom("--instaluj")

        self.assertEqual(kod, 0)
        self.assertEqual((self.dom / ".claude" / "agents" / "nowy.md").read_text(encoding="utf-8"), "agent\n")
        self.assertTrue((self.dom / ".gemini" / "config" / "hooks.json").is_file())

    def test_przed_nadpisaniem_robi_kopie_zapasowa(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "nowe\n")
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "stare\n")

        self.uruchom("--instaluj")

        kopie = list((self.dom / ".claude" / "kopie").glob("*-harness/.claude/CLAUDE.md"))
        self.assertEqual(len(kopie), 1)
        self.assertEqual(kopie[0].read_text(encoding="utf-8"), "stare\n")
        self.assertEqual((self.dom / ".claude" / "CLAUDE.md").read_text(encoding="utf-8"), "nowe\n")

    def test_nie_dotyka_plikow_ktore_sa_juz_zgodne(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "to samo\n")
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "to samo\r\n")

        self.uruchom("--instaluj")

        self.assertFalse((self.dom / ".claude" / "kopie").exists())

    def test_w_settings_podmienia_tylko_klucz_hooks(self):
        inne = {"permissions": {"allow": ["Bash(git status)"]}, "hooks": "stare", "model": "opus", "theme": "dark"}
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps(inne))

        self.uruchom("--instaluj")

        po = json.loads((self.dom / ".claude" / "settings.json").read_text(encoding="utf-8"))
        self.assertEqual(po["hooks"], HOOKI)
        self.assertEqual(po["permissions"], inne["permissions"])
        self.assertEqual((po["model"], po["theme"]), ("opus", "dark"))
        self.assertEqual(list(po), ["permissions", "hooks", "model", "theme"])

    def test_settings_trafia_do_kopii_zapasowej(self):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps({"hooks": INNE_HOOKI}))

        self.uruchom("--instaluj")

        kopie = list((self.dom / ".claude" / "kopie").glob("*-harness/.claude/settings.json"))
        self.assertEqual(json.loads(kopie[0].read_text(encoding="utf-8")), {"hooks": INNE_HOOKI})

    def test_na_sucho_niczego_nie_zapisuje(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "nowe\n")
        self.zapisz(self.zrodlo / "agents" / "nowy.md")
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "stare\n")
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps({"hooks": INNE_HOOKI}))
        przed = self.migawka_katalogu(self.dom)

        kod, wyjscie = self.uruchom("--instaluj", "--na-sucho")

        self.assertEqual(kod, 0)
        self.assertEqual(self.migawka_katalogu(self.dom), przed)
        self.assertIn("[na sucho] kopiuję: .claude/agents/nowy.md", wyjscie)

    def test_przypomina_o_koncie_b_i_go_nie_instaluje(self):
        self.zapisz(self.zrodlo / "gemini" / "konto-b" / "instaluj.sh", "#!/bin/bash\n")

        _, wyjscie = self.uruchom("--instaluj")

        self.assertIn("Konto B", wyjscie)
        self.assertEqual(self.migawka_katalogu(self.dom / ".gemini"), {})

    def test_bez_settings_json_tworzy_plik_tylko_z_hookami(self):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))

        kod, _ = self.uruchom("--instaluj")

        self.assertEqual(kod, 0)
        po = json.loads((self.dom / ".claude" / "settings.json").read_text(encoding="utf-8"))
        self.assertEqual(po, {"hooks": HOOKI})

    def test_uszkodzony_settings_zatrzymuje_instalacje_przed_kopiowaniem(self):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))
        self.zapisz(self.zrodlo / "CLAUDE.md", "nowe\n")
        for zawartosc in ["", "{ uciete", "[]", "42"]:
            for flagi in [[], ["--na-sucho"]]:
                with self.subTest(zawartosc=zawartosc, flagi=flagi):
                    self.zapisz(self.dom / ".claude" / "settings.json", zawartosc)

                    kod, wyjscie = self.uruchom("--instaluj", *flagi)

                    self.assertEqual(kod, 2)
                    self.assertIn("settings.json", wyjscie)
                    self.assertFalse((self.dom / ".claude" / "CLAUDE.md").exists())
                    self.assertEqual((self.dom / ".claude" / "settings.json").read_text(encoding="utf-8"), zawartosc)

    def test_nie_dotyka_cudzego_pliku_tymczasowego_obok_settings(self):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(HOOKI))
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps({"hooks": INNE_HOOKI}))
        cudzy = self.zapisz(self.dom / ".claude" / "settings.json.tmp", "cudzy plik")

        self.uruchom("--instaluj")

        self.assertEqual(cudzy.read_text(encoding="utf-8"), "cudzy plik")
        self.assertEqual(json.loads((self.dom / ".claude" / "settings.json").read_text(encoding="utf-8"))["hooks"], HOOKI)
        self.assertEqual(sorted(p.name for p in (self.dom / ".claude").glob("*.tmp")), ["settings.json.tmp"])

    def test_zapis_atomowy_sprzata_wlasny_plik_tymczasowy_po_bledzie(self):
        cel = self.zapisz(self.dom / ".claude" / "settings.json", "stare")

        with mock.patch.object(harness.os, "replace", side_effect=OSError("zablokowany")):
            with self.assertRaises(OSError):
                harness.zapisz_atomowo(cel, "nowe")

        self.assertEqual(cel.read_text(encoding="utf-8"), "stare")
        self.assertEqual([p.name for p in (self.dom / ".claude").iterdir()], ["settings.json"])

    def test_odrzuca_cel_ktory_jest_katalogiem_i_nic_nie_kopiuje(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "reguly\n")
        self.zapisz(self.zrodlo / "agents" / "a.md", "agent\n")
        (self.dom / ".claude" / "CLAUDE.md").mkdir()

        kod, wyjscie = self.uruchom("--instaluj")

        self.assertEqual(kod, 2)
        self.assertIn("katalogiem", wyjscie)
        self.assertFalse((self.dom / ".claude" / "agents" / "a.md").exists())

    def test_odrzuca_cel_za_dowiazaniem_wychodzacym_poza_katalog_docelowy(self):
        self.zapisz(self.zrodlo / "agents" / "a.md", "agent\n")
        poza = self.dom.parent / "poza"
        self.utworz_dowiazanie_katalogu(self.dom / ".claude" / "agents", poza)

        kod, wyjscie = self.uruchom("--instaluj")

        self.assertEqual(kod, 2)
        self.assertIn("poza", wyjscie)
        self.assertEqual(list(poza.iterdir()), [])


class ZbierzTest(HarnessTestCase):
    PROJEKT = "d--projects-DTCode-App"

    def test_kopiuje_pamiec_projektow_dtcode(self):
        self.zapisz_pamiec(self.PROJEKT, "MEMORY.md", "indeks\n")
        self.zapisz_pamiec(self.PROJEKT, "podkatalog/nota.md", "nota\n")
        self.zapisz_pamiec("D--Inny-Projekt", "obca.md", "nie moje\n")

        kod, _ = self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec"
        self.assertEqual(kod, 0)
        self.assertEqual((kopia / self.PROJEKT / "MEMORY.md").read_text(encoding="utf-8"), "indeks\n")
        self.assertTrue((kopia / self.PROJEKT / "podkatalog" / "nota.md").is_file())
        self.assertFalse((kopia / "D--Inny-Projekt").exists())

    def test_nazwe_projektu_dopasowuje_bez_rozrozniania_wielkosci_liter(self):
        self.zapisz_pamiec("D--projects-DTCODE-Duze", "nota.md", "nota\n")

        self.uruchom("--zbierz")

        self.assertTrue((self.zrodlo / "pamiec" / "D--projects-DTCODE-Duze" / "nota.md").is_file())

    def test_pomija_pusty_katalog_memory(self):
        (self.dom / ".claude" / "projects" / self.PROJEKT / "memory").mkdir(parents=True)

        self.uruchom("--zbierz")

        self.assertFalse((self.zrodlo / "pamiec" / self.PROJEKT).exists())

    def test_pomija_plik_z_adresem_email_i_usuwa_jego_wczesniejsza_kopie(self):
        adres = "jan.kowalski" + "@" + "firma-klienta.pl"
        self.zapisz_pamiec(self.PROJEKT, "klient.md", f"kontakt: {adres}\n")
        self.zapisz_pamiec(self.PROJEKT, "czysta.md", "bez danych\n")
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / "klient.md", "stara wersja\n")

        kod, wyjscie = self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertEqual(kod, 0)
        self.assertFalse((kopia / "klient.md").exists())
        self.assertTrue((kopia / "czysta.md").is_file())
        self.assertIn(f"wykluczony: pamiec/{self.PROJEKT}/klient.md (email, linia 1)", wyjscie)
        self.assertNotIn(adres, wyjscie)

    def test_zapisuje_liste_wykluczonych_bez_tresci(self):
        adres = "jan.kowalski" + "@" + "firma-klienta.pl"
        self.zapisz_pamiec(self.PROJEKT, "klient.md", f"kontakt: {adres}\n")

        self.uruchom("--zbierz")

        lista = (self.zrodlo / "pamiec" / "WYKLUCZONE.md").read_text(encoding="utf-8")
        self.assertIn(f"pamiec/{self.PROJEKT}/klient.md", lista)
        self.assertIn("email", lista)
        self.assertNotIn(adres, lista)

    def test_przepuszcza_plik_objety_wyjatkiem_ze_skan_dozwolone(self):
        sciezka = f"pamiec/{self.PROJEKT}/demo.md"
        self.zapisz(self.zrodlo / "skan-dozwolone.txt", f"{sciezka} | przypisanie_sekretu | DemoHaslo123\n")
        self.zapisz_pamiec(self.PROJEKT, "demo.md", "password: " + "DemoHaslo123\n")

        _, wyjscie = self.uruchom("--zbierz")

        self.assertTrue((self.zrodlo / sciezka).is_file())
        self.assertNotIn("wykluczony", wyjscie)

    def test_usuwa_z_kopii_plik_skasowany_w_zrodle(self):
        self.zapisz_pamiec(self.PROJEKT, "zostaje.md", "a\n")
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / "skasowany.md", "b\n")
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / "podkatalog" / "stary.md", "c\n")

        self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertTrue((kopia / "zostaje.md").is_file())
        self.assertFalse((kopia / "skasowany.md").exists())
        self.assertFalse((kopia / "podkatalog").exists())

    def test_wszystko_kopiuje_zmieniony_plik_regul_z_domu_i_ostrzega(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "stare\n")
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "poprawione w domu\n")

        _, wyjscie = self.uruchom("--zbierz", "--wszystko")

        self.assertEqual((self.zrodlo / "CLAUDE.md").read_text(encoding="utf-8"), "poprawione w domu\n")
        self.assertIn("UWAGA", wyjscie)

    def test_wszystko_nie_kopiuje_regul_z_sekretem(self):
        self.zapisz(self.zrodlo / "CLAUDE.md", "stare\n")
        self.zapisz(self.dom / ".claude" / "CLAUDE.md", "klucz: " + "sk-" + "a" * 48 + "\n")

        _, wyjscie = self.uruchom("--zbierz", "--wszystko")

        self.assertEqual((self.zrodlo / "CLAUDE.md").read_text(encoding="utf-8"), "stare\n")
        self.assertIn("wykluczony: CLAUDE.md (klucz_api, linia 1)", wyjscie)

    def test_pomija_notatke_z_haslem_zapisanym_w_grawisach(self):
        haslo = "WartoscTestowa" + "123!"
        self.zapisz_pamiec(self.PROJEKT, "logowanie.md", f"- password: `{haslo}`\n")
        self.zapisz_pamiec(self.PROJEKT, "czysta.md", "bez danych\n")

        _, wyjscie = self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertFalse((kopia / "logowanie.md").exists())
        self.assertTrue((kopia / "czysta.md").is_file())
        self.assertIn(f"wykluczony: pamiec/{self.PROJEKT}/logowanie.md (przypisanie_sekretu, linia 1)", wyjscie)
        self.assertNotIn(haslo, wyjscie)

    def test_pomija_notatke_z_pogrubionym_haslem_w_grawisach(self):
        self.zapisz_pamiec(self.PROJEKT, "logowanie.md", "**hasło:** **`Tajne12345`**\n")

        self.uruchom("--zbierz")

        self.assertFalse((self.zrodlo / "pamiec" / self.PROJEKT / "logowanie.md").exists())

    def test_przepuszcza_haslo_konta_demo_w_wierszu_z_jego_adresem(self):
        self.zapisz_pamiec(self.PROJEKT, "demo.md", "owner.demo@zebrani.pl, password: `Zebrani-Admin3!`\n")

        _, wyjscie = self.uruchom("--zbierz")

        self.assertTrue((self.zrodlo / "pamiec" / self.PROJEKT / "demo.md").is_file())
        self.assertNotIn("wykluczony", wyjscie)

    def test_wyjatek_z_fragmentem_nie_przepuszcza_innych_wierszy_pliku(self):
        sciezka = f"pamiec/{self.PROJEKT}/demo.md"
        self.zapisz(self.zrodlo / "skan-dozwolone.txt", f"{sciezka} | przypisanie_sekretu | XXXX.DUMMY\n")
        self.zapisz_pamiec(self.PROJEKT, "demo.md", 'token: "XXXX.DUMMY.TOKEN"\npassword: `Tajne12345`\n')

        _, wyjscie = self.uruchom("--zbierz")

        self.assertFalse((self.zrodlo / sciezka).exists())
        self.assertIn("(przypisanie_sekretu, linia 2)", wyjscie)
        self.assertNotIn("linia 1)", wyjscie)

    def test_adres_noreply_i_przykladowy_nie_przechodza_w_pamieci(self):
        self.zapisz_pamiec(self.PROJEKT, "noreply.md", "kontakt: " + "noreply" + "@" + "firma-klienta.pl\n")
        self.zapisz_pamiec(self.PROJEKT, "przyklad.md", "kontakt: ktos" + "@" + "example.com\n")

        self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertFalse((kopia / "noreply.md").exists())
        self.assertFalse((kopia / "przyklad.md").exists())

    def test_wyklucza_plik_w_kodowaniu_utf16_zamiast_kopiowac_go_jako_sprawdzony(self):
        plik = self.dom / ".claude" / "projects" / self.PROJEKT / "memory" / "utf16.md"
        plik.parent.mkdir(parents=True)
        plik.write_bytes("password: Tajne12345\n".encode("utf-16"))

        _, wyjscie = self.uruchom("--zbierz")

        self.assertFalse((self.zrodlo / "pamiec" / self.PROJEKT / "utf16.md").exists())
        self.assertIn(f"wykluczony: pamiec/{self.PROJEKT}/utf16.md (kodowanie, linia 1)", wyjscie)

    def test_wyklucza_plik_z_adresem_email_w_nazwie_i_maskuje_go_na_liscie(self):
        nazwa = "kontakt-jan.kowalski" + "@" + "firma-klienta.pl.md"
        self.zapisz_pamiec(self.PROJEKT, nazwa, "nic ciekawego\n")
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / nazwa, "stara kopia\n")

        _, wyjscie = self.uruchom("--zbierz")

        lista = (self.zrodlo / "pamiec" / "WYKLUCZONE.md").read_text(encoding="utf-8")
        self.assertFalse((self.zrodlo / "pamiec" / self.PROJEKT / nazwa).exists())
        self.assertIn(f"`pamiec/{self.PROJEKT}/***` (email)", lista)
        self.assertNotIn("kowalski", lista)
        self.assertNotIn("kowalski", wyjscie)

    def test_usuwa_kopie_projektu_ktoremu_zniknely_wszystkie_notatki(self):
        (self.dom / ".claude" / "projects" / self.PROJEKT / "memory").mkdir(parents=True)
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / "stara.md", "kopia\n")

        self.uruchom("--zbierz")

        self.assertFalse((self.zrodlo / "pamiec" / self.PROJEKT).exists())

    def test_nie_rusza_kopii_gdy_katalogu_memory_nie_da_sie_odczytac(self):
        self.zapisz(self.zrodlo / "pamiec" / self.PROJEKT / "stara.md", "kopia\n")
        self.zapisz(self.zrodlo / "pamiec" / "d--projects-DTCode-Inny" / "druga.md", "kopia\n")
        # memory jako plik zamiast katalogu oraz projekt bez katalogu w ~/.claude/projects
        self.zapisz(self.dom / ".claude" / "projects" / self.PROJEKT / "memory", "to nie katalog")

        self.uruchom("--zbierz")

        self.assertTrue((self.zrodlo / "pamiec" / self.PROJEKT / "stara.md").is_file())
        self.assertTrue((self.zrodlo / "pamiec" / "d--projects-DTCode-Inny" / "druga.md").is_file())

    def test_odrzuca_cel_kopii_pamieci_za_dowiazaniem_poza_harness(self):
        self.zapisz_pamiec(self.PROJEKT, "a.md", "nota\n")
        poza = self.zrodlo.parent / "poza"
        self.utworz_dowiazanie_katalogu(self.zrodlo / "pamiec" / self.PROJEKT, poza)

        kod, wyjscie = self.uruchom("--zbierz")

        self.assertEqual(kod, 2)
        self.assertIn("poza", wyjscie)
        self.assertEqual(list(poza.iterdir()), [])

    def test_odrzuca_cel_kopii_pamieci_bedacy_katalogiem(self):
        self.zapisz_pamiec(self.PROJEKT, "a.md", "nota\n")
        (self.zrodlo / "pamiec" / self.PROJEKT / "a.md").mkdir(parents=True)

        kod, wyjscie = self.uruchom("--zbierz")

        self.assertEqual(kod, 2)
        self.assertIn("katalogiem", wyjscie)

    def test_pomija_dowiazany_katalog_w_memory_i_nie_czyta_jego_celu(self):
        poza = self.dom.parent / "poza-memory"
        self.zapisz(poza / "sekretna.md", "treść spoza memory\n")
        memory = self.dom / ".claude" / "projects" / self.PROJEKT / "memory"
        self.zapisz(memory / "zwykla.md", "nota\n")
        self.utworz_dowiazanie_katalogu(memory / "dowiazany", poza)

        kod, wyjscie = self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertEqual(kod, 0)
        self.assertTrue((kopia / "zwykla.md").is_file())
        self.assertFalse((kopia / "dowiazany").exists())
        self.assertIn(f"pomijam dowiązanie: pamiec/{self.PROJEKT}/dowiazany", wyjscie)

    def test_pomija_dowiazany_plik_w_memory_i_nie_czyta_jego_celu(self):
        cel = self.zapisz(self.dom.parent / "poza-memory" / "sekretna.md", "treść spoza memory\n")
        memory = self.dom / ".claude" / "projects" / self.PROJEKT / "memory"
        self.zapisz(memory / "zwykla.md", "nota\n")
        try:
            os.symlink(cel, memory / "dowiazanie.md")
        except OSError:
            self.skipTest("nie da się utworzyć dowiązania symbolicznego do pliku")

        _, wyjscie = self.uruchom("--zbierz")

        kopia = self.zrodlo / "pamiec" / self.PROJEKT
        self.assertTrue((kopia / "zwykla.md").is_file())
        self.assertFalse((kopia / "dowiazanie.md").exists())
        self.assertIn(f"pomijam dowiązanie: pamiec/{self.PROJEKT}/dowiazanie.md", wyjscie)

    def test_wszystko_wskazuje_nowy_plik_w_bin_ale_go_nie_kopiuje(self):
        self.zapisz(self.zrodlo / "bin" / "znany.py", "print(1)\n")
        self.zapisz(self.dom / ".claude" / "bin" / "znany.py", "print(1)\n")
        self.zapisz(self.dom / ".claude" / "bin" / "nowy.py", "print(2)\n")
        self.zapisz(self.dom / ".claude" / "bin" / "stary.py.bak-2026-12-01", "kopia\n")

        _, wyjscie = self.uruchom("--zbierz", "--wszystko")

        self.assertIn("nowy w ~/.claude/bin, nieskopiowany: nowy.py", wyjscie)
        self.assertNotIn("stary.py.bak", wyjscie)
        self.assertFalse((self.zrodlo / "bin" / "nowy.py").exists())

    def test_liste_wykluczonych_i_hooki_zapisuje_atomowo(self):
        self.zapisz(self.zrodlo / "settings-hooks.json", json.dumps(INNE_HOOKI))
        self.zapisz(self.dom / ".claude" / "settings.json", json.dumps({"hooks": HOOKI}))

        with mock.patch.object(harness, "zapisz_atomowo", wraps=harness.zapisz_atomowo) as zapis:
            self.uruchom("--zbierz", "--wszystko")

        zapisane = {Path(wywolanie.args[0]).name for wywolanie in zapis.call_args_list}
        self.assertEqual(zapisane, {"WYKLUCZONE.md", "settings-hooks.json"})
        self.assertEqual(json.loads((self.zrodlo / "settings-hooks.json").read_text(encoding="utf-8")), HOOKI)
        self.assertEqual(list(self.zrodlo.rglob("*.tmp")), [])


class SkanujTest(HarnessTestCase):
    def skanuj_tresc(self, tresc, nazwa="plik.md"):
        plik = self.zapisz(self.zrodlo / nazwa, tresc)
        return self.uruchom("--skanuj", str(plik))

    def test_wykrywa_kazdy_rodzaj_sekretu_i_zwraca_kod_1(self):
        przyklady = {
            "klucz_api": "sk-" + "a" * 48,
            "bearer": "Authorization: Bearer " + "abcdefghij" * 3,
            "jwt": "eyJ" + "abcdef" + ".eyJ" + "abcdef" + "." + "abcdef",
            "klucz_prywatny": "-----BEGIN RSA PRIVATE KEY-----",
            "przypisanie_sekretu": 'api_key = "' + 'Tajne1234!' + '"',
            "email": "kontakt: anna" + "@" + "firma-klienta.pl",
        }
        for rodzaj, tresc in przyklady.items():
            with self.subTest(rodzaj=rodzaj):
                kod, wyjscie = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 1)
                self.assertIn(f"plik.md:1: {rodzaj}", wyjscie)

    def test_nie_wypisuje_wartosci_sekretu(self):
        sekret = "sk-" + "b" * 48

        _, wyjscie = self.skanuj_tresc(f"x = {sekret}\n")

        self.assertNotIn(sekret, wyjscie)
        self.assertNotIn("bbbbbbbb", wyjscie)

    def test_podaje_numer_linii(self):
        _, wyjscie = self.skanuj_tresc("pierwsza\ndruga\nghp_" + "c" * 36 + "\n")

        self.assertIn("plik.md:3: klucz_api", wyjscie)

    def test_odwolania_do_zmiennych_srodowiska_nie_sa_trafieniem(self):
        przyklady = [
            'token = os.environ["ADO_TOKEN"]',
            "token = os.environ.get('ADO_TOKEN')",
            "$token = $env:ADO_PAT_TOKEN",
            "password: ${DB_PASSWORD_VALUE}",
            "const secret = process.env.ZEBRANI_SECRET;",
            "api_key: <placeholder-klucza>",
            "def polacz(token: str, password: str): ...",
            "headers = {'Authorization': f'Bearer {token}'}",
            "Authorization: Bearer <token>",
            "token = pobierz_token(konfiguracja)",
            "Zwraca token = działający i ważny przez godzinę",
            "if (token == oczekiwanyToken) {",
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, _ = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 0)

    def test_dozwolone_adresy_email_nie_sa_trafieniem(self):
        adresy = ["owner.demo@zebrani.pl", "ktos@example.com", "ktos@example.org", "a@test.pl", "x@seed.local",
                  "noreply@anthropic.com", "logo@2x.png"]

        kod, _ = self.skanuj_tresc("\n".join(adresy) + "\n")

        self.assertEqual(kod, 0)

    def test_pomija_pliki_binarne(self):
        for nazwa in ["logo.png", "font.woff2", "okladka.pdf"]:
            with self.subTest(nazwa=nazwa):
                kod, _ = self.skanuj_tresc("sk-" + "a" * 48, nazwa=nazwa)

                self.assertEqual(kod, 0)

    def test_wyjatek_z_fragmentem_obejmuje_tylko_pasujacy_wiersz(self):
        self.zapisz(self.zrodlo / "skan-dozwolone.txt", "plik.md | przypisanie_sekretu | FAKE_TOKEN\n")
        tresc = 'FAKE_TOKEN = "atrapa-12345"\nprawdziwy_token = "' + 'Tajne1234!' + '"\n'

        _, wyjscie = self.skanuj_tresc(tresc)

        self.assertNotIn("plik.md:1:", wyjscie)
        self.assertIn("plik.md:2: przypisanie_sekretu", wyjscie)

    def test_domyslnie_skanuje_caly_harness(self):
        self.zapisz(self.zrodlo / "agents" / "a.md", "sk-" + "a" * 48)

        kod, wyjscie = self.uruchom("--skanuj")

        self.assertEqual(kod, 1)
        self.assertIn("agents/a.md:1: klucz_api", wyjscie)

    def test_wykrywa_haslo_zapisane_jako_kod_inline_markdowna(self):
        przyklady = [
            "password: `" + "WartoscTestowa123!" + "`",
            "hasło: `" + "Tajne12345" + "`",
            "**Password:** `" + "Tajne12345" + "`",
            "**hasło:** **`" + "Tajne12345" + "`**",
            "- token = `" + "abcd1234efgh" + "`",
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, wyjscie = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 1)
                self.assertIn("plik.md:1: przypisanie_sekretu", wyjscie)

    def test_kod_inline_z_poleceniem_albo_odwolaniem_nie_jest_trafieniem(self):
        przyklady = [
            "Registration token: `gh api -X POST repos/firma/repo/actions/runners/registration-token`",
            "token: `$env:ADO_PAT_TOKEN`",
            "password: `os.environ[\"DB_PASSWORD\"]`",
            "secret: `<tutaj-wartosc-sekretu>`",
            "password: `pobierz_haslo()`",
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, _ = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 0)

    def test_haslo_w_wierszu_z_adresem_konta_demo_przechodzi_ale_z_innym_adresem_nie(self):
        demo = "owner.demo@zebrani.pl password: `Zebrani-Admin3!`"
        obce = "anna" + "@" + "firma-klienta.pl password: `Zebrani-Admin3!`"

        kod_demo, _ = self.skanuj_tresc(demo + "\n")
        kod_obce, wyjscie = self.skanuj_tresc(obce + "\n")

        self.assertEqual(kod_demo, 0)
        self.assertEqual(kod_obce, 1)
        self.assertIn("przypisanie_sekretu", wyjscie)

    def test_wyjatek_bez_fragmentu_jest_bledem_z_numerem_wiersza(self):
        self.zapisz(self.zrodlo / "skan-dozwolone.txt", "# komentarz\n\nplik.md | email\n")

        kod, wyjscie = self.skanuj_tresc("nic\n")

        self.assertEqual(kod, 2)
        self.assertIn("skan-dozwolone.txt:3", wyjscie)

    def test_adres_noreply_przechodzi_poza_pamiecia_tylko_w_pelnej_formie(self):
        kod_ok, _ = self.skanuj_tresc("Co-Authored-By: Claude <noreply@anthropic.com>\n")
        kod_zly, wyjscie = self.skanuj_tresc("kontakt: noreply-klient" + "@" + "firma-klienta.pl\n")

        self.assertEqual(kod_ok, 0)
        self.assertEqual(kod_zly, 1)
        self.assertIn("email", wyjscie)

    def test_w_pamieci_przechodza_tylko_adresy_kont_demo(self):
        przyklady = {
            "pamiec/p/demo.md": ("owner.demo@zebrani.pl", 0),
            "pamiec/p/noreply.md": ("noreply@anthropic.com", 1),
            "pamiec/p/przyklad.md": ("ktos@example.com", 1),
        }
        for nazwa, (adres, oczekiwany_kod) in przyklady.items():
            with self.subTest(nazwa=nazwa):
                kod, _ = self.skanuj_tresc(f"kontakt: {adres}\n", nazwa=nazwa)

                self.assertEqual(kod, oczekiwany_kod)

    def test_plik_w_nieczytelnym_kodowaniu_jest_trafieniem_kodowanie(self):
        przyklady = {
            "utf16.md": "password: Tajne12345\n".encode("utf-16"),
            "zly-utf8.md": b"abc \x81\x82 def\n",
            "zerowe.md": b"abc\x00def\n",
        }
        for nazwa, bajty in przyklady.items():
            with self.subTest(nazwa=nazwa):
                plik = self.zapisz(self.zrodlo / nazwa, bajty, bajty=True)

                kod, wyjscie = self.uruchom("--skanuj", str(plik))

                self.assertEqual(kod, 1)
                self.assertIn(f"{nazwa}:1: kodowanie", wyjscie)

    def test_plik_thumbnail_jest_pomijany_jak_binarny(self):
        plik = self.zapisz(self.zrodlo / ".thumbnail", b"RIFF\x81\x82WEBP", bajty=True)

        kod, _ = self.uruchom("--skanuj", str(plik))

        self.assertEqual(kod, 0)

    def test_wykrywa_haslo_w_cudzyslowie_ze_znakami_specjalnymi(self):
        przyklady = [
            'password = "' + 'My$ecret123' + '"',
            "password = '" + "Sec;ret,12345" + "'",
            '"password": "' + 'P@ss{w0rd}[x]' + '"',
            'pwd = "' + 'Ab>c<d!2345' + '"',
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, wyjscie = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 1)
                self.assertIn("plik.md:1: przypisanie_sekretu", wyjscie)

    def test_cytat_z_odwolaniem_szablonem_wywolaniem_lub_poleceniem_nie_jest_trafieniem(self):
        przyklady = [
            'password = "${DB_PASSWORD}"',
            "password = '<tutaj-haslo-klienta>'",
            "token = \"os.environ['ADO_TOKEN']\"",
            'password = "pobierz_haslo()"',
            'password = "uruchom polecenie z haslem"',
            'secret = "{{ secrets.SEKRET_PROD }}"',
            'password = ""',
            'token = "", nazwa = "abcdefghijkl"',
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, _ = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 0)

    def test_wykrywa_slowa_kluczowe_z_przedrostkiem_i_skroty(self):
        przyklady = [
            'secret_key = "' + 'AbCdEf123456' + '"',
            'stripe_secret_key = "' + 'AbCdEf123456' + '"',
            'client_secret: ' + 'AbCdEf123456',
            'access-key = "' + 'AbCdEf123456' + '"',
            'pwd = "' + 'Tajne12345' + '"',
            'pass = "' + 'Tajne12345' + '"',
            'ADO_PAT = "' + 'abcd1234efgh' + '"',
            'DB_PASSWORD: ' + 'Tajne12345',
            'passphrase = "' + 'Tajne12345' + '"',
            'credentials = "' + 'Tajne12345' + '"',
            'connection_string = "Server=db;User=sa;Password=' + 'Tajne12345' + '"',
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, wyjscie = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 1)
                self.assertIn("przypisanie_sekretu", wyjscie)

    def test_skrotowe_slowa_kluczowe_wymagaja_granicy_slowa(self):
        przyklady = [
            'path = "/usr/local/something"',
            'bypass = "abcdefghijkl"',
            'compass: abcdefghijkl',
            'connection_string = "Server=db;Integrated Security=true"',
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, _ = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 0)

    def test_goly_ciag_samych_liter_od_16_znakow_jest_trafieniem(self):
        kod_dlugie, _ = self.skanuj_tresc("password: " + "correcthorsebatterystaple" + "\n")
        kod_16, _ = self.skanuj_tresc("password: " + "abcdefghijklmnop" + "\n")

        self.assertEqual(kod_dlugie, 1)
        self.assertEqual(kod_16, 1)

    def test_krotkie_slowa_i_nazwy_z_kropkami_nie_sa_trafieniem(self):
        przyklady = [
            "token = działający",
            "password: abcdefghijklmno",
            "token = some.dotted.identifier",
            "secret = nazwa_zmiennej_konfiguracji",
        ]
        for tresc in przyklady:
            with self.subTest(tresc=tresc):
                kod, _ = self.skanuj_tresc(tresc + "\n")

                self.assertEqual(kod, 0)

    def test_wykrywa_gole_klucze_z_rozpoznawalnym_przedrostkiem(self):
        przyklady = [
            "gho_" + "a" * 36,
            "ghu_" + "b" * 36,
            "ghs_" + "c" * 36,
            "ghr_" + "d" * 36,
            "glpat-" + "e" * 20,
            "ASIA" + "F" * 16,
            "xoxs-" + "g" * 12,
            "rk_live_" + "h" * 12,
            "rk_test_" + "i" * 12,
            "whsec_" + "j" * 32,
            "sq0csp-" + "k" * 43,
        ]
        for klucz in przyklady:
            with self.subTest(przedrostek=klucz[:6]):
                kod, wyjscie = self.skanuj_tresc(f"skopiowane z panelu {klucz} i tyle\n")

                self.assertEqual(kod, 1)
                self.assertIn("plik.md:1: klucz_api", wyjscie)
                self.assertNotIn(klucz, wyjscie)

    def test_pliki_svg_sa_skanowane_jak_tekst(self):
        kod_klucz, wyjscie = self.skanuj_tresc("<svg><!-- sk-" + "a" * 48 + " --></svg>\n", nazwa="ikona.svg")
        kod_haslo, _ = self.skanuj_tresc('<svg><desc>password = "' + 'Tajne12345' + '"</desc></svg>\n', nazwa="logo.svg")
        kod_czysty, _ = self.skanuj_tresc('<svg><path d="M0 0h10v10z"/></svg>\n', nazwa="czysty.svg")

        self.assertEqual((kod_klucz, kod_haslo, kod_czysty), (1, 1, 0))
        self.assertIn("ikona.svg:1: klucz_api", wyjscie)

    def test_wyjatek_obejmuje_tylko_dopasowanie_z_fragmentem_a_nie_cala_linie(self):
        linia = 'token = "Ab12-first-secret"; password = "Zz99-second-secret"\n'
        self.zapisz(self.zrodlo / "skan-dozwolone.txt", "plik.md | przypisanie_sekretu | first-secret\n")

        kod_jeden, wyjscie = self.skanuj_tresc(linia)
        self.zapisz(
            self.zrodlo / "skan-dozwolone.txt",
            "plik.md | przypisanie_sekretu | first-secret\nplik.md | przypisanie_sekretu | second-secret\n",
        )
        kod_oba, _ = self.skanuj_tresc(linia)

        self.assertEqual(kod_jeden, 1)
        self.assertEqual(wyjscie.count("plik.md:1: przypisanie_sekretu"), 1)
        self.assertEqual(kod_oba, 0)

    def test_dwa_sekrety_tego_samego_rodzaju_w_linii_daja_jedna_linie_raportu(self):
        _, wyjscie = self.skanuj_tresc('token = "Ab12-first-secret"; password = "Zz99-second-secret"\n')

        self.assertEqual(wyjscie.count("plik.md:1: przypisanie_sekretu"), 1)


if __name__ == "__main__":
    unittest.main()
