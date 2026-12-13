# -*- coding: utf-8 -*-
"""生成中期检查答辩 PPT：鸿蒙校园生活服务系统"""
import os
from lxml import etree
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.enum.dml import MSO_LINE_DASH_STYLE
from pptx.oxml.ns import qn

# ---------- 规范 ----------
FONT = "微软雅黑"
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
WARN_BG = RGBColor(0xFC, 0xF0, 0xEF)

SW, SH = 13.333, 7.5
TOTAL = 18
OUT = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\中期检查答辩-鸿蒙校园生活服务系统.pptx"

prs = Presentation()
prs.slide_width = Inches(SW)
prs.slide_height = Inches(SH)

state = {"page": 0}


# ---------- 基础工具 ----------
def style_run(run, size=13, bold=False, color=BODY, font=FONT, italic=False):
    run.font.name = font
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.italic = italic
    run.font.color.rgb = color
    rPr = run._r.get_or_add_rPr()
    ea = rPr.find(qn("a:ea"))
    if ea is None:
        ea = etree.SubElement(rPr, qn("a:ea"))
    ea.set("typeface", font)


def text(slide, x, y, w, h, s, size=13, bold=False, color=BODY, align=PP_ALIGN.LEFT,
         anchor=MSO_ANCHOR.TOP, line_spacing=1.2, margins=(0, 0, 0, 0), font=FONT):
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = Inches(margins[0])
    tf.margin_right = Inches(margins[1])
    tf.margin_top = Inches(margins[2])
    tf.margin_bottom = Inches(margins[3])
    p = tf.paragraphs[0]
    p.alignment = align
    p.line_spacing = line_spacing
    r = p.add_run()
    r.text = s
    style_run(r, size, bold, color, font)
    return tb


def rich(slide, x, y, w, h, paras, anchor=MSO_ANCHOR.TOP, margins=(0, 0, 0, 0)):
    """paras: [{"runs":[(text,size,bold,color)], "align":..., "space_after":..., "line_spacing":...}]"""
    tb = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = Inches(margins[0])
    tf.margin_right = Inches(margins[1])
    tf.margin_top = Inches(margins[2])
    tf.margin_bottom = Inches(margins[3])
    first = True
    for para in paras:
        p = tf.paragraphs[0] if first else tf.add_paragraph()
        first = False
        p.alignment = para.get("align", PP_ALIGN.LEFT)
        p.line_spacing = para.get("line_spacing", 1.2)
        p.space_after = Pt(para.get("space_after", 0))
        p.space_before = Pt(para.get("space_before", 0))
        for (t, size, bold, color) in para["runs"]:
            r = p.add_run()
            r.text = t
            style_run(r, size, bold, color)
    return tb


def shape(slide, kind, x, y, w, h, fill=None, line=None, line_w=0.75, radius=None):
    sp = slide.shapes.add_shape(kind, Inches(x), Inches(y), Inches(w), Inches(h))
    sp.shadow.inherit = False
    if fill is None:
        sp.fill.background()
    else:
        sp.fill.solid()
        sp.fill.fore_color.rgb = fill
    if line is None:
        sp.line.fill.background()
    else:
        sp.line.color.rgb = line
        sp.line.width = Pt(line_w)
    if radius is not None and kind == MSO_SHAPE.ROUNDED_RECTANGLE:
        sp.adjustments[0] = radius
    tf = sp.text_frame
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    tf.word_wrap = True
    return sp


def rect(slide, x, y, w, h, fill, line=None, line_w=0.75):
    return shape(slide, MSO_SHAPE.RECTANGLE, x, y, w, h, fill, line, line_w)


def rrect(slide, x, y, w, h, fill, line=None, line_w=0.75, radius=0.06):
    return shape(slide, MSO_SHAPE.ROUNDED_RECTANGLE, x, y, w, h, fill, line, line_w, radius)


def oval(slide, x, y, w, h, fill, line=None, line_w=0.75):
    return shape(slide, MSO_SHAPE.OVAL, x, y, w, h, fill, line, line_w)


def line(slide, x1, y1, x2, y2, color=HAIR, width=0.75, dash=None, head=False):
    conn = slide.shapes.add_connector(MSO_CONNECTOR.STRAIGHT, Inches(x1), Inches(y1), Inches(x2), Inches(y2))
    conn.line.color.rgb = color
    conn.line.width = Pt(width)
    if dash is not None:
        conn.line.dash_style = dash
    if head:
        ln = conn.line._get_or_add_ln()
        tail = etree.SubElement(ln, qn("a:tailEnd"))
        tail.set("type", "triangle")
        tail.set("w", "med")
        tail.set("len", "med")
    return conn


def blank(prs):
    s = prs.slides.add_slide(prs.slide_layouts[6])
    bg = s.background.fill
    bg.solid()
    bg.fore_color.rgb = WHITE
    return s


def header(slide, title, kicker):
    state["page"] += 1
    rect(slide, 0, 0, SW, 0.10, SECONDARY)
    rect(slide, 12.73, 0, 0.60, 0.10, ACCENT)
    text(slide, 0.42, 0.30, 9.6, 0.50, title, 25, True, PRIMARY)
    text(slide, 0.44, 0.84, 9.4, 0.24, kicker, 10.5, False, MUTED)
    text(slide, 8.85, 0.36, 4.05, 0.24, "鸿蒙校园生活服务系统 · 中期检查", 9.5, False, MUTED, PP_ALIGN.RIGHT)
    line(slide, 0.42, 1.17, 12.92, 1.17, HAIR, 0.75)
    footer(slide)


def footer(slide):
    text(slide, 0.42, 7.05, 6.2, 0.20, "福州理工学院 · 计算与信息科学学院", 9.5, False, MUTED)
    text(slide, 9.42, 7.03, 3.5, 0.22, "%02d / %d" % (state["page"], TOTAL), 10, True, PRIMARY, PP_ALIGN.RIGHT)


def note(slide, s):
    slide.notes_slide.notes_text_frame.text = s


def pill(slide, x, y, w, h, label, fill=LIGHT2, color=SECONDARY, size=9.5, bold=True, line_c=None):
    rrect(slide, x, y, w, h, fill, line_c, 0.6, 0.5)
    text(slide, x, y, w, h, label, size, bold, color, PP_ALIGN.CENTER, MSO_ANCHOR.MIDDLE)


def card(slide, x, y, w, h, title, body, badge=None, fill=LIGHT, title_size=15, body_size=11.5,
         accent=True, title_color=PRIMARY, body_color=BODY):
    rrect(slide, x, y, w, h, fill)
    if accent:
        rect(slide, x, y + 0.22, 0.055, h - 0.44, SECONDARY)
    tw = w - 0.52 - (0.75 if badge else 0)
    text(slide, x + 0.26, y + 0.17, tw, 0.34, title, title_size, True, title_color)
    if badge:
        pill(slide, x + w - 0.88, y + 0.18, 0.68, 0.24, badge, LIGHT2, SECONDARY, 8)
    text(slide, x + 0.26, y + 0.58, w - 0.50, h - 0.66, body, body_size, False, body_color, line_spacing=1.28)


def stat(slide, x, y, w, number, unit, label, num_size=25):
    rich(slide, x, y, w, 0.46, [{"runs": [(number, num_size, True, SECONDARY), (unit, 10.5, False, BODY)]}])
    text(slide, x, y + 0.46, w, 0.24, label, 10, False, MUTED)


def section_label(slide, x, y, w, label, color=ACCENT):
    text(slide, x, y, w, 0.22, label, 9.5, True, color)


# ============================================================
# S1 封面
# ============================================================
s = blank(prs)
state["page"] = 1
rect(s, 0, 0, SW, 0.12, SECONDARY)

# 右侧：模拟器实拍学生首页（按原始比例放置，不拉伸）
shot = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\.screenshots\student-home-rounded.png"
shot_h = 5.90
shot_w = shot_h * 1320 / 2856
shot_x = 9.42 + (3.22 - shot_w) / 2
shot_y = 1.07
rrect(s, shot_x - 0.055, shot_y - 0.055, shot_w + 0.11, shot_h + 0.11, WHITE, BORDER, 1.0, 0.13)
s.shapes.add_picture(shot, Inches(shot_x), Inches(shot_y), height=Inches(shot_h))

# 左侧文字
pill(s, 0.95, 0.92, 3.55, 0.34, "本科毕业设计（论文） · 中期检查", LIGHT2, SECONDARY, 10.5)
text(s, 0.95, 1.50, 8.2, 0.62, "基于 HarmonyOS 的", 38, True, PRIMARY)
text(s, 0.95, 2.10, 8.3, 0.62, "校园生活服务系统设计与实现", 38, True, PRIMARY)
text(s, 0.97, 2.95, 8.1, 0.28, "Design and Implementation of a Campus Life Service System Based on HarmonyOS",
     10.5, False, MUTED, font="Times New Roman")
