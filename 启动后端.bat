@echo off
chcp 936 >nul
setlocal
title 校园智慧生活平台 - 后端服务 (campus-backend) [已废弃]

rem ============================================================
rem  【已废弃 / DEPRECATED】2026-12-16 起后端统一由 Docker 部署：
rem      docker compose up -d
rem  本脚本仅作应急回退（本机 jar + 本机 MySQL 3306）保留，
rem  请勿与容器同时占用 8080。部署说明见 docs/部署说明.md。
rem
rem  校园智慧生活平台 · 后端一键启动脚本
rem  说明：自动使用项目自带的 JDK21 + Maven，不依赖系统环境变量
rem  注意：系统默认 JDK 为 1.8，本脚本会在运行时覆盖为 JDK21
rem ============================================================

set "PROJ=%~dp0"
if "%PROJ:~-1%"=="\" set "PROJ=%PROJ:~0,-1%"

set "BACKEND=%PROJ%\campus-backend"
set "JAVA_HOME=%PROJ%\tools\jdk-21.0.9"
set "MVN_HOME=%PROJ%\tools\apache-maven-3.9.6"

echo ============================================================
echo   校园智慧生活平台 - 后端服务一键启动
echo   [警告] 本脚本已废弃：请优先使用 docker compose up -d
echo ============================================================
echo.

rem ---------- 1. 环境校验 ----------
if not exist "%JAVA_HOME%\bin\java.exe" (
    echo [错误] 未找到 JDK 21：%JAVA_HOME%
    echo        请确认 tools\jdk-21.0.9 目录存在。
    goto :fail
)
if not exist "%MVN_HOME%\bin\mvn.cmd" (
    echo [错误] 未找到 Maven：%MVN_HOME%
    echo        请确认 tools\apache-maven-3.9.6 目录存在。
    goto :fail
)
if not exist "%BACKEND%\pom.xml" (
    echo [错误] 未找到后端工程：%BACKEND%\pom.xml
    goto :fail
)

rem ---------- 2. 注入 JDK21 / Maven ----------
set "PATH=%JAVA_HOME%\bin;%MVN_HOME%\bin;%PATH%"
set "MAVEN_OPTS=-Dfile.encoding=UTF-8"

rem 清理可能干扰启动的环境变量
set "SERVER__PORT="
set "HTTP_PROXY="
set "HTTPS_PROXY="
set "http_proxy="
set "https_proxy="

echo [1/3] 当前 Java 版本：
"%JAVA_HOME%\bin\java.exe" -version 2>&1
echo.

rem ---------- 3. 端口占用检查 ----------
set "PORT_PID="
for /f "tokens=5" %%P in ('netstat -ano ^| findstr ":8080 " ^| findstr "LISTENING"') do set "PORT_PID=%%P"
if defined PORT_PID (
    echo [警告] 端口 8080 已被占用（PID = %PORT_PID%），后端可能已在运行。
    echo        继续启动会因端口冲突失败，建议先关闭已运行的后端。
    echo.
    choice /c YN /n /m "        仍要继续启动吗？[Y=继续 / N=退出] "
    if errorlevel 2 goto :end
    echo.
)

rem ---------- 4. 编译并启动 ----------
echo [2/3] 正在编译并启动 Spring Boot 服务，首次编译较慢，请耐心等待...
echo        服务地址：http://localhost:8080/api
echo        停止服务：在本窗口按 Ctrl+C
echo.
echo [3/3] 启动日志如下：
echo ------------------------------------------------------------

cd /d "%BACKEND%"
call mvn spring-boot:run
set "RC=%ERRORLEVEL%"

echo ------------------------------------------------------------
if not "%RC%"=="0" (
    echo.
    echo [失败] Maven 退出码：%RC%
    goto :fail
)
echo.
echo 服务已正常退出。
pause
endlocal
exit /b 0

:fail
echo.
echo 启动失败，请对照上方日志排查：
echo    - 数据库连不上：确认 MySQL 服务已启动，且密码与 application-dev.yml 一致
echo    - 编译报错     ：确认代码可正常编译
pause
endlocal
exit /b 1

:end
endlocal
exit /b 0
