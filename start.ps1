# Backward-compatible entry point: default to desktop mode.
# Use start-browser.bat for browser mode.
$script = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) 'start-desktop.ps1'
& powershell -NoProfile -ExecutionPolicy Bypass -File $script
exit $LASTEXITCODE
