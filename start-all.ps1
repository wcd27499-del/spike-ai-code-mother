param(
    [switch]$Stop
)

$ErrorActionPreference = "Continue"
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$backendRoot = Join-Path $projectRoot "backend"
$frontendRoot = Join-Path $projectRoot "frontend"
$redisRoot = if ($env:SPIKE_REDIS_ROOT) { $env:SPIKE_REDIS_ROOT } else { "D:\Redis-x64-3.2.100" }
$redisExe = Join-Path $redisRoot "redis-server.exe"
$redisConfig = Join-Path $redisRoot "redis.windows.conf"

function Test-Port {
    param(
        [int]$Port,
        [string]$HostName = "127.0.0.1"
    )
    $client = New-Object System.Net.Sockets.TcpClient
    try {
        $task = $client.ConnectAsync($HostName, $Port)
        return $task.Wait(500) -and $client.Connected
    } catch {
        return $false
    } finally {
        $client.Dispose()
    }
}

function Wait-Port {
    param(
        [int]$Port,
        [int]$Seconds = 15
    )
    for ($i = 0; $i -lt $Seconds; $i++) {
        if (Test-Port $Port) { return $true }
        Start-Sleep -Seconds 1
    }
    return $false
}

function Stop-ProjectProcesses {
    $escapedRoot = [regex]::Escape($projectRoot)
    $processes = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
        Where-Object {
            ($_.Name -in @("java.exe", "node.exe", "esbuild.exe")) -and
            ($_.CommandLine -match $escapedRoot)
        }
    foreach ($processInfo in $processes) {
        Stop-Process -Id ([int]$processInfo.ProcessId) -Force -ErrorAction SilentlyContinue
        Write-Host "已停止 $($processInfo.Name) [$($processInfo.ProcessId)]"
    }

    $redisProcesses = Get-CimInstance Win32_Process -ErrorAction SilentlyContinue |
        Where-Object {
            ($_.Name -eq "redis-server.exe") -and
            ($_.CommandLine -match [regex]::Escape($redisConfig))
        }
    foreach ($processInfo in $redisProcesses) {
        Stop-Process -Id ([int]$processInfo.ProcessId) -Force -ErrorAction SilentlyContinue
        Write-Host "已停止 Redis [$($processInfo.ProcessId)]"
    }
}

if ($Stop) {
    Stop-ProjectProcesses
    Write-Host "项目服务已关闭。"
    exit 0
}

Write-Host "项目目录：$projectRoot"
Write-Host "开始检查本机服务，已运行的服务不会重复启动。"

if (-not (Test-Port 3306)) {
    Write-Warning "MySQL 3306 未连接，后端可能无法正常启动。"
} else {
    Write-Host "MySQL 3306 已连接。"
}

if (-not (Test-Port 6379)) {
    if ((Test-Path $redisExe) -and (Test-Path $redisConfig)) {
        $redisLog = Join-Path $projectRoot "redis.log"
        $redisErrorLog = Join-Path $projectRoot "redis-error.log"
        Start-Process -FilePath $redisExe -ArgumentList $redisConfig -WorkingDirectory $redisRoot -WindowStyle Hidden -RedirectStandardOutput $redisLog -RedirectStandardError $redisErrorLog
        if (Wait-Port 6379) {
            Write-Host "Redis 6379 已启动。"
        } else {
            Write-Warning "Redis 启动失败，请检查 $redisErrorLog。"
        }
    } else {
        Write-Warning "未找到本机 Redis：$redisExe"
    }
} else {
    Write-Host "Redis 6379 已在运行，不重复启动。"
}

$jar = Join-Path $backendRoot "target\spike-ai-code-mother-0.0.1-SNAPSHOT.jar"
if (-not (Test-Port 8555)) {
    if (-not (Test-Path $jar)) {
        Write-Host "未找到后端 JAR，开始使用本机 Maven 构建。"
        Push-Location $backendRoot
        try {
            & mvn -q -DskipTests package
            if ($LASTEXITCODE -ne 0) {
                throw "Maven 构建失败。"
            }
        } finally {
            Pop-Location
        }
    }
    $backendLog = Join-Path $backendRoot "backend-run.log"
    $backendErrorLog = Join-Path $backendRoot "backend-error.log"
    Start-Process -FilePath "java" -ArgumentList "-jar", $jar -WorkingDirectory $backendRoot -WindowStyle Hidden -RedirectStandardOutput $backendLog -RedirectStandardError $backendErrorLog
    if (Wait-Port 8555) {
        Write-Host "后端 8555 已启动。"
    } else {
        Write-Warning "后端启动失败，请检查 $backendErrorLog。"
    }
} else {
    Write-Host "后端 8555 已在运行，不重复启动。"
}

if (-not (Test-Port 5173)) {
    $frontendPackage = Join-Path $frontendRoot "package.json"
    $frontendModules = Join-Path $frontendRoot "node_modules"
    if (-not (Test-Path $frontendPackage)) {
        Write-Warning "未找到前端 package.json：$frontendPackage"
    } elseif (-not (Test-Path $frontendModules)) {
        Write-Warning "前端 node_modules 不存在，请先在 frontend 目录执行 npm install。"
    } else {
        $frontendLog = Join-Path $frontendRoot "frontend-run.log"
        $frontendErrorLog = Join-Path $frontendRoot "frontend-error.log"
        Start-Process -FilePath "npm.cmd" -ArgumentList "run", "dev", "--", "--host", "127.0.0.1" -WorkingDirectory $frontendRoot -WindowStyle Hidden -RedirectStandardOutput $frontendLog -RedirectStandardError $frontendErrorLog
        if (Wait-Port 5173) {
            Write-Host "前端 5173 已启动。"
        } else {
            Write-Warning "前端启动失败，请检查 $frontendErrorLog。"
        }
    }
} else {
    Write-Host "前端 5173 已在运行，不重复启动。"
}

Write-Host ""
Write-Host "启动检查完成："
Write-Host "前端：http://127.0.0.1:5173/"
Write-Host "后端：http://127.0.0.1:8555/api/health/"
Write-Host "关闭服务：pwsh -ExecutionPolicy Bypass -File .\start-all.ps1 -Stop"
