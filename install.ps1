[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' })
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$skillName = 'ctf-codex-toolkit'
$source = Join-Path $PSScriptRoot "skill\$skillName"
$codexHomePath = [IO.Path]::GetFullPath($CodexHome)
$skillsRoot = Join-Path $codexHomePath 'skills'
$target = Join-Path $skillsRoot $skillName

function Assert-ToolkitSkill {
    param(
        [Parameter(Mandatory)]
        [string]$Path,
        [Parameter(Mandatory)]
        [string]$Label
    )

    $skillFile = Join-Path $Path 'SKILL.md'
    if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
        throw "$Label is missing SKILL.md: $Path"
    }

    $contents = Get-Content -LiteralPath $skillFile -Raw
    if ($contents -notmatch '(?m)^name:\s*ctf-codex-toolkit\s*$') {
        throw "$Label is not the ctf-codex-toolkit skill: $Path"
    }
}

Assert-ToolkitSkill -Path $source -Label 'Bundled skill'
if (Test-Path -LiteralPath $target) {
    Assert-ToolkitSkill -Path $target -Label 'Existing target'
}

if (-not $PSCmdlet.ShouldProcess($target, 'Install or update Codex App skill')) {
    return
}

New-Item -ItemType Directory -Path $skillsRoot -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMddHHmmssfff'
$staging = Join-Path $skillsRoot ".$skillName.install-$PID-$stamp"
$backup = Join-Path $skillsRoot ".$skillName.backup-$PID-$stamp"

try {
    Copy-Item -LiteralPath $source -Destination $staging -Recurse -Force
    Assert-ToolkitSkill -Path $staging -Label 'Staged skill'

    if (Test-Path -LiteralPath $target) {
        Move-Item -LiteralPath $target -Destination $backup
    }

    try {
        Move-Item -LiteralPath $staging -Destination $target
    }
    catch {
        if (Test-Path -LiteralPath $backup) {
            Move-Item -LiteralPath $backup -Destination $target
        }
        throw
    }

    if (Test-Path -LiteralPath $backup) {
        Remove-Item -LiteralPath $backup -Recurse -Force
    }
}
finally {
    if (Test-Path -LiteralPath $staging) {
        Remove-Item -LiteralPath $staging -Recurse -Force
    }
}

$markerPath = Join-Path $target '.ctf-codex-toolkit.json'
$version = 'unknown'
if (Test-Path -LiteralPath $markerPath) {
    $marker = Get-Content -LiteralPath $markerPath -Raw | ConvertFrom-Json
    if ($marker.version) {
        $version = [string]$marker.version
    }
}

Write-Host "[+] Installed CTF Codex Toolkit $version"
Write-Host "[+] $target"
Write-Host '[=] Restart Codex App or open a new thread to refresh the skill list.'
