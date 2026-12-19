## 2026-12-19

幫我建立一個 slash command 放在 agent-knowledge
目標是從 <NAS-SMB>\download\claude-skills 找新的 agent-framework 和 agent-space-rumi 新版本壓縮檔，然後 /framework-install 和 /space-install 安裝到本地端
叫做  framework-install-v4

再幫我建立一個 slash command 用來回饋  agent-framework 和 agent-space-rumi 的各種問題，包括安裝跟使用，會在 <NAS-SMB>\download\claude-skills\feedback 建立單檔 MD，並且給予足夠資訊讓遠端可以辨認是哪個 asset 需要修正方便分配專案，並且讓遠端知道前因後果能夠解決
叫做  framework-feedback-v4

兩個都要用 /asset-set 來建立

## 2026-12-19

"/space-install" 要併到 "/framework-install-v4 " 裡面
git 相關的問題用 /git-fix 解決
