# -*- coding: utf-8 -*-
"""把蓝色版生成脚本改造为第三款「纸质质感低饱和风」，并生成内容页背景。"""
import io
import math
import random

ROOT = r"C:\Users\developer\Desktop\Graduation_Project_Workspace"
WD = ROOT + r"\.workbuddy"

# ---------- 1. 内容页背景：波浪下移+浅色化，避免遮挡页脚 ----------
from PIL import Image, ImageDraw

W, H = 1600, 900
random.seed(20261210)
img = Image.new("RGB", (W, H), (248, 245, 238))
px = img.load()
for _ in range(40000):
    x = random.randrange(W)
    y = random.randrange(H)
    d = random.choice((-6, -4, -3, -2, 2, 3, 4, 5))
    r, g, b = px[x, y]
    px[x, y] = (max(0, min(255, r + d)), max(0, min(255, g + d)), max(0, min(255, b + d)))
draw = ImageDraw.Draw(img)

def arc_band(x0, y0, reach, drop, color):
    pts = [(W, 0), (W, int(y0 + drop))]
    for i in range(41):
        t = i / 40
        x = W - reach + t * reach
        y = y0 + drop * ((1 - t) ** 1.7)
        pts.append((int(x), int(y)))
    pts.append((W, 0))
    draw.polygon(pts, fill=color)

arc_band(W - 640, 150, 640, 235, (238, 245, 242))
arc_band(W - 480, 55, 480, 165, (226, 238, 236))

def wave(ybase, amp, freq, phase, color):
    pts = [(0, H)]
    for x in range(0, W + 1, 5):
        y = ybase + amp * math.sin((x / W) * math.pi * freq + phase)
        pts.append((x, int(y)))
    pts.append((W, H))
    draw.polygon(pts, fill=color)

wave(814, 11, 2.0, 0.6, (224, 236, 229))
wave(851, 14, 1.6, 2.1, (173, 207, 212))
wave(883, 10, 2.4, 3.8, (112, 163, 188))
bg_path = WD + r"\paper_wave_bg_content.png"
img.save(bg_path)
print("bg saved:", bg_path)

# ---------- 2. 脚本改造 ----------
src_path = WD + r"\build_midterm_ppt_blue_backup.py"
with io.open(src_path, "r", encoding="utf-8") as f:
    src = f.read()

def rep(old, new, label, expect=1):
    global src
    n = src.count(old)
    if n != expect:
        raise SystemExit("REPLACE FAILED [%s]: found %d, expect %d" % (label, n, expect))
    src = src.replace(old, new)
    print("replaced:", label, "x", n)

# 配色常量整块
rep(
'''FONT = "微软雅黑"
PRIMARY = RGBColor(0x0E, 0x3F, 0x8C)
SECONDARY = RGBColor(0x1E, 0x4F, 0xA8)
ACCENT = RGBColor(0x3D, 0x7B, 0xD9)
LIGHT = RGBColor(0xF0, 0xF5, 0xFC)
LIGHT2 = RGBColor(0xE8, 0xF0, 0xFD)
BORDER = RGBColor(0xD6, 0xE2, 0xF5)
HAIR = RGBColor(0xE5, 0xE7, 0xEB)
TEXT = RGBColor(0x1A, 0x22, 0x30)
BODY = RGBColor(0x4A, 0x55, 0x68)
MUTED = RGBColor(0x8B, 0x97, 0xA8)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
WARN = RGBColor(0xC0, 0x45, 0x3E)
WARN_BG = RGBColor(0xFC, 0xF0, 0xEF)''',
'''FONT = "微软雅黑"
# 第三款风格：纸质质感低饱和（藏蓝 + 青蓝 + 米白纸纹）
PRIMARY = RGBColor(0x1B, 0x3A, 0x5F)
SECONDARY = RGBColor(0x2E, 0x6E, 0x9E)
ACCENT = RGBColor(0x5B, 0xA8, 0xBD)
LIGHT = RGBColor(0xEC, 0xF4, 0xF3)
LIGHT2 = RGBColor(0xDD, 0xEC, 0xEC)
BORDER = RGBColor(0xC5, 0xDA, 0xDC)
HAIR = RGBColor(0xE2, 0xE9, 0xE6)
TEXT = RGBColor(0x1F, 0x2D, 0x3A)
BODY = RGBColor(0x45, 0x57, 0x62)
MUTED = RGBColor(0x80, 0x92, 0x99)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
WARN = RGBColor(0xBE, 0x6B, 0x5E)
WARN_BG = RGBColor(0xFA, 0xEF, 0xEB)
BG_IMG = r"C:\\Users\\developer\\Desktop\\Graduation_Project_Workspace\\.workbuddy\\paper_wave_bg_content.png"''',
"palette")

