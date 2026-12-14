"""Generate common module scaffolding + barrel export (index.ets)."""
import os, re, sys

DEST = sys.argv[1]                       # .../MyApplication
COMMON = os.path.join(DEST, 'common')
COMMON_ETS = os.path.join(COMMON, 'src', 'main', 'ets')

os.makedirs(os.path.join(COMMON, 'src', 'main', 'resources', 'base', 'element'), exist_ok=True)

# ---- oh-package.json5 ----------------------------------------------------
open(os.path.join(COMMON, 'oh-package.json5'), 'w', encoding='utf-8', newline='\n').write(
    '{\n'
    '  "name": "@campus/common",\n'
    '  "version": "1.0.0",\n'
    '  "description": "公共基础模块：常量 / 数据模型 / 网络请求 / 路由 / 工具 / 本地存储 / 公共服务",\n'
    '  "main": "src/main/ets/index.ets",\n'
    '  "author": "",\n'
    '  "license": "",\n'
    '  "dependencies": {}\n'
    '}\n')

# ---- hvigorfile.ts -------------------------------------------------------
open(os.path.join(COMMON, 'hvigorfile.ts'), 'w', encoding='utf-8', newline='\n').write(
    "import { harTasks } from '@ohos/hvigor-ohos-plugin';\n\n"
    "export default {\n"
    "    system: harTasks,\n"
    "    plugins:[]\n"
    "}\n")

# ---- build-profile.json5 -------------------------------------------------
open(os.path.join(COMMON, 'build-profile.json5'), 'w', encoding='utf-8', newline='\n').write(
    '{\n'
    '  "apiType": "stageMode",\n'
    '  "buildOption": {},\n'
    '  "targets": [\n'
    '    {\n'
    '      "name": "default",\n'
    '      "runtimeOS": "HarmonyOS"\n'
    '    }\n'
    '  ]\n'
    '}\n')

# ---- module.json5 --------------------------------------------------------
open(os.path.join(COMMON, 'src', 'main', 'module.json5'), 'w', encoding='utf-8', newline='\n').write(
    '{\n'
    '  "module": {\n'
    '    "name": "common",\n'
    '    "type": "har",\n'
    '    "description": "$string:module_common_desc",\n'
    '    "deviceTypes": ["phone", "tablet"]\n'
    '  }\n'
    '}\n')

# ---- resources -----------------------------------------------------------
open(os.path.join(COMMON, 'src', 'main', 'resources', 'base', 'element', 'string.json'),
     'w', encoding='utf-8', newline='\n').write(
    '{\n'
    '  "string": [\n'
    '    {\n'
    '      "name": "module_common_desc",\n'
    '      "value": "公共基础模块"\n'
    '    }\n'
    '  ]\n'
    '}\n')

# placeholder for the template's shared-state folder
vm = os.path.join(COMMON_ETS, 'viewmodel')
os.makedirs(vm, exist_ok=True)
open(os.path.join(vm, '.gitkeep'), 'w', encoding='utf-8').write('')

# ---- barrel: src/main/ets/index.ets -------------------------------------
pat = re.compile(
    r'^export\s+(?:default\s+)?(?:abstract\s+)?'
    r'(?:class|const|let|var|enum|interface|function|type|struct|namespace)\s+([A-Za-z_$][\w$]*)',
    re.M)

entries = []
for root, dirs, files in os.walk(COMMON_ETS):
    dirs[:] = [d for d in dirs if not d.startswith('.')]
    for f in sorted(files):
        if not f.endswith('.ets') or f == 'index.ets':
            continue
        full = os.path.join(root, f)
        rel = os.path.relpath(full, COMMON_ETS).replace(os.sep, '/')
        src = open(full, encoding='utf-8').read()
        names = sorted({m.group(1) for m in pat.finditer(src)})
        if not names:
            continue
        spec = './' + rel[:-4]
        entries.append((spec, names))

lines = ['/**',
         ' * 公共基础模块统一导出入口',
         ' *',
         ' * 业务模块统一通过 `import { Xxx } from \'@campus/common\'` 引用，',
         ' * 避免跨模块相对路径耦合。',
         ' */',
         '']
for spec, names in entries:
    lines.append("export { %s } from '%s';" % (', '.join(names), spec))
lines.append('')
open(os.path.join(COMMON_ETS, 'index.ets'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))

print('common scaffolding written; barrel exports %d files' % len(entries))
