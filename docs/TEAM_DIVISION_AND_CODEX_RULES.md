# WBGAME2 — 多 Agent 嚴格分工憲法與 Codex 總指揮作業死規則

為了避免不同 AI 互相覆蓋程式碼、美術畫風走樣或擅自修改其他模組，本專案實施 **「雙總指揮單一窗口 ＋ 目錄寫入白名單 ＋ 檔案工單交接」** 制度。

---

## 一、指揮鏈與協調架構（推薦最高效模式）

```text
                [ 製作人（使用者）：拍板方向與驗收 ]
                         │                 │
         ┌───────────────┘                 └───────────────┐
         ▼                                                 ▼
[Gemini 總監 / 對接專員] ◄── docs/handoff/ ──► [WBGAME2 Codex 總指揮]
  ├── 總架構師 (本對話)                              ├── Codex 美術圖片組 (只能產圖)
  ├── 劇情與整體玩法組 (Gemini 新對話 1)             ├── Codex 音效音樂組 (只能做音訊)
  └── 動作與技能特效組 (Gemini 新對話 2)             └── Codex 系統工程組 (程式/DB/Go/Steam)
```

- **單一協調窗口（全面走 Windows App 可視化路線）**：
  - Codex 端一律透過 **Windows App 內的 `WBGAME2 Codex 總指揮` 對話**進行調度與回報，**嚴禁在背景靜默呼叫 `codex.exe` CLI**，確保製作人能在 Windows App 裡全程看見每一步討論與派工進度。
  - 由 **Gemini 本對話（總指揮）** 與 **Codex 對接對話（`[WBGAME2] Codex 總指揮對接與質檢`）** 透過 [TO_CODEX.md](file:///f:/WBGAME2/docs/handoff/TO_CODEX.md) 與 [FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md) 對接 **`WBGAME2 Codex 總指揮`**。
- **Codex 內部隔離調度**：`WBGAME2 Codex 總指揮` 收到工單後，拆成子任務分派給底下三個 **絕對不越界** 的專職人員（美術、音訊、工程），各子任務只向 `WBGAME2 Codex 總指揮` 匯報，統一收斂後由總指揮寫入 `FROM_CODEX.md` 回報 Gemini。

---

## 二、7 大專職角色「目錄寫入權限紅線表」

**任何人（包含 Codex 各組與 Gemini 各對話）只准寫入自己白名單內的目錄；嚴禁越權修改紅線外的檔案！**

| 角色名稱 | 所屬體系 | 唯一允許寫入之目錄／檔案（白名單） | 絕對禁止觸碰（紅線禁區） |
|---|---|---|---|
| **總架構／規範官**（本對話） | Gemini | `AGENTS.md`、`docs/`、`README.md`、跨組審查與合併 `main` | 不代替各專職組擅自跨寫美術/劇情/音訊 |
| **劇情與整體玩法設計** | Gemini 新對話 1 | `docs/design/`、`database/gamedata/*.json`（純數值／劇情／文案） | 嚴禁修改 `.gd` 腳本、Shader、圖片、音訊、`001_init_mmo_schema.sql` |
| **動作設計與技能特效** | Gemini 新對話 2 | `scripts/entities/player_visual.gd`、`enemy_visuals.gd`、`vfx_manager.gd`、`assets/shaders/` | 嚴禁修改劇情、系統邏輯、資料庫、圖片與音訊 |
| **Codex 總指揮對接與質檢** | Gemini 新對話 3 | `docs/handoff/TO_CODEX.md`、`docs/handoff/FROM_CODEX.md`（審查意見） | 嚴禁直接修改遊戲業務程式碼或圖像 |
| **Codex 美術圖片組** | Codex | `assets/textures/`、`assets/ui/`、`assets/icons/`、`assets/sprites/`、`assets/models/`（含場景地圖／角色／怪物／頭飾／UI 圖） | **只能處理圖像！** 嚴禁觸碰任何 `.gd` / `.go` / `.sql` / `.json` / 音訊 / Shader |
| **Codex 音效音樂組** | Codex | `assets/audio/bgm/`、`assets/audio/sfx/`、`scripts/autoload/sfx_manager.gd` | **只能處理音訊！** 嚴禁觸碰圖片、角色動作、戰鬥邏輯、UI 或資料庫 |
| **Codex 系統工程組** | Codex | `scripts/autoload/game_state.gd`、`data_loader.gd`、`scripts/ui/`、`scripts/world/`、`scripts/entities/player.gd`、`enemy_base.gd`、`database/schema/`、`server/`、`scenes/` | **嚴禁觸碰** `docs/design/`（玩法劇情）、`player_visual.gd`/`enemy_visuals.gd`/`vfx_manager.gd`/`assets/shaders/`（動作特效）、`assets/textures|ui|icons|audio/`（美術音效） |

---

## 三、`WBGAME2 Codex 總指揮` 與 Codex 子 Agent 必守 10 條死規則

1. **開工必先讀規定**：動任何檔案前，必須先讀 `AGENTS.md` 與該任務對應的 `docs/knowledge_base/01~07` 手冊；美術任務必讀 `07_ART_AND_IMAGE_GEN_SPEC.md` 並檢視 `docs/references/RO_STYLE_ANCHOR.jpg`。
2. **嚴守單一職責，絕不跨組順手改**：美術人員只產圖、音訊人員只做音訊、工程人員不改動作特效與美術。
3. **獨立分支開發**：每次派工一律開獨立分支（如 `feat/codex-art-<任務>`、`feat/codex-sfx-<任務>`、`feat/codex-sys-<任務>`），**嚴禁直接 commit 或 merge 到 `main`**。
4. **美術不走樣鐵律**：所有場景地圖、角色、怪物與 UI 圖片必須嚴格符合 **RO 高精細微像素手繪 2.5D**（禁止粗大馬賽克、禁止圖內文字、必須去背或四方無縫轉成規範尺寸 `.png`），產出後逐張執行 5 項自我目檢打回。
5. **音訊集中管理**：所有 BGM 與音效檔案統一存放於 `assets/audio/bgm/` 與 `assets/audio/sfx/`（`.ogg` / `.wav`），並僅透過 `SfxManager` 註冊名稱對外提供呼叫。
6. **數值全歸主表**：系統工程組禁止在腳本裡寫死數值，一律讀取 `DataLoader` 與 `database/gamedata/*.json`。
7. **交件必過三關卡驗證**：凡涉及程式、場景或資源改動，交件前必須實跑 `--import --quit`、`--verify-input`、`--verify-shots` 並將真實輸出貼進 `docs/handoff/FROM_CODEX.md`。
8. **缺跨組介面寫工單，不准自己硬改**：例如工程組發現缺某張技能圖或需要新特效觸發點，只在 `FROM_CODEX.md` 列出需求請對應 Gemini/美術組補上，不可越權修改他人檔案。
9. **不憑感覺加需求**：只實作工單與知識庫明確定義的規格，有疑問先回報確認。
10. **安全紅線**：絕不將任何 API Key、Token、密碼、`.env` 寫入程式碼或提交至 Git。
