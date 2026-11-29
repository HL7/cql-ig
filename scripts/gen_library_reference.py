#!/usr/bin/env python3
"""Generate a Library and Declaration Reference page for the CQL libraries of a FHIR content IG.

Requires Python 3.8+ (standard library only). Deterministic: the same configuration, CQL sources and
pages always produce the same page.

The page has, in this order:
  1. Shared Library Index: library, version, (source), summary, discussed in
  2. Test Library Index (when the configuration lists test libraries)
  3. Declaration Index: the public declarations of the shared libraries (code systems, value sets,
     codes, concepts, parameters, expressions and functions), alphabetically across all libraries,
     one table per letter, with overloads grouped and links to the IG topics that discuss each one

Usage:
  python gen_library_reference.py CONFIG.json            write the page
  python gen_library_reference.py CONFIG.json --check    exit 1 if the page is missing or out of date
  python gen_library_reference.py --init [--root DIR]    print a starter configuration, discovered
                                                         from the IG's CQL, Library resources and
                                                         sushi-config.yaml pages

Options:
  --root DIR     IG root; relative paths in the configuration resolve against it (default: the
                 directory that contains CONFIG.json, or the current directory for --init)
  --report       also print declarations without an @description and libraries without pages

Configuration (JSON; every key except "libraries" is optional):
  {
    "output": "input/pages/reference.md",
    "cqlDir": "input/cql",
    "resourceDirs": ["input/resources", "input/examples"],
    "pagesDir": "input/pages",
    "packageId": "hl7.fhir.uv.cql",
    "intro": "Markdown that replaces the default introduction",
    "mark": "new-content",                 kramdown class added to every generated block
    "maxListedOverloads": 3,               more overloads than this show the first plus a count
    "maxDiscussed": 4,                     at most this many Discussed-in links per row
    "abbreviateTypesOver": 120,            longer parameter types are shortened to Choice<…> etc.
    "generatedBy": "scripts/... ",         named in the do-not-edit comment
    "discussionPages": [ {"file": "patterns.md", "title": "Patterns"} ],
    "libraries": [ {
        "name": "FHIRCommon",
        "cql": "input/cql/FHIRCommon.cql",                 default: <cqlDir>/<name>.cql
        "resource": "input/resources/Library-FHIRCommon.json",   default: found in resourceDirs
        "link": "Library-FHIRCommon.html",                 default: Library-<name>.html
        "declarationLink": "https://github.com/o/r/blob/v1.0.0/input/cql/FHIRCommon.cql#L{line}",
                                                          default: the library link
        "version": "...", "summary": "...",               default: from the CQL and the Library
        "source": "Markdown for a Source column",          the column appears if any library has one
        "pages": ["patterns.md"],                          the library's home topics
        "conversionLibrary": true                          italic summary for undocumented To<X>
    } ],
    "testLibraries": [ {"name": "FHIRCommonTests", "tests": "FHIRCommon", "link": "..."} ]
  }
"""
import argparse
import json
import os
import re
import sys
from collections import OrderedDict

DEFAULT_INTRO = ('This topic is a reference to the libraries published by this implementation guide, '
                 'and to the declarations they define.')

KIND_ORDER = ['Code system', 'Value set', 'Code', 'Concept', 'Parameter', 'Expression', 'Function',
              'Fluent function']


def fail(msg):
    print('error: ' + msg, file=sys.stderr)
    sys.exit(2)


def read(path):
    with open(path, encoding='utf-8-sig') as f:
        return f.read()


# ---------------------------------------------------------------------------------------------------
# CQL parsing

