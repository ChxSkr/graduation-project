"""Generate features/* HAR scaffolding (module config + barrel export) and
update entry/main_pages.json."""
import os, re, sys, json

ROOT = sys.argv[1]
FEATURES = {
    'auth':      ('@campus/feature-auth',      '认证登录模块：欢迎页 / 登录 / 首次登录强制改密'),
    'home':      ('@campus/feature-home',      '首页模块：校园卡概览 / 今日课程 / 快捷入口 / 资讯预览'),
    'news':      ('@campus/feature-news',      '校园资讯模块：资讯列表 / 资讯详情'),
    'schedule':  ('@campus/feature-schedule',  '课表模块：周课表 / 课程详情 / 添加课程'),
    'card':      ('@campus/feature-card',      '校园卡模块：卡面与余额 / 充值 / 消费记录'),
    'lostfound': ('@campus/feature-lostfound', '失物招领模块：列表 / 详情 / 发布 / 我的发布'),
    'profile':   ('@campus/feature-profile',   '个人中心模块：个人资料 / 编辑资料'),
    'settings':  ('@campus/feature-settings',  '设置模块：通用设置 / 账号绑定'),
    'academics': ('@campus/feature-academics', '教务学习模块：成绩 / 考试 / 学习 / 图书馆 / 校历'),
    'campus':    ('@campus/feature-campus',    '校园生活模块：活动 / 社团 / 校园广场 / 消息'),
}

NAME_PAT = re.compile(
    r'^export\s+(?:default\s+)?(?:abstract\s+)?'
    r'(?:class|const|let|var|enum|interface|function|type|struct|namespace)\s+([A-Za-z_$][\w$]*)',
    re.M)

for key, (pkg, desc) in FEATURES.items():
    base = os.path.join(ROOT, 'features', key)
    ets_root = os.path.join(base, 'src', 'main', 'ets')
    os.makedirs(os.path.join(base, 'src', 'main', 'resources', 'base', 'element'), exist_ok=True)
    mod_name = f'feature_{key}'

    open(os.path.join(base, 'oh-package.json5'), 'w', encoding='utf-8', newline='\n').write(
        '{\n'
        f'  "name": "{pkg}",\n'
        '  "version": "1.0.0",\n'
        f'  "description": "{desc}",\n'
        '  "main": "src/main/ets/index.ets",\n'
        '  "author": "",\n'
        '  "license": "",\n'
        '  "dependencies": {\n'
        '    "@campus/common": "file:../../common"\n'
        '  }\n'
        '}\n')

    open(os.path.join(base, 'hvigorfile.ts'), 'w', encoding='utf-8', newline='\n').write(
        "import { harTasks } from '@ohos/hvigor-ohos-plugin';\n\n"
        "export default {\n"
        "    system: harTasks,\n"
        "    plugins:[]\n"
        "}\n")

    open(os.path.join(base, 'build-profile.json5'), 'w', encoding='utf-8', newline='\n').write(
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

    open(os.path.join(base, 'src', 'main', 'module.json5'), 'w', encoding='utf-8', newline='\n').write(
        '{\n'
        '  "module": {\n'
        f'    "name": "{mod_name}",\n'
        '    "type": "har",\n'
        f'    "description": "$string:module_{mod_name}_desc",\n'
        '    "deviceTypes": ["phone", "tablet"]\n'
        '  }\n'
        '}\n')

    open(os.path.join(base, 'src', 'main', 'resources', 'base', 'element', 'string.json'),
         'w', encoding='utf-8', newline='\n').write(
        '{\n  "string": [\n    {\n      "name": "module_%s_desc",\n      "value": "%s"\n    }\n  ]\n}\n'
        % (mod_name, desc.split('：')[0]))

    # barrel
    entries = []
    for root, dirs, files in os.walk(ets_root):
        dirs[:] = [d for d in dirs if not d.startswith('.')]
        for f in sorted(files):
            if not f.endswith('.ets') or f == 'index.ets':
                continue
            fp = os.path.join(root, f)
            rel = os.path.relpath(fp, ets_root).replace(os.sep, '/')
            names = sorted({m.group(1) for m in NAME_PAT.finditer(open(fp, encoding='utf-8').read())})
            if names:
                entries.append(('./' + rel[:-4], names))

    lines = ['/**',
             f' * {desc}',
             ' *',
             ' * 统一导出入口。',
             ' */',
             '']
    for spec, names in sorted(entries):
        lines.append("export { %s } from '%s';" % (', '.join(names), spec))
    lines.append('')
    open(os.path.join(ets_root, 'index.ets'), 'w', encoding='utf-8', newline='\n').write('\n'.join(lines))

# ---- entry main_pages.json: drop pages that are no longer entry pages -----
mp = os.path.join(ROOT, 'entry', 'src', 'main', 'resources', 'base', 'profile', 'main_pages.json')
data = json.load(open(mp, encoding='utf-8'))
drop = {'pages/home/HomePage', 'pages/news/NewsPage', 'pages/activity/ActivityPage',
        'pages/profile/ProfilePage', 'pages/login/LoginPage'}
data['src'] = [p for p in data['src'] if p not in drop]
open(mp, 'w', encoding='utf-8', newline='\n').write(json.dumps(data, ensure_ascii=False, indent=2) + '\n')

print('features scaffolded:', ', '.join(FEATURES))
print('main_pages.json now has %d entries' % len(data['src']))
