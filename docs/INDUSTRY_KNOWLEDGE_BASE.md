# WBGAME2 — 產業知識庫總索引

為了避免每次開發憑感覺猜測或重工，本專案所有核心決策、行業實戰案例、可量化參數與避坑守則皆已收錄於本地知識庫，並由根目錄 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md) 設定為 **每次執行對應任務前強制優先讀取**。

---

## 本地知識庫手冊目錄

| 編號 | 手冊名稱 | 核心內容摘要 | 檔案連結 |
|---|---|---|---|
| **01** | **多人即時連線、同步與千人承載** | Valve Source / Overwatch / PoE / Lost Ark 案例剖析、Go 分圖權威伺服器、AOI 視野、平滑校正與前搖掩蓋延遲 | [01_NETCODE_AND_MMO_SYNC.md](file:///f:/WBGAME2/docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md) |
| **02** | **MMORPG 資料庫與防刷裝鐵律** | rAthena 雙層分表、PostgreSQL (`JSONB`) + Redis 選型、唯一 `instance_uid`、悲觀鎖與經濟稽核帳本 5 大鐵律 | [02_DATABASE_AND_ANTI_CHEAT.md](file:///f:/WBGAME2/docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md) |
| **03** | **2.5D 動作手感與美術演出規範** | Hades / Lost Ark 打擊感參數（頓幀分級、輸入緩衝、2.5D 判定補償、紅圈預警）與「先純動作、後特效」紀律 | [03_COMBAT_FEEL_AND_25D_DESIGN.md](file:///f:/WBGAME2/docs/knowledge_base/03_COMBAT_FEEL_AND_25D_DESIGN.md) |
| **04** | **Steam F2P 營運與防通膨法則** | GodotSteam 避坑、Steam Auth Ticket 防免洗掛機、水龍頭/排水口防通膨、自動掛機券取捨平衡與發行時間軸 | [04_STEAM_F2P_ECONOMY_AND_LAUNCH.md](file:///f:/WBGAME2/docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md) |
| **05** | **Godot 4 外掛與開源專案參考** | Dialogue Manager 3 / LimboAI / GodotSteam 分階段引入時機、rAthena / Nakama / SpacetimeDB 借鏡與測試指令 | [05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md](file:///f:/WBGAME2/docs/knowledge_base/05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md) |

---

## 相關藍圖與資料庫檔案
- 6 階段開發藍圖與日常工作流：[DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md)
- PostgreSQL 商業級 9 表 Schema：[001_init_mmo_schema.sql](file:///f:/WBGAME2/database/schema/001_init_mmo_schema.sql)
- 靜態遊戲主表說明：[database/README.md](file:///f:/WBGAME2/database/README.md)
