# WBGAME2 — 全遊戲美術圖片與貼圖總分類菜單（Flow / Nano Banana 生圖總目錄）

> **維護者**：【WBGAME2 美術提示詞總監（Flow 生圖專用）】  
> **唯一視覺基準**：
> - 場景／建築／植栽：[STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg)（版本 B 日系繪本高精細 2.5D）
> - 角色比例與造型：[RO_BANANA_SPRITE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_BANANA_SPRITE_ANCHOR.jpg) ＋ [RO_CHARACTER_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_CHARACTER_ANCHOR.jpg)（**經典 RO 5 方向站坐精靈表標準**：纖細粉彩、柔細輪廓、素身預留 4 掛點）
> - 建築與角色陰影：[RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)（單一虛擬太陽柔和長陰影，貼圖本身不帶長影）
> - 產圖死規則：[07_ART_AND_IMAGE_GEN_SPEC.md](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md)｜[DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md)
>
> **Banana 簡潔提示詞四大標準骨架（嚴禁冗長互打形容詞）**：
> 1. **角色 5 方向站坐精靈（`16:9`）**：`Ragnarok Online style character concept art sprite set, isometric 2.5D classic MMORPG pixel anime character design, cute chibi <職業/髮型/職業服/手持武器>, standing and sitting idle poses facing 5 directions, retro pixel art aesthetic, pure solid flat white background (#FFFFFF), NO ground shadow, NO headgear or cape`
> 2. **3D 地表／牆面／屋瓦無縫貼圖（`1:1` 禁寫 isometric）**：`Ragnarok Online style game texture, <材質描述>, seamless tileable flat top-down texture, completely flat uniform ambient daylight, NO cast shadows, NO vignette, NO text`
> 3. **建築設計概念圖（給 3D 組建模參考）**：`Ragnarok Online style game asset, isometric 2.5D cozy fantasy <建築外觀描述>, pure solid flat white background (#FFFFFF), NO text`
> 4. **3D 樹葉叢／花草貼片（`1:1`）**：`Ragnarok Online style game foliage sprite, <植栽描述>, isolated single cluster centered on pure solid flat white background (#FFFFFF), NO tree trunk, NO ground, NO cast shadow, NO text`

---

## 一、WBGAME2 全遊戲貼圖與圖片總分類菜單

| 分類代號 | 大類名稱 | 子類與涵蓋內容 | 關鍵規範摘要 |
|---|---|---|---|
| **A** | **主角、限定造型與 NPC** | • **A1 看板主角「銀藍女騎士・艾莉絲」**：正面/背面精靈、5 方向預案精靈（`PARK-003`）、全身立繪／三視圖、角色頭像（`256×256`）<br>• **A2 商城限定角色／整套外觀**（`ADR-002`）：如「星耀舞姬禮裝（`body_star_dress`）」完整限定造型<br>• **A3 城鎮 NPC（`ZONE-01`）**：外觀試抽 NPC 露娜、補給任務 NPC 米娜、倉庫／鍛造／公會官員 | 3.2～3.5 頭身纖細比例、低飽和粉彩暖色調、`#4A352E` 暖褐細外框、乾淨去背 PNG |
| **B** | **RO 4 掛點外觀裝備** | • **B1 ① 武器（Weapon）**：符文銀劍、聖騎士光劍、魔狼牙大劍、星輝細劍<br>• **B2 ② 頭上頭飾（Headgear）**：史萊姆凝膠頭冠、蒼狼牙戰盔、蒼穹羽翼頭飾、緋紅蝴蝶結髮飾<br>• **B3 ③ 臉上面具／眼飾（Face）**：疾風護目鏡、緋紅蒼狼眼罩、學者金絲眼鏡<br>• **B4 ④ 背上披肩／翅膀（Back）**：天藍短披風、赤紅英雄大披風、蒼嵐狼王毛皮披風、琉璃光翼背飾 | 嚴守 `ADR-002`：身體防具不改外觀，產能聚焦 4 掛點精緻手繪飾紋，透明去背 |
| **C** | **怪物與世界王 Boss** | • **C1 `ZONE-02` 遺跡草原**：藍史萊姆（Lv.5）、遺跡荒狼（Lv.10）<br>• **C2 `ZONE-03` 蒼嵐祭壇（世界王）**：蒼嵐魔狼王（Lv.20）<br>• **C3 `ZONE-04～06` 後續分區怪與 Boss**：翡翠迷霧林（森林精靈／迷霧魔獸）、古礦坑深層（礦坑魔像／結晶蜘蛛／礦坑王）、星落神殿外廓（墮落守衛／星輝試煉王） | 版本 B 繪本手繪張力與 `#2A1F2D` 描邊，嚴禁斷肢濺血或寫實油光 |
| **D** | **圖示、道具與 UI 視覺** | • **D1 技能圖示**：三段劍技、Q 疾風突刺、W 破空挑斬、E 劍刃風暴、R 蒼穹星落、Space 幻影閃避<br>• **D2 道具與裝備圖示**：`items.json` 全 21 件裝備圖示、紅藍藥水、自動掛機券、外觀抽卡券、4 掛點象限說明圖示<br>• **D3 UI 邊框與底紋**：`#D9B35C` 金邊框＋`#1A1E2B` 深底對話框／裝備欄底紋 | 嚴禁任何英文字母（如 Q/W/E/R）、數字、亂碼文字或水印 |
| **E** | **場景地表無縫貼圖** | • **E1 `DEMO-STYLE-B` 地表**：繪本草地、石砌廣場石磚、暖黃土徑<br>• **E2 `ZONE-01～03` 地表**：前哨小鎮石板、遺跡草原草石、蒼嵐祭壇法陣地面紋理<br>• **E3 `ZONE-04～06` 地表**：深林苔蘚草地、礦坑暗暖岩地、神殿白金大理石磚 | 1024×1024 四方無縫、平光頂視、**嚴禁自帶長影或暗角** |
| **F** | **建築模組與細節貼圖** | • **F1 建築牆面與屋瓦（無縫）**：雕刻石磚牆、藍灰石板屋瓦、半木構陽台木牆<br>• **F2 建築細節組件**：暖黃透光彩繪哥德拱窗、雕花金色鐘面紋飾（僅刻度與指針，無文字）<br>• **F3 城鎮與分區建築（`TASK-002`～`ZONE-06`）**：小鎮門樓木石牆、木橋、礦坑鐵軌木架、水晶礦脈、星辰破損拱門 | 必須帶精緻手繪線條與磚木紋理，嚴禁麥塊純色方塊感 |
| **G** | **立體植栽與自然環境精靈** | • **G1 喬木精靈**：高大針葉松樹、粉白盛開花樹、暖陽金綠橡樹<br>• **G2 地面花草灌木**：立體成簇野花、高草與蕨類叢、垂墜常春藤花灌木<br>• **G3 分區特色植栽（`ZONE-04 / 05`）**：螢光蕈類、深林藤蔓、發光水晶簇 | 512×512 RGBA 乾淨去背、底緣貼地設計，無白邊灰格 |

