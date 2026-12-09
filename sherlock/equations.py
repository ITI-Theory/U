"""Every equation of the programme, listed and classed, for the match with the Lean (ISS-128).

  python sherlock/equations.py lean     bld/sherlock/lean/EquationsData.lean (and a census on stdout)
  python sherlock/equations.py check    the normal form's own check (cases, and the match's verdicts)
  python sherlock/equations.py ttlib    TTLib against the documents: its equations written out (cite them), the own texts
                                        against the symbols, and the census of shared equations not yet in TTLib
  python sherlock/equations.py match    each form of the master equation in a normal form, against the model's own
                                        (bld/sherlock/equations-match.txt, compiler style; exit 1 on an error)

The equations come from lib/format/equations-writer.lua (pandoc, source positions on) for the papers and books
in English, and from the registry's levels (their `equation` fields, which the app shows). The first class is
the master equation's operator, the sign ISS-126 asks about: Helmholtz (∇² + k²: k a wavenumber, oscillation),
screened (∇² - k²: k a mass, decay) and Klein-Gordon (∂ₜ²/v² - ∇² + k²: k a mass). Lean holds the witness for
each class (Fishing/Equations.lean); the census shows which documents use which.
"""
from __future__ import annotations

import json
import re
import subprocess
import sys
from pathlib import Path

import yaml

U = Path(__file__).resolve().parents[1]
OUT = U / "bld" / "sherlock" / "lean"
WRITER = U / "lib" / "format" / "equations-writer.lua"
LANG = re.compile(r"\.(de|fr|it|es)\.md$")


def sources() -> list[Path]:
    fs = sorted((U / "paper" / "soma").glob("*/*.md")) + sorted((U / "books" / "T-Theory").glob("**/*.md")) \
        + sorted((U / "Part2" / "book").glob("**/*.md")) \
        + sorted((U / "registry" / "levels").glob("*.md"))  # the course, the Field Atlas (ISS-128), the levels' pages
    return [f for f in fs if not LANG.search(f.name) and "OBSOLETE" not in str(f) and f.name.upper() == f.name.upper()
            and not any(part.startswith(".") for part in f.relative_to(U).parts)  # scratch folders (.rewrite-scratch)
            and not f.name.startswith(("README", "PAPER2_", "CHANGELOG"))]


def canon(tex: str) -> str:
    t = re.sub(r"\\(left|right|big|Big|bigg|Bigg)\b", "", tex)
    t = re.sub(r"\\[,;!:]|\\quad|\\qquad|~", "", t)
    t = re.sub(r"\^\{(\w)\}", r"^\1", t)
    return re.sub(r"\s+", "", t)


# k's subscript may be a letter, braces holding a macro's braces (k_{\mathrm{CEMI}}), a macro (k_\text{seis}) or an argument
OP = re.compile(r"(-?)\\nabla\^2([+-])(k|m|\\kappa|\\mu)(?:_\w|_\{(?:[^{}]|\{[^}]*\})*\}|_\\[a-z]+\{[^}]*\}|\([^)]*\))?\^2")


FAMILIES = [  # the catches of the fishing, found again wherever an equation repeats them (ISS-126)
    ("kramers-no-friction", re.compile(r"\\frac\{2\\pi\}\{\\omega_\{?A\}?\\omega_\{?B\}?\}"), "\\gamma"),
    ("wkb-no-mass", re.compile(r"\\int[^=]*\\sqrt\{(V|U)\(q\)-E\}"), "2m"),
    ("omega-7-11", re.compile(r"\\Omega_\{?\\Lambda\}?(=|\\approx)(7/11|\\frac\{7\}\{11\}|\\tfrac\{7\}\{11\})"), None),
    ("sq-lambda1", re.compile(r"(SQ|\\text\{SQ\}|\\mathrm\{SQ\})(\\equiv|=)\\lambda_\{?1\}?"), None),
    ("gr-power-law", re.compile(r"N\(M\)\\propto ?M\^\{?-b\}?"), None),
    ("scale-10-26", re.compile(r"10\^\{-35\}(\\text\{m\}|\\,?\\mathrm\{m\})?\\to10\^\{26\}"), None),
    ("memory-decay", re.compile(r"e\^\{-\\tau/\\tau_\{?m\}?\}"), None),
]


