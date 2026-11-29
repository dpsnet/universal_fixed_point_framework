import MUFPFormalization.MixedPeakAnchorAudit
import MUFPFormalization.MixedOuterBandAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §80 水平集重数口径与切根水平的三根谱

`§73.7` 与 `§79.7` 留下的开口是：切根水平（方程 `base t = p₂`，即 `q = −p₂`）
此前只记「3 根」，而这是**互异根计数**；按重数应为 4（`c₂` 是二重切根）。
本模块把这条口径机检化，并把三根谱的两支外根用区间夹住：

- `mixedQuot_level_iff`：`dv c = 0` 时 `base t = base c ⟺ t = c ∨ Q(t,c) = 0`——
  水平集逐点分解成「顶点本身」+「二次商式的零点」。
- `mixedQuot_three_roots`：商式 `Q(·,c)` 是货真价实的二次式（至多两个零点），
  故水平集互异根 `≤ 1 + 2 = 3`。
- `low/high_tangent_multiplicity_two`：三个临界水平各自的顶点根重数都为 2
  （`mixedPoly_rootMultiplicity_eq_two` 的三个实例；第三个水平的非零判据来自
  `Q(c,c) > 0`，中窗的来自 §79 的 `Q ∈ (−1.0002, −0.9998)`）。
- `existsUnique_level_root_low/high`：另外两支单根分别落在 `(−1/100, 0)` 与
  `(2, 21/10)`，且各自唯一（靠 `(−∞,0)` 严格递减、`(2,∞)` 严格递增）。
-/

namespace MUFPF.MixedMultiplicityAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open Polynomial
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedQuotPoly mixedQuotPoly_eval
  mixedBase_double_factor mixedPoly mixedPoly_eval mixedPoly_double_factor_poly
  mixedPoly_rootMultiplicity_eq_two)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_two continuous_mixedBase)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine exists_critical_high_tighter)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight)
open MUFPF.MixedWindowUniqueAudit (existsUnique_critical_mid mid_mem_generic)
open MUFPF.MixedOuterBandAudit (mixedBase_strictAntiOn_Iio_zero mixedBase_strictMonoOn_Ioi_two)
open MUFPF.MixedPeakAnchorAudit (exists_critical_mid_tight p2_bounds mid_quot_self_bounds)

/-! ## §80-a 水平集的因子分离：`base t = base c ⟺ t = c ∨ Q(t,c) = 0` -/

/-- ★★ **水平集分解**：`dv c = 0` 时 `base t − base c = 0 ⟺ t = c ∨ Q(t,c) = 0`。 -/
theorem mixedQuot_level_iff (c t : ℝ) (hz : dv c = 0) :
    mixedBase t - mixedBase c = 0 ↔ t = c ∨ mixedQuot t c = 0 := by
  have hfac := mixedBase_double_factor t c hz
  constructor
  · intro h
    rw [hfac, mul_eq_zero] at h
    rcases h with h | h
    · left
      have hsub : t - c = 0 := sq_eq_zero_iff.mp h
      linarith
    · right
      exact h
  · intro h
    rw [hfac]
    rcases h with rfl | h
    · simp
    · simp [h]

/-- ★★ **顶点以外的水平点都落在商式上**：`t ≠ c` 且 `base t = base c` ⟹ `Q(t,c) = 0`。 -/
theorem mixedQuot_level_ne_vertex {c t : ℝ} (hz : dv c = 0) (hne : t ≠ c)
    (heq : mixedBase t = mixedBase c) : mixedQuot t c = 0 := by
  have h0 : mixedBase t - mixedBase c = 0 := by linarith
  rcases (mixedQuot_level_iff c t hz).mp h0 with h | h
  · exact absurd h hne
  · exact h

/-- ★★ **二次商式至多两根（求和式）**：两点都是零点且互异 ⟹ 两根之和 `= −(2c − (4+h))`。 -/
theorem mixedQuot_two_roots_sum {c t1 t2 : ℝ}
    (h1 : mixedQuot t1 c = 0) (h2 : mixedQuot t2 c = 0) (hne : t1 ≠ t2) :
    t1 + t2 + (2 * c - (4 + dlmin)) = 0 := by
  have hfac : mixedQuot t1 c - mixedQuot t2 c
      = (t1 - t2) * (t1 + t2 + (2 * c - (4 + dlmin))) := by
    unfold mixedQuot
    ring
  have hzero : (t1 - t2) * (t1 + t2 + (2 * c - (4 + dlmin))) = 0 := by
    rw [← hfac]
    rw [h1, h2]
    ring
  rcases mul_eq_zero.mp hzero with h | h
  · exact absurd (sub_eq_zero.mp h) hne
  · exact h

