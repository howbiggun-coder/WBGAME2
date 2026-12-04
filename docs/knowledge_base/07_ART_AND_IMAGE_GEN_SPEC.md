# 07｜圖像生成與 RO 質感美術規範（Codex 美術組不走樣死規則）

本文件是 **Codex 美術圖片組**（負責場景地圖、角色、怪物、頭飾、頭像與 UI 圖示）的 **最高不可違背憲法**。任何新生成的美術資產都必須對齊本規範，違者直接打回重做。

---

## 一、唯一畫風錨點：RO 式「高精細微像素手繪 2.5D」

- **唯一官方視覺基準圖**：[RO_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_STYLE_ANCHOR.jpg)
- **質感精準定義（務必讀懂！）**：
  1. **正常遊玩視距下，畫面柔和順眼、沒有粗大積木馬賽克鋸齒**（禁止 8-bit / 16-bit 粗顆粒像素風！）。
  2. **放大近看時，人物、頭飾、草木與石磚仍保有細膩的「微像素手繪插畫筆觸」**（經典《仙境傳說 RO》的 2.5D 溫暖奇幻氛圍）。
  3. **禁止麥塊純色方塊感，裝備與服飾必須有精緻手繪線條修飾**（衣服褶皺、領口滾邊、金屬飾紋、柔深褐細外框 `#2A1F2D`）。
  4. **目標客群與尺度規範**：角色偏好 **二次元女性角色、18 歲以上成年向奇幻美型審美**（可愛俏麗或成熟魅力皆可），允許華麗、懸疑或暗黑氛圍，但**嚴禁血腥斷肢、內臟或濺血畫面**。

---

## 一之二、經典 RO 角色外觀「4 掛點」鐵律（製作人拍板死規則！）

- **身體防具（衣服、褲子、鞋子、手套）**：**不隨一般打怪裝備改變外觀！** 角色身體維持該職業／限定角色的**精緻固定服裝**（把這套固定服裝的布料、飾邊與線條畫到極致細膩；只有未來解鎖商城「限定角色／限定造型」時才整套替換）。
- **唯一會即時隨裝備改變外觀的 4 個部位**：
  1. **武器（Weapon）**：拿什麼武器一眼看得出來。
  2. **頭上（頭飾 Headgear）**：髮飾、帽子、王冠、獸耳等。
  3. **臉上（面具／眼飾 Face）**：護目鏡、眼罩、眼鏡、面紗。
  4. **背上（披肩／披風／翅膀 Back）**：披肩、英雄長披風、天使／光翼背飾。
- **美術產能集中原則**：Codex 美術組與動作組把全部外觀美術心力砸在「**職業固定服裝的精緻線條貼圖 ＋ 上述 4 大可見掛點外觀**」！

---

## 二、四大視覺特徵鎖死表

| 項目 | 硬性標準（必須同時滿足） | 絕對禁止（犯了立刻打回） |
|---|---|---|
| **1. 場景與地圖貼圖** | 高清手繪彩繪筆觸（平滑石磚、碎石路、嫩綠草地、花圃、雪地、木石建築），色彩明快通透、柔和對比度；於引擎端使用平滑過濾（`LINEAR_MIPMAP`） | 粗大馬賽克方塊、過暗寫實水泥牆、強烈方向性長影子（影子由 3D 燈光統一打）、邊緣暗角（Vignette） |
| **2. 角色與怪物造型** | **2.3 ～ 2.8 頭身**可愛精靈比例，重點突出 **頭飾（如波利帽/天使翅/蝴蝶結）、背飾翅膀、武器與萌寵**；使用 **細膩深紫褐外框（`#2A1F2D`）** 搭配柔和漸層賽璐珞上色 | 粗黑積木鋸齒邊、僵硬幾何方塊人形、寫實真人比例、油膩 3D 塑膠反光、斷肢濺血 |
| **3. 固定鎖死色盤** | • 陽光草地主色：`#77BA56` / `#9BD26E`<br>• 暖黃碎石土路：`#D6B27A` / `#B88F5A`<br>• 古城/遺跡石磚：`#C7CDD4` / `#A7AFB8` / `#8A9099`<br>• 柔深外框：`#2A1F2D`<br>• UI 金邊框：`#D9B35C`、深底 `#1A1E2B` | 刺眼螢光霓虹綠/粉、整片死黑陰影 `#000000` |
| **4. 檔案與尺寸規範** | • **地表無縫貼圖**：`512×512` 或 `1024×1024 PNG`，四方無縫（Tileable）平光頂視<br>• **角色／怪物立繪與貼圖**：`512×512` 或 `1024×1024 PNG`，透明背景（RGBA）或乾淨純色去背<br>• **角色頭像**：`256×256 PNG`，正方形無框無字<br>• **技能／裝備圖示**：`512×512`（2×2 均勻無邊四宮格）或 `128×128` 單圖 PNG | JPG 壓縮糊邊（存入 `assets/` 前必須轉為乾淨 `PNG`）、圖片內出現任何英文/中文文字、數字、水印或介面外框 |

---

## 三、Codex 美術組專用「不走樣 Prompt 固定模板」

生成任何圖片時，必須套用以下對應的固定英文前綴骨架（只替換 `[SUBJECT]` 內容）：

