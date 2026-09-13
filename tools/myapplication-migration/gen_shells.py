"""(Re)generate entry route shells. @Entry requires a container root node, so the
feature page component is wrapped in a full-size Column."""
import os, sys

ROOT = sys.argv[1]
ENTRY_ETS = os.path.join(ROOT, 'entry', 'src', 'main', 'ets')

ROUTED = {
    'pages/welcome/WelcomePage.ets': '@campus/feature-auth',
    'pages/login/ChangeFirstPasswordPage.ets': '@campus/feature-auth',
    'pages/home/MoreServicesPage.ets': '@campus/feature-home',
    'pages/schedule/SchedulePage.ets': '@campus/feature-schedule',
    'pages/schedule/CourseDetailPage.ets': '@campus/feature-schedule',
    'pages/schedule/AddCoursePage.ets': '@campus/feature-schedule',
    'pages/card/CardPage.ets': '@campus/feature-card',
    'pages/card/RechargePage.ets': '@campus/feature-card',
    'pages/card/RecordPage.ets': '@campus/feature-card',
    'pages/lostfound/LostFoundPage.ets': '@campus/feature-lostfound',
    'pages/lostfound/LostFoundDetailPage.ets': '@campus/feature-lostfound',
    'pages/lostfound/PublishPage.ets': '@campus/feature-lostfound',
    'pages/lostfound/MyPublishPage.ets': '@campus/feature-lostfound',
    'pages/news/NewsDetailPage.ets': '@campus/feature-news',
    'pages/profile/EditProfilePage.ets': '@campus/feature-profile',
    'pages/profile/AccountBindPage.ets': '@campus/feature-settings',
    'pages/profile/SettingsPage.ets': '@campus/feature-settings',
    'pages/grade/GradePage.ets': '@campus/feature-academics',
    'pages/exam/ExamPage.ets': '@campus/feature-academics',
    'pages/library/LibraryPage.ets': '@campus/feature-academics',
    'pages/study/StudyPage.ets': '@campus/feature-academics',
    'pages/club/ClubPage.ets': '@campus/feature-campus',
    'pages/square/SquarePage.ets': '@campus/feature-campus',
    'pages/message/MessagePage.ets': '@campus/feature-campus',
    'pages/calendar/CalendarPage.ets': '@campus/feature-academics',
}

for old, pkg in ROUTED.items():
    struct = os.path.basename(old)[:-4]
    dst = os.path.join(ENTRY_ETS, old)
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    open(dst, 'w', encoding='utf-8', newline='\n').write(
        "/**\n"
        " * 路由壳（entry HAP）\n"
        " *\n"
        " * HAR 模块不支持在 module.json5 中声明 pages，无法直接作为 @ohos.router 的跳转目标；\n"
        f" * 因此页面路径在 entry 侧注册，真实实现位于 '{pkg}'。\n"
        " */\n"
        f"import {{ {struct} as {struct}Impl }} from '{pkg}';\n"
        "\n"
        "@Entry\n"
        "@Component\n"
        f"struct {struct} {{\n"
        "  build() {\n"
        "    Column() {\n"
        f"      {struct}Impl()\n"
        "    }\n"
        "    .width('100%')\n"
        "    .height('100%')\n"
        "  }\n"
        "}\n")

print('shells regenerated:', len(ROUTED))