def mask_comments_and_strings(text):
    """Returns text with comment and string contents replaced by spaces (newlines kept), so that
    statement keywords inside comments or strings are not matched, and offsets are unchanged"""
    out = list(text)
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            for k in range(i, j):
                if out[k] != '\n':
                    out[k] = ' '
            i = j
        elif text.startswith('//', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            for k in range(i, j):
                out[k] = ' '
            i = j
        elif c in '\'"`':
            j = i + 1
            while j < n and text[j] != c:
                j += 2 if text[j] == '\\' else 1
            # keep the quotes and the content of identifiers ("..."), blank string literals ('...')
            if c == "'":
                for k in range(i + 1, min(j, n)):
                    if out[k] != '\n':
                        out[k] = ' '
            i = j + 1
        else:
            i += 1
    return ''.join(out)


def tag(comment, name):
    """Returns the text of the given @tag in a block comment, with lines joined"""
    m = re.search(r'@' + name + r':(.*?)(?=\n\s*@\w+:|\Z)', comment, re.S)
    if not m:
        return None
    text = ' '.join(line.strip().lstrip('*').strip() for line in m.group(1).strip().splitlines())
    return re.sub(r'\s+', ' ', text).strip() or None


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


def param_type(param, limit):
    param = param.strip()
    m = re.match(r'("[^"]+"|\w+)\s+(.*)$', param, re.S)
    t = re.sub(r'\s+', ' ', m.group(2)).strip() if m else param
    if limit and len(t) > limit:
        marks = [t.index(c) for c in '<{' if c in t]
        if marks:
            i = min(marks)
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


ACCESS = r'(?:(public|private)\s+)?'


def parse_cql(text, library, type_limit=120):
    """Returns (library version, public declarations as dicts)"""
    masked = mask_comments_and_strings(text)
    m = re.search(r"^\s*library\s+(?:\"[^\"]+\"|[\w.]+)\s+version\s+'([^']+)'", text, re.M)
    version = m.group(1) if m else ''
    decls = []
    for m in re.finditer(r'^(codesystem|valueset|code|concept|parameter|define)\b', masked, re.M):
        start = m.start()
        line = text.count('\n', 0, start) + 1
        before = text[:start].rstrip()
        comment = ''
        if before.endswith('*/'):
            comment = before[before.rfind('/*') + 2:-2]
        rest = text[start:]
        kw = m.group(1)
        d = {'library': library, 'line': line, 'description': tag(comment, 'description'),
             'deprecated': tag(comment, 'deprecated')}
        if kw in ('codesystem', 'valueset'):
            mm = re.match(kw + r'\s+' + ACCESS + r'"([^"]+)"\s*:\s*\'([^\']+)\'', rest)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Code system' if kw == 'codesystem' else 'Value set', name=mm.group(2),
                     display='"%s"' % mm.group(2), url=mm.group(3))
        elif kw == 'code':
            mm = re.match(r'code\s+' + ACCESS + r'"([^"]+)"\s*:\s*\'([^\']+)\'\s+from\s+("[^"]+"|[\w.]+)', rest)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Code', name=mm.group(2), display='"%s"' % mm.group(2), code=mm.group(3),
                     system=mm.group(4).strip('"'))
        elif kw == 'concept':
            mm = re.match(r'concept\s+' + ACCESS + r'"([^"]+)"', rest)
            if not mm or mm.group(1) == 'private':
                continue
            d.update(kind='Concept', name=mm.group(2), display='"%s"' % mm.group(2))
        elif kw == 'parameter':
            mm = re.match(r'parameter\s+' + ACCESS + r'("([^"]+)"|(\w+))[ \t]*([^\n]*)', rest)
            if not mm or mm.group(1) == 'private':
                continue
            ptype = re.sub(r'\bdefault\b.*$', '', mm.group(5)).strip()
            d.update(kind='Parameter', name=mm.group(3) or mm.group(4), display=mm.group(2), type=ptype)
        else:
            mm = re.match(r'define\s+((?:(?:public|private|fluent)\s+)*)function\s+("([^"]+)"|(\w+))\s*\(', rest)
            if mm:
                mods = mm.group(1).split()
                if 'private' in mods:
                    continue
                open_paren = mm.end() - 1
                close = matching_paren(rest, open_paren)
                if close < 0:
                    continue
                params = [param_type(p, type_limit) for p in split_top(rest[open_paren + 1:close])]
                d.update(kind='Fluent function' if 'fluent' in mods else 'Function',
                         name=mm.group(3) or mm.group(4),
                         display='%s(%s)' % (mm.group(2), ', '.join(params)))
            else:
                mm = re.match(r'define\s+' + ACCESS + r'("([^"]+)"|(\w+))\s*:', rest)
                if not mm or mm.group(1) == 'private':
                    continue
                d.update(kind='Expression', name=mm.group(3) or mm.group(4), display=mm.group(2))
        decls.append(d)
    return version, decls


