/-
  §71 外带排除、双谷深浅序与三档根计数（第 122 批）

## 问题

§70 给出「四窗口各至多一根」，但两处仍是采样点口径：
(i) `(−∞,0)` 与 `(2,∞)` 两段外带没有排除，四窗穷尽因此不完整；
(ii) 两个门槛 `q₁ = −base(c₁)`、`q₂ = −base(c₃)` 只以定义式出现，
     `q₂ < q₁`（即 `base c₁ ≤ base c₃`）没有机检，根档跳变因此缺一环。

## 结果

- 外带：`dv < 0`（`t<0`，四负项）、`dv > 0`（`t>2`，`t = 2+s` 展开为四正项），
  由此 `mixedBase` 在 `Iio 0` 严格递减、在 `Ioi 2` 严格递增；`q ≥ 0` 时外带 `mixedChar > 0`，
  实根必落在 `(0,2)` 内 —— 四窗穷尽成立。
- 闭窗单调：四个 `Icc` 窗口的 `Strict*On` 与端点比较（`base c₁ ≤ base t` 于 `[0,c₁]`、
  `base c₁ ≤ base t` 于 `[c₁,c₂]`、`base c₃ ≤ base t` 于 `[c₂,c₃]` 与 `[c₃,2]`）。
- 临界值二次表示：`dv c = 0` ⟹ `4·base c = A c² + B c + C`（`A = −2−3h²/4`、`B = 4+5h/2+3h²/2`、
  `C = −2−5h/2−h²/2`），来源是恒等式 `4·base c − (A c² + B c + C) = dv c · (c − 1 − h/4)`。
- 双谷深浅序：由 `c₁ ≤ 31/100`、`c₃ ≤ 7/4`（`dv` 在 `31/100` 与 `7/4` 为正 + 两窗定号）
  与 `A`、`B` 的 `h` 界（`h ∈ (3/25, 13/100)`）得到 `base c₁ ≤ base c₃`，即 `q₂ ≤ q₁`。
- 三档：`q > q₁` 无实根；`q₂ < q < q₁` 在 `(0,c₁)`、`(c₁,c₂)` 各有一根；
  `q < q₂` 在四窗各有一根。

零 sorry。
-/

import MUFPFormalization.MixedRootBandAudit
import MUFPFormalization.GNBridgeAudit
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Convex.Basic
import Mathlib.Topology.Order.OrderClosed
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

namespace MUFPF.MixedOuterBandAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedRootBandAudit (dv_neg_zero_c1 dv_pos_c1_c2 dv_neg_c2_c3 dv_pos_c3_two
  exists_root_of_ends exists_root_of_ends' mixedBase_pos_of_lt_zero mixedBase_pos_of_two_lt
  mixedBase_pos_between_one mixedBase_zero mixedBase_two mixedBase_half continuous_mixedBase
  deriv_mixedBase_eq)

/-! ## §71-a 框架常数的两个定点界（`B` 的下界与 `A` 的幅度上界要用） -/

/-- `h > 3/25`：`√3 > 43/25` 的直接推论。 -/
theorem dlmin_gt_three_twenty_fifths : (3 / 25 : ℝ) < dlmin := by
  have hs : (43 / 25 : ℝ) < Real.sqrt 3 := by
    have h2 : (43 / 25 : ℝ) ^ 2 < 3 := by norm_num
    exact (Real.lt_sqrt (x := (43 / 25 : ℝ)) (y := (3 : ℝ)) (by norm_num)).2 h2
  unfold MUFPF.GNBridgeAudit.dlmin
  linarith

/-- `h < 13/100`：`√3 < 178/100` 的直接推论。 -/
theorem dlmin_lt_thirteen_hundredths : dlmin < (13 / 100 : ℝ) := by
  have hs : Real.sqrt 3 < (178 / 100 : ℝ) := by
    have h2 : (3 : ℝ) < (178 / 100 : ℝ) ^ 2 := by norm_num
    exact (Real.sqrt_lt (x := (3 : ℝ)) (y := (178 / 100 : ℝ)) (by norm_num) (by norm_num)).2 h2
  unfold MUFPF.GNBridgeAudit.dlmin
  linarith

