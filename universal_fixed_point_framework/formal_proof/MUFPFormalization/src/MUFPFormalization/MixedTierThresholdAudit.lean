import MUFPFormalization.MixedWindowUniqueAudit
import MUFPFormalization.MixedOuterBandAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

/-!
# §76 三档根计数的有理阈值化：`q₁/q₂` 双侧界、全轴极小与根集基数恰 3

§75 收紧了 `h`、把 `∃!` 入库，但仍缺三样：`q₁` 的**上界**（只有单侧界时阈值写不出）、
`q₂` 的**下界**（同理）、以及 `mixedBase` 在**全轴**上的极小（§71 只覆盖 `[0,2]`）。
本模块补齐这三样，并把 §71 的三档计数改写成**有理阈值**：

- `q₁ = −base c₁ ∈ (0.2935, 0.2936)`：把 `c₁` 收进宽度 `1e-4` 的窗口
  `(0.3067, 0.3068)`，用 `c₁` 处 Taylor 的二次余项把 `|base c₁ − base(0.3068)|`
  压到 `2.5e-8` 以下（`Q < 2.2`、`(Δ)² < 1e-8`）。
- `q₂ = −base c₃ ∈ (0.2072, 0.2075)`：下界改用**严格**的 `base c₃ < base(1.73)`
  （§75 的 `base_high_drop` 只给 `1e-4` 单向界），上界仍用同一条 Taylor。
- 全轴极小：`t < 0`、`t > 2` 上 `base > 0`（四因子同号），`[0,2]` 上由 §71 的
  `mixedBase_ge_c1_on_unit` 接住 ⟹ `base c₁` 是整条实轴的最小值。
- 三档（阈值全为有理数）`(b·d)² ≥ 0.2936` 无根 / `0 < (b·d)² < 0.2072` 四根 /
  `0.2075 < (b·d)² < 0.2935` 恰两前窗根且其余无根。
- 中窗反向：`dv c = 0`、`c ∈ (1, 11/10)` ⟹ `base c > 0`，故 `q < 0` 才能让 `c` 成根。
- `dvPoly.roots.toFinset.card = 3`：`≤ 3` 是 §69，`≥ 3` 由三个互异临界点给出。
-/

namespace MUFPF.MixedTierThresholdAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv dvPoly dvPoly_eval dvPoly_ne_zero continuous_dv)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_two mixedBase_pos_between_one
  mixedBase_pos_of_lt_zero mixedBase_pos_of_two_lt
  mixedBase_strictAntiOn_zero_c1 mixedBase_strictMonoOn_c1_c2
  exists_root_of_ends exists_root_of_ends' continuous_mixedBase)
open MUFPF.MixedTaylorAudit (mixedQuot mixedBase_double_factor)
open MUFPF.MixedOuterBandAudit (mixedBase_c1_neg mixedBase_c3_neg mixedBase_c1_le_c3
  mixedBase_c1_le_on_Icc_zero_c1 mixedBase_c1_le_on_Icc_c1_c2
  mixedBase_c3_le_on_Icc_c2_c3 mixedBase_c3_le_on_Icc_c3_two
  mixedBase_ge_c1_on_unit mixedChar_four_roots_below)
open MUFPF.MixedWindowUniqueAudit (dlmin_gt_122 dlmin_lt_1221 existsUnique_critical_low
  existsUnique_critical_mid existsUnique_critical_high exists_critical_high_tight
  mixedQuot_pos_low_window mixedQuot_high_window_bounds base_high_drop
  low_mem_generic mid_mem_generic high_mem_generic)
open Polynomial

/-! ## §76-a 低窗口二次收紧：`c₁ ∈ (0.3067, 0.3068)` -/

/-- `dv(0.3067) < 0`。 -/
theorem dv_3067_neg : dv ((3067 : ℝ) / 10000) < 0 := by
  unfold dv
  nlinarith [dlmin_gt_122, dlmin_lt_1221]

