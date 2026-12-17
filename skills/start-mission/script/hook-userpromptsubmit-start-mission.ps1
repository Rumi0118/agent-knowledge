# hook-userpromptsubmit-start-mission.ps1
# =============================================================================
# COMPLETE USAGE DOCS: <USER-HOME>\.claude\skills\start-mission\SKILL.md
# =============================================================================
# Fires on UserPromptSubmit. Single job: ENTRY.
#   - Detect the auto-activate flag from SessionStart hook, OR one of the
#     current activation phrases (/start-mission, start mission).
#   - When either fires, inject the activation-procedure prompt and probe
#     permission-lifecycle pending audit state into entry text.
#   - Consume the flag (delete it) so we do not re-inject on later turns.
#
# What this hook does NOT do (v1.0.0 delta from the retired work-mode hook):
#   - No PERSIST branch: no per-turn routing-table injection. Middle-of-session
#     rules live in delegation-planning; there is no cross-skill arbitration to
#     enforce every turn.
#   - No EXIT branch: there is no mid-session off toggle. Session ends -> SKILL
#     unloads naturally. Use /close to wrap up.
#   - No state file: activation is idempotent per turn. Manual re-invocation
#     via /start-mission mid-session just re-emits the entry text.
#
# ENGLISH-ONLY POLICY: This script contains no CJK characters. PowerShell 5.1
# on Windows without a BOM parses this file as CP950/ANSI, silently corrupting
# any CJK literals. The entry text below is written in English; the receiving
# SKILL (start-mission) is bilingual and provides zh-TW guidance in its body.
# CJK activation phrases like 開始任務 are NOT wired here for the same reason;
# users type /start-mission or "start mission" instead.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$FLAG_FILE = Join-Path $PSScriptRoot 'auto-activate-pending.flag'

function Emit-Nothing { Write-Output '{}'; exit 0 }

function Emit-Context {
    param([string]$Text)
    $out = @{ hookSpecificOutput = @{ additionalContext = $Text } } | ConvertTo-Json -Depth 5
    Write-Output $out
    exit 0
}

try {
    $stdinReader = New-Object System.IO.StreamReader(
        [Console]::OpenStandardInput(), [System.Text.Encoding]::UTF8)
    $raw = $stdinReader.ReadToEnd()
    $payload = $null
    try { $payload = $raw | ConvertFrom-Json } catch { $payload = $null }

    $msg = ''
    if ($payload -and $payload.prompt) { $msg = [string]$payload.prompt }

    $onAll = @('/start-mission', 'start mission', 'start-mission')

    function Test-Any {
        param([string]$text, [string[]]$pats)
        foreach ($p in $pats) { if ($text -match [regex]::Escape($p)) { return $true } }
        return $false
    }

    $lower = $msg.ToLower()
    $hasFlag = Test-Path $FLAG_FILE
    $isActivation = (Test-Any $lower $onAll) -or $hasFlag

    if (-not $isActivation) { Emit-Nothing }

    if ($hasFlag) {
        try { Remove-Item $FLAG_FILE -Force -ErrorAction SilentlyContinue } catch { }
    }

    $auditPath = (Join-Path $env:USERPROFILE '.claude\hooks\permission-lifecycle\pending-audit.json')
    $auditStatus = 'none'
    if (Test-Path $auditPath) {
        try {
            $audit = Get-Content $auditPath -Raw -Encoding UTF8 | ConvertFrom-Json
            if ($audit -and $audit.delta -ge $audit.threshold) {
                $auditStatus = "$($audit.delta) pending audits"
            }
        } catch {
            $auditStatus = 'parse error'
        }
    }

    $entry = @"
[start-mission] Activation phrase or SessionStart flag detected. Before ANY other tool call, follow start-mission SKILL section 2 exactly:

  1. Skill(skill="delegation-planning")
     - If not in the available skill list, mark it as X not installed in the entry report and continue; do not abort.
     - delegation-enhance / delegation-maintenance are NOT loaded here. They are invoked by /close at session wrap-up.
  2. permission-lifecycle audit status: $auditStatus (already probed by hook; do not re-Read pending-audit.json).
  3. Emit the four-line entry report (format defined in start-mission SKILL section 2 step 3).

After the report, proceed directly to the user's actual request this turn. Do not pause for confirmation.
This hook only injects the ENTRY prompt this turn. No further per-turn injection will occur.
"@
    Emit-Context $entry

} catch {
    Write-Output '{}'
    exit 0
}
