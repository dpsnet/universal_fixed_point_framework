/-
  §69 混型导数层审计：临界点定位工具的机检（第 120 批）

## 问题

§66/§67/§68 把「实根存在」与「实根计数」机检完毕，但还剩两个计数事实依赖极小点位置：
`q₂ < q < q₁` 的二根档，以及 `q > q₁` 的共轭配对。两者的共同前提是导数层：
基式 `mixedBase` 的导数是什么、它在哪几处为零、零点是几个。

本批建立导数层：`dB`（基式同形写法）、`dv`（三次导函数）、`dvPoly`（`dv` 的多项式本体）。

## 结果（35 条定理 + 3 个 def，零 sorry）

1. 导数链：`hasDerivAt_congr_pt`（点态相等搬运 `HasDerivAt`，避开 Pi 记号的实例不匹配）、
   `hasDerivAt_linear`（`x ↦ x − a` 的导数为 1）、`hasDerivAt_fact1`、`hasDerivAt_fact2`、
   `hasDerivAt_dB`、`deriv_dB_eq`（`deriv dB = dv`）。
2. 基式同一：`dB_eq_mixedBase`。
3. 耦合盲的导数版：`hasDerivAt_mixedChar`、`deriv_mixedChar_eq`（`deriv (mixedChar · b c) = dv`，
   与 `b`、`c` 全无关）——导数层对 `(bc)²` 的盲是结构性的，不是巧合。
4. 连续：`continuous_dv`（介值定理的前提）。
5. 六条值：`dv_zero = −(2+2h)`、`dv_half = 1/2 + h/4`、`dv_one = h`、
   `dv_one_add = h³ − h`、`dv_three_halves = (h−2)/4`、`dv_two = 2 − 2h`。
6. 六条符号：`dv_zero_neg`、`dv_half_pos`、`dv_one_pos`、`dv_one_add_neg`、
   `dv_three_halves_neg`、`dv_two_pos`（只用 `h > 0` 与 `h < 1/2`）。
7. 三条临界点存在性（介值定理，区间 `(0,1/2)`、`(1,1+h)`、`(3/2,2)`）：
   `critical_in_zero_half`、`critical_in_one_peak`、`critical_in_right`。
8. 计数上界：`dvPoly_eval`、`dvPoly_le3`、`dvPoly_coeff3 = 4`、`dvPoly_ge3`、`dvPoly_natDegree = 3`、
   `dvPoly_ne_zero`、`dvPoly_roots_card`、`critical_count_le_three`（任何临界点集的基数 ≤ 3）。
9. 判决：`critical_three_exact`（三区间各一临界点且上界 3 ⟹ 恰三个、无额外）、
   `mixed_derivative_verdict`（合取）。

## 诚实边界

1. **只证「存在」与「至多三个」**，不证「恰在此处」：临界点的闭式（三根显式表达式）未得到，
   与 §66.7-2「极小点位置作为 `h` 的函数无闭式」同一开口。
2. 由「恰三个临界点 + 六点符号」到「`dv` 在各单调区间上的定号」这一步**未机检**：
   相邻临界点之间无零点需要额外论证（本批只给零点集的基数上界，未给区间内向性）。
3. `q₂ < q < q₁` 二根档与 `q > q₁` 共轭配对**仍未机检**；本批只交付它们所需的定位工具。
4. 数值（`s69_num.py`）：符号求导差为 0；12 组随机点有限差分与 `dv` 最大相对误差 `1.74e-9`；
   三临界点 `0.306771806705 / 1.060777215106 / 1.723957329135`，与 §66 的 dip/mid-convex 位置
   逐位一致；三点处 `mixedBase` 值 `−0.293555927337 / +0.003707718416 / −0.207384025003`
   即 `−q₁ / 中凸 / −q₂`。
5. 在 `ℝ` 上陈述；`dvPoly` 的系数依赖 §61 展开式与 §66 基式写法，改动须同步重建本模块。
-/

import MUFPFormalization.MixedRootCountAudit
import Mathlib.Analysis.Calculus.Deriv.Add
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Algebra.Polynomial.Monomial
import Mathlib.Tactic.Continuity
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedDerivativeAudit

open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open Polynomial

/-- 混型基式的同形写法（与 `mixedBase` 分组一致）。 -/
noncomputable def dB (t : ℝ) : ℝ := t * (t - 1) * (t - 2) * (t - (1 + dlmin))