/-- `0 < dv(0.3068)`。 -/
theorem dv_3068_pos : 0 < dv ((3068 : ℝ) / 10000) := by
  unfold dv
  nlinarith [dlmin_gt_122, dlmin_lt_1221]

/-- ★★ 宽度 `1e-4` 的低窗口内有临界点。 -/
theorem exists_critical_low_tight :
    ∃ c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000), dv c = 0 := by
  have hcont : ContinuousOn dv (Set.Icc ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000)) :=
    continuous_dv.continuousOn
  have himg :=
    intermediate_value_Ioo (show (3067 : ℝ) / 10000 ≤ (3068 : ℝ) / 10000 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv ((3067 : ℝ) / 10000)) (dv ((3068 : ℝ) / 10000)) :=
    ⟨dv_3067_neg, dv_3068_pos⟩
  simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem

/-- `Q` 在紧低窗口的矩形上小于 `2.2`（Taylor 余项界的系数）。 -/
theorem mixedQuot_low_tight_le {t c : ℝ} (ht1 : (3067 : ℝ) / 10000 < t)
    (ht2 : t ≤ (3068 : ℝ) / 10000) (hc1 : (3067 : ℝ) / 10000 < c)
    (hc2 : c < (3068 : ℝ) / 10000) : mixedQuot t c < 2.2 := by
  unfold mixedQuot
  nlinarith [ht1, ht2, hc1, hc2, dlmin_gt_122, dlmin_lt_1221]

/-- ★★★ **`q₁` 的上界**：`−base c₁ < 0.2936`。 -/
theorem q1_upper {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) : -mixedBase c < (2936 : ℝ) / 10000 := by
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
      < (25 : ℝ) / 1000000000 := by
    have h2 : ((3068 : ℝ) / 10000 - c) ^ 2 * 2.2 < (25 : ℝ) / 1000000000 := by
      nlinarith [hsq]
    linarith [h1, h2]
  have hpoint : -mixedBase ((3068 : ℝ) / 10000) < (293595 : ℝ) / 1000000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  linarith [hfac, hdrop, hpoint]

/-- ★★ **`q₁` 的下界**：`0.2935 < −base c₁`（谷底低于左锚 `base(0.3067)`）。 -/
theorem q1_lower {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) : (2935 : ℝ) / 10000 < -mixedBase c := by
  have hfac := mixedBase_double_factor ((3067 : ℝ) / 10000) c hz
  have hQ : 0 < mixedQuot ((3067 : ℝ) / 10000) c :=
    mixedQuot_pos_low_window (t := (3067 : ℝ) / 10000) (by norm_num)
      (by linarith [hc.1]) (by linarith [hc.2])
  have hsq : 0 < ((3067 : ℝ) / 10000 - c) ^ 2 :=
    sq_pos_of_ne_zero (ne_of_lt (by linarith [hc.1] : (3067 : ℝ) / 10000 - c < 0))
  have hpos : 0 < ((3067 : ℝ) / 10000 - c) ^ 2 * mixedQuot ((3067 : ℝ) / 10000) c :=
    mul_pos hsq hQ
  have hpoint : -mixedBase ((3067 : ℝ) / 10000) > (2935 : ℝ) / 10000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  linarith [hfac, hpos, hpoint]

/-- ★★★ **`q₁` 区间**：`q₁ = −base c₁ ∈ (0.2935, 0.2936)`。 -/
theorem q1_bounds {c : ℝ} (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hz : dv c = 0) :
    (2935 : ℝ) / 10000 < -mixedBase c ∧ -mixedBase c < (2936 : ℝ) / 10000 :=
  ⟨q1_lower hc hz, q1_upper hc hz⟩

/-! ## §76-b `q₂` 的双侧界 -/