/-! ## §71-b 外带的导数定号（§70 未覆盖的两段） -/

/-- `t < 0` 时 `dv t < 0`：`4t³`、`−3(4+h)t²`、`2(5+3h)t`、`−(2+2h)` 四项全负。 -/
theorem dv_neg_of_lt_zero {t : ℝ} (ht : t < 0) : dv t < 0 := by
  have ht2 : 0 < t ^ 2 := by nlinarith [ht]
  have ht3 : t ^ 3 < 0 := by nlinarith [ht, ht2]
  have h3p : 0 < 3 * (4 + dlmin) := by nlinarith [dlmin_pos]
  have hm2 : 0 < 3 * (4 + dlmin) * t ^ 2 := by
    have : 0 < (3 * (4 + dlmin)) * t ^ 2 := mul_pos h3p ht2
    linarith
  have h5p : 0 < 2 * (5 + 3 * dlmin) := by nlinarith [dlmin_pos]
  have hm1 : 2 * (5 + 3 * dlmin) * t < 0 := by
    have hpos : 0 < 2 * (5 + 3 * dlmin) := h5p
    have : 2 * (5 + 3 * dlmin) * t < 0 := mul_neg_of_pos_of_neg hpos ht
    linarith
  have hk : 0 < 2 + 2 * dlmin := by nlinarith [dlmin_pos]
  unfold dv
  nlinarith [ht3, hm2, hm1, hk]

/-- `2 < t` 时 `dv t > 0`：令 `t = 2+s`，`dv(2+s) = 4s³ + (12−3h)s² + (10−6h)s + (2−2h)` 四项全正。 -/
theorem dv_pos_of_two_lt {t : ℝ} (ht : 2 < t) : 0 < dv t := by
  set s : ℝ := t - 2 with hsdef
  have hs : 0 < s := by rw [hsdef]; linarith
  have hkey : dv (s + 2)
      = 4 * s ^ 3 + (12 - 3 * dlmin) * s ^ 2 + (10 - 6 * dlmin) * s + (2 - 2 * dlmin) := by
    unfold dv
    ring
  have hts : s + 2 = t := by rw [hsdef]; ring
  rw [hts] at hkey
  have hs2 : 0 < s ^ 2 := by nlinarith [hs]
  have hs3 : 0 < s ^ 3 := by nlinarith [hs, hs2]
  have hc1 : 0 < 12 - 3 * dlmin := by nlinarith [dlmin_lt_half]
  have hc2 : 0 < 10 - 6 * dlmin := by nlinarith [dlmin_lt_half]
  have hc3 : 0 < 2 - 2 * dlmin := by nlinarith [dlmin_lt_half]
  rw [hkey]
  have hA : 0 < (12 - 3 * dlmin) * s ^ 2 := mul_pos hc1 hs2
  have hB : 0 < (10 - 6 * dlmin) * s := mul_pos hc2 hs
  nlinarith [hs3, hA, hB, hc3]

/-! ## §71-c 外带单调（`(−∞,0)` 递减、`(2,∞)` 递增） -/

/-- `(−∞, 0]` 上基式严格递减。 -/
theorem mixedBase_strictAntiOn_Iic_zero :
    StrictAntiOn mixedBase (Set.Iic (0 : ℝ)) := by
  refine strictAntiOn_of_deriv_neg (convex_Iic 0) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Iic] at hx
  rw [deriv_mixedBase_eq]
  exact dv_neg_of_lt_zero hx

/-- `(−∞, 0)` 上基式严格递减（判决用形状）。 -/
theorem mixedBase_strictAntiOn_Iio_zero :
    StrictAntiOn mixedBase (Set.Iio (0 : ℝ)) := by
  exact mixedBase_strictAntiOn_Iic_zero.mono (Set.Iio_subset_Iic le_rfl)

/-- `(2, ∞)` 上基式严格递增。 -/
theorem mixedBase_strictMonoOn_Ioi_two :
    StrictMonoOn mixedBase (Set.Ioi (2 : ℝ)) := by
  refine strictMonoOn_of_deriv_pos (convex_Ioi 2) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Ioi] at hx
  rw [deriv_mixedBase_eq]
  exact dv_pos_of_two_lt hx

