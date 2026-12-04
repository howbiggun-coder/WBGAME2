# 05｜Godot 4 推薦外掛選型、開源專案參考與開發指令速查

本手冊記錄經實證可靠的 Godot 4 擴充外掛與可借鏡的開源 MMO 架構，嚴格遵守「**依階段按需引入，不提前裝肥專案**」原則。

---

## 一、本專案已安裝之 Godot 4 核心外掛（`res://addons/`）

本專案已預先將以下開發與發行所需外掛安裝至 `addons/` 並驗證與 Godot 4.7.2 相容性，各專職組可依職責直接使用：

| 外掛名稱 | 版本 | 安裝路徑 | 用途與負責組別 |
|---|---|---|---|
| **EffekseerForGodot4** | `v1.80.5.1` | `addons/effekseer` | 動作特效組：華麗大招、魔法陣、刀光 Ribbon 與 3D 模型粒子（必先讀 `06B` 教程） |
| **Phantom Camera** | `v0.12.1.1` | `addons/phantom_camera` | 動作特效組 / 系統工程組：平滑跟隨鏡頭、大招特寫微拉近與方向性震屏 |
| **Dialogue Manager 3** | `v4.2.0` | `addons/dialogue_manager` | 劇情玩法組 / 系統工程組：純文字腳本式 NPC 分支對話與任務條件觸發 |
| **LimboAI** | `v1.8.1` | `addons/limboai` | 動作與 Boss AI 工程：C++ 高效能行為樹（Behavior Tree）與狀態機 |
| **GodotSteam** | `v4.24` | `addons/godotsteam` | 系統工程組（階段 4）：Steam Auth 登入驗票、Steam 內購、成就與好友 |

> *(若日後出現大型野外大量花草散布需求，可視情況選配 `ProtonScatter`；物理碰撞若需強化可選配 `Godot Jolt`。)*

---

## 二、可借鏡的開源專案與學習對象

1. **rAthena（C++ / YAML / MySQL — 經典 RO 開源伺服器）**
   - 學習對象：`db/item_db.yml`、`db/mob_db.yml` 與 `sql-files/main.sql`（`char`、`inventory`、`storage`、`quest` 拆表設計），以及分圖（map-server）與存檔伺服器（char-server）的職責切割。
2. **Nakama（Heroic Labs — Go / PostgreSQL / Open Source）**
   - 學習對象：生產級的帳號系統、好友組隊、聊天室頻道、公會、排行榜與伺服器權威對局 API 設計；若未來不想從零手寫社交與聊天系統，可直接參考其 Go 模組或作為基底。
3. **SpacetimeDB（Rust / C# — 記憶體資料庫即伺服器）**
   - 學習對象：把「世界即時狀態」全留在記憶體中以低延遲同步給視野內客戶端，省略多層微服務中間轉發的設計哲學。
4. **WBGAME2 採用路線**：
   - 吸收 **rAthena 的靜態主表／分圖制** ＋ **Nakama/Go 的高併發權威伺服器與 PostgreSQL/Redis 持久化** ＋ **Godot 4 真 2.5D 客戶端**。

---

## 三、本專案常用自動化驗證指令速查表

每次在分支完成改動後，依序執行以下 3 道檢查：

```powershell
# 1. 匯入資源與全專案語法檢查（必須 0 錯誤）
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --headless --path "f:\WBGAME2" --import --quit

# 2. 自動化滑鼠移動／攻擊實機輸入測試（必須輸出 VERIFY_INPUT_OK）
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --path "f:\WBGAME2" -- --verify-input

# 3. 4 場景視覺截圖回歸測試（需使用 read_file 逐張檢查截圖）
& "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe" --path "f:\WBGAME2" -- --verify-shots
```