/-- ★★ **`q₂` 的下界**：`0.2072 < −base c₃`（`base c₃ < base(1.73)`，严格）。 -/
theorem q2_lower {c : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (hz : dv c = 0) : (2072 : ℝ) / 10000 < -mixedBase c := by
  have hfac := mixedBase_double_factor ((173 : ℝ) / 100) c hz
  obtain ⟨hQpos, -⟩ :=
    mixedQuot_high_window_bounds (t := (173 : ℝ) / 100) (by norm_num) (by norm_num) hc.1 hc.2
  have hdpos : 0 < (173 : ℝ) / 100 - c := by linarith [hc.2]
  have hsq : 0 < ((173 : ℝ) / 100 - c) ^ 2 := sq_pos_of_ne_zero (ne_of_gt hdpos)
  have hpos : 0 < ((173 : ℝ) / 100 - c) ^ 2 * mixedQuot ((173 : ℝ) / 100) c :=
    mul_pos hsq hQpos
  have hpoint : -mixedBase ((173 : ℝ) / 100) > (2072 : ℝ) / 10000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  linarith [hfac, hpos, hpoint]

/-- ★★ **`q₂` 的上界**：`−base c₃ < 0.2075`。 -/
theorem q2_upper {c : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (hz : dv c = 0) : -mixedBase c < (2075 : ℝ) / 10000 := by
  have hdr := base_high_drop hc hz
  have hpoint : -mixedBase ((173 : ℝ) / 100) < (2074 : ℝ) / 10000 := by
    unfold mixedBase
    nlinarith [dlmin_gt_122, dlmin_lt_1221]
  linarith [hdr, hpoint]

/-- ★★★ **`q₂` 区间**：`q₂ = −base c₃ ∈ (0.2072, 0.2075)`。 -/
theorem q2_bounds {c : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100))
    (hz : dv c = 0) :
    (2072 : ℝ) / 10000 < -mixedBase c ∧ -mixedBase c < (2075 : ℝ) / 10000 :=
  ⟨q2_lower hc hz, q2_upper hc hz⟩

/-! ## §76-c 全轴极小与紧窗口打包 -/

/-- 紧上窗口 `(1723/1000, 173/100)` 落在 §70 的通用上窗口 `(17/10, 173/100)` 内。 -/
theorem high_mem_tight {c : ℝ} (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100)) :
    c ∈ Set.Ioo ((17 : ℝ) / 10) ((173 : ℝ) / 100) :=
  ⟨by linarith [hc.1], hc.2⟩

/-- ★★ **全轴极小**：`base c₁` 是 `mixedBase` 在整个实轴上的最小值。 -/
theorem mixedBase_global_min {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ t : ℝ, mixedBase c1 ≤ mixedBase t := by
  intro t
  have hc1neg : mixedBase c1 < 0 := mixedBase_c1_neg h1 h2 h3 z1 z2 z3
  by_cases ht : t < 0
  · have := mixedBase_pos_of_lt_zero ht
    linarith
  · have ht' : (0 : ℝ) ≤ t := not_lt.mp ht
    by_cases h2t : 2 < t
    · have := mixedBase_pos_of_two_lt h2t
      linarith
    · exact mixedBase_ge_c1_on_unit h1 h2 h3 z1 z2 z3
        (mixedBase_c1_le_c3 h1 h2 h3 z1 z2 z3) t ⟨ht', not_lt.mp h2t⟩

/-- ★★★ **紧窗口三临界点打包**：低/中/高三点（低、高为紧窗口）+ 全轴极小。 -/
theorem critical_tight_pack :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∀ t : ℝ, mixedBase c1 ≤ mixedBase t) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tight
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tight hc3)
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3,
    mixedBase_global_min h1g h2g (high_mem_generic (high_mem_tight hc3)) hz1 hz2 hz3⟩

/-! ## §76-d 三档根计数的有理阈值 -/

