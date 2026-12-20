import contextlib
import importlib.util
import io
import json
import os
import tempfile
import unittest
import unittest.mock
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path
from typing import Any

_SPEC = importlib.util.spec_from_file_location("ado_wi", Path(__file__).with_name("ado-wi.py"))
assert _SPEC is not None and _SPEC.loader is not None
ado_wi = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(ado_wi)

FAKE_TOKEN = "FAKE-TOKEN-XYZ"


def _item(wid: int, fields: dict[str, Any], relations: list[dict[str, Any]] | None = None) -> dict[str, Any]:
    d: dict[str, Any] = {"id": wid, "fields": fields}
    if relations is not None:
        d["relations"] = relations
    return d


def _body(items: list[dict[str, Any]]) -> bytes:
    return json.dumps({"count": len(items), "value": items}).encode("utf-8")


def _parse_ids(url: str) -> list[int]:
    q = urllib.parse.urlparse(url).query
    params = urllib.parse.parse_qs(q)
    raw = params.get("ids", [""])[0]
    if not raw:
        return []
    return [int(x) for x in raw.split(",") if x]


class _Base(unittest.TestCase):
    tmp_path: str = ""
    old_env: str | None = None

    def setUp(self) -> None:
        f = tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", delete=False, suffix=".json")
        json.dump({"mcpServers": {"azure-devops": {"env": {"PERSONAL_ACCESS_TOKEN": FAKE_TOKEN}}}}, f)
        f.close()
        self.tmp_path = f.name
        self.old_env = os.environ.get("ADO_WI_CONFIG")
        os.environ["ADO_WI_CONFIG"] = self.tmp_path
        self.addCleanup(self._cleanup_cfg)

    def _cleanup_cfg(self) -> None:
        try:
            os.unlink(self.tmp_path)
        except Exception:
            pass
        if self.old_env is None:
            os.environ.pop("ADO_WI_CONFIG", None)
        else:
            os.environ["ADO_WI_CONFIG"] = self.old_env

    def run_main(self, argv: list[str], fetch: Any) -> tuple[int, str, str]:
        out = io.StringIO()
        err = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = ado_wi.main(argv, fetch=fetch)
        return code, out.getvalue(), err.getvalue()


class TestHtml(_Base):
    def test_lista(self) -> None:
        self.assertEqual(ado_wi.html_to_text("<ul><li>jeden</li><li>dwa</li></ul>"), "- jeden\n- dwa")

    def test_link_rozny(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text('<p>Zobacz <a href="https://example.com/s">stronę</a></p>'),
            "Zobacz stronę <https://example.com/s>",
        )

    def test_link_rowny(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text('<a href="https://example.com">https://example.com</a>'),
            "https://example.com",
        )

    def test_tabela(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text("<table><tr><td>a</td><td>b</td></tr><tr><td>c</td><td>d</td></tr></table>"),
            "a | b\nc | d",
        )

    def test_encje(self) -> None:
        self.assertEqual(ado_wi.html_to_text("a &amp; b&nbsp;c &lt;t&gt;"), "a & b c <t>")

    def test_puste_linie(self) -> None:
        self.assertEqual(ado_wi.html_to_text("<p>a</p><p></p><p></p><p>b</p>"), "a\n\nb")

    def test_br_naglowki(self) -> None:
        self.assertEqual(ado_wi.html_to_text("<h1>T</h1><p>a<br>b</p>"), "T\na\nb")


