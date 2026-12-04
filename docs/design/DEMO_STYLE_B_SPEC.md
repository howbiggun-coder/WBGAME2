# DEMO-STYLE-B 跨組鎖死介面契約書（日系繪本高精細樣板間 ＋ 寫實音效首發）

> **目的**：製作極小獨立實機 Demo（`scenes/visual_demo_b.tscn`），讓製作人親眼、親手、親耳驗證 **「版本 B 日系繪本高精細場景 ＋ 最左側 Q 版精細手繪女騎士 ＋ RO 建築柔和長陰影 ＋ 起伏山坡與可走石階 ＋ 立體搖曳花草樹林 ＋ 寫實自然音效」**。
> **嚴禁越權**：各專職組 100% 嚴守 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md) 目錄白名單，透過本契約鎖死檔名與 Shader Uniform 無縫對接，並在各自獨立分支 / `git worktree` 開發。

---

## 一、官方視覺與音效基準

- **場景／建築／光影標竿**：[STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg)（三層哥德石砌鐘樓工坊、多層苔石露台與石階、溫暖金光斜射與柔和建築陰影、層次分明的松樹／花樹／橡樹與盛開野花叢）。
- **人物造型與比例標竿**：[HEROINE_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/HEROINE_STYLE_ANCHOR.jpg) **最左側角色**（2.5～3 頭身精細手繪銀藍女騎士、橘色高馬尾、羽翼天使光環頭飾、赤紅短披風、符文銀劍、細緻 `#2A1F2D` 手繪線條與衣褶飾邊）。
- **虛擬太陽建築陰影標竿**：[RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)（單一虛擬太陽主光源投出清楚柔和的建築長陰影在石磚地面上，角色走進陰影區時身體與地面同步受影）。
- **寫實自然音效標竿（`ADR-009`）**：狼＝真實狼嚎與低吼、鳥＝林間真實鳥鳴與微風葉響、石階／草地＝寫實腳步聲、揮劍＝寫實金屬破風聲；**採多版候選 `.wav`/`.ogg` 試聽清單，由製作人親自挑選**。

---

## 二、獨立檔案路徑鎖定

- **場景**：`scenes/visual_demo_b.tscn`
- **主腳本**：`scripts/world/visual_demo_b.gd`
- **一鍵啟動檔（根目錄，純 ASCII + CRLF）**：`試看_風格B樣板間.bat`（或同時保留純 ASCII 啟動批處理；若檔名含中文，內部命令僅用純 ASCII 路徑參數與 `--path "%CD%" res://scenes/visual_demo_b.tscn`）

---

## 三、Codex 美術圖片組產出清單（白名單：`assets/textures/demo_b/`、`assets/sprites/demo_b/`）

> **Google Nano Banana 生圖管道優先順序（省 Token＋高畫質鐵律）**：
> 1. **優先 1（最省 Token — 官方 API / CLI）**：檢查本機是否已設定 `GEMINI_API_KEY` 並安裝 `gemini-api` CLI（官方預設生圖模型即 **`gemini-nano-banana-2.1`**，支援 `-i <參考圖>`）或 `google-genai` SDK；目前檢查本機尚未設定 `GEMINI_API_KEY`（若製作人後續設定完成即可切換）。
> 2. **優先 2（製作人已開好網頁）**：透過 Codex 內建 Chrome 工具直接操作製作人已開好的 Google Banana 網頁輸入提示詞與附上參考圖生成原圖，下載後轉存乾淨 PNG（若遇登入、驗證碼或權限阻擋，立即停手回報，**嚴禁繞過**）。
> 3. **備援 3**：若網頁暫時無法操作或逾時，可回退使用 Codex 內建 ImageGen 確保樣板間如期交件，並在 `FROM_CODEX.md` 註明每張圖實際使用的模型與管道。
>
> **硬性品質規範**：全部必須為乾淨 `.png`，嚴禁任何文字、字母、數字、HUD 或水印；透空精靈圖必須為乾淨 RGBA 去背（Alpha 背景為 `0`），不可殘留白邊或灰格。

### 1. 無縫材質貼圖（`assets/textures/demo_b/`，1024×1024 PNG，四方無縫，`.import` 設 `mipmaps/generate=true`）
- `grass_storybook.png`：手繪日系繪本感嫩綠至暖黃綠草地（帶細微草葉筆觸，無長影子、無暗角）
- `cobble_storybook.png`：繪本石砌廣場石磚（柔和暖灰與淺苔點綴，四方無縫）
- `dirt_storybook.png`：繪本暖黃土徑小道（無縫自然紋理）
- `stone_wall_carved.png`：哥德建築與擋土牆專用雕刻石磚（含浮雕線條與柔和風化）
- `slate_roof_tiles.png`：哥德尖塔專用藍灰石板屋瓦（手繪魚鱗／矩形瓦片線條）
- `timber_gallery.png`：二樓半木構陽台與木框牆面（手繪深暖棕木紋與橫樑修飾）

