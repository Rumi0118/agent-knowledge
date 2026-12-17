<#
.SYNOPSIS  Verify README.md has no frontmatter or a valid kind field (functional/knowledge/project).
#>
$readmePath = Join-Path $PSScriptRoot '..\..\README.md'
$readmePath = (Resolve-Path $readmePath -ErrorAction Stop).Path
$content    = Get-Content $readmePath -Encoding UTF8 -Raw

# If no frontmatter delimiter at all, that is correct (treated as functional)
if ($content -notmatch '(?s)^---\s*\n') {
    Write-Host "PASS: README.md has no frontmatter (treated as functional kind)"
    exit 0
}

# Extract frontmatter block
if ($content -match '(?s)^---\s*\n(.+?)\n---') {
    $fm = $Matches[1]
    if ($fm -match 'kind\s*:\s*(\S+)') {
        $kind = $Matches[1].Trim()
        $valid = @('functional','knowledge','project')
        if ($valid -contains $kind) {
            Write-Host "PASS: README.md frontmatter kind=$kind (valid)"
            exit 0
        } else {
            Write-Host "FAIL: README.md frontmatter kind='$kind' is not one of: functional, knowledge, project"
            exit 1
        }
    } else {
        Write-Host "PASS: README.md has frontmatter but no kind field (treated as functional)"
        exit 0
    }
}

Write-Host "FAIL: README.md has opening --- but no closing ---"
exit 1
