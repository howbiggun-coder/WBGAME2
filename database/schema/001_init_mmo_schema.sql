-- ============================================================================
-- WBGAME2 — PostgreSQL 商業級 MMORPG 核心資料庫 Schema (v1)
-- 對齊 rAthena 拆表經驗與現代 MMO 防複製 / 稽核標準
-- ============================================================================

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. 帳號表（綁定 Steam 帳號）
CREATE TABLE accounts (
    account_id      BIGSERIAL PRIMARY KEY,
    steam_id        VARCHAR(32) UNIQUE,
    username        VARCHAR(64) UNIQUE NOT NULL,
    status          SMALLINT NOT NULL DEFAULT 1, -- 1:正常 2:封鎖
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_login_at   TIMESTAMPTZ
);

-- 2. 角色核心表（基本屬性、等級、地圖位置與安全復活點）
CREATE TABLE characters (
    char_id         BIGSERIAL PRIMARY KEY,
    account_id      BIGINT NOT NULL REFERENCES accounts(account_id) ON DELETE CASCADE,
    char_name       VARCHAR(32) UNIQUE NOT NULL,
    class_id        VARCHAR(32) NOT NULL DEFAULT 'swordswoman_iris',
    level           INT NOT NULL DEFAULT 1 CHECK (level >= 1),
    exp             BIGINT NOT NULL DEFAULT 0 CHECK (exp >= 0),
    hp              INT NOT NULL DEFAULT 245,
    mp              INT NOT NULL DEFAULT 130,
    last_map        VARCHAR(64) NOT NULL DEFAULT 'ruin_meadow',
    pos_x           REAL NOT NULL DEFAULT -17.5,
    pos_y           REAL NOT NULL DEFAULT 0.0,
    pos_z           REAL NOT NULL DEFAULT 17.5,
    save_map        VARCHAR(64) NOT NULL DEFAULT 'ruin_meadow',
    save_x          REAL NOT NULL DEFAULT -17.5,
    save_z          REAL NOT NULL DEFAULT 17.5,
    is_online       BOOLEAN NOT NULL DEFAULT FALSE,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_characters_account ON characters(account_id);

-- 3. 貨幣、消耗品與「自動掛機券」表（高敏感資產，異動必須入稽核表）
CREATE TABLE character_currencies (
    char_id             BIGINT PRIMARY KEY REFERENCES characters(char_id) ON DELETE CASCADE,
    gold                BIGINT NOT NULL DEFAULT 150 CHECK (gold >= 0),
    premium_gems        INT NOT NULL DEFAULT 0 CHECK (premium_gems >= 0),
    auto_battle_tickets INT NOT NULL DEFAULT 0 CHECK (auto_battle_tickets >= 0), -- 商城專用自動掛機券
    potions_hp          INT NOT NULL DEFAULT 5 CHECK (potions_hp >= 0),
    potions_mp          INT NOT NULL DEFAULT 4 CHECK (potions_mp >= 0),
    updated_at          TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 4. 玩家持有裝備實例表（防複製核心：每件裝備擁有唯一 instance_uid）
CREATE TABLE character_items (
    instance_uid    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    char_id         BIGINT NOT NULL REFERENCES characters(char_id) ON DELETE CASCADE,
    item_id         VARCHAR(64) NOT NULL, -- 對應 database/gamedata/items.json
    container_type  VARCHAR(16) NOT NULL DEFAULT 'BAG', -- BAG / STORAGE / MAIL
    equipped_slot   VARCHAR(16) DEFAULT NULL, -- NULL=未穿戴；head/face/body/pants/boots/cape
    refine_level    SMALLINT NOT NULL DEFAULT 0 CHECK (refine_level >= 0),
    extra_attrs     JSONB NOT NULL DEFAULT '{}'::jsonb, -- 預留隨機詞條/附魔擴充
    is_bound        BOOLEAN NOT NULL DEFAULT FALSE,
    acquired_at     TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_char_items_owner ON character_items(char_id, container_type);
CREATE UNIQUE INDEX idx_char_unique_equip_slot ON character_items(char_id, equipped_slot) WHERE equipped_slot IS NOT NULL;

-- 5. 已解鎖限定角色與造型外觀（類原神抽卡/商城外觀）
CREATE TABLE character_cosmetics (
    id              BIGSERIAL PRIMARY KEY,
    account_id      BIGINT NOT NULL REFERENCES accounts(account_id) ON DELETE CASCADE,
    cosmetic_id     VARCHAR(64) NOT NULL,
    source          VARCHAR(32) NOT NULL DEFAULT 'GACHA', -- GACHA / SHOP / EVENT
    unlocked_at     TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(account_id, cosmetic_id)
);

-- 6. 任務進度表
CREATE TABLE character_quests (
    id              BIGSERIAL PRIMARY KEY,
    char_id         BIGINT NOT NULL REFERENCES characters(char_id) ON DELETE CASCADE,
    quest_id        VARCHAR(64) NOT NULL,
    status          VARCHAR(16) NOT NULL DEFAULT 'ACTIVE', -- ACTIVE / READY / CLAIMED
    progress        JSONB NOT NULL DEFAULT '{}'::jsonb,
    updated_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(char_id, quest_id)
);

-- 7. 抽卡保底狀態與抽卡歷史（原神式限定角色/外觀池）
CREATE TABLE gacha_pity_state (
    account_id      BIGINT NOT NULL REFERENCES accounts(account_id) ON DELETE CASCADE,
    pool_id         VARCHAR(64) NOT NULL,
    total_draws     INT NOT NULL DEFAULT 0,
    pity_counter    INT NOT NULL DEFAULT 0,
    guaranteed_up   BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (account_id, pool_id)
);

CREATE TABLE gacha_history (
    id              BIGSERIAL PRIMARY KEY,
    account_id      BIGINT NOT NULL REFERENCES accounts(account_id) ON DELETE CASCADE,
    pool_id         VARCHAR(64) NOT NULL,
    reward_item_id  VARCHAR(64) NOT NULL,
    rarity          SMALLINT NOT NULL,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 8. 自動掛機券消耗紀錄（記錄有捨有得之倍率與耗券明細）
CREATE TABLE auto_battle_sessions (
    session_id      UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    char_id         BIGINT NOT NULL REFERENCES characters(char_id) ON DELETE CASCADE,
    tickets_spent   INT NOT NULL CHECK (tickets_spent > 0),
    started_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    ended_at        TIMESTAMPTZ,
    kills_count     INT NOT NULL DEFAULT 0
);

-- 9. 經濟與裝備防複製稽核日誌（只增不刪，用於追蹤異常與回溯）
CREATE TABLE economy_audit_logs (
    log_id          BIGSERIAL PRIMARY KEY,
    request_id      VARCHAR(64), -- 冪等鍵防連點重送
    char_id         BIGINT,
    action_type     VARCHAR(32) NOT NULL, -- LOOT_DROP / EQUIP / TRADE / GACHA / TICKET_SPEND / QUEST_REWARD
    instance_uid    UUID,
    item_id         VARCHAR(64),
    delta_gold      BIGINT NOT NULL DEFAULT 0,
    delta_tickets   INT NOT NULL DEFAULT 0,
    detail          JSONB NOT NULL DEFAULT '{}'::jsonb,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_audit_char_time ON economy_audit_logs(char_id, created_at DESC);
CREATE INDEX idx_audit_req ON economy_audit_logs(request_id) WHERE request_id IS NOT NULL;
