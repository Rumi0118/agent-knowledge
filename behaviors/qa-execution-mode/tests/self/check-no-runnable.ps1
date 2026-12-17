<#
.SYNOPSIS  Verify no agent-facing runnable (command .md, plugin, desktop-tool) exists in qa-execution-mode.
#>
$skillDir = Join-Path $PSScriptRoot '..\..'
$errors   = @()

# Check for command .md files (would be named same as skill in commands/)
$cmdPath = Join-Path $env:USERPROFILE '.claude\commands\qa-execution-mode.md'
if (Test-Path $cmdPath) { $errors += "Agent-facing command found: $cmdPath" }

# Check for plugin or desktop-tool indicators inside skill dir
$indicators = @('plugin.json','desktop-tool.json','manifest.json')
foreach ($ind in $indicators) {
    if (Test-Path (Join-Path $skillDir $ind)) { $errors += "Found indicator file: $ind" }
}

if ($errors.Count -gt 0) {
    Write-Host "FAIL: Agent-facing runnable detected"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: No agent-facing runnable present"
exit 0
