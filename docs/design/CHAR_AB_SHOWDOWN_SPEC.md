# CHAR_AB_SHOWDOWN_SPEC — 2D 上限 (A) vs 3D 上限 (B) 實機對決與「選 1」舞台契約書

> **目標**：在同一張採用「**選 1 固定視角＋插畫建築配隱形 3D 陰影碰撞＋3D 樹幹貼 2D 葉叢＋自然橄欖綠起伏草坡與石階**」的精緻實機舞台上，並排展示 **SSR 商業級和風武士刀新女主角** 在 **方案 A（2D 上限）** 與 **方案 B（Blender 4.5 雕塑蒙皮 3D 上限）** 的 **走路、武士刀三拍普攻、武士刀華麗技能（櫻吹雪・居合弧月斬）、360°/8 向轉圈檢視每一面、上斜坡打怪、繞公會屋走一整圈**，由製作人親自看片比較再最終定案！
> **本對決刻意不做跳躍與跑步**，火力 100% 集中於「最高商業規格角色細節、純武士刀普攻與技能演出、轉圈每一面顏值與場景融合度」。
> **【製作人最高命令・禁令】**：舊版橘髮女騎士（`knight_5dir.jpg`、`HEROINE_STYLE_ANCHOR.jpg`、`heroine_face_uv_ref.jpg`）及銀紋長劍已全面退件作廢，**嚴禁出現任何舊女騎士素材**！唯一指定女主角為 [ssr_katana_heroine_sheet.jpg](file:///f:/WBGAME2/docs/references/ssr_katana/ssr_katana_heroine_sheet.jpg) 與 [ssr_katana_face_uv.jpg](file:///f:/WBGAME2/docs/references/ssr_katana/ssr_katana_face_uv.jpg)，唯一武器為 **武士刀（Katana）**。

---

## 一、獨立檔案與一鍵啟動路徑

- **場景**：`scenes/char_ab_showdown.tscn`
- **主腳本**：`scripts/world/char_ab_showdown.gd`
- **一鍵啟動批處理（純 ASCII 內部命令 + CRLF）**：`試看_2D與3D角色上限對決.bat`

---

## 二、「選 1」舞台資產清單（Codex 美術圖片組＋系統工程組）

全部美術資產存於 `assets/textures/showdown/`、`assets/sprites/showdown/`；3D 模型存於 `assets/models/showdown/`。

1. **直接轉製／精細去背製作人已驗收之 6 張環境圖（來源：`docs/references/banana_pack/`，嚴禁使用已作廢的 `knight_5dir.jpg` 與 `heroine_face_uv_ref.jpg`）**：
   - `assets/textures/showdown/grass_olive.png`（由 `grass_olive.jpg` 轉存 1024×1024 四方無縫 PNG，`mipmaps/generate=true`）
   - `assets/sprites/showdown/guild_hall.png`（由 `guild_hall.jpg` 潔淨透明去背 RGBA PNG，確認屋簷煙囪與草邊無白邊雜點）
   - `assets/sprites/showdown/leaf_cluster_a.png` 與 `leaf_cluster_b.png`（由 `leaf_cluster_a/b.jpg` 潔淨去背 RGBA PNG）
   - `assets/sprites/showdown/wildflower_a.png` 與 `wildflower_b.png`（由 `wildflower_a/b.jpg` 潔淨去背 RGBA PNG）
2. **補齊舞台配套材質（依 `07` 號新增 Banana 簡潔模板產製）**：
   - `assets/textures/showdown/tree_bark_ro.png`（1024×1024 無縫 RO 手繪深棕樹皮，給 3D 彎曲樹幹用）
   - `assets/textures/showdown/cobble_plaza_ro.png`（1024×1024 無縫古樸白石磚廣場）
   - `assets/textures/showdown/stone_stair_ro.png`（1024×1024 雕刻石階與擋土牆貼圖）
3. **舞台機關實作要求（系統工程組）**：
   - **公會屋「插畫立牌＋隱形 3D 陰影與碰撞盒」**：
     - 正面呈現 `guild_hall.png` 插畫立牌（使用 `building_25d_lit.gdshader` 支援受光與屋後 `fade_alpha` 淡出）。
     - 屋後緊貼放置符合公會屋塔樓與斜屋頂形狀的隱形 3D 輪廓網格（設 `cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY`）與地基 `StaticBody3D` 自動碰撞盒，讓虛擬太陽投出真實建築長陰影、且角色走到屋前不能穿牆、走到屋後建築自動半透明！
   - **立體大樹**：用 3D 彎曲圓柱樹幹＋枝椏貼上 `tree_bark_ro.png`，上方組裝 **16～24 片**不同仰角與朝向的彎曲貼片貼上 `leaf_cluster_b.png`/`a.png`（搭配 `swaying_foliage` 微風晃動與透空斑駁樹影）。
   - **地形與石階**：包含平坦廣場、起伏草坡小土丘（`y = 0.0 ~ 1.3m`）與兩段可走 3D 石階。

---

## 三、角色方案 A（2D 上限）規格（Codex 美術圖片組：`assets/sprites/showdown/char_2d/`）

> **核心角色造型（對齊 [ssr_katana_heroine_sheet.jpg](file:///f:/WBGAME2/docs/references/ssr_katana/ssr_katana_heroine_sheet.jpg) 商業 SSR 級原畫）**：
> - 銀白漸層淡櫻紫長髮＋前劉海姬髮式兩側垂髮＋左側金櫻紅穗髮飾、紅寶石漸層琥珀雙眸；
> - 象牙白與深靛藍金雲紋滾邊和風羽織外套＋華麗紅金緞帶結腰封與金色編繩流蘇＋雙層靛藍白蕾絲百褶戰裙＋銀金護腕＋過膝暗絲襪與黑金扣長靴。
> - 角色本體採精緻 2.5D 細緻手繪線稿與漸層賽璐珞上色（嚴禁粗積木／低清糊邊），武器可由獨立 `weapon_katana_2d.png` 精準掛載於右手或與動作一體對齊不浮空，確保 **待機、走路、武士刀普攻、武士刀放技能與 8 方向轉圈** 皆達商業賣角水準！

- **5 方向朝向角度**：`d0`（正前 0°）、`d45`（前斜 45°）、`d90`（正側 90°）、`d135`（後斜 135°）、`d180`（正背 180°），左右側對稱鏡像自動補足 8 方向轉圈（金櫻髮飾與紅金腰帶花紋、刀鞘/握刀手必須前後一致無破綻）。
- **角色本體透明去背精靈序列（每張 512×512 RGBA 或統一對齊 SpriteSheet ＋ 清楚 JSON 錨點表 `assets/sprites/showdown/char_2d/rig_anchors.json`）**：
  - 每個方向至少包含：
    - `idle`（1 格以上）
    - `walk`（4～6 格流暢邁步擺臂循環，靴底穩踩基線不漂移、髮尾微動）
    - `attack`（3～4 格武士刀三拍物理剪影：收刀蓄力 → 俐落斜斬刀閃 → 收勢殘心，1:1 比例）
    - `skill`（4～6 格「櫻吹雪・居合弧月斬」放技能動作：壓低重心居合起手 → 華麗大弧旋轉拔刀斬 → 振刀收鞘英姿，搭配 Gemini 特效刀光）
  - `rig_anchors.json` 記錄每一方向每一格的右手手心錨點座標 `(hand_x, hand_y)` 與刀身角度 `weapon_deg`，確保絕不浮空脫手或出現雙把刀重影。
- **唯一武器掛點圖（512×512 RGBA 乾淨去背，僅保留武士刀！）**：
  - 由 [weapons_sword_katana_ref.jpg](file:///f:/WBGAME2/docs/references/banana_pack/weapons_sword_katana_ref.jpg) 右側武士刀或對齊原畫精切潔淨去背為 `weapon_katana_2d.png`（微彎亮銀刀刃＋彫金圓鍔＋緋紅菱格纏柄），**不使用銀紋長劍**。

---

## 四、角色方案 B（3D 上限）規格（Codex 系統工程組呼叫 Blender 4.5：`assets/models/showdown/`、`assets/textures/showdown/char_3d/`）

> **嚴禁用 Godot 程式碼拼方塊／圓球充數！** 本機已安裝 **`C:\Program Files\Blender Foundation\Blender 4.5\blender.exe`**，系統工程組必須以 Blender 4.5 Python 自動化腳本建立真正商業 SSR 級細分平滑網格、立體 Layered 衣服與髮片、完整 UV 展開、手繪貼圖與完整骨骼權重匯出 `.glb`：

1. **商業級 3D UV 貼圖（`assets/textures/showdown/char_3d/`）**：
   - `heroine_face.png`（1024×1024 或 512×512 RGBA/RGB）：請直接對齊並轉存自總調度新核准之 [ssr_katana_face_uv.jpg](file:///f:/WBGAME2/docs/references/ssr_katana/ssr_katana_face_uv.jpg)（紅寶石琥珀眼眸＋銀紫細眉＋平光暖膚），精準對齊 Blender 頭部正面 UV（無頭髮遮擋、無鼻影）。
   - `heroine_outfit.png`（1024×1024 以上）：完整對齊 [ssr_katana_heroine_sheet.jpg](file:///f:/WBGAME2/docs/references/ssr_katana/ssr_katana_heroine_sheet.jpg) 的銀白淡紫長髮漸層、金櫻花髮飾＋紅絲穗、象牙白＋深靛藍金雲紋和風羽織、紅金織錦腰封＋背後大蝴蝶結＋金編繩流蘇、白蕾絲滾邊多褶戰裙、銀金護腕、透黑過膝襪與金扣長靴細節！
2. **Blender 4.5 雕塑蒙皮 3D 模型與動畫（`assets/models/showdown/`）**：
   - `heroine_3d.glb`：對齊原畫精緻修長二次元劍姬比例（平滑細分臉部＋前中後多片式立體分縷銀白漸層長髮＋金櫻髮飾＋分層和風寬袖羽織＋背後立體紅金緞帶結＋多褶蕾絲百褶裙＋修長美腿與金扣長靴），內含完整 `Armature` 骨骼與 4 段流暢動畫：
     - `Idle`（柔美持刀微呼吸）
     - `Walk`（自然步態擺臂、長髮與羽織微擺）
     - `Attack`（武士刀三拍物理揮砍剪影：蓄力斜抬 → 俐落斜斬 → 收刀，1:1 比例不扭曲）
     - `Skill`（**「櫻吹雪・居合弧月斬」**：居合下腰蓄勢 → 360° 旋身大弧橫掃斬擊 → 華麗振刀收式，觸發 Gemini `katana_skill_vfx.gdshader` 弧月刀光與櫻瓣爆發！）
   - `weapon_katana_3d.glb`：精雕 3D 弧形銀刃武士刀＋立體彫金圓鍔＋緋紅纏柄，掛載於 `BoneAttachment3D`（`WeaponHand.R`）。**不生成亦不掛載銀紋長劍**。

---

## 五、Gemini 動作與技能特效組 Shader 鎖死契約（白名單：`assets/shaders/showdown/`，5 支成品級 Shader）

1. **`assets/shaders/showdown/anime_3d_char.gdshader`**（`shader_type spatial; render_mode cull_back;`）
   - 保留既有 Uniform（向下相容不破預設）：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);`
     - `uniform vec3 shadow_tint : source_color = vec3(0.46, 0.45, 0.56);`
     - `uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;`
     - `uniform bool is_face = false;`
   - **成品級質感升級 Uniform（可搭配材質球按部位設定 `material_mode`）**：
     - `uniform sampler2D detail_normal_tex : hint_normal, filter_linear_mipmap, repeat_enable;`
     - `uniform float fabric_weave_strength : hint_range(0.0, 1.0) = 0.28;`（織布細緻紋理）
     - `uniform float weathering_strength : hint_range(0.0, 1.0) = 0.24;`（裙擺／皮革戰靴邊緣微做舊磨損層次與細微灰塵感）
     - `uniform float metallic_gold_boost : hint_range(0.0, 2.0) = 0.85;`（金雲紋刺繡、金鍔與金屬扣件高光）
     - `uniform float hair_angel_ring : hint_range(0.0, 1.5) = 0.55;`（銀白淡紫長髮絲質各向異性天使環高光）
     - `uniform float ao_crevice_strength : hint_range(0.0, 1.0) = 0.30;`（摺痕與衣領層次微縫陰影）
     - `uniform float detail_uv_scale : hint_range(1.0, 64.0) = 16.0;`
     - `uniform int material_mode : hint_range(0, 3) = 0;`（`0`=和風布料＋做舊皮革＋金飾自動分區質感、`1`=臉部/肌膚柔順暖粉次表面散射、`2`=長髮絲質天使光環、`3`=拉絲精鋼武士刀刃與彫金圓鍔；並與 `is_face = true` 相容、`1/PI` 方向光校準不泛白、接收建築陰影 `ATTENUATION`）
2. **`assets/shaders/showdown/char_2d_commercial.gdshader`**（**新增**：HD-2D 商業成品級精靈光影 Shader，`shader_type spatial; render_mode cull_disabled, depth_draw_opaque;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;`
     - `uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;`
     - `uniform vec3 shadow_tint : source_color = vec3(0.45, 0.44, 0.56);`
     - `uniform float fabric_grain_strength : hint_range(0.0, 1.0) = 0.22;`（布料細紋粒子質感）
     - `uniform float weathering_strength : hint_range(0.0, 1.0) = 0.22;`（裙擺與長靴微做舊層次）
     - `uniform float rim_strength : hint_range(0.0, 1.5) = 0.42;`（隨太陽方向變化之角色輪廓逆光金邊）
     - `uniform float metallic_sheen : hint_range(0.0, 2.0) = 0.85;`（刀身精鋼反光＋金雲紋刺繡隨轉角／揮砍閃耀動態光澤）
     - `uniform float relief_strength : hint_range(0.0, 1.5) = 0.35;`（由貼圖明暗推導立體浮雕法線，讓 2D 人物在轉圈與陰影掃過時呈現真正 2.5D 立體受光）
   - 效果：徹底消除「平面剪紙貼進 3D 場景」的廉價感，2D 方案一樣接收公會屋長陰影 `ATTENUATION` 並帶精緻布紋、做舊質感、輪廓逆光與金屬刀鋒反光（禁止使用 `depth_write_disabled`）。
3. **`assets/shaders/showdown/outline_ro_fine.gdshader`**（`shader_type spatial; render_mode cull_front, unshaded;`）
   - Uniforms：
     - `uniform vec4 outline_color : source_color = vec4(0.29, 0.21, 0.18, 1.0);`
     - `uniform float outline_width : hint_range(0.0, 0.05) = 0.008;`
   - 效果：專為精細 3D 角色與武士刀設計的暖褐 `#4A352E` 細緻外框，遠近不糊。
4. **`assets/shaders/showdown/building_25d_lit.gdshader`**（`shader_type spatial; render_mode cull_disabled, depth_draw_opaque;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;`
     - `uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;`
     - `uniform float fade_alpha : hint_range(0.0, 1.0) = 1.0;`
     - `uniform vec3 shadow_tint : source_color = vec3(0.44, 0.46, 0.56);`
   - 效果：讓插畫級公會屋 2D 立牌以透明裁切接收柔光與環境光影，並支援角色走到屋後時 Bayer 抖動平滑半透明淡出！
5. **`assets/shaders/showdown/katana_skill_vfx.gdshader`**（`shader_type spatial; render_mode unshaded, cull_disabled, blend_add, depth_draw_never;`）
   - Uniforms：
     - `uniform vec4 slash_color : source_color = vec4(1.0, 0.35, 0.58, 1.0);`
     - `uniform vec4 core_color : source_color = vec4(1.0, 0.94, 0.86, 1.0);`
     - `uniform float progress : hint_range(0.0, 1.0) = 0.0;`
     - `uniform float intensity : hint_range(0.0, 4.0) = 2.2;`
     - `uniform float noise_scale : hint_range(1.0, 32.0) = 8.0;`
   - 效果：專為「櫻吹雪・居合弧月斬」打造的商業級能量弧月斬擊刀光，支援 `progress`（0→1）推進流光消散、亮白核心刀鋒＋櫻緋外暈，讓 2D 與 3D 方案施放武士刀技能時皆有震撼張力。

---

## 六、對決展示操作與 `-- --verify-showdown-ab` 自動驗收契約

- **現場操作按鍵**：
  - `[T]`：開啟／暫停「2D 與 3D 雙角色同步 360° 原地轉圈」看清每一面
  - `[Q]` / `[E]`：手動每次轉 `45°` 仔細定格比較每個朝向（HUD 顯示當前角度）
  - `[1]`：同步切換走路（Walk）↔ 待機（Idle）
  - `[2]` 或 滑鼠左鍵：同步觸發**武士刀三拍普攻（Attack）**
  - `[3]` 或 `[R]`：同步觸發**武士刀技能「櫻吹雪・居合弧月斬」（Skill＋Sakura 弧月刀光特效）**
  - `[Tab]`：切換由滑鼠右鍵親自帶「2D 角色」或「3D 角色」走上石階／草坡／公會屋背後
  - `[L]`：切換虛擬太陽角度，現場檢視公會屋隱形 3D 投影盒投出的長陰影
  - `滑鼠滾輪`：自由拉近特寫檢視五官、金紋衣飾與 3D 樹葉細節
- **必跑三關卡與 6 張自動截圖（`-- --verify-showdown-ab`）**：
  - 輸出至 `.godot/verify_showdown_ab/`，退出碼 0 且 0 錯誤 / 0 ObjectDB 洩漏，並印出 `VERIFY_SHOWDOWN_AB_OK`：
    1. `ab_01_stage_overview.png`（全景：Banana 公會屋＋隱形長陰影＋3D 樹幹貼葉叢大樹＋SSR 武士刀劍姬 2D 與 3D 並排）
    2. `ab_02_walk_closeup.png`（拉近特寫：2D 與 3D SSR 劍姬走路步態與衣髮細節對比）
    3. `ab_03_katana_attack_and_skill.png`（武士刀技能與三拍斬擊對決特寫：呈現 Sakura 弧月斬刀光與英氣動作剪影）
    4. `ab_04_turnaround_strip.png`（關鍵 5 朝向拼圖：上排 2D vs 下排 3D 同步展示 `0° / 45° / 90° / 135° / 180°` 每一面！）
    5. `ab_05_sun_shadow_sweep.png`（切換太陽後公會屋隱形 3D 長陰影掃過地面與雙角色）
    6. `ab_06_behind_guild_fade.png`（角色走到公會屋後方，建築自動半透明淡出且碰撞擋牆實測）

---

## 七、商業成品級品質紅線、5 段式 MP4 錄影腳本與總調度退件門檻

### 1. 商業成品級紅線與 Lookdev 檢核清單（未過直接退回重做！）
- **全權審查標準**：2D（方案 A）與 3D（方案 B）一律視為「**準備正式賣給玩家的 SSR 級商業成品角色**」。交付前各組必須在 `1280×720` 下逐格特寫自檢；凡出現 **任何殘留舊橘髮女騎士／非武士刀武器、人物呈現無光影扁平貼片／塑膠積木感、2D 五官閃跳／武器浮空脫手／背景殘白邊、3D 塑膠積木臉／多邊形稜角穿模、或公會屋立牌去背毛邊**，總調度將**直接退件重做**！
- **商業成品級質感 Lookdev 檢核清單（製作人硬標準，A 與 B 皆須達標）**：
  1. **貼圖與做舊微紋理**：`heroine_outfit.png`（建議 2048×2048，至少 1024×1024）與 2D 精靈序列必須畫出細緻和風絹布織紋、裙擺與黑金扣長靴皮革邊緣的**微做舊磨損質感（Weathering/Patina）**、金線刺繡反光與武士刀拉絲鋼紋，**嚴禁出現平板純色塊填充**。
  2. **場景後處理與環境光氛圍（`char_ab_showdown.tscn` `WorldEnvironment`）**：必須啟用 ACES Filmic 色調映射、細緻金黃陽光微光（Bloom / `glow_enabled = true`）、細緻 SSAO／腳底接觸陰影、柔和暖色環境補光，以及空中緩緩飄落的光點／花粉櫻塵氛圍。
  3. **動作手感與戰鬥回饋特效（Juice）**：走路／上石階時帶微塵腳步粒子；武士刀三拍普攻帶俐落銀白揮砍殘影（Slash Trail）；施放武士刀技能「櫻吹雪・居合弧月斬」時具刀鐔蓄力閃光＋`katana_skill_vfx.gdshader` 弧月刀光波＋`GPUParticles3D` 櫻花花瓣飄散爆發，命中史萊姆帶 45ms 頓幀（Hit-stop）、受擊閃白與輕微鏡頭震動（零血腥）。
- **製作人公會屋實裝鐵律**：必須把 `docs/references/banana_pack/guild_hall.jpg` 潔淨去背成 `guild_hall.png` 放進 3D 場景舞台，並配合隱形 3D 陰影輪廓盒與自動地基碰撞體＋屋後淡出。

### 2. 全程 30fps `1280×720` H.264 MP4 錄影契約（`-- --record-showdown-ab` ＋ `ffmpeg`）
系統工程組需在 `char_ab_showdown.gd` 內建自動化演出模式（支援 `-- --record-showdown-ab` 搭配 Godot `--write-movie <avi> --fixed-fps 30` 錄製並透過本機 `ffmpeg` 轉出 `showdown_ab_commercial_demo.mp4`），全程約 **30～36 秒**，依序精準演出 5 個鏡頭段落（右上角乾淨小標顯示目前段落與狀態）：
1. **段落 1（0–6 秒）｜「選 1」公會屋全景 ＋ 虛擬太陽長陰影轉動**：展示製作人 `guild_hall.png` 融入 3D 草坡、3D 樹幹貼 Banana 葉叢大樹，並即時旋轉虛擬太陽讓公會屋隱形 3D 長陰影掃過地面與 SSR 劍姬雙角。
2. **段落 2（6–14 秒）｜2D（左）vs 3D（右）特寫 360° 轉圈檢視每一面**：攝影機拉近特寫，SSR 劍姬 2D 與 3D 並排同步轉完 360°（每 45° 略停 0.4 秒並顯示角度 `0°~315°`），展現銀白淡紫長髮、羽織金雲紋、背後紅金大緞帶結與長靴等每一面商業細節。
3. **段落 3（14–22 秒）｜走路 ＋ 武士刀普攻三拍 ＋ 武士刀放技能對決**：兩角色同步演出流暢「走路（無跳無跑）」→「武士刀三拍普攻斬擊」→「**武士刀技能『櫻吹雪・居合弧月斬』**（展現 `katana_skill_vfx.gdshader` 櫻紅弧月刀光與華麗收刀）」。
4. **段落 4（22–29 秒）｜走上 3D 斜坡／石階用武士刀打怪**：2D 與 3D 角色沿 3D 石階走上起伏草坡高台，以武士刀普攻與技能斬擊坡道測試史萊姆（顯示扣血數字、受擊閃白與擊退反應，無血腥噴濺）。
5. **段落 5（29–36 秒）｜人物繞著製作人的「公會屋」走一整圈**：從公會屋正面出發 → 沿地基碰撞邊界平順繞右側 → **走進公會屋後方觸發建築自動半透明淡出（角色清晰可見）** → 繞左側回到正面踏入建築長陰影！
- **轉壓指令**：
  ```powershell
  ffmpeg -y -i <movie.avi> -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart <output/showdown_ab_commercial_demo.mp4>
  ```
- 交件前必須以 `ffprobe` 確認解像度 `1280×720`、時長約 30–36 秒、可正常播放，且實際抽取／讀取關鍵幀確認無破圖黑屏。
