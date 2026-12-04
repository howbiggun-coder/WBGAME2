# WBGAME2 專案強制開發憲法（AGENTS.md）

本專案為 **Godot 4.7.2 + Go（規劃中）** 的 **RO 式高精細微像素手繪 2.5D 等角 MMOARPG**（目標上架 Steam，F2P＋原神式限定角色外觀＋有捨有得自動掛機券＋打怪刷 6 格裝備）。

---

## 一、核心紀律與畫風錨點（所有人與 AI 必守）
1. **語言與節奏**：所有回覆、文件與註解一律使用 **繁體中文**；每次只推一個步驟、講重點。
2. **唯一視覺標準（RO 式微像素手繪 2.5D）**：
   - 官方基準圖：[RO_STYLE_ANCHOR.jpg](docs/references/RO_STYLE_ANCHOR.jpg)。
   - 嚴禁粗大積木/8-bit 馬賽克像素風！標準為「**正常視距柔和順眼無鋸齒，放大近看仍保有一點細微手工像素筆觸**」。
3. **分支保護**：所有新功能一律開獨立分支（`feat/<name>` 或 `feat/codex-<組>-<任務>`），**未經製作人明確說「OK／加入遊戲」前，嚴禁合併進 `main`**。
4. **內容與動作準則**：二次元女性角色為主、18+ 成年客群審美，保留成熟劇情張力但**不做斷肢濺血畫面**；動作採「先純動作剪影、後判定與特效」，普攻不放大武器、不加軟鞭延遲。

---

## 二、嚴格多 Agent 分工紅線（禁止越權！）

本專案由 **Gemini 總指揮** 與 **`WBGAME2 Codex 總指揮`** 透過 `docs/handoff/TO_CODEX.md` / `FROM_CODEX.md` 雙向協調。**每個角色只准寫入自己的目錄白名單**（詳見 `docs/TEAM_DIVISION_AND_CODEX_RULES.md`）：

- **Gemini 劇情與玩法組**：`docs/design/`、`database/gamedata/*.json`（純數值與文案）。
- **Gemini 動作與技能特效組**：`scripts/entities/player_visual.gd`、`enemy_visuals.gd`、`vfx_manager.gd`、`assets/shaders/`。
- **Codex 美術圖片組（只能處理圖片：場景地圖/角色/怪物/頭飾/UI）**：`assets/textures/`、`assets/ui/`、`assets/icons/`、`assets/sprites/`、`assets/models/`（嚴禁寫任何程式碼或音訊）。
- **Codex 音效音樂組（只能處理音訊）**：`assets/audio/bgm/`、`assets/audio/sfx/`、`scripts/autoload/sfx_manager.gd`。
- **Codex 系統工程組（除上列外之程式、UI、DB、Go、Steam）**：`scripts/autoload/game_state.gd`、`data_loader.gd`、`scripts/ui/`、`scripts/world/`、`scripts/entities/player.gd`、`enemy_base.gd`、`database/schema/`、`server/`、`scenes/`（嚴禁碰動作特效、劇情設定與圖像/音訊檔）。

- **總進度與統一交接看板**：`docs/handoff/PROJECT_HANDOFF_BOARD.md`（所有 Gemini 專職組與 `WBGAME2 Codex 總指揮` 動工前必先讀此檔掌握全盤進度；完工後必更新此看板並回報總調度 Conversation ID：`1fef88d6-79a2-4afc-a3f2-e618c4334cac`）。
- **單一可視化協作路線**：所有 Codex 派工一律透過 **Codex Windows App（`WBGAME2 Codex 總指揮`）** 進行，讓製作人全程看得見進度；**嚴禁使用背景 CLI 偷跑**。
- **RO 4 掛點外觀規則（死規則）**：一般身體防具（衣服／褲子／鞋子）只加數值、**不改變職業固定服裝外觀**；只有 **①武器、②頭上、③臉上、④背上（披肩/翅膀）** 四部位即時變外觀。且裝備與場景必須帶精緻手繪線條修飾，**嚴禁做成麥塊純色方塊**。

---

## 三、禁止憑感覺開發：任務對應必讀知識庫

動手寫任何程式碼、生圖或調參數前，**必須先讀取對應手冊**：

| 任務類型 | 必讀本地知識庫 |
|---|---|
| **查詢已拍板決議、關鍵字喚醒、暫存需求（三端同服/位面/換裝等）** | `docs/PROJECT_MASTER_INDEX.md` |
| **地圖規劃、分區進度、場景施工與傳送門動線** | `docs/WORLD_MAP_CONSTRUCTION_PLAN.md` |
| 多人連線、同步、延遲補償、Go 伺服器、壓測 | `docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md` |
| 資料庫、裝備實例、防複製、抽卡保底、掛機券 | `docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md` |
| 戰鬥手感、連招、頓幀、判定盒、Boss AI、2.5D 渲染 | `docs/knowledge_base/03_COMBAT_FEEL_AND_25D_DESIGN.md` |
| Steamworks、F2P 商城、防通膨經濟、商店頁與發售 | `docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md` |
| Godot 4 已安裝外掛清單與開源專案參考 | `docs/knowledge_base/05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md` |
| **Godot 4 技能特效管線（無 Niagara，用原生 Shader / Effekseer）** | `docs/knowledge_base/06_VFX_AND_STYLIZED_SKILLS.md` |
| **【動作特效組構思前必讀】動作＋Effekseer 強制實戰教程** | `docs/knowledge_base/06B_EFFEKSEER_AND_VFX_TUTORIAL.md` |
| **圖像生成不走樣死規則（場景/角色/怪物/4掛點/圖示）** | `docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md` |

---

## 四、資料安全與「三關卡驗收」鐵律
1. 數值全進 `database/gamedata/*.json`（由 `DataLoader` 載入）；不可堆疊裝備必帶唯一 `instance_uid`；嚴禁將 Token、密碼或 `.env` 提交至 Git。
2. 凡改動專案程式碼或資源，交件前必跑：
   - `Godot_v4.7.2-stable_win64_console.exe --headless --path "f:\WBGAME2" --import --quit`（0 錯誤）
   - `-- --verify-input`（輸出 `VERIFY_INPUT_OK`，退出碼 0）
   - `-- --verify-shots`（截圖目檢 4 張圖合格）
3. **文件防失憶與定期盤點紀律**：凡跨階段決策或暫存需求必記入 `docs/PROJECT_MASTER_INDEX.md` 關鍵字喚醒表；每完成一個大型工單或里程碑後，必對齊檢視總索引、總藍圖與 `docs/WORLD_MAP_CONSTRUCTION_PLAN.md`，避免文件過時或前後打架。
