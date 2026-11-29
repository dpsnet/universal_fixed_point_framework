/-
MUFPF · 逆向约束审计 §77：阈值下沉与根集闭合

第 128 批。承 §76（`MixedTierThresholdAudit`）：`q₁`、`q₂` 已有双侧有理界，但两条窄带
`[0.2072, 0.2075]`、`[0.2935, 0.2936]` 仍未判定，阈值粒度被 `h` 的形式窗口
`(0.122, 0.1221)`（宽 `1e-4`）卡住——`base` 随 `h` 漂移 `≈ 0.36·Δh ≈ 3.6e-5`。

本模块做四件事：

1. 把 `h` 收紧三个数量级：`√3` 两端由 `1.73205 / 1.732051` 夹住，得
   `h ∈ (14641/120000, 244017/2000000)`（宽 `1.67e-7`）；
2. 上窗再收紧到 `(1.7239, 1.724)`（宽 `1e-4`），使 `c₃` 的 Taylor 余项降到 `~2e-8`；
3. 阈值下沉到 `7e-7` 粒度：`q₁ ∈ (0.2935556, 0.2935563)`、`q₂ ∈ (0.2073837, 0.2073844)`
   （余量均 `≥ 2.8e-7`），三档随之细化，两条空档从 `1e-4 / 3e-4` 压到 `7e-7`；
4. 根集闭合：`dvPoly.IsRoot r ↔ r = c₁ ∨ r = c₂ ∨ r = c₃`，
   于是 `dvPoly.roots.toFinset = {c₁, c₂, c₃}`、`dv` 在 `(0,2)` 外无零点、实根恰三。

零 sorry；全部数值先经 pyenv 3.11.8 网格证伪再机检。
-/
import MUFPFormalization.MixedTierThresholdAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.style.haveILetI false

namespace MUFPF.MixedTierRefineAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv dvPoly dvPoly_eval dvPoly_ne_zero continuous_dv)
open MUFPF.MixedRootBandAudit (dv_zero_cases mixedBase_zero mixedBase_two
  mixedBase_pos_between_one mixedBase_pos_of_lt_zero mixedBase_pos_of_two_lt
  mixedBase_strictAntiOn_zero_c1 mixedBase_strictMonoOn_c1_c2
  exists_root_of_ends exists_root_of_ends' continuous_mixedBase)
open MUFPF.MixedTaylorAudit (mixedQuot mixedBase_double_factor)
open MUFPF.MixedOuterBandAudit (mixedBase_c1_le_c3 mixedBase_c3_le_on_Icc_c2_c3
  mixedBase_c3_le_on_Icc_c3_two mixedBase_c3_neg mixedChar_four_roots_below)
open MUFPF.MixedWindowUniqueAudit (dlmin_gt_122 dlmin_lt_1221
  existsUnique_critical_mid mixedQuot_pos_low_window mixedQuot_high_window_bounds
  low_mem_generic mid_mem_generic high_mem_generic)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight mixedQuot_low_tight_le
  mixedBase_global_min critical_tight_pack high_mem_tight mem_dvPoly_roots
  dvPoly_roots_card_three)
open Polynomial

/-! ## §77-a `h` 的二次收紧：`√3` 到 `1e-6` 级 -/

/-- `√3 > 1.73205`（`1.73205² = 2.9999972025 < 3`）。 -/
theorem sqrt3_gt_173205 : (173205 : ℝ) / 100000 < Real.sqrt 3 :=
  (Real.lt_sqrt (by norm_num)).2 (by norm_num)

