/-
  §70 根带结构审计：基式符号分区、导数层定号与单调窗口（第 121 批）

## 问题

§69 建了导数层（`deriv mixedBase = dv`、恰三临界点），但 §69.7-2 留了一处：
由「恰三临界点 + 六点符号」到「`dv` 在各单调区间上的定号」这一步未机检；
二根档与共轭配对因此仍缺前置。

本批补齐这条链，并把 §66/§67/§68 里只用「采样点符号」的论证换成**符号分区 + 单调窗口**的论证：
基式的四个一次因子把实轴切成五段，每段符号由因子个数直接读出；再叠加 `dv` 的定号，
得到「基式在 `(0,1)` 与 `(1+h,2)` 各只有一个负谷、其余三段恒正」。

## 结果

见各定理 docstring。零 sorry。
-/

import MUFPFormalization.MixedDerivativeAudit
import MUFPFormalization.SmRootAudit
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

namespace MUFPF.MixedRootBandAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.MixedDerivativeAudit (dB dv dvPoly dvPoly_eval dvPoly_ne_zero dvPoly_roots_card
  dB_eq_mixedBase deriv_dB_eq hasDerivAt_dB continuous_dv dv_zero_neg dv_half_pos dv_one_pos
  dv_one_add_neg dv_three_halves_neg dv_two_pos)
open Polynomial

/-! ## §70-a 基式在五个命名点的闭式值 -/

theorem mixedBase_zero : mixedBase 0 = 0 := by
  unfold mixedBase; norm_num

theorem mixedBase_one : mixedBase 1 = 0 := by
  unfold mixedBase; norm_num

theorem mixedBase_one_add : mixedBase (1 + dlmin) = 0 := by
  unfold mixedBase; ring

theorem mixedBase_two : mixedBase 2 = 0 := by
  unfold mixedBase; norm_num

/-- `mixedBase (1/2) = −(3/16 + 3h/8)`：§66 采样点上的闭式值。 -/
theorem mixedBase_half : mixedBase (1 / 2) = -(3 / 16 + 3 * dlmin / 8) := by
  unfold mixedBase; ring

/-- `mixedBase (3/2) = −(3/16 − 3h/8)`：`3/16 − 3h/8` 正是 §67 的 `weakQ`。 -/
theorem mixedBase_three_halves : mixedBase (3 / 2) = -(3 / 16 - 3 * dlmin / 8) := by
  unfold mixedBase; ring

/-! ## §70-b 基式的符号分区（四个一次因子） -/

/-- `t < 0` 时基式为正（四个因子皆负）。 -/
theorem mixedBase_pos_of_lt_zero {t : ℝ} (ht : t < 0) : 0 < mixedBase t := by
  unfold mixedBase
  have h2 : t - 1 < 0 := by linarith
  have h3 : t - 2 < 0 := by linarith [dlmin_lt_half]
  have h4 : t - (1 + dlmin) < 0 := by linarith [dlmin_pos]
  have hA : 0 < t * (t - 1) := mul_pos_of_neg_of_neg ht h2
  have hB : 0 < (t - 2) * (t - (1 + dlmin)) := mul_pos_of_neg_of_neg h3 h4
  have h : 0 < t * (t - 1) * ((t - 2) * (t - (1 + dlmin))) := mul_pos hA hB
  simpa only [mul_assoc] using h

/-- `2 < t` 时基式为正（四个因子皆正）。 -/
theorem mixedBase_pos_of_two_lt {t : ℝ} (ht : 2 < t) : 0 < mixedBase t := by
  unfold mixedBase
  have h0 : 0 < t := by linarith
  have h1 : 0 < t - 1 := by linarith
  have h2 : 0 < t - 2 := by linarith
  have h3 : 0 < t - (1 + dlmin) := by linarith [dlmin_pos, dlmin_lt_half]
  have hA : 0 < t * (t - 1) := mul_pos h0 h1
  have hB : 0 < (t - 2) * (t - (1 + dlmin)) := mul_pos h2 h3
  have h : 0 < t * (t - 1) * ((t - 2) * (t - (1 + dlmin))) := mul_pos hA hB
  simpa only [mul_assoc] using h

