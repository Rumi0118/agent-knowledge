# todo-manager.ps1 v4.0.0
# Backend-agnostic TODO.md manager.
# See README.md for usage; PURPOSE.md for design rationale.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('list-open','list-categories','add','complete')]
    [string]$Action,

    [Parameter(Mandatory = $true)]
    [string]$BackendScript,

    [Parameter(Mandatory = $true)]
    [hashtable]$BackendArgs,

    [Parameter(Mandatory = $true)]
    [string]$RemotePath,

    # add
    [string]$Category,
    [string]$Summary,
    [ValidateSet('haiku','sonnet','opus')]
    [string]$Model = 'sonnet',
    [string]$BodyFile,

    # complete
    [string]$Match,

    # publish (optional)
    [string]$CommitMessageFile
)

$ErrorActionPreference = 'Stop'

function Read-Utf8 {
    param([string]$Path)
    return [IO.File]::ReadAllText($Path, [Text.UTF8Encoding]::new($false))
}

function Write-Utf8Bom {
    param([string]$Path, [string]$Content)
    [IO.File]::WriteAllText($Path, $Content, [Text.UTF8Encoding]::new($true))
}

function New-StagingPath {
    param([string]$Suffix)
    return Join-Path $env:TEMP ("todo-mgr-{0}-{1}.md" -f $PID, $Suffix)
}

function Invoke-Backend {
    param(
        [string]$BEAction,
        [string]$LocalFile,
        [string]$MessageFile
    )
    $invArgs = @{ Action = $BEAction }
    foreach ($k in $script:BackendArgs.Keys) { $invArgs[$k] = $script:BackendArgs[$k] }
    if ($BEAction -in @('read','write')) {
        $invArgs.RemotePath = $script:RemotePath
        $invArgs.LocalFile  = $LocalFile
    } elseif ($BEAction -eq 'publish') {
        $invArgs.MessageFile = $MessageFile
    }
    & $script:BackendScript @invArgs
    if ($LASTEXITCODE -ne 0) {
        throw "backend $BEAction failed (exit $LASTEXITCODE)"
    }
}

function Get-Content-Lines {
    param([string]$Path)
    $t = Read-Utf8 $Path
    return $t -split "`r?`n"
}

function Save-Lines {
    param([string]$Path, [string[]]$Lines)
    $out = ($Lines -join "`r`n")
    if (-not $out.EndsWith("`r`n")) { $out += "`r`n" }
    Write-Utf8Bom -Path $Path -Content $out
}

function Get-Categories {
    param([string[]]$Lines)
    $cats = @()
    foreach ($ln in $Lines) {
        if ($ln -match '^##\s+\[([^\]]+)\]\s*$') {
            $cats += $matches[1]
        }
    }
    return $cats
}

function Get-OpenItems {
    param([string[]]$Lines)
    # Returns list of hashes: @{Category=..; Summary=..; Model=..; TitleLine=..; LineIdx=..}
    $items = @()
    $currentCat = $null
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        $ln = $Lines[$i]
        if ($ln -match '^##\s+\[([^\]]+)\]\s*$') {
            $currentCat = $matches[1]
            continue
        }
        # Matches:  - [ ] **[Cat] Summary text**（model）
        # Also tolerates missing (model) tail for legacy items
        if ($ln -match '^- \[ \] \*\*\[([^\]]+)\]\s+(.+?)\*\*(?:（(\w+)）)?\s*(?:—.*)?$') {
            $items += [pscustomobject]@{
                Category  = $matches[1]
                Summary   = $matches[2]
                Model     = $matches[3]
                TitleLine = $ln
                LineIdx   = $i
                HeadingCat = $currentCat
            }
        }
    }
    return $items
}

function Remove-ItemBlock {
    param([string[]]$Lines, [int]$StartIdx)
    # Remove title line + all 2-space indented lines below until:
    #   - next '- [ ]' line
    #   - next '## ' heading
    #   - EOF
    $end = $StartIdx
    for ($i = $StartIdx + 1; $i -lt $Lines.Count; $i++) {
        $ln = $Lines[$i]
        if ($ln -match '^- \[ \]' -or $ln -match '^## ' -or $ln -match '^# ') { break }
        if ($ln -eq '' -or $ln.StartsWith('  ')) { $end = $i; continue }
        # Any other content (unindented text) also stops the block
        break
    }
    # Trim trailing blank line right after block
    if ($end + 1 -lt $Lines.Count -and $Lines[$end + 1] -eq '') { $end++ }
    $before = if ($StartIdx -gt 0) { $Lines[0..($StartIdx - 1)] } else { @() }
    $after  = if ($end + 1 -lt $Lines.Count) { $Lines[($end + 1)..($Lines.Count - 1)] } else { @() }
    return @($before) + @($after)
}

function Remove-EmptyHeadings {
    param([string[]]$Lines)
    # Remove '## [Cat]' headings with no '- [ ]' items below (before next heading/EOF)
    $result = @()
    $i = 0
    while ($i -lt $Lines.Count) {
        $ln = $Lines[$i]
        if ($ln -match '^##\s+\[[^\]]+\]\s*$') {
            # Peek forward
            $hasItem = $false
            $j = $i + 1
            while ($j -lt $Lines.Count) {
                $peek = $Lines[$j]
                if ($peek -match '^##\s+\[' -or $peek -match '^# ') { break }
                if ($peek -match '^- \[ \]') { $hasItem = $true; break }
                $j++
            }
            if (-not $hasItem) {
                # skip heading + all blank lines up to next heading
                $i = $j
                # also drop preceding blank line if we're accumulating one
                while ($result.Count -gt 0 -and $result[-1] -eq '') {
                    $result = $result[0..($result.Count - 2)]
                }
                continue
            }
        }
        $result += $ln
        $i++
    }
    return $result
}

