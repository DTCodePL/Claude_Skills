import argparse
import html.parser
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from http import HTTPStatus
from pathlib import Path
from typing import Any, Callable

FetchFn = Callable[[str, dict[str, str]], tuple[int, bytes]]

BASE_URL = "https://dev.azure.com/DTCode"
API_VERSION = "7.1"
COMMENTS_API_VERSION = "7.1-preview.4"
DETAIL_FIELDS = "System.Id,System.WorkItemType,System.Title,System.State,System.AssignedTo"


class _ConfigError(Exception):
    pass


class _HtmlTextParser(html.parser.HTMLParser):
    def __init__(self) -> None:
        super().__init__(convert_charrefs=True)
        self.parts: list[str] = []
        self.links: list[dict[str, Any]] = []
        self._skip_depth: int = 0

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        t = tag.lower()
        if t in ("script", "style"):
            self._skip_depth += 1
            return
        if t == "br":
            self._nl()
        elif t == "img":
            self._img(attrs)
        elif t == "li":
            if self.parts and not self._at_line_start():
                self._nl()
            self.parts.append("- ")
            if self.links:
                self.links[-1]["text"].append("- ")
        elif t in ("td", "th"):
            if self._line_has_text():
                self.parts.append(" | ")
                if self.links:
                    self.links[-1]["text"].append(" | ")
        elif t == "a":
            href: str | None = None
            for k, v in attrs:
                if k.lower() == "href" and v is not None:
                    href = v
                    break
            self.links.append({"href": href, "text": []})

    def handle_endtag(self, tag: str) -> None:
        t = tag.lower()
        if t in ("script", "style"):
            if self._skip_depth > 0:
                self._skip_depth -= 1
            return
        if t in ("p", "div", "li", "tr", "h1", "h2", "h3", "h4", "h5", "h6"):
            self._nl()
        elif t == "a":
            if not self.links:
                return
            ctx = self.links.pop()
            href = ctx["href"]
            text = "".join(ctx["text"])
            if href is None or href == "":
                return
            if text.strip() == "":
                self.parts.append(href)
                if self.links:
                    self.links[-1]["text"].append(href)
            elif text.strip() == href.strip():
                pass
            else:
                self.parts.append(f" <{href}>")
                if self.links:
                    self.links[-1]["text"].append(f" <{href}>")

    def handle_data(self, data: str) -> None:
        if self._skip_depth > 0:
            return
        s = data.replace(" ", " ")
        if s == "":
            return
        self.parts.append(s)
        for link in self.links:
            link["text"].append(s)

    def _img(self, attrs: list[tuple[str, str | None]]) -> None:
        alt: str | None = None
        for k, v in attrs:
            if k.lower() == "alt" and v is not None:
                alt = v
                break
        if alt is None:
            return
        label = alt.strip()
        if label == "":
            return
        text = f"[obraz: {label}]"
        cur = "".join(self.parts)
        if cur != "" and not cur.endswith((" ", "\n")):
            self.parts.append(" ")
            for link in self.links:
                link["text"].append(" ")
        self.parts.append(text)
        for link in self.links:
            link["text"].append(text)
        self.parts.append(" ")
        for link in self.links:
            link["text"].append(" ")

    def _nl(self) -> None:
        self.parts.append("\n")
        for link in self.links:
            link["text"].append("\n")

    def _at_line_start(self) -> bool:
        if not self.parts:
            return True
        s = "".join(self.parts)
        idx = s.rfind("\n")
        tail = s[idx + 1:] if idx != -1 else s
        return tail == ""

    def _line_has_text(self) -> bool:
        if not self.parts:
            return False
        s = "".join(self.parts)
        idx = s.rfind("\n")
        tail = s[idx + 1:] if idx != -1 else s
        return tail.strip() != ""

    def get_text(self) -> str:
        raw = "".join(self.parts).replace(" ", " ")
        out: list[str] = []
        empty_run = 0
        for ln in raw.split("\n"):
            s = ln.rstrip()
            if s.strip() == "":
                empty_run += 1
                if empty_run <= 1:
                    out.append("")
            else:
                empty_run = 0
                out.append(s)
        while out and out[0] == "":
            out.pop(0)
        while out and out[-1] == "":
            out.pop()
        return "\n".join(out)


