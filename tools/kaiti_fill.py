# -*- coding: utf-8 -*-
"""Fill the 开题报告 template body with project content for 校园智慧生活APP.

Strategy: keep the school template's structural elements (headings, the 进度安排
table, the title pages) and only rewrite the sample/placeholder paragraphs with
topic-appropriate content, plus remove the template scaffolding (filler "......"
lines, the figure caption, and the reference-format guide that the template
explicitly says must be deleted). Everything not edited keeps its original bytes.
"""
import re
import shutil
import zipfile

DOCX = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\4.2301132003-陈浩轩-开题报告.docx"
BACKUP = r"C:\Users\developer\Desktop\Graduation_Project_Workspace\4.2301132003-陈浩轩-开题报告_原始备份.docx"
WORD_XML = "word/document.xml"

# ---------------------------------------------------------------- content ---
REPLACES = {
    29: "随着移动互联网、物联网和人工智能等新一代信息技术的快速发展，高校的信息化建设已从早期的静态门户迈向智慧校园阶段。然而，当前许多高校的校园服务仍然分散在校内多个独立系统或第三方平台中，学生在查询课表、消费校园卡、获取校园资讯、处理失物招领等日常事务时，往往需要在不同入口之间来回切换，存在入口分散、信息孤岛、用户体验不佳等问题。与此同时，国家大力推动信息技术应用创新与软件国产化，HarmonyOS（鸿蒙）作为我国自主研发的分布式操作系统，具备跨设备协同、一次开发多端部署、原子化服务等方面的独特优势，为高校构建自主可控、统一入口的移动端校园服务平台提供了新的技术路径。在此背景下，设计并实现一款基于HarmonyOS的校园智慧生活APP，将校园卡、课表、资讯、失物招领、校园生活、教务学习等核心服务整合到统一入口，具有较强的现实意义。",
    31: "本课题旨在设计并实现一个功能完整、运行稳定、体验良好的基于HarmonyOS的校园智慧生活APP，具体目标包括：（1）利用HarmonyOS ArkTS语言与ArkUI声明式框架，以多模块工程化的方式实现学生端App，覆盖校园卡、课表、校园资讯、失物招领、校园生活与教务学习等核心功能；（2）设计并实现基于Spring Boot的RESTful后端服务与管理后台，完成统一的用户、角色与权限管理；（3）通过前后端分离与JWT鉴权机制，保障系统数据安全与多端数据一致性；（4）探究HarmonyOS应用的分层架构与多模块组织方式，为同类移动校园应用开发提供参考。",
    33: "本课题的研究意义主要体现在三个方面：一是实践层面，将分散的校园服务汇聚到统一的移动端入口，方便师生集中获取课表、校园卡、资讯等校园服务，提升使用体验，并为学校的信息化管理提供便利；二是技术层面，系统研究HarmonyOS原生应用开发流程、前后端分离架构、JWT身份认证与角色权限控制等关键技术，具有一定工程实践价值，也为国家基础软件生态建设贡献力量；三是教学层面，为后续基于HarmonyOS的校园信息化平台开发与迭代提供可复用的分层架构与实现参考。",

    35: "在国外，智慧校园（Smart Campus）与移动校园服务应用起步较早，许多高校通过统一的移动应用为学生提供课程、成绩、校园卡、图书借阅等一站式服务，并普遍采用原生与Web相结合的方案，依托微服务、云原生等技术实现系统的弹性扩展。近年来，伴随着移动端架构优化、移动支付与身份认证结合等研究，国外在移动校园应用的功能完整性与服务体验方面积累了较为丰富的经验。",
    39: "在国内，各高校积极推进“智慧校园”建设，逐步形成统一信息门户与一站式服务大厅；校园卡、课表等信息系统的移动端应用多以Android、iOS或微信小程序为载体现世面世运行。随着国产化替代稳步推进，基于纯国产鸿蒙原生生态的校园一体化应用仍相对较少，现有应用亦多存在功能单一、缺乏统一后台管理等问题，针对HarmonyOS原生开发与前后端分离架构相结合的校园智慧生活平台研究尚不充分。",
    41: "综上，移动校园服务在国内外均已得到广泛应用，但现有方案多依赖Android/iOS或第三方小程序平台，而基于HarmonyOS原生技术，并将学生端、后端服务与管理后台以及角色权限体系完整结合的校园一体化应用研究与实践仍较少。本课题在现有智慧校园建设的基础上，选择HarmonyOS作为移动端技术栈，整合多个校园服务模块并配套完善的后端与管理后台，具有一定的研究意义与应用价值。",

    43: "本课题围绕“一个平台、多端协同”的目标，运用前后端分离的分层架构，构建覆盖学生端App、后端服务与管理后台三部分的校园智慧生活平台，主要研究内容包括以下四个方面。",
    44: "（1）学生端App：基于HarmonyOS NEXT（API 24）与ArkTS/ArkUI多模块工程结构，实现用户认证（欢迎页、登录、首次登录强制改密）、首页概览、虚拟校园卡（余额、充值、消费记录、挂失）、课表、校园资讯、失物招领管理、校园生活（活动、社团、广场、消息）、教务学习（成绩、考试、图书馆、校历）以及个人中心与设置等功能模块。（2）后端服务：基于Spring Boot 3 + MyBatis-Plus + MySQL + JWT构建统一RESTful API服务，统一响应格式与异常处理，实现用户、校园卡、课程、资讯、失物招领等业务的后台支撑，以及STUDENT/TEACHER/ADMIN三级角色权限控制、登录鉴权与密码BCrypt加密存储。（3）管理后台：基于Vue 3 + Element Plus构建Web管理端，实现用户分页管理、批量导入、重置密码、启用/禁用账号以及用户数据统计等管理功能。（4）数据库与安全设计：进行业务数据表设计与规范化，研究JWT令牌鉴权、拦截器权限校验、密码加密等安全机制，保障系统数据安全与多端一致性。",

    50: "本课题采用前后端分离的分层架构进行设计与实现。整体分为三层：学生端App作为移动客户端，基于HarmonyOS ArkTS/ArkUI开发，按分层架构与多模块HAR工程组织业务代码；管理后台基于Vue 3 + Element Plus开发，为管理员提供Web管理界面；后端基于Spring Boot 3 + MyBatis-Plus + MySQL + Druid构建，以RESTful规范对外提供统一API，通过JWT令牌与拦截器实现登录鉴权与角色权限控制，密码采用BCrypt加密存储。开发过程中采用模块化与增量式开发：先完成数据库设计、项目框架搭建与接口规范定义，随后分模块实现各业务功能，最后进行前后端联调、功能测试与真机适配验证，确保系统功能完整、运行稳定。",

    55: "查阅相关文献，完成选题论证与开题报告撰写",
    59: "完成需求分析与数据库设计，搭建前后端项目框架",
    63: "完成学生端、后端与管理后台核心功能开发与联调测试",
    67: "整理设计文档，完善系统功能与用例测试",

    71: "（1）设计并实现功能完整的校园智慧生活APP，覆盖认证、首页、校园卡、课表、资讯、失物招领、校园生活、教务学习、个人中心与设置等核心模块，界面友好、交互流畅。",
    72: "（2）构建稳定可靠的后端服务，对外提供统一RESTful API，实现学生、教师、管理员三级角色权限控制与登录鉴权，保障数据一致性与安全性。",
    73: "（3）实现基于Vue 3 + Element Plus的管理后台，支持用户管理、批量导入、重置密码、启用/禁用账号与数据统计等功能。",
    74: "（4）实现完善的账号安全机制，学生/教师首次登录强制修改初始密码，密码采用BCrypt加密，接口通过JWT令牌鉴权，防止越权访问。",
    75: "（5）完成数据库设计与数据表规范化，保证业务数据完整、可扩展，并完成系统的功能测试与模拟器/真机运行验证。",
    76: "（6）撰写毕业设计（论文），整理设计思路、实现方案与测试结果，完成开题、中期检查与论文答辩等各阶段要求。",

    79: "（1）专业知识储备。已系统学习Java、数据库原理、数据结构、计算机网络与Web开发等课程，具备前后端开发与数据库设计的基础能力。",
    80: "（2）软件开发环境。具备DevEco Studio、HarmonyOS模拟器/真机、JDK 17、MySQL 8、Node.js等开发工具与运行环境，可开展HarmonyOS应用、后端服务与管理后台的开发与调试。",
    81: "（3）文献资料。学校图书馆藏书丰富、数据库检索便捷，已通过知网等渠道查阅大量HarmonyOS应用开发、智慧校园与移动应用相关的文献，对课题已有初步规划。",
    82: "（4）项目基础。已搭建系统总体框架，完成数据库初始化脚本与核心接口开发，具备较好的工程基础与指导教师支持。",

    86: "（1）HarmonyOS开发环境与主流Android/iOS差异较大，ArkTS语言与ArkUI框架较为新颖，模块化工程与路由跳转等机制学习成本较高，初期开发难度较大。",
    87: "（2）学生端、后端与管理后台三端交互频繁，接口字段与数据格式需保持一致，前后端联调及三端功能一致性较难把握。",
    88: "（3）涉及校园卡、课表、资讯、失物招领等多个业务模块，数据关系复杂，同时需考虑账号安全、权限控制与数据一致性，系统设计的复杂度较高。",

    91: "（1）针对HarmonyOS学习成本问题，采取“边学边做”与分模块渐进式开发策略，优先研读官方文档与开发指南，结合示例逐步掌握ArkTS/ArkUI开发，并通过分层架构降低模块耦合、降低定位与修改成本。",
    92: "（2）针对多端联调与数据一致性问题，统一制定RESTful接口规范与响应格式，采用统一DTO与异常处理机制，分阶段进行联调测试并完善接口文档，加强系统测试与真机适配验证；对数据关系复杂的问题，提前进行数据库表结构设计与评审，并在开发中及时核对。",

    95: "[1] 陈刚.HarmonyOS应用开发实战[M].北京:清华大学出版社,2021.",
    96: "[2] 华为开发者联盟.HarmonyOS NEXT开发文档[EB/OL].(2024-01-01)[2026-09-20].https://developer.huawei.com/consumer/cn/doc/.",
    97: "[3] 沃尔斯(Craig Walls).Spring实战:第6版[M].张卫滨,译.北京:人民邮电出版社,2022.",
    98: "[4] 徐磊.MyBatis-Plus数据库持久层开发实战[M].北京:电子工业出版社,2020.",
    99: "[5] 梁原.Web前端开发实战:Vue3 + Element Plus[M].北京:机械工业出版社,2021.",
}

