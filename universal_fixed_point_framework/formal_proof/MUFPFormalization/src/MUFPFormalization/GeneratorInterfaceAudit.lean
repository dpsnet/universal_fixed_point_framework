/-
# §200 生成链接口：清偿义务的机检形式

第 248 批（§197.5）冻结零类分类环之后，推进进入物理层。裁决记录 v1（`notes/decision_dossier_2026-12-04.md` 戊）
对第 ③ 项（§63 层标号有限：类型设计 A）附了一条**清偿义务**：生成链必须落地，落地后 `h`／`q₁`／`q₂`／`Δ`
从输入改判输出并重算。本模块把这条义务**写成可机检的形式**；本模块**不生产任何生成链**。

三件事：

1. **目标降阶**：`h` 的全部数学内容只是「一条参数无关二次式的唯一正根」——`6h + 1 = √3`、
   `18h² + 6h − 1 = 0`，且在正数里唯一。故生成链要交出的**只有一个数**（`√3`，或等价的「唯一正根」），
   而不是四个数；`h` 还是无理数，所以任何只输出有理数的链自动不合格。
2. **下游单值**：`c₁`／`c₂`／`c₃` 各在自己窗口内唯一（§75），故 `q₁ = −base c₁`、`q₂ = −base c₃`、
   `Δ(c₂)` 都是 `h` 的单值函数——下游没有第二个自由度可供拟合。
3. **验收判据**：清偿要求「唯一钉值」。一个被两个不同点同时满足的谓词**结构上不可能**给出唯一解；
   若某读法能命中任意目标（§199 `shift_hits_exactly`），则其解集无唯一元。
   故任何以自由参数吸收偏差的「生成链」自动不合格，不必等算完。

本模块不含：`√3` 的内生来源（未得）、`h` 的生成链（未得）、任何数值裁决。
-/
import MUFPFormalization.MixedWindowUniqueAudit
import Mathlib.NumberTheory.Real.Irrational

namespace MUFPF.GeneratorInterfaceAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedWindowUniqueAudit (dv_unique_low dv_unique_mid dv_unique_high)

/-! ## §200-a 目标降阶：`h` = 一条二次式的唯一正根 -/

/-- ★ `6h + 1 = √3`（定义式的移项形式，本模块其余内容的唯一算术入口）。 -/
theorem six_dlmin_add_one : 6 * dlmin + 1 = Real.sqrt 3 := by
  unfold MUFPF.GNBridgeAudit.dlmin
  ring

/-- ★★ `h` 是有理系数二次式 `18x² + 6x − 1` 的根。 -/
theorem dlmin_quadratic : 18 * dlmin ^ 2 + 6 * dlmin - 1 = 0 := by
  have h3 : Real.sqrt 3 ^ 2 = (3 : ℝ) := Real.sq_sqrt (by norm_num)
  have hs : 6 * dlmin + 1 = Real.sqrt 3 := six_dlmin_add_one
  rw [← hs] at h3
  nlinarith [h3]

/-- ★★★ **唯一性**：正数里只有 `h` 满足该二次式。 -/
theorem dlmin_unique_pos_root {x : ℝ} (hx : 18 * x ^ 2 + 6 * x - 1 = 0) (hpos : 0 < x) :
    x = dlmin := by
  have hh : 18 * dlmin ^ 2 + 6 * dlmin - 1 = 0 := dlmin_quadratic
  have key : 18 * (x ^ 2 - dlmin ^ 2) + 6 * (x - dlmin) = 0 := by linarith
  have key2 : (x - dlmin) * (18 * (x + dlmin) + 6) = 0 := by nlinarith [key]
  have hpos2 : 0 < 18 * (x + dlmin) + 6 := by nlinarith [hpos, dlmin_pos]
  have hzero : x - dlmin = 0 := by
    rcases mul_eq_zero.mp key2 with h | h
    · exact h
    · exact absurd h (ne_of_gt hpos2)
  linarith

/-- ★★★ **等价刻画**：`x = h` ⟺ `x` 是 `18x² + 6x − 1` 的正根。 -/
theorem dlmin_iff_pos_root {x : ℝ} :
    (18 * x ^ 2 + 6 * x - 1 = 0 ∧ 0 < x) ↔ x = dlmin := by
  constructor
  · rintro ⟨hx, hpos⟩
    exact dlmin_unique_pos_root hx hpos
  · rintro rfl
    exact ⟨dlmin_quadratic, dlmin_pos⟩

/-- ★★★ `√3` 无理（`3` 非平方数）。 -/
theorem sqrt3_irrational : Irrational (Real.sqrt 3) := by
  have h : Irrational (√(3 : ℕ) : ℝ) := by
    rw [irrational_sqrt_natCast_iff]
    exact (show Nat.Prime 3 by norm_num).not_isSquare
  simpa using h

/-- ★★★ **`h` 无理**：只输出有理数的生成链不可能交出 `h`。 -/
theorem dlmin_irrational : Irrational dlmin := by
  rintro ⟨q, hq⟩
  apply sqrt3_irrational
  refine ⟨6 * q + 1, ?_⟩
  rw [← six_dlmin_add_one]
  push_cast
  rw [hq]

