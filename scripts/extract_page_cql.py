#!/usr/bin/env python3
"""Extract the fenced CQL examples from the IG pages into CQL libraries that can be validated.

Requires Python 3.8+ (standard library only).

Each ```cql block in input/pages/*.md is classified:
  - library:   the block declares its own `library`; it is written as a library on its own
  - fragment:  the block contains only declarations (using, include, codesystem, valueset, code,
               concept, parameter, context, define); fragments from one page are merged into one
               harness library per page, with declarations de-duplicated and duplicate define
               names suffixed
  - skipped:   anything else (bare expressions, elided code with "..." or "…", ELM, grammar);
               reported, not written

A block can be excluded explicitly by putting the comment `// cql-check: skip` in the block, or by
preceding the fence with the HTML comment `<!-- cql-check: skip -->`.

The output libraries go to OUT_DIR (default: temp/page-cql). Validate them with the CQL tooling
(for example the vscode-cql extension, the cql-mcp cql_validate tool, or the CQL translator CLI)
with input/cql on the library path, so the includes resolve to the IG's libraries.

Usage:
  python scripts/extract_page_cql.py [--root DIR] [--out OUT_DIR] [--report]
"""

import argparse
import re
import sys
from pathlib import Path

FENCE_OPEN = re.compile(r"^(\s*)```cql\s*$")
FENCE_CLOSE = re.compile(r"^\s*```\s*$")
SKIP_MARK = "cql-check: skip"
DECL_START = re.compile(
    r"^(using|include|codesystem|valueset|code|concept|parameter|context|define"
    r"|private|public)\b"
)
HEADER_KINDS = ("using", "include", "codesystem", "valueset", "code", "concept", "parameter")
IG_LIBRARIES = {
    "FHIRCommon": "3.0.0", "PatientCommon": "3.0.0", "EncounterCommon": "3.0.0",
    "ConditionCommon": "3.0.0", "ObservationCommon": "3.0.0", "ServiceCommon": "3.0.0",
    "MedicationCommon": "3.0.0", "ClaimCommon": "3.0.0", "ClaimElements": "3.0.0",
}
ELIDED = re.compile(r"(^|[^.])\.\.\.([^.]|$)|…")


def blocks(md_path):
    """Yield (line_number, text, skip_marked) for each ```cql block in a page."""
    lines = md_path.read_text(encoding="utf-8").splitlines()
    i = 0
    while i < len(lines):
        m = FENCE_OPEN.match(lines[i])
        if not m:
            i += 1
            continue
        indent = len(m.group(1))
        start = i + 1
        prev = lines[i - 1] if i > 0 else ""
        j = start
        while j < len(lines) and not FENCE_CLOSE.match(lines[j]):
            j += 1
        body = [ln[indent:] if ln[:indent].strip() == "" else ln for ln in lines[start:j]]
        text = "\n".join(body).strip("\n")
        yield start, text, SKIP_MARK in prev or SKIP_MARK in text
        i = j + 1


def strip_comments(text):
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return "\n".join(re.sub(r"//.*$", "", ln) for ln in text.splitlines())


def statements(text):
    """Split a fragment into top-level statements (a statement starts at column 0 with a keyword)."""
    out, cur = [], []
    pending_comment = []
    for ln in text.splitlines():
        stripped = strip_comments(ln).strip()
        starts = DECL_START.match(ln) is not None
        if cur and ln.startswith(("/*", "//")):
            # a comment at column 0 belongs to the next statement
            out.append("\n".join(cur))
            cur = []
            pending_comment = [ln]
            continue
        if starts:
            if cur:
                out.append("\n".join(cur))
            cur = pending_comment + [ln]
            pending_comment = []
        elif not cur and (ln.strip().startswith(("/*", "*", "//", "@")) or ln.strip() == ""):
            pending_comment.append(ln)
        elif not cur and stripped:
            return None  # code before any declaration: not a fragment
        else:
            cur.append(ln)
    if cur:
        out.append("\n".join(cur))
    return out


def classify(text):
    code = strip_comments(text)
    if not code.strip():
        return "skipped", "empty or comments only"
    if ELIDED.search(code):
        return "skipped", "elided code"
    first = next(ln for ln in code.splitlines() if ln.strip())
    if re.match(r"^\s*library\b", first):
        return "library", None
    stmts = statements(text)
    if stmts is None:
        return "skipped", "not a declaration block"
    return "fragment", stmts


def kind_of(stmt):
    code = strip_comments(stmt).strip()
    word = code.split(None, 1)[0] if code else ""
    if word in ("private", "public"):
        word = code.split(None, 2)[1]
    return word


def define_name(stmt):
    m = re.search(r"\bdefine\s+(?:fluent\s+)?(function\s+)?(\"[^\"]+\"|\w+)", stmt)
    return (bool(m.group(1)), m.group(2)) if m else (False, None)


