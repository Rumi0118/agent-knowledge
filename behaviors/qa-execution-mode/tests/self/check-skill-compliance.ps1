<#
.SYNOPSIS  Verify SKILL.md has: version in frontmatter, ## Loading section, ## KNOWLEDGE INDEX section, ## Completion section.
#>
$path = Join-Path $PSScriptRoot '..\..\SKILL.md'
$path = (Resolve-Path $path -ErrorAction Stop).Path
$content = Get-Content $path -Encoding UTF8 -Raw
$errors  = @()

# Check frontmatter version field
if ($content -notmatch '(?m)^version\s*:\s*v\d+\.\d+\.\d+') {
    $errors += "Frontmatter missing 'version: vX.Y.Z' field"
}

# Check ## Loading section
if ($content -notmatch '(?m)^## Loading') {
    $errors += "Missing '## Loading' section"
}

# Check ## KNOWLEDGE INDEX section
if ($content -notmatch '(?m)^## KNOWLEDGE INDEX') {
    $errors += "Missing '## KNOWLEDGE INDEX' section"
}

# Check ## Completion section at end
if ($content -notmatch '(?m)^## Completion') {
    $errors += "Missing '## Completion' section"
}

if ($errors.Count -gt 0) {
    Write-Host "FAIL: SKILL.md missing required sections"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}

Write-Host "PASS: SKILL.md has version, Loading, KNOWLEDGE INDEX, Completion"
exit 0