# Paragraph indices (0-based, in document order) to delete entirely.
DELETES = {
    36, 37, 38,          # "......" fillers inside section 2
    40,                  # "......"
    45, 46, 47,          # section-3 closing line, blank, and the "图1 ..." caption
    77,                  # "......" after targets
    83,                  # "..........." after conditions
    89,                  # "..........." after difficulties
    93,                  # "......" after measures
}
# Delete the reference-format guide block (template scaffolding, marked for
# deletion): the "（黄色突出显示...）" note and all GB/T examples.
DELETES.update(range(100, 149))


def xml_escape(text):
    return text.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")


def transform(block, newtext):
    """Rebuild one paragraph block, keeping paragraph props + first run,
    rewriting the first <w:t> to newtext. Preserves original opening attrs/pPr."""
    mopen = re.match(r"<w:p\b[^>]*>", block)
    open_tag = mopen.group(0) if mopen else "<w:p>"
    mpPr = re.search(r"<w:pPr>.*?</w:pPr>", block, re.S)
    pPr = mpPr.group(0) if mpPr else ""

    esc = xml_escape(newtext)
    t = '<w:t xml:space="preserve">%s</w:t>' % esc
    rp = re.search(r"<w:r\b[^>]*>.*?</w:r>", block, re.S)
    if rp:
        run = rp.group(0)
        # drop any existing w:t inside the retained run
        run = re.sub(r"<w:t\b[^>]*>.*?</w:t>", "", run, flags=re.S)
        # insert the fresh <w:t> right before the closing </w:r>
        if run.endswith("</w:r>"):
            run = run[: -len("</w:r>")] + t + "</w:r>"
        else:
            run = run + t
        first_run = run
    else:
        run_rpr = '<w:rPr><w:rFonts w:hint="eastAsia"/></w:rPr>'
        first_run = "<w:r>" + run_rpr + t + "</w:r>"

    return open_tag + pPr + first_run + "</w:p>"