/-- ★★★ **商式至多两根（三根必有重合）**：`Q(·,c)` 的三个零点中必有两个相等。 -/
theorem mixedQuot_three_roots {c t1 t2 t3 : ℝ}
    (h1 : mixedQuot t1 c = 0) (h2 : mixedQuot t2 c = 0) (h3 : mixedQuot t3 c = 0) :
    t1 = t2 ∨ t2 = t3 ∨ t1 = t3 := by
  by_cases h12 : t1 = t2
  · exact Or.inl h12
  by_cases h23 : t2 = t3
  · exact Or.inr (Or.inl h23)
  by_cases h13 : t1 = t3
  · exact Or.inr (Or.inr h13)
  have s12 := mixedQuot_two_roots_sum h1 h2 h12
  have s23 := mixedQuot_two_roots_sum h2 h3 h23
  exact absurd (by linarith : t1 = t3) h13

/-! ## §80-b 三个临界水平的重数一律为 2 -/

/-- ★★ 低窗顶点处商式为正（`Q(c₁,c₁) > 2`，故非零）。 -/
theorem low_quot_self_pos {c : ℝ}
    (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000)) :
    (2 : ℝ) < mixedQuot c c := by
  rw [mixedQuot_self]
  nlinarith [hc.1, hc.2, dlmin_gt_fine, dlmin_lt_fine,
    sq_nonneg (c - ((3068 : ℝ) / 10000))]

/-- ★★ 高窗顶点处商式为正（`Q(c₃,c₃) > 1.8`，故非零）。 -/
theorem high_quot_self_pos {c : ℝ}
    (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((1725 : ℝ) / 1000)) :
    (1.8 : ℝ) < mixedQuot c c := by
  rw [mixedQuot_self]
  nlinarith [hc.1, hc.2, dlmin_gt_fine, dlmin_lt_fine,
    sq_nonneg (c - ((1723 : ℝ) / 1000))]

