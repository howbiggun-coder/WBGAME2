# 05｜Godot 4 推薦外掛選型、開源專案參考與開發指令速查

本手冊記錄經實證可靠的 Godot 4 擴充外掛與可借鏡的開源 MMO 架構，嚴格遵守「**依階段按需引入，不提前裝肥專案**」原則。

---

## 一、Godot 4 推薦外掛與引入時機

| 外掛名稱 | 性質與用途 | 引入時機 | 安裝注意與避坑 |
|---|---|---|---|
| **目前（階段 0～2）** | **維持 0 第三方外掛（純淨原生 Godot 4）** | 現在 | 原生引擎最穩定、啟動最快、AI 協作除錯無盲區 |
| **Dialogue Manager 3** | 分支劇情對話、任務條件判斷、觸發獎勵回呼（純文字腳本） | **階段 3（大量 NPC 與劇情任務時）** | 純文字對話檔完美支援 Git Diff，避免視覺化節點圖混亂 |
| **LimboAI** | C++ 高效能行為樹（Behavior Tree）＋ 狀態機 Dock | **階段 3（做 3 隻以上多階段複雜 Boss 時）** | 目前早期少數 Boss 用簡單狀態機即可；Boss 機制複雜後再引入 |
| **ProtonScatter** | 程序化散布森林、花草、碎石，快速鋪大野外地圖 | **階段 3（量產 3～5 張大型野外地圖時）** | 適合鋪裝飾物，不要把主戰場碰撞障礙物隨意亂散布 |
| **GodotSteam** | Steamworks SDK 綁定（登入 Ticket、內購、成就、好友） | **階段 4（Steam 整合與 Playtest 前）** | 需搭配對應 Godot 版本的預編譯 GDExtension，獨立 Autoload 封裝 |
| **Godot Jolt** | 高穩定性 3D 物理引擎 | 僅於出現穿牆或大量物理碰撞抖動時選配 | 確認與當前 Godot 4.7 版本原生整合／外掛相容性後再啟用 |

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
