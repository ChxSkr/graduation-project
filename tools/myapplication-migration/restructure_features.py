"""Move feature code (pages / components / viewmodels) into features/* HAR modules,
generate entry route shells for router-reachable pages, and rewrite imports.

Constraint: a HAR module cannot declare `pages` (see DevEco module.json schema),
so pages reachable through @ohos.router must be registered by the entry HAP.
The real implementation lives in the feature module; entry keeps a thin shell.
"""
import os, re, sys, json

ROOT = sys.argv[1]                                   # .../MyApplication
ENTRY_ETS = os.path.join(ROOT, 'entry', 'src', 'main', 'ets')

# feature key -> (package name, folder , module name, old-path prefix rules)
FEATURES = {
    'auth':       ('@campus/feature-auth',       'features/auth'),
    'home':       ('@campus/feature-home',       'features/home'),
    'news':       ('@campus/feature-news',       'features/news'),
    'schedule':   ('@campus/feature-schedule',   'features/schedule'),
    'card':       ('@campus/feature-card',       'features/card'),
    'lostfound':  ('@campus/feature-lostfound',  'features/lostfound'),
    'profile':    ('@campus/feature-profile',    'features/profile'),
    'settings':   ('@campus/feature-settings',   'features/settings'),
    'academics':  ('@campus/feature-academics',  'features/academics'),
    'campus':     ('@campus/feature-campus',     'features/campus'),
}

# old path (relative to entry ets) -> (feature key, new path relative to feature ets root)
MOVES = {}

def add(key, old, new):
    MOVES[old] = (key, new)

# ---- auth -----------------------------------------------------------------
add('auth', 'pages/welcome/WelcomePage.ets', 'pages/WelcomePage.ets')
add('auth', 'pages/login/LoginPage.ets', 'pages/LoginPage.ets')
add('auth', 'pages/login/ChangeFirstPasswordPage.ets', 'pages/ChangeFirstPasswordPage.ets')
# ---- home -----------------------------------------------------------------
add('home', 'pages/home/HomePage.ets', 'pages/HomePage.ets')
add('home', 'pages/home/MoreServicesPage.ets', 'pages/MoreServicesPage.ets')
for n in ['HeroCampusCard', 'NewsBanner', 'QuickEntryGrid', 'TodayCourseCard']:
    add('home', f'components/home/{n}.ets', f'components/{n}.ets')
add('home', 'viewmodel/HomeViewModel.ets', 'viewmodel/HomeViewModel.ets')
# ---- news -----------------------------------------------------------------
add('news', 'pages/news/NewsPage.ets', 'pages/NewsPage.ets')
add('news', 'pages/news/NewsDetailPage.ets', 'pages/NewsDetailPage.ets')
for n in ['CategoryTabs', 'NewsListItem']:
    add('news', f'components/news/{n}.ets', f'components/{n}.ets')
add('news', 'viewmodel/NewsViewModel.ets', 'viewmodel/NewsViewModel.ets')
# ---- schedule -------------------------------------------------------------
for n in ['SchedulePage', 'CourseDetailPage', 'AddCoursePage']:
    add('schedule', f'pages/schedule/{n}.ets', f'pages/{n}.ets')
for n in ['CourseGridItem', 'TimeSideBar', 'WeekViewHeader']:
    add('schedule', f'components/schedule/{n}.ets', f'components/{n}.ets')
add('schedule', 'viewmodel/ScheduleViewModel.ets', 'viewmodel/ScheduleViewModel.ets')
# ---- card -----------------------------------------------------------------
for n in ['CardPage', 'RechargePage', 'RecordPage']:
    add('card', f'pages/card/{n}.ets', f'pages/{n}.ets')
for n in ['BalanceCard', 'RecordItem']:
    add('card', f'components/card/{n}.ets', f'components/{n}.ets')
add('card', 'viewmodel/CardViewModel.ets', 'viewmodel/CardViewModel.ets')
# ---- lostfound ------------------------------------------------------------
for n in ['LostFoundPage', 'LostFoundDetailPage', 'PublishPage', 'MyPublishPage']:
    add('lostfound', f'pages/lostfound/{n}.ets', f'pages/{n}.ets')