def classify(tex: str) -> str:
    c = canon(tex)
    for name, pat, unless in FAMILIES:
        if pat.search(c) and not (unless and unless in c):
            return name
    m = OP.search(c)
    if not m:
        return ""
    lead, sign = m.group(1), m.group(2)
    if lead == "-" and sign == "+":
        return "klein-gordon" if re.search(r"\\partial_t\^2|\\partial_\{t\}\^2|\\Box|\\frac\{1\}\{[^}]*\}\\partial|\\partial\^2\}\{\\partial(t|\\tau)\^2\}|v(_s)?\^\{?-2\}?\\partial", c) else "screened"
    if lead == "" and sign == "-":
        return "screened"
    if lead == "" and sign == "+":
        return "helmholtz"
    return "screened"


# The normal form of a master equation (ISS-128): the operator (the Laplacian's sign, the k² term's sign), whether
# it is the 3D Laplacian or a 1D second derivative, and the source's sign. Both sides reduce to it: a document's
# (∇² + k²) G = -δ and the Lean's pointwise G'' + (2/r) G' + k² G (the radial 3D Laplacian) alike.
D1 = re.compile(r"\\partial\^2/\\partial\{?x|\\frac\{\\partial\^2\}\{\\partial\{?x|\\frac\{d\^2\}\{dx|\\partial_\{?x'?\}?\^2|\\partial\^2_x|G''\(x\)|f''\(x\)")
RADIAL = re.compile(r"(\w+)''[^+-]*\+2/r[\w.]*?\1'[^+-]*([+-])k\^2")


def normal_form(tex: str) -> dict | None:
    """The master equation's normal form, or None if `tex` is not one: {op: (lead, mass), dim: '3d'|'1d',
    source: +1, -1, 0 (both signs written) or None (no source written)}."""
    c = canon(tex)
    if m := RADIAL.search(c.replace(" ", "")):
        return {"op": ("", m.group(2)), "dim": "3d", "source": None, "radial": True}
    m = OP.search(c)
    one_d = bool(D1.search(c)) and not m
    if not m and not one_d:
        return None
    if one_d:
        km = re.search(r"([+-])k[\w{}()\\]*\^2", c)
        op = ("", km.group(1) if km else "+")
    else:
        op = (m.group(1), m.group(2))
    lhs, eq, rhs = c.partition("=")
    source = None
    if eq:
        r = re.sub(r"^\\boxed\{|^\{", "", rhs)
        if re.match(r"^\\pm\\?delta|^\\mp", r):
            source = 0
        elif re.match(r"^-\\delta|^-J|^-\\rho|^-4\\pi", r):
            source = -1
        elif re.match(r"^\\delta|^J|^\\rho", r):
            source = 1
    # a leading minus multiplies the whole equation by -1: (-∇² + m²)G = δ is (∇² - m²)G = -δ
    if op[0] == "-":
        op = ("", "+" if op[1] == "-" else "-")
        source = -source if source else source
    return {"op": op, "dim": "1d" if one_d else "3d", "source": source, "radial": False}


# The source's sign, as the model decides it: the claim that proves it, and the sign it proves.
SOURCE_RULES = [  # (class, dim, sign, model claim id, why)
    ("helmholtz", "3d", -1, "P11.eq1-2-repaired",
     "e^{ik|x-x'|}/(4π|x-x'|) sends a flux of -1 out of a small sphere, so (∇²+k²)G = -δ"),
    ("screened", "3d", -1, "Core.screened",
     "e^{-k|x-x'|}/(4π|x-x'|) sends a flux of -1 out of a small sphere, so (∇²-k²)G = -δ, i.e. (-∇²+k²)G = +δ"),
    ("helmholtz", "1d", 1, None,
     "sin(k|x|)/(2k) has a slope jump of +1, so the 1D oscillator's Green function takes +δ"),
]


