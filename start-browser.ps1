# Browser development: serve the frontend and HTTP API from server.exe, then open the browser.
# Desktop development intentionally uses start-desktop.ps1 instead.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$port = 2048

function Stop-Listener([int]$p) {
    $lines = netstat -ano | Select-String ":$p\s+.*LISTENING"
    foreach ($line in $lines) {
        $procId = ($line -split '\s+')[-1]
        if ($procId -match '^\d+$') {
            try { Stop-Process -Id ([int]$procId) -Force -ErrorAction Stop }
            catch { try { & taskkill /f /pid $procId 2>$null | Out-Null } catch { } }
        }
    }
}

function Wait-Port([int]$p, [int]$seconds) {
    for ($i = 0; $i -lt $seconds * 2; $i++) {
        try {
            $c = New-Object System.Net.Sockets.TcpClient
            if ($c.ConnectAsync('127.0.0.1', $p).Wait(300)) { $c.Close(); return $true }
            $c.Close()
        } catch { }
        Start-Sleep -Milliseconds 500
    }
    return $false
}

$cargo = (Get-Command cargo -ErrorAction SilentlyContinue).Source
if (-not $cargo) { Write-Host 'cargo not found; check Rust installation.' -ForegroundColor Red; exit 1 }

Stop-Listener $port
try { Get-Process NovelReader -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }

$logDir = Join-Path $root 'logs'
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

Write-Host 'Starting HTTP server...' -ForegroundColor Cyan
$server = Start-Process -FilePath $cargo -ArgumentList @('run', '--bin', 'server', '--', '--no-open') -WorkingDirectory (Join-Path $root 'src-tauri') -WindowStyle Hidden -PassThru -RedirectStandardOutput (Join-Path $logDir 'server.log') -RedirectStandardError (Join-Path $logDir 'server.err.log')

try {
    Start-Sleep -Seconds 2
    if ($server.HasExited) {
        Write-Host 'Server exited immediately; see logs\server.log and logs\server.err.log.' -ForegroundColor Red
        exit 1
    }
    if (-not (Wait-Port $port 180)) {
        Write-Host 'Server failed to start; see logs\server.log and logs\server.err.log.' -ForegroundColor Red
        exit 1
    }

    $url = "http://127.0.0.1:$port"
    Write-Host "Browser mode: $url" -ForegroundColor Green
    Start-Process $url
    Write-Host 'Server is running. Press Ctrl+C to stop.' -ForegroundColor Yellow
    Wait-Process -Id $server.Id
} finally {
    Stop-Listener $port
    if ($server -and -not $server.HasExited) {
        try { Stop-Process -Id $server.Id -Force -ErrorAction SilentlyContinue } catch { }
    }
}