def html_to_text(value: str) -> str:
    if not value or not value.strip():
        return ""
    p = _HtmlTextParser()
    p.feed(value)
    p.close()
    return p.get_text()


def apply_limit(text: str, limit: int) -> str:
    if limit == 0:
        return text
    if limit < 0:
        return text
    if len(text) <= limit:
        return text
    cut = len(text) - limit
    return f"{text[:limit]}… [ucięto {cut} znaków; --limit-znakow 0 pokaże całość]"


def get_config_path() -> Path:
    override = os.environ.get("ADO_WI_CONFIG")
    if override is not None and override.strip() != "":
        return Path(override.strip())
    return Path.home() / ".claude.json"


def load_token(path: Path) -> str:
    try:
        with open(path, "r", encoding="utf-8") as f:
            data = json.load(f)
        token = data["mcpServers"]["azure-devops"]["env"]["PERSONAL_ACCESS_TOKEN"]
        if not isinstance(token, str) or token.strip() == "":
            raise _ConfigError()
        return token.strip()
    except _ConfigError:
        raise
    except Exception as e:
        raise _ConfigError() from e


def _redact(text: str, token: str) -> str:
    if token and token in text:
        return text.replace(token, "***")
    return text


def _print_http_error(status: int, body: bytes, token: str) -> None:
    try:
        phrase = HTTPStatus(status).phrase
    except Exception:
        phrase = ""
    if phrase:
        print(_redact(f"błąd HTTP {status} {phrase}", token), file=sys.stderr)
    else:
        print(_redact(f"błąd HTTP {status}", token), file=sys.stderr)
    try:
        data = json.loads(body.decode("utf-8", errors="replace"))
    except Exception:
        return
    if isinstance(data, dict):
        m = data.get("message")
        if isinstance(m, str) and m.strip() != "":
            print(_redact(m.strip(), token), file=sys.stderr)


def _print_network_error(e: Exception, token: str) -> None:
    try:
        details = str(e)
    except Exception:
        details = ""
    msg = f"błąd sieci: {type(e).__name__}"
    if details and details.strip():
        msg = f"{msg}: {_redact(details.strip(), token)}"
    print(_redact(msg, token), file=sys.stderr)


def _build_request(url: str, headers: dict[str, str]) -> urllib.request.Request:
    regular = {k: v for k, v in headers.items() if k.lower() != "authorization"}
    req = urllib.request.Request(url, headers=regular, method="GET")
    for k, v in headers.items():
        if k.lower() == "authorization":
            req.add_unredirected_header("Authorization", v)
    return req


def default_fetch(url: str, headers: dict[str, str]) -> tuple[int, bytes]:
    req = _build_request(url, headers)
    try:
        with urllib.request.urlopen(req, timeout=30) as resp:
            code = resp.getcode()
            if code is None:
                code = 200
            data = resp.read()
            return (int(code), bytes(data) if data is not None else b"")
    except urllib.error.HTTPError as e:
        try:
            body = e.read()
        except Exception:
            body = b""
        if body is None:
            body = b""
        return (int(e.code), bytes(body))


def _chunked(ids: list[int], size: int = 200) -> list[list[int]]:
    return [ids[i:i + size] for i in range(0, len(ids), size)]


def _extract_id(url: str) -> int | None:
    try:
        if not isinstance(url, str) or not url:
            return None
        part = url.rstrip("/").rsplit("/", 1)[-1]
        part = part.split("?", 1)[0].split("#", 1)[0]
        return int(part)
    except Exception:
        return None


def _display_name(value: object) -> str:
    if isinstance(value, dict):
        name = value.get("displayName")
        if isinstance(name, str) and name.strip() != "":
            return name.strip()
        return "—"
    if isinstance(value, str) and value.strip() != "":
        return value.strip()
    return "—"


def _relations(item: dict[str, Any]) -> list[dict[str, Any]]:
    rels = item.get("relations")
    if isinstance(rels, list):
        return [r for r in rels if isinstance(r, dict)]
    return []


def _parent_id(item: dict[str, Any]) -> int | None:
    for r in _relations(item):
        if r.get("rel") == "System.LinkTypes.Hierarchy-Reverse":
            u = r.get("url")
            if isinstance(u, str):
                pid = _extract_id(u)
                if pid is not None:
                    return pid
    return None


