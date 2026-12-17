<#
.SYNOPSIS  Verify SKILL.md (functional kind) has no external workflow steps or route guidance.
           Allowed: internal capability descriptions, Loading self-check, Persistence section.
           Disallowed: numbered multi-step dispatch sequences, "Step 1: ... Step 2: ..." that route to external assets.
#>
$path    = Join-Path $PSScriptRoot '..\..\SKILL.md'
$content = Get-Content $path -Encoding UTF8 -Raw

# Check for patterns indicating external routing (dispatch to other skills/commands)
$routingPatterns = @(
    'Dispatch',
    'dispatch to',
    'hand off to',
    'Route to',
    'invoke.*skill',
    'call.*execute-'
)

$errors = @()
foreach ($p in $routingPatterns) {
    if ($content -imatch $p) {
        $errors += "Possible external routing pattern: '$p'"
    }
}

if ($errors.Count -gt 0) {
    Write-Host "FAIL: SKILL.md may contain external workflow/routing steps"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: SKILL.md has no external workflow routing patterns"
exit 0
