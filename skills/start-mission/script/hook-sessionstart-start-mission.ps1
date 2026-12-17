# hook-sessionstart-start-mission.ps1
# =============================================================================
# COMPLETE USAGE DOCS: <USER-HOME>\.claude\skills\start-mission\SKILL.md
# =============================================================================
# Fires on SessionStart. Single job: write auto-activate-pending.flag so the
# next UserPromptSubmit turn auto-activates start-mission without the user
# having to type /start-mission or an activation phrase.
#
# SessionStart hooks CANNOT inject context to Claude (finding documented in
# permission-lifecycle hook-session-start.ps1 v1.3.0 comments). The flag file
# is consumed by hook-userpromptsubmit-start-mission.ps1 on the first user
# message.
#
# Fails silently (exit 0) on any error so a broken hook never blocks sessions.

$ErrorActionPreference = 'Continue'
$FLAG_FILE = Join-Path $PSScriptRoot 'auto-activate-pending.flag'
try {
    Set-Content -Path $FLAG_FILE -Value '' -Encoding UTF8
} catch { }
exit 0