/-- `√3 < 1.732051`（`1.732051² = 3.0000006666 > 3`）。 -/
theorem sqrt3_lt_1732051 : Real.sqrt 3 < (1732051 : ℝ) / 1000000 := by
  rw [Real.sqrt_lt' (by norm_num)]
  norm_num

/-- `h > 14641/120000 = 0.12200833…`。 -/
theorem dlmin_gt_fine : (14641 : ℝ) / 120000 < dlmin := by
  unfold dlmin
  linarith [sqrt3_gt_173205]

/-- `h < 244017/2000000 = 0.1220085`。 -/
theorem dlmin_lt_fine : dlmin < (244017 : ℝ) / 2000000 := by
  unfold dlmin
  linarith [sqrt3_lt_1732051]

/-- ★★ **`h` 的细界**（宽 `1.67e-7`，比 §75 的 `1e-4` 窄三个数量级）。 -/
theorem dlmin_fine_bounds :
    (14641 : ℝ) / 120000 < dlmin ∧ dlmin < (244017 : ℝ) / 2000000 :=
  ⟨dlmin_gt_fine, dlmin_lt_fine⟩

/-! ## §77-b 上窗再收紧：`c₃ ∈ (1.7239, 1.724)` -/

/-- `dv(1.7239) < 0`。 -/
theorem dv_17239_neg : dv ((17239 : ℝ) / 10000) < 0 := by
  unfold dv
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- `0 < dv(1.724)`。 -/
theorem dv_1724_pos : 0 < dv ((1724 : ℝ) / 1000) := by
  unfold dv
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- ★★ 宽度 `1e-4` 的上窗内有临界点（比 §75 的 `7e-3` 窄 70 倍）。 -/
theorem exists_critical_high_tighter :
    ∃ c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000)) :=
    continuous_dv.continuousOn
  have himg :=
    intermediate_value_Ioo (show (17239 : ℝ) / 10000 ≤ (1724 : ℝ) / 1000 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((17239 : ℝ) / 10000)) (dv ((1724 : ℝ) / 1000)) :=
    ⟨dv_17239_neg, dv_1724_pos⟩
  simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem

/-- 细上窗落在 §70 的通用上窗口 `(17/10, 173/100)` 内。 -/
theorem high_mem_tighter {c : ℝ} (hc : c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000)) :
    c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) :=
  ⟨by linarith [hc.1], by linarith [hc.2]⟩

/-! ## §77-c 两个锚点在 `h` 细窗内的有理区间 -/

/-- ★ **`−base(0.3068) ∈ (0.2935558, 0.29355596)`**（`h` 全域）。 -/
theorem neg_base_3068_bounds :
    (2935558 : ℝ) / 10000000 < -mixedBase ((3068 : ℝ) / 10000) ∧
      -mixedBase ((3068 : ℝ) / 10000) < (29355596 : ℝ) / 100000000 := by
  have h1 : (2935558 : ℝ) / 10000000 < -mixedBase ((3068 : ℝ) / 10000) := by
    unfold mixedBase
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  have h2 : -mixedBase ((3068 : ℝ) / 10000) < (29355596 : ℝ) / 100000000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  exact ⟨h1, h2⟩

/-- ★ **`−base(1.724) ∈ (0.2073839, 0.2073841)`**（`h` 全域）。 -/
theorem neg_base_1724_bounds :
    (2073839 : ℝ) / 10000000 < -mixedBase ((1724 : ℝ) / 1000) ∧
      -mixedBase ((1724 : ℝ) / 1000) < (2073841 : ℝ) / 10000000 := by
  have h1 : (2073839 : ℝ) / 10000000 < -mixedBase ((1724 : ℝ) / 1000) := by
    unfold mixedBase
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  have h2 : -mixedBase ((1724 : ℝ) / 1000) < (2073841 : ℝ) / 10000000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  exact ⟨h1, h2⟩

/-! ## §77-d `q₁`、`q₂` 的 `7e-7` 级区间 -/