/-- `1 < t < 1+h` 时基式为正。 -/
theorem mixedBase_pos_between_one {t : ℝ} (h1 : 1 < t) (h2 : t < 1 + dlmin) :
    0 < mixedBase t := by
  unfold mixedBase
  have ht0 : 0 < t := by linarith
  have hA : 0 < t * (t - 1) := mul_pos ht0 (by linarith)
  have h3 : t - 2 < 0 := by linarith [dlmin_lt_half]
  have h4 : t - (1 + dlmin) < 0 := by linarith
  have hB : 0 < (t - 2) * (t - (1 + dlmin)) := mul_pos_of_neg_of_neg h3 h4
  have h : 0 < t * (t - 1) * ((t - 2) * (t - (1 + dlmin))) := mul_pos hA hB
  simpa only [mul_assoc] using h

/-- `0 < t < 1` 时基式为负。 -/
theorem mixedBase_neg_between_zero_one {t : ℝ} (h0 : 0 < t) (h1 : t < 1) :
    mixedBase t < 0 := by
  unfold mixedBase
  have h2 : t - 1 < 0 := by linarith
  have hA : t * (t - 1) < 0 := mul_neg_of_pos_of_neg h0 h2
  have h3 : t - 2 < 0 := by linarith [dlmin_lt_half]
  have h4 : t - (1 + dlmin) < 0 := by linarith [dlmin_pos]
  have hB : 0 < (t - 2) * (t - (1 + dlmin)) := mul_pos_of_neg_of_neg h3 h4
  have h : t * (t - 1) * ((t - 2) * (t - (1 + dlmin))) < 0 :=
    mul_neg_of_neg_of_pos hA hB
  simpa only [mul_assoc] using h

/-- `1+h < t < 2` 时基式为负。 -/
theorem mixedBase_neg_between_one_add_two {t : ℝ} (h1 : 1 + dlmin < t) (h2 : t < 2) :
    mixedBase t < 0 := by
  unfold mixedBase
  have ht0 : 0 < t := by linarith [dlmin_pos]
  have hA : 0 < t * (t - 1) := mul_pos ht0 (by linarith [dlmin_pos])
  have h3 : 0 < t - (1 + dlmin) := by linarith
  have h4 : t - 2 < 0 := by linarith
  have hB : (t - (1 + dlmin)) * (t - 2) < 0 := mul_neg_of_pos_of_neg h3 h4
  have h : t * (t - 1) * ((t - (1 + dlmin)) * (t - 2)) < 0 :=
    mul_neg_of_pos_of_neg hA hB
  have heq : t * (t - 1) * ((t - (1 + dlmin)) * (t - 2))
      = t * (t - 1) * (t - 2) * (t - (1 + dlmin)) := by ring
  rw [heq] at h
  exact h

/-! ## §70-c `dv` 的零点只有三个临界点 -/

/-- 在三个互不相交的临界区间各取一个零点后，`dv` 的任何零点只能是其中之一。 -/
theorem dv_zero_cases {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0)
    {t : ℝ} (ht : dv t = 0) : t = c1 ∨ t = c2 ∨ t = c3 := by
  have hmem : ∀ x : ℝ, dv x = 0 → x ∈ dvPoly.roots.toFinset := by
    intro x hx
    rw [Multiset.mem_toFinset, Polynomial.mem_roots dvPoly_ne_zero]
    simpa [Polynomial.IsRoot, dvPoly_eval] using hx
  have h12 : c1 ≠ c2 := by
    have hc1 : c1 < 1 / 2 := h1.2
    have hc2 : 1 < c2 := h2.1
    linarith
  have h13 : c1 ≠ c3 := by
    have hc1 : c1 < 1 / 2 := h1.2
    have hc3 : 3 / 2 < c3 := h3.1
    linarith
  have h23 : c2 ≠ c3 := by
    have hc2 : c2 < 1 + dlmin := h2.2
    have hh : dlmin < 1 / 2 := dlmin_lt_half
    have hc3 : 3 / 2 < c3 := h3.1
    linarith
  have hsub : ({c1, c2, c3} : Finset ℝ) ⊆ dvPoly.roots.toFinset := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rcases hx with hx1 | hx2 | hx3
    · rw [hx1]; exact hmem c1 z1
    · rw [hx2]; exact hmem c2 z2
    · rw [hx3]; exact hmem c3 z3
  have hcard : ({c1, c2, c3} : Finset ℝ).card = 3 := by
    simp [h12, h13, h23]
  have hle : dvPoly.roots.toFinset.card ≤ 3 := dvPoly_roots_card
  have heq : ({c1, c2, c3} : Finset ℝ) = dvPoly.roots.toFinset :=
    Finset.eq_of_subset_of_card_le hsub (by rw [hcard]; exact hle)
  have hmem' : t ∈ ({c1, c2, c3} : Finset ℝ) := by
    rw [heq]
    exact hmem t ht
  simpa using hmem'

