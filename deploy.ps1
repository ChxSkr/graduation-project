#Requires -Version 5.1
<#
.SYNOPSIS
    校园生活平台「一键拉取 + 部署」脚本（Docker 唯一入口）。

.DESCRIPTION
    流程：拉取远程 master -> 快进本地 master（不切分支、不动当前工作区）
          -> 在独立构建工作树 .deploy/<branch> 构建后端 jar 与镜像
          -> 重建 backend / admin-web 容器（mysql / redis / minio 不重建）
          -> 轮询健康状态 -> 接口与数据自检。

.PARAMETER SkipBuild
    跳过拉取与镜像构建，只强制重启 backend / admin-web 并做健康检查与自检。

.PARAMETER Branch
    要部署的分支，默认 master。

.PARAMETER NoVerify
    跳过登录 / 接口 / 5174 首页 / 数据库条数自检。

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File deploy.ps1

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File deploy.ps1 -SkipBuild

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File deploy.ps1 -Branch master -NoVerify
#>
[CmdletBinding()]
param(
    [switch]$SkipBuild,
    [switch]$NoVerify,
    [string]$Branch = 'master'
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$script:Proj = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($script:Proj)) {
    $script:Proj = (Get-Location).Path
}
Set-Location $script:Proj

$script:StateFile = Join-Path $script:Proj '.deploy\last-deploy.txt'
$script:HealthTimeoutSeconds = 360
$script:DeployShaFull = ''
$script:DeployShortSha = ''
$script:PreviousCommit = $null
$script:Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

# ---------------------------------------------------------------------------
# 输出与失败处理
# ---------------------------------------------------------------------------
function Write-Section {
    param([string]$Text)
    Write-Host ''
    Write-Host ("=== " + $Text + " ===") -ForegroundColor Cyan
}

function Write-Info {
    param([string]$Text)
    Write-Host "[信息] $Text" -ForegroundColor Gray
}

function Write-Ok {
    param([string]$Text)
    Write-Host "[通过] $Text" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Text)
    Write-Host "[警告] $Text" -ForegroundColor Yellow
}

function Get-RollbackHints {
    $hints = @(
        '查看容器状态：docker compose ps',
        '查看后端日志：docker compose logs --tail=200 backend',
        '查看前端日志：docker compose logs --tail=200 admin-web'
    )
    if (-not [string]::IsNullOrWhiteSpace($script:PreviousCommit) -and $script:PreviousCommit -ne $script:DeployShortSha) {
        $hints += "回滚到上一次成功部署的镜像 tag（$($script:PreviousCommit)）："
        $hints += "  docker tag campus-backend:$($script:PreviousCommit) campus-backend:1.0.0"
        $hints += "  docker tag campus-admin-web:$($script:PreviousCommit) campus-admin-web:1.0.0"
        $hints += '  docker compose up -d --force-recreate --no-deps backend admin-web'
    } else {
        $hints += '查看已有镜像 tag：docker images | findstr campus-'
        $hints += '回滚：docker tag campus-backend:<上一个tag> campus-backend:1.0.0'
        $hints += '      docker tag campus-admin-web:<上一个tag> campus-admin-web:1.0.0'
        $hints += '      docker compose up -d --force-recreate --no-deps backend admin-web'
    }
    return $hints
}

function Fail {
    param(
        [string]$Message,
        [string[]]$Hints = @()
    )
    Write-Host ''
    Write-Host "[失败] $Message" -ForegroundColor Red
    if ($Hints.Count -eq 0) {
        $Hints = Get-RollbackHints
    }
    if ($Hints.Count -gt 0) {
        Write-Host '下一步建议：' -ForegroundColor Yellow
        foreach ($hint in $Hints) {
            Write-Host ("  - " + $hint) -ForegroundColor Yellow
        }
    }
    Write-Host ''
    Write-Host ("已用时 {0:N1} 秒。" -f $script:Stopwatch.Elapsed.TotalSeconds) -ForegroundColor Yellow
    exit 1
}