/-- ★★★ **`q₁` 上界（细）**：`−base c₁ < 0.2935563`。 -/
theorem q1_fine_upper {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) : -mixedBase c < (2935563 : ℝ) / 10000000 := by
  have hfac := mixedBase_double_factor ((3068 : ℝ) / 10000) c hz
  have hQ : mixedQuot ((3068 : ℝ) / 10000) c < 2.2 :=
    mixedQuot_low_tight_le (by norm_num) (by norm_num) hc.1 hc.2
  have hQpos : 0 < mixedQuot ((3068 : ℝ) / 10000) c :=
    mixedQuot_pos_low_window (t := (3068 : ℝ) / 10000) (by norm_num)
      (by linarith [hc.1]) (by linarith [hc.2])
  have hdiff : (0 : ℝ) < (3068 : ℝ) / 10000 - c := by linarith [hc.2]
  have hdiffle : (3068 : ℝ) / 10000 - c < (1 : ℝ) / 10000 := by linarith [hc.1]
  have hsq : ((3068 : ℝ) / 10000 - c) ^ 2 < (1 : ℝ) / 100000000 := by
    nlinarith [hdiff, hdiffle]
  have hsq0 : (0 : ℝ) < ((3068 : ℝ) / 10000 - c) ^ 2 := sq_pos_of_ne_zero (ne_of_gt hdiff)
  have h1 : ((3068 : ℝ) / 10000 - c) ^ 2 * mixedQuot ((3068 : ℝ) / 10000) c
      ≤ ((3068 : ℝ) / 10000 - c) ^ 2 * 2.2 :=
    mul_le_mul_of_nonneg_left (le_of_lt hQ) (le_of_lt hsq0)
  have hdrop : ((3068 : ℝ) / 10000 - c) ^ 2 * mixedQuot ((3068 : ℝ) / 10000) c
      < (22 : ℝ) / 1000000000 := by
    have h2 : ((3068 : ℝ) / 10000 - c) ^ 2 * 2.2 < (22 : ℝ) / 1000000000 := by
      nlinarith [hsq]
    linarith [h1, h2]
  have hpoint := (neg_base_3068_bounds).2
  linarith [hfac, hdrop, hpoint]

/-- ★★★ **`q₁` 下界（细）**：`0.2935556 < −base c₁`。 -/
theorem q1_fine_lower {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) : (2935556 : ℝ) / 10000000 < -mixedBase c := by
  have hfac := mixedBase_double_factor ((3068 : ℝ) / 10000) c hz
  have hQ : 0 < mixedQuot ((3068 : ℝ) / 10000) c :=
    mixedQuot_pos_low_window (t := (3068 : ℝ) / 10000) (by norm_num)
      (by linarith [hc.1]) (by linarith [hc.2])
  have hsq : 0 < ((3068 : ℝ) / 10000 - c) ^ 2 :=
    sq_pos_of_ne_zero (ne_of_gt (by linarith [hc.2] : (0 : ℝ) < (3068 : ℝ) / 10000 - c))
  have hpos : 0 < ((3068 : ℝ) / 10000 - c) ^ 2 * mixedQuot ((3068 : ℝ) / 10000) c :=
    mul_pos hsq hQ
  have hpoint := (neg_base_3068_bounds).1
  linarith [hfac, hpos, hpoint]

/-- ★★★ **`q₁` 细区间**：`q₁ = −base c₁ ∈ (0.2935556, 0.2935563)`（宽 `7e-7`）。 -/
theorem q1_fine_bounds {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) :
    (2935556 : ℝ) / 10000000 < -mixedBase c ∧ -mixedBase c < (2935563 : ℝ) / 10000000 :=
  ⟨q1_fine_lower hc hz, q1_fine_upper hc hz⟩