/-- 导函数：`4t³ − 3(4+h)t² + 2(5+3h)t − (2+2h)`。 -/
noncomputable def dv (t : ℝ) : ℝ :=
  4 * t ^ 3 - 3 * (4 + dlmin) * t ^ 2 + 2 * (5 + 3 * dlmin) * t - (2 + 2 * dlmin)

/-- `dv` 的多项式本体（用于零点计数；`monomial` 写法便于直接读次数）。 -/
noncomputable def dvPoly : Polynomial ℝ :=
  monomial 3 4 - monomial 2 (3 * (4 + dlmin)) + monomial 1 (2 * (5 + 3 * dlmin))
    - monomial 0 (2 + 2 * dlmin)

/-- ★ **点态搬运 `HasDerivAt`**：`g` 与 `f` 逐点相等即可搬导数，避开 `Pi` 记号的实例不匹配。 -/
theorem hasDerivAt_congr_pt {f g : ℝ → ℝ} {f' t : ℝ} (h : HasDerivAt f f' t)
    (heq : ∀ x, g x = f x) : HasDerivAt g f' t := by
  refine h.congr_of_eventuallyEq ?_
  filter_upwards with x
  exact heq x

/-- `x ↦ x − a` 在任意点的导数为 1。 -/
theorem hasDerivAt_linear (a : ℝ) (t : ℝ) : HasDerivAt (fun x : ℝ => x - a) 1 t := by
  have hh : HasDerivAt ((fun x : ℝ => x) - fun x : ℝ => a) (1 - 0) t :=
    (hasDerivAt_id t).sub (hasDerivAt_const t a)
  have hc := hasDerivAt_congr_pt hh (g := fun x : ℝ => x - a)
    (fun x => by simp only [Pi.sub_apply])
  simpa using hc

/-- 因子 `x(x−1)` 的导数为 `2t−1`。 -/
theorem hasDerivAt_fact1 (t : ℝ) : HasDerivAt (fun x : ℝ => x * (x - 1)) (2 * t - 1) t := by
  have h1 : HasDerivAt (fun x : ℝ => x) 1 t := hasDerivAt_id t
  have h2 : HasDerivAt (fun x : ℝ => x - 1) 1 t := hasDerivAt_linear 1 t
  have hm := h1.mul h2
  have hc := hasDerivAt_congr_pt hm (g := fun x : ℝ => x * (x - 1))
    (fun x => by simp only [Pi.mul_apply])
  have hv : 1 * (t - 1) + t * 1 = 2 * t - 1 := by ring
  rw [hv] at hc
  exact hc

/-- 因子 `(x−2)(x−(1+h))` 的导数为 `2t−3−h`。 -/
theorem hasDerivAt_fact2 (t : ℝ) :
    HasDerivAt (fun x : ℝ => (x - 2) * (x - (1 + dlmin))) (2 * t - 3 - dlmin) t := by
  have h3 : HasDerivAt (fun x : ℝ => x - 2) 1 t := hasDerivAt_linear 2 t
  have h4 : HasDerivAt (fun x : ℝ => x - (1 + dlmin)) 1 t := hasDerivAt_linear (1 + dlmin) t
  have hm := h3.mul h4
  have hc := hasDerivAt_congr_pt hm (g := fun x : ℝ => (x - 2) * (x - (1 + dlmin)))
    (fun x => by simp only [Pi.mul_apply])
  have hv : 1 * (t - (1 + dlmin)) + (t - 2) * 1 = 2 * t - 3 - dlmin := by ring
  rw [hv] at hc
  exact hc

/-- ★ **`dB` 的导数 = `dv`**（逐点）。 -/
theorem hasDerivAt_dB (t : ℝ) : HasDerivAt (fun x : ℝ => dB x) (dv t) t := by
  have hA : HasDerivAt (fun x : ℝ => x * (x - 1)) (2 * t - 1) t := hasDerivAt_fact1 t
  have hB : HasDerivAt (fun x : ℝ => (x - 2) * (x - (1 + dlmin))) (2 * t - 3 - dlmin) t :=
    hasDerivAt_fact2 t
  have hm := hA.mul hB
  have hc := hasDerivAt_congr_pt hm (g := fun x : ℝ => dB x)
    (fun x => by unfold dB; simp only [Pi.mul_apply]; ring)
  have hv : (2 * t - 1) * ((t - 2) * (t - (1 + dlmin)))
      + (t * (t - 1)) * (2 * t - 3 - dlmin) = dv t := by
    unfold dv
    ring
  rw [hv] at hc
  exact hc