### 2. 建築細節貼圖（`assets/textures/demo_b/`，512×512 PNG）
- `gothic_window_glow.png`：暖黃透光彩繪哥德拱窗（適合夜間／黃昏自發光點綴）
- `clock_face_relief.png`：512×512 RGBA 透空雕花金色羅馬鐘面紋飾（嚴禁亂碼文字，僅刻度與指針裝飾）

### 3. 立體植栽透空精靈（`assets/sprites/demo_b/`，512×512 RGBA 乾淨去背 PNG）
- `tree_pine.png`：手繪日系繪本高大針葉松樹（深淺層次葉簇與樹幹）
- `tree_blossom.png`：手繪粉白盛開花樹（層次分明花團與褐枝）
- `tree_golden_oak.png`：手繪暖陽金綠橡樹（斑駁光感葉叢與粗壯樹幹）
- `foliage_wildflowers.png`：立體成簇野花（白、粉、藍黃小花與葉片，底緣貼地）
- `foliage_grass_tuft.png`：細膩手繪高草／蕨類叢（插片用，底緣貼地）
- `foliage_ivy_bush.png`：垂墜常春藤／盛開花灌木叢

### 4. 製作人親選女騎士精靈（`assets/sprites/demo_b/`，512×512 RGBA 乾淨去背 PNG）
> **必看錨點**：100% 還原 [HEROINE_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/HEROINE_STYLE_ANCHOR.jpg) **最左側（左數第 1 位）** 2.5～3 頭身銀藍女騎士（橘色側馬尾、羽翼天使光環頭飾、銀藍鎧甲＋百褶藍白蕾絲邊短裙、雙扣棕長靴、赤紅披風、銀紋符文長劍、柔和雙腳接觸地面站姿）。
- `heroine_front.png`：正面朝右前方 45° 清晰立繪精靈
- `heroine_back.png`：背面／斜後方清晰立繪精靈（保留馬尾、天使光環、赤紅披風與劍鞘細節）

---

## 四、Gemini 動作與技能特效組 Shader 契約（白名單：`assets/shaders/demo_b/`）

> **嚴格 Uniform 鎖定**：以下 Shader 名稱、檔案路徑與 Uniform 變數名、型別、預設值必須 100% 一致，以確保與系統組場景無縫接合。

1. **`assets/shaders/demo_b/storybook_terrain.gdshader`**（`shader_type spatial; render_mode cull_back;`）
   - Uniforms：
     - `uniform sampler2D grass_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform sampler2D cobble_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform sampler2D dirt_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform float tile_scale = 0.22;`
     - `uniform vec3 shadow_tint : source_color = vec3(0.40, 0.44, 0.56);`
   - 效果要求：依頂點色或世界座標柔和混合草地／土徑／石磚（支援起伏高度與擋土牆邊緣過渡），並在 `light()` 中**強力保留 `ATTENUATION` 建築／樹木柔和長陰影對比**（不得洗白！陰影處呈現通透冷紫陰影色，受光面呈現暖陽繪本色）。
2. **`assets/shaders/demo_b/storybook_building.gdshader`**（`shader_type spatial; render_mode cull_back;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;`
     - `uniform vec2 uv_scale = vec2(1.0, 1.0);`
     - `uniform vec4 tint_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);`
     - `uniform float emission_strength : hint_range(0.0, 4.0) = 0.0;`
     - `uniform vec4 emission_color : source_color = vec4(1.0, 0.82, 0.45, 1.0);`
   - 效果要求：支援 3D 建築受光／投影／環境遮蔽，且暖黃窗格可透過 `emission_strength` 發光。
3. **`assets/shaders/demo_b/swaying_foliage.gdshader`**（`shader_type spatial; render_mode cull_disabled, depth_draw_opaque;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;`
     - `uniform float wind_strength = 0.08;`
     - `uniform float wind_speed = 1.8;`
     - `uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;`
   - 效果要求：頂部依 `UV.y`（`1.0 - UV.y`）隨風輕輕擺動、底部根部不動；`ALPHA = tex.a; ALPHA_SCISSOR_THRESHOLD = alpha_cutout;` 確保**每一棵透空手繪樹冠都能投出真實斑駁樹影**！
4. **`assets/shaders/demo_b/heroine_25d_lit.gdshader`**（`shader_type spatial; render_mode cull_disabled, depth_draw_opaque;`）
   - Uniforms：
     - `uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_disable;`
     - `uniform bool flip_h = false;`
     - `uniform float alpha_cutout : hint_range(0.0, 1.0) = 0.45;`
   - 效果要求：支援 2.5D 立體精靈片透過 `ALPHA_SCISSOR_THRESHOLD` 參與真實陰影接收與投射（玩家走進鐘樓長陰影下時，身體會隨太陽影子變暗，走出陰影又恢復暖陽受光）。
5. **`assets/shaders/demo_b/godray_beam.gdshader`**（`shader_type spatial; render_mode blend_add, cull_disabled, depth_write_disabled, unshaded;`）
   - Uniforms：
     - `uniform vec4 beam_color : source_color = vec4(1.0, 0.90, 0.62, 0.16);`
   - 效果要求：邊緣柔和衰減的暖金色斜射丁達爾光柱。

---

