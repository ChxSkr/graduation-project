# -*- coding: utf-8 -*-
"""中期检查汇报 PPT：五大块结构（完成情况/进度情况/存在问题/解决办法/后续计划）
第三款风格：纸质质感低饱和（米白纸纹 + 蓝绿波浪 + 藏蓝标题 + 青蓝点缀）"""
import os
from lxml import etree
from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.dml.color import RGBColor
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE, MSO_CONNECTOR
from pptx.enum.dml import MSO_LINE_DASH_STYLE
from pptx.oxml.ns import qn

# ---------- 规范（第三款：纸质质感低饱和） ----------
FONT = "微软雅黑"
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
BG_IMG = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\.workbuddy\paper_wave_bg_content.png"

SW, SH = 13.333, 7.5
TOTAL = 12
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
    s.shapes.add_picture(BG_IMG, 0, 0, width=prs.slide_width, height=prs.slide_height)
    return s


def header(slide, title, kicker):
    state["page"] += 1
    rect(slide, 0, 0, SW, 0.055, ACCENT)
    rect(slide, 11.30, 0, 2.03, 0.055, SECONDARY)
    text(slide, 0.42, 0.30, 9.6, 0.50, title, 25, True, PRIMARY)
    text(slide, 0.44, 0.84, 9.4, 0.24, kicker, 10.5, False, MUTED)
    text(slide, 8.85, 0.36, 4.05, 0.24, "鸿蒙校园生活服务系统 · 中期检查", 9.5, False, MUTED, PP_ALIGN.RIGHT)
    line(slide, 0.42, 1.17, 2.30, 1.17, ACCENT, 2.2)
    line(slide, 2.30, 1.17, 12.92, 1.17, HAIR, 0.75)
    footer(slide)


def footer(slide):
    text(slide, 0.42, 7.05, 6.2, 0.20, "福州理工学院 · 计算与信息科学学院", 9.5, False, BODY)
    text(slide, 9.42, 7.03, 3.5, 0.22, "%02d / %d" % (state["page"], TOTAL), 10, True, PRIMARY, PP_ALIGN.RIGHT)


def note(slide, s):
    slide.notes_slide.notes_text_frame.text = s


def pill(slide, x, y, w, h, label, fill=LIGHT2, color=SECONDARY, size=9.5, bold=True, line_c=None):
    rrect(slide, x, y, w, h, fill, line_c, 0.6, 0.5)
    text(slide, x, y, w, h, label, size, bold, color, PP_ALIGN.CENTER, MSO_ANCHOR.MIDDLE)


def stat(slide, x, y, w, number, unit, label, num_size=25):
    rich(slide, x, y, w, 0.46, [{"runs": [(number, num_size, True, SECONDARY), (unit, 10.5, False, BODY)]}])
    text(slide, x, y + 0.46, w, 0.24, label, 10, False, MUTED)


# ============================================================
# S1 封面
# ============================================================
s = blank(prs)
state["page"] = 1
rect(s, 0, 0, SW, 0.055, ACCENT)
rect(s, 11.30, 0, 2.03, 0.055, SECONDARY)

shot = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\.screenshots\student-home-rounded.png"
shot_h = 5.90
shot_w = shot_h * 1320 / 2856
shot_x = 9.42 + (3.22 - shot_w) / 2
shot_y = 1.07
rrect(s, shot_x - 0.055, shot_y - 0.055, shot_w + 0.11, shot_h + 0.11, WHITE, BORDER, 1.0, 0.13)
s.shapes.add_picture(shot, Inches(shot_x), Inches(shot_y), height=Inches(shot_h))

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
note(s, "开场（约25秒）：各位老师好，我是计算机科学与技术2023级的陈浩轩，学号2301132003，指导教师是张扬嵩老师。我的题目是《基于HarmonyOS的校园生活服务系统设计与实现》。本次中期检查我按五块汇报：完成情况、进度情况、存在问题、解决办法和后续计划，讲完做4分钟现场演示。")

