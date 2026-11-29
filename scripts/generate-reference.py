"""Generates input/pages/reference.md, the Library and Declaration Reference page.

Run from the repository root:  python scripts/generate-reference.py

The page lists the shared libraries published by this implementation guide, the test libraries, and
an alphabetical index of the public declarations of the shared libraries, with links to the guide
topics where each declaration is discussed. Regenerate the page whenever a library or a patterns
page changes.
"""
import json
import os
import re
from collections import OrderedDict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CQL = os.path.join(ROOT, 'input', 'cql')
RES = os.path.join(ROOT, 'input', 'resources')
PAGES = os.path.join(ROOT, 'input', 'pages')
OUT = os.path.join(PAGES, 'reference.md')

# Shared libraries, in the order of the CQL Artifacts menu, with their home patterns pages
SHARED = OrderedDict([
    ('FHIRHelpers', []),
    ('FHIRCommon', ['patterns.md']),
    ('PatientCommon', ['patterns-patient.md']),
    ('EncounterCommon', ['patterns-encounter.md']),
    ('ConditionCommon', ['patterns-condition.md']),
    ('ObservationCommon', ['patterns-observation.md']),
    ('ServiceCommon', ['patterns-service.md']),
    ('MedicationCommon', ['patterns-medications.md']),
    ('ClaimCommon', ['patterns-claims.md']),
    ('ClaimElements', ['patterns-claims.md']),
])

# Pages scanned for discussion of declarations
DISCUSSION_PAGES = OrderedDict([
    ('using-cql.md', 'Using CQL'),
    ('patterns.md', 'Patterns'),
    ('patterns-patient.md', 'Patient Patterns'),
    ('patterns-encounter.md', 'Encounter Patterns'),
    ('patterns-condition.md', 'Condition and Allergy Patterns'),
    ('patterns-observation.md', 'Observation Patterns'),
    ('patterns-service.md', 'Service and Device Patterns'),
    ('patterns-medications.md', 'Medication Patterns'),
    ('patterns-claims.md', 'Claim Patterns'),
    ('conventions.md', 'Conventions'),
])

MAX_LISTED_OVERLOADS = 3
MAX_DISCUSSED = 4


def read(path):
    with open(path, encoding='utf-8') as f:
        return f.read()


def library_info(name):
    text = read(os.path.join(CQL, name + '.cql'))
    m = re.search(r"^library\s+(\w+)\s+version\s+'([^']+)'", text, re.M)
    version = m.group(2) if m else ''
    res = json.loads(read(os.path.join(RES, 'Library-' + name + '.json')))
    return text, version, res.get('description', '').strip()


def tag(comment, name):
    """Returns the text of the given @tag in a block comment, with lines joined"""
    m = re.search(r'@' + name + r':(.*?)(?=\n\s*@\w+:|\Z)', comment, re.S)
    if not m:
        return None
    return ' '.join(line.strip() for line in m.group(1).strip().splitlines() if line.strip())


def split_top(s, sep=','):
    parts, depth, cur = [], 0, ''
    for ch in s:
        if ch in '<({':
            depth += 1
        elif ch in '>)}':
            depth -= 1
        if ch == sep and depth == 0:
            parts.append(cur)
            cur = ''
        else:
            cur += ch
    if cur.strip():
        parts.append(cur)
    return parts


def param_type(param):
    param = param.strip()
    m = re.match(r'("[^"]+"|\w+)\s+(.*)$', param, re.S)
    t = re.sub(r'\s+', ' ', m.group(2)).strip() if m else param
    # Abbreviate very long types (such as the choice of all FHIR types in FHIRHelpers.ToValue)
    if len(t) > 120:
        i = min(t.index(c) for c in '<{' if c in t)
        t = t[:i] + ('<…>' if t[i] == '<' else '{ … }')
    return t


def matching_paren(text, start):
    depth = 0
    for i in range(start, len(text)):
        if text[i] == '(':
            depth += 1
        elif text[i] == ')':
            depth -= 1
            if depth == 0:
                return i
    return -1


