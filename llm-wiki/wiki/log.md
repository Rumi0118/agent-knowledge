# Wiki Log

Append-only record of all ingest, lint, and query operations.

---

[INGEST] 2026-08-23 | files: session-20260819-2352-game-scheduler-hard-kill-watcher.md, session-20260820-0000-ciminstance-self-match.md, session-20260820-0010-workflow-backup-git-scope.md, session-20260820-1200-hook-bash-encoding-traps.md, session-20260820-1200-skill-index-direct-listing.md, session-20260820-1330-close-cleanup.md, session-20260821-1900-close-cleanup-decisions.md, session-20260822-0001-nas-deploy-cleanup.md, session-20260822-sikulix-arch-log-facts.md, session-20260823-0000-close-todo-plan-cleanup.md, session-20260823-0000-permission-lifecycle-audit.md, session-20260823-0000-qa-mode-hook-build.md, session-20260823-0000-wiki-ingest-nas-push-repair.md, session-20260823-0430-game-scheduler-pause-window.md, session-20260823-2231-pc-resource-reduction.md | archived: sources/2026-08-23-010 through 024 | pages: game-automation-system.md (updated), claude-tool-rules.md (updated), claude-workflow-rules.md (updated), backup-system.md (updated), permission-lifecycle.md (updated), home-infrastructure.md (updated), memory-and-skill-system.md (updated)

---

