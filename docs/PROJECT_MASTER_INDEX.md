# WBGAME2 — 全專案總導覽、拍板決議與關鍵字喚醒索引（PROJECT_MASTER_INDEX.md）

> **用途**：本文件是 `WBGAME2` 的 **單一決策總表與抗遺忘入口**。任何已拍板的方向、跨階段技術預留（例如三端同服、角色位面與畫圖規格、4 掛點外觀）、或暫存待辦需求，皆集中於此；只要在對話中提及對應關鍵字，即可立刻喚醒並對齊，不再顧此失彼。

---

## 一、文件總架構與單一事實來源地圖

| 層級 | 文件名稱 | 職責定位 | 維護者／更新時機 |
|---|---|---|---|
| **最高憲法** | [AGENTS.md](file:///f:/WBGAME2/AGENTS.md) | 視覺錨點、分工紅線、三關卡驗收、文件防失憶紀律 | 總架構／規則變動時更新 |
| **總索引（本檔）** | [PROJECT_MASTER_INDEX.md](file:///f:/WBGAME2/docs/PROJECT_MASTER_INDEX.md) | 已拍板決議（ADR）、關鍵字喚醒表、暫存未來需求庫、定期盤點 SOP | 總調度／每次拍板或里程碑結束 |
| **製作總藍圖** | [DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md) | 6 階段開發路線、系統架構圖、商業模式、三端與資料驅動框架 | 總架構／各階段架構定案時同步 |
| **地圖施工總表** | [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md) | 分區（Zone）規劃、連通動線、美術與怪物資產清單、施工狀態 | 總調度＋劇情玩法組／每張圖推進時 |
| **即時交接看板** | [PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md) | 全組進行中工單、分支名稱、交接事項之唯一即時進度表 | 全體專職組／每次開工或完工必更 |
| **分工與 Codex 規範** | [TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md) | 目錄白名單、分支保護、Codex 雙向協作規則 | 總架構 |
| **本地實戰知識庫** | `docs/knowledge_base/01 ~ 07` | 連線同步、DB 防複製、戰鬥手感、Steam F2P、外掛、Effekseer 教程、RO 產圖規範 | 動工前必讀對應手冊 |

---

## 二、已拍板核心決議鎖定表（ADR-001 ～ ADR-008）

| 編號 | 主題 | 製作人已拍板定案內容（不可擅自推翻） | 依據文件 |
|---|---|---|---|
| **`ADR-001`** | **唯一視覺標準（已升級鎖定版本 B）** | **日系繪本高精細微像素手繪 2.5D（版本 B 標竿）**：以 [STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg) 為場景與建築天花板（多層哥德石砌與木構建築、起伏山坡與可走石階、立體微風花草樹林、虛擬太陽柔和建築長陰影 [RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)），保留近看手繪細線與柔和質感，禁用粗大馬賽克與麥塊純色方塊。 | [STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg)、[RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)、[07 產圖規範](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) |
| **`ADR-002`** | **RO 4 掛點外觀鐵律** | 角色穿戴 **6 格數值裝備**（頭、臉、衣、褲、鞋、披風），但 **身體防具（衣／褲／鞋）只加數值、維持該職業精緻固定服裝**；唯有解鎖商城「限定角色／限定造型」才整套替換。場上即時視覺變化僅限 **①武器、②頭上（頭飾）、③臉上（面具）、④背上（披肩／翅膀）**。 | [AGENTS.md](file:///f:/WBGAME2/AGENTS.md)、[07 產圖規範](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) |
| **`ADR-003`** | **角色造型與位面路線（已選左款 Q 版精細女騎士）** | 製作人親選 [HEROINE_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/HEROINE_STYLE_ANCHOR.jpg) **最左側（2.5～3 頭身精細手繪女騎士）** 為角色品質基準。技術上以 **3D 場景 ＋ 2.5D 風格化表現層** 先以獨立樣板間 [DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md) 實機驗證「2.5D 精細受影角色＋3D 建築長陰影＋起伏山坡樓梯」，確認成品滿意後再全面量產。 | [HEROINE_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/HEROINE_STYLE_ANCHOR.jpg)、[DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md) |
| **`ADR-004`** | **操作手感與動作特效紀律** | **LOL 右鍵移動 / 左鍵普攻 ＋ Q/W/E/R 派生連招 ＋ Space 閃避取消後搖**。嚴守「先純動作剪影、後判定與特效」：普攻 3 拍維持 1:1 武器比例、無軟鞭延遲；大招允許自由誇張變形；特效走 Godot 原生 Shader ＋ 已預裝之 `EffekseerForGodot4`（禁用不屬於 Godot 的 Unreal Niagara）。 | [06B 實戰教程](file:///f:/WBGAME2/docs/knowledge_base/06B_EFFEKSEER_AND_VFX_TUTORIAL.md)、[05 外掛清單](file:///f:/WBGAME2/docs/knowledge_base/05_GODOT4_PLUGINS_AND_OSS_REFERENCES.md) |
| **`ADR-005`** | **伺服器與網路架構** | **不走 Steam P2P**；採 **自建 Go 權威分圖（Zone-based）伺服器 ＋ AOI 視野分區 ＋ PostgreSQL ＋ Redis**，目標單服承載 1,000～2,000 人；客戶端透過 `OfflineSim / OnlineWS` 抽象層切換單機與連線。 | [01 連線與同步](file:///f:/WBGAME2/docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md)、[02 資料庫與防複製](file:///f:/WBGAME2/docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md) |
| **`ADR-006`** | **Steam＋iOS＋Android 三端同服預留** | **不拆成三個伺服器**！第一階段先跑通 Steam PC＋Go 伺服器，並從 DB 與協定預留三端同服：**①總帳號 `account_id` 綁定多平台登入（預留 `steam`/`apple`/`google`）**、**②各平台走官方金流（Steam Wallet / Apple IAP / Google Play）**、**③道具與角色互通，儲值付費鑽按來源隔離記帳**、**④JSON 數值熱更＋大版本三端審核後手動同步發布**、**⑤手機版僅替換左下搖桿與技能 UI 輸入層**。 | [DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md)、`PARK-001` |
| **`ADR-007`** | **商業化與內容尺度** | **F2P 免費遊玩**＋原神式限定角色外觀保底抽卡＋**有捨有得「自動掛機券」**＋打怪刷 6 格數值裝。審美偏二次元女性角色為主、18+ 成年向，容許曖昧與成熟死亡因果張力，**嚴禁斷肢濺血畫面**。 | [04 Steam 與經濟](file:///f:/WBGAME2/docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md)、[AGENTS.md](file:///f:/WBGAME2/AGENTS.md) |
| **`ADR-008`** | **多 Agent 協作與防撞閉環** | **Gemini 總調度（`1fef88d6-79a2-4afc-a3f2-e618c4334cac`）**統一派工與收件。Gemini 專職組走 `send_message`；Codex 透過 `codex queue --thread` 直連 **Codex Windows App**（由 `WBGAME2 Codex 總指揮` 拆派美術、系統、音效 3 個專職對話線並回報紀錄），並由 `rollout-*.jsonl`＋定時巡檢自動收件。多組並行一律強制 **`git worktree`** 防撞；任何分支未經三關卡驗收與核准嚴禁合併 `main`。 | [TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md)、全域 `GEMINI.md` |
| **`ADR-009`** | **寫實風格音效設計與試聽拍板制** | 遊戲音效全面委託 **Codex 音效音樂組**製作，風格鎖定 **寫實自然（Realistic）**：狼＝真實狼嚎／低吼、鳥＝林間真實鳥鳴、腳步／兵器＝寫實材質與金屬破風聲（禁廉價 8-bit 嗶嗶聲）。採「**每類產出 2～3 版候選放入試聽資料夾 → 由製作人親自試聽拍板**」流程。 | [DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md) |
| **`ADR-010`** | **Google Flow 零額度美術提示詞雙軌制** | 開設專職對話 **`[WBGAME2] 美術提示詞總監（Flow 生圖專用）`**（ID：`0d717ed5-ec2c-45d5-b09f-d78e4cbf170a`），統籌全遊戲所有人物／武器／4 掛點裝備／道具／怪物／場景貼圖，產出「目標檔名＋長寬比＋可一鍵複製貼進 Google Flow（Nano Banana）英文 Prompt」並歸檔於 `docs/art_prompts/`（首份總菜單：[00_MASTER_ART_CATALOG.md](file:///f:/WBGAME2/docs/art_prompts/00_MASTER_ART_CATALOG.md)），與 Codex 美術線雙軌互補、極大化節省各方額度。 | [00_MASTER_ART_CATALOG.md](file:///f:/WBGAME2/docs/art_prompts/00_MASTER_ART_CATALOG.md)、[07 產圖規範](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) |
| **`ADR-011`** | **鏡頭與建築定案（選 1）＋ 角色 `SHOWDOWN-AB` 2D vs 3D 上限對決** | **鏡頭與建築已定案「選 1」**：固定 45° 等角可縮放視角（不開放 360° 旋轉鏡頭）；地形起伏與階梯為真 3D；建築採「插畫級手繪立牌 ＋ 隱形 3D 投影輪廓盒（`SHADOW_CASTING_SETTING_SHADOWS_ONLY`）＋自動地基碰撞體＋屋後淡出」；樹木採「3D 彎曲樹幹＋多層交錯透空葉叢貼片」。角色正進行 [CHAR_AB_SHOWDOWN_SPEC.md](file:///f:/WBGAME2/docs/design/CHAR_AB_SHOWDOWN_SPEC.md)（2D 上限 vs Blender 4.5 雕塑級 3D 上限，聚焦走路／攻擊／銀劍↔武士刀／轉圈每一面）待製作人實機驗收後最終擇一拍板。 | [CHAR_AB_SHOWDOWN_SPEC.md](file:///f:/WBGAME2/docs/design/CHAR_AB_SHOWDOWN_SPEC.md)、[banana_pack](file:///f:/WBGAME2/docs/references/banana_pack/) |

---

## 三、關鍵字喚醒檢索表（Keyword Routing Index）

> **使用規則**：只要製作人或任何 Agent 在對話中提到左欄任一關鍵字，**必須先打開對應檔案確認已拍板決議與暫存規格，再回答或動手實作**。

| 當對話提到這些關鍵字 | 必查文件／對應章節 | 必須立刻想起的核心要點 |
|---|---|---|
| **iOS、Android、手機版、三端同服、跨平台、蘋果登入、儲值、App Store** | 本檔 `ADR-006`、`PARK-001`、`PARK-002`、[DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md) | **三端同服不拆服**：總帳號綁多平台、各走各家金流、付費鑽來源隔離、JSON 熱更＋Manual Release 同步、手機僅換輸入 UI。 |
| **位面、5 方向、8 位面、2D 還是 3D、畫幾張圖、立繪、三視圖** | 本檔 `ADR-003`、`PARK-003`、[07 產圖規範](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) | 經典 RO 8 位面實畫 5 面；目前採路線 B（輕量 3D＋手繪微像素貼圖＋`#2A1F2D` 細框），單角 3 張核心圖，保留改純 2D 視覺層彈性。 |
| **4 掛點、換裝、身體防具、衣服、頭飾、面具、披肩、武器外觀** | 本檔 `ADR-002`、`PARK-004`、[07 產圖規範](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) | 6 格裝備照加數值，但**衣服/褲子/鞋子鎖定職業固定服裝**；只即時換 **武器／頭上／臉上／背上**；限定角色才整套換。 |
| **畫風、RO、版本 B、繪本風、微像素、陰影、山坡、樓梯、花草、樣板間** | 本檔 `ADR-001`、`ADR-003`、[STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg)、[RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)、[DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md) | 已升級鎖定「版本 B 日系繪本高精細＋左側 Q 版精細女騎士＋虛擬太陽建築長陰影」，先以 `DEMO-STYLE-B` 實機樣板間驗證山坡、樓梯與立體花草樹林。 |
| **音效、音樂、BGM、SFX、寫實音效、狼叫、鳥鳴、腳步聲** | 本檔 `ADR-009`、[DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md) | 委託 Codex 音效音樂組走寫實風格；每類做多版候選 `.wav`/`.ogg` 由製作人親自試聽拍板。 |
| **Flow、Banana、提示詞、Prompt、貼圖菜單、生圖省額度** | 本檔 `ADR-010`、[00_MASTER_ART_CATALOG.md](file:///f:/WBGAME2/docs/art_prompts/00_MASTER_ART_CATALOG.md) | 直接向 `[WBGAME2] 美術提示詞總監`（`0d717ed5-ec2c-45d5-b09f-d78e4cbf170a`）點選項目取得英文 Prompt，製作人貼至 Google Flow 免費出圖。 |
| **建築碰撞、隱形投影盒、固定視角、2D vs 3D 對決、武士刀、轉圈** | 本檔 `ADR-011`、[CHAR_AB_SHOWDOWN_SPEC.md](file:///f:/WBGAME2/docs/design/CHAR_AB_SHOWDOWN_SPEC.md) | 鏡頭選 1 固定視角；建築用插畫立牌＋隱形 3D 陰影與碰撞盒；角色正在跑 2D 上限 vs Blender 3D 上限實機對決。 |
| **動作、普攻、連招、QWER、頓幀、打擊感、特效、Effekseer、大招** | 本檔 `ADR-004`、[03 戰鬥設計](file:///f:/WBGAME2/docs/knowledge_base/03_COMBAT_FEEL_AND_25D_DESIGN.md)、[06 特效管線](file:///f:/WBGAME2/docs/knowledge_base/06_VFX_AND_STYLIZED_SKILLS.md)、[06B 實戰教程](file:///f:/WBGAME2/docs/knowledge_base/06B_EFFEKSEER_AND_VFX_TUTORIAL.md) | 先純動作剪影、後判定特效；普攻 1:1 不放大武器不軟鞭；開招前必讀 `06B` 教程。 |
| **伺服器、P2P、Go、WebSocket、AOI、延遲、壓測、多人連線** | 本檔 `ADR-005`、[01 連線與同步](file:///f:/WBGAME2/docs/knowledge_base/01_NETCODE_AND_MMO_SYNC.md) | Go 權威分圖＋AOI＋客戶端移動預測；階段 1 先做最小雙開同步，階段 2 千人機器人壓測。 |
| **資料庫、PostgreSQL、裝備 UID、防複製、抽卡、保底、掛機券、經濟** | 本檔 `ADR-007`、[02 DB 與防複製](file:///f:/WBGAME2/docs/knowledge_base/02_DATABASE_AND_ANTI_CHEAT.md)、[04 Steam 與經濟](file:///f:/WBGAME2/docs/knowledge_base/04_STEAM_F2P_ECONOMY_AND_LAUNCH.md)、[001_init_mmo_schema.sql](file:///f:/WBGAME2/database/schema/001_init_mmo_schema.sql) | 數值全進 `database/gamedata/*.json`；不可堆疊裝備必帶 `instance_uid`；商城與掛機券由後端結算。 |
| **地圖、世界觀、主城、草原、祭壇、傳送門、施工表、練功圖** | [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md) | 檢視 `ZONE-01 ~ ZONE-06` 分區規劃、傳送門動線、資產接用狀態與單張地圖施工檢核表。 |
| **Codex、派工、交接、worktree、質檢、QA、排程** | 本檔 `ADR-008`、[PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md)、[TO_CODEX.md](file:///f:/WBGAME2/docs/handoff/TO_CODEX.md)、[FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md) | `codex queue` 直連桌面 App、強制 `git worktree`、完工自動收件＋交 `QA-001` 審查。 |

---

## 四、暫存未來需求庫（Parking Lot — 已決定原則、後續階段落地）

> **目的**：現在暫時用不到、但已經講好規格的設計全存在這裡，避免現在提前過度設計，也保證未來進入該階段時立刻撿起來用。

| 暫存編號 | 需求項目 | 觸發啟用時機 | 具體實作備忘（到時候照此接續） |
|---|---|---|---|
| **`PARK-001`** | **Steam + iOS + Android 三端同服帳號與金流擴展** | 進入藍圖「階段 1（DB/Go 設計）＆ 階段 4+（上架擴展）」 | • DB 新增 `account_auth_providers(account_id, provider='steam'/'apple'/'google', provider_uid)` 與 `paid_currency_ledger(platform_source)`<br>• 商品表依平台切分 SKU；iOS 必備 Sign in with Apple<br>• 版本發布走三端審查過後「手動同步發布（Manual Release）」 |
| **`PARK-002`** | **手機版雙手操作輸入層（虛擬搖桿＋技能盤）** | Steam PC 版與 Go 伺服器穩定後（第二階段雙端移植） | • 在不更動 `player.gd` 核心邏輯與 Go 封包格式前提下，新增觸控螢幕 UI 輸入適配（左下移動搖桿＋右下普攻／QWER／閃避＋自動鎖敵輔助） |
| **`PARK-003`** | **純 2D 5 方向精靈表現層替換預案** | 若製作人驗收完 `TASK-001` 高清效果後決定改採經典純 2D 紙片角色 | • 保留 `player.gd`、`GameState` 與全系統不變，僅重寫 `player_visual.gd` / `enemy_visuals.gd` 為 Billboard / `Sprite3D` 5 方向精靈＋4 掛點圖層 |
| **`PARK-004`** | **接用 `TASK-001A` 建築木石貼圖與 4 掛點圖示** | `TASK-001`（A+B+C）質檢合併進 `main` 後之 **`TASK-002`** | • 將 `building_timber.png`、`building_limestone.png` 套入 `world_builder.gd` 小鎮屋舍／城牆／柱飾（徹底移除純色方塊感）<br>• 將 `equipment_attachment_icons.png` 四象限圖示與「僅 4 掛點變外觀」說明接入 `equipment_panel.gd` |
| **`PARK-005`** | **冷匯入 `GodotSteam` 編輯器更新器報錯與 `ObjectDB` 警告追蹤** | `QA-001` 與系統組下輪清潔重構時 | • 調查無 `.godot` 快取首次匯入時 `GodotSteam` `get_godotsteam_version` 編輯器更新器報錯根因（確認是否僅編輯器模式觸發、匯出執行檔無礙），及確認退出時節點釋放乾淨 |

---

## 五、定期盤點與文件整理紀律（反混亂 SOP）

為了讓專案規劃、系統框架與地圖施工表**永遠保持整齊、不互相打架**：

1. **定期整理觸發點**（至少符合其一就必做）：
   - 每個大型里程碑／工單整合合併進 `main` 後（例如 `TASK-001` 合併、`TASK-002` 完工、階段 1 雙開連線達成）；
   - 製作人拍板任何新架構方向或跨平台／商業化規則時；
   - 任一專職組回報「文件描述與實作不一致」時。
2. **文件體檢四步驟（由總調度執行）**：
   1. **檢核決議庫**：將新拍板寫入本檔 `ADR` 或暫存表 `PARK`，已完成落地的 `PARK` 項目標記為「已轉入實作／已結案」。
   2. **對齊總藍圖**：檢查 [DEVELOPMENT_BLUEPRINT.md](file:///f:/WBGAME2/docs/DEVELOPMENT_BLUEPRINT.md) 是否有與最新決議衝突的舊字句（例如舊的「6 部位都變外觀」或過時平台描述），立即修正。
   3. **更新地圖施工表**：檢查 [WORLD_MAP_CONSTRUCTION_PLAN.md](file:///f:/WBGAME2/docs/WORLD_MAP_CONSTRUCTION_PLAN.md) 各 `ZONE` 的資產接用、傳送門、怪物與驗收狀態。
   4. **收斂交接看板**：將已合併進 `main` 的完成工單移入看板歷史摘要，保持「進行中工單」清單乾淨一眼看懂。