for n in ['LostFoundItem', 'PublishForm']:
    add('lostfound', f'components/lostfound/{n}.ets', f'components/{n}.ets')
add('lostfound', 'viewmodel/LostFoundViewModel.ets', 'viewmodel/LostFoundViewModel.ets')
# ---- profile --------------------------------------------------------------
add('profile', 'pages/profile/ProfilePage.ets', 'pages/ProfilePage.ets')
add('profile', 'pages/profile/EditProfilePage.ets', 'pages/EditProfilePage.ets')
add('profile', 'viewmodel/ProfileViewModel.ets', 'viewmodel/ProfileViewModel.ets')
# ---- settings -------------------------------------------------------------
add('settings', 'pages/profile/SettingsPage.ets', 'pages/SettingsPage.ets')
add('settings', 'pages/profile/AccountBindPage.ets', 'pages/AccountBindPage.ets')
# ---- academics ------------------------------------------------------------
add('academics', 'pages/grade/GradePage.ets', 'pages/GradePage.ets')
add('academics', 'pages/exam/ExamPage.ets', 'pages/ExamPage.ets')
add('academics', 'pages/study/StudyPage.ets', 'pages/StudyPage.ets')
add('academics', 'pages/library/LibraryPage.ets', 'pages/LibraryPage.ets')
add('academics', 'pages/calendar/CalendarPage.ets', 'pages/CalendarPage.ets')
# ---- campus ---------------------------------------------------------------
add('campus', 'pages/activity/ActivityPage.ets', 'pages/ActivityPage.ets')
add('campus', 'pages/club/ClubPage.ets', 'pages/ClubPage.ets')
add('campus', 'pages/square/SquarePage.ets', 'pages/SquarePage.ets')
add('campus', 'pages/message/MessagePage.ets', 'pages/MessagePage.ets')

# pages reachable via router / loadContent -> need a thin @Entry shell in entry
ROUTED = {
    'pages/welcome/WelcomePage.ets': 'auth',
    'pages/login/ChangeFirstPasswordPage.ets': 'auth',
    'pages/home/MoreServicesPage.ets': 'home',
    'pages/schedule/SchedulePage.ets': 'schedule',
    'pages/schedule/CourseDetailPage.ets': 'schedule',
    'pages/schedule/AddCoursePage.ets': 'schedule',
    'pages/card/CardPage.ets': 'card',
    'pages/card/RechargePage.ets': 'card',
    'pages/card/RecordPage.ets': 'card',
    'pages/lostfound/LostFoundPage.ets': 'lostfound',
    'pages/lostfound/LostFoundDetailPage.ets': 'lostfound',
    'pages/lostfound/PublishPage.ets': 'lostfound',
    'pages/lostfound/MyPublishPage.ets': 'lostfound',
    'pages/news/NewsDetailPage.ets': 'news',
    'pages/profile/EditProfilePage.ets': 'profile',
    'pages/profile/AccountBindPage.ets': 'settings',
    'pages/profile/SettingsPage.ets': 'settings',
    'pages/grade/GradePage.ets': 'academics',
    'pages/exam/ExamPage.ets': 'academics',
    'pages/library/LibraryPage.ets': 'academics',
    'pages/study/StudyPage.ets': 'academics',
    'pages/club/ClubPage.ets': 'campus',
    'pages/square/SquarePage.ets': 'campus',
    'pages/message/MessagePage.ets': 'campus',
    'pages/calendar/CalendarPage.ets': 'academics',
}
NON_ROUTED = ['pages/home/HomePage.ets', 'pages/news/NewsPage.ets',
              'pages/activity/ActivityPage.ets', 'pages/profile/ProfilePage.ets',
              'pages/login/LoginPage.ets']

feature_ets = {k: os.path.join(ROOT, folder, 'src', 'main', 'ets')
               for k, (_, folder) in FEATURES.items()}