def parse(library, text):
    """Returns the public declarations of the library as dicts"""
    decls = []
    # Locate each top-level statement with the block comment that immediately precedes it
    stmt = re.compile(
        r'^(codesystem|valueset|code|concept|parameter|define)\b', re.M)
    for m in stmt.finditer(text):
        start = m.start()
        line = text.count('\n', 0, start) + 1
        before = text[:start].rstrip()
        comment = ''
        if before.endswith('*/'):
            cstart = before.rfind('/*')
            comment = before[cstart + 2:-2]
        rest = text[start:]
        first = rest.split('\n', 1)[0]
        kw = m.group(1)
        d = {'library': library, 'line': line, 'description': tag(comment, 'description') if comment else None}
        if kw in ('codesystem', 'valueset'):
            mm = re.match(r'\w+\s+(?:(public|private)\s+)?"([^"]+)"\s*:\s*\'([^\']+)\'', first)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Code system' if kw == 'codesystem' else 'Value set', name=mm.group(2),
                     display='"%s"' % mm.group(2), url=mm.group(3))
        elif kw == 'code':
            mm = re.match(r'code\s+(?:(public|private)\s+)?"([^"]+)"\s*:\s*\'([^\']+)\'\s+from\s+"([^"]+)"', first)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Code', name=mm.group(2), display='"%s"' % mm.group(2), code=mm.group(3),
                     system=mm.group(4))
        elif kw == 'concept':
            mm = re.match(r'concept\s+(?:(public|private)\s+)?"([^"]+)"', first)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Concept', name=mm.group(2), display='"%s"' % mm.group(2))
        elif kw == 'parameter':
            mm = re.match(r'parameter\s+(?:(public|private)\s+)?("([^"]+)"|(\w+))\s*([^\n]*)', first)
            if not mm or mm.group(1) == 'private':
                continue
            name = mm.group(3) or mm.group(4)
            ptype = re.sub(r'\s+default\b.*$', '', mm.group(5)).strip()
            d.update(kind='Parameter', name=name, display=mm.group(2), type=ptype)
        else:
            mm = re.match(r'define\s+((?:(?:public|private|fluent)\s+)*)function\s+("([^"]+)"|(\w+))\s*\(', rest)
            if mm:
                mods = mm.group(1).split()
                if 'private' in mods:
                    continue
                name = mm.group(3) or mm.group(4)
                open_paren = mm.end() - 1
                close = matching_paren(rest, open_paren)
                params = [param_type(p) for p in split_top(rest[open_paren + 1:close])]
                shown = mm.group(2)
                d.update(kind='Fluent function' if 'fluent' in mods else 'Function', name=name,
                         display='%s(%s)' % (shown, ', '.join(params)))
            else:
                mm = re.match(r'define\s+(?:(public|private)\s+)?("([^"]+)"|(\w+))\s*:', rest)
                if not mm or mm.group(1) == 'private':
                    continue
                name = mm.group(3) or mm.group(4)
                d.update(kind='Expression', name=name, display=mm.group(2))
        decls.append(d)
    return decls


def summary(d):
    """Returns the description of a declaration, or an italic summary when it has none"""
    if d.get('description'):
        return d['description']
    k = d['kind']
    if k == 'Code system':
        return '_Code system `%s`._' % d['url']
    if k == 'Value set':
        return '_Value set `%s`._' % d['url']
    if k == 'Code':
        return '_Code `%s` from “%s”._' % (d['code'], d['system'])
    if k == 'Parameter':
        return '_Parameter of type `%s`._' % d['type'] if d.get('type') else '_Parameter._'
    m = re.match(r'To([A-Z]\w*)$', d['name'])
    if d['library'] == 'FHIRHelpers' and m:
        return '_Converts the given FHIR value to a CQL %s._' % m.group(1)
    return ''


def slug(text):
    s = re.sub(r'[^\w\s-]', '', text.lower())
    return re.sub(r'\s+', '-', s.strip())


def page_sections(page):
    """Returns the sections of a page as (anchor, heading, text) tuples"""
    lines = read(os.path.join(PAGES, page)).splitlines()
    sections, cur = [], None
    for i, line in enumerate(lines):
        h = re.match(r'^(#{2,5})\s+(.*?)\s*$', line)
        if h:
            heading = re.sub(r'\{:.*?\}', '', h.group(2)).strip()
            anchor = None
            if i + 1 < len(lines):
                a = re.match(r'^\{:\s*#([\w-]+)\s*\}', lines[i + 1].strip())
                if a:
                    anchor = a.group(1)
            cur = [anchor or slug(heading), heading, []]
            sections.append(cur)
        elif cur is not None:
            cur[2].append(line)
    return [(a, h, '\n'.join(t)) for a, h, t in sections]


SECTIONS = {p: page_sections(p) for p in DISCUSSION_PAGES}


def mentions(d, text):
    name = re.escape(d['name'])
    if d['kind'] in ('Function', 'Fluent function'):
        # name( in a code span or code block, not preceded by an identifier character or a quote
        return re.search(r'(?<![\w"])' + name + r'\(', text) is not None
    return re.search(r'"' + name + r'"', text) is not None


def discussed_in(d):
    lib = d['library']
    homes = SHARED[lib]
    found = []
    for page, title in DISCUSSION_PAGES.items():
        for anchor, heading, text in SECTIONS[page]:
            # A mention counts on the library's home page, or in a section that names the library
            if page not in homes and not re.search(r'\b' + lib + r'\b', text):
                continue
            if mentions(d, text):
                found.append('[%s: %s](%s#%s)' % (title, heading, page[:-3] + '.html', anchor))
    return found


def cell(s):
    return s.replace('|', '\\|').replace('\n', ' ')


