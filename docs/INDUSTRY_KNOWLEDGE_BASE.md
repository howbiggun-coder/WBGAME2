# WBGAME2 — 產業知識庫與團隊規範總索引

為了避免每次開發憑感覺猜測、畫風走樣或重工，本專案所有實戰案例、可量化參數、圖像死規則與多 Agent 分工皆已收錄於本地知識庫，並由根目錄 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md) 強制規定 **動手前必須優先讀取**。

---

## 官方視覺基準圖（全團隊唯一畫風錨點）
- **RO 式高精細微像素手繪 2.5D**：[RO_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_STYLE_ANCHOR.jpg)

---

## 本地知識庫手冊目錄（01～07）

| 編號 | 手冊名稱 | 核心內容摘要 | 檔案連結 |
|---|---|---|---|
| **01** | **多人即時連線、同步與千人承載** | Valve Source / Overwatch / PoE / Lost Ark 案例剖析、Go 分圖權威伺服器、AOI 視野、平滑校正與前搖掩蓋延遲 | [01_NETCODE_AND_MMO_SYNC.md](file:///f:/WBGAME2/docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md) |
| **02** | **MMORPG 資料庫與防刷裝鐵律** | rAthena 雙層分表、PostgreSQL (`JSONB`) + Redis 選型、唯一 `instance_uid`、悲觀鎖與經濟稽核帳本 5 大鐵律 | [02_DATABASE_AND_ANTI_CHEAT.md](file:///f:/WBGAME2/docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md) |
| **03** | **2.5D 動作手感與美術演出規範** | Hades / Lost Ark 打擊感參數（頓幀分級、輸入緩衝、2.5D 判定補償、紅圈預警）與「先純動作、後特效」紀律 | [03_COMBAT_FEEL_AND_25D_DESIGN.md](file:///f:/WBGAME2/docs/knowledge_base/03_COMBAT_FEEL_AND_25D_DESIGN.md) |
| **04** | **Steam F2P 營運與防通膨法則** | GodotSteam 避坑、Steam Auth Ticket 防免洗掛機、水龍頭/排水口防通膨、自動掛機券取捨平衡與發行時間軸 | [04_STEAM_F2P_ECONOMY_AND_LAUNCH.md](file:///f:/WBGAME2/docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md) |
| **05** | **Godot 4 外掛與開源專案參考** | Dialogue Manager 3 / LimboAI / GodotSteam 分階段引入時機、rAthena / Nakama / SpacetimeDB 借鏡與測試指令 | [05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md](file:///f:/WBGAME2/docs/knowledge_base/05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md) |
| **06** | **Godot 4 技能特效與華麗演出** | **勘誤 Niagara（UE 專屬）**，詳解 Godot 4 弧面刀光、3 階色帶＋UV 侵蝕、GPUParticles3D、Bloom 與 `EffekseerForGodot4` | [06_VFX_AND_STYLIZED_SKILLS.md](file:///f:/WBGAME2/docs/knowledge_base/06_VFX_AND_STYLIZED_SKILLS.md) |
| **06B** | **動作設計與技能特效強制實戰教程** | **動作組構思前必讀**：Effekseer API、Phantom Camera、四階段施工技藝與 5 項檢查清單 | [06B_EFFEKSEER_AND_VFX_TUTORIAL.md](file:///f:/WBGAME2/docs/knowledge_base/06B_EFFEKSEER_AND_VFX_TUTORIAL.md) |
| **07** | **圖像生成與 RO 質感美術死規則** | **Codex 美術組必守憲法**：場景/角色/怪物/4掛點外觀/圖示規格、固定 Prompt 模板與 5 項打回標準 | [07_ART_AND_IMAGE_GEN_SPEC.md](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) |

---

## 團隊分工、工單與開發藍圖
- **多 Agent 嚴格分工憲法與 Codex 死規則**：[TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md)
- **Codex 派工單／回報單**：[TO_CODEX.md](file:///f:/WBGAME2/docs/handoff/TO_CODEX.md) ｜ [FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md)
- **6 階段獨立開發藍圖**：[DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md)
- **PostgreSQL 商業級 9 表 Schema**：[001_init_mmo_schema.sql](file:///f:/WBGAME2/database/schema/001_init_mmo_schema.sql)