## 五、Codex 系統工程組實機樣板間規格（白名單：`scenes/visual_demo_b.tscn`、`scripts/world/visual_demo_b.gd`、`試看_風格B樣板間.bat`）

1. **獨立微縮高精細場景（26m × 26m）**：
   - **真實起伏地形 ＋ 多層露台**：下層草坡與小土丘（`y = 0.0 ~ 1.4m`）、雕紋苔石擋土牆、**兩段真實可走的 3D 石階樓梯**（視覺為一階階雕刻石梯＋扶手石柱，物理碰撞為平滑斜坡確保走起來零卡頓）、上層石磚露台廣場（`y = 2.2m`）。
   - **三層哥德石砌鐘樓工坊**：由多個複合 3D 建築模組拼出高度層次（底層石砌拱門與入口階梯、二樓半木構懸挑陽台與暖黃發光拱窗、三樓高聳藍灰屋瓦尖塔群與金色大鐘面），徹底擺脫方塊屋感！
   - **虛擬太陽光源與建築陰影**：
     - `DirectionalLight3D`：`shadow_enabled = true`、`directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS`、`shadow_blur = 2.8`、`shadow_bias = 0.03`、`directional_shadow_max_distance = 55.0`。
     - `Environment`：開啟 `ssao_enabled = true`、`glow_enabled = true`、`tonemap_mode = Environment.TONE_MAPPER_FILMIC`，環境光壓在柔和冷藍 `0.34`，確保建築長陰影與 RO 參考圖一樣明確立體；加上建築門燈與窗光 `OmniLight3D`。
     - **互動演示鍵 `[L]`**：按 `[L]` 可循環切換「**清晨長斜影 → 午後暖陽 → 黃金黃昏長影 → 自動緩慢日照轉動**」，讓製作人親眼看到單一虛擬太陽轉動時，鐘樓、尖塔、石牆與大樹的陰影即時掃過石階與女騎士身上！
   - **三層立體植栽（非平面壁紙）**：
     - 以交叉立體面片＋`MultiMeshInstance3D` 在草坡與石牆邊密集配置 **300+ 株隨風搖曳的野花／高草／常春藤灌木**，並配置高大針葉松、粉白花樹與金綠橡樹林＋柔和斜射金光柱。
   - **可操作驗證與防斷裂降級**：
     - 右鍵點擊／按住流暢移動（支援走上石階樓梯與爬上起伏小土丘）；左鍵／`[Q]` 站在高台俯視揮劍發出劍氣擊打下方草坡的測試史萊姆；`[R]` 重置位置；滑鼠滾輪縮放視角拉近看建築與角色細節。
     - 若工作分支當下尚未合併 `assets/shaders/demo_b/*.gdshader`，須以 `ResourceLoader.exists()` 自動回退為 `StandardMaterial3D`（啟用 `alpha_scissor` 與陰影）確保單獨分支也能 100% 過關；合併後無縫啟用全套繪本 Shader！
   - **自動截圖驗證命令**：支援 `-- --verify-demo-b` 輸出 4 張 `1280×720` 實機圖至各自 worktree 的 `.godot/verify_demo_b/`（絕不報錯、無 ObjectDB 洩漏）：
     1. `demo_b_01_overview.png`：45° 全景（鐘樓高度＋多層石階＋立體花草樹林＋建築長陰影）
     2. `demo_b_02_stairs_heroine.png`：拉近特寫（可走石階＋立體花叢＋親選女騎士走入陰影/受光交界）
     3. `demo_b_03_sun_rotated.png`：切換太陽角度後的長陰影移動對照
     4. `demo_b_04_hill_combat.png`：女騎士站上草坡高台俯視／攻擊下方平地史萊姆

---

## 六、Codex 音效音樂組首波任務：`TASK-AUDIO-001`（寫實風格試聽素材包）

- **白名單**：`assets/audio/sfx/preview/`、`assets/audio/bgm/`、`scripts/autoload/sfx_manager.gd`（本工單只產出試聽檔至 `assets/audio/sfx/preview/`，不覆寫既有正式 SFX 檔）。
- **寫實風格要求（`ADR-009`）**：嚴禁早期電子蜂鳴／8-bit 合成感！必須貼近真實自然聲響：
  1. `wolf_howl_v1.wav` / `wolf_howl_v2.wav` / `wolf_growl_v3.wav`（真實野生狼嚎與低沉威嚇吼聲，供蒼嵐荒狼／魔狼王選擇）
  2. `forest_birds_v1.wav` / `forest_birds_v2.wav` / `wind_leaves_v1.wav`（清晨林間真實鳥鳴與微風吹動樹葉環境音）
  3. `footstep_stone_v1.wav` / `footstep_stone_v2.wav` / `footstep_grass_v1.wav`（踏在石階磚面與草地的寫實腳步聲）
  4. `sword_slash_real_v1.wav` / `sword_slash_real_v2.wav`（真實金屬長劍破風與輕脆收劍聲）
- 完工後於 `docs/handoff/FROM_CODEX.md` 列出完整試聽清單與音檔特徵摘要，由製作人親自聽過挑選。