# ============================================================
# S2 目录
# ============================================================
s = blank(prs)
state["page"] = 2
rect(s, 0, 0, SW, 0.055, ACCENT)
rect(s, 11.30, 0, 2.03, 0.055, SECONDARY)
rrect(s, 0.42, 1.28, 3.18, 5.42, LIGHT)
rect(s, 0.42, 1.28, 0.075, 5.42, SECONDARY)
text(s, 0.78, 1.58, 2.4, 0.28, "CONTENTS", 14, True, ACCENT)
text(s, 0.78, 1.90, 2.4, 0.48, "目录", 27, True, PRIMARY)
line(s, 0.78, 2.50, 3.12, 2.50, BORDER, 1.0)
text(s, 0.78, 2.70, 2.60, 1.30, "15 分钟中期检查：\n10 分钟汇报 +\n4 分钟现场演示 + 1 分钟缓冲。",
     11.5, False, BODY, line_spacing=1.35)
text(s, 0.78, 4.35, 2.4, 0.22, "汇 报 人", 9, False, MUTED)
text(s, 0.78, 4.58, 2.4, 0.26, "陈浩轩", 11.5, True, TEXT)
text(s, 0.78, 4.92, 2.4, 0.22, "学　　号", 9, False, MUTED)
text(s, 0.78, 5.15, 2.4, 0.26, "2301132003", 11.5, True, TEXT)
text(s, 0.78, 5.49, 2.4, 0.22, "时　　间", 9, False, MUTED)
text(s, 0.78, 5.72, 2.4, 0.26, "2026 年 12 月", 11.5, True, TEXT)
text(s, 0.78, 6.18, 2.55, 0.36, "参考：开题报告（2026-10-11）", 8.5, False, MUTED)

entries = [
    ("01", "完成情况", "三端功能全景，调课流程三端跑通"),
    ("02", "进度情况", "16 项真跑通 / 4 项演示数据 / 4 项待补"),
    ("03", "存在问题", "六类问题如实列出，都能现场核对"),
    ("04", "解决办法", "每类问题怎么补、依托什么现成基础"),
    ("05", "后续计划", "分三个阶段到答辩，里程碑明确"),
]
ey = 1.42
for num, title, desc in entries:
    rrect(s, 3.94, ey, 8.98, 0.92, WHITE, BORDER, 0.9, 0.05)
    text(s, 4.12, ey + 0.24, 0.62, 0.42, num, 19, True, RGBColor(0xAF, 0xCF, 0xD1))
    text(s, 4.82, ey + 0.14, 6.9, 0.32, title, 15, True, PRIMARY)
    text(s, 4.82, ey + 0.52, 7.7, 0.26, desc, 10, False, BODY)
    text(s, 12.42, ey + 0.26, 0.35, 0.36, "›", 20, True, ACCENT)
    ey += 1.02
footer(s)
note(s, "目录（约10秒）：按中期检查要求分五块：先讲完成了什么，再讲进度到哪，然后如实列问题，每类问题给对应的解决办法，最后是到答辩的计划。讲完做现场演示。")

# ============================================================
# S3 项目概览
# ============================================================
s = blank(prs)
header(s, "项目概览：做的是什么、规模多大", "00 · 项目概览")
ends = [
    ("鸿蒙 App（学生 / 教师共用）", "HarmonyOS NEXT · API 24 · ArkTS / ArkUI；12 个模块分层；一个安装包按身份切底部 Tab。", "1 个安装包 · 2 类角色"),
    ("Spring Boot 后端", "3.2.5 · MyBatis-Plus · MySQL 8 · JWT + BCrypt；统一拦截、统一返回格式、角色校验。", "26 Controller · 124 接口"),
    ("Vue3 管理端", "Vite · Element Plus；前端路由守卫 + 后端 AdminGuard 两边都拦。", "9 个管理页面"),
]
for i, (t, b, m) in enumerate(ends):
    x = 0.42 + i * 4.25
    rrect(s, x, 1.42, 4.00, 2.55, LIGHT)
    rect(s, x, 1.42, 4.00, 0.055, ACCENT)
    text(s, x + 0.28, 1.66, 3.45, 0.62, t, 15.5, True, PRIMARY)
    text(s, x + 0.28, 2.30, 3.42, 1.10, b, 10.8, False, BODY, line_spacing=1.38)
    text(s, x + 0.28, 3.52, 3.45, 0.28, m, 12, True, SECONDARY)

