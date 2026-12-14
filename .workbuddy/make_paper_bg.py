# -*- coding: utf-8 -*-
"""生成第三款风格背景：纸纹米白 + 蓝绿波浪飘带（16:9，供 PPT 逐页铺底）。"""
import math
import random
from PIL import Image, ImageDraw

W, H = 1600, 900
random.seed(20261210)

img = Image.new("RGB", (W, H), (247, 244, 236))
px = img.load()

# 纸纹：轻微噪点 + 短纤维
for _ in range(42000):
    x = random.randrange(W)
    y = random.randrange(H)
    d = random.choice((-7, -5, -3, -2, 2, 3, 4, 6))
    r, g, b = px[x, y]
    px[x, y] = (
        max(0, min(255, r + d)),
        max(0, min(255, g + d)),
        max(0, min(255, b + d)),
    )

draw = ImageDraw.Draw(img)

# 右上角淡青色弧带（两条）
def arc_band(x0, y0, reach, drop, color):
    pts = [(W, 0), (W, int(y0 + drop))]
    for i in range(41):
        t = i / 40
        x = W - reach + t * reach
        y = y0 + drop * ((1 - t) ** 1.7)
        pts.append((int(x), int(y)))
    pts.append((W, 0))
    draw.polygon(pts, fill=color)

arc_band(W - 620, 150, 620, 240, (236, 243, 241))
arc_band(W - 470, 60, 470, 170, (223, 236, 235))

# 底部三层蓝绿波浪
def wave(ybase, amp, freq, phase, color):
    pts = [(0, H)]
    for x in range(0, W + 1, 5):
        y = ybase + amp * math.sin((x / W) * math.pi * freq + phase)
        pts.append((x, int(y)))
    pts.append((W, H))
    draw.polygon(pts, fill=color)

wave(772, 16, 2.0, 0.6, (206, 226, 219))   # 浅薄荷
wave(812, 20, 1.6, 2.1, (128, 183, 199))   # 青蓝
wave(852, 14, 2.4, 3.8, (52, 112, 158))    # 深蓝

# 波浪上方一条极淡的青色雾带，增强层次
mist = Image.new("RGBA", (W, H), (0, 0, 0, 0))
md = ImageDraw.Draw(mist)
for i in range(60):
    y = 700 + i
    alpha = int(26 * (1 - i / 60))
    md.line([(0, y), (W, y)], fill=(120, 180, 190, alpha))
img = Image.alpha_composite(img.convert("RGBA"), mist).convert("RGB")

out = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\.workbuddy\paper_wave_bg.png"
img.save(out)
print("saved:", out, img.size)