[INIT]   2026-08-20 | wiki initialized | pages: 0
[INGEST] 2026-08-20 | batch: 56 memory files (common/ + home/) | archived: sources/2026-08-20-001-memory-import/ | pages created: game-automation-system, stock-query-system, commute-weather-system, home-infrastructure, todo-management-system, claude-workflow-rules, claude-tool-rules, memory-and-skill-system
[INGEST] 2026-08-20 | batch: 36 skill knowledge files (KNOWLEDGE.md/PURPOSE.md) | archived: sources/2026-08-20-002-skill-knowledge-import/ | pages created: session-lifecycle-system, backup-system, permission-lifecycle(stub) | pages updated: game-automation-system, todo-management-system, memory-and-skill-system | files read: claude-backup-PURPOSE/KNOWLEDGE, start-mission-PURPOSE/KNOWLEDGE, delegation-enhance-PURPOSE, game-scheduler-PURPOSE/KNOWLEDGE, todo-management-KNOWLEDGE, asset-set-KNOWLEDGE, game-automation-ops-KNOWLEDGE | files archived without full read: 28 others (todo-management-PURPOSE garbled; see sources/)
[LINT]   2026-08-20 | orphans: 0 | dead-links: 0 | broken-refs: 2 (fixed) | unsourced: 0 | contradictions: 0 | stale-stubs: 0
[INGEST] 2026-08-20 | batch: sources/ remaining reads | pages created: gemini-cli-system, creditcard-statement-sync, qa-execution-mode | pages updated: game-automation-system(Nikke bugs), session-lifecycle-system(execute-item TDD) | skipped (low value): game-sikulix-gf2, game-sikulix-screen-capture, game-sikulix-template-recapture, game-log-bridge, todo-google-tasks-sync, todo-claude-scope-tag, execute-division, delegation-maintenance
[INGEST] 2026-08-22 | file: session-20260822-0000-llm-wiki-setup.md | archived: sources/2026-08-22-003-session-20260822-0000-llm-wiki-setup/ | pages created: wiki-save-skill | pages updated: backup-system, session-lifecycle-system
[INGEST] 2026-08-23 | file: session-20260820-0000-q2-gamelog-compress-recovery.md | archived: sources/2026-08-23-004-session-20260820-0000-q2-gamelog-compress-recovery/ | pages updated: game-automation-system(Log壓縮+SFX組裝規則)
[INGEST] 2026-08-23 | file: session-20260821-0900-nikke-check-tool-ops-wiki.md | archived: sources/2026-08-23-005-session-20260821-0900-nikke-check-tool-ops-wiki/ | pages updated: game-automation-system(NikkeCheck.sikuli)
[INGEST] 2026-08-23 | file: session-20260821-1824-nas-log-backup-path-fix.md | archived: sources/2026-08-23-006-session-20260821-1824-nas-log-backup-path-fix/ | pages updated: game-automation-system(NAS磁碟機對應+dropbox-game-bridge正確路徑+push-log頻率)
[INGEST] 2026-08-23 | file: session-20260822-0000-nas-todo-app-node.md | archived: sources/2026-08-23-007-session-20260822-0000-nas-todo-app-node/ | pages created: ipad-todo-app
[INGEST] 2026-08-23 | file: session-20260822-0000-pokecard-sikulix-bugs.md | archived: sources/2026-08-23-008-session-20260822-0000-pokecard-sikulix-bugs/ | pages updated: game-automation-system(PokeCard section)
[INGEST] 2026-08-23 | file: session-20260823-0000-nikke-openbox-cleanup.md | archived: sources/2026-08-23-009-session-20260823-0000-nikke-openbox-cleanup/ | pages updated: game-automation-system(OpenBox演進+NikkeCheck commit)
[LINT]   2026-08-23 | orphans: 1 (wiki-save-skill — fixed, added to index) | dead-links: 0 | broken-refs: 0 | unsourced: 0 | contradictions: 0 | stale-stubs: 0
[INGEST] 2026-08-25 | file: session-20260825-0000-qa-mode-enforcement.md | archived: sources/2026-08-25-025-session-20260825-0000-qa-mode-enforcement/ | pages updated: qa-execution-mode.md (Hook強制性限制段落)
[INGEST] 2026-08-25 | file: session-20260825-0044-pokecard-semaphore-fix.md | archived: sources/2026-08-25-026-session-20260825-0044-pokecard-semaphore-fix/ | pages updated: game-automation-system.md (NIKKE停止不清鎖規則)
[INGEST] 2026-08-25 | file: session-20260825-1219-pokecard-reboot-bat-window.md | archived: sources/2026-08-25-027-session-20260825-1219-pokecard-reboot-bat-window/ | pages updated: game-automation-system.md (BackTitle/RebootRemote機制+bat pause未落地)
[INGEST] 2026-08-26 | file: memory-home-project_sikulix_game_automation.md | archived: sources/2026-08-26-028-memory-home-project-sikulix-game-automation/ | pages: dropbox-sync-layer.md (new), pic-click-migration.md (new), game-automation-system.md (引擎環境/AutoHotkeyScript/2026-08-04 bat事故/2026-08-08 deadlock/Nikke加速計畫/封存決策/log舊機制/gitignore明細/長期待辦)
[INGEST] 2026-08-26 | file: memory-home-project_nikke_runcmd_dependency.md | archived: sources/2026-08-26-029-memory-home-project-nikke-runcmd-dependency/ | pages: game-automation-system.md (RunCMD原始碼+2026-08-14時間軸+診斷log關鍵字表)
[INGEST] 2026-08-26 | file: memory-home-project_sikulix_stray_ide_process.md | archived: sources/2026-08-26-030-memory-home-project-sikulix-stray-ide-process/ | pages: game-automation-system.md (IDE版本1.1.0查證依據+兩種症狀錯誤字串+2026-07-26案例)
[INGEST] 2026-08-26 | file: memory-home-project_game_scheduler_semaphore_design.md | archived: sources/2026-08-26-031-memory-home-project-game-scheduler-semaphore-design/ | pages: game-automation-system.md (semaphore設計決策表+單一pending slot規則，並修正原本指向錯誤頁面的回指)
[INGEST] 2026-08-26 | file: memory-home-project_home_devices.md | archived: sources/2026-08-26-032-memory-home-project-home-devices/ | pages: home-infrastructure.md (單一真相來源規約+Sonoff刷機待查證+插座卡片痛點+TODO交叉引用+待補充四項)
[INGEST] 2026-08-26 | file: memory-home-project_cowork_nox_conflict.md | archived: sources/2026-08-26-033-memory-home-project-cowork-nox-conflict/ | pages: home-infrastructure.md (Missing HCS原文+硬體四項檢查+HypervisorPresent=False+使用者原話+不再建議規則)
[INGEST] 2026-08-26 | file: memory-home-reference_memory_dir_is_junction_to_workflow_backup.md | archived: sources/2026-08-26-034-memory-home-reference-memory-dir-is-junction-to-workflow-backup/ | pages: home-infrastructure.md (MEMORY.md覆寫被佔用解釋+2026-08-13 item-003假PASS事故+跨機器bootstrap提醒)
[INGEST] 2026-08-26 | file: memory-home-reference_plans_folder.md | archived: sources/2026-08-26-035-memory-home-reference-plans-folder/ | pages: home-infrastructure.md (兩份計畫檔名表)
[INGEST] 2026-08-26 | file: memory-home-project_stock_query_tool.md | archived: sources/2026-08-26-036-memory-home-project-stock-query-tool/ | pages: stock-query-system.md (修正方案5/6順序錯置+各方案欄位明細+TWTB4U誤用更正+6個Format helper+測試證據+分工原則)
[INGEST] 2026-08-26 | file: memory-home-project_tw_stock_holdings.md | archived: sources/2026-08-26-037-memory-home-project-tw-stock-holdings/ | pages: stock-query-system.md (購入判斷依據200-250目標價+0050追蹤目的+基礎背景鎖定規則)
[INGEST] 2026-08-26 | file: memory-home-project_commute_weather_app.md | archived: sources/2026-08-26-038-memory-home-project-commute-weather-app/ | pages: commute-weather-system.md (建置日期+搬移紀錄+test_0721.ps1+DisplayDateStart/End+SelectedDateChanged+SizeToContent行為+完整捷徑參數)
[INGEST] 2026-08-26 | file: memory-home-reference_cwa_opendata_api.md | archived: sources/2026-08-26-039-memory-home-reference-cwa-opendata-api/ | pages: commute-weather-system.md (knowledge asset三檔結構+更新規則+保留pointer的理由)
[INGEST] 2026-08-26 | file: memory-common-feedback_auto_allow_management.md | archived: sources/2026-08-26-040-memory-common-feedback-auto-allow-management/
[INGEST] 2026-08-26 | file: memory-common-feedback_auto_allow_own_creations.md | archived: sources/2026-08-26-041-memory-common-feedback-auto-allow-own-creations/
[INGEST] 2026-08-26 | file: memory-common-feedback_auto_allow_scripts.md | archived: sources/2026-08-26-042-memory-common-feedback-auto-allow-scripts/
[INGEST] 2026-08-26 | file: memory-common-feedback_bash_tool_for_scripts.md | archived: sources/2026-08-26-043-memory-common-feedback-bash-tool-for-scripts/
[INGEST] 2026-08-26 | file: memory-common-feedback_bash_vs_powershell_tool_dollar_vars.md | archived: sources/2026-08-26-044-memory-common-feedback-bash-vs-powershell-tool-dollar-vars/
[INGEST] 2026-08-26 | file: memory-common-feedback_batch_edits.md | archived: sources/2026-08-26-045-memory-common-feedback-batch-edits/
[INGEST] 2026-08-26 | file: memory-common-feedback_confirm_before_run.md | archived: sources/2026-08-26-046-memory-common-feedback-confirm-before-run/
[INGEST] 2026-08-26 | file: memory-common-feedback_confirm_clarity.md | archived: sources/2026-08-26-047-memory-common-feedback-confirm-clarity/
[INGEST] 2026-08-26 | file: memory-common-feedback_feedback_ps1_encoding_utf8bom.md | archived: sources/2026-08-26-048-memory-common-feedback-feedback-ps1-encoding-utf8bom/
[INGEST] 2026-08-26 | file: memory-common-feedback_feedback_todo_skill_garbled_fallback.md | archived: sources/2026-08-26-049-memory-common-feedback-feedback-todo-skill-garbled-fallback/
[INGEST] 2026-08-26 | file: memory-common-feedback_log_review_scope_discipline.md | archived: sources/2026-08-26-050-memory-common-feedback-log-review-scope-discipline/
[INGEST] 2026-08-26 | file: memory-common-feedback_mark_chapter_on_background_wait.md | archived: sources/2026-08-26-051-memory-common-feedback-mark-chapter-on-background-wait/
[INGEST] 2026-08-26 | file: memory-common-feedback_memory_usage.md | archived: sources/2026-08-26-052-memory-common-feedback-memory-usage/
[INGEST] 2026-08-26 | file: memory-common-feedback_no_deferral_on_agreed_scope.md | archived: sources/2026-08-26-053-memory-common-feedback-no-deferral-on-agreed-scope/
[INGEST] 2026-08-26 | file: memory-common-feedback_pending_question_reminder.md | archived: sources/2026-08-26-054-memory-common-feedback-pending-question-reminder/
[INGEST] 2026-08-26 | file: memory-common-feedback_permission_path_format_windows.md | archived: sources/2026-08-26-055-memory-common-feedback-permission-path-format-windows/
[INGEST] 2026-08-26 | file: memory-common-feedback_process_log_reminder.md | archived: sources/2026-08-26-056-memory-common-feedback-process-log-reminder/
[INGEST] 2026-08-26 | file: memory-common-feedback_reply_language_chinese.md | archived: sources/2026-08-26-057-memory-common-feedback-reply-language-chinese/
[INGEST] 2026-08-26 | file: memory-common-feedback_retired_folder_fallback.md | archived: sources/2026-08-26-058-memory-common-feedback-retired-folder-fallback/
[INGEST] 2026-08-26 | file: memory-common-feedback_review_before_proceed.md | archived: sources/2026-08-26-059-memory-common-feedback-review-before-proceed/
[INGEST] 2026-08-26 | file: memory-common-feedback_skill_maintenance.md | archived: sources/2026-08-26-060-memory-common-feedback-skill-maintenance/
[INGEST] 2026-08-26 | file: memory-common-feedback_skill_placement.md | archived: sources/2026-08-26-061-memory-common-feedback-skill-placement/
[INGEST] 2026-08-26 | file: memory-common-feedback_skill_taxonomy_check.md | archived: sources/2026-08-26-062-memory-common-feedback-skill-taxonomy-check/
[INGEST] 2026-08-26 | file: memory-common-feedback_test_before_delivery.md | archived: sources/2026-08-26-063-memory-common-feedback-test-before-delivery/
[INGEST] 2026-08-26 | file: memory-common-feedback_todo_edit_triggers_backup_push.md | archived: sources/2026-08-26-064-memory-common-feedback-todo-edit-triggers-backup-push/
[INGEST] 2026-08-26 | file: memory-common-feedback_token_efficient_long_sessions.md | archived: sources/2026-08-26-065-memory-common-feedback-token-efficient-long-sessions/
[INGEST] 2026-08-26 | file: memory-common-feedback_use_memory_manager.md | archived: sources/2026-08-26-066-memory-common-feedback-use-memory-manager/
[INGEST] 2026-08-26 | file: memory-common-feedback_use_skill_manager.md | archived: sources/2026-08-26-067-memory-common-feedback-use-skill-manager/
[INGEST] 2026-08-26 | file: memory-common-feedback_work_script_docs_chinese.md | archived: sources/2026-08-26-068-memory-common-feedback-work-script-docs-chinese/
[INGEST] 2026-08-26 | file: memory-common-feedback-ciminstance-self-match-filter.md | archived: sources/2026-08-26-069-memory-common-feedback-ciminstance-self-match-filter/
[INGEST] 2026-08-26 | file: memory-common-feedback-git-add-scope-own-session-only.md | archived: sources/2026-08-26-070-memory-common-feedback-git-add-scope-own-session-only/
[INGEST] 2026-08-26 | file: memory-common-reference_google_tasks_connection.md | archived: sources/2026-08-26-071-memory-common-reference-google-tasks-connection/
[INGEST] 2026-08-26 | file: memory-common-reference_todo_sync_target.md | archived: sources/2026-08-26-072-memory-common-reference-todo-sync-target/
[INGEST] 2026-08-26 | file: memory-common-workflow_confirm_before_execute.md | archived: sources/2026-08-26-073-memory-common-workflow-confirm-before-execute/
[INGEST] 2026-08-26 | file: memory-common-workflow_retrospective_review.md | archived: sources/2026-08-26-074-memory-common-workflow-retrospective-review/
[INGEST] 2026-08-26 | file: memory-common-workflow_skill_creation.md | archived: sources/2026-08-26-075-memory-common-workflow-skill-creation/
[INGEST] 2026-08-26 | file: memory-common-workflow_skill_execution_discipline.md | archived: sources/2026-08-26-076-memory-common-workflow-skill-execution-discipline/
[INGEST] 2026-08-26 | file: memory-common-workflow_target_spec_iteration.md | archived: sources/2026-08-26-077-memory-common-workflow-target-spec-iteration/
[INGEST] 2026-08-26 | file: memory-home-commute_weather_route.md | archived: sources/2026-08-26-078-memory-home-commute-weather-route/
[INGEST] 2026-08-26 | file: memory-home-feedback_feedback_game_automation_read_index_first.md | archived: sources/2026-08-26-079-memory-home-feedback-feedback-game-automation-read-index-first/
[INGEST] 2026-08-26 | file: memory-home-feedback_game_automation_todo_tagging.md | archived: sources/2026-08-26-080-memory-home-feedback-game-automation-todo-tagging/
[INGEST] 2026-08-26 | file: memory-home-feedback_game_scheduler_debug_order.md | archived: sources/2026-08-26-081-memory-home-feedback-game-scheduler-debug-order/
[INGEST] 2026-08-26 | file: memory-home-feedback_game_scheduler_deploy_missing.md | archived: sources/2026-08-26-082-memory-home-feedback-game-scheduler-deploy-missing/
[INGEST] 2026-08-26 | file: memory-home-feedback_nas_push_sessionid_required.md | archived: sources/2026-08-26-083-memory-home-feedback-nas-push-sessionid-required/
[INGEST] 2026-08-26 | file: memory-home-feedback_pic_click_random_position.md | archived: sources/2026-08-26-084-memory-home-feedback-pic-click-random-position/
[INGEST] 2026-08-26 | file: memory-home-feedback_sikulix_legacy_flexibility.md | archived: sources/2026-08-26-085-memory-home-feedback-sikulix-legacy-flexibility/
[INGEST] 2026-08-26 | file: memory-home-feedback_tw_stock_data_verification.md | archived: sources/2026-08-26-086-memory-home-feedback-tw-stock-data-verification/
[INGEST] 2026-08-26 | file: memory-home-feedback_work_script_convention.md | archived: sources/2026-08-26-087-memory-home-feedback-work-script-convention/
[INGEST] 2026-08-26 | file: session-20260826-0100-game-scheduler-semaphore-queue.md | archived: sources/2026-08-26-088-session-20260826-0100-game-scheduler-semaphore-queue/
[LINT] 2026-08-27 | orphans: 0 | dead-links: 0 | broken-refs: 0 | unsourced: 0 | contradictions: 0 | stale-stubs: 0
[INGEST] 2026-08-27 | file: skill-fishtank-status.md (+2) | archived: sources/2026-08-27-089-skill-fishtank-status/ | pages: fishtank-system.md (new)
[INGEST] 2026-08-27 | file: skill-fitness-baseline.md (+2) | archived: sources/2026-08-27-090-skill-fitness-baseline/ | pages: fitness-baseline.md (new)
[INGEST] 2026-08-27 | file: skill-home-balcony-succulent-status.md (+1) | archived: sources/2026-08-27-091-skill-home-balcony-succulent-status/ | pages: balcony-succulent-system.md (new)
[INGEST] 2026-08-27 | file: skill-game-sikulix-screen-capture.md (+3) | archived: sources/2026-08-27-092-skill-game-sikulix-screen-capture/ | pages: game-automation-system.md (SikuliX截圖隱性失敗+CRD開關驗證+鎖邊界)
[LINT] 2026-08-27 | orphans: 0 | dead-links: 0 | broken-refs: 0 | unsourced: 0 | contradictions: 0 | stale-stubs: 0
[INGEST] 2026-08-27 | file: permission-lifecycle-PURPOSE.md (already archived 2026-08-20-002) | archived: (existing) | pages: permission-lifecycle.md (立項背景+使用者原文+目標/非目標+設計決策+allow-once計次不可行的誠實修正+v1.3.0~v1.8.0演進史+deny/whitelist log管道)
[LINT] 2026-08-27 | orphans: 0 | dead-links: 0 | broken-refs: 0 | unsourced: 0 | contradictions: 0 | stale-stubs: 0
[INGEST] 2026-09-02 | file: session-20260902-1330-creditcard-accounting-month-recurrence.md | archived: sources/2026-09-02-001-session-20260902-1330-creditcard-accounting-month-recurrence/ | pages: creditcard-statement-sync.md (updated: 會計月份規則補上3個月真實資料交叉驗證與2026-09-02重複踩雷記錄、分頁命名規則西元年vs民國年、固定區塊D欄vs帳戶欄心智模型、3處script bug根因與修法)
[INGEST] 2026-09-08 | file: execute-division-KNOWLEDGE.md, execute-item-KNOWLEDGE.md (already archived 2026-08-20-002, synthesis into wiki was incomplete until now); asset-set-KNOWLEDGE.md (already archived + already partially synthesized, 1 missing entry completed) | archived: (existing) | pages: memory-and-skill-system.md (updated: 補齊 asset-set 遺漏的 verbatim-override-per-user-directive 條目；新增 Execute-Division 設計原則 3 條 KNOWLEDGE 條目、Execute-Item 設計原則 2 條已修復缺陷記錄；為 workflow-backup 這三個 skill 升版到 R:\claude-skills 現行版本做準備，升版後這三個 skill 本體將移除各自的 KNOWLEDGE.md，內容改由此頁承載)
[INGEST] 2026-09-09 | source: project/repeatable/game-automation/sikulix-runcmd-dependency/（非 inbox 檔案，專案骨架因無獨立治理目標由使用者手動拆解刪除，內容直接分散存入 wiki/SKILL/plan，不經 sources/ 封存） | pages: game-automation-system.md (updated: RunCMD 踩雷章節補上 2026-09-04 查證的適用範圍呼叫者表)
[INGEST] 2026-09-09 | source: project/repeatable/game-automation/sikulix-game-automation/（非 inbox 檔案，專案骨架因無獨立治理目標由使用者手動拆解刪除，內容直接分散存入 wiki/command/plan，不經 sources/ 封存） | pages: game-automation-system.md (updated: 2026-09-06 三 session 交叉協作事故段落＋「已修好」驗證判準；協作流程本身固化為 commands/game-shared-change-guard.md)