/-! ## §70-d 定号工具（介值定理，端点与内点两种入口） -/

/-- 左端点为负且区间内无零点 ⟹ 区间内恒负。 -/
theorem neg_on_Ioo_of_left {f : ℝ → ℝ} {a b : ℝ} (hab : a < b)
    (hcont : ContinuousOn f (Set.Icc a b))
    (hnz : ∀ x ∈ Set.Ioo a b, f x ≠ 0) (ha : f a < 0) :
    ∀ x ∈ Set.Ioo a b, f x < 0 := by
  intro x hx
  by_contra hcon
  have hx0 : 0 ≤ f x := not_lt.mp hcon
  rcases lt_or_eq_of_le hx0 with hxpos | hxeq
  · have hcont' : ContinuousOn f (Set.Icc a x) :=
      hcont.mono (Set.Icc_subset_Icc le_rfl hx.2.le)
    obtain ⟨c, hc, hfc⟩ := intermediate_value_Ioo (le_of_lt hx.1) hcont' ⟨ha, hxpos⟩
    exact hnz c ⟨hc.1, lt_trans hc.2 hx.2⟩ hfc
  · exact hnz x hx hxeq.symm

/-- 右端点为负且区间内无零点 ⟹ 区间内恒负。 -/
theorem neg_on_Ioo_of_right {f : ℝ → ℝ} {a b : ℝ} (hab : a < b)
    (hcont : ContinuousOn f (Set.Icc a b))
    (hnz : ∀ x ∈ Set.Ioo a b, f x ≠ 0) (hb : f b < 0) :
    ∀ x ∈ Set.Ioo a b, f x < 0 := by
  intro x hx
  by_contra hcon
  have hx0 : 0 ≤ f x := not_lt.mp hcon
  rcases lt_or_eq_of_le hx0 with hxpos | hxeq
  · have hcont' : ContinuousOn f (Set.Icc x b) :=
      hcont.mono (Set.Icc_subset_Icc hx.1.le le_rfl)
    obtain ⟨c, hc, hfc⟩ :=
      intermediate_value_Ioo' (le_of_lt hx.2) hcont' ⟨hb, hxpos⟩
    exact hnz c ⟨lt_trans hx.1 hc.1, hc.2⟩ hfc
  · exact hnz x hx hxeq.symm

/-- 左端点为正且区间内无零点 ⟹ 区间内恒正。 -/
theorem pos_on_Ioo_of_left {f : ℝ → ℝ} {a b : ℝ} (hab : a < b)
    (hcont : ContinuousOn f (Set.Icc a b))
    (hnz : ∀ x ∈ Set.Ioo a b, f x ≠ 0) (ha : 0 < f a) :
    ∀ x ∈ Set.Ioo a b, 0 < f x := by
  intro x hx
  by_contra hcon
  have hx0 : f x ≤ 0 := not_lt.mp hcon
  rcases lt_or_eq_of_le hx0 with hxneg | hxeq
  · have hcont' : ContinuousOn f (Set.Icc a x) :=
      hcont.mono (Set.Icc_subset_Icc le_rfl hx.2.le)
    obtain ⟨c, hc, hfc⟩ := intermediate_value_Ioo' (le_of_lt hx.1) hcont' ⟨hxneg, ha⟩
    exact hnz c ⟨hc.1, lt_trans hc.2 hx.2⟩ hfc
  · exact hnz x hx hxeq