rect(s, 0.97, 3.35, 1.35, 0.035, ACCENT)
text(s, 0.97, 3.58, 8.0, 0.26, "HarmonyOS NEXT 双端 App · Spring Boot 后端 · Vue3 管理端", 11.5, True, SECONDARY)

info = [
    ("学　　院", "计算与信息科学学院"),
    ("专　　业", "计算机科学与技术（2023 级）"),
    ("汇 报 人", "陈浩轩 · 2301132003"),
    ("指导教师", "张扬嵩"),
]
for i, (k, v) in enumerate(info):
    cx = 0.97 if i % 2 == 0 else 4.55
    cy = 4.55 + (i // 2) * 0.72
    text(s, cx, cy, 0.85, 0.24, k, 9.5, False, MUTED)
    text(s, cx + 0.88, cy - 0.03, 2.65, 0.30, v, 12, True, TEXT)

line(s, 0.97, 6.30, 8.4, 6.30, HAIR, 0.75)
text(s, 0.97, 6.45, 3.4, 0.24, "2026 年 12 月", 10.5, True, SECONDARY)
text(s, 4.55, 6.45, 4.0, 0.24, "福州理工学院 · 计算与信息科学学院", 10.5, False, MUTED)
note(s, "开场（约25秒）：各位老师好，我是计算机科学与技术2023级的陈浩轩，学号2301132003，指导教师是张扬嵩老师。我的题目是《基于HarmonyOS的校园生活服务系统设计与实现》。下面我先用10分钟汇报进展，再用4分钟现场演示，最后留1分钟缓冲。")

# ============================================================
# S2 目录
# ============================================================
s = blank(prs)
state["page"] = 2
rect(s, 0, 0, SW, 0.10, SECONDARY)
rrect(s, 0.42, 1.28, 3.18, 5.42, LIGHT)
rect(s, 0.42, 1.28, 0.075, 5.42, SECONDARY)
text(s, 0.78, 1.58, 2.4, 0.28, "CONTENTS", 14, True, ACCENT)
text(s, 0.78, 1.90, 2.4, 0.48, "目录", 27, True, PRIMARY)
line(s, 0.78, 2.50, 3.12, 2.50, BORDER, 1.0)
text(s, 0.78, 2.70, 2.60, 1.10, "15 分钟中期检查：10 分钟汇报 + 4 分钟现场演示 + 1 分钟缓冲。",
     11.5, False, BODY, line_spacing=1.35)
text(s, 0.78, 4.35, 2.4, 0.22, "汇 报 人", 9, False, MUTED)
text(s, 0.78, 4.58, 2.4, 0.26, "陈浩轩", 11.5, True, TEXT)
text(s, 0.78, 4.92, 2.4, 0.22, "学　　号", 9, False, MUTED)
text(s, 0.78, 5.15, 2.4, 0.26, "2301132003", 11.5, True, TEXT)
text(s, 0.78, 5.49, 2.4, 0.22, "时　　间", 9, False, MUTED)
text(s, 0.78, 5.72, 2.4, 0.26, "2026 年 12 月", 11.5, True, TEXT)
text(s, 0.78, 6.18, 2.55, 0.36, "参考：开题报告（2026-10-11）", 8.5, False, MUTED)

entries = [
    ("01", "选题背景与意义", "入口太散，想做一个统一入口"),
    ("02", "系统架构与技术选型", "鸿蒙双端 + Spring Boot + Vue3 管理端"),
    ("03", "核心功能与三端配合", "调课审批、AI 助手、管理端"),
    ("04", "数据库设计", "三种身份分开，59 张业务表 + 3 张身份表 + 2 张 AI 会话表"),
    ("05", "已完成进度与演示", "已经跑通的清单和 4 分钟演示安排"),
    ("06", "存在问题与下一步计划", "还没做完的、怎么补、什么时候交"),
]
ey = 1.30
for num, title, desc in entries:
    rrect(s, 3.94, ey, 8.98, 0.80, WHITE, BORDER, 0.9, 0.05)
    text(s, 4.12, ey + 0.18, 0.62, 0.42, num, 19, True, RGBColor(0xB9, 0xCB, 0xE8))
    text(s, 4.82, ey + 0.11, 6.9, 0.30, title, 14.5, True, PRIMARY)
    text(s, 4.82, ey + 0.44, 7.7, 0.24, desc, 10, False, BODY)
    text(s, 12.42, ey + 0.20, 0.35, 0.36, "›", 20, True, ACCENT)
    ey += 0.90
footer(s)
note(s, "目录（约10秒）：汇报分六部分：背景、架构选型、核心功能与三端配合、数据库、进度与演示、问题与计划。重点是第三部分的调课流程，三个端都能走通。")

# ============================================================
# S3 选题背景
# ============================================================
s = blank(prs)
header(s, "选题背景：服务很多，入口很散", "01 · 选题背景与意义")
pains = [
    ("入口分散", "课表、校园卡、资讯、失物招领分属不同系统和页面，办一件事要来回切。"),
    ("身份割裂", "学生、教师、管理员各有一套账号和权限，没有统一登录入口。"),
    ("流程线下", "调课、请假、社团创建还靠纸质表或群里问，办到哪一步不清楚。"),
    ("端侧缺位", "校园应用大多是 H5 或小程序，用 HarmonyOS 原生做的案例不多。"),
]
for i, (t, b) in enumerate(pains):
    cx = 0.42 + (i % 2) * 4.28
    cy = 1.42 + (i // 2) * 1.82
    card(s, cx, cy, 4.05, 1.66, t, b, body_size=11.5)

rrect(s, 9.00, 1.42, 3.92, 3.48, SECONDARY)
text(s, 9.28, 1.66, 3.4, 0.24, "核 心 矛 盾", 9.5, True, RGBColor(0xBF, 0xD4, 0xF2))
text(s, 9.28, 1.98, 3.30, 1.35, "不是功能不够，\n而是入口太散、\n身份不统一。", 21, True, WHITE, line_spacing=1.35)
line(s, 9.28, 3.52, 12.05, 3.52, RGBColor(0x4A, 0x76, 0xBE), 0.75)
text(s, 9.28, 3.70, 3.30, 0.94, "把课表、校园卡、办事、资讯四类高频场景放进一个 App，是我这期想先做的事。",
     11.5, False, RGBColor(0xD6, 0xE2, 0xF5), line_spacing=1.35)

rrect(s, 0.42, 5.42, 12.50, 1.02, LIGHT)
for i, (num, lab) in enumerate([("6 类", "高频校园事务"), ("3 类", "身份与权限"), ("4 个", "分散业务域"), ("0 个", "统一身份入口")]):
    stat(s, 0.75 + i * 3.05, 5.57, 2.5, num, "", lab, 23)
text(s, 0.44, 6.62, 12.4, 0.24, "我的做法：一套后端 + 一个鸿蒙 App + 一个管理端，共用同一份数据和权限。",
     11, True, PRIMARY)
note(s, "背景（约40秒）：校园里高频事务并不少，但入口非常分散：课表在教务、余额在一卡通、通知在群、失物在表白墙。更深层的问题是三类身份各有一套数据和权限。所以我确定的目标不是再多做一个功能页，而是把入口收拢到一个 App 里：一套后端、一个学生/教师共用的鸿蒙 App、一个管理端。")

# ============================================================
# S4 意义与目标
# ============================================================
s = blank(prs)
header(s, "研究意义与建设目标", "01 · 选题背景与意义")
meanings = [
    ("01", "实践意义", "少装几个 App、少切几个小程序；学生和教师共用一个安装包，发一次就行。", "1 个安装包 · 2 类角色", "统一入口 · 一套安装包"),
    ("02", "技术意义", "把 HarmonyOS NEXT 原生开发、前后端分离、JWT 三级权限和 AI 工具调用这一整套跑通了。", "124 个接口 · 64 张表", "原生 + 前后端分离 · 能复用"),
    ("03", "工程意义", "留下了 12 个鸿蒙模块、26 个 Controller 的分层后端和 9 页管理端，后面加功能有地方放。", "12 个模块 · 9 个管理页", "分层清楚 · 好接着做"),
]
for i, (num, title, body, metric, foot) in enumerate(meanings):
    x = 0.42 + i * 4.25
    rrect(s, x, 1.42, 4.00, 3.55, LIGHT)
    rect(s, x, 1.42, 4.00, 0.055, ACCENT)
    text(s, x + 0.28, 1.66, 0.55, 0.26, num, 10.5, True, ACCENT)
    text(s, x + 0.28, 1.98, 3.45, 0.34, title, 19, True, PRIMARY)
    text(s, x + 0.28, 2.44, 3.42, 1.02, body, 11.5, False, BODY, line_spacing=1.40)
    line(s, x + 0.28, 3.48, x + 3.70, 3.48, HAIR, 0.75)
    text(s, x + 0.28, 3.58, 3.45, 0.30, metric, 13.5, True, SECONDARY)
    line(s, x + 0.28, 4.16, x + 3.70, 4.16, BORDER, 1.0)
    text(s, x + 0.28, 4.32, 3.45, 0.24, foot, 9, True, SECONDARY)

rrect(s, 0.42, 5.22, 12.50, 1.38, LIGHT2)
text(s, 0.72, 5.40, 2.4, 0.24, "建 设 目 标", 9, True, SECONDARY)
text(s, 0.72, 5.66, 11.9, 0.30, "目标不是再做一个页面，而是把“端 — 云 — 管”这三段跑通，让同一份数据在三个端上对得上。",
     14.5, True, PRIMARY)
text(s, 0.72, 6.10, 11.9, 0.24, "衡量标准：学生能办事、教师能审批、管理员能管；主要流程都走真实接口，演示数据如实标出来。",
     10.5, False, BODY)
note(s, "意义（约30秒）：实践上是一个入口，技术上把鸿蒙原生加前后端分离这套组合跑通了，工程上留下了能接着用的底子。目标不是堆页面，而是端、云、管三段的数据能对上。")

# ============================================================
# S5 系统架构
# ============================================================
s = blank(prs)
header(s, "系统架构：端、云、管三块怎么分工", "02 · 系统架构与技术选型")

# 分层背景
layers = [
    (1.38, 1.05, "客户端层", "CLIENT"),
    (3.10, 0.62, "接入层", "ACCESS"),
    (4.40, 1.18, "服务层", "SERVICE"),
    (5.72, 1.05, "数据与外部", "DATA / EXT"),
]
for y, h, name, en in layers:
    rrect(s, 0.42, y, 8.30, h, LIGHT)
    text(s, 0.58, y + 0.12, 0.95, 0.24, name, 9, True, PRIMARY)
    text(s, 0.58, y + 0.36, 0.95, 0.20, en, 7.5, False, MUTED)

# 客户端层
cli = [("鸿蒙学生端", "ArkTS / ArkUI · 学生端页面"), ("鸿蒙教师端", "同一个安装包 · 按身份切 Tab"), ("Vue3 管理端", "Element Plus · 9 个页面")]
for i, (t, sub) in enumerate(cli):
    x = 1.62 + i * 2.36
    rrect(s, x, 1.48, 2.18, 0.82, WHITE, BORDER, 0.9, 0.06)
    text(s, x + 0.14, 1.57, 1.95, 0.24, t, 10.5, True, PRIMARY)
    text(s, x + 0.14, 1.84, 1.95, 0.34, sub, 8.2, False, BODY, line_spacing=1.15)

# 接入层
rrect(s, 1.62, 3.14, 6.94, 0.50, WHITE, BORDER, 0.9, 0.05)
text(s, 1.78, 3.24, 6.6, 0.28, "REST / JSON　·　JWT 拦截器（7 天）　·　统一返回格式　·　AdminGuard 角色校验",
     9.5, True, BODY)

# 服务层
svc = [("26 个 Controller", "124 个接口"), ("业务逻辑", "课表 / 卡片 / 审批 / AI"), ("AOP 操作日志", "管理端改数据留记录"), ("AI 工具清单", "8 类只读查询")]
for i, (t, sub) in enumerate(svc):
    x = 1.62 + i * 1.75
    rrect(s, x, 4.50, 1.63, 0.96, WHITE, BORDER, 0.9, 0.06)
    text(s, x + 0.12, 4.60, 1.42, 0.24, t, 9.5, True, PRIMARY)
    text(s, x + 0.12, 4.88, 1.42, 0.44, sub, 8, False, BODY, line_spacing=1.15)

# 数据层
data = [("MySQL 8.0", "64 张表 · utf8mb4"), ("本地文件存储", "uploads / 头像 / 广场配图"), ("GLM-4-Flash", "公网 API · Function Calling")]
for i, (t, sub) in enumerate(data):
    x = 1.62 + i * 2.36
    rrect(s, x, 5.82, 2.18, 0.82, WHITE, BORDER, 0.9, 0.06)
    text(s, x + 0.14, 5.91, 1.95, 0.24, t, 10.5, True, PRIMARY)
    text(s, x + 0.14, 6.18, 1.95, 0.36, sub, 8.2, False, BODY, line_spacing=1.15)

# 层间双向箭头
for y in [2.43, 3.72, 5.58]:
    shape(s, MSO_SHAPE.UP_DOWN_ARROW, 4.42, y, 0.22, 0.24, RGBColor(0x9D, 0xB6, 0xDD))
text(s, 4.70, 2.40, 1.3, 0.22, "HTTPS", 7.5, False, MUTED)

# 右侧技术栈
rrect(s, 9.00, 1.38, 3.90, 5.40, WHITE, BORDER, 1.0, 0.05)
text(s, 9.24, 1.56, 3.4, 0.26, "技术栈", 12, True, PRIMARY)
text(s, 9.24, 1.84, 3.4, 0.20, "TECH STACK", 7.5, False, MUTED)
stack = [
    ("客户端", "HarmonyOS NEXT · API 24"),
    ("后端", "Spring Boot 3.2.5 · JDK 21"),
    ("持久层", "MyBatis-Plus 3.5.5 · Druid"),
    ("数据库", "MySQL 8.0 · utf8mb4"),
    ("鉴权", "JJWT 0.12.5 · BCrypt"),
    ("管理端", "Vue 3 · Vite · Element Plus"),
    ("AI", "智谱 GLM-4-Flash"),
]
sy = 2.20
for k, v in stack:
    text(s, 9.24, sy, 0.82, 0.24, k, 8.5, False, MUTED)
    text(s, 10.02, sy - 0.01, 2.72, 0.24, v, 9.5, True, BODY)
    line(s, 9.24, sy + 0.36, 12.62, sy + 0.36, HAIR, 0.6)
    sy += 0.48
text(s, 9.24, 5.72, 3.4, 0.72, "部署：Docker Compose\nMySQL 3307 → 容器 3306；后端 8080，前缀 /api",
     8.5, False, MUTED, line_spacing=1.3)
note(s, "架构（约55秒）：分三层。客户端是鸿蒙学生端、教师端和管理端，学生教师共用一个安装包；接入层统一做 JWT 拦截、统一返回格式和角色校验；服务层 26 个 Controller、124 个接口；数据层 MySQL 64 张表，外加文件存储和 GLM。右侧是具体版本。")

# ============================================================
# S6 技术选型
# ============================================================
s = blank(prs)
header(s, "技术选型和为什么这么选", "02 · 系统架构与技术选型")
rows = [
    ("客户端", "HarmonyOS NEXT API 24 · ArkTS / ArkUI", "原生写法，一套代码手机和平板都能用；按功能拆成 12 个模块，改一块不容易影响别的。"),
    ("后端", "Spring Boot 3.2.5 · JDK 21 · MyBatis-Plus 3.5.5", "分层清楚、资料多；调课审批要同时改几张表，用事务能保证要么全成功、要么全不改。"),
    ("数据库", "MySQL 8.0 · Druid · utf8mb4", "审批和课表适合用 MySQL；三种身份分开建表，64 张表按业务分。"),
    ("鉴权", "JJWT 0.12.5 · BCrypt · 自研拦截器", "没上完整的 Spring Security，自己对它不熟，用 JWT 拦截器加 BCrypt 更简单也够用；顺便支持首次登录强制改密。"),
    ("管理端", "Vue 3 · Vite · Element Plus", "9 个页面搭得快；前端路由守卫加后端 AdminGuard，两边都拦一次。"),
    ("AI", "智谱 GLM-4-Flash · Function Calling", "8 类只读工具查真实数据，模型不能乱编；最多 5 轮工具调用，防止一直转圈。"),
]
tbl_x, tbl_y, tbl_w = 0.42, 1.38, 12.50
tbl = s.shapes.add_table(len(rows) + 1, 3, Inches(tbl_x), Inches(tbl_y), Inches(tbl_w), Inches(4.55)).table
tbl.first_row = False
tbl.horz_banding = False
tbl.columns[0].width = Inches(1.30)
tbl.columns[1].width = Inches(4.65)
tbl.columns[2].width = Inches(6.55)
tbl.rows[0].height = Inches(0.50)
for r in range(1, len(rows) + 1):
    tbl.rows[r].height = Inches(0.67)

headers = ["层　次", "选　型", "取舍理由"]
for j, htxt in enumerate(headers):
    c = tbl.cell(0, j)
    c.fill.solid()
    c.fill.fore_color.rgb = SECONDARY
    c.margin_left = Inches(0.16)
    c.margin_right = Inches(0.12)
    c.margin_top = Inches(0.05)
    c.margin_bottom = Inches(0.05)
    c.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = c.text_frame.paragraphs[0]
    p.alignment = PP_ALIGN.LEFT
    r = p.add_run()
    r.text = htxt
    style_run(r, 11, True, WHITE)

for i, (a, b, c) in enumerate(rows):
    for j, val in enumerate([a, b, c]):
        cell = tbl.cell(i + 1, j)
        cell.fill.solid()
        cell.fill.fore_color.rgb = WHITE if i % 2 == 0 else LIGHT
        cell.margin_left = Inches(0.16)
        cell.margin_right = Inches(0.14)
        cell.margin_top = Inches(0.04)
        cell.margin_bottom = Inches(0.04)
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = cell.text_frame.paragraphs[0]
        p.line_spacing = 1.15
        r = p.add_run()
        r.text = val
        if j == 0:
            style_run(r, 10.5, True, PRIMARY)
        elif j == 1:
            style_run(r, 10, True, BODY)
        else:
            style_run(r, 10, False, BODY)

text(s, 0.44, 6.18, 12.4, 0.52, "原则：端上必须原生，后端分层，管理端够用就行；先保证能跑、能演示，没有为了显得高级去堆技术。",
     10.5, True, PRIMARY)
text(s, 0.44, 6.56, 12.4, 0.24, "版本均取自工程实际配置：build-profile.json5 / pom.xml / package.json，可在答辩现场核对。",
     9, False, MUTED)
note(s, "选型（约35秒）：端上必须原生，所以用 ArkTS；后端用 Spring Boot 加 MyBatis-Plus，主要是事务和开发效率；鉴权这块我对 Spring Security 不熟，就没硬上，改用 JWT 拦截器加 BCrypt，简单也够用；AI 用 GLM 的函数调用查真实数据。")

# ============================================================
# S7 功能全景
# ============================================================
s = blank(prs)
header(s, "功能清单：两个 App 端、一个后台", "03 · 核心功能与三端配合")
cols = [
    ("学生端 App", "STUDENT", ["登录 / 强制改密", "首页聚合（卡余额 / 今日课 / 资讯）", "课表周视图", "校园卡：充值 / 挂失 / 流水", "校园广场：发帖 / 点赞 / 评论", "社团：加入 / 创建申请", "失物招领", "AI 校园助手"]),
    ("教师端 App", "TEACHER", ["工作台（今日授课 / 待办）", "课表 / 调课申请", "请假审批", "作业发布", "我的教学班级", "AI 校园助手", "个人中心"]),
    ("管理端 Web", "ADMIN", ["登录 / 仪表盘", "用户管理：Excel 导入", "班级管理：批量分班", "课表管理：导入 / 调课审批", "公告管理", "社团管理", "广场管理", "操作日志"]),
]
for i, (name, en, items) in enumerate(cols):
    x = 0.42 + i * 4.21
    rrect(s, x, 1.38, 3.95, 4.48, LIGHT)
    rect(s, x, 1.38, 3.95, 0.055, SECONDARY)
    text(s, x + 0.26, 1.54, 2.4, 0.30, name, 14.5, True, PRIMARY)
    text(s, x + 0.26, 1.86, 1.8, 0.20, en, 7.5, False, MUTED)
    text(s, x + 3.10, 1.60, 0.62, 0.24, "%d 项" % len(items), 9, True, ACCENT, PP_ALIGN.RIGHT)
    line(s, x + 0.26, 2.14, x + 3.70, 2.14, BORDER, 1.0)
    iy = 2.26
    for it in items:
        rect(s, x + 0.28, iy + 0.12, 0.065, 0.065, ACCENT)
        text(s, x + 0.44, iy, 3.22, 0.30, it, 10, False, BODY)
        iy += 0.43

rrect(s, 0.42, 6.02, 12.50, 0.58, LIGHT2)
text(s, 0.66, 6.16, 12.0, 0.30, "规模：12 个鸿蒙模块 · 43 个页面 · 26 个 Controller · 124 个接口 · 64 张表 · 9 个管理页面",
     11.5, True, PRIMARY)
text(s, 0.44, 6.68, 12.4, 0.22, "注：成绩、考试、图书馆、校历现在是演示数据，不算已完成；第 14、16 页会说明。",
     8.5, False, MUTED)
note(s, "功能清单（约30秒）：学生端 8 个主要功能，教师端 7 个，管理端 8 个功能页加登录共 9 页。规模是 43 个页面、124 个接口、64 张表。这里先看整体，下面挑重点讲。")

# ============================================================
# S8 学生端
# ============================================================
s = blank(prs)
header(s, "学生端：平时最常用的 4 个场景", "03 · 核心功能与三端配合")
cards = [
    ("首页聚合", "首页一次把卡余额、今天的课和资讯都取回来，三类数据都走真实接口。"),
    ("课表周视图", "可以按周翻，今天高亮；老师调课审批通过后，学生下拉刷新就能看到新的时间和教室。"),
    ("校园卡", "充值、挂失、消费流水都走真实接口；余额和流水马上更新，挂失后状态也会同步。"),
    ("校园生活", "广场能发帖、点赞、评论；社团能加入和申请创建；失物招领能发布和搜索。失物配图还没做，目前先发文字。"),
]
for i, (t, b) in enumerate(cards):
    x = 0.42 + (i % 2) * 6.39
    y = 1.38 + (i // 2) * 2.02
    card(s, x, y, 6.11, 1.86, t, b, badge="跑通了", body_size=11.5)

rrect(s, 0.42, 5.66, 12.50, 0.86, LIGHT2)
rect(s, 0.42, 5.66, 0.075, 0.86, SECONDARY)
text(s, 0.72, 5.79, 11.9, 0.24, "设计取舍", 9, True, SECONDARY)
text(s, 0.72, 6.02, 11.9, 0.26, "学生和教师共用一个安装包：登录后按身份切换底部 Tab，不用维护两套鸿蒙工程。",
     11.5, True, PRIMARY)
text(s, 0.44, 6.68, 12.4, 0.22, "演示顺序：登录 → 首页 → 课表 → 校园卡充值 / 流水 → 广场发帖 → 失物招领。",
     9, False, MUTED)
note(s, "学生端（约45秒）：四个场景。首页是聚合接口，一次拿余额、今天的课和资讯；课表周视图支持按周翻；校园卡充值、挂失和流水都是真实写库；生活侧广场、社团、失物招领都能用，失物配图这块还没做。学生和教师共用一个安装包，登录后按身份切 Tab。")

# ============================================================
# S9 教师端
# ============================================================
s = blank(prs)
header(s, "教师端：上课、审批、调课都在一个 App 里", "03 · 核心功能与三端配合")
tcards = [
    ("工作台", "今天上什么课、有几条请假和调课待处理，登录后一屏看完。"),
    ("请假审批", "看学生请假的事由和时间，点通过或驳回，状态会写回；学生申请页刚写完，还在联调。"),
    ("作业发布", "按班级发作业，写截止时间和要求；老师这边能用，学生提交页还没做。"),
    ("调课申请", "填新的时间、地点和原因；同一门课同时只能有 1 条待审批，办到哪一步能看见。"),
]
for i, (t, b) in enumerate(tcards):
    x = 0.42 + (i % 2) * 6.39
    y = 1.38 + (i // 2) * 2.02
    card(s, x, y, 6.11, 1.86, t, b, badge="跑通了", body_size=11.5)

rrect(s, 0.42, 5.66, 12.50, 0.86, SECONDARY)
text(s, 0.72, 5.79, 11.9, 0.24, "三端重点", 9, True, RGBColor(0xBF, 0xD4, 0xF2))
text(s, 0.72, 6.02, 11.9, 0.26, "老师申请 → 管理端审批 → 学生刷新课表，这是这期唯一一条三个端都能走通的流程。",
     11.5, True, WHITE)
text(s, 0.44, 6.68, 12.4, 0.22, "教师端没有单独安装包；登录和 JWT 跟学生端一样，只是角色和 Tab 不同。",
     9, False, MUTED)
note(s, "教师端（约40秒）：工作台、请假审批、作业发布、调课申请。请假和作业都有后端接口和真实数据。最关键是调课，它不是单端功能，要三个端一起改，下一页用时序图展开。")

# ============================================================
# S10 跨端时序图
# ============================================================
s = blank(prs)
header(s, "一次调课怎么同步到学生课表", "03 · 核心功能与三端配合")

actors = [
    ("教师端 App", "发起申请 / 查看状态", 0.60),
    ("后端服务", "CourseChangeService", 3.90),
    ("管理端 Web", "课表管理 → 调课审批", 7.20),
    ("学生端 App", "刷新课表", 10.50),
]
centers = [1.75, 5.05, 8.35, 11.65]
for (name, sub, x), cx in zip(actors, centers):
    rrect(s, x, 1.36, 2.30, 0.62, LIGHT, BORDER, 1.0, 0.07)
    rect(s, x, 1.36, 2.30, 0.05, SECONDARY)
    text(s, x, 1.47, 2.30, 0.24, name, 10.5, True, PRIMARY, PP_ALIGN.CENTER)
    text(s, x, 1.72, 2.30, 0.20, sub, 7.5, False, MUTED, PP_ALIGN.CENTER)
for cx in centers:
    line(s, cx, 1.98, cx, 5.88, RGBColor(0xC9, 0xD6, 0xEA), 0.9, MSO_LINE_DASH_STYLE.DASH)

# ① 提交申请
line(s, 1.75, 2.50, 5.00, 2.50, SECONDARY, 1.5, head=True)
rich(s, 1.90, 2.06, 3.05, 0.40, [
    {"runs": [("① 提交调课申请", 9.5, True, PRIMARY)], "line_spacing": 1.1},
    {"runs": [("POST /course/change/apply（新时间 / 地点 + 原因）", 8.2, False, BODY)], "line_spacing": 1.1},
])

# ② 落库
line(s, 5.05, 3.02, 5.22, 3.02, MUTED, 1.0, MSO_LINE_DASH_STYLE.DASH, head=True)
rrect(s, 5.22, 2.88, 2.72, 0.38, WHITE, BORDER, 0.8, 0.05)
text(s, 5.32, 2.94, 2.55, 0.30, "② 写入 course_change_request（pending）", 8.3, False, BODY)

# ③ 查询
line(s, 8.35, 3.62, 5.10, 3.62, SECONDARY, 1.4, head=True)
text(s, 5.30, 3.31, 3.32, 0.26, "③ 查询待审批　GET /admin/course/change/list", 8.6, True, PRIMARY)

# ④ 审批
line(s, 8.35, 4.22, 5.10, 4.22, SECONDARY, 1.4, head=True)
text(s, 5.30, 3.91, 3.45, 0.26, "④ 审批通过　PUT /admin/course/change/{id}/review", 8.6, True, PRIMARY)

# ⑤ 事务同步
line(s, 5.05, 4.66, 5.22, 4.66, MUTED, 1.0, MSO_LINE_DASH_STYLE.DASH, head=True)
rrect(s, 5.22, 4.52, 3.05, 0.54, LIGHT2, BORDER, 0.8, 0.05)
text(s, 5.32, 4.58, 2.86, 0.44, "⑤ 同一事务更新：申请状态 + teacher_course + student_course", 8.3, False, BODY, line_spacing=1.2)

# ⑥ 学生刷新
line(s, 5.05, 5.42, 11.55, 5.42, ACCENT, 1.6, head=True)
rich(s, 8.55, 5.02, 3.10, 0.36, [
    {"runs": [("⑥ 刷新课表", 9.5, True, ACCENT), ("　GET /course/listByWeek", 8.2, False, MUTED)]},
])

# 底部说明
pill(s, 0.42, 5.98, 3.55, 0.32, "驳回：只改状态，课表不动", WARN_BG, WARN, 9)
pill(s, 4.12, 5.98, 3.35, 0.32, "限制：同一门课只能有 1 条待审批", LIGHT, SECONDARY, 9)
pill(s, 7.62, 5.98, 3.10, 0.32, "中途失败：三张表一起回滚", LIGHT, SECONDARY, 9)

text(s, 0.44, 6.42, 12.4, 0.50, "怎么找到要改的记录：学生课表按「课程名 + 老师 + 原时间 + 原教室」找同班那条再改；教师课表直接按 courseId 改。",
     9.5, False, BODY, line_spacing=1.3)
text(s, 0.44, 6.84, 12.4, 0.20, "入口：教师端「课表 → 调课申请」；管理端「课表管理 → 调课审批」。",
     8, False, MUTED)
note(s, "调课时序（约60秒，重点）：教师端提交申请，后端先校验这门课属于本人、且没有 pending 申请，然后落库为 pending；管理端按状态查询，审批通过后，后端在一个事务里做三件事：更新申请单、更新教师课表、按课程名加教师加原时间教室匹配并更新学生课表。学生下次刷新就能看到新安排。驳回则只改状态，课表不动。这里靠本地事务保证一致，任何一步失败就整体回滚。")

# ============================================================
# S11 AI 助手
# ============================================================
s = blank(prs)
header(s, "AI 助手：查的是真实数据，换设备也能接着聊", "03 · 核心功能与三端配合")
pipeline = [
    ("鸿蒙会话页", "流式对话 UI"),
    ("/ai/chat", "JWT 身份校验"),
    ("AiChatService", "组装上下文"),
    ("GLM-4-Flash", "Function Calling"),
    ("8 类只读工具", "课表 / 余额 / 失物 …"),
]
pw, gap = 2.18, 0.40
for i, (t, sub) in enumerate(pipeline):
    x = 0.42 + i * (pw + gap)
    rrect(s, x, 1.38, pw, 0.92, LIGHT if i < 4 else LIGHT2, BORDER, 0.9, 0.07)
    text(s, x + 0.10, 1.50, pw - 0.20, 0.26, t, 10, True, PRIMARY, PP_ALIGN.CENTER)
    text(s, x + 0.10, 1.78, pw - 0.20, 0.24, sub, 8, False, BODY, PP_ALIGN.CENTER)
    if i < 4:
        text(s, x + pw + 0.05, 1.66, 0.30, 0.26, "›", 18, True, ACCENT, PP_ALIGN.CENTER)

card(s, 0.42, 2.56, 6.11, 1.55, "会话存得住",
     "会话和消息都存进 chat_conversation / chat_message；第一条消息自动当标题；每次请求带上最近 12 条，能接着聊。",
     body_size=10.8)
card(s, 6.81, 2.56, 6.11, 1.55, "多端同步",
     "会话按用户身份和 ID 归属；同一个账号换设备登录，会话列表、消息、置顶和删除状态都一样。",
     body_size=10.8)

# 示例对话条
rrect(s, 0.42, 4.28, 12.50, 1.12, WHITE, BORDER, 1.0, 0.05)
text(s, 0.66, 4.42, 0.85, 0.22, "示例", 8.5, True, ACCENT)
rich(s, 1.35, 4.40, 11.3, 0.34, [{"runs": [
    ("“我明天有几节课？”", 10.5, True, PRIMARY),
    ("　→　", 10.5, False, MUTED),
    ("query_today_courses", 9.5, True, ACCENT),
    ("　→　", 10.5, False, MUTED),
    ("返回真实课表，再给点复习、带伞之类的建议", 10.5, False, BODY),
]}])
text(s, 1.35, 4.80, 11.2, 0.44, "模型只查不改，不会替你充值、报名或预约；工具出错会转成文字说明，不把报错堆栈丢给用户。",
     9.5, False, MUTED, line_spacing=1.25)

tags = ["只读查询，不代操作", "最多 5 轮工具调用", "仅学生 / 教师可用"]
for i, t in enumerate(tags):
    pill(s, 0.42 + i * 2.55, 5.62, 2.40, 0.32, t, LIGHT, SECONDARY, 9)

text(s, 0.44, 6.20, 12.4, 0.46, "好处是：查课表、查余额、找失物、找空座，以前要点好几层，现在一句话就行；数据还是本人权限内的真实数据。",
     9.5, False, BODY, line_spacing=1.3)
note(s, "AI（约40秒）：流程是鸿蒙会话页到 AiChatService，再到 GLM-4-Flash。模型通过函数调用（Function Calling）用 8 类只读工具，比如今日课表、卡余额、失物、空座，拿到真实数据再回答。会话和消息全部存库，所以换设备登录同一账号，历史和置顶都在。")

# ============================================================
# S12 管理端
# ============================================================
s = blank(prs)
header(s, "管理端：导入、审批、看日志都在 9 个页面里", "03 · 核心功能与三端配合")
# 浏览器边框
rrect(s, 0.42, 1.38, 6.30, 4.66, WHITE, BORDER, 1.0, 0.04)
rect(s, 0.42, 1.38, 6.30, 0.34, LIGHT2)
for i in range(3):
    oval(s, 0.60 + i * 0.18, 1.49, 0.10, 0.10, RGBColor(0xB9, 0xCB, 0xE8))
text(s, 1.22, 1.45, 4.6, 0.20, "localhost:5174　·　Vue 3 + Element Plus", 7.5, False, MUTED)

pages = [
    ("01", "登录", "ADMIN 校验"), ("02", "仪表盘", "数据概览"), ("03", "用户管理", "Excel 导入"),
    ("04", "班级管理", "批量分班"), ("05", "课表管理", "导入 / 审批"), ("06", "公告管理", "发布 / 编辑"),
    ("07", "社团管理", "创建审核"), ("08", "广场管理", "目前只能看"), ("09", "操作日志", "AOP 记日志"),
]
for i, (num, name, sub) in enumerate(pages):
    x = 0.62 + (i % 3) * 2.00
    y = 1.92 + (i // 3) * 1.02
    rrect(s, x, y, 1.84, 0.88, LIGHT, BORDER, 0.7, 0.06)
    text(s, x + 0.12, y + 0.10, 0.38, 0.20, num, 7.5, True, ACCENT)
    text(s, x + 0.12, y + 0.30, 1.60, 0.24, name, 10.5, True, PRIMARY)
    text(s, x + 0.12, y + 0.58, 1.60, 0.20, sub, 7.5, False, MUTED)

line(s, 0.62, 5.22, 6.52, 5.22, HAIR, 0.75)
pill(s, 0.62, 5.36, 1.10, 0.26, "9 / 9 能打开", LIGHT2, SECONDARY, 8)
text(s, 1.86, 5.40, 4.55, 0.22, "页面都调真实接口，Vite 把 /api 代理到 8080", 8, False, MUTED)

flows = [
    ("用户导入 → 批量分班", "读 Excel 里的学生和教师，按班级批量分；哪一行失败会提示原因，改完可以重传。"),
    ("课表导入 → 双端生效", "按年级和专业导入，把这个班老师和学生两套课表一起重建。"),
    ("操作日志", "用 AOP 记下管理端的改数据操作：哪个模块、做了什么、谁做的、什么时候，能按条件查。"),
]
fy = 1.38
for t, b in flows:
    card(s, 7.02, fy, 5.90, 1.42, t, b, body_size=10.5, title_size=12.5)
    fy += 1.58

rrect(s, 0.42, 6.22, 12.50, 0.42, LIGHT2)
text(s, 0.62, 6.31, 12.1, 0.24, "权限：前端路由守卫加后端 AdminGuard，两边都拦；不是管理员就调不了 /admin/** 接口。",
     9.5, True, PRIMARY)
text(s, 0.44, 6.80, 12.4, 0.20, "重点联调过：用户导入、批量分班、课表导入、公告管理、操作日志、调课审批；广场管理目前只能看，还不能审核或下架。",
     8, False, MUTED)
note(s, "管理端（约30秒）：9 个页面。三条主要的活：用户 Excel 导入后批量分班；课表按年级专业导入，同时重建教师和学生两套课表；所有改数据的操作由 AOP 记日志。权限是前端路由守卫加后端 AdminGuard，两边都拦。广场管理目前只做了查看。")

# ============================================================
# S13 数据库设计
# ============================================================
s = blank(prs)
header(s, "数据库：三种身份分开，表按业务分", "04 · 数据库设计")

# 身份层
ids = [("student", "学生 120", 0.55), ("teacher", "教师 21", 2.72), ("admin", "管理员", 4.89)]
for name, sub, x in ids:
    rrect(s, x, 1.46, 1.98, 0.72, LIGHT2, BORDER, 0.9, 0.06)
    text(s, x, 1.55, 1.98, 0.24, name, 10.5, True, PRIMARY, PP_ALIGN.CENTER)
    text(s, x, 1.82, 1.98, 0.20, sub, 8, False, BODY, PP_ALIGN.CENTER)

# 业务域
rrect(s, 0.55, 2.58, 3.10, 0.92, WHITE, BORDER, 1.0, 0.05)
text(s, 0.72, 2.69, 2.8, 0.24, "学生业务域 · 25 张", 10.5, True, PRIMARY)
text(s, 0.72, 2.98, 2.8, 0.40, "课表 / 校园卡 / 广场 / 社团 / 失物 / 作业提交", 8, False, BODY, line_spacing=1.2)
rrect(s, 3.85, 2.58, 3.10, 0.92, WHITE, BORDER, 1.0, 0.05)
text(s, 4.02, 2.69, 2.8, 0.24, "教师业务域 · 21 张", 10.5, True, PRIMARY)
text(s, 4.02, 2.98, 2.8, 0.40, "授课课表 / 作业 / 请假审批 / 调课 / 班级", 8, False, BODY, line_spacing=1.2)

line(s, 1.54, 2.18, 1.54, 2.52, MUTED, 1.0, head=True)
line(s, 3.71, 2.18, 3.71, 2.52, MUTED, 1.0, head=True)

# 公共域
commons = [("公共主数据 · 10 张", "班级 / 资讯 / 图书 / 教室", 0.55), ("审批工作流 · 2 张", "社团创建 / 调课申请", 2.72), ("管理审计 · 1 张", "admin_operation_log", 4.89)]
for t, sub, x in commons:
    rrect(s, x, 3.82, 1.98, 0.92, LIGHT, BORDER, 0.8, 0.05)
    text(s, x + 0.12, 3.92, 1.76, 0.22, t, 8.8, True, PRIMARY)
    text(s, x + 0.12, 4.18, 1.76, 0.40, sub, 7.5, False, BODY, line_spacing=1.15)

# 汇总
rrect(s, 0.55, 5.02, 6.35, 0.88, SECONDARY)
rich(s, 0.78, 5.14, 5.9, 0.30, [{"runs": [("59 业务表", 13.5, True, WHITE), ("　+　", 13.5, False, RGBColor(0xBF, 0xD4, 0xF2)), ("3 身份表", 13.5, True, WHITE), ("　+　", 13.5, False, RGBColor(0xBF, 0xD4, 0xF2)), ("2 AI 会话表", 13.5, True, WHITE), ("　=　", 13.5, False, RGBColor(0xBF, 0xD4, 0xF2)), ("64", 13.5, True, WHITE), (" 张", 13.5, True, WHITE)]}])
text(s, 0.78, 5.50, 5.9, 0.22, "MySQL 8.0 · utf8mb4 · 逻辑删除 · 统一 create_time / update_time", 8, False, RGBColor(0xD6, 0xE2, 0xF5))
text(s, 0.55, 6.08, 6.3, 0.44, "关系要点：三张身份表分开建；学生和教师各有一套业务表；审批表是跨角色流程唯一记状态的地方。",
     8.5, False, BODY, line_spacing=1.25)

# 右侧设计要点
rrect(s, 7.22, 1.46, 5.70, 5.10, WHITE, BORDER, 1.0, 0.05)
text(s, 7.46, 1.62, 4.9, 0.28, "设计要点", 12, True, PRIMARY)
points = [
    ("01", "三种身份分开建表", "student / teacher / admin 各建各的表，不放在一张 sys_user 里；JWT 里直接带 userType。"),
    ("02", "两套课表", "teacher_course 和 student_course 分开存；调课时一个事务改两边。"),
    ("03", "审批状态", "pending → approved / rejected；只有 pending 能审批，驳回不动课表。"),
    ("04", "关键表", "course_change_request、chat_message 等表统一 utf8mb4。"),
]
py = 2.02
for num, t, b in points:
    text(s, 7.46, py, 0.42, 0.24, num, 9.5, True, ACCENT)
    text(s, 7.90, py - 0.02, 4.7, 0.24, t, 10.5, True, TEXT)
    text(s, 7.90, py + 0.26, 4.72, 0.64, b, 8.8, False, BODY, line_spacing=1.28)
    py += 1.06
line(s, 7.46, 6.00, 12.66, 6.00, HAIR, 0.75)
text(s, 7.46, 6.10, 5.15, 0.40, "命名习惯：学生表用 student_ 开头，教师表用 teacher_ 开头，聊天表用 chat_ 开头。",
     8.3, False, MUTED, line_spacing=1.25)
note(s, "数据库（约40秒）：64 张表，59 张业务表、3 张身份表、2 张 AI 会话表。核心设计是三点：三种身份分开建表，JWT 里带 userType；学生和教师两套课表，调课审批时用事务同步；审批表是跨角色流程唯一记状态的地方。字段统一 utf8mb4 和逻辑删除。")

# ============================================================
# S14 已完成进度
# ============================================================
s = blank(prs)
header(s, "目前做到哪：主要流程都走真实接口", "05 · 已完成进度与演示")
rrect(s, 0.42, 1.36, 12.50, 0.98, LIGHT)
for i, (num, unit, lab) in enumerate([("43", " 页", "鸿蒙端页面"), ("124", " 个", "后端接口"), ("64", " 张", "数据库表"), ("9", " 页", "管理端页面")]):
    stat(s, 0.78 + i * 3.05, 1.50, 2.5, num, unit, lab, 26)

# 已联调
rrect(s, 0.42, 2.55, 6.55, 2.95, WHITE, BORDER, 1.0, 0.05)
rect(s, 0.42, 2.55, 0.065, 2.95, SECONDARY)
text(s, 0.68, 2.70, 3.8, 0.28, "真跑通了", 13, True, PRIMARY)
pill(s, 3.65, 2.70, 0.62, 0.26, "16 项", LIGHT2, SECONDARY, 8.5)
done = ["JWT 登录 / 强制改密", "首页聚合", "课表周视图", "校园卡充值 / 挂失 / 流水", "广场发帖 / 点赞 / 评论", "社团加入 / 创建审批", "失物招领", "教师请假审批", "作业发布", "调课审批（三端）", "AI 校园助手", "用户 Excel 导入", "批量分班", "课表导入", "公告管理", "操作日志"]
for i, it in enumerate(done):
    cx = 0.70 + (i % 2) * 3.08
    cy = 3.10 + (i // 2) * 0.285
    rect(s, cx, cy + 0.085, 0.055, 0.055, ACCENT)
    text(s, cx + 0.14, cy, 2.85, 0.24, it, 8.6, False, BODY)

# 演示数据
rrect(s, 7.15, 2.55, 2.72, 2.95, WHITE, BORDER, 1.0, 0.05)
rect(s, 7.15, 2.55, 0.065, 2.95, MUTED)
text(s, 7.40, 2.70, 2.1, 0.28, "演示数据", 13, True, BODY)
pill(s, 9.18, 2.70, 0.52, 0.26, "4 项", HAIR, BODY, 8.5)
demo = [("成绩", "页面能开，数据是假的"), ("考试", "同上"), ("图书馆", "同上"), ("校历", "同上")]
dy = 3.14
for t, b in demo:
    text(s, 7.40, dy, 0.62, 0.24, t, 10, True, BODY)
    text(s, 8.05, dy + 0.01, 1.70, 0.22, b, 8, False, MUTED)
    dy += 0.50
text(s, 7.40, 5.02, 2.28, 0.36, "不纳入现场演示", 8.5, True, WARN)

# 待补
rrect(s, 10.05, 2.55, 2.87, 2.95, WHITE, BORDER, 1.0, 0.05)
rect(s, 10.05, 2.55, 0.065, 2.95, WARN)
text(s, 10.30, 2.70, 2.3, 0.28, "待补 / 半成品", 13, True, BODY)
pill(s, 12.18, 2.70, 0.52, 0.26, "4 项", WARN_BG, WARN, 8.5)
todo = [("学生请假申请页", "页面写完了，还没联调"), ("学生作业提交页", "还没做，接口有了"), ("失物招领图片", "只做了一半"), ("AI 断网降级", "还没做")]
ty = 3.14
for t, b in todo:
    text(s, 10.30, ty, 2.45, 0.22, t, 9.2, True, BODY)
    text(s, 10.30, ty + 0.21, 2.45, 0.20, b, 7.8, False, MUTED)
    ty += 0.56

rrect(s, 0.42, 5.72, 12.50, 0.68, LIGHT2)
text(s, 0.66, 5.88, 12.0, 0.28, "答辩口径：现场只演示真跑通的流程；演示数据和没做完的我会直说——有些是时间没排开，先保证主流程能用。",
     10.5, True, PRIMARY)
note(s, "进度（约30秒）：几个数是 43 个页面、124 个接口、64 张表、9 个管理页。功能上 16 项真跑通了，成绩、考试、图书馆、校历目前是演示数据。学生请假页写完了，还需和后端联调验收；作业提交页还没做。现场只演示真实流程。有几项确实是时间没排开，我没有硬撑。")

# ============================================================
# S15 现场演示
# ============================================================
s = blank(prs)
header(s, "现场演示：4 分钟跑通 6 个场景", "05 · 已完成进度与演示")
rrect(s, 0.42, 1.36, 12.50, 0.46, LIGHT)
text(s, 0.66, 1.45, 11.9, 0.26, "总时长 15 分钟　=　汇报 10 分钟　+　现场演示 4 分钟　+　缓冲 1 分钟",
     10.5, True, PRIMARY)

steps = [
    ("0:00", "0:30", "登录与强制改密", "学生账号登录，第一次登录要先改密码"),
    ("0:30", "1:20", "首页 + 课表", "卡余额 / 今日课 / 资讯；按周翻课表"),
    ("1:20", "2:00", "校园卡", "充值 → 看流水；试一下挂失"),
    ("2:00", "2:40", "校园广场", "发帖 → 点赞 → 评论"),
    ("2:40", "3:30", "调课（三个端）", "教师申请 → 管理端审批 → 学生刷新"),
    ("3:30", "4:00", "AI 助手", "查今日课表；会话置顶"),
]
line(s, 1.25, 2.52, 12.55, 2.52, BORDER, 1.2)
for i, (t1, t2, title, desc) in enumerate(steps):
    cx = 1.30 + i * 2.10
    oval(s, cx - 0.12, 2.40, 0.24, 0.24, ACCENT if i != 4 else SECONDARY)
    text(s, cx - 0.95, 2.00, 1.90, 0.22, "%s – %s" % (t1, t2), 8.5, True, ACCENT, PP_ALIGN.CENTER)
    x = cx - 0.95
    rrect(s, x, 2.78, 1.90, 1.55, WHITE, BORDER, 0.9, 0.05)
    text(s, x + 0.12, 2.90, 1.66, 0.26, title, 9.8, True, PRIMARY, PP_ALIGN.CENTER)
    text(s, x + 0.10, 3.24, 1.70, 0.92, desc, 8, False, BODY, PP_ALIGN.CENTER, line_spacing=1.25)
    if i == 4:
        pill(s, x + 0.18, 4.00, 1.54, 0.24, "三端重点", LIGHT2, SECONDARY, 7.5)

text(s, 0.44, 4.62, 3.0, 0.24, "演 示 前 检 查", 9, True, SECONDARY)
checks = [
    ("后端已启动", "docker compose ps：8080 / 3307 正常，登录接口返回 200"),
    ("地址已对齐", "设置 → 网络设置 → 服务器地址填演示机 IP，保存即生效"),
    ("账号已确认", "学生 / 教师 / 管理员三账号可登录，密码已核对"),
]
for i, (t, b) in enumerate(checks):
    x = 0.42 + i * 4.20
    rrect(s, x, 4.90, 3.98, 0.92, LIGHT)
    text(s, x + 0.20, 5.02, 3.55, 0.24, "□　" + t, 9.8, True, PRIMARY)
    text(s, x + 0.46, 5.30, 3.36, 0.44, b, 8, False, BODY, line_spacing=1.2)

rrect(s, 0.42, 6.02, 12.50, 0.46, WARN_BG)
text(s, 0.66, 6.13, 11.9, 0.24, "兜底：调课流程提前录了屏；现场网络不行就放录屏，先把流程讲完。", 9.5, True, WARN)
note(s, "演示说明（约15秒）：演示 4 分钟，六个场景。重点是 2:40 的调课流程，三个端都能走通。演示前已检查容器、IP 和三套账号，关键流程也录了屏兜底。")

# ============================================================
# S16 存在问题
# ============================================================
s = blank(prs)
header(s, "现在的问题：不藏着，都能现场核对", "06 · 存在问题与下一步计划")
issues = [
    ("数据", "成绩、考试、图书馆、校历还是本地假数据", "没法证明跟教务、图书馆系统接上了", "中期后接真实接口，或者先批量导入"),
    ("功能", "学生作业提交页还没做，请假申请页也没联调", "交作业流程缺最后一环", "12 月补齐，接口和表都已经有了"),
    ("媒体", "失物招领不能传图", "信息不完整，用起来别扭", "复用广场已经做好的图片上传"),
    ("工程", "单机 Docker 部署，没压测，也没接缓存", "能跑，但并发和稳定性没底", "补压测和缓存，补异常场景测试"),
    ("管理端", "广场管理只能看，不能审核或下架", "发现问题帖子处理不了", "补审核和删除"),
    ("AI", "AI 靠公网 GLM-4-Flash", "断网或额度用完就用不了", "加超时、重试和降级提示"),
]
tx, ty0, tw = 0.42, 1.36, 12.50
tb = s.shapes.add_table(len(issues) + 1, 4, Inches(tx), Inches(ty0), Inches(tw), Inches(4.55)).table
tb.first_row = False
tb.horz_banding = False
tb.columns[0].width = Inches(1.05)
tb.columns[1].width = Inches(4.55)
tb.columns[2].width = Inches(3.40)
tb.columns[3].width = Inches(3.50)
tb.rows[0].height = Inches(0.44)
for r in range(1, len(issues) + 1):
    tb.rows[r].height = Inches(0.65)
for j, htxt in enumerate(["类　别", "问　题", "影　响", "应　对"]):
    c = tb.cell(0, j)
    c.fill.solid()
    c.fill.fore_color.rgb = SECONDARY
    c.margin_left = Inches(0.14)
    c.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = c.text_frame.paragraphs[0]
    r = p.add_run()
    r.text = htxt
    style_run(r, 10.5, True, WHITE)
for i, (cat, prob, impact, action) in enumerate(issues):
    for j, val in enumerate([cat, prob, impact, action]):
        cell = tb.cell(i + 1, j)
        cell.fill.solid()
        cell.fill.fore_color.rgb = WHITE if i % 2 == 0 else LIGHT
        cell.margin_left = Inches(0.14)
        cell.margin_right = Inches(0.10)
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = cell.text_frame.paragraphs[0]
        p.line_spacing = 1.15
        r = p.add_run()
        r.text = val
        if j == 0:
            style_run(r, 9.5, True, WARN if cat in ("功能", "媒体") else SECONDARY)
        else:
            style_run(r, 9.3, False, BODY)

rrect(s, 0.42, 6.10, 12.50, 0.52, LIGHT2)
text(s, 0.66, 6.23, 12.0, 0.26, "说明：上面这些问题都能现场复现或翻源码核对；修复项按轻重缓急拆到了下一页三个阶段，不是全堆在 12 月。",
     10, True, PRIMARY)
note(s, "问题（约35秒）：六类问题。数据上四个模块还是 mock；功能上作业提交页没做，请假页写完了待联调；失物图片没做；工程上单机部署没压测；管理端广场管理只有查看；AI 依赖公网。都如实列出，且都有对应处理。这里面有的是时间没排开，有的是技术不熟先选了简单做法，我没有硬撑。")

# ============================================================
# S17 下一步计划
# ============================================================
s = blank(prs)
header(s, "下一步：先把页面补完，再接数据，最后收尾", "06 · 存在问题与下一步计划")
phases = [
    ("阶段一", "2026.12", "功能补齐", ["请假申请页联调验收", "作业提交页", "失物招领图片上传", "成绩、考试接真实数据", "广场管理审核 / 删除"], "请假、交作业能从头走到尾"),
    ("阶段二", "2027.01 – 02", "数据和稳定", ["图书馆、校历接真实数据", "AI 超时和断网处理", "接口压测、加缓存", "真机适配"], "主要流程连续跑 2 小时不出问题"),
    ("阶段三", "2027.03 – 04", "论文与答辩", ["测试用例和报告", "论文撰写、查重、定稿", "答辩 PPT 和演示视频", "材料归档"], "论文定稿，演示可离线回放"),
]
for i, (ph, date, title, items, accept) in enumerate(phases):
    x = 0.42 + i * 4.21
    rrect(s, x, 1.38, 3.95, 4.62, WHITE, BORDER, 1.0, 0.05)
    rrect(s, x, 1.38, 3.95, 0.78, LIGHT2)
    text(s, x + 0.24, 1.48, 1.3, 0.22, ph, 8.5, True, ACCENT)
    text(s, x + 0.24, 1.70, 2.0, 0.30, title, 14.5, True, PRIMARY)
    text(s, x + 2.50, 1.52, 1.28, 0.22, date, 8.5, True, SECONDARY, PP_ALIGN.RIGHT)
    iy = 2.38
    for it in items:
        oval(s, x + 0.28, iy + 0.08, 0.07, 0.07, ACCENT)
        text(s, x + 0.46, iy, 3.25, 0.26, it, 10.3, False, BODY)
        iy += 0.46
    line(s, x + 0.24, 4.56, x + 3.70, 4.56, HAIR, 0.75)
    text(s, x + 0.24, 4.66, 1.0, 0.20, "验收", 8, True, MUTED)
    text(s, x + 0.24, 4.86, 3.45, 0.52, accept, 8.6, False, BODY, line_spacing=1.25)
    if i == 0:
        pill(s, x + 2.70, 5.55, 1.02, 0.26, "当前重点", WARN_BG, WARN, 8)

rrect(s, 0.42, 6.16, 12.50, 0.48, SECONDARY)
text(s, 0.66, 6.27, 12.0, 0.26, "范围控制：该补的按优先级排进三个阶段，中期后不再加新功能，把时间留给论文和测试。",
     10, True, WHITE)
note(s, "计划（约30秒）：分三段。12 月先做请假页联调、作业提交、失物图片、成绩考试数据和广场管理审核；1 到 2 月做图书馆校历、AI 降级、压测和真机适配；3 到 4 月测试、论文和答辩。中期后不再扩功能，先保证能交。")

# ============================================================
# S18 进度安排与结语
# ============================================================
s = blank(prs)
header(s, "时间安排和几个关键节点", "06 · 存在问题与下一步计划")

# 甘特图
rrect(s, 0.42, 1.38, 8.30, 4.48, WHITE, BORDER, 1.0, 0.05)
text(s, 0.66, 1.52, 2.8, 0.26, "2026.12 – 2027.04", 9, True, ACCENT)
months = ["2026.12", "2027.01", "2027.02", "2027.03", "2027.04"]
gx, gw = 2.02, 1.30
for i, m in enumerate(months):
    text(s, gx + i * gw, 1.82, gw, 0.22, m, 8, False, MUTED, PP_ALIGN.CENTER)
    line(s, gx + i * gw, 2.08, gx + i * gw, 5.55, HAIR, 0.6)
line(s, gx + 5 * gw, 2.08, gx + 5 * gw, 5.55, HAIR, 0.6)

tasks = [
    ("功能补齐", 0, 1, "12 月"),
    ("数据和稳定", 1, 2, "1 月 – 2 月"),
    ("测试与优化", 2, 2, "2 月 – 3 月"),
    ("论文撰写", 3, 2, "3 月 – 4 月"),
    ("答辩准备", 4, 1, "4 月"),
]
by = 2.22
for name, start, span, label in tasks:
    text(s, 0.66, by + 0.04, 1.22, 0.24, name, 9.5, True, BODY)
    rrect(s, gx + start * gw + 0.04, by, span * gw - 0.08, 0.28, ACCENT if name != "答辩准备" else SECONDARY, radius=0.3)
    text(s, gx + start * gw + 0.12, by + 0.05, span * gw - 0.20, 0.20, label, 7.5, True, WHITE)
    by += 0.62

text(s, 0.66, 5.40, 7.8, 0.22, "里程碑：12 月底功能补齐　·　2 月底系统冻结　·　4 月中旬答辩",
     9, True, PRIMARY)

# 结语卡
rrect(s, 8.92, 1.38, 4.00, 4.48, SECONDARY)
text(s, 9.18, 1.62, 3.4, 0.22, "THANKS FOR YOUR TIME", 8.5, True, RGBColor(0xBF, 0xD4, 0xF2))
text(s, 9.18, 2.00, 3.45, 1.30, "请各位老师\n批评指正", 26, True, WHITE, line_spacing=1.35)
line(s, 9.18, 3.38, 12.60, 3.38, RGBColor(0x4A, 0x76, 0xBE), 0.75)
text(s, 9.18, 3.58, 3.4, 0.26, "陈浩轩 · 2301132003", 11, True, WHITE)
text(s, 9.18, 3.92, 3.4, 0.24, "计算机科学与技术（2023 级）", 9.5, False, RGBColor(0xD6, 0xE2, 0xF5))
text(s, 9.18, 4.24, 3.4, 0.24, "指导教师：张扬嵩", 9.5, False, RGBColor(0xD6, 0xE2, 0xF5))
text(s, 9.18, 4.90, 3.4, 0.50, "2026 年 12 月", 12, True, WHITE)

rrect(s, 0.42, 6.10, 12.50, 0.52, LIGHT2)
text(s, 0.66, 6.22, 12.0, 0.26, "我的汇报到这里，接下来是 4 分钟现场演示；演示完留 1 分钟，请老师提问。",
     10, True, PRIMARY)

note(s, "收尾（约20秒）：时间是 12 月把功能补齐，1 到 2 月做数据和稳定，3 到 4 月写论文、准备答辩。我的汇报到这里，接下来是 4 分钟现场演示，请各位老师批评指正。")

os.makedirs(os.path.dirname(OUT), exist_ok=True)
prs.save(OUT)
print("saved:", OUT)
print("slides:", len(prs.slides))