class TestLimit(_Base):
    def test_uciecie(self) -> None:
        out = ado_wi.apply_limit("x" * 2000, 1500)
        self.assertTrue(out.startswith("x" * 1500 + "…"))
        self.assertIn("[ucięto 500 znaków; --limit-znakow 0 pokaże całość]", out)

    def test_krotki(self) -> None:
        self.assertEqual(ado_wi.apply_limit("abc", 1500), "abc")

    def test_zero(self) -> None:
        s = "y" * 5000
        self.assertEqual(ado_wi.apply_limit(s, 0), s)

    def test_przez_main(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "T",
                "System.State": "New",
                "System.TeamProject": "Zebrani.pl",
                "System.Description": "<p>abcdefghij</p>",
            })])
        code, out, err = self.run_main(["1", "--limit-znakow", "5"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("abcde… [ucięto 5 znaków; --limit-znakow 0 pokaże całość]", out)

    def test_zero_przez_main(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "T",
                "System.State": "New",
                "System.Description": "<p>" + "z" * 2000 + "</p>",
            })])
        code, out, err = self.run_main(["1", "--limit-znakow", "0"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("z" * 2000, out)
        self.assertNotIn("ucięto", out)


def _rel(rel: str, wid: int) -> dict[str, Any]:
    return {"rel": rel, "url": f"https://dev.azure.com/DTCode/_apis/wit/workItems/{wid}"}


MAIN_FIELDS: dict[str, Any] = {
    "System.WorkItemType": "Product Backlog Item",
    "System.Title": "Logowanie SSO",
    "System.State": "New",
    "System.AssignedTo": {"displayName": "Jan Kowalski"},
    "System.IterationPath": "Zebrani.pl\\Sprint 1",
    "System.AreaPath": "Zebrani.pl",
    "System.Tags": "sso; logowanie",
    "System.Description": "<p>Opis <b>ważny</b></p>",
    "System.TeamProject": "Zebrani.pl",
}

MAIN_RELATIONS: list[dict[str, Any]] = [
    _rel("System.LinkTypes.Hierarchy-Reverse", 1632),
    _rel("System.LinkTypes.Hierarchy-Forward", 1635),
    _rel("System.LinkTypes.Hierarchy-Forward", 1636),
    {"rel": "AttachedFile", "url": "https://dev.azure.com/DTCode/_apis/wit/attachments/aaa"},
    {"rel": "Hyperlink", "url": "https://example.com"},
]

DETAIL: dict[int, dict[str, Any]] = {
    1632: _item(1632, {
        "System.WorkItemType": "Feature",
        "System.Title": "Rodzic feat",
        "System.State": "Active",
        "System.AssignedTo": {"displayName": "Ewa"},
    }),
    1635: _item(1635, {
        "System.WorkItemType": "Task",
        "System.Title": "Zadanie B",
        "System.State": "New",
        "System.AssignedTo": {"displayName": "Ala"},
    }),
    1636: _item(1636, {
        "System.WorkItemType": "Bug",
        "System.Title": "Błąd A",
        "System.State": "Closed",
    }),
}


def _standard_fetch(detail_seen: list[int] | None = None) -> Any:
    def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
        if "fields=" in url:
            ids = _parse_ids(url)
            if detail_seen is not None:
                detail_seen.extend(ids)
            return 200, _body([DETAIL[i] for i in ids if i in DETAIL])
        return 200, _body([_item(1634, dict(MAIN_FIELDS), list(MAIN_RELATIONS))])
    return fetch


class TestFormat(_Base):
    def test_rodzic_dzieci(self) -> None:
        code, out, err = self.run_main(["1634", "--dzieci"], _standard_fetch())
        self.assertEqual(code, 0)
        self.assertIn("#1634 [Product Backlog Item] Logowanie SSO", out)
        self.assertIn("Stan: New | Przypisany: Jan Kowalski | Iteracja: Zebrani.pl\\Sprint 1 | Obszar: Zebrani.pl", out)
        self.assertIn("Tagi: sso; logowanie", out)
        self.assertIn("Rodzic: #1632 [Feature] Rodzic feat (Active)", out)
        self.assertIn("Opis:", out)
        self.assertIn("Opis ważny", out)
        self.assertNotIn("Kryteria akceptacji:", out)
        self.assertNotIn("Kroki odtworzenia:", out)
        self.assertIn("Dzieci (2):", out)
        i_bug = out.index("#1636 [Bug]")
        i_task = out.index("#1635 [Task]")
        self.assertLess(i_bug, i_task)
        self.assertIn("Błąd A — Closed — —", out)
        self.assertIn("Zadanie B — New — Ala", out)
        self.assertIn("Załączniki: 1 | Inne linki: 1", out)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_bez_dzieci(self) -> None:
        seen: list[int] = []
        code, out, err = self.run_main(["1634"], _standard_fetch(seen))
        self.assertEqual(code, 0)
        self.assertIn("Rodzic: #1632", out)
        self.assertNotIn("Dzieci (", out)
        self.assertIn(1632, seen)
        self.assertNotIn(1635, seen)
        self.assertNotIn(1636, seen)

    def test_puste_sekcje_pominiete(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 200, _body([_item(7, {
                "System.WorkItemType": "Task",
                "System.Title": "Samo",
                "System.State": "New",
            })])
        code, out, err = self.run_main(["7"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("#7 [Task] Samo", out)
        self.assertIn("Przypisany: —", out)
        self.assertNotIn("Tagi:", out)
        self.assertNotIn("Rodzic:", out)
        self.assertNotIn("Opis:", out)
        self.assertNotIn("Dzieci (", out)
        self.assertNotIn("Załączniki:", out)

    def test_separator(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            ids = _parse_ids(url)
            items = [_item(i, {
                "System.WorkItemType": "Task",
                "System.Title": f"T{i}",
                "System.State": "New",
            }) for i in ids]
            return 200, _body(items)
        code, out, err = self.run_main(["1", "2"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("#1 [Task] T1", out)
        self.assertIn("#2 [Task] T2", out)
        self.assertIn("\n---\n", out)


class TestPorcjowanie(_Base):
    def test_250_id(self) -> None:
        calls: list[list[int]] = []
        seen_headers: list[dict[str, str]] = []

        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            seen_headers.append(dict(headers))
            ids = _parse_ids(url)
            calls.append(ids)
            items = [_item(i, {
                "System.WorkItemType": "Task",
                "System.Title": f"T{i}",
                "System.State": "New",
            }) for i in ids]
            return 200, _body(items)

        argv = [str(i) for i in range(1, 251)]
        code, out, err = self.run_main(argv, fetch)
        self.assertEqual(code, 0)
        self.assertEqual(len(calls), 2)
        for c in calls:
            self.assertLessEqual(len(c), 200)
        all_ids = [i for c in calls for i in c]
        self.assertEqual(len(all_ids), 250)
        self.assertEqual(set(all_ids), set(range(1, 251)))
        self.assertIn("#1 [Task]", out)
        self.assertIn("#250 [Task]", out)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_naglowek(self) -> None:
        captured: dict[str, str] = {}

        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            captured.update(headers)
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "T",
                "System.State": "New",
            })])

        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 0)
        self.assertEqual(captured.get("Authorization"), f"Basic {FAKE_TOKEN}")


class TestSekret(_Base):
    def test_401(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 401, json.dumps({"message": "TF400813: nieautoryzowane"}).encode("utf-8")
        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 1)
        self.assertIn("401", err)
        self.assertIn("TF400813", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_500(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 500, json.dumps({"message": "awaria serwera"}).encode("utf-8")
        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 1)
        self.assertIn("500", err)
        self.assertIn("awaria serwera", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_wyjatek(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            raise OSError("boom")
        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 1)
        self.assertIn("błąd sieci", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_wyjatek_z_tokenem(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            raise RuntimeError(f"padło na {FAKE_TOKEN} koniec")
        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 1)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_http_message_z_tokenem(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 500, json.dumps({"message": f"blad {FAKE_TOKEN} end"}).encode("utf-8")
        code, out, err = self.run_main(["1"], fetch)
        self.assertEqual(code, 1)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)


class TestKonfig(unittest.TestCase):
    def run_main(self, argv: list[str], fetch: Any) -> tuple[int, str, str]:
        out = io.StringIO()
        err = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(err):
            code = ado_wi.main(argv, fetch=fetch)
        return code, out.getvalue(), err.getvalue()

    def test_brak_pliku(self) -> None:
        old = os.environ.get("ADO_WI_CONFIG")
        missing = str(Path(tempfile.gettempdir()) / "ado-wi-brak-xyz123.json")
        try:
            os.unlink(missing)
        except Exception:
            pass
        os.environ["ADO_WI_CONFIG"] = missing
        try:
            def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
                raise AssertionError("fetch nie powinno być wywołane")
            code, out, err = self.run_main(["1"], fetch)
        finally:
            if old is None:
                os.environ.pop("ADO_WI_CONFIG", None)
            else:
                os.environ["ADO_WI_CONFIG"] = old
        self.assertEqual(code, 2)
        self.assertIn("nie znaleziono PERSONAL_ACCESS_TOKEN w", err)
        self.assertIn("mcpServers.azure-devops.env", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_brak_klucza(self) -> None:
        f = tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", delete=False, suffix=".json")
        json.dump({"foo": "SEKRET-XYZ-123", "mcpServers": {}}, f)
        f.close()
        old = os.environ.get("ADO_WI_CONFIG")
        os.environ["ADO_WI_CONFIG"] = f.name
        try:
            def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
                raise AssertionError("fetch nie powinno być wywołane")
            code, out, err = self.run_main(["1"], fetch)
        finally:
            if old is None:
                os.environ.pop("ADO_WI_CONFIG", None)
            else:
                os.environ["ADO_WI_CONFIG"] = old
            try:
                os.unlink(f.name)
            except Exception:
                pass
        self.assertEqual(code, 2)
        self.assertIn("nie znaleziono PERSONAL_ACCESS_TOKEN w", err)
        self.assertNotIn("SEKRET-XYZ-123", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)


class TestBrakId(_Base):
    def test_pominiete(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            ids = _parse_ids(url)
            items = [_item(i, {
                "System.WorkItemType": "Task",
                "System.Title": f"T{i}",
                "System.State": "New",
            }) for i in ids if i in (1, 2)]
            return 200, _body(items)
        code, out, err = self.run_main(["1", "2", "999"], fetch)
        self.assertEqual(code, 1)
        self.assertIn("#1 [Task]", out)
        self.assertIn("#2 [Task]", out)
        self.assertNotIn("#999", out)
        self.assertIn("#999: nie znaleziono", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)

    def test_404_batch(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            ids = _parse_ids(url)
            if len(ids) > 1 and 999 in ids:
                return 404, json.dumps({"message": "nie ma"}).encode("utf-8")
            if ids == [999]:
                return 404, json.dumps({"message": "nie ma"}).encode("utf-8")
            items = [_item(i, {
                "System.WorkItemType": "Task",
                "System.Title": f"T{i}",
                "System.State": "New",
            }) for i in ids]
            return 200, _body(items)
        code, out, err = self.run_main(["1", "2", "999"], fetch)
        self.assertEqual(code, 1)
        self.assertIn("#1 [Task]", out)
        self.assertIn("#2 [Task]", out)
        self.assertIn("#999: nie znaleziono", err)


class TestPolaKomentarze(_Base):
    def test_pola(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "Tyt",
                "System.State": "New",
                "Custom.Ciekawostka": '<p>HTML <a href="https://x.y">link</a></p>',
                "System.AssignedTo": {"displayName": "Zed"},
            })])
        code, out, err = self.run_main(["1", "--pola", "Custom.Ciekawostka,System.Title,Brak.Pola"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("Custom.Ciekawostka: HTML link <https://x.y>", out)
        self.assertIn("System.Title: Tyt", out)
        self.assertIn("Brak.Pola: —", out)

    def test_komentarze(self) -> None:
        seen_urls: list[str] = []

        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            if "/comments?" in url:
                seen_urls.append(url)
                return 200, json.dumps({"count": 2, "value": [
                    {"createdDate": "2024-05-02T10:00:00Z", "createdBy": {"displayName": "Ala"}, "text": "<p>Pierwszy</p>"},
                    {"createdDate": "2024-05-03T11:00:00Z", "createdBy": {"displayName": "Ola"}, "text": "<p>Drugi <b>pogrubiony</b></p>"},
                ]}).encode("utf-8")
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "T",
                "System.State": "New",
                "System.TeamProject": "Zebrani.pl",
            })])
        code, out, err = self.run_main(["1", "--komentarze", "2"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("Komentarze (ostatnie 2):", out)
        self.assertIn("[2024-05-02] Ala: Pierwszy", out)
        self.assertIn("[2024-05-03] Ola: Drugi pogrubiony", out)
        self.assertEqual(len(seen_urls), 1)
        self.assertIn("Zebrani.pl", seen_urls[0])
        self.assertIn("$top=2", seen_urls[0])
        self.assertIn("order=desc", seen_urls[0])

    def test_komentarze_limit(self) -> None:
        def fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
            if "/comments?" in url:
                return 200, json.dumps({"count": 1, "value": [
                    {"createdDate": "2024-01-01T00:00:00Z", "createdBy": {"displayName": "X"}, "text": "<p>abcdefghij</p>"},
                ]}).encode("utf-8")
            return 200, _body([_item(1, {
                "System.WorkItemType": "Task",
                "System.Title": "T",
                "System.State": "New",
                "System.TeamProject": "Zebrani.pl",
            })])
        code, out, err = self.run_main(["1", "--komentarze", "1", "--limit-znakow", "4"], fetch)
        self.assertEqual(code, 0)
        self.assertIn("abcd… [ucięto 6 znaków;", out)


class TestRedirectBezTokenu(unittest.TestCase):
    def test_przekierowanie_gubi_authorization(self) -> None:
        req = ado_wi._build_request(
            "https://dev.azure.com/DTCode/x",
            {"Authorization": "Basic SEKRET", "Accept": "application/json"},
        )
        self.assertEqual(req.get_header("Authorization"), "Basic SEKRET")
        new = urllib.request.HTTPRedirectHandler().redirect_request(
            req, None, 302, "Found", {}, "https://inny-host.example/x"
        )
        assert new is not None
        self.assertNotIn("Authorization", new.headers)
        self.assertNotIn("Authorization", new.unredirected_hdrs)
        for hdrs in (new.headers, new.unredirected_hdrs):
            self.assertTrue(all(k.lower() != "authorization" for k in hdrs))
        self.assertEqual(new.get_header("Accept"), "application/json")


class TestDefaultFetch(unittest.TestCase):
    def test_sukces(self) -> None:
        body = b'{"count": 0, "value": []}'
        resp = unittest.mock.MagicMock()
        resp.getcode.return_value = 200
        resp.read.return_value = body
        resp.__enter__.return_value = resp
        resp.__exit__.return_value = False
        with unittest.mock.patch("urllib.request.urlopen", return_value=resp) as m:
            status, data = ado_wi.default_fetch(
                "https://example.com/x", {"Authorization": "Basic SEKRET"}
            )
        self.assertEqual((status, data), (200, body))
        sent = m.call_args[0][0]
        self.assertEqual(sent.get_header("Authorization"), "Basic SEKRET")
        self.assertNotIn("Authorization", sent.headers)

    def test_http_error_401(self) -> None:
        content = b'{"message": "nieautoryzowane"}'
        err = urllib.error.HTTPError(
            "https://example.com/x", 401, "Unauthorized", {}, io.BytesIO(content)
        )
        self.addCleanup(err.close)
        with unittest.mock.patch("urllib.request.urlopen", side_effect=err):
            status, data = ado_wi.default_fetch(
                "https://example.com/x", {"Authorization": "Basic SEKRET"}
            )
        self.assertEqual(status, 401)
        self.assertEqual(data, content)


class TestUrlErrorPrzezMain(_Base):
    def test_urlerror_bez_tokenu(self) -> None:
        with unittest.mock.patch(
            "urllib.request.urlopen",
            side_effect=urllib.error.URLError(f"boom {FAKE_TOKEN}"),
        ):
            code, out, err = self.run_main(["1"], None)
        self.assertEqual(code, 1)
        self.assertIn("błąd sieci", err)
        self.assertIn("URLError", err)
        self.assertNotIn(FAKE_TOKEN, out)
        self.assertNotIn(FAKE_TOKEN, err)


class TestHtmlRecenzja(unittest.TestCase):
    def test_style(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text("<style>body { font-size: 10pt; }</style><p>Opis</p>"),
            "Opis",
        )

    def test_script(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text("<script>alert(1)</script><p>Opis</p>"),
            "Opis",
        )

    def test_img_alt(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text('<p>Schemat: <img alt="Diagram" src="a.png"></p>'),
            "Schemat: [obraz: Diagram]",
        )

    def test_img_dwa(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text('<p><img alt="Light" src="a"><img alt="Desktop" src="b"></p>'),
            "[obraz: Light] [obraz: Desktop]",
        )

    def test_img_bez_alt(self) -> None:
        self.assertEqual(ado_wi.html_to_text('<img src="a">'), "")

    def test_zagniezdzone_linki(self) -> None:
        self.assertEqual(
            ado_wi.html_to_text('<a href="https://e.com"><a href="https://e.com">https://e.com</a></a>'),
            "https://e.com",
        )

    def test_link_z_samym_obrazkiem(self) -> None:
        out = ado_wi.html_to_text('<a href="https://x.example/l"><img alt="Logo"></a>')
        self.assertIn("[obraz: Logo]", out)
        self.assertIn("https://x.example/l", out)


if __name__ == "__main__":
    unittest.main()

