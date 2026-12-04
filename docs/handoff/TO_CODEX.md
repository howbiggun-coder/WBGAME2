# 派發給 Codex 總指揮工單（TO_CODEX.md）

> **致 `WBGAME2 Codex 總指揮`**：每次啟動或接手任務，請務必先完整閱讀 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md)、[PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md)（了解全專案各組目前做到哪裡）、[TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md) 與對應的知識庫手冊，嚴格指派對應專職人員（美術圖片／音效音樂／系統工程）在各自白名單內作業，完工後同步更新 [FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md) 與 [PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md)。

---

### [APPROVED / 製作人最新最高優先] `DEMO-STYLE-B` ＋ `TASK-AUDIO-001` ＋ 開設 3 專職分工

- **狀態**：`製作人正式拍板最高優先啟動`（原 `TASK-001` 分支暫緩合併，先全力做出版本 B 繪本高精細極小樣板間＋寫實音效第一批試聽包給製作人驗收！）
- **核心要求**：
  1. **組建並拆分 3 個 Codex 專職對話／分工（製作人明確要求）**：
     - 請 `WBGAME2 Codex 總指揮` 在 Codex 桌面體系下為 **「美術圖片組」**、**「系統工程組」**、**「音效音樂組」** 建立獨立專職對話視窗（或於 Codex Windows App 清楚拆分呈現，並將各專職 Thread 名稱／UUID 回報至 `FROM_CODEX.md`，讓製作人看得到各專職作業流程）。
     - 所有專職組開工前必讀 `AGENTS.md`、`docs/PROJECT_MASTER_INDEX.md`、`docs/design/DEMO_STYLE_B_SPEC.md`、`docs/handoff/PROJECT_HANDOFF_BOARD.md`，**100% 嚴守目錄白名單與統一規格，嚴禁各做各的**！
  2. **`DEMO-STYLE-B`（Worktree：`../WBGAME2-wt-demo-b-codex`，從 `origin/main` 切出分支 `feat/demo-style-b-codex`）**：
     - 完整規格與鎖死 Uniform 契約見 [DEMO_STYLE_B_SPEC.md](file:///f:/WBGAME2/docs/design/DEMO_STYLE_B_SPEC.md)。
     - **Codex 美術圖片組**：對照 [STYLE_B_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/STYLE_B_ANCHOR.jpg) 與 [HEROINE_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/HEROINE_STYLE_ANCHOR.jpg)（**最左側角色**），產出 `assets/textures/demo_b/` 與 `assets/sprites/demo_b/` 全套高精細圖資（嚴守無文字／無水印／透空 RGBA 乾淨無灰邊／無縫貼圖 `mipmaps/generate=true`）。**生圖管道優先順序**：① 若有 `GEMINI_API_KEY`＋`gemini-api`（預設 `gemini-nano-banana-2.1`）則優先走 CLI；② 目前尚未設 Key，**製作人已開好 Google Banana 網頁**，請優先透過內建 Chrome 工具操作已開好的 Banana 網頁生圖（遇登入／驗證碼立即停手回報）；③ 無法操作時才備援使用內建 ImageGen，並於 `FROM_CODEX.md` 註明每張圖來源管道。
     - **Codex 系統工程組**：建置獨立場景 `scenes/visual_demo_b.tscn`、`scripts/world/visual_demo_b.gd` 與根目錄一鍵啟動批處理，做出：**三層哥德鐘樓工坊＋凹凸起伏草坡小土丘＋兩段可走 3D 石階樓梯＋300+ 株立體微風花草與多層樹林＋按 `[L]` 即時旋轉虛擬太陽產生柔和長陰影（對齊 [RO_SHADOW_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_SHADOW_ANCHOR.jpg)）＋親選女騎士站高台打平地史萊姆**。內建 `ResourceLoader.exists()` 優雅降級對接 `assets/shaders/demo_b/*.gdshader`，並通過 `--import --quit` 與 `-- --verify-demo-b` 四張實機圖目檢。
  3. **`TASK-AUDIO-001`（Worktree：`../WBGAME2-wt-codex-audio`，從 `origin/main` 切出分支 `feat/codex-audio-realistic-001`）**：
     - **Codex 音效音樂組**：依 `ADR-009` 走 **寫實自然風格**，製作第一批候選試聽音效放入 `assets/audio/sfx/preview/`（狼嚎/低吼 v1~v3、林間鳥鳴與微風葉響、石階/草地寫實腳步、寫實揮劍破風聲），並在 `docs/handoff/FROM_CODEX.md` 整理完整試聽路徑清單，交由製作人親自試聽挑選。

---

## ⚠️ 重要 Git Worktree 防撞規範（必守）

Gemini 動作設計組目前正在主工作目錄 `f:\WBGAME2` 切換至 `feat/action-ro-4slots` 執行 `TASK-001C`。
**嚴禁 `WBGAME2 Codex 總指揮` 或旗下任何專職組直接在 `f:\WBGAME2` 執行 `git checkout`！**
請一律改用 `git worktree` 於獨立目錄作業（皆從最新 `origin/main` 切出）：
- 美術圖片組：`git worktree add ../WBGAME2-wt-codex-art -b feat/codex-art-ro-task001 origin/main`
- 系統工程組：`git worktree add ../WBGAME2-wt-codex-sys -b feat/codex-sys-ro-hd origin/main`

---

## 目前待命工單清單

### [READY-CHECK] 初始報到與規範確認（可立即執行）
- **派發對象**：`WBGAME2 Codex 總指揮`
- **任務內容**：
  1. 確認已讀取 `AGENTS.md`、`docs/TEAM_DIVISION_AND_CODEX_RULES.md` 及 `docs/knowledge_base/01~07`。
  2. 確認已檢視官方畫風基準圖 `docs/references/RO_STYLE_ANCHOR.jpg`（「RO 式高精細微像素手繪 2.5D」：正常距離柔和順眼、近看保有一點微像素手工感）。
  3. 僅需於 `docs/handoff/FROM_CODEX.md` 回報「各組職責紅線與規範已就緒」，**先不修改任何遊戲檔案**。

---

### [APPROVED / 製作人已核准，立即啟動] TASK-001：切換至「RO 高精細微像素手繪 2.5D」＋ 精緻線條與 4 掛點對齊
- **狀態**：`製作人已正式核准啟動`（請在 **Codex Windows App** 內拆派並回報至 `FROM_CODEX.md`）
- **核心設計要求（製作人最新拍板）**：
  - 畫面不能再像粗顆粒馬賽克，也**不能像麥塊純色方塊**；角色服裝、裝備與建築物件需要**精緻手繪線條修飾（布料褶皺、飾邊、金屬紋理與細緻輪廓）**。
  - 角色外觀採 **經典 RO 4 掛點制**：身體衣服／褲子／鞋子維持該職業精緻固定服裝（不隨一般打怪裝備改變身體外觀），畫面上只即時變化 **①武器、②頭上（頭飾）、③臉上（面具）、④背上（披肩／翅膀）**。
- **分派明細**：
  1. **Codex 美術圖片組（Worktree：`../WBGAME2-wt-codex-art`，分支 `feat/codex-art-ro-task001`）**：
     - 依 [07_ART_AND_IMAGE_GEN_SPEC.md](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) 與 [RO_STYLE_ANCHOR.jpg](file:///f:/WBGAME2/docs/references/RO_STYLE_ANCHOR.jpg) 重新生成更高精細手繪感（近看帶微像素筆觸、遠看柔和順眼）的 1024×1024 地表貼圖：`terrain_grass_pixel.png`、`terrain_dirt_pixel.png`、`ruin_stone_pixel.png`。
     - 另外繪製一套 **具備精緻手繪線條細節的建築／木石飾紋貼圖**，以及第一批「武器／頭飾／面具／披肩」概念或圖示（嚴守 07 號 5 項目檢，不越權改程式）。
     - **【跨組配合（動作組回報）】**：確認產出之 `assets/textures/*.png` 對應 `.import` 需啟用 `mipmaps/generate=true`（若由 Godot 重新匯入時一併確認），以配合動作組 `toon_pixel.gdshader` / `terrain_splat.gdshader` 的 `filter_linear_mipmap` 柔和濾波。
  2. **Codex 系統工程組（Worktree：`../WBGAME2-wt-codex-sys`，分支 `feat/codex-sys-ro-hd`）**：
     - 調整 `scenes/main.tscn` 取消 `stretch_shrink = 2` 低解析粗像素降採樣，恢復原生 1280×720（以上）高清渲染，並修正視口座標比例換算。
     - **【跨組配合（動作組回報）】**：將 `scripts/utils/pixel_mat.gd` 第 37–38 行的預設描邊色由 `Color(0.11, 0.09, 0.14)` 調整為 RO 柔和深紫炭色 `#2A1F2D`（`Color(0.165, 0.122, 0.176, 1.0)`），與動作組 `outline_hull.gdshader` 預設一致。
     - 對齊裝備欄規則：維持 6 格數值裝備，但將「**身體維持職業固定服裝，僅武器／頭上／臉上／背上切換外觀**」的視覺切換訊號或需求寫入 `FROM_CODEX.md`，交接給 **Gemini 動作設計與技能特效組** 修改 `player_visual.gd` 與 `assets/shaders/`（工程組嚴禁越權修改動作與 Shader）。
