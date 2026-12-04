# 06B｜動作設計與技能特效強制實戰教程（構思前必讀！）

> [!IMPORTANT]
> **本教程為動作設計與技能特效組（Gemini 新對話 2）的強制前置規範教材。**
> 每次構思或開發任何角色動作、怪物招式與技能特效前，**必須先完整讀完本教材並嚴格依循下方固定技藝與檢查清單執行，禁止跳步或憑感覺亂調參數**。

---

## 一、本專案已安裝之動作與特效外掛

1. **`EffekseerForGodot4` (`res://addons/effekseer`)**：日系動漫華麗粒子、魔法陣、刀光 Ribbon 與 3D 碎塊模型粒子引擎。
2. **`Phantom Camera` (`res://addons/phantom_camera`)**：鏡頭平滑跟隨、大招特寫微拉近與方向性震屏控制。
3. **原生 Godot 4 動漫特效管線**：[slash_arc.gdshader](file:///f:/WBGAME2/assets/shaders/slash_arc.gdshader)、[toon_pixel.gdshader](file:///f:/WBGAME2/assets/shaders/toon_pixel.gdshader)、[outline_hull.gdshader](file:///f:/WBGAME2/assets/shaders/outline_hull.gdshader)。

---

## 二、動作＋特效四階段固定施工技藝（嚴禁跳步！）

開發每一招（普攻／Q／W／E／R／Boss 技能）一律依序過關：

### 第 1 階段：定標準與三拍時間表
- 在開工前先明訂該招式的 **前搖（Wind-up ms）→ 有效判定幀（Active ms）→ 後搖（Recovery ms）** 與參考對照（例如《Hades》爽快取消感、《Lost Ark》紅區可讀性）。
- **網路延遲隱藏法則**：主要攻擊／技能前搖設定在 `80ms ～ 150ms`，預留未來連線時給伺服器驗算的時間，讓玩家體感零延遲。

### 第 2 階段：純動作剪影過關（必先關特效！）
- **先關閉所有刀光、光柱與粒子特效**，只用純 3D 角色與武器在場景跑動作：
  1. 確認腳底接觸陰影牢牢接地，絕不懸空或穿入地板。
  2. 確認右手握持劍柄／武器位置精準不飄移。
  3. **普攻鐵律**：專注於乾淨俐落的三拍物理剪影，**嚴禁放大武器、嚴禁加橡皮軟鞭延遲**。
  4. **特殊技與大招鐵律**：允許解除基礎比例約束，依張力需求自由放大、拉長或加入誇張肢體動態。
- 必須透過 `--verify-shots` 放大目檢純動作剪影合格後，才准進入第 3 階段。

### 第 3 階段：掛載判定盒、頓幀（Hitstop）與輸入緩衝
- **2.5D 縱深寬容**：近戰判定扇形／掃掠盒在縱深方向給予 `15% ~ 20%` 寬容度，配合游標 `±22°` 敵人微幅自動吸附。
- **頓幀分級**：輕擊 `35~45ms`、重斬／派生 `55~75ms`、大招 `75~110ms`（**嚴禁凍結 UI 與 HUD 計時器**）。
- **閃避無條件優先**：`Space` 閃避可隨時打斷一般動作後搖，給予 `250~320ms` 無敵幀。

### 第 4 階段：掛載四層結構華麗特效（原生 Shader ＋ Effekseer）
每招華麗技能依序疊加 4 層結構：
1. **地面印記／預警層**：蓄力金圈、魔法陣或 Boss 高對比紅區預警。
2. **主體弧光／模型層**：
   - 輕快平砍優先用輕量的 `VfxManager` 3D 弧面刀光＋UV 侵蝕硬邊溶解 Shader。
   - 華麗大招／Boss 技使用 `EffekseerEffect`（`.efkefc`）搭配 `EffekseerEmitter3D` 或 `EffekseerSystem.spawn_effect_3d()`：
     ```gdscript
     # EffekseerForGodot4 標準呼叫範例
     var eff: EffekseerEffect = preload("res://assets/effects/starfall.efkefc")
     var emitter := EffekseerEmitter3D.new()
     emitter.effect = eff
     emitter.autoplay = false
     emitter.autofree = true
     add_child(emitter)
     emitter.global_position = target_pos
     emitter.scale = Vector3(1.5, 1.5, 1.5)
     emitter.set_dynamic_input(0, 1.2) # 傳入動態倍率參數
     emitter.play()
     ```
3. **亮核爆發層**：核心純白／過飽和色（超過 Bloom Threshold `1.0~1.2` 發光），確保在明亮 RO 場景一樣搶眼。
4. **殘影與碎屑層**：命中火星、碎石（`depth_draw_opaque` 降 Overdraw）或閃避殘影，嚴控同屏粒子不卡頓。

---

## 三、每次構思新動作前的 5 項強制檢查清單

- [ ] 我是否已讀完 `03_COMBAT_FEEL_AND_25D_DESIGN.md`、`06_VFX_AND_STYLIZED_SKILLS.md` 與本教程？
- [ ] 我是否已查閱 `RO_STYLE_ANCHOR.jpg` 確認色彩與筆觸明亮協調（不做血腥斷肢）？
- [ ] 我是否已為新招式列好「前搖 / Active / 後搖 / Hitstop」毫秒表？
- [ ] 我是否先跑過「無特效純動作剪影驗收」再掛特效？
- [ ] 改動範圍是否嚴格限定在 `player_visual.gd`、`enemy_visuals.gd`、`vfx_manager.gd`、`assets/shaders/`（與 `.efkefc` 特效資源）？
