/-
  §67 弱耦合的实根存在性：介值定理首次进入本库（第 118 批）

## 问题

§66 给出混型四次 `mixedBase t + (bc)²` 的实根分期**数值表**（4 / 2 / 0 三档，临界 `q₁ = 0.293556`、`q₂ = 0.207384`），
并用粗界 `81` 机检了「大耦合 ⟹ 无实点」。缺的另一半是：**小耦合时四点全实**。
这一半不能再靠代数变形（根值无闭式），只能靠介值定理——本库此前从未使用拓扑层。

## 结果

1. `continuous_mixedChar`：`fun t => mixedChar t b c` 连续（`continuity` 对多项式闭式直接成功）。
2. `root_in_zero_half`：`0 < q` 且 `q < 3/16 + 3h/8` ⟹ 在 `(0, 1/2)` 有根（`f(0) = q > 0 > f(1/2)`，用 `intermediate_value_Ioo'`）。
3. `root_in_half_one`：同条件 ⟹ 在 `(1/2, 1)` 有根（`f(1/2) < 0 < f(1) = q`）。
4. `root_in_sm_half`：`q < 3/16 − 3h/8` ⟹ 在 `(1+h, 3/2)` 有根（`f(1+h) = q > 0 > f(3/2)`）。
5. `root_in_half_two`：同条件 ⟹ 在 `(3/2, 2)` 有根。
6. `threshold_pos`：`0 < 3/16 − 3h/8`（`h < 1/2`）。
7. `mixed_four_distinct_real`：`0 < q < 3/16 − 3h/8` ⟹ 四根分别落在四个互不相交的区间，且 `x1 < x2 < x3 < x4`。
8. `mixed_root_existence_verdict`：判决合取。

## 判决

`q = (bc)² ∈ (0, 3/16 − 3h/8)` 时混型谱**四点全实**，位置被框死在
`(0, 1/2) ⊂ (1/2, 1)` 与 `(1+h, 3/2) ⊂ (3/2, 2)`。
`3/16 − 3h/8 ≈ 0.141747` 只是**充分**阈值（数值真阈值 `q₂ = 0.207384`）：
本批给的是存在性下界，不是精确分期点。

## 诚实边界

1. 充分阈值 `3/16 − 3h/8` 与数值阈值 `q₂` 的差距未解释：差距来自「采样点 `3/2` 不是极小点」。
2. `q₂ < q < q₁` 的二根档未机检（需把采样点换成极小点本身，即导数三次方程的根）。
3. 未证「四根之外没有别的实根」（四次至多四根，故只需计数唯一性；本批只给存在）。
-/

import MUFPFormalization.MixedQuarticRangeAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedRootExistenceAudit

open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)
open MUFPF.MixedQuarticRangeAudit
  (mixed_reading_at_base_roots mixed_base_at_half mixed_base_at_three_halves)

/-- 混型特征式对 `t` 连续。 -/
theorem continuous_mixedChar (b c : ℝ) :
    Continuous fun t : ℝ => mixedChar t b c := by
  unfold mixedChar mixedBase
  continuity

/-- 弱耦合阈值：`3/16 − 3h/8`（第二凹陷在采样点 `3/2` 处的深度）。 -/
noncomputable def weakQ : ℝ := 3 / 16 - 3 * dlmin / 8

/-- 阈值确实为正。 -/
theorem threshold_pos : 0 < weakQ := by
  unfold weakQ
  have h := dlmin_lt_half
  linarith

