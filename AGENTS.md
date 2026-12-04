# WBGAME2 專案開發強制規範（AGENTS.md）

本專案為 **Godot 4.7.2 + Go（規劃中）** 的 **2.5D 等角像素 MMOARPG**（目標上架 Steam，F2P＋外觀抽卡＋自動掛機券＋打怪刷 6 格裝備）。

---

## 一、核心合作紀律（每次對話必守）
1. **語言**：所有回覆、文件與程式碼註解一律使用 **繁體中文**。
2. **節奏**：一次只推 **一個明確步驟**，講重點、不長篇大論。
3. **分支保護**：所有新功能一律開獨立分支 `feat/<name>` 開發，**未經使用者明確說「OK／加入遊戲」前，嚴禁合併進 `main`**。
4. **內容與美術準則**：
   - 偏向二次元女性角色與 18+ 成年客群，保留成熟劇情與生死張力，**不做斷肢濺血等血腥暴力畫面**。
   - 動作與美術調校前，先對齊明確可驗證標準；採「**先純動作剪影、後判定與特效**」；普攻專注俐落三拍物理剪影（不放大武器、不加軟鞭延遲），大招可自由縮放變形。

---

## 二、禁止憑感覺開發：任務對應必讀知識庫

動手寫任何實質程式碼或調整系統前，**必須先使用 `read_file` 讀取對應手冊**：

| 任務類型 | 必讀本地知識庫 |
|---|---|
| **多人連線、同步、延遲補償、Go 伺服器、壓測** | `docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md` |
| **資料庫、裝備/背包、交易防複製、抽卡保底、掛機券** | `docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md` |
| **戰鬥手感、連招、頓幀、判定盒、Boss AI、2.5D 畫面** | `docs/knowledge_base/03_COMBAT_FEEL_AND_25D_DESIGN.md` |
| **Steamworks、F2P 商城、防通膨經濟、商店頁與發售** | `docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md` |
| **Godot 4 外掛選型與開源專案參考（rAthena/Nakama）** | `docs/knowledge_base/05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md` |

> 若專案總覽或階段順序有疑問，另讀 `docs/DEVELOPMENT_BLUEPRINT.md`。

---

## 三、資料與安全鐵律
1. 裝備、怪物、技能、抽卡池、任務數值一律放 `database/gamedata/*.json`（由 `DataLoader` 載入），**禁止寫死在腳本**。
2. 不可堆疊裝備每件必須有唯一 `instance_uid`；凡涉及金幣、裝備、抽卡、掛機券，必須以伺服器權威＋稽核日誌設計（本機階段由 `GameState` 對齊 SQL Schema 維護）。
3. 嚴禁將任何 Token、密碼、`.env` 寫入程式碼或提交至 Git。

---

## 四、每次修改必過「三關卡驗收」
1. **匯入與語法**：`Godot_v4.7.2-stable_win64_console.exe --headless --path "f:\WBGAME2" --import --quit`（0 錯誤）
2. **自動化輸入測試**：`-- --verify-input`（輸出 `VERIFY_INPUT_OK`，退出碼 0）
3. **視覺截圖目檢（改動畫面/UI/動作時必跑）**：`-- --verify-shots` 並使用 `read_file` 逐張檢視 4 張截圖合格後方可回報完成。