rrect(s, 0.42, 4.22, 12.50, 0.62, LIGHT2)
text(s, 0.72, 4.36, 11.9, 0.30, "一句话：一套后端、一个学生/教师共用的鸿蒙 App、一个管理端，共用同一份数据和权限——把“端、云、管”三段跑通。",
     12, True, PRIMARY)

rrect(s, 0.42, 5.10, 12.50, 1.30, WHITE, BORDER, 1.0, 0.05)
for i, (num, unit, lab) in enumerate([("43", " 页", "鸿蒙端页面"), ("124", " 个", "后端接口"), ("64", " 张", "数据库表"), ("9", " 页", "管理端页面")]):
    stat(s, 0.85 + i * 3.05, 5.28, 2.5, num, unit, lab, 26)
text(s, 0.72, 6.75, 12.0, 0.24, "数据库 64 张表 = 59 张业务表 + 3 张身份表 + 2 张 AI 会话表；数字与源码、MySQL 现状一一对应，可现场核对。",
     9.5, False, MUTED)
note(s, "概览（约35秒）：项目是三个端：学生和教师共用一个鸿蒙安装包，登录后按身份切 Tab；后端 Spring Boot，26 个 Controller、124 个接口；管理端 Vue3 九个页面。规模是 43 个页面、64 张表。数据库是 59 张业务表加 3 张身份表加 2 张 AI 会话表。下面按五块讲。")

# ============================================================
# S4 完成情况·三端功能全景
# ============================================================
s = blank(prs)
header(s, "完成情况：三端功能全景", "01 · 完成情况")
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
text(s, 0.66, 6.16, 12.0, 0.30, "以上清单都对应真实页面和接口：学生端 8 项、教师端 7 项、管理端 9 页，共 43 个页面。",
     11.5, True, PRIMARY)
text(s, 0.44, 6.68, 12.4, 0.22, "注：成绩、考试、图书馆、校历目前是演示数据，第 06 页会如实标注；封面右侧为模拟器实拍首页。",
     8.5, False, MUTED)
note(s, "完成情况（约30秒）：学生端八个功能，教师端七个，管理端九页。广场能发帖点赞评论，社团能加入和申请创建，失物招领能发布搜索。这些都对应真实页面。其中最能说明完成度的是调课流程，三个端一起走通，下一页展开。")

# ============================================================
# S5 完成情况·核心跑通流程（调课三端时序）
# ============================================================
s = blank(prs)
header(s, "完成情况：调课流程，三个端一起走通", "01 · 完成情况")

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
    line(s, cx, 1.98, cx, 5.88, RGBColor(0xC5, 0xDA, 0xDC), 0.9, MSO_LINE_DASH_STYLE.DASH)

line(s, 1.75, 2.50, 5.00, 2.50, SECONDARY, 1.5, head=True)
rich(s, 1.90, 2.06, 3.05, 0.40, [
    {"runs": [("① 提交调课申请", 9.5, True, PRIMARY)], "line_spacing": 1.1},
    {"runs": [("POST /course/change/apply（新时间 / 地点 + 原因）", 8.2, False, BODY)], "line_spacing": 1.1},
])

line(s, 5.05, 3.02, 5.22, 3.02, MUTED, 1.0, MSO_LINE_DASH_STYLE.DASH, head=True)
rrect(s, 5.22, 2.88, 2.72, 0.38, WHITE, BORDER, 0.8, 0.05)
text(s, 5.32, 2.94, 2.55, 0.30, "② 写入 course_change_request（pending）", 8.3, False, BODY)