/-- 右端点为正且区间内无零点 ⟹ 区间内恒正。 -/
theorem pos_on_Ioo_of_right {f : ℝ → ℝ} {a b : ℝ} (hab : a < b)
    (hcont : ContinuousOn f (Set.Icc a b))
    (hnz : ∀ x ∈ Set.Ioo a b, f x ≠ 0) (hb : 0 < f b) :
    ∀ x ∈ Set.Ioo a b, 0 < f x := by
  intro x hx
  by_contra hcon
  have hx0 : f x ≤ 0 := not_lt.mp hcon
  rcases lt_or_eq_of_le hx0 with hxneg | hxeq
  · have hcont' : ContinuousOn f (Set.Icc x b) :=
      hcont.mono (Set.Icc_subset_Icc hx.1.le le_rfl)
    obtain ⟨c, hc, hfc⟩ := intermediate_value_Ioo (le_of_lt hx.2) hcont' ⟨hxneg, hb⟩
    exact hnz c ⟨lt_trans hx.1 hc.1, hc.2⟩ hfc
  · exact hnz x hx hxeq

/-! ## §70-e `dv` 在四个窗口上的定号（§69.7-2 的补齐） -/

/-- `(0, c₁)` 上 `dv < 0`。 -/
theorem dv_neg_zero_c1 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo (0 : ℝ) c1, dv x < 0 := by
  have hnz : ∀ x ∈ Set.Ioo (0 : ℝ) c1, dv x ≠ 0 := by
    intro x hx hzero
    rcases dv_zero_cases h1 h2 h3 z1 z2 z3 hzero with hx1 | hx2 | hx3
    · rw [hx1] at hx; exact absurd hx.2 (lt_irrefl c1)
    · rw [hx2] at hx; linarith [hx.2, h1.2, h2.1]
    · rw [hx3] at hx; linarith [hx.2, h1.2, h3.1]
  refine neg_on_Ioo_of_left h1.1 ?_ hnz dv_zero_neg
  exact continuous_dv.continuousOn.mono (Set.subset_univ _)

/-- `(c₁, c₂)` 上 `dv > 0`（取内点 `1`：`dv 1 = h > 0`）。 -/
theorem dv_pos_c1_c2 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c1 c2, 0 < dv x := by
  have hnz : ∀ x ∈ Set.Ioo c1 c2, dv x ≠ 0 := by
    intro x hx hzero
    rcases dv_zero_cases h1 h2 h3 z1 z2 z3 hzero with hx1 | hx2 | hx3
    · rw [hx1] at hx; exact absurd hx.1 (lt_irrefl c1)
    · rw [hx2] at hx; exact absurd hx.2 (lt_irrefl c2)
    · rw [hx3] at hx; linarith [hx.2, h2.2, dlmin_lt_half, h3.1]
  have hcont : ContinuousOn (fun x : ℝ => dv x) (Set.Icc c1 c2) :=
    continuous_dv.continuousOn.mono (Set.subset_univ _)
  have h1mem : (1 : ℝ) ∈ Set.Ioo c1 c2 := ⟨by linarith [h1.2], h2.1⟩
  have hpos : 0 < dv (1 : ℝ) := dv_one_pos
  -- 用内点把窗口切成两段
  have hleft : ∀ x ∈ Set.Ioo c1 (1 : ℝ), 0 < dv x := by
    refine pos_on_Ioo_of_right (by linarith [h1.2]) ?_ ?_ hpos
    · exact hcont.mono (Set.Icc_subset_Icc le_rfl h2.1.le)
    · intro x hx
      exact hnz x ⟨hx.1, lt_trans hx.2 h1mem.2⟩
  have hright : ∀ x ∈ Set.Ioo (1 : ℝ) c2, 0 < dv x := by
    refine pos_on_Ioo_of_left h2.1 ?_ ?_ hpos
    · exact hcont.mono (Set.Icc_subset_Icc h1mem.1.le le_rfl)
    · intro x hx
      exact hnz x ⟨lt_trans h1mem.1 hx.1, hx.2⟩
  intro x hx
  rcases lt_trichotomy x 1 with hlt | heq | hgt
  · exact hleft x ⟨hx.1, hlt⟩
  · rw [heq]; exact hpos
  · exact hright x ⟨hgt, hx.2⟩