function Do-Add {
    param([string[]]$Lines)
    if (-not $Category) { throw "add requires -Category" }
    if (-not $Summary)  { throw "add requires -Summary" }
    if (-not $BodyFile -or -not (Test-Path $BodyFile)) { throw "add requires -BodyFile pointing to existing file" }

    $bodyText = Read-Utf8 $BodyFile
    $bodyLines = $bodyText -split "`r?`n"
    # Strip trailing empty lines
    while ($bodyLines.Count -gt 0 -and $bodyLines[-1] -eq '') {
        $bodyLines = $bodyLines[0..($bodyLines.Count - 2)]
    }
    $indentedBody = $bodyLines | ForEach-Object { "  $_" }

    $newBlock = @()
    $newBlock += "- [ ] **[$Category] $Summary**（$Model）"
    $newBlock += "  Notes:"
    $newBlock += $indentedBody
    $newBlock += ""

    # Find target heading
    $headingIdx = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match "^##\s+\[$([Regex]::Escape($Category))\]\s*$") {
            $headingIdx = $i; break
        }
    }
    if ($headingIdx -ge 0) {
        # Insert right after heading (and any single blank line following)
        $insertAt = $headingIdx + 1
        if ($insertAt -lt $Lines.Count -and $Lines[$insertAt] -eq '') { $insertAt++ }
        $before = $Lines[0..($insertAt - 1)]
        $after  = if ($insertAt -lt $Lines.Count) { $Lines[$insertAt..($Lines.Count - 1)] } else { @() }
        return @($before) + @($newBlock) + @($after)
    }

    # No heading: create new '## [Cat]' at top under '# TODO'
    $topIdx = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match '^#\s+TODO\s*$') { $topIdx = $i; break }
    }
    if ($topIdx -lt 0) { throw "TODO.md missing '# TODO' heading" }
    $insertAt = $topIdx + 1
    if ($insertAt -lt $Lines.Count -and $Lines[$insertAt] -eq '') { $insertAt++ }
    $newHeadingBlock = @("## [$Category]", "") + $newBlock
    $before = $Lines[0..($insertAt - 1)]
    $after  = if ($insertAt -lt $Lines.Count) { $Lines[$insertAt..($Lines.Count - 1)] } else { @() }
    return @($before) + @($newHeadingBlock) + @($after)
}

function Do-Complete {
    param([string[]]$Lines)
    if (-not $Match) { throw "complete requires -Match" }
    $items = Get-OpenItems $Lines
    $hits = $items | Where-Object {
        $_.TitleLine -like "*$Match*" -or $_.Summary -like "*$Match*"
    }
    if ($hits.Count -eq 0) {
        Write-Host "ERR: no item matches '$Match'"
        exit 1
    }
    if ($hits.Count -gt 1) {
        Write-Host "ERR: $($hits.Count) items match '$Match':"
        $n = 1
        foreach ($h in $hits) {
            Write-Host "  $n. [$($h.Category)] $($h.Summary)"
            $n++
        }
        exit 1
    }
    $target = $hits[0]
    $newLines = Remove-ItemBlock $Lines $target.LineIdx
    $newLines = Remove-EmptyHeadings $newLines
    return @{
        Lines = $newLines
        Category = $target.Category
        Summary = $target.Summary
    }
}

function Do-ListOpen {
    param([string[]]$Lines)
    $items = Get-OpenItems $Lines
    $byGroup = @{}
    $order = @()
    foreach ($it in $items) {
        $key = $it.HeadingCat
        if (-not $byGroup.ContainsKey($key)) { $byGroup[$key] = @(); $order += $key }
        $byGroup[$key] += $it
    }
    $n = 1
    foreach ($grp in $order) {
        Write-Host ""
        Write-Host "## [$grp]"
        foreach ($it in $byGroup[$grp]) {
            Write-Host ("{0}. [{1}] {2}" -f $n, $it.Category, $it.Summary)
            $n++
        }
    }
    Write-Host ""
    Write-Host "Total $($items.Count) items pending"
}

function Do-ListCategories {
    param([string[]]$Lines)
    $cats = Get-Categories $Lines
    foreach ($c in $cats) { Write-Host $c }
}

# --- Main ---

$staging = New-StagingPath $Action
try {
    Invoke-Backend -BEAction 'read' -LocalFile $staging
    $lines = Get-Content-Lines $staging

    switch ($Action) {
        'list-open'       { Do-ListOpen $lines; return }
        'list-categories' { Do-ListCategories $lines; return }
        'add' {
            $newLines = Do-Add $lines
            Save-Lines $staging $newLines
            Invoke-Backend -BEAction 'write' -LocalFile $staging
            if ($CommitMessageFile) {
                if (-not (Test-Path $CommitMessageFile)) { throw "CommitMessageFile not found: $CommitMessageFile" }
                Invoke-Backend -BEAction 'publish' -MessageFile $CommitMessageFile
            }
            Write-Host "OK add: [$Category] $Summary"
        }
        'complete' {
            $res = Do-Complete $lines
            Save-Lines $staging $res.Lines
            Invoke-Backend -BEAction 'write' -LocalFile $staging
            if ($CommitMessageFile) {
                if (-not (Test-Path $CommitMessageFile)) { throw "CommitMessageFile not found: $CommitMessageFile" }
                Invoke-Backend -BEAction 'publish' -MessageFile $CommitMessageFile
            }
            Write-Host "OK complete: [$($res.Category)] $($res.Summary)"
        }
    }
} finally {
    if (Test-Path $staging) { Remove-Item $staging -Force -ErrorAction SilentlyContinue }
    $side = "$staging.basehash"
    if (Test-Path $side) { Remove-Item $side -Force -ErrorAction SilentlyContinue }
}