line(s, 8.35, 3.62, 5.10, 3.62, SECONDARY, 1.4, head=True)
text(s, 5.30, 3.31, 3.32, 0.26, "③ 查询待审批　GET /admin/course/change/list", 8.6, True, PRIMARY)

line(s, 8.35, 4.22, 5.10, 4.22, SECONDARY, 1.4, head=True)
text(s, 5.30, 3.91, 3.45, 0.26, "④ 审批通过　PUT /admin/course/change/{id}/review", 8.6, True, PRIMARY)

line(s, 5.05, 4.66, 5.22, 4.66, MUTED, 1.0, MSO_LINE_DASH_STYLE.DASH, head=True)
rrect(s, 5.22, 4.52, 3.05, 0.54, LIGHT2, BORDER, 0.8, 0.05)
text(s, 5.32, 4.58, 2.86, 0.44, "⑤ 同一事务更新：申请状态 + teacher_course + student_course", 8.3, False, BODY, line_spacing=1.2)

line(s, 5.05, 5.42, 11.55, 5.42, ACCENT, 1.6, head=True)
rich(s, 8.55, 5.02, 3.10, 0.36, [
    {"runs": [("⑥ 刷新课表", 9.5, True, ACCENT), ("　GET /course/listByWeek", 8.2, False, MUTED)]},
])

pill(s, 0.42, 5.98, 3.55, 0.32, "驳回：只改状态，课表不动", WARN_BG, WARN, 9)
pill(s, 4.12, 5.98, 3.35, 0.32, "限制：同一门课只能有 1 条待审批", LIGHT, SECONDARY, 9)
pill(s, 7.62, 5.98, 3.10, 0.32, "中途失败：三张表一起回滚", LIGHT, SECONDARY, 9)

text(s, 0.44, 6.42, 12.4, 0.50, "怎么找到要改的记录：学生课表按「课程名 + 老师 + 原时间 + 原教室」找同班那条再改；教师课表直接按 courseId 改。",
     9.5, False, BODY, line_spacing=1.3)
text(s, 0.44, 6.84, 12.4, 0.20, "入口：教师端「课表 → 调课申请」；管理端「课表管理 → 调课审批」。",
     8, False, MUTED)
note(s, "调课时序（约60秒，重点）：教师端提交申请，后端先校验这门课属于本人、且没有 pending 申请，然后落库为 pending；管理端按状态查询，审批通过后，后端在一个事务里做三件事：更新申请单、更新教师课表、按课程名加教师加原时间教室匹配并更新学生课表。学生下次刷新就能看到新安排。驳回只改状态。这是目前唯一一条三个端都能走通的完整流程。")

# ============================================================
# S6 进度情况·量化
# ============================================================
s = blank(prs)
header(s, "进度情况：做到哪、还差什么，都给数", "02 · 进度情况")
rrect(s, 0.42, 1.36, 12.50, 0.98, LIGHT)
for i, (num, unit, lab) in enumerate([("43", " 页", "鸿蒙端页面"), ("124", " 个", "后端接口"), ("64", " 张", "数据库表"), ("9", " 页", "管理端页面")]):
    stat(s, 0.78 + i * 3.05, 1.50, 2.5, num, unit, lab, 26)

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
text(s, 0.44, 6.55, 12.4, 0.22, "进度百分比口径：按功能项算 16 / 24 ≈ 67%；演示数据 4 项不算完成。",
     8.5, False, MUTED)
note(s, "进度（约30秒）：几个数是43个页面、124个接口、64张表、9个管理页。功能上16项真跑通了，成绩、考试、图书馆、校历目前是演示数据。学生请假页写完了待联调，作业提交页还没做。按功能项算完成度大约三分之二。现场只演示真实流程，没有硬撑。")