/-! ## §71-d 外带无根：`q ≥ 0` 时实根必在 `(0,2)` 内 -/

/-- 外带上基式为正，故 `q ≥ 0` 时 `mixedChar` 在外带为正。 -/
theorem mixedChar_pos_of_outer {b c t : ℝ} (hq : 0 ≤ (b * c) ^ 2)
    (ht : t < 0 ∨ 2 < t) : 0 < mixedBase t + (b * c) ^ 2 := by
  rcases ht with h | h
  · have hpos := mixedBase_pos_of_lt_zero h
    linarith
  · have hpos := mixedBase_pos_of_two_lt h
    linarith

/-- ★ **四窗穷尽**：`0 < q` 且 `mixedChar = 0` ⟹ `t ∈ (0,2)`（§70 的四窗覆盖才完整）。 -/
theorem mixedChar_root_mem_unit {b c t : ℝ} (hbc : 0 < (b * c) ^ 2)
    (hzero : mixedBase t + (b * c) ^ 2 = 0) : t ∈ Set.Ioo (0 : ℝ) 2 := by
  have hq : 0 ≤ (b * c) ^ 2 := le_of_lt hbc
  constructor
  · by_contra hcon
    have hle : t ≤ 0 := not_lt.mp hcon
    rcases lt_or_eq_of_le hle with hlt | heq
    · have hpos := mixedBase_pos_of_lt_zero hlt
      linarith
    · rw [heq, mixedBase_zero] at hzero
      linarith
  · by_contra hcon
    have hle : 2 ≤ t := not_lt.mp hcon
    rcases lt_or_eq_of_le hle with hlt | heq
    · have hpos := mixedBase_pos_of_two_lt hlt
      linarith
    · rw [← heq, mixedBase_two] at hzero
      linarith

/-! ## §71-e 闭窗单调（`Icc` 版本，端点的比较才有依据） -/

/-- `[0,c₁]` 上基式严格递减。 -/
theorem mixedBase_strictAntiOn_zero_c1_Icc {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictAntiOn mixedBase (Set.Icc (0 : ℝ) c1) := by
  refine strictAntiOn_of_deriv_neg (convex_Icc (0 : ℝ) c1) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Icc] at hx
  rw [deriv_mixedBase_eq]
  exact dv_neg_zero_c1 h1 h2 h3 z1 z2 z3 x hx

/-- `[c₁,c₂]` 上基式严格递增。 -/
theorem mixedBase_strictMonoOn_c1_c2_Icc {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictMonoOn mixedBase (Set.Icc c1 c2) := by
  refine strictMonoOn_of_deriv_pos (convex_Icc c1 c2) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Icc] at hx
  rw [deriv_mixedBase_eq]
  exact dv_pos_c1_c2 h1 h2 h3 z1 z2 z3 x hx

/-- `[c₂,c₃]` 上基式严格递减。 -/
theorem mixedBase_strictAntiOn_c2_c3_Icc {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictAntiOn mixedBase (Set.Icc c2 c3) := by
  refine strictAntiOn_of_deriv_neg (convex_Icc c2 c3) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Icc] at hx
  rw [deriv_mixedBase_eq]
  exact dv_neg_c2_c3 h1 h2 h3 z1 z2 z3 x hx

/-- `[c₃,2]` 上基式严格递增。 -/
theorem mixedBase_strictMonoOn_c3_two_Icc {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictMonoOn mixedBase (Set.Icc c3 (2 : ℝ)) := by
  refine strictMonoOn_of_deriv_pos (convex_Icc c3 (2 : ℝ)) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Icc] at hx
  rw [deriv_mixedBase_eq]
  exact dv_pos_c3_two h1 h2 h3 z1 z2 z3 x hx

/-! ## §71-f 四窗的端点下界（每窗的最小值点是 `c₁` 或 `c₃`） -/

theorem mixedBase_c1_le_on_Icc_zero_c1 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t ∈ Set.Icc (0 : ℝ) c1, mixedBase c1 ≤ mixedBase t := by
  have hanti := (mixedBase_strictAntiOn_zero_c1_Icc h1 h2 h3 z1 z2 z3).antitoneOn
  intro t ht
  rcases lt_or_eq_of_le ht.2 with hlt | heq
  · exact (antitoneOn_iff_forall_lt.1 hanti) ht ⟨le_of_lt h1.1, le_rfl⟩ hlt
  · simp only [← heq, le_rfl]