def _children_ids(item: dict[str, Any]) -> list[int]:
    out: list[int] = []
    for r in _relations(item):
        if r.get("rel") == "System.LinkTypes.Hierarchy-Forward":
            u = r.get("url")
            if isinstance(u, str):
                cid = _extract_id(u)
                if cid is not None:
                    out.append(cid)
    return out


def _count_links(item: dict[str, Any]) -> tuple[int, int]:
    att = 0
    other = 0
    for r in _relations(item):
        rel = r.get("rel")
        if rel == "AttachedFile":
            att += 1
        elif rel in ("System.LinkTypes.Hierarchy-Reverse", "System.LinkTypes.Hierarchy-Forward"):
            continue
        else:
            other += 1
    return (att, other)


def _str_or_dash(value: object) -> str:
    if isinstance(value, str):
        if value.strip() != "":
            return value.strip()
        return "—"
    if value is None:
        return "—"
    return str(value)


def _parse_workitems_body(body: bytes) -> list[dict[str, Any]]:
    txt = body.decode("utf-8", errors="replace")
    data = json.loads(txt) if txt.strip() else {}
    if isinstance(data, dict):
        v = data.get("value")
        if isinstance(v, list):
            return [x for x in v if isinstance(x, dict)]
        if isinstance(data.get("id"), int):
            return [data]
    return []