def summary(d, conversion_library=False):
    """The description of a declaration, or an italic summary when it has none"""
    text = d.get('description')
    if not text:
        k = d['kind']
        if k == 'Code system':
            text = '_Code system `%s`._' % d['url']
        elif k == 'Value set':
            text = '_Value set `%s`._' % d['url']
        elif k == 'Code':
            text = '_Code `%s` from “%s”._' % (d['code'], d['system'])
        elif k == 'Parameter':
            text = ('_Parameter of type `%s`._' % d['type']) if d.get('type') else '_Parameter._'
        elif conversion_library and re.match(r'To[A-Z]\w*$', d['name']):
            text = '_Converts the given value to a CQL %s._' % d['name'][2:]
        else:
            text = ''
    if d.get('deprecated'):
        note = d['deprecated'].rstrip()
        if not note.endswith(('.', '!', '?')):
            note += '.'
        text = ('**Deprecated:** %s %s' % (note, text)).strip()
    return text


# ---------------------------------------------------------------------------------------------------
# Pages

def slug(text):
    """The kramdown auto-generated id of a heading"""
    s = re.sub(r'`|\*|_(?=\w)|(?<=\w)_', '', text)
    s = re.sub(r'\[([^\]]*)\]\([^)]*\)', r'\1', s)
    s = re.sub(r'[^\w\s-]', '', s.lower())
    return re.sub(r'\s', '-', s.strip())


def page_sections(path):
    """The sections of a Markdown page as (anchor, heading, text) tuples"""
    lines = read(path).splitlines()
    sections, cur, in_fence = [], None, False
    for i, line in enumerate(lines):
        if line.lstrip().startswith('```'):
            in_fence = not in_fence
        h = None if in_fence else re.match(r'^(#{2,6})\s+(.*?)\s*#*\s*$', line)
        if h:
            heading = re.sub(r'\{:.*?\}', '', h.group(2)).strip()
            anchor = None
            inline = re.search(r'\{:\s*#([\w-]+)', h.group(2))
            if inline:
                anchor = inline.group(1)
            elif i + 1 < len(lines):
                a = re.match(r'^\{:\s*#([\w-]+)', lines[i + 1].strip())
                if a:
                    anchor = a.group(1)
            cur = [anchor or slug(heading), heading, []]
            sections.append(cur)
        elif cur is not None:
            cur[2].append(line)
    return [(a, h, '\n'.join(t)) for a, h, t in sections]


def mentions(d, text):
    name = re.escape(d['name'])
    if d['kind'] in ('Function', 'Fluent function'):
        return re.search(r'(?<![\w"])' + name + r'\(', text) is not None
    return re.search(r'"' + name + r'"', text) is not None


def sushi_page_titles(path):
    """Page file -> title from the pages: section of sushi-config.yaml (no YAML library needed)"""
    titles = OrderedDict()
    if not os.path.exists(path):
        return titles
    in_pages, current = False, None
    for line in read(path).splitlines():
        if re.match(r'^pages:\s*$', line):
            in_pages = True
            continue
        if in_pages and re.match(r'^\S', line):
            break
        if not in_pages:
            continue
        m = re.match(r'^\s+([\w.-]+\.(?:md|xml|html)):\s*$', line)
        if m:
            current = m.group(1)
            titles[current] = None
            continue
        m = re.match(r'^\s+title:\s*(.+?)\s*$', line)
        if m and current and titles.get(current) is None:
            titles[current] = m.group(1).strip('"\'')
    return titles


# ---------------------------------------------------------------------------------------------------
# Generation

class Config:
    def __init__(self, data, root):
        self.root = root
        self.data = data
        g = data.get
        self.output = self.path(g('output', 'input/pages/reference.md'))
        self.cql_dir = self.path(g('cqlDir', 'input/cql'))
        self.resource_dirs = [self.path(p) for p in g('resourceDirs', ['input/resources', 'input/examples'])]
        self.pages_dir = self.path(g('pagesDir', 'input/pages'))
        self.package_id = g('packageId')
        self.intro = g('intro', DEFAULT_INTRO)
        self.mark = g('mark')
        self.max_overloads = int(g('maxListedOverloads', 3))
        self.max_discussed = int(g('maxDiscussed', 4))
        self.type_limit = int(g('abbreviateTypesOver', 120))
        self.generated_by = g('generatedBy', 'gen_library_reference.py')
        self.pages = OrderedDict((p['file'], p['title']) for p in g('discussionPages', []))
        if 'libraries' not in data or not data['libraries']:
            fail('the configuration lists no libraries')
        self.libraries = data['libraries']
        self.tests = g('testLibraries', [])

    def path(self, p):
        return p if os.path.isabs(p) else os.path.join(self.root, p)

    def find_resource(self, name):
        for d in self.resource_dirs:
            for ext in ('.json',):
                p = os.path.join(d, 'Library-' + name + ext)
                if os.path.exists(p):
                    return p
        return None


