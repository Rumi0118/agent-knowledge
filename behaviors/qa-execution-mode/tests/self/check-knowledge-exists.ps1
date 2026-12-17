<#
.SYNOPSIS  Verify KNOWLEDGE.md exists in the skill directory.
#>
$path = Join-Path $PSScriptRoot '..\..\KNOWLEDGE.md'
if (Test-Path $path) {
    Write-Host "PASS: KNOWLEDGE.md exists"
    exit 0
} else {
    Write-Host "FAIL: KNOWLEDGE.md does not exist"
    exit 1
}