def affidavit_rows() -> list[tuple]:
    """The equations the papers' affidavits record (each .aff's `equation`s, from Lean's export
    bld/usc/affidavits.json), each at its line in the .aff: frozen at the commit the affidavit names, so a mismatch
    there is for the paper's next version."""
    rows = []
    path = U / "bld" / "usc" / "affidavits.json"  # make -C sherlock aff
    for a in json.loads(path.read_text(encoding="utf-8")) if path.exists() else []:
        if not a.get("equations"):
            continue
        aff = U / a["aff"]
        lines = aff.read_text(encoding="utf-8").splitlines() if aff.exists() else []
        for eq in a["equations"]:
            q = str(eq.get("quote") or "")
            line = next((n for n, l in enumerate(lines, 1) if f"equation {eq['id']} " in l), 1)
            rows.append((a["aff"], line, True, q.strip("$"), classify(q.strip("$"))))
    return rows


def match(rows: list[tuple], states: dict[str, str]) -> list[str]:
    """Each document form of the master equation against the model's: compiler-style findings. An affidavit's
    frozen quote is a warning (the next version's affidavit carries the model's form), a living document's an error."""
    found = []
    for f, line, _d, tex, cls in rows:
        nf = normal_form(tex) if cls in ("helmholtz", "screened", "klein-gordon") or D1.search(canon(tex)) else None
        if not nf or nf["source"] is None or "\\delta" not in canon(tex):
            continue
        kind = ({("", "+"): "helmholtz", ("", "-"): "screened"}.get(nf["op"], cls)) if nf["dim"] == "3d" else "helmholtz"
        if cls == "klein-gordon":
            continue  # a wave equation in time: its source sign is a convention of the signature, not this rule's
        where = f"{f.split('#')[0]}:{line or 1}"
        for rc, dim, sign, claim, why in SOURCE_RULES:
            if rc != kind or dim != nf["dim"]:
                continue
            st = states.get(claim, "kernel-verified") if claim else "kernel-verified"
            basis = f" ({claim} [{st}])" if claim else ""
            if not st.startswith("kernel-verified"):
                continue
            if nf["source"] == 0:
                found.append(f"{where}: warning: both signs written for the source; the model's is {'+' if sign > 0 else '-'}δ{basis}: {why}")
            elif nf["source"] != sign:
                frozen = f.endswith(".aff")
                found.append(f"{where}: {'warning' if frozen else 'error'}: " + ("frozen in the affidavit: " if frozen else "") + f"the source's sign is {'+' if nf['source'] > 0 else '-'}δ; the model's is "
                             f"{'+' if sign > 0 else '-'}δ{basis}: {why}" + (f" [{f.split('#')[1]}]" if "#" in f else ""))
    return found


def extract(f: Path) -> list[dict]:
    try:
        r = subprocess.run(["pandoc", "-f", "commonmark_x+sourcepos", "-t", str(WRITER), str(f)],
                           capture_output=True, text=True, encoding="utf-8", timeout=120)
        return json.loads(r.stdout or "[]")
    except (subprocess.TimeoutExpired, json.JSONDecodeError):
        return []


def s(x) -> str:
    return '"' + str(x).replace("\\", "\\\\").replace('"', '\\"').replace("\n", " ") + '"'


CLASS_OF = {"Fishing.Gravity.wave_solves": "helmholtz", "Fishing.Gravity.yukawa_solves": "screened",
            "Fishing.KleinGordon.dispersion": "klein-gordon", "Fishing.KaluzaKlein.kk_reduction": "klein-gordon",
            "Fishing.KaluzaKlein.two_signs": "helmholtz", "Fishing.Kramers.narrower_faster": "kramers-no-friction",
            "Fishing.WKB.cheatsheet_drops_mass": "wkb-no-mass", "Fishing.Cosmology.published_misses": "omega-7-11",
            "Fishing.Networks.lowest_is_zero": "sq-lambda1", "Fishing.Seismic.not_power_law": "gr-power-law",
            "Fishing.Scales.top_scale": "scale-10-26", "Fishing.KleinGordon.kernel_not_mode": "memory-decay"}


OPERATOR = {"helmholtz": ("", "+"), "screened": ("", "-")}


def lean_form_note(tex: str, cls: str) -> str:
    """The Lean statement's operator in the normal form, against its class's (a mismatch is an error)."""
    nf = normal_form(tex)
    if not nf or cls not in OPERATOR:
        return ""
    return " (normal form: the class's operator)" if nf["op"] == OPERATOR[cls] else f" (**ERROR**: normal form {nf['op']}, not {cls}'s)"


