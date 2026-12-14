# -*- coding: utf-8 -*-
import math
from pptx import Presentation
from pptx.util import Emu

p = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\中期检查答辩-鸿蒙校园生活服务系统.pptx"
prs = Presentation(p)
SW, SH = prs.slide_width / 914400, prs.slide_height / 914400
print("slides:", len(prs.slides), "size:", round(SW, 3), round(SH, 3))

def char_w(ch, size):
    if ord(ch) < 128:
        return size / 72 * 0.56
    return size / 72 * 1.0

problems = []
for si, slide in enumerate(prs.slides, 1):
    for sh in slide.shapes:
        try:
            l, t, w, h = sh.left / 914400, sh.top / 914400, sh.width / 914400, sh.height / 914400
        except Exception:
            continue
        if l < -0.01 or t < -0.01 or l + w > SW + 0.02 or t + h > SH + 0.02:
            problems.append("S%d 越界: %s (%.2f,%.2f,%.2f,%.2f)" % (si, sh.name, l, t, w, h))
        if not sh.has_text_frame:
            continue
        tf = sh.text_frame
        txt = tf.text.strip()
        if not txt:
            continue
        # estimate wrapped lines
        used_w = w - (tf.margin_left + tf.margin_right) / 914400
        used_h = h - (tf.margin_top + tf.margin_bottom) / 914400
        if used_w <= 0.05:
            continue
        total_h = 0
        for para in tf.paragraphs:
            text = "".join(r.text for r in para.runs)
            if not text:
                total_h += 4 / 72
                continue
            size = max([(r.font.size.pt if r.font.size else 12) for r in para.runs] or [12])
            wsum = sum(char_w(c, size) for c in text)
            lines = max(1, math.ceil(wsum / used_w))
            ls = para.line_spacing if isinstance(para.line_spacing, float) else 1.2
            total_h += lines * size * ls / 72
        if total_h > used_h + 0.22:
            problems.append("S%d 可能溢出: %s 需%.2f 可用%.2f | %s" % (si, sh.name, total_h, used_h, txt[:60].replace("\n", " ")))

for si, slide in enumerate(prs.slides, 1):
    if not slide.has_notes_slide or not slide.notes_slide.notes_text_frame.text.strip():
        problems.append("S%d 缺少演讲备注" % si)

print("problems:", len(problems))
for x in problems:
    print(x)