# ============================================================
# S7 进度情况·现场演示安排
# ============================================================
s = blank(prs)
header(s, "进度情况：现场演示安排（4 分钟）", "02 · 进度情况")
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
note(s, "演示说明（约15秒）：演示4分钟，六个场景，都是真跑通的流程。重点是2:40的调课，三个端都能走通。演示前已检查容器、IP 和三套账号，关键流程录了屏兜底。")

# ============================================================
# S8 存在问题
# ============================================================
s = blank(prs)
header(s, "存在问题：不藏着，都能现场核对", "03 · 存在问题")
issues = [
    ("数据", "成绩、考试、图书馆、校历还是本地假数据", "没法证明跟教务、图书馆系统接上了"),
    ("功能", "学生作业提交页还没做，请假申请页也没联调", "交作业流程缺最后一环"),
    ("媒体", "失物招领不能传图", "信息不完整，用起来别扭"),
    ("工程", "单机 Docker 部署，没压测，也没接缓存", "能跑，但并发和稳定性没底"),
    ("管理端", "广场管理只能看，不能审核或下架", "发现问题帖子处理不了"),
    ("AI", "AI 靠公网 GLM-4-Flash", "断网或额度用完就用不了"),
]
tx, ty0, tw = 0.42, 1.36, 12.50
tb = s.shapes.add_table(len(issues) + 1, 3, Inches(tx), Inches(ty0), Inches(tw), Inches(4.60)).table
tb.first_row = False
tb.horz_banding = False
tb.columns[0].width = Inches(1.35)
tb.columns[1].width = Inches(6.60)
tb.columns[2].width = Inches(4.55)
tb.rows[0].height = Inches(0.46)
for r in range(1, len(issues) + 1):
    tb.rows[r].height = Inches(0.69)
for j, htxt in enumerate(["类　别", "问　题", "影　响"]):
    c = tb.cell(0, j)
    c.fill.solid()
    c.fill.fore_color.rgb = SECONDARY
    c.margin_left = Inches(0.16)
    c.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = c.text_frame.paragraphs[0]
    p.alignment = PP_ALIGN.LEFT
    r = p.add_run()
    r.text = htxt
    style_run(r, 11, True, WHITE)
for i, (cat, prob, impact) in enumerate(issues):
    for j, val in enumerate([cat, prob, impact]):
        cell = tb.cell(i + 1, j)
        cell.fill.solid()
        cell.fill.fore_color.rgb = WHITE if i % 2 == 0 else LIGHT
        cell.margin_left = Inches(0.16)
        cell.margin_right = Inches(0.14)
        cell.vertical_anchor = MSO_ANCHOR.MIDDLE
        p = cell.text_frame.paragraphs[0]
        p.line_spacing = 1.15
        r = p.add_run()
        r.text = val
        if j == 0:
            style_run(r, 10.5, True, WARN if cat in ("功能", "媒体") else SECONDARY)
        elif j == 1:
            style_run(r, 10, True, BODY)
        else:
            style_run(r, 10, False, BODY)

rrect(s, 0.42, 6.14, 12.50, 0.52, LIGHT2)
text(s, 0.66, 6.27, 12.0, 0.26, "说明：六类问题都能现场复现或翻源码核对；怎么补在下一页，按轻重缓急拆到了三个阶段，不是全堆在 12 月。",
     10, True, PRIMARY)
note(s, "问题（约35秒）：六类问题。数据上四个模块还是mock；功能上作业提交页没做、请假页待联调；失物图片没做；工程上单机部署没压测；管理端广场管理只能看；AI 依赖公网。都如实列出，每类都有对应处理。有的是时间没排开，有的是技术不熟先选了简单做法，我没有硬撑。")

