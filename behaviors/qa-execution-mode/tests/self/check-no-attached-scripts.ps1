<#
.SYNOPSIS  Verify qa-execution-mode has no attached scripts outside tests/. Singular-dir and English-script rules are vacuously satisfied.
#>
$skillDir = Join-Path $PSScriptRoot '..\..'
$ps1Files = Get-ChildItem $skillDir -Recurse -Filter '*.ps1' |
    Where-Object { $_.FullName -notmatch '\\tests\\' }

$shFiles = Get-ChildItem $skillDir -Recurse -Filter '*.sh' |
    Where-Object { $_.FullName -notmatch '\\tests\\' }

$errors = @()
if ($ps1Files.Count -gt 0) { $errors += "Non-test .ps1 files: $($ps1Files.Name -join ', ')" }
if ($shFiles.Count -gt 0)  { $errors += "Non-test .sh files: $($shFiles.Name -join ', ')" }

if ($errors.Count -gt 0) {
    Write-Host "FAIL: Has attached scripts outside tests/ directory"
    $errors | ForEach-Object { Write-Host "  - $_" }
    exit 1
}
Write-Host "PASS: No attached scripts outside tests/ (singular-dir and English-script rules vacuously satisfied)"
exit 0
