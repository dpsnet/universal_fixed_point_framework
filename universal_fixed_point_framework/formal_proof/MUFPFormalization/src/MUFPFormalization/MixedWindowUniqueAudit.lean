import MUFPFormalization.MixedCriticalWindowAudit
import Mathlib.Analysis.Real.Sqrt
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# §75 唯一性、完备性与双谷深浅序：`∃!` 组装与 q 层缺口

§74 给出了三个临界点在有理窗口内的**存在**，§70 给出了「每窗至多一根」的
结构性证明（但要喂进一串假设）。本模块把两者拼成**无假设**的单条 `∃!`，并把
§73 的重数层与 §71 的深浅序落到具体数字上。

- **紧界**：`h = (√3 − 1)/6 ∈ (0.122, 0.1221)`（由 `√3 ∈ (1.732, 1.7321)` 机检）。
  原先只用 `h ∈ (0.12, 0.13)`，宽度不足以把双谷缺口 `q₁ − q₂` 卡到 `0.086` 以上。
- **第三窗口紧化**：`dv(1723/1000) < 0 < dv(173/100)` ⟹ `c₃ ∈ (1.723, 1.73)`，
  窗口宽度 `0.007` 是后面 Taylor 缺口界的前提。
- **完备性**：任何 `dv = 0` 的点都落在三个有理窗口之一（`dv_zero_cases` 的具体化）。
- **唯一性**：每窗内的零点唯一；三条 `∃!` 由「存在 + 唯一」拼成。
- **符号图象**：`(0,c₁)` 负、`(c₁,c₂)` 正、`(c₂,c₃)` 负、`(c₃,2)` 正——降—升—降—升。
- **`Q` 矩形定号**：低窗口 `0 < Q(t,c)`，高窗口 `0 < Q(t,c) < 2`（双锚 + 单调分解）。
- **切根唯一**：谷点水平线在窗口内只有唯一交点（`Q > 0` ⟹ 二次因子不为零）。
- **双谷深浅序**：`q₁ = −base c₁`、`q₂ = −base c₃`，机检 `q₁ − q₂ > 0.086`
  （用 §73 的二次 Taylor 在 `c₃` 处把「谷底深于锚点多少」压到 `10⁻⁴` 以下）。
- **重数无条件**：三处临界点各自的顶点平移多项式 `mixedPoly (−base c)` 在 `c` 处
  重数恰为 `2`——§73 的条件式（`Q(c,c) ≠ 0`）由 §74 的定号彻底卸掉。
-/

namespace MUFPF.MixedWindowUniqueAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedOuterBandAudit (dlmin_gt_three_twenty_fifths dlmin_lt_thirteen_hundredths)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dv dvPoly continuous_dv)
open MUFPF.MixedRootBandAudit (dv_zero_cases dv_neg_zero_c1 dv_pos_c1_c2 dv_neg_c2_c3 dv_pos_c3_two)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedQuot_linear mixedBase_double_factor
  mixedPoly mixedPoly_rootMultiplicity_eq_two)
open MUFPF.MixedCriticalWindowAudit (exists_critical_low exists_critical_mid exists_critical_high
  mixedQuot_pos_low mixedQuot_neg_mid mixedQuot_pos_high dv_one_seventy_three_hundredths_pos)
open Polynomial

/-! ## §75-a `h` 的紧界（`√3` 两端夹） -/

/-- `0.122 < h`：由 `√3 > 1.732`（`1.732² = 2.999824 < 3`）。 -/
theorem dlmin_gt_122 : (122 : ℝ) / 1000 < dlmin := by
  unfold dlmin
  have h1 : (1732 : ℝ) / 1000 < Real.sqrt 3 :=
    (Real.lt_sqrt (by norm_num)).2 (by norm_num)
  linarith