/-- ★ **`(0, 1/2)` 内的实根**：`f(0) = q > 0`、`f(1/2) = q − (3/16 + 3h/8) < 0`。 -/
theorem root_in_zero_half (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 + 3 * dlmin / 8) :
    ∃ x ∈ Set.Ioo (0 : ℝ) (1 / 2), mixedChar x b c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => mixedChar t b c) (Set.Icc (0 : ℝ) (1 / 2)) :=
    (continuous_mixedChar b c).continuousOn
  obtain ⟨h0, -, -, -⟩ := mixed_reading_at_base_roots b c
  have hhalf : mixedChar (1 / 2) b c = (b * c) ^ 2 - (3 / 16 + 3 * dlmin / 8) := by
    unfold mixedChar
    rw [mixed_base_at_half]
    ring
  have hneg : mixedChar (1 / 2) b c < 0 := by
    rw [hhalf]
    linarith
  have hv : (0 : ℝ) ∈ Set.Ioo (mixedChar (1 / 2) b c) (mixedChar 0 b c) := by
    refine ⟨hneg, ?_⟩
    rw [h0]
    exact hq
  have himg := intermediate_value_Ioo' (show (0 : ℝ) ≤ 1 / 2 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ (fun t : ℝ => mixedChar t b c) '' Set.Ioo (0 : ℝ) (1 / 2) :=
    himg hv
  simp only [Set.mem_image, Set.mem_Ioo] at hmem
  obtain ⟨x, ⟨hx1, hx2⟩, hfx⟩ := hmem
  exact ⟨x, ⟨hx1, hx2⟩, hfx⟩

/-- ★ **`(1/2, 1)` 内的实根**：`f(1/2) < 0 < f(1) = q`。 -/
theorem root_in_half_one (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 + 3 * dlmin / 8) :
    ∃ x ∈ Set.Ioo (1 / 2 : ℝ) 1, mixedChar x b c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => mixedChar t b c) (Set.Icc (1 / 2 : ℝ) 1) :=
    (continuous_mixedChar b c).continuousOn
  obtain ⟨-, h1, -, -⟩ := mixed_reading_at_base_roots b c
  have hhalf : mixedChar (1 / 2) b c = (b * c) ^ 2 - (3 / 16 + 3 * dlmin / 8) := by
    unfold mixedChar
    rw [mixed_base_at_half]
    ring
  have hneg : mixedChar (1 / 2) b c < 0 := by
    rw [hhalf]
    linarith
  have hv : (0 : ℝ) ∈ Set.Ioo (mixedChar (1 / 2) b c) (mixedChar 1 b c) := by
    refine ⟨hneg, ?_⟩
    rw [h1]
    exact hq
  have himg := intermediate_value_Ioo (show (1 / 2 : ℝ) ≤ 1 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ (fun t : ℝ => mixedChar t b c) '' Set.Ioo (1 / 2 : ℝ) 1 := himg hv
  simp only [Set.mem_image, Set.mem_Ioo] at hmem
  obtain ⟨x, ⟨hx1, hx2⟩, hfx⟩ := hmem
  exact ⟨x, ⟨hx1, hx2⟩, hfx⟩

/-- ★ **`(1+h, 3/2)` 内的实根**：`f(1+h) = q > 0`、`f(3/2) = q − (3/16 − 3h/8) < 0`。 -/
theorem root_in_sm_half (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 - 3 * dlmin / 8) :
    ∃ x ∈ Set.Ioo (1 + dlmin) (3 / 2), mixedChar x b c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => mixedChar t b c)
      (Set.Icc (1 + dlmin) (3 / 2)) := (continuous_mixedChar b c).continuousOn
  obtain ⟨-, -, -, hsm⟩ := mixed_reading_at_base_roots b c
  have hth : mixedChar (3 / 2) b c = (b * c) ^ 2 - (3 / 16 - 3 * dlmin / 8) := by
    unfold mixedChar
    rw [mixed_base_at_three_halves]
    ring
  have hneg : mixedChar (3 / 2) b c < 0 := by
    rw [hth]
    linarith
  have hv : (0 : ℝ) ∈ Set.Ioo (mixedChar (3 / 2) b c) (mixedChar (1 + dlmin) b c) := by
    refine ⟨hneg, ?_⟩
    rw [hsm]
    exact hq
  have himg := intermediate_value_Ioo'
    (show 1 + dlmin ≤ 3 / 2 by linarith [dlmin_lt_half]) hcont
  have hmem : (0 : ℝ) ∈
      (fun t : ℝ => mixedChar t b c) '' Set.Ioo (1 + dlmin) (3 / 2) := himg hv
  simp only [Set.mem_image, Set.mem_Ioo] at hmem
  obtain ⟨x, ⟨hx1, hx2⟩, hfx⟩ := hmem
  exact ⟨x, ⟨hx1, hx2⟩, hfx⟩

