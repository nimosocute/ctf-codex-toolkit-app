[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$skillRoot = Join-Path $PSScriptRoot 'skill\ctf-codex-toolkit'
$required = @(
    'SKILL.md',
    '.ctf-codex-toolkit.json',
    'agents\openai.yaml',
    'references\windows-runtime.md',
    'references\navigation.md',
    'scripts\init_challenge.py',
    'scripts\binary_sample_triage.py',
    'scripts\endpoint_sibling_runner.py'
)

foreach ($relativePath in $required) {
    $fullPath = Join-Path $skillRoot $relativePath
    if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
        throw "Missing required file: $relativePath"
    }
}

$skillFiles = @(Get-ChildItem -LiteralPath $skillRoot -Recurse -Filter 'SKILL.md' -File)
if ($skillFiles.Count -ne 1) {
    throw "Expected exactly one SKILL.md, found $($skillFiles.Count)"
}

$skillContents = Get-Content -LiteralPath (Join-Path $skillRoot 'SKILL.md') -Raw
if ($skillContents -notmatch '(?m)^name:\s*ctf-codex-toolkit\s*$') {
    throw 'SKILL.md has an invalid name.'
}
if ($skillContents -notmatch 'Do not use for ordinary coding') {
    throw 'SKILL.md must preserve its CTF-only trigger boundary.'
}

$marker = Get-Content -LiteralPath (Join-Path $skillRoot '.ctf-codex-toolkit.json') -Raw | ConvertFrom-Json
if (-not $marker.version -or $marker.mode -ne 'codex-app-skill') {
    throw 'Invalid toolkit version marker.'
}

$categoriesRoot = Join-Path $skillRoot 'references\categories'
$expectedCategories = @(
    'ctf-ai-ml',
    'ctf-crypto',
    'ctf-forensics',
    'ctf-malware',
    'ctf-misc',
    'ctf-osint',
    'ctf-pwn',
    'ctf-reverse',
    'ctf-web',
    'ctf-writeup'
)
foreach ($category in $expectedCategories) {
    if (-not (Test-Path -LiteralPath (Join-Path $categoriesRoot "$category\index.md") -PathType Leaf)) {
        throw "Missing category index: $category"
    }
}

$forbiddenNames = @('AGENTS.md', 'ctf_pre_tool_guard.py', 'ctf_stop_guard.py', 'ctf-codex-wsl.ps1')
$forbidden = @(Get-ChildItem -LiteralPath $skillRoot -Recurse -File | Where-Object { $_.Name -in $forbiddenNames })
if ($forbidden.Count -gt 0) {
    throw "Forbidden global-policy or launcher files found: $($forbidden.FullName -join ', ')"
}

$fileCount = @(Get-ChildItem -LiteralPath $skillRoot -Recurse -File -Force).Count
Write-Host "[+] Skill validation passed"
Write-Host "[+] Version: $($marker.version)"
Write-Host "[+] Files: $fileCount"