/-! ## §200-b 下游单值：`c₁/c₂/c₃` 唯一 ⟹ `q₁/q₂/Δ` 是 `h` 的单值函数 -/

/-- ★★ `q₁` 单值：低窗内两个临界点给出同一个基式值（即同一个 `q₁ = −base ·`）。 -/
theorem q1_single_valued {c c' : ℝ}
    (hc : c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (hc' : c' ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (hz : dv c = 0) (hz' : dv c' = 0) : mixedBase c = mixedBase c' := by
  rw [dv_unique_low hc hc' hz hz']

/-- ★★ `q₂` 单值：上窗内两个临界点给出同一个基式值。 -/
theorem q2_single_valued {c c' : ℝ}
    (hc : c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100))
    (hc' : c' ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100))
    (hz : dv c = 0) (hz' : dv c' = 0) : mixedBase c = mixedBase c' := by
  rw [dv_unique_high hc hc' hz hz']

/-- 中窗 `Δ` 的判别式读数（§82 的 `Δ = k² − 4Q(c,c)`，`k = 4c − (4+h)`）。 -/
noncomputable def discReadout (c : ℝ) : ℝ :=
  (4 * c - (4 + dlmin)) ^ 2 -
    4 * (c ^ 2 + (2 * c - (4 + dlmin)) * c + (3 * c ^ 2 - 2 * (4 + dlmin) * c + (5 + 3 * dlmin)))

/-- ★★ `Δ` 单值：中窗内两个临界点给出同一个判别式读数。 -/
theorem delta_single_valued {c c' : ℝ}
    (hc : c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hc' : c' ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hz : dv c = 0) (hz' : dv c' = 0) : discReadout c = discReadout c' := by
  rw [dv_unique_mid hc hc' hz hz']

/-! ## §200-c 验收判据：唯一性是硬条件，装配式族结构上不可能满足 -/

/-- ★★ 唯一钉值 ⟹ 任意两个解相等（清偿链的最低要求）。 -/
theorem unique_pin_determines {P : ℝ → Prop} (h : ∃! x : ℝ, P x) {a b : ℝ}
    (ha : P a) (hb : P b) : a = b := by
  obtain ⟨x, _, huniq⟩ := h
  rw [huniq a ha, huniq b hb]

/-- ★★★ **两解不唯一**：被两个不同点同时满足的谓词没有唯一解。 -/
theorem two_points_not_unique {P : ℝ → Prop} {a b : ℝ} (hab : a ≠ b)
    (ha : P a) (hb : P b) : ¬ ∃! x : ℝ, P x := by
  rintro ⟨x, _, huniq⟩
  exact hab (by rw [huniq a ha, huniq b hb])

/-- ★★★ **装配读法永不唯一**：`x ↦ ∃ δ, c + δ = x` 被一切实数满足（§199 的族形态）。 -/
theorem assembly_readout_never_unique (c : ℝ) :
    ¬ ∃! x : ℝ, ∃ δ : ℝ, c + δ = x := by
  refine two_points_not_unique (a := c) (b := c + 1) (by linarith)
    ⟨0, by ring⟩ ⟨1, by ring⟩

/-- ★★★ **判据本体**：清偿链合格 ⟺ 它给出的解集唯一；否则其钉值是拟合而非推导。 -/
theorem admissible_chain_criterion {P : ℝ → Prop} (h : ∃! x : ℝ, P x) :
    ∀ a b : ℝ, P a → P b → a = b :=
  fun a b ha hb => unique_pin_determines h (a := a) (b := b) ha hb

/-! ## §200-d 判决组装 -/

/-- ★★★★ **§200 六合取**：降阶 + 唯一性 + 无理 + 下游三个单值。 -/
theorem generator_interface_verdict :
    (6 * dlmin + 1 = Real.sqrt 3) ∧
      (18 * dlmin ^ 2 + 6 * dlmin - 1 = 0) ∧
      (∀ x : ℝ, 18 * x ^ 2 + 6 * x - 1 = 0 → 0 < x → x = dlmin) ∧
      Irrational dlmin ∧
      (∀ c c' : ℝ, c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) →
        c' ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) → dv c = 0 → dv c' = 0 →
          mixedBase c = mixedBase c') ∧
      (∀ c c' : ℝ, c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) →
        c' ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) → dv c = 0 → dv c' = 0 →
          mixedBase c = mixedBase c') :=
  ⟨six_dlmin_add_one, dlmin_quadratic, fun x hx hpos => dlmin_unique_pos_root (x := x) hx hpos,
    dlmin_irrational,
    fun c c' hc hc' hz hz' => q1_single_valued (c := c) (c' := c') hc hc' hz hz',
    fun c c' hc hc' hz hz' => q2_single_valued (c := c) (c' := c') hc hc' hz hz'⟩

end MUFPF.GeneratorInterfaceAudit
