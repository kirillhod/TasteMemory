param(
    [switch]$Strict
)

# Context report: sizes of instruction docs and largest hand-written sources.
# Usage: powershell -File tool/context_report.ps1 [-Strict]
# -Strict exits with code 1 when an instruction budget is exceeded.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

function Get-TokenEstimate([string]$path) {
    $text = Get-Content -Raw -Encoding UTF8 $path
    return [math]::Round($text.Length / 3.5)
}

function Get-LineCount([string]$path) {
    return (Get-Content -Encoding UTF8 $path | Measure-Object -Line).Lines
}

$budgets = @(
    @{ Path = 'AGENTS.md';              LimitKB = 16.0 },
    @{ Path = 'test/AGENTS.md';         LimitKB = 3.0 },
    @{ Path = 'docs/CONTEXT_MAP.md';    LimitKB = 14.0 }
)

Write-Host "== Instruction budgets =="
$failed = $false
$rows = foreach ($b in $budgets) {
    $full = Join-Path $root $b.Path
    if (-not (Test-Path $full)) {
        [pscustomobject]@{ File = $b.Path; KB = 0; LimitKB = $b.LimitKB; Lines = 0; EstTokens = 0; Status = 'MISSING' }
        continue
    }
    $kb = [math]::Round((Get-Item $full).Length / 1KB, 1)
    $status = if ($kb -le $b.LimitKB) { 'ok' } else { $failed = $true; 'OVER' }
    [pscustomobject]@{
        File = $b.Path; KB = $kb; LimitKB = $b.LimitKB
        Lines = Get-LineCount $full; EstTokens = Get-TokenEstimate $full; Status = $status
    }
}
$rows | Format-Table -AutoSize

Write-Host "== Documentation (active, archive excluded) =="
$activeDocs = @('README.md') + (Get-ChildItem -Path (Join-Path $root 'docs') -File -Filter '*.md' |
    ForEach-Object { $_.FullName.Substring($root.Length + 1) -replace '\\', '/' })
$docs = foreach ($rel in $activeDocs) {
    $full = Join-Path $root $rel
    [pscustomobject]@{
        File = $rel
        KB = [math]::Round((Get-Item $full).Length / 1KB, 1)
        Lines = Get-LineCount $full
        EstTokens = Get-TokenEstimate $full
    }
}
$docs | Sort-Object KB -Descending | Format-Table -AutoSize

$archive = Get-ChildItem -Path (Join-Path $root 'docs\archive') -Recurse -File -Filter '*.md'
$archiveKB = [math]::Round(($archive | Measure-Object Length -Sum).Sum / 1KB, 1)
Write-Host "Archive (docs/archive, historical, not loaded): $($archive.Count) files, $archiveKB KB"

Write-Host "== Largest hand-written Dart files (lib + test, no generated) =="
$dart = Get-ChildItem -Path (Join-Path $root 'lib'), (Join-Path $root 'test') -Recurse -File -Filter '*.dart' |
    Where-Object { $_.FullName -notmatch '\.(freezed|g)\.dart$' -and $_.FullName -notmatch '\\generated\\' }
$top = foreach ($f in $dart) {
    [pscustomobject]@{
        File = $f.FullName.Substring($root.Length + 1) -replace '\\', '/'
        KB = [math]::Round($f.Length / 1KB, 1)
        Lines = Get-LineCount $f.FullName
        EstTokens = Get-TokenEstimate $f.FullName
    }
}
$top | Sort-Object KB -Descending | Select-Object -First 15 | Format-Table -AutoSize

$gen = Get-ChildItem -Path (Join-Path $root 'lib') -Recurse -File -Filter '*.dart' |
    Where-Object { $_.FullName -match '\.(freezed|g)\.dart$' -or $_.FullName -match '\\generated\\' }
$genKB = [math]::Round(($gen | Measure-Object Length -Sum).Sum / 1KB, 1)
Write-Host "Generated Dart files (never read whole): $($gen.Count) files, $genKB KB"

$tests = Get-ChildItem -Path (Join-Path $root 'test') -Recurse -File -Filter '*_test.dart'
Write-Host "Test files: $($tests.Count)"

$line = "Hand-written Dart: $($dart.Count) files, $([math]::Round(($dart | Measure-Object Length -Sum).Sum / 1KB, 1)) KB"

Write-Host $line
if ($failed) {
    Write-Host "BUDGET EXCEEDED: trim the instruction file(s) marked OVER."
    if ($Strict) { exit 1 }
}