/-- ★★★ **第一档（有理阈值）**：`(b·d)² ≥ 0.2936` 时整条实轴无根。 -/
theorem tier_no_roots {b d : ℝ} (hbc : (2936 : ℝ) / 10000 ≤ (b * d) ^ 2) :
    ∀ t : ℝ, mixedBase t + (b * d) ^ 2 ≠ 0 := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hmin⟩ := critical_tight_pack
  have hq1 : -mixedBase c1 < (2936 : ℝ) / 10000 := q1_upper hc1 hz1
  intro t hzero
  have hpos : 0 < mixedBase c1 + (b * d) ^ 2 := by linarith
  have hge : mixedBase c1 ≤ mixedBase t := hmin t
  linarith

/-- ★★★ **第三档（有理阈值）**：`0 < (b·d)² < 0.2072` 时四窗各有一根。 -/
theorem tier_four_roots {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hq : (b * d) ^ 2 < (2072 : ℝ) / 10000) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (∃ x3 ∈ Set.Ioo c2 c3, mixedBase x3 + (b * d) ^ 2 = 0) ∧
                    (∃ x4 ∈ Set.Ioo c3 (2 : ℝ), mixedBase x4 + (b * d) ^ 2 = 0) := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, -⟩ := critical_tight_pack
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tight hc3)
  have h3n : mixedBase c3 + (b * d) ^ 2 < 0 := by
    have hlow := q2_lower hc3 hz3
    linarith
  have hc13 := mixedBase_c1_le_c3 h1g h2g h3g hz1 hz2 hz3
  have hroots := mixedChar_four_roots_below hbc h3n hc13 h1g h2g h3g
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hroots⟩

/-- ★★★ **第二档（有理阈值）**：`0.2075 < (b·d)² < 0.2935` 时前两窗各恰一根，其余无根。 -/
theorem tier_two_roots {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hlo : (2075 : ℝ) / 10000 < (b * d) ^ 2) (hhi : (b * d) ^ 2 < (2935 : ℝ) / 10000) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (Set.InjOn mixedBase (Set.Ioo (0 : ℝ) c1)) ∧
                    (Set.InjOn mixedBase (Set.Ioo c1 c2)) ∧
                      (∀ y : ℝ, mixedBase y + (b * d) ^ 2 = 0 →
                        y ∈ Set.Ioo (0 : ℝ) c1 ∨ y ∈ Set.Ioo c1 c2) := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, -⟩ := critical_tight_pack
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tight hc3)
  have hq1 : mixedBase c1 + (b * d) ^ 2 < 0 := by
    have hu := q1_lower hc1 hz1
    linarith
  have hq2 : mixedBase c3 + (b * d) ^ 2 > 0 := by
    have hu := q2_upper hc3 hz3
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

/-! ## §76-e 中窗反向：`q < 0` 是 `c₂` 成根的必要条件 -/

/-- ★ **中窗临界值为正**：`c ∈ (1, 11/10)` 且 `dv c = 0` ⟹ `base c > 0`。 -/
theorem mid_base_pos {c : ℝ} (hc1 : (1 : ℝ) < c) (hc2 : c < (11 : ℝ) / 10)
    (hz : dv c = 0) : 0 < mixedBase c :=
  mixedBase_pos_between_one hc1 (by linarith [dlmin_gt_122, hc2])

/-- ★★ **中窗必有 `q < 0`**：`base c + q = 0` 且 `c` 是峰值点 ⟹ `q < 0`。 -/
theorem mid_root_forces_neg {c q : ℝ} (hc1 : (1 : ℝ) < c) (hc2 : c < (11 : ℝ) / 10)
    (hz : dv c = 0) (hroot : mixedBase c + q = 0) : q < 0 := by
  have hp := mid_base_pos hc1 hc2 hz
  linarith