def main():
    shutil.copyfile(DOCX, BACKUP)
    with zipfile.ZipFile(DOCX) as zin:
        xml = zin.read(WORD_XML)
        others = [(i.filename, zin.read(i.filename)) for i in zin.infolist()
                  if i.filename != WORD_XML]
    src = xml.decode("utf-8")

    matches = list(re.finditer(r"<w:p\b[^>]*>.*?</w:p>", src, re.S))
    total = len(matches)

    # safety assertions on a few anchor paragraphs
    def text(m):
        return "".join(re.findall(r"<w:t\b[^>]*>(.*?)</w:t>", m, re.S))

    assert text(matches[27].group(0)) == "1. 选题背景及研究的目的和意义", text(matches[27].group(0))
    assert "IPv4" in text(matches[29].group(0)), text(matches[29].group(0))
    assert text(matches[51].group(0)) == "4.2 进度安排", text(matches[51].group(0))
    assert "网络特点" in text(matches[71].group(0)), text(matches[71].group(0))
    assert "仅供参考" in text(matches[100].group(0)), text(matches[100].group(0))
    assert text(matches[150].group(0)) == "指导教师评语：", text(matches[150].group(0))

    for idx in REPLACES:
        assert idx < total
    for idx in DELETES:
        assert idx < total

    # sanity: no overlap between replace & delete
    assert not (set(REPLACES) & DELETES)

    out = []
    pos = 0
    for idx, m in enumerate(matches):
        out.append(src[pos:m.start()])
        if idx in REPLACES:
            out.append(transform(m.group(0), REPLACES[idx]))
        elif idx in DELETES:
            pass  # drop paragraph
        else:
            out.append(m.group(0))
        pos = m.end()
    out.append(src[pos:])
    new_src = "".join(out)

    with zipfile.ZipFile(DOCX, "w", zipfile.ZIP_DEFLATED) as zout:
        zout.writestr(WORD_XML, new_src.encode("utf-8"))
        for name, data in others:
            zout.writestr(name, data)

    print("OK paragraphs=%d replaced=%d deleted=%d"
          % (total, len(REPLACES), len(DELETES)))


if __name__ == "__main__":
    main()