def harness(page_stem, frags):
    header, seen_header, body, names = [], set(), [], {}
    context_seen = False
    for line, stmts in frags:
        body.append(f"// from line {line}")
        for s in stmts:
            k = kind_of(s)
            if k in HEADER_KINDS:
                key = re.sub(r"\s+", " ", strip_comments(s)).strip()
                if key not in seen_header:
                    seen_header.add(key)
                    header.append(s)
            elif k == "context":
                if not context_seen:
                    context_seen = True
            else:
                is_fn, name = define_name(s)
                if name and not is_fn:
                    n = names.get(name, 0) + 1
                    names[name] = n
                    if n > 1:
                        bare = name.strip('"')
                        s = s.replace(name, f'"{bare} ({n})"', 1)
                body.append(s)
    name = "Page" + "".join(p.capitalize() for p in re.split(r"[^A-Za-z0-9]+", page_stem) if p)
    usings = [h for h in header if kind_of(h) == "using"]
    if not usings:
        usings = ["using FHIR version '4.0.1'"]
    rest = [h for h in header if kind_of(h) != "using"]
    included = set()
    for h in rest:
        m = re.match(r"\s*include\s+(?:[\w.]+\.)?(\w+)\b", strip_comments(h))
        if m:
            included.add(m.group(1))
    if "FHIRHelpers" not in included:
        rest.insert(0, "include hl7.fhir.uv.cql.FHIRHelpers version '4.0.2' called FHIRHelpers")
    if not included & set(IG_LIBRARIES):
        # the page's fragments assume the IG's libraries; include them all
        rest[1:1] = [f"include hl7.fhir.uv.cql.{lib} version '{ver}' called {lib}"
                     for lib, ver in IG_LIBRARIES.items()]
    all_text = "\n".join(header + body)
    # Pages use illustrative value sets without declaring them; declare a stub for each retrieve
    # terminology reference that the page doesn't declare, so the rest of the logic is checked.
    declared = set(re.findall(r'^\s*(?:valueset|code|concept)\s+("[^"]+")', "\n".join(header), re.M))
    for vs in sorted(set(re.findall(r'\[\s*\w+(?:\.\w+)?\s*:\s*(?:\w+\s+in\s+)?("[^"]+")\s*\]', "\n".join(body)))):
        if vs not in declared:
            slug = re.sub(r"[^a-z0-9]+", "-", vs.strip('"').lower()).strip("-")
            rest.append(f"valueset {vs}: 'http://example.org/fhir/ValueSet/{slug}' // stub")
            declared.add(vs)
    body_text = "\n".join(body)
    defined = set(re.findall(r'define\s+(?:fluent\s+)?(?:function\s+)?("[^"]+")', body_text))
    for vs in sorted(set(re.findall(r'\bin\s+("[^"]+")', body_text)) - declared - defined):
        slug = re.sub(r"[^a-z0-9]+", "-", vs.strip('"').lower()).strip("-")
        rest.append(f"valueset {vs}: 'http://example.org/fhir/ValueSet/{slug}' // stub")
        declared.add(vs)
    codes = sorted(set(re.findall(r'~\s+("[^"]+")', body_text)) - declared - defined)
    if codes:
        rest.append("codesystem \"Stub Codes\": 'http://example.org/fhir/CodeSystem/stub' // stub")
        for c in codes:
            slug = re.sub(r"[^a-z0-9]+", "-", c.strip('"').lower()).strip("-")
            rest.append(f"code {c}: '{slug}' from \"Stub Codes\" // stub")
    if '"Measurement Period"' in all_text and not re.search(r'parameter\s+"Measurement Period"', all_text):
        rest.append('parameter "Measurement Period" Interval<DateTime>')
    parts = [f"library {name}", ""] + usings + [""] + rest + ["", "context Patient", ""] + body
    return name, "\n".join(parts) + "\n"


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--root", default=".")
    ap.add_argument("--out", default="temp/page-cql")
    ap.add_argument("--report", action="store_true")
    args = ap.parse_args()
    root = Path(args.root)
    out = root / args.out
    out.mkdir(parents=True, exist_ok=True)
    totals = {"library": 0, "fragment": 0, "skipped": 0}
    for md in sorted((root / "input" / "pages").glob("*.md")):
        frags = []
        for line, text, marked in blocks(md):
            if marked:
                totals["skipped"] += 1
                if args.report:
                    print(f"{md.name}:{line}: skipped (marked)")
                continue
            kind, detail = classify(text)
            totals[kind] += 1
            if kind == "library":
                lib = re.search(r"^\s*library\s+(\"[^\"]+\"|\w+)", strip_comments(text), re.M).group(1).strip('"')
                (out / f"{md.stem}-L{line}-{lib}.cql").write_text(text + "\n", encoding="utf-8")
            elif kind == "fragment":
                frags.append((line, detail))
            elif args.report:
                print(f"{md.name}:{line}: skipped ({detail})")
        if frags:
            name, text = harness(md.stem, frags)
            (out / f"{name}.cql").write_text(text, encoding="utf-8")
    print(f"libraries: {totals['library']}, fragments: {totals['fragment']}, skipped: {totals['skipped']}; written to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
