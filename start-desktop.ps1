# Desktop development: Tauri loads the embedded frontend and all APIs use Tauri invoke.
# The HTTP server is intentionally not started here; browser mode has its own script.
$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $root

$tauriCli = Join-Path $root 'node_modules\.bin\tauri.cmd'
$config = Join-Path $root 'src-tauri\tauri.desktop.conf.json'

if (-not (Test-Path $tauriCli)) {
    Write-Host 'tauri CLI not found; run npm install first.' -ForegroundColor Red
    exit 1
}
if (-not (Test-Path $config)) {
    Write-Host "Missing config: $config" -ForegroundColor Red
    exit 1
}

try { Get-Process NovelReader -ErrorAction SilentlyContinue | Where-Object { $_.Path -and $_.Path.StartsWith(($root.TrimEnd('\') + '\'), [StringComparison]::OrdinalIgnoreCase) } | Stop-Process -Force -ErrorAction SilentlyContinue } catch { }

# Stop only this project's old browser server; do not touch other port 2048 listeners.
$rootPrefix = $root.TrimEnd('\') + '\'
$lines = netstat -ano | Select-String ':2048\s+.*LISTENING'
foreach ($line in $lines) {
    $procId = ($line -split '\s+')[-1]
    if ($procId -notmatch '^\d+$') { continue }
    $proc = Get-Process -Id ([int]$procId) -ErrorAction SilentlyContinue
    if (-not $proc) { continue }
    $path = $null
    try { $path = $proc.Path } catch { }
    $owned = ($proc.ProcessName -in @('server', 'NovelReader')) -and $path -and $path.StartsWith($rootPrefix, [StringComparison]::OrdinalIgnoreCase)
    if ($owned) { try { Stop-Process -Id $proc.Id -Force -ErrorAction SilentlyContinue } catch { } }
}

Write-Host 'Starting desktop window (Tauri invoke, no HTTP API server)...' -ForegroundColor Cyan
& $tauriCli dev --config $config
exit $LASTEXITCODE