/-- ★★★ **低窗切根重数为 2**：`q = −q₁` 处 `c₁` 是二重根。 -/
theorem low_tangent_multiplicity_two {c : ℝ}
    (hc : c ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000)) (hz : dv c = 0) :
    (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  have hQ : mixedQuot c c ≠ 0 := ne_of_gt (by linarith [low_quot_self_pos hc])
  exact mixedPoly_rootMultiplicity_eq_two c hz hQ

/-- ★★★ **高窗切根重数为 2**：`q = −q₂` 处 `c₃` 是二重根。 -/
theorem high_tangent_multiplicity_two {c : ℝ}
    (hc : c ∈ Set.Ioo ((1723 : ℝ) / 1000) ((1725 : ℝ) / 1000)) (hz : dv c = 0) :
    (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  have hQ : mixedQuot c c ≠ 0 := ne_of_gt (by linarith [high_quot_self_pos hc])
  exact mixedPoly_rootMultiplicity_eq_two c hz hQ

/-- ★★★ **中窗切根重数为 2**：`q = −p₂` 处 `c₂` 是二重根（`Q(c₂,c₂) < 0`）。 -/
theorem mid_tangent_multiplicity_two {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 := by
  have hQneg : mixedQuot c c < 0 := by linarith [(mid_quot_self_bounds hc).2]
  have hQ : mixedQuot c c ≠ 0 := ne_of_lt hQneg
  exact mixedPoly_rootMultiplicity_eq_two c hz hQ

/-- ★★ **切根水平的双因子形式**：`mixedPoly (−p₂) = (X − C c₂)²·Q_{c₂}`。 -/
theorem level_p2_factor_poly {c : ℝ} (hz : dv c = 0) :
    mixedPoly (-mixedBase c) = (X - C c) ^ 2 * mixedQuotPoly c :=
  mixedPoly_double_factor_poly c hz

/-! ## §80-c 两支外根：区间夹与唯一性 -/

/-- `base(−1/100) > 0.00370775`（四个负因子之积）。 -/
theorem mixedBase_neg_small_lower :
    (0.00370775 : ℝ) < mixedBase (-(1 / 100 : ℝ)) := by
  unfold mixedBase
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- `base(21/10) > 0.00370775`（`0.231·(1.1 − h)`）。 -/
theorem mixedBase_high_lower :
    (0.00370775 : ℝ) < mixedBase ((21 : ℝ) / 10) := by
  unfold mixedBase
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- ★★ 负轴一支：`(−1/100, 0)` 内存在 `base t = base c₂` 的点（介值定理）。 -/
theorem exists_level_root_low {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃ t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ), mixedBase t = mixedBase c := by
  have hcont : ContinuousOn (fun t : ℝ => -(mixedBase t) + mixedBase c)
      (Set.Icc (-(1 / 100 : ℝ)) (0 : ℝ)) :=
    (continuous_mixedBase.neg.add continuous_const).continuousOn
  have himg := intermediate_value_Ioo
    (show -(1 / 100 : ℝ) ≤ (0 : ℝ) by norm_num) hcont
  have hleft : -(mixedBase (-(1 / 100 : ℝ))) + mixedBase c < 0 := by
    have h := mixedBase_neg_small_lower
    have h2 := (p2_bounds hc hz).2
    linarith
  have hright : (0 : ℝ) < -(mixedBase (0 : ℝ)) + mixedBase c := by
    rw [mixedBase_zero]
    linarith [p2_bounds hc hz]
  have hmem : (0 : ℝ) ∈ Set.Ioo (-(mixedBase (-(1 / 100 : ℝ))) + mixedBase c)
      (-(mixedBase (0 : ℝ)) + mixedBase c) := ⟨hleft, hright⟩
  obtain ⟨t, ht, htz⟩ :=
    show ∃ x ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ), -(mixedBase x) + mixedBase c = 0 from by
      simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem
  exact ⟨t, ht, by linarith⟩

/-- ★★★ 负轴一支唯一：`(−1/100, 0)` 内 `base t = base c₂` 的点还存在且唯一。 -/
theorem existsUnique_level_root_low {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃! t : ℝ, t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ) ∧ mixedBase t = mixedBase c := by
  obtain ⟨t0, ht0, heq0⟩ := exists_level_root_low hc hz
  refine ⟨t0, ⟨ht0, heq0⟩, ?_⟩
  intro y hy
  have hinj : Set.InjOn mixedBase (Set.Iio (0 : ℝ)) :=
    mixedBase_strictAntiOn_Iio_zero.injOn
  exact hinj hy.1.2 ht0.2 (hy.2.trans heq0.symm)

/-- ★★ 高外窗一支：`(2, 21/10)` 内存在 `base t = base c₂` 的点（介值定理）。 -/
theorem exists_level_root_high {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃ t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10), mixedBase t = mixedBase c := by
  have hcont : ContinuousOn (fun t : ℝ => mixedBase t - mixedBase c)
      (Set.Icc (2 : ℝ) ((21 : ℝ) / 10)) :=
    (continuous_mixedBase.sub continuous_const).continuousOn
  have himg := intermediate_value_Ioo
    (show (2 : ℝ) ≤ (21 : ℝ) / 10 by norm_num) hcont
  have hleft : mixedBase (2 : ℝ) - mixedBase c < 0 := by
    rw [mixedBase_two]
    linarith [(p2_bounds hc hz).1]
  have hright : (0 : ℝ) < mixedBase ((21 : ℝ) / 10) - mixedBase c := by
    have h := mixedBase_high_lower
    have h2 := (p2_bounds hc hz).2
    linarith
  have hmem : (0 : ℝ) ∈ Set.Ioo (mixedBase (2 : ℝ) - mixedBase c)
      (mixedBase ((21 : ℝ) / 10) - mixedBase c) := ⟨hleft, hright⟩
  obtain ⟨t, ht, htz⟩ :=
    show ∃ x ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10), mixedBase x - mixedBase c = 0 from by
      simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem
  exact ⟨t, ht, by linarith⟩

/-- ★★★ 高外窗一支唯一：`(2, 21/10)` 内 `base t = base c₂` 的点还存在且唯一。 -/
theorem existsUnique_level_root_high {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃! t : ℝ, t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10) ∧ mixedBase t = mixedBase c := by
  obtain ⟨t0, ht0, heq0⟩ := exists_level_root_high hc hz
  refine ⟨t0, ⟨ht0, heq0⟩, ?_⟩
  intro y hy
  have hinj : Set.InjOn mixedBase (Set.Ioi (2 : ℝ)) :=
    mixedBase_strictMonoOn_Ioi_two.injOn
  exact hinj hy.1.1 ht0.1 (hy.2.trans heq0.symm)

/-! ## §80-d 两支外根就是商式的根（二次式两支皆实、皆被夹住） -/

/-- ★★ 负轴一支是商式的根：`∃ t ∈ (−1/100, 0), Q(t,c₂) = 0`。 -/
theorem mixedQuot_root_low {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃ t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ), mixedQuot t c = 0 := by
  obtain ⟨t0, ht0, heq0⟩ := exists_level_root_low hc hz
  have hne : t0 ≠ c := by linarith [ht0.2, hc.1]
  exact ⟨t0, ht0, mixedQuot_level_ne_vertex hz hne heq0⟩

/-- ★★ 高外窗一支是商式的根：`∃ t ∈ (2, 21/10), Q(t,c₂) = 0`。 -/
theorem mixedQuot_root_high {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    ∃ t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10), mixedQuot t c = 0 := by
  obtain ⟨t0, ht0, heq0⟩ := exists_level_root_high hc hz
  have hne : t0 ≠ c := by linarith [ht0.1, hc.2]
  exact ⟨t0, ht0, mixedQuot_level_ne_vertex hz hne heq0⟩

/-! ## §80-e 判决：切根水平 = 二重根 + 两支单根（互异 3 / 重数 4） -/

/-- ★★★ **切根水平根谱**：`c₂` 二重根 + 负轴唯一单根 + 高外窗唯一单根。 -/
theorem level_p2_spectrum {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) (hz : dv c = 0) :
    (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 ∧
      (∃! t : ℝ, t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ) ∧ mixedBase t = mixedBase c) ∧
        (∃! t : ℝ, t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10) ∧ mixedBase t = mixedBase c) ∧
          (∃ t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ), mixedQuot t c = 0) ∧
            (∃ t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10), mixedQuot t c = 0) :=
  ⟨mid_tangent_multiplicity_two hc hz, existsUnique_level_root_low hc hz,
    existsUnique_level_root_high hc hz, mixedQuot_root_low hc hz, mixedQuot_root_high hc hz⟩