def report(lean_out: str) -> int:
    """The document's forms of the master equation beside the Lean's, by class (bld/sherlock/equations.md)."""
    latex = re.findall(r"LATEX (\S+) := (.*)", lean_out)
    data = (OUT / "EquationsData.lean").read_text(encoding="utf-8")
    rows = re.findall(r'\("([^"]+)", (\d+), \w+, "((?:[^"\\]|\\.)*)", "([a-z0-9-]+)"\)', data)
    out = ["# The master equation: the documents beside the Lean (ISS-128)", "",
           "Generated by `make -C sherlock equations`. Each class: the Lean that witnesses it, rendered back to LaTeX",
           "(`#latex`), then every document that writes that form, with its line.", ""]
    for cls in ("helmholtz", "klein-gordon", "screened", "kramers-no-friction", "wkb-no-mass", "omega-7-11",
                "sq-lambda1", "gr-power-law", "scale-10-26", "memory-decay"):
        out += [f"## {cls}", ""]
        out += [f"- Lean `{n}`: ${tex.strip()}$" + lean_form_note(tex, cls) for n, tex in latex if CLASS_OF.get(n) == cls] or ["- Lean: none"]
        out += [""] + [f"- {f}:{ln}: ${tx.replace(chr(92) * 2, chr(92))}$" for f, ln, tx, c in rows if c == cls] + [""]
    (OUT.parent / "equations.md").write_text("\n".join(out), encoding="utf-8", newline="\n")
    print(f"equations report: {len(latex)} Lean statements, {len(rows)} document forms -> {OUT.parent / 'equations.md'}")
    return 0


NORMAL_CASES = [  # (TeX, class, operator, dim, source): the forms that slipped past a pattern once
    (r"(\nabla^2 + k^2)\, G(x, x') = -\delta(x - x') \tag{1}", "helmholtz", ("", "+"), "3d", -1),
    (r"(\nabla^2 + k_\text{seis}^2)\, G_\text{seis}(x, x') = \delta(x - x')", "helmholtz", ("", "+"), "3d", 1),
    (r"(\nabla^2+k_{\mathrm{CEMI}}^2)G=\delta", "helmholtz", ("", "+"), "3d", 1),
    (r"(\nabla^2 + k^2(n))\,G(x, x') = \delta(x - x')", "helmholtz", ("", "+"), "3d", 1),
    (r"\boxed{(\nabla^2 + k^2)\,G = -\delta}", "helmholtz", ("", "+"), "3d", -1),
    (r"(\nabla^2+k^2)G=\pm\delta", "helmholtz", ("", "+"), "3d", 0),
    (r"(\nabla^2 - k^2) G = -\delta", "screened", ("", "-"), "3d", -1),
    (r"(-\nabla^2+m^2)G(\mathbf r)=\delta^{(3)}(\mathbf r)", "screened", ("", "-"), "3d", -1),
    (r"(\partial^2/\partial {x'}^2 + k^2) G = \delta", "", ("", "+"), "1d", 1),
    (r"Gravity.wave'' k r + 2 / r \, Gravity.wave' k r + k ^ 2 \, Gravity.wave k r = 0", "", ("", "+"), "3d", None),
    (r"Gravity.yukawa'' k r + 2 / r \, Gravity.yukawa' k r - k ^ 2 \, Gravity.yukawa k r = 0", "", ("", "-"), "3d", None),
]


def check() -> int:
    """The normal form on the cases above, and the match's verdict on a wrong and a right sign."""
    failed = 0
    for tex, cls, op, dim, source in NORMAL_CASES:
        nf = normal_form(tex) or {}
        good = classify(tex) == cls and nf.get("op") == op and nf.get("dim") == dim and nf.get("source") == source
        print(("ok   " if good else "FAIL ") + f"{tex[:60]} -> {classify(tex) or '-'} {nf}")
        failed += not good
    st = {"P11.eq1-2-repaired": "kernel-verified"}
    wrong = match([("x.md", 3, True, r"(\nabla^2+k^2)G=\delta", "helmholtz")], st)
    right = match([("x.md", 3, True, r"(\nabla^2+k^2)G=-\delta", "helmholtz")], st)
    unproved = match([("x.md", 3, True, r"(\nabla^2+k^2)G=\delta", "helmholtz")], {"P11.eq1-2-repaired": "open"})
    frozen = match([("paper/soma/x/x.aff", 7, True, r"(\nabla^2+k^2)G=\delta", "helmholtz")], st)
    for good, what in ((len(wrong) == 1 and "x.md:3: error" in wrong[0], "+δ in 3D: an error"), (right == [], "-δ in 3D: none"),
                       (unproved == [], "no rule while the model's claim is not kernel-verified"),
                       (len(frozen) == 1 and ": warning: frozen in the affidavit" in frozen[0], "an affidavit's frozen quote: a warning")):
        print(("ok   " if good else "FAIL ") + what)
        failed += not good
    print("equations check: PASS" if not failed else f"equations check: {failed} FAILED")
    return 1 if failed else 0


