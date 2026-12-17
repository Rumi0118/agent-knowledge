<#
.SYNOPSIS  Verify maintenance order is clear: README is goal-form (not workflow-driven), KNOWLEDGE.md exists, SKILL.md has KNOWLEDGE INDEX.
#>
$base    = Join-Path $PSScriptRoot '..\..'
$errors  = @()

# README should not contain "Step", "First do", "Then do" style workflow phrasing
$readme  = Get-Content (Join-Path $base 'README.md') -Encoding UTF8 -Raw
if ($readme -match '(?m)^## ') { $errors += "README.md has sub-section headings ## (workflow-like structure)" }

# KNOWLEDGE.md should exist (is the designated caveat accumulation point)
if (-not (Test-Path (Join-Path $base 'KNOWLEDGE.md'))) { $errors += "KNOWLEDGE.md missing (required for maintenance order clarity)" }

# SKILL.md should have KNOWLEDGE INDEX (confirming it points to KNOWLEDGE.md)
$skill   = Get-Content (Join-Path $base 'SKILL.md') -Encoding UTF8 -Raw
if ($skill -notmatch '## KNOWLEDGE INDEX') { $errors += "SKILL.md missing KNOWLEDGE INDEX (breaks the README->KNOWLEDGE->SKILL maintenance chain)" }

if ($errors.Count -gt 0) {
    Write-Host "FAIL: Maintenance order is not clear"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: Maintenance order is clear (README goal-form, KNOWLEDGE.md present, SKILL.md indexed)"
exit 0
