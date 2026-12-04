# WBGAME2 — 2.5D 等角像素 MMOARPG（開發中）

一款結合 **LOL 走位與 QWER 技能節奏**、**《惡魔獵人》派生連招張力**、以及 **經典 RO 式固定視角 2.5D 像素奇幻世界** 的動作多人線上角色扮演遊戲，目標上架 **Steam**（免費遊玩 F2P ＋ 限定角色／外觀商城 ＋ 打怪刷 6 部位裝備）。

---

## 快速開始試玩（MVP）

1. 在檔案總管雙擊 [啟動試玩.bat](file:///f:/WBGAME2/啟動試玩.bat) 即可啟動遊戲視窗（使用本機 Godot 4.7.2）。
2. 自動化驗證指令（開發用）：
   - 輸入測試：`Godot_v4.7.2-stable_win64_console.exe --path "f:\WBGAME2" -- --verify-input`
   - 視覺截圖：`Godot_v4.7.2-stable_win64_console.exe --path "f:\WBGAME2" -- --verify-shots`

---

## 操作方式

| 按鍵 / 操作 | 功能說明 |
|---|---|
| **滑鼠右鍵（點擊／按住）** | 朝游標方向持續移動（亦支援方向鍵 `↑↓←→`） |
| **滑鼠左鍵（點擊／按住）** | 朝游標方向三段劍技連擊（第 3 段重斬擊退） |
| **`Q` 疾風突刺** | 前衝劍氣；命中後 1.8 秒內再按 `Q` 觸發「十字追擊斬」 |
| **`W` 破空挑斬** | 短按將敵人「擊飛浮空」；長按蓄力施放「裂地重劈」（暈眩） |
| **`E` 劍刃風暴** | 360° 旋風連斬，對浮空／暈眩目標觸發「破防暴擊」 |
| **`R` 蒼穹星落** | 朝游標範圍召喚星落光柱大招 |
| **`Space` 空白鍵** | 幻影閃避（無敵幀＋殘影，可取消攻擊硬直） |
| **`1` / `2`** | 飲用恢復藥水 / 魔力藥水 |
| **`C` / `I`** | 開啟 **6 部位即時換裝面板**（頭飾、臉部、衣服、褲子、鞋子、披風） |
| **`F`** | 與城鎮 NPC 互動（補給官「米娜」、外觀試衣員「露娜」） |
| **`G` / `B` / `H`** | 免費外觀試抽體驗 / 重新召喚野外 Boss / 操作說明 |

---

## 專案結構

```text
WBGAME2/
├── project.godot              # Godot 4.7.2 專案設定與 Autoload
├── 啟動試玩.bat               # Windows 一鍵啟動試玩腳本
├── assets/
│   ├── shaders/               # 2.5D 卡通像素、外框輪廓、地形混合、漫畫刀光 Shader
│   ├── textures/              # 像素草地、暖黃土路、古遺跡石磚無縫貼圖
│   └── ui/                    # 女劍士頭像與 QWER 技能圖示
├── scenes/
│   └── main.tscn              # 主場景（640x360 2x 銳利像素視口 + 原生高清 HUD）
├── scripts/
│   ├── autoload/              # GameState（裝備/數值/任務）、SfxManager（合成音效）
│   ├── entities/              # Player、PlayerVisual（6部位外觀）、EnemyBase、VfxManager
│   ├── ui/                    # Hud、EquipmentPanel、NpcDialogPanel
│   ├── utils/                 # PixelMat 材質與閃白/網點淡出工具
│   └── world/                 # IsoCamera、WorldBuilder、LootDrop、Main
└── docs/
    └── DEVELOPMENT_BLUEPRINT.md  # 完整獨立開發 6 階段藍圖、架構圖與防踩雷規範
```

---

## 下一步開發路線

完整架構設計、階段 1～5 開發工作流、Git 分支規範與防踩雷守則，請參閱：
👉 [獨立開發完整藍圖與工作流 (DEVELOPMENT_BLUEPRINT.md)](docs/DEVELOPMENT_BLUEPRINT.md)
