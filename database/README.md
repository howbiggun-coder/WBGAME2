# WBGAME2 雙層資料庫說明

本資料夾將遊戲資料切分為「**靜態遊戲主表**」與「**動態玩家資料庫**」，確保單機開發到千人線上無痛銜接：

```text
database/
├── gamedata/                 # 【靜態遊戲主表】隨 Git 版控，開機全載入記憶體
│   ├── items.json            # 裝備、頭飾、外觀道具定義（6 大部位與外觀參數）
│   ├── monsters.json         # 怪物屬性、AI 警戒與掉寶率表
│   ├── skills.json           # 普攻與 QWER / 閃避技能倍率與冷卻
│   ├── gacha_pools.json      # 限定角色／外觀抽卡池與保底規則
│   └── quests.json           # 任務目標與獎勵設定
└── schema/                   # 【動態玩家資料庫】PostgreSQL 正式上線結構
    └── 001_init_mmo_schema.sql
```

## 你平常怎麼管理資料？
- **想新增裝備、改怪物血量／掉率、調整技能傷害或抽卡機率**：
  - 只需要修改 `gamedata/*.json` 裡的對應資料（完全不用改遊戲程式碼，未來 Go 伺服器也讀同一份）。
- **玩家的等級、金幣、自動掛機券、打到的每件裝備（各自帶唯一 `instance_uid`）**：
  - 目前單機試玩期會以對齊 SQL 結構的格式自動儲存在本機 `user://local_save_db.json`（重開遊戲不會歸零）。
  - 進入階段 2 接上線上伺服器後，會直接切換寫入 `001_init_mmo_schema.sql` 定義的 PostgreSQL 資料庫＋Redis 快取。
