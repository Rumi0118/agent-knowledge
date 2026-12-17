<#
.SYNOPSIS  Verify USER-PROMPT.md exists and contains expected historical content.
#>
$upPath = Join-Path $PSScriptRoot '..\..\USER-PROMPT.md'

if (-not (Test-Path $upPath)) {
    Write-Host "FAIL: USER-PROMPT.md does not exist"
    exit 1
}

$content = Get-Content $upPath -Encoding UTF8 -Raw

if ([string]::IsNullOrWhiteSpace($content)) {
    Write-Host "WARN: USER-PROMPT.md is empty (acceptable per asset-set, but this run should seed it)"
    # empty is acceptable per spec but for this run we want content
    exit 0
}

# Spot-check: should contain a fragment of the original PURPOSE user quote
$hasUserQuote = $content -match 'QA' -or $content -match 'production'
if (-not $hasUserQuote) {
    Write-Host "FAIL: USER-PROMPT.md does not appear to contain historical user quotes (no QA or production keywords)"
    exit 1
}

Write-Host "PASS: USER-PROMPT.md exists and contains historical content"
exit 0