/-- ★★ **`q ≥ 0` 时中窗无根**（对耦合模方 `q = (b·d)²` 直接可用）。 -/
theorem mid_no_root_nonneg {c b d : ℝ} (hc1 : (1 : ℝ) < c) (hc2 : c < (11 : ℝ) / 10)
    (hz : dv c = 0) (hq : 0 ≤ (b * d) ^ 2) :
    mixedBase c + (b * d) ^ 2 ≠ 0 := by
  intro hzero
  have hn := mid_root_forces_neg (q := (b * d) ^ 2) hc1 hc2 hz hzero
  linarith

/-! ## §76-f 根集基数恰 3 -/

/-- `dv` 的零点都是 `dvPoly` 的根（进 `roots.toFinset`）。 -/
theorem mem_dvPoly_roots {c : ℝ} (hz : dv c = 0) : c ∈ dvPoly.roots.toFinset := by
  rw [Multiset.mem_toFinset, Polynomial.mem_roots dvPoly_ne_zero]
  simp only [Polynomial.IsRoot, dvPoly_eval, hz]

/-- ★★★ **根集基数恰为 3**（`≤ 3` 由 `natDegree = 3`，`≥ 3` 由三个互异临界点）。 -/
theorem dvPoly_roots_card_three : dvPoly.roots.toFinset.card = 3 := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, -⟩ := critical_tight_pack
  have h12 : c1 ≠ c2 := by linarith [hc1.2, hc2.1]
  have h13 : c1 ≠ c3 := by linarith [hc1.2, hc3.1]
  have h23 : c2 ≠ c3 := by linarith [hc2.2, hc3.1]
  have hcard : ({c1, c2, c3} : Finset ℝ).card = 3 := by
    rw [Finset.card_insert_of_notMem (by simp [h12, h13]),
      Finset.card_insert_of_notMem (by simp [h23]), Finset.card_singleton]
  have hsub : ({c1, c2, c3} : Finset ℝ) ⊆ dvPoly.roots.toFinset := by
    intro x hx
    rcases Finset.mem_insert.mp hx with h | hx'
    · rw [h]; exact mem_dvPoly_roots hz1
    · rcases Finset.mem_insert.mp hx' with h | hx''
      · rw [h]; exact mem_dvPoly_roots hz2
      · rw [Finset.mem_singleton.mp hx'']; exact mem_dvPoly_roots hz3
  have hge : 3 ≤ dvPoly.roots.toFinset.card := by
    have hle := Finset.card_le_card hsub
    rw [hcard] at hle
    exact hle
  have hle3 := MUFPF.MixedDerivativeAudit.dvPoly_roots_card
  omega

/-! ## §76-g 判决 -/

/-- ★★★ **§76 判决**：`q₁/q₂` 的紧区间、全轴极小、三档有理阈值与根集基数 3。 -/
theorem tier_threshold_verdict :
    (∃ c1 c2 c3 : ℝ,
        c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
          dv c1 = 0 ∧ (2935 : ℝ) / 10000 < -mixedBase c1 ∧
            -mixedBase c1 < (2936 : ℝ) / 10000 ∧
              (∀ t : ℝ, mixedBase c1 ≤ mixedBase t)) ∧
      (∃ c3 : ℝ, c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧ dv c3 = 0 ∧
        (2072 : ℝ) / 10000 < -mixedBase c3 ∧ -mixedBase c3 < (2075 : ℝ) / 10000) ∧
        (∀ b d : ℝ, (2936 : ℝ) / 10000 ≤ (b * d) ^ 2 →
          ∀ t : ℝ, mixedBase t + (b * d) ^ 2 ≠ 0) ∧
          dvPoly.roots.toFinset.card = 3 := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hmin⟩ := critical_tight_pack
  exact ⟨⟨c1, c2, c3, hc1, hz1, (q1_bounds hc1 hz1).1, (q1_bounds hc1 hz1).2, hmin⟩,
    ⟨c3, hc3, hz3, (q2_bounds hc3 hz3).1, (q2_bounds hc3 hz3).2⟩,
    fun b d hq => tier_no_roots hq, dvPoly_roots_card_three⟩

end MUFPF.MixedTierThresholdAudit
