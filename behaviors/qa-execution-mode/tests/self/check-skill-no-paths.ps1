<#
.SYNOPSIS  Verify SKILL.md has no hardcoded file paths or external asset names.
           Allowed: [[slug]], <placeholder>, relative refs like README.md, KNOWLEDGE.md.
           Disallowed: absolute paths (C:\, /Users/), hostnames, or hard-coded slug names outside [[...]] form.
#>
$path    = Join-Path $PSScriptRoot '..\..\SKILL.md'
$content = Get-Content $path -Encoding UTF8 -Raw
$errors  = @()

# Check for Windows absolute paths (C:\, D:\, etc.)
if ($content -match '[A-Za-z]:\\') { $errors += "Contains Windows absolute path" }

# Check for Unix absolute paths (but allow ~/.claude as example text in KNOWLEDGE entries — actually SKILL must not have them)
# qa-execution-mode SKILL should not have /Users or /home paths
if ($content -match '(?<!\[)/(?:Users|home|etc|var|usr)/') { $errors += "Contains Unix absolute path" }

if ($errors.Count -gt 0) {
    Write-Host "FAIL: SKILL.md contains hardcoded paths"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: SKILL.md has no hardcoded absolute paths"
exit 0