theorem mixedBase_c1_le_on_Icc_c1_c2 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t ∈ Set.Icc c1 c2, mixedBase c1 ≤ mixedBase t := by
  have hmono := (mixedBase_strictMonoOn_c1_c2_Icc h1 h2 h3 z1 z2 z3).monotoneOn
  intro t ht
  rcases lt_or_eq_of_le ht.1 with hlt | heq
  · exact (monotoneOn_iff_forall_lt.1 hmono) ⟨le_rfl, by linarith [h1.2, h2.1]⟩ ht hlt
  · simp only [heq, le_rfl]

theorem mixedBase_c3_le_on_Icc_c2_c3 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t ∈ Set.Icc c2 c3, mixedBase c3 ≤ mixedBase t := by
  have hanti := (mixedBase_strictAntiOn_c2_c3_Icc h1 h2 h3 z1 z2 z3).antitoneOn
  intro t ht
  rcases lt_or_eq_of_le ht.2 with hlt | heq
  · exact (antitoneOn_iff_forall_lt.1 hanti) ht ⟨by linarith [h2.2, dlmin_lt_half, h3.1], le_rfl⟩ hlt
  · simp only [← heq, le_rfl]

theorem mixedBase_c3_le_on_Icc_c3_two {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t ∈ Set.Icc c3 (2 : ℝ), mixedBase c3 ≤ mixedBase t := by
  have hmono := (mixedBase_strictMonoOn_c3_two_Icc h1 h2 h3 z1 z2 z3).monotoneOn
  intro t ht
  rcases lt_or_eq_of_le ht.1 with hlt | heq
  · exact (monotoneOn_iff_forall_lt.1 hmono) ⟨le_rfl, le_of_lt h3.2⟩ ht hlt
  · rw [heq]

/-! ## §71-g 临界值的二次表示（`dv c = 0` 处基式降为二次） -/

/-- ★ **临界值二次表示**：恒等式 `4·base c − (A c² + B c + C) = dv c · (c − 1 − h/4)`，故
`dv c = 0` 时 `4·base c = A c² + B c + C`。 -/
theorem critical_value_quadratic {c : ℝ} (hz : dv c = 0) :
    4 * mixedBase c
      = (-2 - (3 / 4) * dlmin ^ 2) * c ^ 2
        + (4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2) * c
        + (-2 - (5 / 2) * dlmin - (1 / 2) * dlmin ^ 2) := by
  have h : 4 * mixedBase c
      - ((-2 - (3 / 4) * dlmin ^ 2) * c ^ 2
        + (4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2) * c
        + (-2 - (5 / 2) * dlmin - (1 / 2) * dlmin ^ 2))
      = dv c * (c - 1 - dlmin / 4) := by
    unfold mixedBase dv
    ring
  have hz' : dv c * (c - 1 - dlmin / 4) = 0 := by
    rw [hz]
    ring
  linarith

/-! ## §71-h 两个定位点（`c₁ ≤ 31/100`、`c₃ ≤ 7/4`） -/

/-- `dv (31/100) > 0`（采样点，符号对 `h ∈ (3/25, 13/100)` 稳定）。 -/
theorem dv_31_100_pos : 0 < dv ((31 : ℝ) / 100) := by
  unfold dv
  nlinarith [dlmin_gt_three_twenty_fifths, dlmin_lt_thirteen_hundredths]

/-- `dv (7/4) > 0`（同上）。 -/
theorem dv_seven_quarters_pos : 0 < dv ((7 : ℝ) / 4) := by
  unfold dv
  nlinarith [dlmin_gt_three_twenty_fifths, dlmin_lt_thirteen_hundredths]

/-! ## §71-i 双谷深浅序：`base c₁ ≤ base c₃`（即 `q₂ ≤ q₁`） -/

/-- ★★ **双谷深浅序**：第一谷比第二谷更深。 -/
theorem mixedBase_c1_le_c3 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    mixedBase c1 ≤ mixedBase c3 := by
  have hc1_le : c1 ≤ (31 : ℝ) / 100 := by
    by_contra hcon
    have hlt : (31 : ℝ) / 100 < c1 := not_le.mp hcon
    have hmem : ((31 : ℝ) / 100) ∈ Set.Ioo (0 : ℝ) c1 := ⟨by norm_num, hlt⟩
    have hneg := dv_neg_zero_c1 h1 h2 h3 z1 z2 z3 ((31 : ℝ) / 100) hmem
    linarith [dv_31_100_pos]
  have hc3_le : c3 ≤ (7 : ℝ) / 4 := by
    by_contra hcon
    have hlt : (7 : ℝ) / 4 < c3 := not_le.mp hcon
    have hmem : ((7 : ℝ) / 4) ∈ Set.Ioo c2 c3 := ⟨by linarith [h2.2, dlmin_lt_half], hlt⟩
    have hneg := dv_neg_c2_c3 h1 h2 h3 z1 z2 z3 ((7 : ℝ) / 4) hmem
    linarith [dv_seven_quarters_pos]
  have e1 := critical_value_quadratic (c := c1) z1
  have e3 := critical_value_quadratic (c := c3) z3
  have hsq : dlmin ^ 2 ≤ ((13 : ℝ) / 100) ^ 2 :=
    pow_le_pow_left₀ (le_of_lt dlmin_pos) (le_of_lt dlmin_lt_thirteen_hundredths) 2
  have hK : 2 + (3 / 4) * dlmin ^ 2 ≤ 2 + (3 / 4) * ((13 : ℝ) / 100) ^ 2 := by
    nlinarith [hsq]
  have hS : c1 + c3 ≤ (31 : ℝ) / 100 + (7 : ℝ) / 4 := by linarith
  have hS0 : (0 : ℝ) ≤ c1 + c3 := by linarith [h1.1, h3.1]
  have hK0 : (0 : ℝ) ≤ 2 + (3 / 4) * ((13 : ℝ) / 100) ^ 2 := by norm_num
  have hprod : (2 + (3 / 4) * dlmin ^ 2) * (c1 + c3)
      ≤ (2 + (3 / 4) * ((13 : ℝ) / 100) ^ 2) * ((31 : ℝ) / 100 + (7 : ℝ) / 4) :=
    mul_le_mul hK hS hS0 hK0
  have hgap : (2 + (3 / 4) * ((13 : ℝ) / 100) ^ 2) * ((31 : ℝ) / 100 + (7 : ℝ) / 4)
      < 4 + (5 / 2) * ((3 : ℝ) / 25) := by norm_num
  have hB : 4 + (5 / 2) * ((3 : ℝ) / 25) ≤ 4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2 := by
    have hsq0 : (0 : ℝ) ≤ (3 / 2) * dlmin ^ 2 := by
      have : (0 : ℝ) ≤ dlmin ^ 2 := by positivity
      nlinarith
    nlinarith [dlmin_gt_three_twenty_fifths]
  have hbr : 0 < (4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2)
      - (2 + (3 / 4) * dlmin ^ 2) * (c1 + c3) := by linarith
  have hkey : 4 * mixedBase c1 - 4 * mixedBase c3
      = (c1 - c3) * ((4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2)
        - (2 + (3 / 4) * dlmin ^ 2) * (c1 + c3)) := by
    rw [e1, e3]
    ring
  have hneg : c1 - c3 < 0 := by linarith [h1.2, h3.1]
  have hmul : (c1 - c3) * ((4 + (5 / 2) * dlmin + (3 / 2) * dlmin ^ 2)
      - (2 + (3 / 4) * dlmin ^ 2) * (c1 + c3)) < 0 :=
    mul_neg_of_neg_of_pos hneg hbr
  rw [← hkey] at hmul
  linarith

/-- 第一谷为负（`q₁ > 0`）：`base c₁ ≤ base (1/2) = −(3/16+3h/8)`。 -/
theorem mixedBase_c1_neg {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    mixedBase c1 < 0 := by
  have hle := mixedBase_c1_le_on_Icc_c1_c2 h1 h2 h3 z1 z2 z3 ((1 : ℝ) / 2)
    ⟨le_of_lt h1.2, by linarith [h2.1]⟩
  rw [mixedBase_half] at hle
  have : -(3 / 16 + 3 * dlmin / 8) < 0 := by nlinarith [dlmin_pos]
  linarith

/-- 第二谷为负（`q₂ > 0`）：`base c₃ ≤ base 2 = 0`。 -/
theorem mixedBase_c3_neg {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    mixedBase c3 < 0 := by
  have hlt := mixedBase_strictMonoOn_c3_two_Icc h1 h2 h3 z1 z2 z3
    ⟨le_rfl, le_of_lt h3.2⟩ ⟨le_of_lt h3.2, le_rfl⟩ h3.2
  rwa [mixedBase_two] at hlt

/-! ## §71-j 单位区间上的整体下界与三档根计数 -/

/-- ★ **整体下界**：`[0,2]` 上基式不低于第一谷。 -/
theorem mixedBase_ge_c1_on_unit {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    (hc13 : mixedBase c1 ≤ mixedBase c3) :
    ∀ t ∈ Set.Icc (0 : ℝ) 2, mixedBase c1 ≤ mixedBase t := by
  intro t ht
  by_cases hA : t ≤ c1
  · exact mixedBase_c1_le_on_Icc_zero_c1 h1 h2 h3 z1 z2 z3 t ⟨ht.1, hA⟩
  · have hA' : c1 < t := not_le.mp hA
    by_cases hB : t ≤ c2
    · exact mixedBase_c1_le_on_Icc_c1_c2 h1 h2 h3 z1 z2 z3 t ⟨le_of_lt hA', hB⟩
    · have hB' : c2 < t := not_le.mp hB
      by_cases hC : t ≤ c3
      · have hval := mixedBase_c3_le_on_Icc_c2_c3 h1 h2 h3 z1 z2 z3 t ⟨le_of_lt hB', hC⟩
        linarith
      · have hC' : c3 < t := not_le.mp hC
        have hval := mixedBase_c3_le_on_Icc_c3_two h1 h2 h3 z1 z2 z3 t ⟨le_of_lt hC', ht.2⟩
        linarith

/-- ★ **第一档**：`q > q₁`（即 `0 < base c₁ + q`）时整条实轴无根。 -/
theorem mixedChar_no_root_above {c1 c2 c3 b c : ℝ} (hq : 0 < (b * c) ^ 2)
    (hmin : 0 < mixedBase c1 + (b * c) ^ 2)
    (hc13 : mixedBase c1 ≤ mixedBase c3)
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t : ℝ, mixedBase t + (b * c) ^ 2 ≠ 0 := by
  intro t hzero
  by_cases ht0 : t < 0
  · have hpos := mixedChar_pos_of_outer (b := b) (c := c) (t := t) (le_of_lt hq) (Or.inl ht0)
    linarith
  · have ht0' : (0 : ℝ) ≤ t := not_lt.mp ht0
    by_cases ht2 : 2 < t
    · have hpos := mixedChar_pos_of_outer (b := b) (c := c) (t := t) (le_of_lt hq) (Or.inr ht2)
      linarith
    · have ht2' : t ≤ 2 := not_lt.mp ht2
      have hge := mixedBase_ge_c1_on_unit h1 h2 h3 z1 z2 z3 hc13 t ⟨ht0', ht2'⟩
      linarith

/-- ★ **第二档**：`q₂ < q < q₁` 时 `(0,c₁)` 与 `(c₁,c₂)` 各有一根。 -/
theorem mixedChar_two_roots_between {c1 c2 c3 b c : ℝ} (hq : 0 < (b * c) ^ 2)
    (h3n : mixedBase c3 + (b * c) ^ 2 < 0)
    (h1n : mixedBase c1 + (b * c) ^ 2 < 0)
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin)) :
    (∃ s ∈ Set.Ioo (0 : ℝ) c1, mixedBase s + (b * c) ^ 2 = 0) ∧
      (∃ u ∈ Set.Ioo c1 c2, mixedBase u + (b * c) ^ 2 = 0) := by
  constructor
  · have hcont : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc (0 : ℝ) c1) :=
      (continuous_mixedBase.add continuous_const).continuousOn
    obtain ⟨x, hx, hx0⟩ := exists_root_of_ends' (q := (b * c) ^ 2) h1.1 hcont
      (by rw [mixedBase_zero]; linarith) h1n
    exact ⟨x, hx, hx0⟩
  · have hcont : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc c1 c2) :=
      (continuous_mixedBase.add continuous_const).continuousOn
    have hpos : 0 < mixedBase c2 + (b * c) ^ 2 := by
      have hb := mixedBase_pos_between_one h2.1 h2.2
      linarith
    obtain ⟨x, hx, hx0⟩ := exists_root_of_ends (a := c1) (b := c2) (q := (b * c) ^ 2) (by linarith [h1.2, h2.1]) hcont h1n hpos
    exact ⟨x, hx, hx0⟩