def cell(s):
    return s.replace('|', '\\|').replace('\n', ' ')


def generate(cfg):
    """Returns (page text, report dict)"""
    libs, decls, report = [], [], {'undescribed': [], 'no_pages': [], 'missing_pages': []}
    homes, conv = {}, {}
    for lib in cfg.libraries:
        name = lib['name']
        cql = cfg.path(lib.get('cql', os.path.join(cfg.cql_dir, name + '.cql')))
        if not os.path.exists(cql):
            fail('CQL source not found for %s: %s' % (name, cql))
        version, ds = parse_cql(read(cql), name, cfg.type_limit)
        res = cfg.path(lib['resource']) if lib.get('resource') else cfg.find_resource(name)
        res_desc = ''
        if res and os.path.exists(res):
            r = json.loads(read(res))
            res_desc = (r.get('description') or '').strip()
            version = version or r.get('version', '')
        link = lib.get('link', 'Library-%s.html' % name)
        for d in ds:
            d['href'] = lib.get('declarationLink', link).replace('{line}', str(d['line']))
            if not d.get('description') and d['kind'] in ('Expression', 'Function', 'Fluent function', 'Parameter', 'Concept'):
                report['undescribed'].append('%s.%s (line %d)' % (name, d['display'], d['line']))
        homes[name] = lib.get('pages', [])
        conv[name] = bool(lib.get('conversionLibrary'))
        if not homes[name]:
            report['no_pages'].append(name)
        libs.append({'name': name, 'link': link, 'version': lib.get('version', version),
                     'summary': lib.get('summary', res_desc), 'source': lib.get('source'),
                     'pages': homes[name]})
        decls.extend(ds)

    sections = OrderedDict()
    for page in cfg.pages:
        p = os.path.join(cfg.pages_dir, page)
        if os.path.exists(p):
            sections[page] = page_sections(p)
        else:
            report['missing_pages'].append(page)

    def page_href(page):
        return re.sub(r'\.(md|xml)$', '.html', page)

    def discussed_in(d):
        lib = d['library']
        found = []
        for page, secs in sections.items():
            for anchor, heading, text in secs:
                # A mention counts on the library's home pages, or in a section that names the library
                if page not in homes[lib] and not re.search(r'\b' + re.escape(lib) + r'\b', text):
                    continue
                if mentions(d, text):
                    found.append('[%s: %s](%s#%s)' % (cfg.pages[page], heading, page_href(page), anchor))
        return found

    groups = OrderedDict()
    for d in decls:
        groups.setdefault((d['name'], d['kind'], d['library']), []).append(d)

    def sort_key(k):
        return (k[0].lstrip('_').lower(), k[0], k[2], KIND_ORDER.index(k[1]))

    rows = []
    for key in sorted(groups, key=sort_key):
        group = groups[key]
        first = group[0]
        if len(group) <= cfg.max_overloads:
            decl_cell = '<br>'.join('[`%s`](%s)' % (cell(g['display']), g['href']) for g in group)
        else:
            decl_cell = '[`%s`](%s) (%d overloads)' % (cell(first['display']), first['href'], len(group))
        descs, discussed = [], []
        for g in group:
            s = summary(g, conv[g['library']])
            if s and s not in descs:
                descs.append(s)
            for x in discussed_in(g):
                if x not in discussed:
                    discussed.append(x)
        discussed = discussed[:cfg.max_discussed]
        initial = key[0].lstrip('_')[:1].upper()
        letter = initial if initial.isalpha() else '#'
        lib_link = next(l['link'] for l in libs if l['name'] == first['library'])
        rows.append((letter, '| %s | %s | [%s](%s) | %s | %s |' % (
            decl_cell, first['kind'], first['library'], lib_link, cell('<br>'.join(descs)),
            '<br>'.join(discussed))))

    out = []
    mark = ('.' + cfg.mark) if cfg.mark else ''

    def block_attr(extra=''):
        attrs = ' '.join(a for a in (extra, mark) if a)
        return ['{: %s}' % attrs] if attrs else []

    def heading(level, title, anchor):
        out.append('#' * level + ' ' + title)
        out.append('{: #%s%s}' % (anchor, (' ' + mark) if mark else ''))
        out.append('')

    def para(text):
        out.append(text)
        out.extend(block_attr())
        out.append('')

    out.append('<!-- Generated by `%s`. Do not edit this file directly; regenerate it. -->' % cfg.generated_by)
    out.append('')
    para(cfg.intro)
    has_tests = bool(cfg.tests)
    toc = ['* [Shared Library Index](#shared-library-index)']
    if has_tests:
        toc.append('* [Test Library Index](#test-library-index)')
    toc.append('* [Declaration Index](#declaration-index)')
    out.extend(toc)
    out.extend(block_attr())
    out.append('')

    heading(3, 'Shared Library Index', 'shared-library-index')
    lead = 'The following shared libraries are published by this implementation guide'
    lead += (', and are available in its package (`%s`) for use by other artifacts.' % cfg.package_id
             if cfg.package_id else '.')
    para(lead)
    has_source = any(l['source'] for l in libs)
    has_pages = any(l['pages'] for l in libs)
    cols = ['Library', 'Version'] + (['Source'] if has_source else []) + ['Summary'] + \
           (['Discussed in'] if has_pages else [])
    out.append('|' + '|'.join(cols) + '|')
    out.append('|' + '|'.join('---' for _ in cols) + '|')
    for l in libs:
        row = ['[%s](%s)' % (l['name'], l['link']), l['version']]
        if has_source:
            row.append(l['source'] or '')
        row.append(cell(l['summary']))
        if has_pages:
            row.append(', '.join('[%s](%s)' % (cfg.pages.get(p, p), page_href(p)) for p in l['pages']))
        out.append('|' + '|'.join(row) + '|')
    out.extend(block_attr('.grid'))
    out.append('')

    if has_tests:
        heading(3, 'Test Library Index', 'test-library-index')
        para('The following test libraries exercise the declarations of the shared libraries against the '
             'test data provided with this implementation guide.')
        out.append('|Test Library|Tests|')
        out.append('|---|---|')
        links = {l['name']: l['link'] for l in libs}
        for t in sorted(cfg.tests, key=lambda t: t['name'].lower()):
            tested = t.get('tests')
            tested_cell = '[%s](%s)' % (tested, links.get(tested, 'Library-%s.html' % tested)) if tested else ''
            out.append('|[%s](%s)|%s|' % (t['name'], t.get('link', 'Library-%s.html' % t['name']), tested_cell))
        out.extend(block_attr('.grid'))
        out.append('')

    heading(3, 'Declaration Index', 'declaration-index')
    kinds = []
    for k in KIND_ORDER:
        plural = re.sub(r'^fluent ', '', k.lower()) + 's'
        if any(d['kind'] == k for d in decls) and plural not in kinds:
            kinds.append(plural)
    kinds_text = kinds[0] if len(kinds) == 1 else ', '.join(kinds[:-1]) + ', and ' + kinds[-1]
    para('The following index lists the public declarations (%s) of the shared libraries, alphabetically '
         'across all libraries. Function overloads are listed by signature, and where a function has more '
         'than %d overloads, only the first is shown. The Description column gives the `@description` of '
         'the declaration, or an italic summary where the declaration has none. The Discussed in column '
         'links to the topics of this implementation guide that discuss the declaration.'
         % (kinds_text, cfg.max_overloads))
    letters = sorted(set(r[0] for r in rows), key=lambda l: (l == '#', l))

    def letter_anchor(l):
        return 'declarations-' + ('other' if l == '#' else l.lower())

    out.append(' \\| '.join('[%s](#%s)' % (l, letter_anchor(l)) for l in letters))
    out.extend(block_attr())
    for l in letters:
        out.append('')
        heading(4, 'Other' if l == '#' else l, letter_anchor(l))
        out.append('|Declaration|Kind|Library|Description|Discussed in|')
        out.append('|---|---|---|---|---|')
        out.extend(r[1] for r in rows if r[0] == l)
        out.extend(block_attr('.grid'))
    out.append('')
    report['counts'] = {'libraries': len(libs), 'declarations': len(decls), 'rows': len(rows)}
    return '\n'.join(out), report