/-- `(c₂, c₃)` 上 `dv < 0`（取内点 `3/2`：`dv(3/2) = (h−2)/4 < 0`）。 -/
theorem dv_neg_c2_c3 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c2 c3, dv x < 0 := by
  have hnz : ∀ x ∈ Set.Ioo c2 c3, dv x ≠ 0 := by
    intro x hx hzero
    rcases dv_zero_cases h1 h2 h3 z1 z2 z3 hzero with hx1 | hx2 | hx3
    · rw [hx1] at hx; linarith [hx.1, h2.1, h1.2]
    · rw [hx2] at hx; exact absurd hx.1 (lt_irrefl c2)
    · rw [hx3] at hx; exact absurd hx.2 (lt_irrefl c3)
  have hcont : ContinuousOn (fun x : ℝ => dv x) (Set.Icc c2 c3) :=
    continuous_dv.continuousOn.mono (Set.subset_univ _)
  have hmid : (3 / 2 : ℝ) ∈ Set.Ioo c2 c3 := by
    constructor
    · linarith [h2.2, dlmin_lt_half]
    · exact h3.1
  have hneg : dv (3 / 2 : ℝ) < 0 := dv_three_halves_neg
  have hleft : ∀ x ∈ Set.Ioo c2 (3 / 2 : ℝ), dv x < 0 := by
    refine neg_on_Ioo_of_right (by linarith [h2.2, dlmin_lt_half]) ?_ ?_ hneg
    · exact hcont.mono (Set.Icc_subset_Icc le_rfl h3.1.le)
    · intro x hx
      exact hnz x ⟨hx.1, lt_trans hx.2 hmid.2⟩
  have hright : ∀ x ∈ Set.Ioo (3 / 2 : ℝ) c3, dv x < 0 := by
    refine neg_on_Ioo_of_left h3.1 ?_ ?_ hneg
    · exact hcont.mono (Set.Icc_subset_Icc hmid.1.le le_rfl)
    · intro x hx
      exact hnz x ⟨lt_trans hmid.1 hx.1, hx.2⟩
  intro x hx
  rcases lt_trichotomy x (3 / 2 : ℝ) with hlt | heq | hgt
  · exact hleft x ⟨hx.1, hlt⟩
  · rw [heq]; exact hneg
  · exact hright x ⟨hgt, hx.2⟩

/-- `(c₃, 2)` 上 `dv > 0`（右端点 `dv 2 = 2−2h > 0`）。 -/
theorem dv_pos_c3_two {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c3 (2 : ℝ), 0 < dv x := by
  have hnz : ∀ x ∈ Set.Ioo c3 (2 : ℝ), dv x ≠ 0 := by
    intro x hx hzero
    rcases dv_zero_cases h1 h2 h3 z1 z2 z3 hzero with hx1 | hx2 | hx3
    · rw [hx1] at hx; linarith [hx.1, h3.1, h1.2]
    · rw [hx2] at hx; linarith [hx.1, h2.2, dlmin_lt_half, h3.1]
    · rw [hx3] at hx; exact absurd hx.1 (lt_irrefl c3)
  refine pos_on_Ioo_of_right h3.2 ?_ hnz dv_two_pos
  exact continuous_dv.continuousOn.mono (Set.subset_univ _)

/-! ## §70-f 导数桥与基式在四个窗口上的单调性 -/

/-- `deriv mixedBase = dv`：把 §69 的 `dB` 导数桥搬回 `mixedBase`。 -/
theorem deriv_mixedBase_eq (t : ℝ) : deriv mixedBase t = dv t := by
  have h : (fun x : ℝ => dB x) = mixedBase := funext dB_eq_mixedBase
  rw [← h]
  exact deriv_dB_eq t

/-- `mixedBase` 连续（`dB` 处处可导）。 -/
theorem continuous_mixedBase : Continuous mixedBase := by
  have h : (fun x : ℝ => dB x) = mixedBase := funext dB_eq_mixedBase
  rw [← h]
  exact continuous_iff_continuousAt.2 fun t => (hasDerivAt_dB t).continuousAt

/-- `(0,c₁)` 上基式严格递减（该窗口内 `dv < 0`）。 -/
theorem mixedBase_strictAntiOn_zero_c1 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictAntiOn mixedBase (Set.Ioo (0 : ℝ) c1) := by
  refine strictAntiOn_of_deriv_neg (convex_Ioo _ _) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Ioo] at hx
  rw [deriv_mixedBase_eq]
  exact dv_neg_zero_c1 h1 h2 h3 z1 z2 z3 x hx

