<#
.SYNOPSIS  Verify qa-execution-mode README.md is a flat goal-form bullet list with no sub-sections or operational steps.
.NOTES     All string literals in English per asset-set ps1 rule (no CJK).
#>
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$readmePath = (Resolve-Path $readmePath -ErrorAction Stop).Path

$lines = Get-Content $readmePath -Encoding UTF8

$errors = @()

# Must have at least one bullet
$bullets = $lines | Where-Object { $_ -match '^- ' }
if ($bullets.Count -eq 0) { $errors += "No bullets found (^- pattern)" }

# Must not have sub-section headings (##)
$subHeadings = $lines | Where-Object { $_ -match '^## ' }
if ($subHeadings.Count -gt 0) {
    $errors += "Has sub-section headings (##) -- README must be flat. Found: $($subHeadings -join ' | ')"
}

# Must not contain CLAUDE.md references (installation instruction)
$hasClaude = $lines | Where-Object { $_ -match 'CLAUDE\.md' }
if ($hasClaude.Count -gt 0) { $errors += "Contains CLAUDE.md reference (installation instruction, not a goal)" }

# Must not contain tilde-claude path (installation instruction)
$hasTildeClaude = $lines | Where-Object { $_ -match '~/.claude' }
if ($hasTildeClaude.Count -gt 0) { $errors += "Contains ~/.claude path (installation instruction, not a goal)" }

if ($errors.Count -gt 0) {
    Write-Host "FAIL: README.md is not a goal-form bullet list"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}

Write-Host "PASS: README.md is a flat goal-form bullet list ($($bullets.Count) bullets, no ## sub-sections)"
exit 0