# all old files still present in entry
present = set()
for root, _, files in os.walk(ENTRY_ETS):
    for f in files:
        if f.endswith(('.ets', '.ts')):
            present.add(os.path.relpath(os.path.join(root, f), ENTRY_ETS).replace(os.sep, '/'))


def resolve(spec, importer):
    joined = os.path.normpath(os.path.join(os.path.dirname(importer), spec)).replace(os.sep, '/')
    for cand in (joined, joined + '.ets'):
        if cand in present:
            return cand
    return None


IMPORT_RE = re.compile(r"((?:import|export)(?:\s+type)?\b[\s\S]{0,800}?from\s*)(['\"])([^'\"]+)\2")

CROSS = []


def rewrite(content, importer_old, importer_key):
    def repl(m):
        head, spec = m.group(1), m.group(3)
        if not spec.startswith('.'):
            return m.group(0)
        target = resolve(spec, importer_old)
        if target is None:
            return m.group(0)
        if target not in MOVES:
            CROSS.append((importer_old, spec, target))
            return m.group(0)
        target_key, target_new = MOVES[target]
        if target_key != importer_key:
            CROSS.append((importer_old, spec, target))
            return m.group(0)
        imp_new_dir = os.path.dirname(MOVES[importer_old][1])
        rel = os.path.relpath(target_new[:-4], imp_new_dir).replace(os.sep, '/')
        if not rel.startswith('.'):
            rel = './' + rel
        return f"{head}'{rel}'"
    return IMPORT_RE.sub(repl, content)


def export_struct(content):
    """Make top-level `struct X` importable (HAR consumers need `export`)."""
    return re.sub(r'^(\s*)struct\s+', r'\1export struct ', content, flags=re.M)


shells = []
for old, (key, new) in MOVES.items():
    src = os.path.join(ENTRY_ETS, old)
    dst = os.path.join(feature_ets[key], new)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    content = export_struct(rewrite(open(src, encoding='utf-8').read(), old, key))
    open(dst, 'w', encoding='utf-8', newline='\n').write(content)
    os.remove(src)

# ---- entry route shells ---------------------------------------------------
for old, key in ROUTED.items():
    pkg = FEATURES[key][0]
    struct = os.path.basename(old)[:-4]
    dst = os.path.join(ENTRY_ETS, old)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    shell = (
        "/**\n"
        f" * 路由壳（entry HAP）\n"
        f" *\n"
        f" * HAR 模块不支持在 module.json5 中声明 pages，无法直接作为 @ohos.router 的跳转目标，\n"
        f" * 因此由 entry 侧注册页面路径，真实实现在 '{pkg}' 中。\n"
        " */\n"
        f"import {{ {struct} as {struct}Impl }} from '{pkg}';\n"
        "\n"
        "@Entry\n"
        "@Component\n"
        f"struct {struct} {{\n"
        "  build() {\n"
        f"    {struct}Impl()\n"
        "  }\n"
        "}\n")
    open(dst, 'w', encoding='utf-8', newline='\n').write(shell)
    shells.append(old)

# ---- file staying in entry (Index) may import moved pages ----------------
entry_kept = ['pages/Index.ets', 'entryability/EntryAbility.ets']
for old in entry_kept:
    p = os.path.join(ENTRY_ETS, old)
    content = open(p, encoding='utf-8').read()

    def repl(m):
        head, spec = m.group(1), m.group(3)
        if not spec.startswith('.'):
            return m.group(0)
        target = resolve(spec, old)
        if target in MOVES:
            return f"{head}'{FEATURES[MOVES[target][0]][0]}'"
        return m.group(0)
    open(p, 'w', encoding='utf-8', newline='\n').write(IMPORT_RE.sub(repl, content))

# ---- tidy empty dirs ------------------------------------------------------
for root, dirs, files in os.walk(ENTRY_ETS, topdown=False):
    if root != ENTRY_ETS and not os.listdir(root):
        os.rmdir(root)

print(f"moved={len(MOVES)} shells={len(shells)}")
print("CROSS-MODULE refs:", CROSS if CROSS else "none")