---

## 二、第一批急需（對齊 `DEMO-STYLE-B` ＋ 下一階段銜接）清單索引

### 優先批次 1：`DEMO-STYLE-B` 樣板間鎖定契約（共 16 張，依 `DEMO_STYLE_B_SPEC.md`）

| 資產編號 | 中文名稱 | 目標存檔路徑 | 規格 / 參考圖 | Prompt 檔狀態 |
|---|---|---|---|---|
| `ART-CHAR-001` | 艾莉絲正面 45° 精靈 | `assets/sprites/demo_b/heroine_front.png` | 512×512 RGBA 去背（附 `HEROINE_STYLE_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-CHAR-002` | 艾莉絲背面／斜後精靈 | `assets/sprites/demo_b/heroine_back.png` | 512×512 RGBA 去背（附 `HEROINE_STYLE_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-001` | 繪本嫩綠草地 | `assets/textures/demo_b/grass_storybook.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-002` | 繪本石砌廣場石磚 | `assets/textures/demo_b/cobble_storybook.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-003` | 繪本暖黃土徑 | `assets/textures/demo_b/dirt_storybook.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-004` | 哥德雕刻石磚牆 | `assets/textures/demo_b/stone_wall_carved.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-005` | 藍灰石板屋瓦 | `assets/textures/demo_b/slate_roof_tiles.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-TEX-006` | 半木構陽台與木框牆 | `assets/textures/demo_b/timber_gallery.png` | 1024×1024 四方無縫平光（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-BLD-001` | 暖黃透光彩繪哥德拱窗 | `assets/textures/demo_b/gothic_window_glow.png` | 512×512 PNG（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-BLD-002` | 雕花金色鐘面紋飾 | `assets/textures/demo_b/clock_face_relief.png` | 512×512 RGBA 透空（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-001` | 高大針葉松樹精靈 | `assets/sprites/demo_b/tree_pine.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-002` | 粉白盛開花樹精靈 | `assets/sprites/demo_b/tree_blossom.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-003` | 暖陽金綠橡樹精靈 | `assets/sprites/demo_b/tree_golden_oak.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-004` | 立體成簇野花精靈 | `assets/sprites/demo_b/foliage_wildflowers.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-005` | 高草與蕨類叢精靈 | `assets/sprites/demo_b/foliage_grass_tuft.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |
| `ART-FOL-006` | 垂墜常春藤灌木叢精靈 | `assets/sprites/demo_b/foliage_ivy_bush.png` | 512×512 RGBA 去背（附 `STYLE_B_ANCHOR.jpg`） | 待製作人點選產出 |

### 優先批次 2：下一階段主線接入（`TASK-002` 與 `ZONE-01～03` 版本 B 統一）

- **B 類（4 掛點首波外觀）**：`head_valkyrie`、`head_slime_crown`、`head_wolf_helm`、`face_goggles`、`cape_crimson`、`cape_wings`、`cape_wolf_king`
- **C 類（`ZONE-02/03` 怪物升級版本 B）**：藍史萊姆、遺跡荒狼、蒼嵐魔狼王
- **A3 / D 類（主城 NPC 與 UI 圖示翻新）**：露娜／米娜立繪精靈、女騎士版本 B 頭像、無字技能四宮格／單圖、4 掛點象限說明圖示