/-- ★ **导数层桥**：`deriv dB = dv`。 -/
theorem deriv_dB_eq (t : ℝ) : deriv (fun x : ℝ => dB x) t = dv t := (hasDerivAt_dB t).deriv

/-- `dB` 与 §61 的 `mixedBase` 是同一个基式。 -/
theorem dB_eq_mixedBase (t : ℝ) : dB t = mixedBase t := by
  unfold dB mixedBase
  ring

/-- ★ **混型特征式的导数**（`(bc)²` 是常数，被导数杀掉）。 -/
theorem hasDerivAt_mixedChar (t b c : ℝ) :
    HasDerivAt (fun x : ℝ => mixedChar x b c) (dv t) t := by
  have hb : HasDerivAt (fun x : ℝ => dB x) (dv t) t := hasDerivAt_dB t
  have hk : HasDerivAt (fun x : ℝ => (b * c) ^ 2) 0 t := hasDerivAt_const t ((b * c) ^ 2)
  have hm := hb.add hk
  have hc := hasDerivAt_congr_pt hm (g := fun x : ℝ => mixedChar x b c)
    (fun x => by unfold mixedChar mixedBase dB; simp only [Pi.add_apply])
  have hv : dv t + 0 = dv t := by ring
  rw [hv] at hc
  exact hc

/-- ★★ **导数层耦合盲**：`deriv (mixedChar · b c) = dv`，与 `b`、`c` 全无关。 -/
theorem deriv_mixedChar_eq (t b c : ℝ) :
    deriv (fun x : ℝ => mixedChar x b c) t = dv t := (hasDerivAt_mixedChar t b c).deriv

/-- `dv` 连续（介值定理的前提）。 -/
theorem continuous_dv : Continuous (fun t : ℝ => dv t) := by
  unfold dv
  continuity

/-- `dv 0 = −(2+2h)`。 -/
theorem dv_zero : dv 0 = -(2 + 2 * dlmin) := by
  unfold dv
  ring

/-- `dv(1/2) = 1/2 + h/4`。 -/
theorem dv_half : dv (1 / 2) = 1 / 2 + dlmin / 4 := by
  unfold dv
  ring

/-- `dv 1 = h`。 -/
theorem dv_one : dv 1 = dlmin := by
  unfold dv
  ring

/-- `dv(1+h) = h³ − h`。 -/
theorem dv_one_add : dv (1 + dlmin) = dlmin ^ 3 - dlmin := by
  unfold dv
  ring

/-- `dv(3/2) = (h−2)/4`。 -/
theorem dv_three_halves : dv (3 / 2) = (dlmin - 2) / 4 := by
  unfold dv
  ring

/-- `dv 2 = 2 − 2h`。 -/
theorem dv_two : dv 2 = 2 - 2 * dlmin := by
  unfold dv
  ring

/-- `dv 0 < 0`。 -/
theorem dv_zero_neg : dv 0 < 0 := by
  rw [dv_zero]
  have h := MUFPF.GNBridgeAudit.dlmin_pos
  linarith

/-- `0 < dv(1/2)`。 -/
theorem dv_half_pos : 0 < dv (1 / 2) := by
  rw [dv_half]
  have h := MUFPF.GNBridgeAudit.dlmin_pos
  linarith

/-- `0 < dv 1`。 -/
theorem dv_one_pos : 0 < dv 1 := by
  rw [dv_one]
  exact MUFPF.GNBridgeAudit.dlmin_pos

/-- `dv(1+h) < 0`（`0 < h < 1/2 ⟹ h³ < h`）。 -/
theorem dv_one_add_neg : dv (1 + dlmin) < 0 := by
  rw [dv_one_add]
  have h0 := MUFPF.GNBridgeAudit.dlmin_pos
  have h1 := MUFPF.SmRootAudit.dlmin_lt_half
  nlinarith [h0, h1, sq_nonneg dlmin]

/-- `dv(3/2) < 0`。 -/
theorem dv_three_halves_neg : dv (3 / 2) < 0 := by
  rw [dv_three_halves]
  have h1 := MUFPF.SmRootAudit.dlmin_lt_half
  linarith

/-- `0 < dv 2`。 -/
theorem dv_two_pos : 0 < dv 2 := by
  rw [dv_two]
  have h1 := MUFPF.SmRootAudit.dlmin_lt_half
  linarith