def _format_workitem(
    item: dict[str, Any],
    lookup: dict[int, dict[str, Any]],
    parent: int | None,
    child_ids: list[int] | None,
    extra_fields: list[str],
    comments: list[dict[str, Any]] | None,
    comments_n: int | None,
    limit: int,
    show_children: bool,
) -> str:
    raw_fields = item.get("fields")
    fields: dict[str, Any] = raw_fields if isinstance(raw_fields, dict) else {}
    wid = item.get("id")
    wtype_raw = fields.get("System.WorkItemType")
    wtype = wtype_raw.strip() if isinstance(wtype_raw, str) and wtype_raw.strip() else ("—" if wtype_raw is None or (isinstance(wtype_raw, str) and not wtype_raw.strip()) else str(wtype_raw))
    title_raw = fields.get("System.Title")
    if isinstance(title_raw, str):
        title = title_raw.strip()
    elif title_raw is None:
        title = ""
    else:
        title = str(title_raw)
    lines: list[str] = []
    lines.append(f"#{wid} [{wtype}] {title}".rstrip())
    lines.append(f"Stan: {_str_or_dash(fields.get('System.State'))} | Przypisany: {_display_name(fields.get('System.AssignedTo'))} | Iteracja: {_str_or_dash(fields.get('System.IterationPath'))} | Obszar: {_str_or_dash(fields.get('System.AreaPath'))}")
    tags = fields.get("System.Tags")
    if isinstance(tags, str) and tags.strip():
        lines.append(f"Tagi: {tags.strip()}")
    if parent is not None:
        pinfo = lookup.get(parent)
        if pinfo is not None:
            pf_raw = pinfo.get("fields")
            pf: dict[str, Any] = pf_raw if isinstance(pf_raw, dict) else {}
            pt = pf.get("System.WorkItemType")
            pt_s = pt.strip() if isinstance(pt, str) and pt.strip() else ("—" if pt is None else str(pt))
            pti = pf.get("System.Title")
            pti_s = pti.strip() if isinstance(pti, str) else ("" if pti is None else str(pti))
            ps = _str_or_dash(pf.get("System.State"))
            lines.append(f"Rodzic: #{parent} [{pt_s}] {pti_s} ({ps})".rstrip())
        else:
            lines.append(f"Rodzic: #{parent}")
    desc = fields.get("System.Description")
    if isinstance(desc, str) and desc.strip():
        t = html_to_text(desc)
        if t.strip():
            lines.append("Opis:")
            lines.append(apply_limit(t, limit))
    acc = fields.get("Microsoft.VSTS.Common.AcceptanceCriteria")
    if isinstance(acc, str) and acc.strip():
        t = html_to_text(acc)
        if t.strip():
            lines.append("Kryteria akceptacji:")
            lines.append(apply_limit(t, limit))
    repro = fields.get("Microsoft.VSTS.TCM.ReproSteps")
    if isinstance(repro, str) and repro.strip():
        t = html_to_text(repro)
        if t.strip():
            lines.append("Kroki odtworzenia:")
            lines.append(apply_limit(t, limit))
    for ref in extra_fields:
        if ref not in fields:
            lines.append(f"{ref}: —")
            continue
        v = fields[ref]
        if v is None:
            lines.append(f"{ref}: —")
            continue
        if isinstance(v, dict):
            dn = v.get("displayName")
            if isinstance(dn, str) and dn.strip():
                sval = dn.strip()
            else:
                try:
                    sval = json.dumps(v, ensure_ascii=False)
                except Exception:
                    sval = str(v)
            sval = apply_limit(sval, limit)
        elif isinstance(v, list):
            try:
                sval = json.dumps(v, ensure_ascii=False)
            except Exception:
                sval = str(v)
            sval = apply_limit(sval, limit)
        elif isinstance(v, str):
            if not v.strip():
                sval = "—"
            else:
                sval = html_to_text(v)
                if not sval.strip():
                    sval = "—"
                else:
                    sval = apply_limit(sval, limit)
        else:
            sval = apply_limit(str(v), limit)
        lines.append(f"{ref}: {sval}")
    if show_children and child_ids:
        entries: list[tuple[str, int, str, str, str]] = []
        for cid in child_ids:
            cinfo = lookup.get(cid)
            if cinfo is not None:
                cf_raw = cinfo.get("fields")
                cf: dict[str, Any] = cf_raw if isinstance(cf_raw, dict) else {}
                ct = cf.get("System.WorkItemType")
                ct_s = ct.strip() if isinstance(ct, str) and ct.strip() else ("—" if ct is None else str(ct))
                cti = cf.get("System.Title")
                cti_s = cti.strip() if isinstance(cti, str) else ("" if cti is None else str(cti))
                cs = _str_or_dash(cf.get("System.State"))
                ca = _display_name(cf.get("System.AssignedTo"))
            else:
                ct_s = "—"
                cti_s = ""
                cs = "—"
                ca = "—"
            entries.append((ct_s, cid, cti_s, cs, ca))
        entries.sort(key=lambda x: (x[0], x[1]))
        lines.append(f"Dzieci ({len(entries)}):")
        for ct_s, cid, cti_s, cs, ca in entries:
            lines.append(f"  #{cid} [{ct_s}] {cti_s} — {cs} — {ca}".rstrip())
    att, other = _count_links(item)
    if att > 0 or other > 0:
        lines.append(f"Załączniki: {att} | Inne linki: {other}")
    if comments is not None and comments_n is not None and comments_n > 0 and len(comments) > 0:
        lines.append(f"Komentarze (ostatnie {comments_n}):")
        for c in comments:
            dr = c.get("createdDate")
            d = dr[:10] if isinstance(dr, str) and len(dr) >= 10 else "—"
            author = _display_name(c.get("createdBy"))
            tr = c.get("text")
            if isinstance(tr, str) and tr.strip():
                txt = html_to_text(tr)
                txt = apply_limit(txt, limit)
            else:
                txt = ""
            lines.append(f"[{d}] {author}: {txt}")
    return "\n".join(lines)


def _build_parser() -> argparse.ArgumentParser:
    p = argparse.ArgumentParser(prog="ado-wi.py", description="Zwięzły odczyt elementów Azure DevOps")
    p.add_argument("ids", nargs="+", help="identyfikatory elementów pracy")
    p.add_argument("--dzieci", action="store_true", help="pokaż dzieci elementów")
    p.add_argument("--pola", type=str, default=None, help="dodatkowe pola, rozdzielone przecinkami")
    p.add_argument("--limit-znakow", type=int, default=1500, help="limit znaków na sekcję tekstową, 0 oznacza brak limitu")
    p.add_argument("--komentarze", type=int, default=None, help="liczba ostatnich komentarzy do pobrania")
    return p


