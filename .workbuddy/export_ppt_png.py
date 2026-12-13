# -*- coding: utf-8 -*-
"""用本机 Office16 PowerPoint 将 PPTX 导出为逐页 PNG，供目视 QA。"""
import os
import sys
import win32com.client

pptx_path = sys.argv[1]
out_dir = sys.argv[2]
os.makedirs(out_dir, exist_ok=True)
pptx_path = os.path.abspath(pptx_path)
out_dir = os.path.abspath(out_dir)

app = win32com.client.Dispatch("PowerPoint.Application")
# 16 = ppSaveAsPNG
try:
    pres = app.Presentations.Open(pptx_path, WithWindow=False)
    pres.SaveAs(out_dir, 16)
    pres.Close()
    print("EXPORTED", out_dir)
finally:
    app.Quit()

files = sorted(f for f in os.listdir(out_dir) if f.lower().endswith(".png"))
print("PNG_COUNT", len(files))
for f in files:
    print(f)