/-- ★ **左临界点**：`(0,1/2)` 内存在 `deriv dB = 0` 的点。 -/
theorem critical_in_zero_half :
    ∃ c ∈ Set.Ioo (0 : ℝ) (1 / 2), deriv (fun x : ℝ => dB x) c = 0 := by
  have hcont : ContinuousOn (fun x : ℝ => dv x) (Set.Icc (0 : ℝ) (1 / 2)) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo (show (0 : ℝ) ≤ 1 / 2 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv 0) (dv (1 / 2)) := ⟨dv_zero_neg, dv_half_pos⟩
  have h0 := himg hmem
  simp only [Set.mem_image, Set.mem_Ioo] at h0
  obtain ⟨c, ⟨hc1, hc2⟩, hdv⟩ := h0
  exact ⟨c, ⟨hc1, hc2⟩, by rw [deriv_dB_eq]; exact hdv⟩

/-- ★ **中部临界点（极大）**：`(1,1+h)` 内存在 `deriv dB = 0` 的点。 -/
theorem critical_in_one_peak :
    ∃ c ∈ Set.Ioo (1 : ℝ) (1 + dlmin), deriv (fun x : ℝ => dB x) c = 0 := by
  have hcont : ContinuousOn (fun x : ℝ => dv x) (Set.Icc (1 : ℝ) (1 + dlmin)) :=
    continuous_dv.continuousOn
  have hle : (1 : ℝ) ≤ 1 + dlmin := by
    have h := MUFPF.GNBridgeAudit.dlmin_pos
    linarith
  have himg := intermediate_value_Ioo' hle hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv (1 + dlmin)) (dv 1) := ⟨dv_one_add_neg, dv_one_pos⟩
  have h0 := himg hmem
  simp only [Set.mem_image, Set.mem_Ioo] at h0
  obtain ⟨c, ⟨hc1, hc2⟩, hdv⟩ := h0
  exact ⟨c, ⟨hc1, hc2⟩, by rw [deriv_dB_eq]; exact hdv⟩