# ---------------------------------------------------------------------------------------------------
# Discovery (--init)

def discover(root):
    cql_dir = os.path.join(root, 'input', 'cql')
    if not os.path.isdir(cql_dir):
        fail('no input/cql folder under %s' % root)
    res_dirs = ['input/resources', 'input/examples']
    resources = {}
    for rd in res_dirs:
        d = os.path.join(root, rd)
        if os.path.isdir(d):
            for f in sorted(os.listdir(d)):
                m = re.match(r'Library-(.+)\.json$', f)
                if m:
                    resources.setdefault(m.group(1), rd)
    shared, tests = [], []
    for f in sorted(os.listdir(cql_dir)):
        if not f.endswith('.cql'):
            continue
        name = f[:-4]
        rd = resources.get(name)
        if rd is None:
            continue  # not published as a Library
        if name.endswith('Tests'):
            tests.append({'name': name, 'tests': name[:-len('Tests')]})
        elif rd == 'input/resources':
            shared.append({'name': name, 'pages': []})
    titles = sushi_page_titles(os.path.join(root, 'sushi-config.yaml'))
    pages = [{'file': f, 'title': t or f} for f, t in titles.items() if f.endswith('.md')]
    if not pages:
        pd = os.path.join(root, 'input', 'pages')
        if os.path.isdir(pd):
            pages = [{'file': f, 'title': f[:-3]} for f in sorted(os.listdir(pd)) if f.endswith('.md')]
    pages = [p for p in pages if p['file'] not in ('reference.md', 'changes.md', 'downloads.md', 'index.md')]
    texts = {}
    for p in pages:
        path = os.path.join(root, 'input', 'pages', p['file'])
        texts[p['file']] = read(path) if os.path.exists(path) else ''
    for lib in shared:
        # Guess the home page: a page whose name matches the library's subject (ConditionCommon ->
        # patterns-condition.md), otherwise the page that links to the library page most often
        subject = re.sub(r'(Common|Elements|Helpers|Concepts|Library)$', '', lib['name']).lower()
        named = [f for f in texts if subject and re.search(r'(^|-)' + re.escape(subject) + r's?\.md$', f.lower())]
        if named:
            lib['pages'] = named
        else:
            counts = [(texts[f].count('Library-%s.html' % lib['name']), f) for f in texts]
            best = max(counts, key=lambda c: c[0]) if counts else (0, None)
            if best[0]:
                lib['pages'] = [best[1]]
    return {'output': 'input/pages/reference.md', 'discussionPages': pages, 'libraries': shared,
            'testLibraries': tests}


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split('\n')[0])
    ap.add_argument('config', nargs='?')
    ap.add_argument('--root')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--init', action='store_true')
    ap.add_argument('--report', action='store_true')
    args = ap.parse_args(argv)

    if args.init:
        root = os.path.abspath(args.root or os.getcwd())
        print(json.dumps(discover(root), indent=2))
        return 0
    if not args.config:
        ap.error('CONFIG is required (or use --init)')
    root = os.path.abspath(args.root or os.path.dirname(os.path.abspath(args.config)))
    cfg = Config(json.loads(read(args.config)), root)
    text, report = generate(cfg)
    c = report['counts']
    if args.report:
        for key, label in (('undescribed', 'declarations without an @description'),
                           ('no_pages', 'libraries without home pages'),
                           ('missing_pages', 'discussion pages not found')):
            if report[key]:
                print('%s (%d):' % (label, len(report[key])), file=sys.stderr)
                for x in report[key]:
                    print('  ' + x, file=sys.stderr)
    if args.check:
        current = read(cfg.output) if os.path.exists(cfg.output) else None
        if current != text:
            print('%s is out of date; regenerate it' % cfg.output, file=sys.stderr)
            return 1
        print('%s is up to date (%d libraries, %d declarations)' % (cfg.output, c['libraries'], c['declarations']))
        return 0
    os.makedirs(os.path.dirname(cfg.output) or '.', exist_ok=True)
    with open(cfg.output, 'w', encoding='utf-8', newline='\n') as f:
        f.write(text)
    print('wrote %s: %d libraries, %d declarations, %d rows' % (cfg.output, c['libraries'], c['declarations'], c['rows']))
    if report['missing_pages']:
        print('warning: discussion pages not found: ' + ', '.join(report['missing_pages']), file=sys.stderr)
    return 0


if __name__ == '__main__':
    sys.exit(main())
