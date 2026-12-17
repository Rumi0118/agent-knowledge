<#
.SYNOPSIS  Verify qa-execution-mode is at its correct canonical location for skill-class assets.
#>
$skillDir = (Resolve-Path (Join-Path $PSScriptRoot '..\..') -ErrorAction Stop).Path
$expected = Join-Path $env:USERPROFILE '.claude\skills\qa-execution-mode'
$expected = (Resolve-Path $expected -ErrorAction Stop).Path

if ($skillDir -eq $expected) {
    Write-Host "PASS: Skill is at canonical location: $skillDir"
    exit 0
} else {
    Write-Host "FAIL: Expected canonical path '$expected', found '$skillDir'"
    exit 1
}