/-- ★ **右临界点**：`(3/2,2)` 内存在 `deriv dB = 0` 的点。 -/
theorem critical_in_right :
    ∃ c ∈ Set.Ioo (3 / 2 : ℝ) 2, deriv (fun x : ℝ => dB x) c = 0 := by
  have hcont : ContinuousOn (fun x : ℝ => dv x) (Set.Icc (3 / 2 : ℝ) 2) :=
    continuous_dv.continuousOn
  have himg := intermediate_value_Ioo (show (3 / 2 : ℝ) ≤ 2 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ Set.Ioo (dv (3 / 2)) (dv 2) := ⟨dv_three_halves_neg, dv_two_pos⟩
  have h0 := himg hmem
  simp only [Set.mem_image, Set.mem_Ioo] at h0
  obtain ⟨c, ⟨hc1, hc2⟩, hdv⟩ := h0
  exact ⟨c, ⟨hc1, hc2⟩, by rw [deriv_dB_eq]; exact hdv⟩

/-- `dvPoly` 与 `dv` 逐点相等。 -/
theorem dvPoly_eval (t : ℝ) : dvPoly.eval t = dv t := by
  unfold dvPoly dv
  simp

/-- `dvPoly` 次数上界 3（逐项 `monomial` 次数 ≤ 指标）。 -/
theorem dvPoly_le3 : dvPoly.natDegree ≤ 3 := by
  unfold dvPoly
  have h3 : (monomial 3 (4 : ℝ)).natDegree ≤ 3 := Polynomial.natDegree_monomial_le (4 : ℝ) (m := 3)
  have h2 : (monomial 2 (3 * (4 + dlmin))).natDegree ≤ 3 :=
    le_trans (Polynomial.natDegree_monomial_le (3 * (4 + dlmin)) (m := 2)) (by norm_num)
  have h1 : (monomial 1 (2 * (5 + 3 * dlmin))).natDegree ≤ 3 :=
    le_trans (Polynomial.natDegree_monomial_le (2 * (5 + 3 * dlmin)) (m := 1)) (by norm_num)
  have h0 : (monomial 0 (2 + 2 * dlmin)).natDegree ≤ 3 :=
    le_trans (Polynomial.natDegree_monomial_le (2 + 2 * dlmin) (m := 0)) (by norm_num)
  have hA : ((monomial 3 (4 : ℝ)) - monomial 2 (3 * (4 + dlmin))).natDegree ≤ 3 :=
    le_trans (Polynomial.natDegree_sub_le _ _) (max_le h3 h2)
  have hB : (((monomial 3 (4 : ℝ)) - monomial 2 (3 * (4 + dlmin)))
      + monomial 1 (2 * (5 + 3 * dlmin))).natDegree ≤ 3 :=
    le_trans (Polynomial.natDegree_add_le _ _) (max_le hA h1)
  exact le_trans (Polynomial.natDegree_sub_le _ _) (max_le hB h0)

/-- `dvPoly` 的 `X³` 系数为 4（首项非零）。 -/
theorem dvPoly_coeff3 : dvPoly.coeff 3 = 4 := by
  unfold dvPoly
  simp [Polynomial.coeff_monomial]

/-- `dvPoly` 次数下界 3（首项系数 4 ≠ 0）。 -/
theorem dvPoly_ge3 : 3 ≤ dvPoly.natDegree := by
  apply Polynomial.le_natDegree_of_ne_zero
  rw [dvPoly_coeff3]
  norm_num

/-- `dvPoly` 次数为 3。 -/
theorem dvPoly_natDegree : dvPoly.natDegree = 3 := le_antisymm dvPoly_le3 dvPoly_ge3

/-- `dvPoly ≠ 0`。 -/
theorem dvPoly_ne_zero : dvPoly ≠ 0 := by
  intro h
  have hd := dvPoly_natDegree
  rw [h] at hd
  simp at hd

/-- `dvPoly` 实零点至多 3 个。 -/
theorem dvPoly_roots_card : dvPoly.roots.toFinset.card ≤ 3 := by
  have h : dvPoly.roots.card ≤ 3 := by
    have hh := Polynomial.card_roots' dvPoly
    rwa [dvPoly_natDegree] at hh
  exact le_trans (Multiset.toFinset_card_le dvPoly.roots) h

/-- ★★ **临界点计数上界**：任何临界点集（`deriv dB = 0` 的有限集）基数 ≤ 3。 -/
theorem critical_count_le_three (s : Finset ℝ)
    (hs : ∀ c ∈ s, deriv (fun x : ℝ => dB x) c = 0) : s.card ≤ 3 := by
  have hsub : s ⊆ dvPoly.roots.toFinset := by
    intro c hc
    rw [Multiset.mem_toFinset, Polynomial.mem_roots dvPoly_ne_zero]
    simp only [Polynomial.IsRoot]
    rw [dvPoly_eval, ← deriv_dB_eq]
    exact hs c hc
  exact le_trans (Finset.card_le_card hsub) dvPoly_roots_card

/-- ★★ **恰三临界点**：三区间各一，且任零点集 ≤ 3 ⟹ 无额外临界点。 -/
theorem critical_three_exact :
    (∃ c ∈ Set.Ioo (0 : ℝ) (1 / 2), deriv (fun x : ℝ => dB x) c = 0) ∧
      (∃ c ∈ Set.Ioo (1 : ℝ) (1 + dlmin), deriv (fun x : ℝ => dB x) c = 0) ∧
      (∃ c ∈ Set.Ioo (3 / 2 : ℝ) 2, deriv (fun x : ℝ => dB x) c = 0) ∧
      (∀ s : Finset ℝ, (∀ c ∈ s, deriv (fun x : ℝ => dB x) c = 0) → s.card ≤ 3) :=
  ⟨critical_in_zero_half, critical_in_one_peak, critical_in_right, critical_count_le_three⟩

/-- ★★ **导数层判决**：基式同一 + 导数桥 + 导数层耦合盲 + 六点符号。 -/
theorem mixed_derivative_verdict (t b c : ℝ) :
    (dB t = mixedBase t) ∧
      (deriv (fun x : ℝ => dB x) t = dv t) ∧
      (deriv (fun x : ℝ => mixedChar x b c) t = dv t) ∧
      (dv 0 < 0 ∧ 0 < dv (1 / 2) ∧ 0 < dv 1 ∧ dv (1 + dlmin) < 0
        ∧ dv (3 / 2) < 0 ∧ 0 < dv 2) :=
  ⟨dB_eq_mixedBase t, deriv_dB_eq t, deriv_mixedChar_eq t b c,
    ⟨dv_zero_neg, dv_half_pos, dv_one_pos, dv_one_add_neg, dv_three_halves_neg, dv_two_pos⟩⟩

end MUFPF.MixedDerivativeAudit
