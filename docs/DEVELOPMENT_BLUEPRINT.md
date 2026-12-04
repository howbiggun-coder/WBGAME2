# WBGAME2 — 獨立開發 2.5D MMOARPG 完整製作藍圖與工作流指南

本文件為 **WBGAME2** 的專屬開發總綱，針對「**單人獨立開發＋AI 協作、目標上架 Steam、單服承載 1,000～2,000 人**」量身設計，宗旨是：**用最小的重工成本、最低的踩雷率，穩步把原型推進成可公開營運的線上遊戲**。

> **總導覽與防遺忘索引**：已拍板決議清單、關鍵字喚醒庫與暫存未來需求庫請見 [PROJECT_MASTER_INDEX.md](file:///f:/WBGAME2/docs/PROJECT_MASTER_INDEX.md)；整體地圖分區與施工表請見 [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md)。

---

## 一、產品與商業模式定位總覽

| 維度 | 拍板方向 |
|---|---|
| **發行平台與模式** | **Steam PC 首發免費遊玩（F2P），架構原生預留 Steam＋iOS＋Android 三端同服**（總帳號綁定多平台登入、各平台走官方金流、道具互通／付費鑽來源隔離、JSON 熱更＋三端手動同步發布）；主線劇情與所有地圖免費開放 |
| **核心玩法與手感** | **LOL 右鍵移動 / 左鍵普攻 ＋ Q/W/E/R 派生連招 ＋ Space 閃避取消後搖**（《惡魔獵人》式動作張力 × 刷寶成長正回饋；第二階段手機版僅替換左下虛擬搖桿＋技能 UI 輸入層） |
| **視覺技術路線** | **RO 式高精細微像素手繪 2.5D（路線 B：3D 場景 ＋ 2.5 頭身輕量低模＋手繪微像素貼圖＋`#2A1F2D` 細外框）**：遠看柔和無鋸齒、近看保有一點微像素筆觸，兼顧 360° 動作與 4 掛點換裝，並保留可僅換表現層切回純 2D 5 方向精靈的彈性 |
| **裝備與養成循環** | **打怪刷寶為主＋RO 4 掛點外觀鐵律**：穿戴 **6 格數值裝備**（頭、臉、衣、褲、鞋、披風），但 **身體（衣服／褲子／鞋子）維持該職業精緻固定服裝**（只有商城限定角色／造型整套切換），場上僅 **①武器、②頭上、③臉上、④背上** 即時變外觀 |
| **商業化設計** | 1. 類《原神》限定角色／造型外觀抽取（外觀商城）<br>2. **有捨有得的便利機制**：自動掛機模式需消耗商城專屬「自動掛機券」（可搭配體力／掉落收益權衡，避免變成純放置掛機遊戲） |
| **伺服器架構目標** | **不走 Steam P2P；採分圖制（Zone-based）＋ Go 權威後端 ＋ AOI 視野分區**，目標單服同時在線 1,000～2,000 人 |

---

## 二、目標系統架構圖

```mermaid
flowchart LR
    subgraph Client["Godot 4 客戶端 (Steam / Windows)"]
        UI["HUD / 6部位裝備 / 商城預覽"]
        Input["LOL右鍵移動 + QWER連招預測"]
        Render["真2.5D等角攝影機 + 3D轉像素Shader"]
        NetAdapter["網路抽象層 (OfflineSim / OnlineWS)"]
        Input --> NetAdapter
        NetAdapter --> Render
        NetAdapter --> UI
    end

    subgraph Shared["前後端共用資料表 (shared/data/*.json)"]
        DataTables["items.json / monsters.json / skills.json / maps.json / gacha.json"]
    end

    subgraph Server["Go 權威分圖伺服器 (未來階段 1~2 建置)"]
        Gateway["登入閘道 & Steam Ticket 驗證"]
        ZoneMgr["分圖迴圈 (城鎮 / 草原 / Boss祭壇) + AOI視野分區"]
        CombatAuth["權威傷害計算 / 防加速外掛 / 戰利品掉落判定"]
        Economy["抽卡保底 / 商城購買 / 自動掛機券扣減結算"]
        Gateway --> ZoneMgr
        ZoneMgr --> CombatAuth
        ZoneMgr --> Economy
    end

    subgraph DB["持久化層"]
        PG[("PostgreSQL (帳號/角色/背包/交易紀錄)")]
        Redis[("Redis (線上狀態/排行榜/冷卻快取)")]
    end

    Shared -.-> Client
    Shared -.-> Server
    NetAdapter <-->|"WebSocket / Protobuf"| Gateway
    CombatAuth --> PG
    Economy --> PG
    ZoneMgr --> Redis
```

> [!IMPORTANT]
> **關鍵原則：網路抽象層先行，雙模式無縫切換**
> 客戶端的所有「移動、攻擊、撿寶、穿裝備、抽外觀」都透過一個統一的介面層收發。單機測試時走 `OfflineSim`；連線時走 `OnlineWS` 連往 Go 伺服器，這樣單人開發時永遠能秒開單機驗證手感，又不會跟未來的連線邏輯衝突。

---

## 三、新手獨立開發「6 階段防爆工作流」

很多新手做 MMO 失敗的原因不是寫不出畫面，而是「**單機塞滿一年內容才開始寫連線，結果整個架構全部打掉重寫**」。請嚴格按照以下順序推進：

### 階段 0：工程地基與 Git 版本保護（已完成基礎＋資料庫 Schema 與 5 套外掛預裝）
- **目標**：讓每一次成功都能隨時回退，不怕改壞專案。
- **產出**：
  - Git 版本庫與 [`.gitignore`](file:///f:/WBGAME2/.gitignore)
  - 可試玩的單機 2.5D 原型（小鎮、草原、史萊姆、荒狼、蒼嵐魔狼王、6 格數值裝備＋RO 4 掛點外觀）
  - 雙層資料庫地基（PostgreSQL 9 表 Schema [001_init_mmo_schema.sql](file:///f:/WBGAME2/database/schema/001_init_mmo_schema.sql) ＋ `database/gamedata/*.json`）與 5 套 Godot 4 外掛（`EffekseerForGodot4`、`Dialogue Manager 3`、`Phantom Camera`、`LimboAI`、`GodotSteam`）
  - 一鍵啟動腳本與自動化驗證命令（`--verify-input`、`--verify-shots`）

### 階段 1：資料驅動化 ＋ 最小 Go 權威伺服器（強烈建議的下一步！）
- **為什麼先做這步最省時？**
  趁現在只有 3 種怪、17 件裝備、1 張圖，立刻把硬寫在 GDScript 裡的數值搬進共用 JSON 表（現已建好 `database/gamedata/*.json` 基礎），同時架起最迷你的 Go 伺服器。此時重構只要 2～3 天；若等到 50 種怪再拆，重工會變成 2 個月。
- **具體任務**：
  1. 統整 `database/gamedata/*.json` 與未來 `shared/data/`，讓 Godot 與 Go 共讀同一份數值。
  2. 建立 `server/`（Go 1.23+）：支援帳號登入（**DB 預留 `account_auth_providers` 支援 `steam`/`apple`/`google` 綁定同一個 `account_id`**）、WebSocket 連線、**單張地圖玩家位置廣播（雙開兩個遊戲視窗就能彼此看見移動與揮刀）**、伺服器端判定怪物扣血與掉落。
  3. Godot 加入「本機單機測試 / 連線伺服器」啟動切換開關。
- **驗收標準**：在本機開兩個 Godot 視窗連上同一個 Go 伺服器，玩家 A 與玩家 B 能看到彼此 4 掛點換裝外觀、一起揮刀打死同一隻「蒼嵐魔狼王」並各自撿取掉落物。

### 階段 2：核心垂直切片（Vertical Slice）＋ 千人壓力測試
- **目標**：把 MMO 正式營運會用到的「底層規則」全部跑通，並親眼驗證單服千人承載力。
- **具體任務**：
  1. 資料庫落地（PostgreSQL 儲存角色等級、背包、6 格數值裝備、4 掛點外觀、金幣、掛機券餘額，並**預留 `paid_currency_ledger(platform_source)` 隔離各平台付費鑽來源**）。
  2. 補齊 MMO 基礎設施：**分圖傳送門（城鎮 ↔ 野外分區，對齊 [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md)）**、**AOI 視野分區（只同步附近 20m 玩家）**、同屏人數渲染上限（搶王擠 200 人不掉幀）。
  3. 實作**自動掛機模式原型**：開啟後消耗「自動掛機券」時數／張數自動尋怪打怪，關閉或無券立即恢復手動（預留收益倍率／掉落權衡參數）。
  4. **千人機器人壓測**：寫一支 Go 壓測腳本模擬 **1,000～1,500 個假玩家連線跑圖打怪**，實測 CPU 與記憶體佔用。
- **驗收標準**：Go 伺服器同時承載 1,000+ 模擬在線玩家時，Tick 延遲維持穩定，單機端雙開搶王流暢不卡頓。

### 階段 3：美術與動作量產管線定型
- **目標**：建立一致、省工、可快速擴充內容的製程。
- **具體任務**：
  1. 依個人美術規範：**先純動作、後判定與特效**。每新增一把武器或一個新角色職業，先關閉特效驗證 3 拍物理剪影、接地與握持，合格後再掛上漫畫大弧刀光、Hitstop 與判定盒。
  2. 大招／特殊技可突破基礎比例約束，增加誇張變形與演出張力。
  3. 建立模組化地圖拼裝件（城鎮建築、野外樹林、遺跡石柱、怪物巢穴），以「1 座主城 ＋ 3～5 張練功圖 ＋ 2～3 隻定時搶王 Boss」作為首發目標（依 [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md) 施工表推進）。
  4. 補齊商城限定角色抽取池（保底機制寫在 Go 後端）與 4 掛點外觀庫（武器／頭飾／面具／披肩）＋ 6 格數值裝備表。

### 階段 4：Steamworks 整合與小規模封測（Playtest）
- **目標**：打通 Steam 平台驗證並讓真實玩家進場測出問題（為未來雙端擴展打底）。
- **具體任務**：
  1. 申請 Steamworks AppID（每款遊戲 USD \$100 上架費）。
  2. 串接 **GodotSteam**：Steam Session Ticket 傳給 Go 後端驗證登入（玩家免註冊帳號直接進遊戲）、Steam 內購（IAP）購買點數／外觀禮包／自動掛機券（各平台商品 SKU 獨立對映）。
  3. 使用 **Steam Playtest** 功能開放 50～200 名真實玩家免費申請試玩，收集伺服器穩定度、打擊手感、職業平衡與外掛漏洞回報。
  4. （Steam 跑順後第二階段擴展，見 `PARK-001` / `PARK-002`）：加入手機虛擬搖桿 UI 輸入層、Sign in with Apple / Google 登入與 Apple IAP / Google Play Billing，接入**同一個 Go 伺服器**實現三端同服（大版本走三端 Manual Release 同步發布）。

### 階段 5：Steam 商店頁經營、新品節與搶先體驗（EA）上線
- **重要行銷節奏**：
  - **商店頁請在預計發售前 4～6 個月就公開**（「即將推出 Coming Soon」），持續發開發日誌與打王片段累積願望清單（Wishlist）。
  - 參加一屆 **Steam Next Fest（新品節）** 提供免費試玩 Demo。
  - 採用 **搶先體驗（Early Access）** 上線，按「每月 1 張新地圖 / 1 隻新世界王 / 新限定角色外觀」節奏持續營運擴張。

---

## 四、日常開發標準 SOP（減少出錯與返工）

### 1. Git 分支與提交流程
- **`main` 分支永遠保持可遊玩、無報錯**：不要直接在 `main` 上做半成品實驗。
- **開新功能分支**：每個新任務開一條短分支，例如：
  ```powershell
  git checkout -b feat/go-sync-prototype
  ```
- **寫完 → 驗證 → 合併回 `main` → 推送備份**：
  每次重大進度都執行一次 `git push`，電腦壞掉或改爛都能一鍵救回。

### 2. 每次改動必跑「三關卡驗收」
1. **資源與語法檢查**：
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --headless --path "f:\WBGAME2" --import --quit
   ```
2. **自動化輸入與回歸測試**：
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --path "f:\WBGAME2" -- --verify-input
   ```
3. **視覺截圖目檢（涉及畫面、UI、動作修改時）**：
   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --path "f:\WBGAME2" -- --verify-shots
   ```
   確認 4 張截圖（小鎮、戰鬥刀光與跳字、裝備面板、Boss 戰）完全合格後才算完成！

---

## 五、新手獨立做 MMO 的 7 大防踩雷鐵律

1. **所有「錢、裝備、經驗值、抽卡結果、掛機券」一律後端算**：客戶端只負責顯示與送出「我想攻擊／我想抽卡」請求，絕對不能信客戶端傳來的傷害或掉落。
2. **數值全進資料表，不要寫死在程式裡**：裝備幾攻、怪物幾血、技能幾秒冷卻全部抽到 JSON 表，調平衡不用改程式碼。
3. **嚴控首版範圍（Scope Freeze）**：先做到「1 主城 + 3 張練功圖 + 2 隻王 + 2 個職業（免費主角 + 1 個限定抽卡角色）」就能上封測，不要想首發就塞 20 張圖 10 個職業。
4. **每次只改一件事**：不要一次同時改攝影機、改戰鬥公式又改 UI；一個改動驗過、Commit 一次，出錯 10 秒鐘就找得到原因。
5. **先跑通「單點閉環」再複製內容**：先把 1 件裝備從「怪物掉落 → 撿進背包 → 存入資料庫 → 穿在身上同步給其他玩家看到」整條打通，後面加 100 件裝備只是填表格。
6. **避免盲調參數**：調整動作手感、粒子特效或 UI 前，先對齊參考圖與明確驗收指標，用截圖／錄影對比驗證。
7. **早點讓真人在線上碰面**：只要有 2 個朋友能同時進同一張圖打史萊姆，你的開發動力會翻倍，也最容易測出網路延遲與手感問題。