CITED: set[str] = set()  # registry places that cite TTLib ('{{Eq id}}'), resolved for the census, not copies


def resolve(tex: str, where: str) -> str:
    m = re.match(r"^\{\{\s*Eq\s+([\w.-]+)(?:\s*\|?\s*case\s*=\s*([\w-]+))?\s*\}\}$", str(tex).strip())
    if not m or not TTLIB.exists():
        return tex
    CITED.add(where)
    e = {x["id"]: x for x in json.loads(TTLIB.read_text(encoding="utf-8"))}.get(m.group(1))
    if not e:
        return tex
    return next((c["tex"] for c in e["cases"] if c["id"] == m.group(2)), e["tex"]) if m.group(2) else e["tex"]


def gather() -> list[tuple]:
    rows = []
    for f in sources():
        for e in extract(f):
            if e.get("display") or classify(e["tex"]):
                rows.append((f.relative_to(U).as_posix(), e.get("line", 0), bool(e.get("display")), e["tex"], classify(e["tex"])))
    for p in sorted((U / "registry" / "levels").glob("*.yaml")):
        y = yaml.safe_load(p.read_text(encoding="utf-8")) or {}
        for key, tex in (("equation", y.get("equation")), ("equation_setting", (y.get("atlas_rows") or {}).get("equation_setting"))):
            if tex:
                where = p.relative_to(U).as_posix() + "#" + key
                tex = resolve(tex, where)
                rows.append((where, 0, True, tex, classify(tex)))
    return rows


TTLIB = U / "TTLib" / "data" / "equations.json"
EQ_MACRO = re.compile(r"\{\{\s*Eq\s+([\w.-]+)(.*?)\}\}", re.S)


def same(tex: str) -> str:
    """The comparison form: canon, with \\tfrac and \\dfrac as \\frac and the font of bold vectors dropped."""
    t = re.sub(r"\\(tag|label)\{[^}]*\}", "", canon(tex)).replace("\\tfrac", "\\frac").replace("\\dfrac", "\\frac")
    t = re.sub(r"\\(mathbf|boldsymbol|bm)\{(\w)\}", r"\2", t)
    t = re.sub(r"\\frac(\d)(\d)", r"\\frac{\1}{\2}", t).replace("^{\\top}", "^\\top")
    return t.rstrip(".,;")


