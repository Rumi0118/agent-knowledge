# USER-PROMPT — todo-management

(append-only 使用者原話日誌)

隞乩???靽? 2026-07-24 撠店銝剛孛?潭甈⊥???店嚗?
> @"\\snoopy.synology.com\homes\<NAS-GIT-USER>\Media\ScreenShot\work skill\TODO\SKILL.md"
> 撟急?摰???隞?TODO SKILL
> ????敺?閮湔?雿??唬??臬?鋆⊿瘝???镼?> 閬底蝝啣 Sonnet ????
隞亙??蝯銵?蝷?

> 靘 asset-governance ??蝭銵?> ?嗅? TODO 撠曹誑??隞賜銝?> 銝血鼠??隞賭? synology git ?嗅????祆???? TODO ?賣??> synology git 銝?賊????賢?摮?
隞乩???v2.2.0 ?湔??閰梧?2026-08-02嚗?

> ????????撟急???PLAN MODE??>
> PLANS ?脣???敺??喲?蝡?git嚗??芸??祆? MEMORY嚗 TODO ?批捆?脣???????祈澈??PLANS嚗?閬???MEMORY嚗???航?臬隞?佗??批捆閬??港??喋?>
> todo-management SKILL嚗憓?蝔??亦?????單炎?伐???嚗??2026-08-01 撌脤?銴?3 甈﹦laude ??todo-management ?啣? TODO 璇嚗????其? plan 瑼vidence?raft folder 蝑璈楝敺?雿鈭?獢頨急?鋡思??喳?梁 git repo?蝙?刻甇支?甈⊿?憭???鼠??韏瑚??喋?>
> todo-management 摰?瘚??皜?撠? PLAN 瑼郊撽?TODO 摰???皜? PLANS 鋆⊿?詨????批捆

隞乩???v2.6.1 ?湔??閰梧?2026-08-07嚗?

> synology git 銝 <NAS-HOME>/claude-skills/03-skills/todo-management ???暸雿蔭鈭???銝??銝?頝臬?嚗??臭???嚗??Ⅱ隤?銝敺??牧?獐靽桀儔
>
> 銝??芰???撠望捱摰?蝣箄?銝銝?CHANGELOG ???瘝?鈭支?隞暻潭镼踵?????>
> 蝬香 asset.ps1 頝?甇?asset-todo.ps1 ?賭?撠?隞??Ｘ?閰脣? memory ??撘嚗?閰脰??臭????瘜?

隞乩???v2.7.0 ?湔??閰梧?2026-08-10嚗?

> 幫我用 /asset-set 重構 todo-management
>
> asset-set CHECKLIST 修正項：
> - 補建 KNOWLEDGE.md（5 個條目）
> - 補建 CHECKLIST.md（屬性句型驗收）
> - SKILL.md 改寫為英文並補 ## Loading / ## KNOWLEDGE INDEX / ## Completion
> - 移除 CHANGELOG.md / README.md（asset-set 不需要）
> - SKILL.md 升版 v2.6.1 → v2.7.0

v2.8.0（2026-08-10）：

> asset-set 逐條驗收（完整版）：
> - 修正本機 v2.6.1 drift，同步至遠端 v2.7.0（SKILL.md 英文化、KNOWLEDGE.md、CHECKLIST.md 補建）
> - 修正 asset-script MEMORY 缺少 ## Domain Defaults（todo: todo-management-remote）
> - 新增 reference_asset_storage_path_todo-management-remote.md MEMORY 檔
> - todo-manager.ps1 CJK 字串修正（原文:→Notes:、共 N 筆未完成→Total N items pending）
> - 移除本機多餘 CHANGELOG.md、README.md
> - PURPOSE.md 重構為三段格式
> - KNOWLEDGE.md 新增 todo-domain-default-unregistered 條目
> - SKILL.md 升版 v2.7.0 → v2.8.0

---

2026-08-13

> 幫我用 asset-set 重構 TODO managent
> 並把 google task 的部分刪除
> 利用 /execute-item

---

2026-08-15

> 幫我用 asset-set 重構 TODO managent
> 重點是 PURPOSE 要改成新架構的 README
> /execute-division

> 處理 script/ 那份
> script 作用是不是有蠻多部份和現有其他 script 重疊
> 是的話幫我評估併入的難度

退役決定：`script/todo-manager.ps1` 與 `script/PURPOSE.md` 移除。功能已被 script-steward.ps1 的 `todo-add / todo-complete / todo-list-open / todo-list-categories / todo-append-body / todo-move-category` 六個 verb 完全覆蓋，且是嚴格超集；本 skill SKILL.md v2.9.0 已改走 `[[reference-asset-storage-path-script-steward-script]]`，permission-lifecycle hook 自 v1.3.0 起改寫旗標檔、不再呼叫 todo-manager.ps1，全機無活的 caller。todo-manager.ps1 v4.0 的 backend-agnostic pass-through（`-BackendScript` + `-BackendArgs`）設計目前未在 script-steward 消化，若未來要接第二個 backend 需在 script-steward 補回，KNOWLEDGE.md 已記載。