/-- ★★★ **§80 判决**：三个临界水平的重数全为 2，切口水平的两支单根被夹住。 -/
theorem tangent_spectrum_verdict :
    (∃ c : ℝ, c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) ∧ dv c = 0 ∧
        (mixedPoly (-mixedBase c)).rootMultiplicity c = 2 ∧
          (∃! t : ℝ, t ∈ Set.Ioo (-(1 / 100 : ℝ)) (0 : ℝ) ∧ mixedBase t = mixedBase c) ∧
            (∃! t : ℝ, t ∈ Set.Ioo (2 : ℝ) ((21 : ℝ) / 10) ∧ mixedBase t = mixedBase c)) ∧
      (∃ c1 c2 c3 : ℝ,
        c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
          c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) ∧
            c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((1725 : ℝ) / 1000) ∧
              dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
                (mixedPoly (-mixedBase c1)).rootMultiplicity c1 = 2 ∧
                  (mixedPoly (-mixedBase c2)).rootMultiplicity c2 = 2 ∧
                    (mixedPoly (-mixedBase c3)).rootMultiplicity c3 = 2) := by
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid_tight
  refine ⟨⟨c2, hc2, hz2, (level_p2_spectrum hc2 hz2).1,
    (level_p2_spectrum hc2 hz2).2.1, (level_p2_spectrum hc2 hz2).2.2.1⟩, ?_⟩
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c3m, hc3m, hz3⟩ := exists_critical_high_tighter
  have hc3 : c3m ∈ Set.Ioo ((1723 : ℝ) / 1000) ((1725 : ℝ) / 1000) :=
    ⟨by linarith [hc3m.1], by linarith [hc3m.2]⟩
  exact ⟨c1, c2, c3m, hc1, hc2, hc3, hz1, hz2, hz3,
    low_tangent_multiplicity_two hc1 hz1, mid_tangent_multiplicity_two hc2 hz2,
    high_tangent_multiplicity_two hc3 hz3⟩

end MUFPF.MixedMultiplicityAudit
