import re, os, collections, sys

ETS = sys.argv[1]  # entry/src/main/ets
os.chdir(ETS)

common_files = []
for d in ['constant', 'model', 'network', 'router', 'utils', 'data']:
    for root, _, files in os.walk(d):
        for f in files:
            if f.endswith('.ets'):
                common_files.append(os.path.join(root, f).replace(os.sep, '/'))
for f in ['components/common/BackButton.ets',
          'components/common/GlassTabBar.ets',
          'components/common/SegmentedTabBar.ets']:
    common_files.append(f)
common_files = sorted(set(common_files))

pat = re.compile(
    r'^export\s+(?:default\s+)?(?:abstract\s+)?'
    r'(class|const|let|var|enum|interface|function|type|struct|namespace)\s+([A-Za-z_$][\w$]*)',
    re.M)

names = collections.defaultdict(list)
for f in common_files:
    s = open(f, encoding='utf-8').read()
    for m in pat.finditer(s):
        names[m.group(2)].append(f)

print("=== FILES ===", len(common_files))
for f in common_files:
    print("  ", f)
print("=== DUPLICATE EXPORT NAMES ===")
dups = {k: v for k, v in names.items() if len(v) > 1}
for k, v in sorted(dups.items()):
    print("  ", k, "->", v)
print("=== total names ===", len(names))
print(sorted(names.keys()))