function Assert-LastExit {
    param(
        [string]$Description,
        [string[]]$Hints = @()
    )
    if ($LASTEXITCODE -ne 0) {
        Fail ("$Description 失败（退出码 $LASTEXITCODE）") $Hints
    }
}

function Get-GitText {
    param([string[]]$GitArgs)
    # 临时放宽 EAP，避免 git 的 stderr 被 PowerShell 5.1 当成终止性错误
    $previousEap = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    $output = & git @GitArgs 2>&1
    $code = $LASTEXITCODE
    $ErrorActionPreference = $previousEap
    if ($code -ne 0) {
        Fail ("git " + ($GitArgs -join ' ') + " 失败（退出码 $code）") @(
            ("命令输出：" + (($output | Out-String).Trim()))
        )
    }
    return (($output | Out-String).Trim())
}

# ---------------------------------------------------------------------------
# 前置检查
# ---------------------------------------------------------------------------
function Initialize-PreviousState {
    if (Test-Path $script:StateFile) {
        $lines = Get-Content $script:StateFile -Encoding UTF8
        foreach ($line in $lines) {
            if ($line -match '^commit=(.+)$') {
                $script:PreviousCommit = $Matches[1].Trim()
            }
        }
        if (-not [string]::IsNullOrWhiteSpace($script:PreviousCommit)) {
            Write-Info "上一次成功部署的提交：$($script:PreviousCommit)"
        }
    }
}

function Test-Docker {
    Write-Section '检查 Docker'
    $dockerCmd = Get-Command docker -ErrorAction SilentlyContinue
    if ($null -eq $dockerCmd) {
        Fail '未找到 docker 命令，无法部署。' @(
            '安装并启动 Docker Desktop：https://www.docker.com/products/docker-desktop/',
            '安装后重开终端，运行 docker version 确认可用'
        )
    }

    $dockerVersion = (& docker version --format '{{.Server.Version}}' | Out-String).Trim()
    if ($LASTEXITCODE -ne 0) {
        Fail 'Docker 守护进程不可用（Docker Desktop 未启动或未就绪）。' @(
            '启动 Docker Desktop，等待托盘图标显示 Running',
            '验证：docker version',
            '若仍失败：重启 Docker Desktop 或重启电脑后重试'
        )
    }
    Write-Ok "Docker 守护进程可用（Server $dockerVersion）"

    & docker compose version | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Fail 'docker compose 不可用。' @(
            '升级 Docker Desktop 到包含 Compose V2 的版本',
            '验证：docker compose version'
        )
    }
    Write-Ok 'docker compose 可用'
}

function Initialize-GlmKey {
    Write-Section '检查 GLM_API_KEY'
    $processKey = [Environment]::GetEnvironmentVariable('GLM_API_KEY', 'Process')
    if (-not [string]::IsNullOrWhiteSpace($processKey)) {
        Write-Ok "GLM_API_KEY 已设置（当前进程，长度 $($processKey.Length)）"
        return
    }

    $userKey = [Environment]::GetEnvironmentVariable('GLM_API_KEY', 'User')
    if (-not [string]::IsNullOrWhiteSpace($userKey)) {
        $env:GLM_API_KEY = $userKey
        Write-Ok "GLM_API_KEY 已设置（用户环境变量，长度 $($userKey.Length)，已注入本次部署）"
        return
    }

    Write-Warn '未检测到 GLM_API_KEY：AI 助手功能将不可用，其余功能不受影响，部署继续。'
    Write-Info '设置方法：setx GLM_API_KEY "<你的Key>"，然后重新打开窗口再部署。'
}

