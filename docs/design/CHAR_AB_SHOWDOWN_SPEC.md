# CHAR_AB_SHOWDOWN_SPEC — 2D 上限 (A) vs 3D 上限 (B) 實機對決與「選 1」舞台契約書

> **目標**：在同一張採用「**選 1 固定視角＋插畫建築配隱形 3D 陰影碰撞＋3D 樹幹貼 2D 葉叢＋自然橄欖綠起伏草坡與石階**」的精緻實機舞台上，並排展示 **角色方案 A（2D 上限）** 與 **角色方案 B（Blender 4.5 雕塑蒙皮 3D 上限）** 的 **走路、三拍揮砍攻擊、銀劍↔武士刀即時換裝、360°/8 向轉圈檢視每一面**，由製作人親自玩過看過再最終定案！
> **本對決刻意不做跳躍與跑步**，火力 100% 集中於「走路、攻擊、換武士刀、轉圈每一面顏值與融合度」。

---

## 一、獨立檔案與一鍵啟動路徑

- **場景**：`scenes/char_ab_showdown.tscn`
- **主腳本**：`scripts/world/char_ab_showdown.gd`
- **一鍵啟動批處理（純 ASCII 內部命令 + CRLF）**：`試看_2D與3D角色上限對決.bat`

---

## 二、「選 1」舞台資產清單（Codex 美術圖片組＋系統工程組）

全部美術資產存於 `assets/textures/showdown/`、`assets/sprites/showdown/`；3D 模型存於 `assets/models/showdown/`。

1. **直接轉製／精細去背製作人已驗收之 7 張 Banana 精品圖（來源：`docs/references/banana_pack/`）**：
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

> **原則**：對齊 `docs/references/banana_pack/knight_5dir.jpg` 與 `RO_BANANA_SPRITE_ANCHOR.jpg` 畫風（柔細深褐線條、3.2～3.4 頭身、銀藍騎士裙甲＋蜂蜜金長髮），但**角色本體空手（不畫死手中武器）**，由程式依角度與動作影格將獨立武器貼圖精準掛在右手上，確保按 `[K]` 切換銀劍 ↔ 武士刀在 **待機、走路、攻擊與 8 方向轉圈** 皆完美成立！

- **5 方向朝向角度**：`d0`（正前 0°）、`d45`（前斜 45°）、`d90`（正側 90°）、`d135`（後斜 135°）、`d180`（正背 180°），左右側對稱鏡像自動補足 8 方向轉圈。
- **角色本體透明去背精靈序列（每張 512×512 RGBA 或統一對齊 SpriteSheet ＋ 清楚 JSON 錨點表 `assets/sprites/showdown/char_2d/rig_anchors.json`）**：
  - 至少包含每個方向：`idle`（1 格）、`walk`（4 格清晰邁步擺臂循環，靴底穩踩基線不漂移）、`attack`（3 格三拍物理剪影：蓄力抬手 → 斜斬發力＋揮砍殘影 → 收勢）。
  - `rig_anchors.json` 記錄每一方向每一格的右手手心錨點座標 `(hand_x, hand_y)` 與武器角度 `weapon_deg`（或採雙層「空手軀幹＋動態擺動手臂零件」混合提升動作流暢度，確保不浮空、握柄正確）。