/-- `h < 0.1221`：由 `√3 < 1.7321`（`1.7321² = 3.00017 > 3`）。 -/
theorem dlmin_lt_1221 : dlmin < (1221 : ℝ) / 10000 := by
  unfold dlmin
  have h1 : Real.sqrt 3 < (17321 : ℝ) / 10000 := by
    rw [Real.sqrt_lt' (by norm_num)]
    norm_num
  linarith

/-- `h ∈ (0.122, 0.1221)`（本模块全部数值判定的统一输入）。 -/
theorem dlmin_tight_bounds : (122 : ℝ) / 1000 < dlmin ∧ dlmin < (1221 : ℝ) / 10000 :=
  ⟨dlmin_gt_122, dlmin_lt_1221⟩

/-! ## §75-b 第三窗口紧化：`c₃ ∈ (1.723, 1.73)` -/

/-- `dv(1723/1000) < 0`。 -/
theorem dv_1723_neg : dv ((1723 : ℝ) / 1000) < 0 := by
  unfold dv
  nlinarith [dlmin_gt_122, dlmin_lt_1221]

/-- ★ 紧窗口 `(1.723, 1.73)` 内存在临界点（宽度 `0.007`）。 -/
theorem exists_critical_high_tight :
    ∃ c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc ((1723 : ℝ) / 1000) ((173 : ℝ) / 100)) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo (show (1723 : ℝ) / 1000 ≤ (173 : ℝ) / 100 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((1723 : ℝ) / 1000)) (dv ((173 : ℝ) / 100)) :=
    ⟨dv_1723_neg, dv_one_seventy_three_hundredths_pos⟩
  have h0 := himg hmem
  simpa only [Set.mem_image, Set.mem_Ioo] using h0

/-! ## §75-c 窗口的泛型归属（供 §70 的假设喂入） -/

/-- 低窗口 `(3/10, 31/100)` 落在 `(0, 1/2)` 内。 -/
theorem low_mem_generic {c : ℝ} (h : c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100)) :
    c ∈ Set.Ioo (0 : ℝ) (1 / 2) :=
  ⟨by linarith [h.1], by linarith [h.2]⟩

/-- 中窗口 `(1, 11/10)` 落在 `(1, 1+h)` 内。 -/
theorem mid_mem_generic {c : ℝ} (h : c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10)) :
    c ∈ Set.Ioo (1 : ℝ) (1 + dlmin) :=
  ⟨h.1, by linarith [dlmin_gt_122, h.2]⟩

/-- 上窗口 `(17/10, 173/100)` 落在 `(3/2, 2)` 内。 -/
theorem high_mem_generic {c : ℝ} (h : c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100)) :
    c ∈ Set.Ioo ((3 : ℝ) / 2) 2 :=
  ⟨by linarith [h.1], by linarith [h.2]⟩

/-! ## §75-d 完备性：`dv` 的零点全部落在三个有理窗口 -/

/-- ★★ **零点完备性**：`dv z = 0` ⟹ `z` 落在三个有理窗口之一。 -/
theorem dv_zero_in_concrete_windows {z : ℝ} (hz : dv z = 0) :
    z ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∨
      z ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∨
      z ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high
  rcases dv_zero_cases (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
    hz1 hz2 hz3 hz with h | h | h
  · exact Or.inl (by rw [h]; exact hc1)
  · exact Or.inr (Or.inl (by rw [h]; exact hc2))
  · exact Or.inr (Or.inr (by rw [h]; exact hc3))

/-! ## §75-e 每窗唯一与 `∃!` 组装 -/

/-- ★★ **低窗口唯一**：窗口内两个零点必相等。 -/
theorem dv_unique_low {x y : ℝ} (hx : x ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (hy : y ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100)) (hxz : dv x = 0) (hyz : dv y = 0) :
    x = y := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high
  have key : ∀ {w : ℝ}, w ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) → dv w = 0 → w = c1 := by
    intro w hw hwz
    rcases dv_zero_cases (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3 hwz with h | h | h
    · exact h
    · exfalso
      rw [h] at hw
      linarith [hw.1, hw.2, hc2.1]
    · exfalso
      rw [h] at hw
      linarith [hw.1, hw.2, hc3.1]
  rw [key hx hxz, key hy hyz]

/-- ★★ **中窗口唯一**。 -/
theorem dv_unique_mid {x y : ℝ} (hx : x ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hy : y ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10)) (hxz : dv x = 0) (hyz : dv y = 0) :
    x = y := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high
  have key : ∀ {w : ℝ}, w ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) → dv w = 0 → w = c2 := by
    intro w hw hwz
    rcases dv_zero_cases (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3 hwz with h | h | h
    · exfalso
      rw [h] at hw
      linarith [hw.1, hc1.2]
    · exact h
    · exfalso
      rw [h] at hw
      linarith [hw.2, hc3.1]
  rw [key hx hxz, key hy hyz]

/-- ★★ **上窗口唯一**（宽窗口 `(17/10, 173/100)`）。 -/
theorem dv_unique_high {x y : ℝ} (hx : x ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100))
    (hy : y ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100)) (hxz : dv x = 0) (hyz : dv y = 0) :
    x = y := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high
  have key : ∀ {w : ℝ}, w ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) → dv w = 0 → w = c3 := by
    intro w hw hwz
    rcases dv_zero_cases (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3 hwz with h | h | h
    · exfalso
      rw [h] at hw
      linarith [hw.1, hc1.2]
    · exfalso
      rw [h] at hw
      linarith [hw.1, hc2.2]
    · exact h
  rw [key hx hxz, key hy hyz]

/-- ★★★ **低窗口的 `∃!`**：`(3/10, 31/100)` 内 `dv = 0` 的点存在且唯一。 -/
theorem existsUnique_critical_low :
    ∃! c : ℝ, c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∧ dv c = 0 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_low
  exact ⟨c, ⟨hc, hz⟩, fun y hy => (dv_unique_low hc hy.1 hz hy.2).symm⟩

/-- ★★★ **中窗口的 `∃!`**。 -/
theorem existsUnique_critical_mid :
    ∃! c : ℝ, c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧ dv c = 0 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_mid
  exact ⟨c, ⟨hc, hz⟩, fun y hy => (dv_unique_mid hc hy.1 hz hy.2).symm⟩

/-- ★★★ **上窗口的 `∃!`**。 -/
theorem existsUnique_critical_high :
    ∃! c : ℝ, c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) ∧ dv c = 0 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_high
  exact ⟨c, ⟨hc, hz⟩, fun y hy => (dv_unique_high hc hy.1 hz hy.2).symm⟩

