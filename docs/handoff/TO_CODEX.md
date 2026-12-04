# 派發給 Codex 總指揮工單（TO_CODEX.md）

> **致 `WBGAME2 Codex 總指揮`**：每次啟動或接手任務，請務必先完整閱讀 [AGENTS.md](file:///f:/WBGAME2/AGENTS.md)、[TEAM_DIVISION_AND_CODEX_RULES.md](file:///f:/WBGAME2/docs/TEAM_DIVISION_AND_CODEX_RULES.md) 與對應的知識庫手冊，嚴格指派對應專職人員（美術圖片／音效音樂／系統工程）在各自白名單內作業，並將完工報告填寫於 [FROM_CODEX.md](file:///f:/WBGAME2/docs/handoff/FROM_CODEX.md)。

---

## 目前待命工單清單

### [READY-CHECK] 初始報到與規範確認（可立即執行）
- **派發對象**：`WBGAME2 Codex 總指揮`
- **任務內容**：
  1. 確認已讀取 `AGENTS.md`、`docs/TEAM_DIVISION_AND_CODEX_RULES.md` 及 `docs/knowledge_base/01~07`。
  2. 確認已檢視官方畫風基準圖 `docs/references/RO_STYLE_ANCHOR.jpg`（「RO 式高精細微像素手繪 2.5D」：正常距離柔和順眼、近看保有一點微像素手工感）。
  3. 僅需於 `docs/handoff/FROM_CODEX.md` 回報「各組職責紅線與規範已就緒」，**先不修改任何遊戲檔案**。

---

### [DRAFT / 待製作人核准] TASK-001：畫面質感切換至「RO 原生高清手繪 2.5D」
- **狀態**：`待製作人拍板啟動`（未拍板前請勿動工）
- **分派明細**：
  1. **Codex 美術圖片組（分支 `feat/codex-art-ro-upgrade`）**：
     - 依 [07_ART_AND_IMAGE_GEN_SPEC.md](file:///f:/WBGAME2/docs/knowledge_base/07_ART_AND_IMAGE_GEN_SPEC.md) 重新產出更柔和、近看帶微像素筆觸、遠看無粗顆粒的 `terrain_grass_pixel.png`、`terrain_dirt_pixel.png`、`ruin_stone_pixel.png`（1024×1024 PNG）。
  2. **Codex 系統工程組（分支 `feat/codex-sys-hd-viewport`）**：
     - 調整 `scenes/main.tscn` 取消 `stretch_shrink = 2` 低解析馬賽克降採樣，恢復原生 1280×720（以上）高清渲染，並將 `terrain_splat.gdshader` 的貼圖過濾改為柔和 `LINEAR_MIPMAP`（此點交接動作特效組調整 Shader）。
