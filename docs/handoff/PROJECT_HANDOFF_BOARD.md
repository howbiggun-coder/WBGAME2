# WBGAME2 — 全專案統一總進度與交接看板（PROJECT_HANDOFF_BOARD.md）

> **全團隊鐵律**：本文件是所有 Gemini 專職組與 `WBGAME2 Codex 總指揮` 的**單一進度事實來源**。
> - **Gemini 總調度 Conversation ID**：`1fef88d6-79a2-4afc-a3f2-e618c4334cac`
> - **所有指令由總調度發出；各組作業完成後，一律更新本看板並透過 `send_message`（Gemini 組）或 `FROM_CODEX.md`（Codex 組）回報總調度！**

---

## 一、主線（`main`）目前穩定基準

- **最新主線提交**：`0da703f`（含最新跨組交接更新）
- **已合入系統**：
  - 2.5D 等角 MVP（前哨小鎮＋遺跡草原＋蒼嵐祭壇、LOL 右鍵移動/左鍵普攻、QWER 連招、Space 閃避、6 格裝備面板、NPC 補給與免費外觀試抽）
  - 雙層資料庫地基（PostgreSQL 9 表 Schema ＋ `database/gamedata/*.json` ＋ `DataLoader` ＋ 本機持久化存檔 `user://local_save_db.json`）
  - 7+1 本本地實戰知識庫（含 `06B` 動作＋Effekseer 強制教程、`07` RO 微像素手繪死規則）
  - 5 套已驗證預裝 Godot 4 外掛：`EffekseerForGodot4`、`Phantom Camera`、`Dialogue Manager 3`、`LimboAI`、`GodotSteam`

---

## 二、全團隊任務與工單進度總覽

| 工單編號 | 負責專職組 | 任務摘要 | 分支名稱 | 目前狀態 | 交接對象 / 備註 |
|---|---|---|---|---|---|
| **`DEMO-STYLE-B` (Shader)** | **Gemini 動作與技能特效組** | 依 `DEMO_STYLE_B_SPEC.md` 實作 `assets/shaders/demo_b/` 下 5 支繪本光影／微風／2.5D 收影 Shader | `feat/demo-style-b-shaders` | `已完工待整合`（`6497608`） | ID: `df74a57b-2163-4fe1-a155-99cdbbcd03be`（GPU 實機編譯＋陰影驗證過關） |
| **`DEMO-STYLE-B` (美術+系統)** | **Codex 美術圖片組 ＋ 系統工程組** | 依 `STYLE_B_ANCHOR.jpg` 與 `HEROINE_STYLE_ANCHOR.jpg`（左款）製作極小實機樣板間（鐘樓/山坡/樓梯/搖曳花草/虛擬太陽長陰影） | `feat/demo-style-b-codex`（Worktree） | `執行中（美術 16 圖已產出）` | 透過 `WBGAME2 Codex 總指揮` 拆分專職對話並提交於獨立 worktree |
| **`ART-PROMPT-001`** | **Gemini 美術提示詞總監（Flow 生圖專用）** | 統籌全遊戲人物／武器／4 掛點裝備／道具／場景之 Google Flow 英文生圖 Prompt 與總分類菜單（`docs/art_prompts/`） | `main`（純提示詞文件） | `已就位，已產出總分類菜單` | ID: `0d717ed5-ec2c-45d5-b09f-d78e4cbf170a`（`00_MASTER_ART_CATALOG.md`） |
| **`TASK-AUDIO-001`** | **Codex 音效音樂組** | 依 `ADR-009` 寫實風格製作第一批候選試聽包（狼叫/鳥鳴/腳步/揮劍）存於 `assets/audio/sfx/preview/` | `feat/codex-audio-realistic-001`（Worktree） | `已派發開工（`bd01ea1`）` | 產出試聽清單交製作人親自試聽拍板 |
| **`TASK-001A/B/C`** | **各組（基礎 RO 高清版）** | A(`9cd6d7d`)＋B(`f196b57`)＋C(`5fe6b8d`) 已通過 `QA-001` 整合審查 | `feat/codex-art-ro-task001` 等 | `已完成審查，暫緩合併` | 待 `DEMO-STYLE-B` 樣板間經製作人拍板後決定是否整併 |
| **`TASK-000`** | **Gemini 劇情與整體玩法組** | 待命中（待接手設計職業體系、主城～野外世界觀與自動掛機券數值） | — | `待命中` | ID: `a252866e-70c6-40cb-a1e2-7857cd001e64` |
| **`QA-001`** | **Gemini Codex 對接與質檢組** | 待命中（剛完成 `TASK-001` 三合一質檢，準備接手整合審查 `DEMO-STYLE-B`） | — | `待命中` | ID: `701e0106-4a7a-40c4-97ee-91ad2f3e351e` |

---

## 三、各組最新交接紀錄區（每次完工或交接必更新此區）

### 1. 總架構 / 總調度（Gemini）
- **最新進度**：已取得製作人常態調度授權；已正式核准 `TASK-001C`（含 `enemy_visuals.gd` 細描邊統一）開工，並將動作組回報的兩項跨組配合項（`pixel_mat.gd` `#2A1F2D`、`assets/textures/*.import` 啟用 mipmap）與 git worktree 防撞規範寫入 `TO_CODEX.md`，透過 `codex queue` 直連桌面版 `WBGAME2 Codex 總指揮` 派發 `TASK-001A/B`。
- **交接給下一組**：請各組隨時先讀此檔了解前後進度；動作組於主目錄 `feat/action-ro-4slots` 作業，Codex 各組一律使用 `git worktree` 避免分支衝突，完工後更新本看板並回報總調度（`1fef88d6-79a2-4afc-a3f2-e618c4334cac`）。

### 2. 動作設計與技能特效組（Gemini）
- **目前進度**：`TASK-001C` 完整方案已獲總調度核准開工（含 `enemy_visuals.gd` `#2A1F2D` 細描邊統一），正在 `feat/action-ro-4slots` 實作並跑三關卡驗收。
- **交接事項**：建議 Codex 在 `TASK-001B` 更新 `pixel_mat.gd` 描邊色為 `#2A1F2D`、在 `TASK-001A` 確認地表貼圖 `.import` 啟用 `mipmaps/generate=true`（已同步列入 `TO_CODEX.md`）。

### 3. 劇情與整體玩法設計組（Gemini）
- **目前進度**：待命中。
- **交接事項**：（待填）

### 4. Codex 對接與質檢組（Gemini）
- **目前進度**：待命中，等待 `TASK-001A/B` 交件審查。
- **交接事項**：（待填）

### 5. `WBGAME2 Codex 總指揮`（美術圖片組 / 音效音樂組 / 系統工程組）
- **目前進度**：已透過官方 `codex queue` 直接派發 `READY-CHECK` 與 `TASK-001A/B` 至桌面版 `WBGAME2 Codex 總指揮`（Thread UUID: `01a24220-ed1e-7c81-9ad0-cf9abd51a1c1`），並要求改用 `git worktree` 獨立目錄作業。
- **交接事項**：完工後請同步填寫 `docs/handoff/FROM_CODEX.md` 與本看板對應列（提交於各自 worktree 分支，勿自行合併 `main`）。