# ---------------------------------------------------------------------------
# Git：拉取并快进目标分支（不切换分支、不影响当前工作区）
# ---------------------------------------------------------------------------
function Update-GitTarget {
    Write-Section '检查 Git 状态'
    $currentBranch = Get-GitText @('rev-parse', '--abbrev-ref', 'HEAD')
    $currentHead = Get-GitText @('log', '-1', '--format=%h %s', 'HEAD')
    Write-Host "当前分支：$currentBranch"
    Write-Host "当前 HEAD：$currentHead"
    Write-Info '部署使用独立构建工作树，不会切换当前分支，也不会改动未提交文件。'

    Write-Info '拉取远程：git fetch origin --prune；git fetch gitee --prune'
    & git fetch origin --prune
    $originOk = ($LASTEXITCODE -eq 0)
    if (-not $originOk) {
        Write-Warn 'git fetch origin 失败。'
    }

    & git fetch gitee --prune
    if ($LASTEXITCODE -ne 0) {
        Write-Warn 'git fetch gitee 失败（将优先使用 origin）。'
    } else {
        Write-Ok '远程 gitee 拉取完成'
    }

    if (-not $originOk) {
        Fail '无法从 origin 拉取最新代码（网络或凭据问题）。' @(
            '检查网络与 GitHub 访问后重试',
            '或使用 -SkipBuild 只重启当前容器（不拉取、不构建）',
            '手动检查：git fetch origin --prune'
        )
    }
    Write-Ok '远程 origin 拉取完成'

    $remote = $null
    foreach ($candidate in @('origin', 'gitee')) {
        & git show-ref --verify --quiet "refs/remotes/$candidate/$Branch"
        if ($LASTEXITCODE -eq 0) {
            $remote = $candidate
            break
        }
    }
    if ([string]::IsNullOrWhiteSpace($remote)) {
        Fail "远程不存在分支 $Branch。" @(
            "查看远程分支：git branch -r",
            "使用 -Branch <分支名> 指定正确分支"
        )
    }
    $remoteRef = "$remote/$Branch"

    & git show-ref --verify --quiet "refs/heads/$Branch"
    $localExists = ($LASTEXITCODE -eq 0)

    $deployRef = $Branch
    if (-not $localExists) {
        Write-Warn "本地没有分支 $Branch，从 $remoteRef 创建（不切换当前分支）。"
        & git fetch $remote "${Branch}:${Branch}"
        Assert-LastExit "创建本地分支 $Branch" @(
            "手动执行：git fetch $remote ${Branch}:${Branch}",
            "或使用 -Branch <已有分支>"
        )
        $deployRef = $Branch
    } else {
        $behind = [int](Get-GitText @('rev-list', '--count', "$Branch..$remoteRef"))
        $ahead = [int](Get-GitText @('rev-list', '--count', "$remoteRef..$Branch"))
        Write-Host "本地 $Branch 落后 $remoteRef：$behind 个提交；领先：$ahead 个提交"

        if ($behind -gt 0) {
            Write-Info "快进本地 $Branch（git fetch $remote ${Branch}:${Branch}）..."
            & git fetch $remote "${Branch}:${Branch}"
            if ($LASTEXITCODE -ne 0) {
                Write-Warn "无法快进本地 $Branch（可能已在其他工作区检出），改为直接使用 $remoteRef 构建。"
                $deployRef = $remoteRef
            } else {
                Write-Ok "本地 $Branch 已快进到 $remoteRef"
                $deployRef = $Branch
            }
        } else {
            Write-Ok "本地 $Branch 没有落后提交，继续部署当前 $Branch。"
            if ($ahead -gt 0) {
                Write-Warn "注意：当前本地 $Branch 领先 $remoteRef $ahead 个提交，将一并部署。"
            }
        }
    }

    $script:DeployShaFull = Get-GitText @('rev-parse', $deployRef)
    $script:DeployShortSha = Get-GitText @('rev-parse', '--short', $deployRef)
    $subject = Get-GitText @('log', '-1', '--format=%s', $deployRef)
    Write-Ok "待部署提交：$($script:DeployShortSha) $subject"
}

