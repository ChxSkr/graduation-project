"""Move shared infrastructure from entry/src/main/ets into the `common` HAR module
and rewrite import specifiers.

Rules:
  * importer outside `common`, target inside `common`  -> '@campus/common' (barrel)
  * importer inside `common`, target inside `common`   -> relative path in new layout
  * everything else                                    -> left untouched
"""
import os, re, sys

SRC_ETS = sys.argv[1]
DEST_ROOT = sys.argv[2]

COMMON_MAP = {}
for n in ['AppConstants', 'ColorConstants', 'RouteConstants']:
    COMMON_MAP[f'constant/{n}.ets'] = f'constants/{n}.ets'
for n in ['CampusCard', 'Course', 'LostFound', 'News', 'QuickEntry', 'User']:
    COMMON_MAP[f'model/{n}.ets'] = f'models/{n}.ets'
COMMON_MAP['network/ApiConfig.ets'] = 'network/ApiConfig.ets'
COMMON_MAP['network/HttpClient.ets'] = 'network/HttpClient.ets'
for n in ['AuthApi', 'CardApi', 'CourseApi', 'LostFoundApi', 'NewsApi', 'PaymentApi', 'UserApi']:
    COMMON_MAP[f'network/api/{n}.ets'] = f'network/api/{n}.ets'
COMMON_MAP['router/AppRouter.ets'] = 'router/AppRouter.ets'
for n in ['CommonUtil', 'DateUtil', 'DebounceUtil', 'Logger']:
    COMMON_MAP[f'utils/{n}.ets'] = f'utils/{n}.ets'
COMMON_MAP['utils/PreferencesUtil.ets'] = 'database/PreferencesUtil.ets'
COMMON_MAP['data/MockDataInitializer.ets'] = 'services/MockDataInitializer.ets'
for n in ['MockCardData', 'MockCourses', 'MockLostFound', 'MockNews', 'MockUser']:
    COMMON_MAP[f'data/{n}.ets'] = f'services/mock/{n}.ets'
for n in ['BackButton', 'GlassTabBar', 'SegmentedTabBar']:
    COMMON_MAP[f'components/common/{n}.ets'] = f'components/{n}.ets'

COMMON_ETS = os.path.join(DEST_ROOT, 'common', 'src', 'main', 'ets')

all_old = []
for root, _, files in os.walk(SRC_ETS):
    for f in files:
        if f.endswith(('.ets', '.ts')):
            all_old.append(os.path.relpath(os.path.join(root, f), SRC_ETS).replace(os.sep, '/'))
old_set = set(all_old)
old_noext = {p[:-4] for p in all_old if p.endswith('.ets')}


def resolve(spec, importer):
    base = os.path.dirname(importer)
    joined = os.path.normpath(os.path.join(base, spec)).replace(os.sep, '/')
    if joined in old_noext:
        return joined + '.ets'
    if joined + '.ets' in old_set:
        return joined + '.ets'
    for idx in ('index.ets', 'Index.ets'):
        if (joined + '/' + idx) in old_set:
            return joined + '/' + idx
    return None


def new_spec_for(importer_old, target_old):
    """Return the replacement specifier, or None to keep the original."""
    if target_old not in COMMON_MAP:
        return None
    if importer_old in COMMON_MAP:
        imp_dir = os.path.dirname(COMMON_MAP[importer_old])
        rel = os.path.relpath(COMMON_MAP[target_old][:-4], imp_dir or '.').replace(os.sep, '/')
        if not rel.startswith('.'):
            rel = './' + rel
        return rel
    return '@campus/common'


IMPORT_RE = re.compile(r"((?:import|export)(?:\s+type)?\b[\s\S]{0,800}?from\s*)(['\"])([^'\"]+)\2")


def rewrite(content, importer_old):
    def repl(m):
        head, quote, spec = m.group(1), m.group(2), m.group(3)
        if not spec.startswith('.'):
            return m.group(0)
        target = resolve(spec, importer_old)
        if target is None:
            return m.group(0)
        new_spec = new_spec_for(importer_old, target)
        if new_spec is None:
            return m.group(0)
        return f"{head}'{new_spec}'"
    return IMPORT_RE.sub(repl, content)


moved = 0
for old, new in COMMON_MAP.items():
    src = os.path.join(SRC_ETS, old)
    dst = os.path.join(COMMON_ETS, new)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    content = rewrite(open(src, encoding='utf-8').read(), old)
    open(dst, 'w', encoding='utf-8', newline='\n').write(content)
    os.remove(src)
    moved += 1

touched = 0
for old in all_old:
    p = os.path.join(SRC_ETS, old)
    if not os.path.exists(p):
        continue
    content = open(p, encoding='utf-8').read()
    new_content = rewrite(content, old)
    if new_content != content:
        open(p, 'w', encoding='utf-8', newline='\n').write(new_content)
        touched += 1

for root, dirs, files in os.walk(SRC_ETS, topdown=False):
    if root != SRC_ETS and not os.listdir(root):
        os.rmdir(root)

# sanity: nothing left in `common` may point at the barrel
bad = []
for root, _, files in os.walk(COMMON_ETS):
    for f in files:
        if f.endswith('.ets'):
            fp = os.path.join(root, f)
            if "'@campus/common'" in open(fp, encoding='utf-8').read():
                bad.append(os.path.relpath(fp, COMMON_ETS))
print(f"moved={moved} entry_files_rewritten={touched} self_barrel_imports={bad}")
