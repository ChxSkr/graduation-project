# 【已废弃 / DEPRECATED 2026-12-16】后端已统一由 Docker 部署（docker compose up -d），
# 本脚本仅作应急回退保留，请勿与容器同时占用 8080。部署说明见 docs/部署说明.md。
# 临时启动器：从注册表读取用户级 GLM_API_KEY 后脱离启动 Spring Boot（由 WMI 调起）
$ErrorActionPreference = 'Stop'
$key = [Environment]::GetEnvironmentVariable('GLM_API_KEY', 'User')
$env:GLM_API_KEY = if ($key) { $key } else { '' }
$env:JAVA_HOME = 'C:\Users\developer\Desktop\Graduation_Project_Workspace\tools\jdk-21.0.9'
$java = Join-Path $env:JAVA_HOME 'bin\java.exe'
Start-Process -FilePath $java `
  -ArgumentList '-jar', 'target\campus-life.jar', '--logging.file.name=log\backend-20261213-health.log' `
  -WorkingDirectory 'C:\Users\developer\Desktop\Graduation_Project_Workspace\campus-backend' `
  -WindowStyle Hidden
