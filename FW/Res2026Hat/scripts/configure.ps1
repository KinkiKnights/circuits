# 対話で M1 を決めてから CMake 構成（ビルド前に1回）
param(
    [int]$DefaultM1 = 0
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$buildDir = Join-Path $root "build"

$input = Read-Host "Motor index M1 (0-7) [$DefaultM1]"
if ([string]::IsNullOrWhiteSpace($input)) {
    $m1 = $DefaultM1
} else {
    $m1 = [int]$input
}
if ($m1 -lt 0 -or $m1 -gt 7) {
    Write-Error "M1 must be 0-7"
}
if (($m1 + 1) -gt 7) {
    Write-Error "M1=$m1 implies M2=$($m1+1); use M1 <= 6"
}

Write-Host "Configuring with M1=$m1, M2=$($m1+1)"
cmake -S $root -B $buildDir -DM1=$m1 -DMOTOR_INDEX_PROMPT=OFF
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