def main(argv: list[str] | None = None, fetch: FetchFn | None = None) -> int:
    try:
        sys.stdout.reconfigure(encoding="utf-8")
    except Exception:
        pass
    fetch_fn = fetch if fetch is not None else default_fetch
    parser = _build_parser()
    args = parser.parse_args(argv)
    cfg_path = get_config_path()
    try:
        token = load_token(cfg_path)
    except _ConfigError:
        print(f"nie znaleziono PERSONAL_ACCESS_TOKEN w {cfg_path} (mcpServers.azure-devops.env)", file=sys.stderr)
        return 2
    try:
        raw_ids: list[str] = args.ids
        ids: list[int] = []
        seen: set[int] = set()
        for s in raw_ids:
            t = s.strip()
            if t.startswith("#"):
                t = t[1:]
            try:
                v = int(t.strip())
            except Exception:
                print(_redact(f"błąd: id musi być liczbą: {s}", token), file=sys.stderr)
                return 2
            if v not in seen:
                seen.add(v)
                ids.append(v)
        if not ids:
            print("błąd: podaj co najmniej jedno id", file=sys.stderr)
            return 2
        limit: int = args.limit_znakow
        if limit < 0:
            print("błąd: --limit-znakow musi być liczbą >= 0", file=sys.stderr)
            return 2
        comments_n: int | None = args.komentarze
        if comments_n is not None and comments_n < 0:
            print("błąd: --komentarze musi być liczbą >= 0", file=sys.stderr)
            return 2
        extra_fields: list[str] = []
        if args.pola is not None:
            parts = [x.strip() for x in str(args.pola).split(",")]
            parts = [x for x in parts if x]
            if not parts:
                print("błąd: --pola wymaga listy pól oddzielonych przecinkami", file=sys.stderr)
                return 2
            extra_fields = parts
        show_children: bool = bool(args.dzieci)
        headers = {"Authorization": f"Basic {token}", "Accept": "application/json"}
        found: dict[int, dict[str, Any]] = {}
        for chunk in _chunked(ids):
            url = f"{BASE_URL}/_apis/wit/workitems?ids={','.join(str(x) for x in chunk)}&$expand=relations&api-version={API_VERSION}"
            try:
                status, body = fetch_fn(url, headers)
            except Exception as e:
                _print_network_error(e, token)
                return 1
            if status != 200:
                if status == 404 and len(chunk) > 1:
                    for single in chunk:
                        url1 = f"{BASE_URL}/_apis/wit/workitems?ids={single}&$expand=relations&api-version={API_VERSION}"
                        try:
                            s1, b1 = fetch_fn(url1, headers)
                        except Exception as e:
                            _print_network_error(e, token)
                            return 1
                        if s1 != 200:
                            if s1 == 404:
                                continue
                            _print_http_error(s1, b1, token)
                            return 1
                        try:
                            vals = _parse_workitems_body(b1)
                        except Exception:
                            print("błąd: nieprawidłowa odpowiedź JSON z Azure DevOps", file=sys.stderr)
                            return 1
                        for it in vals:
                            iid = it.get("id")
                            if isinstance(iid, int):
                                found[iid] = it
                    continue
                if status == 404 and len(chunk) == 1:
                    continue
                _print_http_error(status, body, token)
                return 1
            try:
                vals = _parse_workitems_body(body)
            except Exception:
                print("błąd: nieprawidłowa odpowiedź JSON z Azure DevOps", file=sys.stderr)
                return 1
            for it in vals:
                iid = it.get("id")
                if isinstance(iid, int):
                    found[iid] = it
        parent_map: dict[int, int] = {}
        children_map: dict[int, list[int]] = {}
        to_fetch_set: set[int] = set()
        for mid in ids:
            it = found.get(mid)
            if it is None:
                continue
            pid = _parent_id(it)
            if pid is not None:
                parent_map[mid] = pid
                if pid not in found:
                    to_fetch_set.add(pid)
            if show_children:
                cids = _children_ids(it)
                uniq: list[int] = []
                seen_c: set[int] = set()
                for c in cids:
                    if c not in seen_c:
                        seen_c.add(c)
                        uniq.append(c)
                children_map[mid] = uniq
                for c in uniq:
                    if c not in found:
                        to_fetch_set.add(c)
        lookup: dict[int, dict[str, Any]] = {}
        for pid in parent_map.values():
            if pid in found:
                lookup[pid] = found[pid]
        if show_children:
            for lst in children_map.values():
                for c in lst:
                    if c in found and c not in lookup:
                        lookup[c] = found[c]
        for chunk in _chunked(sorted(to_fetch_set)):
            if not chunk:
                continue
            url = f"{BASE_URL}/_apis/wit/workitems?ids={','.join(str(x) for x in chunk)}&fields={DETAIL_FIELDS}&api-version={API_VERSION}"
            try:
                status, body = fetch_fn(url, headers)
            except Exception as e:
                _print_network_error(e, token)
                return 1
            if status != 200:
                if status == 404 and len(chunk) == 1:
                    continue
                if status == 404:
                    for single in chunk:
                        url1 = f"{BASE_URL}/_apis/wit/workitems?ids={single}&fields={DETAIL_FIELDS}&api-version={API_VERSION}"
                        try:
                            s1, b1 = fetch_fn(url1, headers)
                        except Exception as e:
                            _print_network_error(e, token)
                            return 1
                        if s1 == 200:
                            try:
                                vals = _parse_workitems_body(b1)
                            except Exception:
                                continue
                            for it in vals:
                                iid = it.get("id")
                                if isinstance(iid, int):
                                    lookup[iid] = it
                        elif s1 != 404:
                            _print_http_error(s1, b1, token)
                            return 1
                    continue
                _print_http_error(status, body, token)
                return 1
            try:
                vals = _parse_workitems_body(body)
            except Exception:
                print("błąd: nieprawidłowa odpowiedź JSON z Azure DevOps", file=sys.stderr)
                return 1
            for it in vals:
                iid = it.get("id")
                if isinstance(iid, int):
                    lookup[iid] = it
        comments_map: dict[int, list[dict[str, Any]]] = {}
        if comments_n is not None and comments_n > 0:
            for mid in ids:
                it = found.get(mid)
                if it is None:
                    continue
                flds = it.get("fields")
                if not isinstance(flds, dict):
                    continue
                proj_raw = flds.get("System.TeamProject")
                if not isinstance(proj_raw, str) or not proj_raw.strip():
                    continue
                proj_enc = urllib.parse.quote(proj_raw.strip(), safe="")
                url = f"{BASE_URL}/{proj_enc}/_apis/wit/workItems/{mid}/comments?$top={comments_n}&order=desc&api-version={COMMENTS_API_VERSION}"
                try:
                    status, body = fetch_fn(url, headers)
                except Exception as e:
                    _print_network_error(e, token)
                    return 1
                if status != 200:
                    if status == 404:
                        comments_map[mid] = []
                        continue
                    _print_http_error(status, body, token)
                    return 1
                try:
                    txt = body.decode("utf-8", errors="replace")
                    data = json.loads(txt) if txt.strip() else {}
                except Exception:
                    print("błąd: nieprawidłowa odpowiedź JSON z Azure DevOps", file=sys.stderr)
                    return 1
                vals_c: list[dict[str, Any]] = []
                if isinstance(data, dict) and isinstance(data.get("value"), list):
                    vals_c = [v for v in data["value"] if isinstance(v, dict)]
                comments_map[mid] = vals_c
        outputs: list[str] = []
        for mid in ids:
            it = found.get(mid)
            if it is None:
                continue
            pid = parent_map.get(mid)
            cids = children_map.get(mid) if show_children else None
            comms: list[dict[str, Any]] | None = None
            if comments_n is not None and comments_n > 0 and mid in comments_map:
                comms = comments_map[mid]
            text = _format_workitem(it, lookup, pid, cids, extra_fields, comms, comments_n, limit, show_children)
            outputs.append(_redact(text, token))
        for mid in ids:
            if mid not in found:
                print(f"#{mid}: nie znaleziono", file=sys.stderr)
        if outputs:
            final = _redact("\n\n---\n\n".join(outputs), token)
            try:
                print(final)
            except Exception:
                print("błąd: nie udało się wypisać wyniku", file=sys.stderr)
                return 1
        has_missing = any(mid not in found for mid in ids)
        return 1 if has_missing else 0
    except Exception as e:
        try:
            details = str(e)
        except Exception:
            details = ""
        msg = f"błąd: {type(e).__name__}"
        if details and details.strip():
            d = details.strip()
            if token and token in d:
                d = d.replace(token, "***")
            msg = f"{msg}: {d}"
        if token and token in msg:
            msg = msg.replace(token, "***")
        print(msg, file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())
