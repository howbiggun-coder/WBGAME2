# 02｜MMORPG 資料庫設計與防刷裝／防複製鐵律

本手冊整合 **rAthena（RO 開源架構）**、**PostgreSQL vs MySQL 實戰比較** 與 **Redis 分散式鎖防複製標準**，作為 WBGAME2 資料層唯一依據。

---

## 一、雙層架構：靜態主表 vs 動態資料庫

| 資料類別 | 存放位置 | 管理方式 | 涵蓋內容 |
|---|---|---|---|
| **靜態遊戲主表** | `database/gamedata/*.json`（隨 Git 版控） | 開機由 `DataLoader`（與未來 Go 伺服器）全載入記憶體，唯讀查詢 | `items.json`（裝備模板與外觀）、`monsters.json`（怪物屬性與掉率）、`skills.json`（技能倍率與冷卻）、`gacha_pools.json`（抽卡池）、`quests.json`（任務定義） |
| **動態玩家資料庫** | **PostgreSQL 16+**（結構定義於 `database/schema/001_init_mmo_schema.sql`）<br>本機過渡期暫存於 `user://local_save_db.json` | 玩家真實異動，遵循 ACID 交易與稽核寫入 | `accounts`、`characters`、`character_currencies`（含 `auto_battle_tickets` 掛機券）、`character_items`、`character_cosmetics`、`character_quests`、`gacha_pity_state`、`gacha_history`、`auto_battle_sessions`、`economy_audit_logs` |

### 為什麼選擇 **PostgreSQL ＋ Redis** 而非單純 MySQL？
1. **原生 `JSONB` 擴充性極強**：像 6 部位裝備以後要加「隨機詞條（暴擊率+3%、火屬性+5）」、任務多目標進度，用 PostgreSQL 的 `JSONB` + GIN 索引可直接存查，不用每加一個玩法就對幾十萬筆的表做 `ALTER TABLE`。
2. **嚴格 ACID 與開源零授權風險**：PostgreSQL 完全開源免費，適合長期營運的商業線上遊戲。
3. **Redis 的正確定位**：僅用於「高速狀態快取（位置、線上列表）、分散式交易鎖、冪等鍵防連點、排行榜（`ZSET`）」，**絕不可把 Redis 當作唯一的金幣或裝備存檔來源**。

---

## 二、防刷裝／防複製（Anti-Duping）5 大鐵律

MMO 裝備複製（Duping）多發生在「**交易瞬間斷線、伺服器崩潰、或跨分圖同步競態條件**」。必須從第一天守住以下 5 條規範：

1. **不可堆疊裝備一律配發唯一 `instance_uid`（UUID）**
   - 藥水、材料可以存數量；**武器、頭飾、臉部、衣服、褲子、鞋子、披風**每一件在 `character_items` 表中都必須是獨立一列、擁有唯一 `instance_uid`（本機端亦已於 `GameState` 實作）。
2. **交易與轉移必用 ACID 悲觀鎖 ＋ 受影響列數檢查**
   - 同一筆 SQL 交易（`REPEATABLE READ` 或 `SELECT ... FOR UPDATE`）內鎖住雙方物品，執行：
     ```sql
     UPDATE character_items
     SET char_id = :target_char_id, equipped_slot = NULL, container_type = 'BAG'
     WHERE instance_uid = :uid AND char_id = :source_char_id;
     ```
   - 檢查 `ROW_COUNT()` **必須等於 `1`**；若為 `0`，代表該物品已被轉走或重複請求，立刻 `ROLLBACK` 整筆交易。
3. **跨分圖操作使用 Redis 分散式鎖**
   - 當道具正在交易視窗、郵件附件或拍賣上架中，以 `lock:item:<instance_uid>`（Lua 原子驗證釋放）鎖住該實例，拒絕任何其他分圖同時修改。
4. **冪等鍵（Idempotency Key）防連點與封包重送**
   - 每次購買、抽外觀、領任務獎或扣掛機券都帶一個唯一 `request_id`，Redis 暫存已處理的 ID（TTL 10 秒）與稽核表索引，重複封包直接丟棄。
5. **關鍵資產繞過延遲批次存檔 ＋ 只增不刪稽核日誌**
   - 座標移動可以每幾秒批次寫一次 DB；但**金幣、商城點數、自動掛機券、裝備獲得／交易／拆解、抽卡結果**必須**同步 `COMMIT` 寫入 PostgreSQL**，並同時寫入 `economy_audit_logs`。

---

## 三、本專案禁止事項
- 嚴禁在遊戲腳本（`player.gd`、`enemy_base.gd`、`hud.gd` 等）內硬寫道具名稱、攻擊力、掉率或抽卡池——一律從 `DataLoader` 讀取 `database/gamedata/*.json`。
- 自動化測試（`--verify-input` / `--verify-shots`）必須保持測試模式隔離，不可讀寫玩家真實的 `user://local_save_db.json`。
