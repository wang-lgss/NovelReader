# Desktop development: Tauri loads the embedded frontend and all APIs use Tauri invoke.
# The HTTP server is intentionally not started here; browser mode has its own script.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$tauriCli = Join-Path $root 'node_modules\.bin\tauri.cmd'
$config = Join-Path $root 'src-tauri\tauri.desktop.conf.json'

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

if (-not (Test-Path $tauriCli)) {
    Write-Host 'tauri CLI not found; run npm install first.' -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $config)) {
    Write-Host "Missing config: $config" -ForegroundColor Red
    exit 1
}

try { Get-Process NovelReader -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }
Stop-Listener 2048

Write-Host 'Starting desktop window (Tauri invoke, no HTTP API server)...' -ForegroundColor Cyan
& $tauriCli dev --config $config
exit $LASTEXITCODE
