# OpenOCD を手動実行してエラー内容を確認するスクリプト
# 使い方: PowerShell で .\scripts\run-openocd-cmsis-dap.ps1 を実行
# または: エクスプローラーで右クリック → 「PowerShellで実行」

$openocd = "$env:USERPROFILE\.pico-sdk\openocd\0.12.0+dev\openocd.exe"
$scripts = "$env:USERPROFILE\.pico-sdk\openocd\0.12.0+dev\scripts"

if (-not (Test-Path $openocd)) {
    Write-Host "OpenOCD not found: $openocd" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Set-Location $scripts
Write-Host "Running OpenOCD (CMSIS-DAP + RP2350). Close with Ctrl+C or check output below." -ForegroundColor Cyan
Write-Host ""

& $openocd -f interface/cmsis-dap.cfg -f target/rp2350.cfg -c "adapter speed 1000"

Write-Host ""
Read-Host "Press Enter to exit"