- **獨立武器掛點圖（512×512 RGBA 乾淨去背）**：
  - 請直接由總調度提供之商業原圖 [weapons_sword_katana_ref.jpg](file:///f:/WBGAME2/docs/references/banana_pack/weapons_sword_katana_ref.jpg) 精細裁切並做乾淨 RGBA 透明去背（無任何白邊殘渣）產出：
    - `weapon_sword_2d.png`（左把：銀藍金護手符文長劍）
    - `weapon_katana_2d.png`（右把：微彎亮銀刀身＋金鍔＋緋紅纏柄日本武士刀）

---

## 四、角色方案 B（3D 上限）規格（Codex 系統工程組呼叫 Blender 4.5：`assets/models/showdown/`、`assets/textures/showdown/char_3d/`）

> **嚴禁用 Godot 程式碼拼方塊／圓球充數！** 本機已安裝 **`C:\Program Files\Blender Foundation\Blender 4.5\blender.exe`**，系統工程組必須以 Blender 4.5 Python 自動化腳本建立真正的細分平滑網格、UV 展開、手繪貼圖與完整骨骼權重匯出 `.glb`：

1. **手繪 3D UV 貼圖（`assets/textures/showdown/char_3d/`）**：
   - `heroine_face.png`（512×512 RGBA/RGB）：請直接對齊並精製轉存自總調度審核通過之商業級平光對稱臉部原圖 [heroine_face_uv_ref.jpg](file:///f:/WBGAME2/docs/references/banana_pack/heroine_face_uv_ref.jpg)，確保對齊 Blender 頭部正面 UV（無頭髮遮擋、無鼻影）。
   - `heroine_outfit.png`（1024×1024）：銀藍鎧甲紋飾、胸甲鑲邊、腰帶扣、百褶藍裙與白蕾絲裙擺、棕銀戰靴細節、蜂蜜金長髮漸層絲紋（對齊 `knight_5dir.jpg` 與 `HEROINE_STYLE_ANCHOR.jpg` 商業精緻質感）。
2. **Blender 4.5 雕塑蒙皮 3D 模型與動畫（`assets/models/showdown/`）**：
   - `heroine_3d.glb`：約 **3.3 頭身** 修長可愛 Q 版二次元女騎士（平滑細分頭部＋立體多片式飄逸長髮與瀏海＋收腰胸甲＋立體多褶百褶裙＋修長雙腿與戰靴），內含 `Armature` 骨骼（`Root/Pelvis/Spine/Chest/Neck/Head/Hair/UpperArm.L/R/Forearm.L/R/Hand.L/R/WeaponHand.R/Thigh.L/R/Shin.L/R/Foot.L/R`）與 3 段流暢循環／觸發動畫：`Idle`、`Walk`（自然步態擺臂與微裙擺）、`Attack`（三拍蓄力斜斬與收刀，1:1 比例不誇張拉扯）。
   - `weapon_sword_3d.glb`（精雕 3D 銀紋騎士長劍）與 `weapon_katana_3d.glb`（精雕 3D 弧形刀刃武士刀＋金鍔＋緋紅束柄），在 `char_ab_showdown.gd` 掛載於 `BoneAttachment3D`（`WeaponHand.R`），按 `[K]` 即時換武士刀！

---

## 五、Gemini 動作與技能特效組 Shader 鎖死契約（白名單：`assets/shaders/showdown/`）

1. **`assets/shaders/showdown/anime_3d_char.gdshader`**（`shader_type spatial; render_mode cull_back;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);`
     - `uniform vec3 shadow_tint : source_color = vec3(0.46, 0.45, 0.56);`
     - `uniform float rim_strength : hint_range(0.0, 1.0) = 0.22;`
     - `uniform bool is_face = false;`
   - 效果：二次元乾淨賽璐珞分層著色；`is_face = true` 時平滑臉部法線讓臉蛋永遠甜美乾淨（無鼻子醜陋黑陰影），同時正確接收外部建築太陽陰影 `ATTENUATION`！
2. **`assets/shaders/showdown/outline_ro_fine.gdshader`**（`shader_type spatial; render_mode cull_front, unshaded;`）
   - Uniforms：
     - `uniform vec4 outline_color : source_color = vec4(0.29, 0.21, 0.18, 1.0);`
     - `uniform float outline_width : hint_range(0.0, 0.05) = 0.008;`
   - 效果：專為精細 3D 角色與武器設計的暖褐 `#4A352E` 細緻外框，遠近不糊。
3. **`assets/shaders/showdown/building_25d_lit.gdshader`**（`shader_type spatial; render_mode cull_disabled, depth_draw_opaque;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;`
     - `uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;`
     - `uniform float fade_alpha : hint_range(0.0, 1.0) = 1.0;`
     - `uniform vec3 shadow_tint : source_color = vec3(0.44, 0.46, 0.56);`
   - 效果：讓插畫級公會屋 2D 立牌以透明裁切接收柔光與環境光影，並支援角色走到屋後時 Bayer 抖動平滑半透明淡出！

---

## 六、對決展示操作與 `-- --verify-showdown-ab` 自動驗收契約

- **現場操作按鍵**：
  - `[T]`：開啟／暫停「2D 與 3D 雙角色同步 360° 原地轉圈」看清每一面
  - `[Q]` / `[E]`：手動每次轉 `45°` 仔細定格比較每個朝向（HUD 顯示當前角度）
  - `[1]`：同步切換走路（Walk）↔ 待機（Idle）
  - `[2]` 或 滑鼠左鍵：同步觸發三拍攻擊（Attack＋刀光）
  - `[K]`：同步切換武器：**銀紋長劍 ↔ 武士刀**
  - `[Tab]`：切換由滑鼠右鍵親自帶「2D 角色」或「3D 角色」走上石階／草坡／公會屋背後
  - `[L]`：切換虛擬太陽角度，現場檢視公會屋隱形 3D 投影盒投出的長陰影
  - `滑鼠滾輪`：自由拉近特寫檢視五官、衣紋與 3D 樹葉細節
- **必跑三關卡與 6 張自動截圖（`-- --verify-showdown-ab`）**：
  - 輸出至 `.godot/verify_showdown_ab/`，退出碼 0 且 0 錯誤 / 0 ObjectDB 洩漏，並印出 `VERIFY_SHOWDOWN_AB_OK`：
    1. `ab_01_stage_overview.png`（全景：Banana 公會屋＋隱形長陰影＋3D 樹幹貼葉叢大樹＋2D 與 3D 雙角並排）
    2. `ab_02_walk_closeup.png`（拉近特寫：2D 與 3D 走路步態對比）
    3. `ab_03_attack_katana.png`（切換**武士刀**後雙角色同步攻擊揮砍特寫）
    4. `ab_04_turnaround_strip.png`（關鍵 5 朝向拼圖：上排 2D vs 下排 3D 同步展示 `0° / 45° / 90° / 135° / 180°` 每一面！）
    5. `ab_05_sun_shadow_sweep.png`（切換太陽後公會屋隱形 3D 長陰影掃過地面與雙角色）
    6. `ab_06_behind_guild_fade.png`（角色走到公會屋後方，建築自動半透明淡出且碰撞擋牆實測）

---

## 七、商業成品級品質紅線、5 段式 MP4 錄影腳本與總調度退件門檻

### 1. 商業成品級紅線（未過直接退回重做！）
- **全權審查標準**：2D（方案 A）與 3D（方案 B）一律視為「**準備正式賣給玩家的商業級成品角色**」。交付前各組必須在 `1280×720` 下逐格特寫自檢；凡出現 **2D 五官閃跳／武器浮空脫手／背景殘白邊、3D 塑膠積木臉／多邊形稜角穿模、或公會屋立牌去背毛邊**，總調度將**直接退件重做**！
- **製作人公會屋實裝鐵律**：必須把 `docs/references/banana_pack/guild_hall.jpg` 潔淨去背成 `guild_hall.png` 放進 3D 場景舞台，並配合隱形 3D 陰影輪廓盒與自動地基碰撞體＋屋後淡出。

### 2. 全程 30fps `1280×720` H.264 MP4 錄影契約（`-- --record-showdown-ab` ＋ `ffmpeg`）
系統工程組需在 `char_ab_showdown.gd` 內建自動化演出模式（例如支援 `-- --record-showdown-ab` 搭配 Godot `--write-movie <avi> --fixed-fps 30` 錄製並透過本機 `ffmpeg` 轉出 `showdown_ab_commercial_demo.mp4`），全程約 **30～36 秒**，依序精準演出 5 個鏡頭段落（右上角乾淨小標顯示目前段落與武器）：
1. **段落 1（0–6 秒）｜「選 1」公會屋全景 ＋ 虛擬太陽長陰影轉動**：展示製作人 `guild_hall.png` 融入 3D 草坡、3D 樹幹貼 Banana 葉叢大樹，並即時旋轉虛擬太陽讓公會屋隱形 3D 長陰影掃過地面與雙角。
2. **段落 2（6–14 秒）｜2D（左）vs 3D（右）特寫 360° 轉圈檢視每一面**：攝影機拉近，兩角色並排同步轉完 360°（每 45° 略停 0.4 秒並顯示角度 `0°~315°`），讓每一面細節一覽無遺。
3. **段落 3（14–21 秒）｜走路 ＋ 銀劍與武士刀三拍攻擊對決**：兩角色同步演出流暢「走路」→「銀劍三拍揮砍」→ 一鍵切換成「**武士刀**」再打一輪三拍揮砍與俐落刀光。
4. **段落 4（21–28 秒）｜走上 3D 斜坡／石階打怪**：2D 與 3D 角色依序沿 3D 石階走上起伏草坡高台，揮劍／武士刀攻擊下方草地測試史萊姆（顯示扣血＋受擊反應）。
5. **段落 5（28–36 秒）｜人物繞著製作人的「公會屋」走一整圈**：從公會屋正面出發 → 沿地基碰撞邊界平順繞右側 → **走進公會屋後方觸發建築自動半透明淡出（角色清晰可見）** → 繞左側回到正面踏入建築長陰影！
- **轉壓指令**：
  ```powershell
  ffmpeg -y -i <movie.avi> -c:v libx264 -pix_fmt yuv420p -crf 18 -movflags +faststart <output/showdown_ab_commercial_demo.mp4>
  ```
- 交件前必須以 `ffprobe` 確認解像度 `1280×720`、時長約 30–36 秒、可正常播放，且實際抽取／讀取關鍵幀確認無破圖黑屏。