/-- ★★★ **`q₂` 上界（细）**：`−base c₃ < 0.2073844`。 -/
theorem q2_fine_upper {c : ℝ} (hc : c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (hz : dv c = 0) : -mixedBase c < (2073844 : ℝ) / 10000000 := by
  have hfac := mixedBase_double_factor ((1724 : ℝ) / 1000) c hz
  obtain ⟨hQpos, hQ⟩ :=
    mixedQuot_high_window_bounds (t := (1724 : ℝ) / 1000) (c := c) (by norm_num) (by norm_num)
      (by linarith [hc.1]) (by linarith [hc.2])
  have hdiff : (0 : ℝ) < (1724 : ℝ) / 1000 - c := by linarith [hc.2]
  have hdiffle : (1724 : ℝ) / 1000 - c < (1 : ℝ) / 10000 := by linarith [hc.1]
  have hsq : ((1724 : ℝ) / 1000 - c) ^ 2 < (1 : ℝ) / 100000000 := by
    nlinarith [hdiff, hdiffle]
  have hsq0 : (0 : ℝ) < ((1724 : ℝ) / 1000 - c) ^ 2 := sq_pos_of_ne_zero (ne_of_gt hdiff)
  have h1 : ((1724 : ℝ) / 1000 - c) ^ 2 * mixedQuot ((1724 : ℝ) / 1000) c
      ≤ ((1724 : ℝ) / 1000 - c) ^ 2 * 2 :=
    mul_le_mul_of_nonneg_left (le_of_lt hQ) (le_of_lt hsq0)
  have hdrop : ((1724 : ℝ) / 1000 - c) ^ 2 * mixedQuot ((1724 : ℝ) / 1000) c
      < (2 : ℝ) / 100000000 := by
    have h2 : ((1724 : ℝ) / 1000 - c) ^ 2 * 2 < (2 : ℝ) / 100000000 := by
      nlinarith [hsq]
    linarith [h1, h2]
  have hpoint := (neg_base_1724_bounds).2
  linarith [hfac, hdrop, hpoint]

/-- ★★★ **`q₂` 下界（细）**：`0.2073837 < −base c₃`。 -/
theorem q2_fine_lower {c : ℝ} (hc : c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (hz : dv c = 0) : (2073837 : ℝ) / 10000000 < -mixedBase c := by
  have hfac := mixedBase_double_factor ((1724 : ℝ) / 1000) c hz
  obtain ⟨hQpos, -⟩ :=
    mixedQuot_high_window_bounds (t := (1724 : ℝ) / 1000) (c := c) (by norm_num) (by norm_num)
      (by linarith [hc.1]) (by linarith [hc.2])
  have hsq : 0 < ((1724 : ℝ) / 1000 - c) ^ 2 :=
    sq_pos_of_ne_zero (ne_of_gt (by linarith [hc.2] : (0 : ℝ) < (1724 : ℝ) / 1000 - c))
  have hpos : 0 < ((1724 : ℝ) / 1000 - c) ^ 2 * mixedQuot ((1724 : ℝ) / 1000) c :=
    mul_pos hsq hQpos
  have hpoint := (neg_base_1724_bounds).1
  linarith [hfac, hpos, hpoint]

/-- ★★★ **`q₂` 细区间**：`q₂ = −base c₃ ∈ (0.2073837, 0.2073844)`（宽 `7e-7`）。 -/
theorem q2_fine_bounds {c : ℝ} (hc : c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (hz : dv c = 0) :
    (2073837 : ℝ) / 10000000 < -mixedBase c ∧ -mixedBase c < (2073844 : ℝ) / 10000000 :=
  ⟨q2_fine_lower hc hz, q2_fine_upper hc hz⟩

/-! ## §77-e 三档下沉：阈值 `7e-7` 粒度 -/

/-- ★★★ **第一档（细阈值）**：`(b·d)² ≥ 0.2935563` 时整条实轴无根。 -/
theorem tier_no_roots_fine {b d : ℝ} (hbc : (2935563 : ℝ) / 10000000 ≤ (b * d) ^ 2) :
    ∀ t : ℝ, mixedBase t + (b * d) ^ 2 ≠ 0 := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hmin⟩ := critical_tight_pack
  have hq1 : -mixedBase c1 < (2935563 : ℝ) / 10000000 := q1_fine_upper hc1 hz1
  intro t hzero
  have hpos : 0 < mixedBase c1 + (b * d) ^ 2 := by linarith
  have hge : mixedBase c1 ≤ mixedBase t := hmin t
  linarith

/-- ★★★ **第三档（细阈值）**：`0 < (b·d)² < 0.2073837` 时四窗各有一根。 -/
theorem tier_four_roots_fine {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hq : (b * d) ^ 2 < (2073837 : ℝ) / 10000000) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (∃ x3 ∈ Set.Ioo c2 c3, mixedBase x3 + (b * d) ^ 2 = 0) ∧
                    (∃ x4 ∈ Set.Ioo c3 (2 : ℝ), mixedBase x4 + (b * d) ^ 2 = 0) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tighter hc3)
  have h3n : mixedBase c3 + (b * d) ^ 2 < 0 := by
    have hlow := q2_fine_lower hc3 hz3
    linarith
  have hc13 := mixedBase_c1_le_c3 h1g h2g h3g hz1 hz2 hz3
  have hroots := mixedChar_four_roots_below hbc h3n hc13 h1g h2g h3g
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hroots⟩

/-- ★★★ **第二档（细阈值）**：`0.2073844 < (b·d)² < 0.2935556` 时前两窗各一根、其余无根。 -/
theorem tier_two_roots_fine {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hlo : (2073844 : ℝ) / 10000000 < (b * d) ^ 2)
    (hhi : (b * d) ^ 2 < (2935556 : ℝ) / 10000000) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (Set.InjOn mixedBase (Set.Ioo (0 : ℝ) c1)) ∧
                    (Set.InjOn mixedBase (Set.Ioo c1 c2)) ∧
                      (∀ y : ℝ, mixedBase y + (b * d) ^ 2 = 0 →
                        y ∈ Set.Ioo (0 : ℝ) c1 ∨ y ∈ Set.Ioo c1 c2) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tighter hc3)
  have hq1 : mixedBase c1 + (b * d) ^ 2 < 0 := by
    have hu := q1_fine_lower hc1 hz1
    linarith
  have hq2 : mixedBase c3 + (b * d) ^ 2 > 0 := by
    have hu := q2_fine_upper hc3 hz3
    linarith
  have hc2pos : 0 < mixedBase c2 + (b * d) ^ 2 := by
    have hp := mixedBase_pos_between_one h2g.1 h2g.2
    linarith
  have hz0 : 0 < mixedBase 0 + (b * d) ^ 2 := by
    rw [mixedBase_zero]
    linarith
  have hcont1 : ContinuousOn (fun x : ℝ => mixedBase x + (b * d) ^ 2) (Set.Icc (0 : ℝ) c1) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont2 : ContinuousOn (fun x : ℝ => mixedBase x + (b * d) ^ 2) (Set.Icc c1 c2) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  obtain ⟨x1, hx1, hx1z⟩ := exists_root_of_ends' h1g.1 hcont1 hz0 hq1
  obtain ⟨x2, hx2, hx2z⟩ :=
    exists_root_of_ends (a := c1) (b := c2) (by linarith [h1g.2, h2g.1]) hcont2 hq1 hc2pos
  have hno : ∀ y : ℝ, mixedBase y + (b * d) ^ 2 = 0 →
      y ∈ Set.Ioo (0 : ℝ) c1 ∨ y ∈ Set.Ioo c1 c2 := by
    intro y hy
    rcases lt_trichotomy y 0 with hy0 | hy0 | hy0
    · have hp := mixedBase_pos_of_lt_zero hy0
      linarith
    · rw [hy0, mixedBase_zero] at hy
      linarith
    · rcases lt_trichotomy y c1 with h1l | h1l | h1l
      · exact Or.inl ⟨hy0, h1l⟩
      · rw [h1l] at hy
        linarith
      · rcases lt_trichotomy y c2 with h2l | h2l | h2l
        · exact Or.inr ⟨h1l, h2l⟩
        · rw [h2l] at hy
          linarith
        · have hge : mixedBase c3 ≤ mixedBase y := by
            by_cases h3l : y ≤ c3
            · exact mixedBase_c3_le_on_Icc_c2_c3 h1g h2g h3g hz1 hz2 hz3 y
                ⟨le_of_lt h2l, h3l⟩
            · have h3gt : c3 < y := not_le.mp h3l
              by_cases h4 : y ≤ 2
              · exact mixedBase_c3_le_on_Icc_c3_two h1g h2g h3g hz1 hz2 hz3 y ⟨le_of_lt h3gt, h4⟩
              · have h4gt : 2 < y := not_le.mp h4
                have hpos := mixedBase_pos_of_two_lt h4gt
                have hc3neg := mixedBase_c3_neg h1g h2g h3g hz1 hz2 hz3
                linarith
          linarith
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3,
    ⟨x1, hx1, hx1z⟩, ⟨x2, hx2, hx2z⟩,
    (mixedBase_strictAntiOn_zero_c1 h1g h2g h3g hz1 hz2 hz3).injOn,
    (mixedBase_strictMonoOn_c1_c2 h1g h2g h3g hz1 hz2 hz3).injOn, hno⟩

/-! ## §77-f 根集闭合：`dv` 的实零点恰是三个临界点 -/

/-- ★★★ **根集的集合等式**：`dvPoly.IsRoot r ↔ r = c₁ ∨ r = c₂ ∨ r = c₃`。 -/
theorem dvPoly_root_iff_three {c1 c2 c3 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hc2 : c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ r : ℝ, dvPoly.IsRoot r ↔ r = c1 ∨ r = c2 ∨ r = c3 := by
  intro r
  constructor
  · intro hr
    have hz : dv r = 0 := by
      have h := hr
      rw [Polynomial.IsRoot, dvPoly_eval] at h
      exact h
    exact dv_zero_cases
      (h1 := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩)
      (h2 := ⟨hc2.1, by linarith [dlmin_gt_fine, hc2.2]⟩)
      (h3 := ⟨by linarith [hc3.1], by linarith [hc3.2]⟩) z1 z2 z3 hz
  · intro h
    rcases h with h | h | h
    · rw [h]
      rw [Polynomial.IsRoot, dvPoly_eval]
      exact z1
    · rw [h]
      rw [Polynomial.IsRoot, dvPoly_eval]
      exact z2
    · rw [h]
      rw [Polynomial.IsRoot, dvPoly_eval]
      exact z3

/-- ★★★ **`dv_v` 的实零点全在 `(0,2)`**：`dvPoly.IsRoot r` ⟹ `r ∈ (0,2)`。 -/
theorem dvPoly_root_in_unit {c1 c2 c3 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hc2 : c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    {r : ℝ} (hr : dvPoly.IsRoot r) : r ∈ Set.Ioo (0 : ℝ) 2 := by
  have h := (dvPoly_root_iff_three hc1 hc2 hc3 z1 z2 z3 r).1 hr
  rcases h with h | h | h
  · rw [h]
    exact ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  · rw [h]
    exact ⟨by linarith [hc2.1], by linarith [hc2.2]⟩
  · rw [h]
    exact ⟨by linarith [hc3.1], by linarith [hc3.2]⟩

/-- ★★★ **`dvPoly` 的实根集恰为三点集**：`dvPoly.roots.toFinset = {c₁, c₂, c₃}`。 -/
theorem dvPoly_roots_toFinset_eq {c1 c2 c3 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hc2 : c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10))
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    dvPoly.roots.toFinset = ({c1, c2, c3} : Finset ℝ) := by
  ext r
  rw [Multiset.mem_toFinset, Polynomial.mem_roots dvPoly_ne_zero]
  rw [dvPoly_root_iff_three hc1 hc2 hc3 z1 z2 z3 r]
  simp only [Finset.mem_insert, Finset.mem_singleton]

/-! ## §77-g 判决 -/

/-- ★★★ **§77 判决**：`h` 细界、`q₁/q₂` 的 `7e-7` 级区间、两条空档宽度与根集等式。 -/
theorem tier_refine_verdict :
    ((14641 : ℝ) / 120000 < dlmin ∧ dlmin < (244017 : ℝ) / 2000000) ∧
      (∃ c : ℝ, c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧ dv c = 0 ∧
        (2935556 : ℝ) / 10000000 < -mixedBase c ∧
          -mixedBase c < (2935563 : ℝ) / 10000000) ∧
        (∃ c : ℝ, c ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧ dv c = 0 ∧
          (2073837 : ℝ) / 10000000 < -mixedBase c ∧
            -mixedBase c < (2073844 : ℝ) / 10000000) ∧
          ((2935563 : ℝ) / 10000000 - (2935556 : ℝ) / 10000000 < (1 : ℝ) / 1000000 ∧
            (2073844 : ℝ) / 10000000 - (2073837 : ℝ) / 10000000 < (1 : ℝ) / 1000000) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  exact ⟨dlmin_fine_bounds,
    ⟨c1, hc1, hz1, (q1_fine_bounds hc1 hz1).1, (q1_fine_bounds hc1 hz1).2⟩,
    ⟨c3, hc3, hz3, (q2_fine_bounds hc3 hz3).1, (q2_fine_bounds hc3 hz3).2⟩,
    ⟨by norm_num, by norm_num⟩⟩

end MUFPF.MixedTierRefineAudit