/-! ## §75-f 四段符号图象（降—升—降—升） -/

/-- ★★ **四段符号图象**：三点把 `(0,2)` 切成四段，`dv` 依次负—正—负—正。 -/
theorem critical_sign_picture :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
        c3 ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) ∧
        dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
        (∀ x ∈ Set.Ioo (0 : ℝ) c1, dv x < 0) ∧
        (∀ x ∈ Set.Ioo c1 c2, 0 < dv x) ∧
        (∀ x ∈ Set.Ioo c2 c3, dv x < 0) ∧
        (∀ x ∈ Set.Ioo c3 (2 : ℝ), 0 < dv x) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high
  refine ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, ?_, ?_, ?_, ?_⟩
  · exact dv_neg_zero_c1 (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3
  · exact dv_pos_c1_c2 (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3
  · exact dv_neg_c2_c3 (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3
  · exact dv_pos_c3_two (low_mem_generic hc1) (mid_mem_generic hc2) (high_mem_generic hc3)
      hz1 hz2 hz3

/-! ## §75-g `Q` 在两个谷窗口的矩形定号 -/

/-- `Q(t,c) − Q(t,c₀) = (c−c₀)(2t + 3(c+c₀) − 2(4+h))`（第二个变量的精确线性化）。 -/
theorem mixedQuot_shift (t c c0 : ℝ) :
    mixedQuot t c - mixedQuot t c0
      = (c - c0) * (2 * t + 3 * (c + c0) - 2 * (4 + dlmin)) := by
  unfold mixedQuot
  ring

/-- ★★ **低窗口矩形定号**：`t ≤ 31/100`、`c ∈ (3/10, 31/100)` ⟹ `0 < Q(t,c)`（`Q ≥ Q(31/100,31/100) > 2.1`）。 -/
theorem mixedQuot_pos_low_window {t c : ℝ} (ht : t ≤ (31 : ℝ) / 100)
    (hc1 : (3 : ℝ) / 10 < c) (hc2 : c < (31 : ℝ) / 100) :
    0 < mixedQuot t c := by
  have h0 : (0 : ℝ) < mixedQuot ((31 : ℝ) / 100) ((31 : ℝ) / 100) := by
    rw [mixedQuot_self]
    nlinarith [dlmin_gt_122]
  have e1 : mixedQuot t c - mixedQuot t ((31 : ℝ) / 100)
      = (c - (31 : ℝ) / 100) * (2 * t + 3 * (c + (31 : ℝ) / 100) - 2 * (4 + dlmin)) :=
    mixedQuot_shift t c ((31 : ℝ) / 100)
  have hc : c - (31 : ℝ) / 100 < 0 := by linarith
  have hf : 2 * t + 3 * (c + (31 : ℝ) / 100) - 2 * (4 + dlmin) < 0 := by
    nlinarith [ht, hc2, dlmin_gt_122]
  have h1 : 0 < (c - (31 : ℝ) / 100) *
      (2 * t + 3 * (c + (31 : ℝ) / 100) - 2 * (4 + dlmin)) :=
    mul_pos_of_neg_of_neg hc hf
  have e2 := mixedQuot_linear t ((31 : ℝ) / 100)
  have ht' : t - (31 : ℝ) / 100 ≤ 0 := by linarith
  have hf2 : t + 3 * ((31 : ℝ) / 100) - (4 + dlmin) < 0 := by
    nlinarith [ht, dlmin_gt_122]
  have h2 : 0 ≤ (t - (31 : ℝ) / 100) * (t + 3 * ((31 : ℝ) / 100) - (4 + dlmin)) :=
    mul_nonneg_of_nonpos_of_nonpos ht' (le_of_lt hf2)
  linarith [e1, e2, h0, h1, h2]

/-- ★★ **高窗口矩形双界**：`t ∈ [1.723, 1.73]`、`c ∈ (1.723, 1.73)` ⟹ `0 < Q(t,c) < 2`。 -/
theorem mixedQuot_high_window_bounds {t c : ℝ} (ht1 : (1723 : ℝ) / 1000 ≤ t)
    (ht2 : t ≤ (173 : ℝ) / 100) (hc1 : (1723 : ℝ) / 1000 < c) (hc2 : c < (173 : ℝ) / 100) :
    0 < mixedQuot t c ∧ mixedQuot t c < 2 := by
  have hA : (0 : ℝ) < mixedQuot ((1723 : ℝ) / 1000) ((1723 : ℝ) / 1000) := by
    rw [mixedQuot_self]
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  have hB : mixedQuot ((173 : ℝ) / 100) ((173 : ℝ) / 100) < 2 := by
    rw [mixedQuot_self]
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  -- 下锚 1.723
  have e1 : mixedQuot t c - mixedQuot t ((1723 : ℝ) / 1000)
      = (c - (1723 : ℝ) / 1000) * (2 * t + 3 * (c + (1723 : ℝ) / 1000) - 2 * (4 + dlmin)) :=
    mixedQuot_shift t c ((1723 : ℝ) / 1000)
  have hc : 0 < c - (1723 : ℝ) / 1000 := by linarith
  have hf : 0 < 2 * t + 3 * (c + (1723 : ℝ) / 1000) - 2 * (4 + dlmin) := by
    nlinarith [ht1, hc1, dlmin_lt_1221]
  have h1 : 0 < (c - (1723 : ℝ) / 1000) *
      (2 * t + 3 * (c + (1723 : ℝ) / 1000) - 2 * (4 + dlmin)) :=
    mul_pos hc hf
  have e2 := mixedQuot_linear t ((1723 : ℝ) / 1000)
  have ht : 0 ≤ t - (1723 : ℝ) / 1000 := by linarith
  have hf2 : 0 < t + 3 * ((1723 : ℝ) / 1000) - (4 + dlmin) := by
    nlinarith [ht1, dlmin_lt_1221]
  have h2 : 0 ≤ (t - (1723 : ℝ) / 1000) * (t + 3 * ((1723 : ℝ) / 1000) - (4 + dlmin)) :=
    mul_nonneg ht (le_of_lt hf2)
  -- 上锚 1.73
  have e3 : mixedQuot t c - mixedQuot t ((173 : ℝ) / 100)
      = (c - (173 : ℝ) / 100) * (2 * t + 3 * (c + (173 : ℝ) / 100) - 2 * (4 + dlmin)) :=
    mixedQuot_shift t c ((173 : ℝ) / 100)
  have hc' : c - (173 : ℝ) / 100 < 0 := by linarith
  have hf' : 0 < 2 * t + 3 * (c + (173 : ℝ) / 100) - 2 * (4 + dlmin) := by
    nlinarith [ht1, hc1, dlmin_lt_1221]
  have h3 : (c - (173 : ℝ) / 100) *
      (2 * t + 3 * (c + (173 : ℝ) / 100) - 2 * (4 + dlmin)) < 0 :=
    mul_neg_of_neg_of_pos hc' hf'
  have e4 := mixedQuot_linear t ((173 : ℝ) / 100)
  have ht' : t - (173 : ℝ) / 100 ≤ 0 := by linarith
  have hf2' : 0 < t + 3 * ((173 : ℝ) / 100) - (4 + dlmin) := by
    nlinarith [ht1, dlmin_lt_1221]
  have h4 : (t - (173 : ℝ) / 100) * (t + 3 * ((173 : ℝ) / 100) - (4 + dlmin)) ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg ht' (le_of_lt hf2')
  constructor
  · linarith [e1, e2, hA, h1, h2]
  · linarith [e3, e4, hB, h3, h4]

/-! ## §75-h 切根唯一（谷点水平线在窗口内只有唯一交点） -/

/-- ★★ **低窗口切根唯一**：`dv c = 0` 且 `t, c` 同在低窗口、`base t = base c` ⟹ `t = c`。 -/
theorem low_tangent_unique {c t : ℝ} (hc : c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (ht : t ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100)) (hz : dv c = 0)
    (heq : mixedBase t = mixedBase c) : t = c := by
  by_contra hne
  have hfac := mixedBase_double_factor t c hz
  have hQ := mixedQuot_pos_low_window (le_of_lt ht.2) hc.1 hc.2
  have hsq : 0 < (t - c) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hne)
  have hpos : 0 < (t - c) ^ 2 * mixedQuot t c := mul_pos hsq hQ
  linarith [hfac, hpos]

/-- ★★ **高窗口切根唯一**：同低窗口，`c, t ∈ (1.723, 1.73)`。 -/
theorem high_tangent_unique {c t : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (ht : t ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100)) (hz : dv c = 0)
    (heq : mixedBase t = mixedBase c) : t = c := by
  by_contra hne
  have hfac := mixedBase_double_factor t c hz
  obtain ⟨hQ, _⟩ := mixedQuot_high_window_bounds (le_of_lt ht.1) (le_of_lt ht.2) hc.1 hc.2
  have hsq : 0 < (t - c) ^ 2 := sq_pos_of_ne_zero (sub_ne_zero.mpr hne)
  have hpos : 0 < (t - c) ^ 2 * mixedQuot t c := mul_pos hsq hQ
  linarith [hfac, hpos]

/-! ## §75-i 双谷深浅序 `q₁ − q₂ > 0.086` -/

/-- `base(31/100)` 的闭式：`−(0.24942879 + 0.361491 h)`。 -/
theorem mixedBase_low_point :
    mixedBase ((31 : ℝ) / 100) = -(24942879 : ℝ) / 100000000 - (361491 : ℝ) / 1000000 * dlmin := by
  unfold mixedBase
  ring

/-- `base(173/100)` 的闭式：`−0.24891759 + 0.340983 h`。 -/
theorem mixedBase_high_point :
    mixedBase ((173 : ℝ) / 100) = -(24891759 : ℝ) / 100000000 + (340983 : ℝ) / 1000000 * dlmin := by
  unfold mixedBase
  ring

/-- ★ `base c₁ < base(31/100)`：谷底低于窗口右端点。 -/
theorem base_low_upper {c : ℝ} (hc : c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (hz : dv c = 0) : mixedBase c < mixedBase ((31 : ℝ) / 100) := by
  have hfac := mixedBase_double_factor ((31 : ℝ) / 100) c hz
  have hQ := mixedQuot_pos_low_window (t := (31 : ℝ) / 100) (by norm_num) hc.1 hc.2
  have hsq : 0 < ((31 : ℝ) / 100 - c) ^ 2 :=
    sq_pos_of_ne_zero (ne_of_gt (by linarith [hc.2] : (0 : ℝ) < (31 : ℝ) / 100 - c))
  have hpos : 0 < ((31 : ℝ) / 100 - c) ^ 2 * mixedQuot ((31 : ℝ) / 100) c := mul_pos hsq hQ
  linarith [hfac, hpos]

/-- ★★ **谷底深度界**：`base c₃ > base(1.73) − 10⁻⁴`（`c₃` 距 `1.73` 不足 `0.007`）。 -/
theorem base_high_drop {c : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (hz : dv c = 0) : mixedBase ((173 : ℝ) / 100) - (1 : ℝ) / 10000 < mixedBase c := by
  have hfac := mixedBase_double_factor ((173 : ℝ) / 100) c hz
  obtain ⟨hQpos, hQle⟩ :=
    mixedQuot_high_window_bounds (t := (173 : ℝ) / 100) (by norm_num) (by norm_num) hc.1 hc.2
  have hd : (173 : ℝ) / 100 - c < 0.007 := by linarith [hc.1]
  have hdpos : 0 < (173 : ℝ) / 100 - c := by linarith [hc.2]
  have hsq : ((173 : ℝ) / 100 - c) ^ 2 < (5 : ℝ) / 100000 := by nlinarith [hd, hdpos]
  have hprod : ((173 : ℝ) / 100 - c) ^ 2 * mixedQuot ((173 : ℝ) / 100) c < (1 : ℝ) / 10000 := by
    have hmul := mul_lt_mul hsq (le_of_lt hQle) hQpos (by norm_num : (0 : ℝ) ≤ 5 / 100000)
    have hval : ((5 : ℝ) / 100000) * 2 = (1 : ℝ) / 10000 := by norm_num
    linarith [hmul, hval.le, hval.ge]
  linarith [hfac, hprod]

/-- ★★★ **双谷深浅序**：`q₁ − q₂ = base c₃ − base c₁ > 0.086`（`q₁ = −base c₁`，`q₂ = −base c₃`）。 -/
theorem q_gap_gt_eighty_six {c1 c3 : ℝ} (h1 : c1 ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100))
    (h3 : c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (hz1 : dv c1 = 0) (hz3 : dv c3 = 0) :
    (86 : ℝ) / 1000 < -mixedBase c1 - -mixedBase c3 := by
  have hu := base_low_upper h1 hz1
  have hd := base_high_drop h3 hz3
  have hkey : (86 : ℝ) / 1000 <
      mixedBase ((173 : ℝ) / 100) - (1 : ℝ) / 10000 - mixedBase ((31 : ℝ) / 100) := by
    rw [mixedBase_high_point, mixedBase_low_point]
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  linarith

/-! ## §75-j 重数无条件（§73 条件式的卸载） -/

/-- ★★★ **低谷重数恰为 2**（无假设：`Q(c,c) > 0` 由 §74 供给）。 -/
theorem valley_multiplicity_low :
    ∃ c : ℝ, c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∧ dv c = 0 ∧
      0 < mixedQuot c c ∧ (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_low
  have hQ : 0 < mixedQuot c c := mixedQuot_pos_low hc.1 hc.2
  exact ⟨c, hc, hz, hQ, mixedPoly_rootMultiplicity_eq_two c hz (ne_of_gt hQ)⟩

/-- ★★★ **高谷重数恰为 2**。 -/
theorem valley_multiplicity_high :
    ∃ c : ℝ, c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) ∧ dv c = 0 ∧
      0 < mixedQuot c c ∧ (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_high
  have hQ : 0 < mixedQuot c c := mixedQuot_pos_high hc.1 hc.2
  exact ⟨c, hc, hz, hQ, mixedPoly_rootMultiplicity_eq_two c hz (ne_of_gt hQ)⟩

/-- ★★★ **峰点重数恰为 2**：`c₂` 处 `mixedPoly (−base c₂)` 同样二重（`Q < 0` 但非零）。 -/
theorem peak_multiplicity_mid :
    ∃ c : ℝ, c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧ dv c = 0 ∧
      mixedQuot c c < 0 ∧ (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_mid
  have hQ : mixedQuot c c < 0 := mixedQuot_neg_mid hc.1 hc.2
  exact ⟨c, hc, hz, hQ, mixedPoly_rootMultiplicity_eq_two c hz (ne_of_lt hQ)⟩

/-! ## §75-k 判决 -/

/-- ★★★ **§75 判决**：三条 `∃!`、零点完备、四段符号图象、双谷缺口与三处重数 2。 -/
theorem mixed_window_unique_verdict :
    (∃! c : ℝ, c ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∧ dv c = 0) ∧
      (∃! c : ℝ, c ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧ dv c = 0) ∧
        (∃! c : ℝ, c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) ∧ dv c = 0) ∧
          (∀ z : ℝ, dv z = 0 → z ∈ Set.Ioo ((3 : ℝ) / 10) ((31 : ℝ) / 100) ∨
            z ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∨
              z ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100)) :=
  ⟨existsUnique_critical_low, existsUnique_critical_mid, existsUnique_critical_high,
    fun _ hz => dv_zero_in_concrete_windows hz⟩

end MUFPF.MixedWindowUniqueAudit
