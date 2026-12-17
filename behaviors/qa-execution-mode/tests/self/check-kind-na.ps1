<#
.SYNOPSIS  Verify qa-execution-mode is functional kind: no CONTENT.md (knowledge kind) and no STATE.md (project kind).
#>
$skillDir = Join-Path $PSScriptRoot '..\..'
$errors   = @()

if (Test-Path (Join-Path $skillDir 'CONTENT.md')) { $errors += "CONTENT.md present — would indicate knowledge kind (not applicable)" }
if (Test-Path (Join-Path $skillDir 'STATE.md'))   { $errors += "STATE.md present — would indicate project kind (not applicable)" }

if ($errors.Count -gt 0) {
    Write-Host "FAIL: Non-functional kind files detected"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: No CONTENT.md or STATE.md; qa-execution-mode is correctly functional kind"
exit 0