/-- ★ **`(3/2, 2)` 内的实根**：`f(3/2) < 0 < f(2) = q`。 -/
theorem root_in_half_two (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 - 3 * dlmin / 8) :
    ∃ x ∈ Set.Ioo (3 / 2 : ℝ) 2, mixedChar x b c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => mixedChar t b c) (Set.Icc (3 / 2 : ℝ) 2) :=
    (continuous_mixedChar b c).continuousOn
  obtain ⟨-, -, h2, -⟩ := mixed_reading_at_base_roots b c
  have hth : mixedChar (3 / 2) b c = (b * c) ^ 2 - (3 / 16 - 3 * dlmin / 8) := by
    unfold mixedChar
    rw [mixed_base_at_three_halves]
    ring
  have hneg : mixedChar (3 / 2) b c < 0 := by
    rw [hth]
    linarith
  have hv : (0 : ℝ) ∈ Set.Ioo (mixedChar (3 / 2) b c) (mixedChar 2 b c) := by
    refine ⟨hneg, ?_⟩
    rw [h2]
    exact hq
  have himg := intermediate_value_Ioo (show (3 / 2 : ℝ) ≤ 2 by norm_num) hcont
  have hmem : (0 : ℝ) ∈ (fun t : ℝ => mixedChar t b c) '' Set.Ioo (3 / 2 : ℝ) 2 := himg hv
  simp only [Set.mem_image, Set.mem_Ioo] at hmem
  obtain ⟨x, ⟨hx1, hx2⟩, hfx⟩ := hmem
  exact ⟨x, ⟨hx1, hx2⟩, hfx⟩

/-- 四根的模式：各落在一个区间内、依次递增、都是零点。 -/
noncomputable def fourRootsPattern (b c x1 x2 x3 x4 : ℝ) : Prop :=
  x1 ∈ Set.Ioo (0 : ℝ) (1 / 2) ∧ x2 ∈ Set.Ioo (1 / 2 : ℝ) 1 ∧
    x3 ∈ Set.Ioo (1 + dlmin) (3 / 2) ∧ x4 ∈ Set.Ioo (3 / 2 : ℝ) 2 ∧
    x1 < x2 ∧ x2 < x3 ∧ x3 < x4 ∧
    mixedChar x1 b c = 0 ∧ mixedChar x2 b c = 0 ∧
    mixedChar x3 b c = 0 ∧ mixedChar x4 b c = 0

/-- ★★ **弱耦合 ⟹ 四个互不相同的实根**。 -/
theorem mixed_four_distinct_real (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 - 3 * dlmin / 8) :
    ∃ x1 x2 x3 x4 : ℝ, fourRootsPattern b c x1 x2 x3 x4 := by
  have hs' : (b * c) ^ 2 < 3 / 16 + 3 * dlmin / 8 := by
    linarith [dlmin_pos, hs]
  obtain ⟨x1, hx1, hf1⟩ := root_in_zero_half b c hq hs'
  obtain ⟨x2, hx2, hf2⟩ := root_in_half_one b c hq hs'
  obtain ⟨x3, hx3, hf3⟩ := root_in_sm_half b c hq hs
  obtain ⟨x4, hx4, hf4⟩ := root_in_half_two b c hq hs
  refine ⟨x1, x2, x3, x4, hx1, hx2, hx3, hx4, ?_, ?_, ?_, hf1, hf2, hf3, hf4⟩
  · linarith [hx1.1, hx1.2, hx2.1, hx2.2]
  · linarith [hx2.2, hx3.1, dlmin_pos]
  · linarith [hx3.2, hx4.1]

/-- ★★ **§67 判决**：阈值正；弱耦合 ⟹ 四点全实。 -/
theorem mixed_root_existence_verdict (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 - 3 * dlmin / 8) :
    (0 < weakQ) ∧ ∃ x1 x2 x3 x4 : ℝ, fourRootsPattern b c x1 x2 x3 x4 :=
  ⟨threshold_pos, mixed_four_distinct_real b c hq hs⟩

end MUFPF.MixedRootExistenceAudit
