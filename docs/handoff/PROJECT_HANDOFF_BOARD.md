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
| **`SHOWDOWN-AB` (Shader)** | **Gemini 動作與技能特效組** | 依 `CHAR_AB_SHOWDOWN_SPEC.md` 實作 `assets/shaders/showdown/` 3 支核心 Shader（`anime_3d_char`、`outline_ro_fine`、`building_25d_lit`） | `feat/showdown-ab-shaders` | `已派發開工` | ID: `df74a57b-2163-4fe1-a155-99cdbbcd03be`（勿合併 `main`） |
| **`SHOWDOWN-AB` (美術2D)** | **Codex 美術圖片組** | 轉製 Banana 7 圖＋產出 2D 空手 5 方向走路/攻擊精靈與雙武器（`char_2d/`）＋3D 臉部與服裝手繪 UV 貼圖 | `feat/showdown-ab-art`（Worktree） | `已派發開工` | Thread `01a242c9-46f3-7000-986f-bdfb15a9e273` |
| **`SHOWDOWN-AB` (Blender 3D+舞台)** | **Codex 系統工程組** | Blender 4.5 建模蒙皮 `heroine_3d.glb`＋3D 雙武器＋「選 1」公會屋隱形長陰影＋3D 樹幹葉叢舞台＋6 張實機對比圖 | `feat/showdown-ab-sys`（Worktree） | `已派發開工` | Thread `01a242c9-6719-7660-b719-e4048a127aeb` |
| **`DEMO-STYLE-B` ＋ `AUDIO-001`** | **Codex 三專職組 ＋ 動作組** | 版本 B 鐘樓樣板間（`1cbe919`）與 11 段寫實音效試聽包（`2c003f1`）均已交付驗收，音效待製作人挑選編號 | `feat/demo-style-b-codex` 等 | `已完成待選音，暫緩合併` | — |
| **`ART-PROMPT-001`** | **Gemini 美術提示詞總監（Flow 生圖專用）** | 吸收 `RO_BANANA_SPRITE_ANCHOR.jpg` 並統籌 Flow 一鍵複製方框（`docs/art_prompts/`） | `main` | `待命中（第 1 批已完成）` | ID: `0d717ed5-ec2c-45d5-b09f-d78e4cbf170a` |
| **`TASK-000`** | **Gemini 劇情與整體玩法組** | 待命中（待接手設計職業體系、主城～野外世界觀與自動掛機券數值） | — | `待命中` | ID: `a252866e-70c6-40cb-a1e2-7857cd001e64` |
| **`QA-001`** | **Gemini Codex 對接與質檢組** | 待命中（待接手審查 `SHOWDOWN-AB` A vs B 三合一整合成果） | — | `待命中` | ID: `701e0106-4a7a-40c4-97ee-91ad2f3e351e` |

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