/-- `(c₁,c₂)` 上基式严格递增（该窗口内 `dv > 0`）。 -/
theorem mixedBase_strictMonoOn_c1_c2 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictMonoOn mixedBase (Set.Ioo c1 c2) := by
  refine strictMonoOn_of_deriv_pos (convex_Ioo _ _) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Ioo] at hx
  rw [deriv_mixedBase_eq]
  exact dv_pos_c1_c2 h1 h2 h3 z1 z2 z3 x hx

/-- `(c₂,c₃)` 上基式严格递减（该窗口内 `dv < 0`）。 -/
theorem mixedBase_strictAntiOn_c2_c3 {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictAntiOn mixedBase (Set.Ioo c2 c3) := by
  refine strictAntiOn_of_deriv_neg (convex_Ioo _ _) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Ioo] at hx
  rw [deriv_mixedBase_eq]
  exact dv_neg_c2_c3 h1 h2 h3 z1 z2 z3 x hx

/-- `(c₃,2)` 上基式严格递增（该窗口内 `dv > 0`）。 -/
theorem mixedBase_strictMonoOn_c3_two {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    StrictMonoOn mixedBase (Set.Ioo c3 (2 : ℝ)) := by
  refine strictMonoOn_of_deriv_pos (convex_Ioo _ _) continuous_mixedBase.continuousOn ?_
  intro x hx
  rw [interior_Ioo] at hx
  rw [deriv_mixedBase_eq]
  exact dv_pos_c3_two h1 h2 h3 z1 z2 z3 x hx

/-! ## §70-g 每窗至多一根（`mixedChar = mixedBase + (bc)²` 的水平集） -/

/-- `(0,c₁)` 上 `mixedChar · b c` 至多一个零点。 -/
theorem mixedChar_root_atMostOne_zero_c1 {c1 c2 c3 b c : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo (0 : ℝ) c1, ∀ y ∈ Set.Ioo (0 : ℝ) c1,
      mixedChar x b c = 0 → mixedChar y b c = 0 → x = y := by
  have hinj : Set.InjOn mixedBase (Set.Ioo (0 : ℝ) c1) :=
    (mixedBase_strictAntiOn_zero_c1 h1 h2 h3 z1 z2 z3).injOn
  intro x hx y hy hx0 hy0
  unfold mixedChar at hx0 hy0
  exact hinj hx hy (by linarith [hx0, hy0])

/-- `(c₁,c₂)` 上 `mixedChar · b c` 至多一个零点。 -/
theorem mixedChar_root_atMostOne_c1_c2 {c1 c2 c3 b c : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c1 c2, ∀ y ∈ Set.Ioo c1 c2,
      mixedChar x b c = 0 → mixedChar y b c = 0 → x = y := by
  have hinj : Set.InjOn mixedBase (Set.Ioo c1 c2) :=
    (mixedBase_strictMonoOn_c1_c2 h1 h2 h3 z1 z2 z3).injOn
  intro x hx y hy hx0 hy0
  unfold mixedChar at hx0 hy0
  exact hinj hx hy (by linarith [hx0, hy0])

/-- `(c₂,c₃)` 上 `mixedChar · b c` 至多一个零点。 -/
theorem mixedChar_root_atMostOne_c2_c3 {c1 c2 c3 b c : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c2 c3, ∀ y ∈ Set.Ioo c2 c3,
      mixedChar x b c = 0 → mixedChar y b c = 0 → x = y := by
  have hinj : Set.InjOn mixedBase (Set.Ioo c2 c3) :=
    (mixedBase_strictAntiOn_c2_c3 h1 h2 h3 z1 z2 z3).injOn
  intro x hx y hy hx0 hy0
  unfold mixedChar at hx0 hy0
  exact hinj hx hy (by linarith [hx0, hy0])

/-- `(c₃,2)` 上 `mixedChar · b c` 至多一个零点。 -/
theorem mixedChar_root_atMostOne_c3_two {c1 c2 c3 b c : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    ∀ x ∈ Set.Ioo c3 (2 : ℝ), ∀ y ∈ Set.Ioo c3 (2 : ℝ),
      mixedChar x b c = 0 → mixedChar y b c = 0 → x = y := by
  have hinj : Set.InjOn mixedBase (Set.Ioo c3 (2 : ℝ)) :=
    (mixedBase_strictMonoOn_c3_two h1 h2 h3 z1 z2 z3).injOn
  intro x hx y hy hx0 hy0
  unfold mixedChar at hx0 hy0
  exact hinj hx hy (by linarith [hx0, hy0])

/-! ## §70-h 端点异号即有一根（与 §70.7 合成「恰一根」） -/

/-- 左端点为负、右端点为正且连续 ⟹ 窗口内有零点。 -/
theorem exists_root_of_ends {a b q : ℝ} (hab : a < b)
    (hcont : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc a b))
    (ha : mixedBase a + q < 0) (hb : 0 < mixedBase b + q) :
    ∃ x ∈ Set.Ioo a b, mixedBase x + q = 0 := by
  have himg := intermediate_value_Ioo hab.le hcont
  exact himg ⟨ha, hb⟩

/-- 左端点为正、右端点为负且连续 ⟹ 窗口内有零点。 -/
theorem exists_root_of_ends' {a b q : ℝ} (hab : a < b)
    (hcont : ContinuousOn (fun x : ℝ => mixedBase x + q) (Set.Icc a b))
    (ha : 0 < mixedBase a + q) (hb : mixedBase b + q < 0) :
    ∃ x ∈ Set.Ioo a b, mixedBase x + q = 0 := by
  have himg := intermediate_value_Ioo' hab.le hcont
  exact himg ⟨hb, ha⟩

/-- ★★ **根带判决**：基式在四窗口的单调方向与单射性（`mixedChar` 每窗至多一根）。 -/
theorem mixed_root_band_verdict {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2)) (h2 : c2 ∈ Set.Ioo (1 : ℝ) (1 + dlmin))
    (h3 : c3 ∈ Set.Ioo (3 / 2 : ℝ) 2)
    (z1 : dv c1 = 0) (z2 : dv c2 = 0) (z3 : dv c3 = 0) :
    (StrictAntiOn mixedBase (Set.Ioo (0 : ℝ) c1) ∧
        StrictMonoOn mixedBase (Set.Ioo c1 c2) ∧
        StrictAntiOn mixedBase (Set.Ioo c2 c3) ∧
        StrictMonoOn mixedBase (Set.Ioo c3 (2 : ℝ))) ∧
      (Set.InjOn mixedBase (Set.Ioo (0 : ℝ) c1) ∧
        Set.InjOn mixedBase (Set.Ioo c1 c2) ∧
        Set.InjOn mixedBase (Set.Ioo c2 c3) ∧
        Set.InjOn mixedBase (Set.Ioo c3 (2 : ℝ))) :=
  ⟨⟨mixedBase_strictAntiOn_zero_c1 h1 h2 h3 z1 z2 z3,
    mixedBase_strictMonoOn_c1_c2 h1 h2 h3 z1 z2 z3,
    mixedBase_strictAntiOn_c2_c3 h1 h2 h3 z1 z2 z3,
    mixedBase_strictMonoOn_c3_two h1 h2 h3 z1 z2 z3⟩,
   ⟨(mixedBase_strictAntiOn_zero_c1 h1 h2 h3 z1 z2 z3).injOn,
    (mixedBase_strictMonoOn_c1_c2 h1 h2 h3 z1 z2 z3).injOn,
    (mixedBase_strictAntiOn_c2_c3 h1 h2 h3 z1 z2 z3).injOn,
    (mixedBase_strictMonoOn_c3_two h1 h2 h3 z1 z2 z3).injOn⟩⟩


end MUFPF.MixedRootBandAudit
