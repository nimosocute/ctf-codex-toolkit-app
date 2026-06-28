[CmdletBinding(SupportsShouldProcess)]
param(
    [string]$CodexHome = $(if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $HOME '.codex' })
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$skillName = 'ctf-codex-toolkit'
$codexHomePath = [IO.Path]::GetFullPath($CodexHome)
$skillsRoot = [IO.Path]::GetFullPath((Join-Path $codexHomePath 'skills'))
$target = [IO.Path]::GetFullPath((Join-Path $skillsRoot $skillName))

if ([IO.Path]::GetDirectoryName($target) -ne $skillsRoot -or [IO.Path]::GetFileName($target) -ne $skillName) {
    throw "Refusing unsafe uninstall target: $target"
}

if (-not (Test-Path -LiteralPath $target)) {
    Write-Host "[=] Skill is not installed: $target"
    return
}

$skillFile = Join-Path $target 'SKILL.md'
if (-not (Test-Path -LiteralPath $skillFile -PathType Leaf)) {
    throw "Refusing to remove a directory without SKILL.md: $target"
}

$contents = Get-Content -LiteralPath $skillFile -Raw
if ($contents -notmatch '(?m)^name:\s*ctf-codex-toolkit\s*$') {
    throw "Refusing to remove a different skill: $target"
}

if ($PSCmdlet.ShouldProcess($target, 'Remove Codex App skill')) {
    Remove-Item -LiteralPath $target -Recurse -Force
    Write-Host "[+] Removed $target"
}
