# Docs check: relative links in markdown files and archive banners.
# Usage: powershell -File tool/docs_check.ps1
# Exits with code 1 when a relative link points to a missing file or an archived
# document has no ARCHIVED banner.

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$mdFiles = @('README.md', 'AGENTS.md') | ForEach-Object { Join-Path $root $_ }
$mdFiles += Get-ChildItem -Path (Join-Path $root 'docs') -Recurse -File -Filter '*.md' |
    ForEach-Object { $_.FullName }
$mdFiles += Get-ChildItem -Path (Join-Path $root 'test') -Recurse -File -Filter '*.md' |
    ForEach-Object { $_.FullName }

$problems = New-Object System.Collections.ArrayList
$linkCount = 0
$linkPattern = '\]\(([^)\s]+)(?:\s+"[^"]*")?\)'

foreach ($file in $mdFiles) {
    $rel = $file.Substring($root.Length + 1) -replace '\\', '/'
    $text = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)
    $dir = Split-Path -Parent $file

    foreach ($m in [regex]::Matches($text, $linkPattern)) {
        $target = $m.Groups[1].Value.Trim('<', '>')
        if ($target -match '^(https?|mailto|tel):' -or $target.StartsWith('#')) { continue }
        $pathPart = ($target -split '#')[0]
        if (-not $pathPart) { continue }
        $pathPart = [uri]::UnescapeDataString($pathPart)
        $resolved = Join-Path $dir $pathPart
        $linkCount++
        if (-not (Test-Path -LiteralPath $resolved)) {
            [void]$problems.Add("$rel -> missing target '$target'")
        }
    }

    if ($rel -match '^docs/archive/[^/]+\.md$' -and $rel -notmatch '^docs/archive/README\.md$') {
        $head = ($text -split "`n" | Select-Object -First 12) -join "`n"
        if ($head -notmatch 'ARCHIVED') {
            [void]$problems.Add("$rel -> archived document without an ARCHIVED banner")
        }
    }
}

if ($problems.Count -gt 0) {
    Write-Host "Docs check FAILED ($($problems.Count) problem(s)):"
    $problems | ForEach-Object { Write-Host "  $_" }
    exit 1
}
Write-Host "Docs check OK: $($mdFiles.Count) markdown files, $linkCount relative links checked."
