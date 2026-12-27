# 対話で BOARD_ID を決めてから CMake 構成（ビルド前に1回）
param(
    [int]$DefaultBoardId = 0
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$buildDir = Join-Path $root "build"

$input = Read-Host "BOARD_ID (0-3) [$DefaultBoardId]"
if ([string]::IsNullOrWhiteSpace($input)) {
    $id = $DefaultBoardId
} else {
    $id = [int]$input
}
if ($id -lt 0 -or $id -gt 3) {
    Write-Error "BOARD_ID must be 0-3"
}

Write-Host "Configuring with BOARD_ID=$id (motors $($id*2), $($id*2+1))"
cmake -S $root -B $buildDir -DBOARD_ID=$id
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