### A. 場景地表 / 建築無縫貼圖模板
> `Seamless tileable top-down 2.5D hand-painted anime fantasy RPG texture, Ragnarok Online (RO) aesthetic, fine delicate painterly brushwork with subtle micro-pixel craft texture when zoomed in, soft smooth edges at normal distance, [SUBJECT], bright cheerful daylight palette, flat uniform ambient lighting, NO cast shadows, NO vignette, NO borders, NO text, NO characters, square 1:1.`

### B. 角色／怪物／頭飾／背飾模板
> `Ragnarok Online (RO) inspired 2.5D anime fantasy RPG character sprite/illustration, charming 2.5-head-tall chibi anime proportions, delicate thin dark-plum outlines (#2A1F2D), soft cel-shaded painterly gradients with crisp highlights and subtle micro-pixel texture detail, [SUBJECT], clean silhouette, isolated on plain clean background, NO blocky 8-bit mosaic, NO gore, NO blood, NO text, NO UI frame.`

### C. 技能／裝備圖示模板
> `High-detail anime fantasy RPG icon, Ragnarok Online / modern JRPG painterly style, delicate thin dark outlines, vibrant luminous core, [SUBJECT], clean centered composition, STRICTLY NO text, NO letters, NO numbers, NO keybind labels.`

### 必掛負面禁止清單（Negative Rules）
`chunky 8-bit pixel art, blocky 16-bit mosaic, jagged nearest-neighbor staircase pixels, gritty photorealism, dark muddy horror lighting, gore, blood splatter, harsh directional shadow on texture, vignette border, watermark, any text or letters or numbers.`

---

## 三之二、實測驗證之 RO 簡潔提示詞標準模板（給 Codex 美術圖片組必用！）

製作人已於 Google Flow（Nano Banana 2.1）實測產出 7 張完全對齊經典 RO 靈魂的精品參考圖（全部歸檔於 [docs/references/banana_pack/](file:///f:/WBGAME2/docs/references/banana_pack/)），**Codex 美術圖片組以後產圖請直接採用以下精簡核心句型（不要再堆砌過多互相打架的形容詞）**：

1. **角色 5 方向精靈（參考樣本：`knight_5dir.jpg`、`RO_BANANA_SPRITE_ANCHOR.jpg`）**：
   > `Ragnarok Online style character concept art sprite set, isometric 2.5D classic MMORPG pixel anime character design, cute chibi [CHARACTER/OUTFIT/POSE], retro pixel art aesthetic, isolated on pure solid flat white background (#FFFFFF), STRICTLY NO ground shadow, NO headgear, NO cape, NO text`
2. **歐式奇幻建築概念／立牌圖（參考樣本：`guild_hall.jpg`）**：
   > `Ragnarok Online style game asset, isometric 2.5D cozy fantasy [BUILDING], weathered stone foundation, slate-blue tiled roof, hand-drawn anime MMORPG aesthetic, isolated on pure solid flat white background (#FFFFFF), STRICTLY NO text, NO letters, NO UI`
3. **3D 起伏地形無縫草地貼圖（參考樣本：`grass_olive.jpg`，嚴禁寫 `isometric`）**：
   > `Seamless tileable flat top-down 2.5D Ragnarok Online style grassy meadow ground texture, classic MMORPG pixel anime aesthetic, desaturated natural olive-green and mossy meadow grass with tiny soil flecks, completely uniform flat ambient daylight, STRICTLY NO isometric angle, NO cast shadow, NO vignette, NO text, square 1:1`
4. **3D 樹幹用透空濃密葉叢貼片（參考樣本：`leaf_cluster_a.jpg`、`leaf_cluster_b.jpg`）**：
   > `Ragnarok Online style game foliage asset, isolated single lush green deciduous tree leaf cluster canopy spray for 3D tree assembly, rich layered olive-green and sunlit sage foliage, classic 2.5D MMORPG pixel anime art, centered on pure solid flat white background (#FFFFFF), STRICTLY NO tree trunk, NO ground, NO cast shadow, NO text, square 1:1`
5. **山坡用透空立體野花草叢貼片（參考樣本：`wildflower_a.jpg`、`wildflower_b.jpg`）**：
   > `Ragnarok Online style game prop asset, isolated single cluster of lush meadow wildflower bush and tall grass blades, delicate pastel yellow and white blossoms with deep green leaves, classic 2.5D MMORPG pixel anime sprite art, centered on pure solid flat white background (#FFFFFF), STRICTLY NO ground tile, NO cast shadow, NO text, square 1:1`

---

## 四、產圖後 5 項強制目檢打回標準（缺一不可）

Codex 美術組每產出一張圖，必須先自我目檢並交由 Gemini 質檢員覆核；符合以下任一條立即打回重做：
1. **太像粗顆粒馬賽克**：正常縮放檢視時若出現明顯積木方塊感或鋸齒粗邊 → **打回**。
2. **出現文字或符號**：圖示或頭像內出現任何字母（`Q/W/E/R`）、數字、亂碼文字框 → **打回**。
3. **接縫或陰影錯誤**：無縫地圖貼圖四邊拼貼出現明暗斷層、或自帶長方向陰影／暗角 → **打回**。
4. **尺寸或格式不符**：未轉存為規範尺寸之 `.png` 檔（或透空圖未乾淨去背）→ **打回**。
5. **畫風／尺度偏離**：出現暗黑寫實油光、或血腥斷肢暴力表現 → **打回**。