def main():
    libs = []
    decls = []
    for name in SHARED:
        text, version, description = library_info(name)
        libs.append((name, version, description))
        decls.extend(parse(name, text))

    # Group overloads by library, kind, and name
    groups = OrderedDict()
    for d in decls:
        key = (d['name'].lower(), d['name'], d['kind'], d['library'])
        groups.setdefault(key, []).append(d)

    rows = []
    for key in sorted(groups, key=lambda k: (k[0].lstrip('_'), k[1], k[3], k[2])):
        group = groups[key]
        first = group[0]
        link = 'Library-%s.html' % first['library']
        if len(group) <= MAX_LISTED_OVERLOADS:
            decl_cell = '<br>'.join('[`%s`](%s)' % (cell(g['display']), link) for g in group)
        else:
            decl_cell = '[`%s`](%s) (%d overloads)' % (cell(first['display']), link, len(group))
        descs = []
        for g in group:
            s = summary(g)
            if s and s not in descs:
                descs.append(s)
        discussed = []
        for g in group:
            for x in discussed_in(g):
                if x not in discussed:
                    discussed.append(x)
        if len(discussed) > MAX_DISCUSSED:
            discussed = discussed[:MAX_DISCUSSED]
        letter = key[0].lstrip('_')[0].upper()
        rows.append((letter, '| %s | %s | [%s](Library-%s.html) | %s | %s |' % (
            decl_cell, first['kind'], first['library'], first['library'],
            cell('<br>'.join(descs)), '<br>'.join(discussed))))

    tests = sorted(f[len('Library-'):-len('.json')] for f in os.listdir(RES)
                   if f.startswith('Library-') and f.endswith('Tests.json'))

    out = []
    out.append('<!-- Generated by scripts/generate-reference.py. Do not edit this file directly. -->')
    out.append('')
    out.append('This topic is a reference to the libraries published by this implementation guide, and to the '
               'declarations they define. For a description of how the libraries are organized, see the '
               '[Patterns](patterns.html) topic.')
    out.append('')
    out.append('* [Shared Library Index](#shared-library-index)')
    out.append('* [Test Library Index](#test-library-index)')
    out.append('* [Declaration Index](#declaration-index)')
    out.append('')
    out.append('### Shared Library Index')
    out.append('{: #shared-library-index}')
    out.append('')
    out.append('The following shared libraries are published by this implementation guide, and are available in '
               'its package (`hl7.fhir.uv.cql`) for use by other artifacts. Note that the FHIR ModelInfo is '
               'described in the [FHIR ModelInfo](fhir-modelinfo.html) topic.')
    out.append('')
    out.append('|Library|Version|Summary|Discussed in|')
    out.append('|---|---|---|---|')
    for name, version, description in libs:
        homes = ', '.join('[%s](%s.html)' % (DISCUSSION_PAGES[p], p[:-3]) for p in SHARED[name])
        out.append('|[%s](Library-%s.html)|%s|%s|%s|' % (name, name, version, cell(description), homes))
    out.append('{: .grid}')
    out.append('')
    out.append('### Test Library Index')
    out.append('{: #test-library-index}')
    out.append('')
    out.append('Each shared library has a test library that exercises its declarations against the test data '
               'provided with this implementation guide:')
    out.append('')
    out.append('|Test Library|Tests|')
    out.append('|---|---|')
    for t in tests:
        lib = t[:-len('Tests')]
        out.append('|[%s](Library-%s.html)|[%s](Library-%s.html)|' % (t, t, lib, lib))
    out.append('{: .grid}')
    out.append('')
    out.append('### Declaration Index')
    out.append('{: #declaration-index}')
    out.append('')
    out.append('The following index lists the public declarations (code systems, value sets, codes, parameters, '
               'expressions, and functions) of the shared libraries, alphabetically across all libraries. '
               'Function overloads are listed by signature, and where a function has more than %d overloads, only '
               'the first is shown. The Description column gives the `@description` of the declaration, or an '
               'italic summary where the declaration has none. The Discussed in column links to the topics of '
               'this implementation guide that discuss the declaration.' % MAX_LISTED_OVERLOADS)
    out.append('')
    letters = sorted(set(r[0] for r in rows))
    out.append(' \\| '.join('[%s](#declarations-%s)' % (l, l.lower()) for l in letters))
    for l in letters:
        out.append('')
        out.append('#### %s' % l)
        out.append('{: #declarations-%s}' % l.lower())
        out.append('')
        out.append('|Declaration|Kind|Library|Description|Discussed in|')
        out.append('|---|---|---|---|---|')
        out.extend(r[1] for r in rows if r[0] == l)
        out.append('{: .grid}')
    out.append('')
    with open(OUT, 'w', encoding='utf-8', newline='\n') as f:
        f.write('\n'.join(out))
    print('wrote %s: %d libraries, %d declarations, %d rows' % (OUT, len(libs), len(decls), len(rows)))


if __name__ == '__main__':
    main()
