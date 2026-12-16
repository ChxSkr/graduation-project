@echo off
chcp 936 >nul
setlocal
title 校园生活平台 - 一键部署（Docker）

rem 双击运行入口：转发到 deploy.ps1
rem 流程：拉取 -> 快进 master -> Maven 构建 jar -> docker build -> compose 重建 -> 健康检查 -> 接口自检
rem 支持的参数与 deploy.ps1 一致，例如： 一键部署.bat -NoVerify

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0deploy.ps1" %*
set "RC=%ERRORLEVEL%"

echo.
if not "%RC%"=="0" (
    echo [失败] 部署未通过，退出码 %RC%，请对照上方输出排查。
) else (
    echo [完成] 部署成功，访问 http://127.0.0.1:5174/
)
echo 按任意键关闭窗口...
pause >nul
exit /b %RC%