/-- ★ **第三档**：`q < q₂` 时四窗各有一根。 -/
theorem mixedChar_four_roots_below {c1 c2 c3 b c : ℝ} (hq : 0 < (b * c) ^ 2)
    (h3n : mixedBase c3 + (b * c) ^ 2 < 0)
    (hc13 : mixedBase c1 ≤ mixedBase c3)
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2) :
    (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * c) ^ 2 = 0) ∧
      (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * c) ^ 2 = 0) ∧
      (∃ x3 ∈ Set.Ioo c2 c3, mixedBase x3 + (b * c) ^ 2 = 0) ∧
      (∃ x4 ∈ Set.Ioo c3 (2 : ℝ), mixedBase x4 + (b * c) ^ 2 = 0) := by
  have h1n : mixedBase c1 + (b * c) ^ 2 < 0 := by linarith
  have hcont1 : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc (0 : ℝ) c1) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont2 : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc c1 c2) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont3 : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc c2 c3) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont4 : ContinuousOn (fun x : ℝ => mixedBase x + (b * c) ^ 2) (Set.Icc c3 (2 : ℝ)) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hc2pos : 0 < mixedBase c2 + (b * c) ^ 2 := by
    have hb := mixedBase_pos_between_one h2.1 h2.2
    linarith
  have h2pos : 0 < mixedBase 2 + (b * c) ^ 2 := by
    rw [mixedBase_two]
    linarith
  refine ⟨?_, ?_, ?_, ?_⟩
  · obtain ⟨x, hx, hx0⟩ := exists_root_of_ends' (q := (b * c) ^ 2) h1.1 hcont1
      (by rw [mixedBase_zero]; linarith) h1n
    exact ⟨x, hx, hx0⟩
  · obtain ⟨x, hx, hx0⟩ := exists_root_of_ends (a := c1) (b := c2) (q := (b * c) ^ 2) (by linarith [h1.2, h2.1]) hcont2 h1n hc2pos
    exact ⟨x, hx, hx0⟩
  · obtain ⟨x, hx, hx0⟩ :=
      exists_root_of_ends' (a := c2) (b := c3) (q := (b * c) ^ 2) (by linarith [h2.2, dlmin_lt_half, h3.1]) hcont3 hc2pos h3n
    exact ⟨x, hx, hx0⟩
  · obtain ⟨x, hx, hx0⟩ := exists_root_of_ends (a := c3) (b := (2 : ℝ)) (q := (b * c) ^ 2) h3.2 hcont4 h3n h2pos
    exact ⟨x, hx, hx0⟩

/-- ★★ **判决**：外带形状、双谷深浅序、两谷为负 —— 三档计数的全部前置。 -/
theorem mixed_outer_band_verdict {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictAntiOn mixedBase (Set.Iio (0 : ℝ)) ∧
      StrictMonoOn mixedBase (Set.Ioi (2 : ℝ)) ∧
      mixedBase c1 ≤ mixedBase c3 ∧
      mixedBase c1 < 0 ∧ mixedBase c3 < 0 :=
  ⟨mixedBase_strictAntiOn_Iio_zero, mixedBase_strictMonoOn_Ioi_two,
    mixedBase_c1_le_c3 h1 h2 h3 z1 z2 z3,
    mixedBase_c1_neg h1 h2 h3 z1 z2 z3,
    mixedBase_c3_neg h1 h2 h3 z1 z2 z3⟩

end MUFPF.MixedOuterBandAudit