# ---------------------------------------------------------------------------
# 构建工作树与镜像
# ---------------------------------------------------------------------------
function Update-BuildWorktree {
    param(
        [string]$BranchName,
        [string]$Commit
    )
    $safeName = $BranchName -replace '[\\/:*?"<>|\s]', '-'
    $worktree = Join-Path $script:Proj (Join-Path '.deploy' $safeName)

    if (Test-Path (Join-Path $worktree '.git')) {
        Write-Info "更新构建工作树：$worktree"
        & git -C $worktree checkout --detach --force $Commit
        Assert-LastExit '更新构建工作树' @(
            "手动执行：git -C `"$worktree`" checkout --detach --force $Commit",
            "若工作树损坏：删除 $worktree 后重试"
        )
    } else {
        if (Test-Path $worktree) {
            Fail "目录已存在但不是 Git 工作树：$worktree" @(
                "请确认该目录是否可删除，删除后重试",
                "或手动执行：git worktree add --detach `"$worktree`" $Commit"
            )
        }
        $parent = Split-Path $worktree -Parent
        if (-not (Test-Path $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Write-Info "创建构建工作树：$worktree"
        & git worktree add --detach $worktree $Commit
        Assert-LastExit '创建构建工作树' @(
            "手动执行：git worktree add --detach `"$worktree`" $Commit"
        )
    }

    $head = (& git -C $worktree rev-parse HEAD | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or $head -ne $Commit) {
        Fail '构建工作树的 HEAD 与目标提交不一致。' @(
            "目标：$Commit",
            "实际：$head",
            "删除 $worktree 后重试"
        )
    }
    return $worktree
}

function Ensure-AdminBuildFiles {
    param([string]$Worktree)

    foreach ($file in @('Dockerfile', 'nginx.conf', '.dockerignore')) {
        # ls-files 对未跟踪路径不报错；有输出即表示该文件已纳入目标分支
        $tracked = @(& git -C $Worktree ls-files -- "admin-web/$file")
        if ($LASTEXITCODE -eq 0 -and $tracked.Count -gt 0) {
            continue
        }

        $destination = Join-Path $Worktree (Join-Path 'admin-web' $file)
        $source = Join-Path $script:Proj (Join-Path 'admin-web' $file)
        if (-not (Test-Path $source)) {
            Fail "缺少管理后台构建文件：admin-web/$file" @(
                "当前工作区与目标分支都没有该文件",
                "请在 admin-web/ 下补齐 Dockerfile、nginx.conf、.dockerignore"
            )
        }
        Copy-Item $source $destination -Force
    }
    Write-Info 'admin-web 构建文件已就绪（Dockerfile / nginx.conf / .dockerignore）'
}

function Build-Images {
    param([string]$Worktree)

    Write-Section "构建后端 jar（提交 $($script:DeployShortSha)）"
    $java = Join-Path $script:Proj 'tools\jdk-21.0.9\bin\java.exe'
    $maven = Join-Path $script:Proj 'tools\apache-maven-3.9.6'
    $plexus = Join-Path $maven 'boot\plexus-classworlds-2.7.0.jar'

    if (-not (Test-Path $java)) {
        Fail "未找到项目自带 JDK：$java" @(
            '确认 tools\jdk-21.0.9 未被删除',
            '或安装 JDK 21 后用 mvn 手动构建 campus-backend'
        )
    }
    if (-not (Test-Path $plexus)) {
        Fail "未找到项目自带 Maven：$plexus" @(
            '确认 tools\apache-maven-3.9.6 未被删除',
            '重新解压 Maven 到 tools\apache-maven-3.9.6'
        )
    }

    $mavenArgs = @(
        '-classpath', $plexus,
        "-Dclassworlds.conf=$(Join-Path $maven 'bin\m2.conf')",
        "-Dmaven.home=$maven",
        "-Dmaven.multiModuleProjectDirectory=$(Join-Path $Worktree 'campus-backend')",
        'org.codehaus.plexus.classworlds.launcher.Launcher',
        '-f', (Join-Path $Worktree 'campus-backend\pom.xml'),
        'clean', 'package', '-DskipTests', '-o'
    )
    & $java @mavenArgs
    Assert-LastExit '后端 jar 构建' @(
        '查看上方 Maven 输出定位编译错误',
        '确认 tools\jdk-21.0.9 与 tools\apache-maven-3.9.6 完整',
        '确认本机 ~/.m2 依赖缓存可用（脚本使用离线模式 -o）',
        '手动重试：见 docs\部署说明.md 第 4 节'
    )

    $jarPath = Join-Path $Worktree 'campus-backend\target\campus-life.jar'
    if (-not (Test-Path $jarPath)) {
        Fail "后端 jar 未生成：$jarPath" @(
            '检查 campus-backend/pom.xml 的 finalName 是否为 campus-life',
            '查看上方 Maven 输出'
        )
    }
    Write-Ok ("后端 jar 构建完成：{0:N1} MB" -f ((Get-Item $jarPath).Length / 1MB))

    Write-Section "构建后端镜像 campus-backend:$($script:DeployShortSha)"
    & docker build -f (Join-Path $Worktree 'campus-backend\Dockerfile') `
        -t 'campus-backend:1.0.0' -t "campus-backend:$($script:DeployShortSha)" $Worktree
    Assert-LastExit '后端镜像构建' @(
        '确认 Docker Desktop 正在运行且磁盘空间充足',
        '查看上方 docker build 输出定位失败层',
        "手动重试：docker build -f `"$Worktree\campus-backend\Dockerfile`" -t campus-backend:1.0.0 `"$Worktree`""
    )
    Write-Ok "后端镜像构建完成：campus-backend:1.0.0 / campus-backend:$($script:DeployShortSha)"

    Write-Section "构建管理后台镜像 campus-admin-web:$($script:DeployShortSha)"
    & docker build -t 'campus-admin-web:1.0.0' `
        -t "campus-admin-web:$($script:DeployShortSha)" (Join-Path $Worktree 'admin-web')
    Assert-LastExit '管理后台镜像构建' @(
        '查看上方 docker build 输出（npm ci / npm run build 是否报错）',
        '确认网络可访问 npm registry，或已有构建缓存',
        "手动重试：docker build -t campus-admin-web:1.0.0 `"$Worktree\admin-web`""
    )
    Write-Ok "管理后台镜像构建完成：campus-admin-web:1.0.0 / campus-admin-web:$($script:DeployShortSha)"
}

# ---------------------------------------------------------------------------
# 启动与健康等待
# ---------------------------------------------------------------------------
function Invoke-ComposeUp {
    Write-Section '重建并启动 backend / admin-web'
    Write-Info 'mysql / redis / minio 不重建，数据卷保持不动。'
    & docker compose up -d --force-recreate --no-deps backend admin-web
    Assert-LastExit 'docker compose up' @(
        '查看状态：docker compose ps',
        '查看日志：docker compose logs --tail=200 backend admin-web',
        '检查 8080 / 5174 是否被本机进程占用'
    )
    Write-Ok 'backend / admin-web 已强制重建'
}

function Get-ComposeServices {
    # docker compose 输出的是 UTF-8；双击 一键部署.bat 时控制台已被 chcp 设为 GBK(936)，
    # 若按 GBK 解码，JSON 中的 UTF-8 多字节字符会吞掉后续 ASCII 引号，导致 ConvertFrom-Json
    # 全部失败、服务列表为空，健康检查误判「0/5 healthy、服务缺失」。
    $previousEncoding = $null
    try {
        $previousEncoding = [Console]::OutputEncoding
        [Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
    } catch {
        $previousEncoding = $null
    }
    try {
        $raw = & docker compose ps --format json
        $code = $LASTEXITCODE
    } finally {
        if ($null -ne $previousEncoding) {
            try { [Console]::OutputEncoding = $previousEncoding } catch { }
        }
    }
    if ($code -ne 0) {
        return @()
    }
    $lines = @($raw | Where-Object { $null -ne $_ -and "$_".Trim() -ne '' })
    $services = @()
    if ($lines.Count -eq 1 -and "$($lines[0])".TrimStart().StartsWith('[')) {
        $parsed = "$($lines[0])" | ConvertFrom-Json
        foreach ($item in @($parsed)) {
            $services += $item
        }
    } else {
        foreach ($line in $lines) {
            try {
                $services += ("$line" | ConvertFrom-Json)
            } catch {
                # 跳过非 JSON 提示行
            }
        }
    }
    return $services
}

function Wait-Healthy {
    Write-Section '等待服务健康'
    $expected = @('mysql', 'backend', 'admin-web', 'redis', 'minio')
    Write-Info "轮询 docker compose ps，超时阈值 $($script:HealthTimeoutSeconds) 秒（每 5 秒一次）。"

    $start = Get-Date
    $deadline = $start.AddSeconds($script:HealthTimeoutSeconds)

    while ((Get-Date) -lt $deadline) {
        $serviceMap = @{}
        foreach ($service in (Get-ComposeServices)) {
            $serviceMap[[string]$service.Service] = $service
        }

        $healthyCount = 0
        $parts = @()
        $badState = $false

        foreach ($name in $expected) {
            if ($serviceMap.ContainsKey($name)) {
                $item = $serviceMap[$name]
                $health = [string]$item.Health
                if ([string]::IsNullOrWhiteSpace($health)) {
                    $health = [string]$item.State
                }
                $parts += "$name=$health"
                if ($health -eq 'healthy') {
                    $healthyCount++
                }
                if ($item.State -eq 'exited' -or $item.State -eq 'dead') {
                    $badState = $true
                }
            } else {
                $parts += "$name=缺失"
                $badState = $true
            }
        }

        $elapsed = [int]((Get-Date) - $start).TotalSeconds
        Write-Host ("  [{0,3}s] {1}/5 healthy | {2}" -f $elapsed, $healthyCount, ($parts -join '  '))

        if ($healthyCount -eq 5) {
            Write-Ok '5 个服务全部 healthy'
            return
        }
        if ($badState) {
            Fail '检测到容器异常退出或服务缺失，部署终止。' @(
                '查看状态：docker compose ps',
                '查看后端日志：docker compose logs --tail=200 backend',
                '查看前端日志：docker compose logs --tail=200 admin-web',
                '确认 8080 / 5174 未被本机进程占用'
            )
        }
        Start-Sleep -Seconds 5
    }

    Fail "等待服务健康超时（阈值 $($script:HealthTimeoutSeconds) 秒）。" @(
        '查看状态：docker compose ps',
        '查看后端日志：docker compose logs --tail=200 backend',
        '查看前端日志：docker compose logs --tail=200 admin-web',
        '排查端口占用：Get-NetTCPConnection -LocalPort 8080,5174 -State Listen',
        '处理后可执行：powershell -ExecutionPolicy Bypass -File deploy.ps1 -SkipBuild'
    )
}

# ---------------------------------------------------------------------------
# 部署自检
# ---------------------------------------------------------------------------
function Get-WebStatus {
    param(
        [string]$Url,
        [hashtable]$Headers = @{}
    )
    try {
        $response = Invoke-WebRequest -Uri $Url -UseBasicParsing -Headers $Headers -TimeoutSec 15
        return [int]$response.StatusCode
    } catch {
        $response = $_.Exception.Response
        if ($null -ne $response) {
            try {
                return [int]$response.StatusCode
            } catch {
                return 0
            }
        }
        return 0
    }
}

function Test-Deployment {
    Write-Section '部署自检'
    $api = 'http://127.0.0.1:8080/api'
    $web = 'http://127.0.0.1:5174/'

    $loginBody = '{"account":"2020011101","password":"123456"}'
    Write-Info 'POST /api/auth/login（account=2020011101）'
    try {
        $loginResponse = Invoke-WebRequest -Uri "$api/auth/login" -Method Post `
            -ContentType 'application/json; charset=utf-8' `
            -Body ([System.Text.Encoding]::UTF8.GetBytes($loginBody)) `
            -UseBasicParsing -TimeoutSec 20
        $loginStatus = [int]$loginResponse.StatusCode
        # 后端未在 Content-Type 声明 charset，PowerShell 5.1 会按 Latin-1 解码，这里按 UTF-8 还原
        if ($null -ne $loginResponse.RawContentStream) {
            $loginContent = [System.Text.Encoding]::UTF8.GetString($loginResponse.RawContentStream.ToArray())
        } else {
            $loginContent = $loginResponse.Content
        }
    } catch {
        $exceptionResponse = $_.Exception.Response
        if ($null -ne $exceptionResponse) {
            $loginStatus = [int]$exceptionResponse.StatusCode
            $loginContent = ''
        } else {
            Fail "登录接口请求失败：$($_.Exception.Message)" @(
                '确认容器已启动：docker compose ps',
                '查看后端日志：docker compose logs --tail=200 backend',
                '确认 8080 未被本机进程占用'
            )
        }
    }

    if ($loginStatus -ne 200) {
        Fail "登录接口返回 HTTP $loginStatus（必须为 200）。" @(
            '查看后端日志：docker compose logs --tail=200 backend',
            '确认容器库数据在：docker exec campus-mysql mysql -uroot -p123456 -N -e "SELECT COUNT(*) FROM campus_life.student;"',
            '若数据丢失，按 docs\部署说明.md 5.2 恢复备份'
        )
    }
    Write-Ok 'POST /api/auth/login -> 200'

    $token = $null
    try {
        $loginJson = $loginContent | ConvertFrom-Json
        $token = $loginJson.data.token
    } catch {
        $token = $null
    }
    if ([string]::IsNullOrWhiteSpace($token)) {
        Fail '登录返回 200，但响应中没有 data.token。' @(
            '检查后端登录接口返回结构是否变更',
            '查看后端日志：docker compose logs --tail=200 backend'
        )
    }
    Write-Host ("       登录用户：{0}（{1}）" -f $loginJson.data.userInfo.name, $loginJson.data.userInfo.account)

    $authHeaders = @{ Authorization = "Bearer $token" }
    $checks = @(
        @{ Name = 'GET /api/news/page'; Url = "$api/news/page?page=1&size=10"; Headers = @{} },
        @{ Name = 'GET /api/card/info'; Url = "$api/card/info"; Headers = $authHeaders },
        @{ Name = 'GET /api/health/summary'; Url = "$api/health/summary?days=7"; Headers = $authHeaders },
        @{ Name = 'GET 5174 首页'; Url = $web; Headers = @{} }
    )

    $failedChecks = @()
    foreach ($check in $checks) {
        $status = Get-WebStatus -Url $check.Url -Headers $check.Headers
        if ($status -eq 200) {
            Write-Ok ("{0} -> {1}" -f $check.Name, $status)
        } else {
            Write-Warn ("{0} -> {1}" -f $check.Name, $status)
            $failedChecks += ("{0} 返回 {1}" -f $check.Name, $status)
        }
    }
    if ($failedChecks.Count -gt 0) {
        Fail ('自检接口未全部返回 200：' + ($failedChecks -join '；')) @(
            '查看后端日志：docker compose logs --tail=200 backend',
            '查看前端日志：docker compose logs --tail=200 admin-web',
            '确认 5174 的 Nginx 能代理 /api 到 backend'
        )
    }

    Write-Info '查询容器数据库条数（student / classroom）'
    $mysqlPassword = $env:MYSQL_ROOT_PASSWORD
    if ([string]::IsNullOrWhiteSpace($mysqlPassword)) {
        $mysqlPassword = '123456'
    }
    $countsRaw = & docker exec -e "MYSQL_PWD=$mysqlPassword" campus-mysql mysql -uroot -N `
        -e 'SELECT COUNT(*) FROM campus_life.student; SELECT COUNT(*) FROM campus_life.classroom;'
    Assert-LastExit '查询容器数据库' @(
        '确认 campus-mysql 正在运行：docker compose ps mysql',
        '手动检查：docker exec campus-mysql mysql -uroot -p*** -N -e "SELECT COUNT(*) FROM campus_life.student;"'
    )

    $counts = @()
    foreach ($line in @($countsRaw)) {
        $text = "$line".Trim()
        if ($text -match '^\d+$') {
            $counts += [int]$text
        }
    }
    if ($counts.Count -lt 2) {
        Fail '未从容器数据库取到 student / classroom 条数。' @(
            '手动检查：docker exec campus-mysql mysql -uroot -p*** -N -e "SELECT COUNT(*) FROM campus_life.student; SELECT COUNT(*) FROM campus_life.classroom;"',
            '确认 campus_life 库存在且导入过数据'
        )
    }

    $studentCount = $counts[0]
    $classroomCount = $counts[1]
    Write-Host "       student=$studentCount（期望 480）  classroom=$classroomCount（期望 400）"
    if ($studentCount -ne 480 -or $classroomCount -ne 400) {
        Fail "容器数据库条数不符：student=$studentCount（期望 480），classroom=$classroomCount（期望 400）。" @(
            '数据可能被重置或未导入，按 docs\部署说明.md 5.2 恢复：',
            '  docker cp db-backup\campus_life_full_20261216.sql campus-mysql:/tmp/import.sql',
            '  docker exec campus-mysql sh -c "mysql -uroot -p123456 < /tmp/import.sql"',
            '  docker restart campus-backend'
        )
    }
    Write-Ok '容器数据完整：student=480，classroom=400'
}

function Save-DeployState {
    if ([string]::IsNullOrWhiteSpace($script:DeployShortSha)) {
        Write-Info '本次未构建镜像，保留上一次部署状态文件。'
        return
    }
    $directory = Split-Path $script:StateFile -Parent
    if (-not (Test-Path $directory)) {
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
    }
    $content = @(
        "timestamp=$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')",
        "branch=$Branch",
        "commit=$($script:DeployShortSha)",
        "backendImage=campus-backend:$($script:DeployShortSha)",
        "adminImage=campus-admin-web:$($script:DeployShortSha)"
    ) -join "`r`n"
    [System.IO.File]::WriteAllText($script:StateFile, $content, (New-Object System.Text.UTF8Encoding($false)))
}

# ---------------------------------------------------------------------------
# 主流程
# ---------------------------------------------------------------------------
Write-Host ''
Write-Host '========================================' -ForegroundColor Cyan
Write-Host ' 校园生活平台 - 一键拉取 + 部署（Docker）' -ForegroundColor Cyan
Write-Host '========================================' -ForegroundColor Cyan
Write-Host "项目目录：$($script:Proj)"
Write-Host "开始时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
Write-Host "参数：Branch=$Branch  SkipBuild=$SkipBuild  NoVerify=$NoVerify"

Initialize-PreviousState
Test-Docker
Initialize-GlmKey

if ($SkipBuild) {
    Write-Section '跳过拉取与构建（-SkipBuild）'
    $currentBranch = Get-GitText @('rev-parse', '--abbrev-ref', 'HEAD')
    $currentHead = Get-GitText @('log', '-1', '--format=%h %s', 'HEAD')
    Write-Host "当前分支：$currentBranch"
    Write-Host "当前 HEAD：$currentHead"
    Write-Warn '保持现有镜像不变，只重启 backend / admin-web。'
} else {
    Update-GitTarget
    $worktree = Update-BuildWorktree -BranchName $Branch -Commit $script:DeployShaFull
    Ensure-AdminBuildFiles -Worktree $worktree
    Build-Images -Worktree $worktree
}

Invoke-ComposeUp
Wait-Healthy

if ($NoVerify) {
    Write-Section '部署自检'
    Write-Warn '已通过 -NoVerify 跳过接口与数据自检。'
} else {
    Test-Deployment
}

Save-DeployState

Write-Section '部署完成'
if (-not [string]::IsNullOrWhiteSpace($script:DeployShortSha)) {
    Write-Host "部署提交：$($script:DeployShortSha)"
    Write-Host "后端镜像：campus-backend:1.0.0 / campus-backend:$($script:DeployShortSha)"
    Write-Host "前端镜像：campus-admin-web:1.0.0 / campus-admin-web:$($script:DeployShortSha)"
} else {
    Write-Host '本次为 -SkipBuild 重启，镜像保持不变。'
}
Write-Host '访问地址：http://127.0.0.1:5174/'
Write-Host '后端接口：http://127.0.0.1:8080/api'
Write-Host ("总耗时：{0:N1} 秒" -f $script:Stopwatch.Elapsed.TotalSeconds)
Write-Host '如需回滚：docker tag <上一个tag> campus-backend:1.0.0 后重新 up（详见 docs\部署说明.md）' -ForegroundColor Yellow
Write-Host ''
exit 0