# blank(): 铺背景图
rep(
'''def blank(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    bg = s.background.fill
    bg.solid()
    bg.fore_color.rgb = WHITE
    return s''',
'''def blank(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    s.shapes.add_picture(BG_IMG, 0, 0, width=prs.slide_width, height=prs.slide_height)
    return s''',
"blank bg")

# header: 顶部通栏条改细青 + 标题下短青线
rep(
'''    rect(slide, 0, 0, SW, 0.10, SECONDARY)
    rect(slide, 12.73, 0, 0.60, 0.10, ACCENT)''',
'''    rect(slide, 0, 0, SW, 0.055, ACCENT)
    rect(slide, 11.30, 0, 2.03, 0.055, SECONDARY)''',
"header topbar")
rep(
'''    line(slide, 0.42, 1.17, 12.92, 1.17, HAIR, 0.75)
    footer(slide)''',
'''    line(slide, 0.42, 1.17, 2.30, 1.17, ACCENT, 2.2)
    line(slide, 2.30, 1.17, 12.92, 1.17, HAIR, 0.75)
    footer(slide)''',
"header underline")

# 封面顶部条
rep('rect(s, 0, 0, SW, 0.12, SECONDARY)',
    'rect(s, 0, 0, SW, 0.055, ACCENT)\nrect(s, 11.30, 0, 2.03, 0.055, SECONDARY)',
    "cover topbar")

# 页脚左侧灰字加深，保证在浅青波浪上可读
rep('"福州理工学院 · 计算与信息科学学院", 9.5, False, MUTED)',
    '"福州理工学院 · 计算与信息科学学院", 9.5, False, BODY)',
    "footer color")

# 硬编码蓝色 -> 低饱和青蓝
for old, new, label in [
    ("RGBColor(0xBF, 0xD4, 0xF2)", "RGBColor(0xD7, 0xEA, 0xE8)", "light blue text"),
    ("RGBColor(0x4A, 0x76, 0xBE)", "RGBColor(0x74, 0xA6, 0xB2)", "dark divider"),
    ("RGBColor(0xD6, 0xE2, 0xF5)", "RGBColor(0xDA, 0xEA, 0xEA)", "pale blue text"),
    ("RGBColor(0xB9, 0xCB, 0xE8)", "RGBColor(0xAF, 0xCF, 0xD1)", "序号/圆点"),
    ("RGBColor(0x9D, 0xB6, 0xDD)", "RGBColor(0x8F, 0xBB, 0xC4)", "箭头"),
    ("RGBColor(0xC9, 0xD6, 0xEA)", "RGBColor(0xC5, 0xDA, 0xDC)", "虚线"),
]:
    n = src.count(old)
    if n == 0:
        raise SystemExit("COLOR MISSING: " + label)
    src = src.replace(old, new)
    print("color replaced:", label, "x", n)

with io.open(WD + r"\build_midterm_ppt.py", "w", encoding="utf-8") as f:
    f.write(src)
print("new script saved:", WD + r"\build_midterm_ppt.py")