def ttlib(rows: list[tuple]) -> int:
    """TTLib against the documents (ISS-141): the copies of its equations written out, the overrides of its
    default text against the symbols, and the census of the equations written in two or more files."""
    if not TTLIB.exists():
        print(f"equations ttlib: {TTLIB.relative_to(U).as_posix()} is missing; run `make ttlib`")
        return 1
    cat = json.loads(TTLIB.read_text(encoding="utf-8"))
    known = {}
    for e in cat:
        known[same(e["tex"])] = e["id"]
        for c in e["cases"]:
            known[same(c["tex"])] = f'{e["id"]} | case={c["id"]}'
    found, census = [], {}
    for a, line, display, tex, _ in rows:
        if a in CITED:
            continue
        k = same(tex)
        if k in known:
            found.append(f"{a}:{line}: warning: TTLib has this equation: cite it with {{{{Eq {known[k]}}}}}")
        elif display and len(k) > 6:
            census.setdefault(k, (tex, set()))[1].add(a.split("#")[0])
    by_id = {e["id"]: e for e in cat}
    for f in sources():
        text = f.read_text(encoding="utf-8")
        for m in EQ_MACRO.finditer(text):
            line = text.count("\n", 0, m.start()) + 1
            e = by_id.get(m.group(1))
            where = re.search(r'where\s*=\s*"([^"]*)"', m.group(2) or "")
            if not e:
                found.append(f"{f.relative_to(U).as_posix()}:{line}: error: no equation `{m.group(1)}` in TTLib")
            elif where:
                own = same(where.group(1))
                missing = [s["tex"] for s in e["symbols"] if same(s["tex"]) not in own]
                if missing:
                    found.append(f"{f.relative_to(U).as_posix()}:{line}: warning: the own text for {e['id']} leaves out "
                                 + ", ".join(f"${x}$" for x in missing) + f" (the default: {e['where']})")
    shared = sorted(((len(fs), tex, sorted(fs)) for tex, fs in census.values() if len(fs) > 1), key=lambda x: (-x[0], x[1]))
    lines = ["# Equations written in two or more files, not yet in TTLib (sherlock/equations.py ttlib)", "",
             "Each is a candidate for one TTLib entry (ISS-141): the author chooses the form and the text.", ""]
    lines += [f"- {n} files: ${tex}$ ({', '.join(fs)})" for n, tex, fs in shared]
    (OUT.parent / "equations-census.md").write_text("\n".join(lines) + "\n", encoding="utf-8", newline="\n")
    out = OUT.parent / "equations-ttlib.txt"
    out.write_text("\n".join(found) + ("\n" if found else ""), encoding="utf-8", newline="\n")
    for x in found:
        print(x)
    errors = sum(": error:" in x for x in found)
    print(f"equations ttlib: {len(cat)} in TTLib; {errors} errors, {len(found) - errors} warnings -> "
          f"{out.relative_to(U).as_posix()}; {len(shared)} shared equations not yet in TTLib -> "
          f"{(OUT.parent / 'equations-census.md').relative_to(U).as_posix()}")
    return 1 if errors else 0


def main() -> int:
    sys.stdout.reconfigure(encoding="utf-8")
    if len(sys.argv) > 1 and sys.argv[1] == "report":
        return report(sys.stdin.read())
    if len(sys.argv) > 1 and sys.argv[1] == "check":
        return check()
    rows = gather()
    if len(sys.argv) > 1 and sys.argv[1] == "ttlib":
        return ttlib(rows)
    if len(sys.argv) > 1 and sys.argv[1] == "match":
        model = U / "bld" / "usc" / "model.json"
        states = {c["id"]: c.get("state", "") for c in json.loads(model.read_text(encoding="utf-8"))["claims"]} if model.exists() else {}
        found = match(rows + affidavit_rows(), states)
        out = OUT.parent / "equations-match.txt"
        out.write_text("\n".join(found) + ("\n" if found else ""), encoding="utf-8", newline="\n")
        for x in found:
            print(x)
        errors = sum(": error:" in x for x in found)
        print(f"equations match: {errors} errors, {len(found) - errors} warnings -> {out.relative_to(U).as_posix()}")
        return 1 if errors else 0
    L = ["/-! Generated by sherlock/equations.py: the programme's equations (ISS-128). -/", "", "namespace EquationsData", "",
         "/-- (file, line, display, TeX, the master equation's class or \"\"). -/",
         "def all : List (String × Nat × Bool × String × String) := ["]
    L.append(",\n".join(f"  ({s(a)}, {b}, {'true' if c else 'false'}, {s(d[:300])}, {s(e)})" for a, b, c, d, e in rows))
    L += ["]", "", "end EquationsData", ""]
    OUT.mkdir(parents=True, exist_ok=True)
    (OUT / "EquationsData.lean").write_text("\n".join(L), encoding="utf-8", newline="\n")
    cls = {}
    for a, b, c, d, e in rows:
        if e:
            cls.setdefault(e, set()).add(a.split("#")[0])
    print(f"equations: {len(rows)} ({sum(1 for r in rows if r[2])} display) in {len({r[0].split('#')[0] for r in rows})} sources")
    for k, v in sorted(cls.items()):
        print(f"  {k}: {sum(1 for r in rows if r[4] == k)} in {len(v)} files")
    return 0


if __name__ == "__main__":
    sys.exit(main())
