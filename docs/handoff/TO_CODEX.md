# 派發給 Codex 總指揮工單（TO_CODEX.md）

> **致 `WBGAME2 Codex 總指揮`**：每次啟動或接手任務，請務必先完整閱讀 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md)、[PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md)（了解全專案各組目前做到哪裡）、[TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md) 與對應的知識庫手冊，嚴格指派對應專職人員（美術圖片／音效音樂／系統工程）在各自白名單內作業，完工後同步更新 [FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md) 與 [PROJECT_HANDOFF_BOARD.md](file:///f:/WBGAME2/docs/handoff/PROJECT_HANDOFF_BOARD.md)。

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
