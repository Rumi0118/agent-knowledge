<#
.SYNOPSIS  Verify all four functional kind files exist in qa-execution-mode.
#>
$base = Join-Path $PSScriptRoot '..\..'
$required = @('README.md','USER-PROMPT.md','SKILL.md','KNOWLEDGE.md')
$errors = @()
foreach ($f in $required) {
    $full = Join-Path $base $f
    if (-not (Test-Path $full)) { $errors += "Missing: $f" }
}
if ($errors.Count -gt 0) {
    Write-Host "FAIL: Functional kind files missing"
    $errors | ForEach-Object { Write-Host "  $_" }
    exit 1
}
Write-Host "PASS: All four functional kind files present ($($required -join ', '))"
exit 0