# ============================================================
# S9 解决办法
# ============================================================
s = blank(prs)
header(s, "解决办法：每类问题怎么补、依托什么", "04 · 解决办法")
sols = [
    ("数据 → 接真实数据", "中期后对接教务、图书馆接口；一时接不上的（如校历）先按真实格式批量导入，替换掉假数据。", "依托：64 张表结构已定，只换数据不动表"),
    ("功能 → 补页面 + 联调", "12 月先联调学生请假申请页（页面已写完），再补学生作业提交页，把交作业流程走通。", "依托：请假 / 作业的接口和表都已备好"),
    ("媒体 → 复用图片上传", "失物招领的传图直接复用广场已上线的 POST /post/image 能力，不新造轮子。", "依托：图片上传、白名单、限 5MB 已验证"),
    ("工程 → 补压测和缓存", "对高频接口做压测，接 Redis 缓存热点数据；补异常场景测试用例。", "依托：Docker Compose 一键起，Redis 容器已预留"),
    ("管理端 → 广场可管理", "给广场管理补审核和下架：管理端加操作按钮，后端加 /admin/post 审核接口。", "依托：管理端框架、AOP 日志、AdminGuard 都在"),
    ("AI → 降级可用", "给 GLM 调用加超时、重试和降级提示；断网时明确告知用户而不是转圈。", "依托：只读工具已限 5 轮，调用链路单一好拦"),
]
for i, (t, b, dep) in enumerate(sols):
    x = 0.42 + (i % 2) * 6.39
    y = 1.38 + (i // 2) * 1.66
    rrect(s, x, y, 6.11, 1.52, LIGHT)
    rect(s, x, y + 0.20, 0.055, 1.12, SECONDARY)
    text(s, x + 0.26, y + 0.13, 5.6, 0.30, t, 13, True, PRIMARY)
    text(s, x + 0.26, y + 0.50, 5.62, 0.60, b, 10.2, False, BODY, line_spacing=1.30)
    text(s, x + 0.26, y + 1.16, 5.62, 0.26, dep, 8.8, True, SECONDARY)

rrect(s, 0.42, 6.42, 12.50, 0.46, LIGHT2)
text(s, 0.66, 6.53, 11.9, 0.26, "共同思路：优先复用已经跑通的能力（图片上传、AOP、Docker），少新造轮子，把时间留给论文。",
     10.5, True, PRIMARY)
note(s, "解决办法（约40秒）：六类问题各有补法。数据接真实接口，接不上的先批量导入真实格式数据；功能上先联调请假页再补作业提交页；失物传图直接复用广场的图片上传；工程补压测和缓存；管理端补广场审核下架；AI 加超时重试降级。共同思路是优先复用已经跑通的能力，少新造轮子。")

# ============================================================
# S10 后续计划·三阶段
# ============================================================
s = blank(prs)
header(s, "后续计划：分三个阶段到答辩", "05 · 后续计划")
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
note(s, "计划（约30秒）：分三段。12月先做请假页联调、作业提交、失物图片、成绩考试数据和广场管理审核；1到2月做图书馆校历、AI降级、压测和真机适配；3到4月测试、论文和答辩。中期后不再扩功能，先保证能交。")

# ============================================================
# S11 后续计划·时间轴
# ============================================================
s = blank(prs)
header(s, "后续计划：时间安排与关键节点", "05 · 后续计划")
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

milestones = [
    ("12 月底", "功能补齐", "请假 / 作业 / 失物图 / 成绩数据 / 广场审核全部落地"),
    ("2 月底", "系统冻结", "真实数据全接好，压测和缓存完成，不再改功能"),
    ("4 月中旬", "毕业答辩", "论文定稿查重通过，演示可离线回放"),
]
my = 1.38
for date, title, desc in milestones:
    rrect(s, 8.92, my, 4.00, 1.30, LIGHT)
    text(s, 9.18, my + 0.12, 3.4, 0.24, date, 10, True, ACCENT)
    text(s, 9.18, my + 0.38, 3.4, 0.30, title, 14.5, True, PRIMARY)
    text(s, 9.18, my + 0.72, 3.45, 0.44, desc, 8.8, False, BODY, line_spacing=1.25)
    my += 1.60
rrect(s, 8.92, 6.18, 4.00, 0.46, LIGHT2)
text(s, 9.18, 6.29, 3.5, 0.24, "三个节点检查不过，计划整体顺延并告知导师", 8.5, True, SECONDARY)

note(s, "时间轴（约20秒）：甘特图是五个任务块：12月功能补齐，1到2月数据和稳定，2到3月测试，3到4月论文，4月答辩准备。右侧三个里程碑：12月底功能补齐，2月底系统冻结，4月中旬答辩。节点检查不过就整体顺延并告知导师。")

# ============================================================
# S12 小结
# ============================================================
s = blank(prs)
header(s, "小结", "05 · 后续计划")

recap = [
    ("完成情况", "三端 43 个页面跑起来了，调课流程三端贯通"),
    ("进度情况", "16 项真跑通、4 项演示数据、4 项待补，约三分之二"),
    ("存在问题", "六类：数据、功能、媒体、工程、管理端、AI，如实列出"),
    ("解决办法", "每类都有对应补法，优先复用已跑通的能力"),
    ("后续计划", "三阶段到答辩：12 月补齐、2 月冻结、4 月答辩"),
]
ry = 1.45
for t, d in recap:
    rect(s, 0.46, ry + 0.10, 0.065, 0.065, ACCENT)
    text(s, 0.66, ry - 0.02, 1.55, 0.28, t, 12.5, True, PRIMARY)
    text(s, 2.30, ry, 6.35, 0.28, d, 10.5, False, BODY)
    ry += 0.68
line(s, 0.46, 5.05, 8.55, 5.05, HAIR, 0.75)
text(s, 0.66, 5.20, 7.9, 0.24, "关键节点：12 月底功能补齐　·　2 月底系统冻结　·　4 月中旬答辩",
     9.5, True, PRIMARY)
text(s, 0.66, 5.60, 7.9, 0.50, "接下来是 4 分钟现场演示；演示完留 1 分钟，请老师提问。",
     10.5, False, BODY, line_spacing=1.3)

rrect(s, 8.92, 1.38, 4.00, 4.48, SECONDARY)
text(s, 9.18, 1.62, 3.4, 0.22, "THANKS FOR YOUR TIME", 8.5, True, RGBColor(0xD7, 0xEA, 0xE8))
text(s, 9.18, 2.00, 3.45, 1.30, "请各位老师\n批评指正", 26, True, WHITE, line_spacing=1.35)
line(s, 9.18, 3.38, 12.60, 3.38, RGBColor(0x74, 0xA6, 0xB2), 0.75)
text(s, 9.18, 3.58, 3.4, 0.26, "陈浩轩 · 2301132003", 11, True, WHITE)
text(s, 9.18, 3.92, 3.4, 0.24, "计算机科学与技术（2023 级）", 9.5, False, RGBColor(0xDA, 0xEA, 0xEA))
text(s, 9.18, 4.24, 3.4, 0.24, "指导教师：张扬嵩", 9.5, False, RGBColor(0xDA, 0xEA, 0xEA))
text(s, 9.18, 4.90, 3.4, 0.50, "2026 年 12 月", 12, True, WHITE)

rrect(s, 0.42, 6.10, 12.50, 0.52, LIGHT2)
text(s, 0.66, 6.22, 12.0, 0.26, "我的汇报到这里；现场演示的 6 个场景都是真跑通的流程，欢迎老师随时打断提问。",
     10, True, PRIMARY)

note(s, "收尾（约20秒）：按五块小结：完成情况是三端43页、调课贯通；进度约三分之二，16项真跑通；问题六类都列了；每类有对应补法；计划三阶段到答辩。接下来4分钟现场演示，请各位老师批评指正。")

os.makedirs(os.path.dirname(OUT), exist_ok=True)
prs.save(OUT)
print("saved:", OUT)
print("slides:", len(prs.slides))
