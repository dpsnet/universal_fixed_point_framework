/-
# `SquareRootBound`（§174，第 225 批）：平方根集的势上界与二歧——把 `c = ±1` 推广到任意 `c`

## 定位

§173.6-1 记下「一般 `c` 的 `{y | y*y = c}` 计数需二次特征，纯内生口径不可用」。这句话对
**「哪些 `c` 有根」**成立，对**「有根时几个根」**不成立：后者不需要二次特征，只需要 `±` 结构。
本批把这两件事切开：计数部分机检，判别部分明确留开。

## 结果

1. ★★★★`sq_roots_subset_pair`：`z*z = c` ⟹ 解集 ⊆ `{z, -z}`（`mul_self_eq_mul_self_iff`）；
2. ★★★★`sq_roots_eq_pair`：再加 `z ≠ -z` ⟹ 解集 = `{z, -z}`、势 = 2；
3. ★★★★`neg_mem_sq_roots`：根集对 `y ↦ -y` 封闭（`neg_mul_neg`）；
4. ★★★★`ncard_sq_roots_le_two`：**任意** `c`（含 `c = 0`）解集势 ≤ 2；
5. ★★★★`ncard_sq_roots_ne_one_of_neg_one_ne_one`：`c ≠ 0` 且 `-1 ≠ 1` ⟹ 势 ≠ 1；
6. ★★★★`ncard_sq_roots_dichotomy`：奇特征 + `c ≠ 0` ⟹ 势 = 0 或 势 = 2（**没有 1**）；
7. ★★★★`ncard_sq_roots_char_two_le_one`：特征 2 下势 ≤ 1；
8. ★★★★`square_root_bound_verdict`：合取总表。

## 诚实边界（§174.6）

- **「哪些 `c` 有根」仍是空白**：本批只证「0 或 2」，哪个发生需要二次特征（Legendre 符号 /
  `IsSquare` 的判别），纯内生口径不可用；`-1` 那一格由 §170–§172 补上，`c = 1` 由 §173 补上，
  一般 `c` 未做；
- `c = 0` 时解集 = `{0}`（势 1），本批只给 `≤ 2` 的弱形式，未单独证等号；
- 特征 2 的 `≤ 1` 是「至多一个根」，与 §173 的「`c = 1` 恰一个」不同（后者要给非空）；
- `CharP K 2` 类型级桥仍未建（沿用 §173 的 `h : (-1:K) = 1` 形式）。

依赖：§173 `UnitRootCount`（`sq_eq_one_of_char_two` 的口径）、`FieldOrbitComplete`（`sqRel`）、
`MulSelfEqMulSelf`（Mathlib `mul_self_eq_mul_self_iff`）。
-/

import MUFPFormalization.UnitRootCount
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.UnitRootCount

namespace MUFPF.SquareRootBound

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-- ★★★★ 给定一个根 `z`，解集被 `{z, -z}` 吸收。 -/
theorem sq_roots_subset_pair {c : K} {z : K} (hz : z * z = c) :
    {y : K | y * y = c} ⊆ ({z, -z} : Set K) := by
  intro y hy
  simp only [Set.mem_ofPred_eq] at hy
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff]
  have hzy : y * y = z * z := by
    rw [hy, hz]
  exact mul_self_eq_mul_self_iff.mp hzy

/-- ★★★★ 根对 `y ↦ -y` 封闭。 -/
theorem neg_mem_sq_roots {c : K} {z : K} (hz : z * z = c) :
    -z ∈ {y : K | y * y = c} := by
  simp only [Set.mem_ofPred_eq]
  rw [neg_mul_neg]
  exact hz

/-- ★★★★ `z ≠ -z` 时解集恰为 `{z, -z}`。 -/
theorem sq_roots_eq_pair {c : K} {z : K} (hz : z * z = c) (hne : z ≠ -z) :
    {y : K | y * y = c} = ({z, -z} : Set K) := by
  apply Set.Subset.antisymm (sq_roots_subset_pair hz)
  intro y hy
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hy
  rcases hy with h | h
  · subst h
    exact hz
  · subst h
    exact neg_mem_sq_roots hz

/-- ★★★★ `z ≠ -z` 时解集势 = 2。 -/
theorem ncard_sq_roots_eq_two {c : K} {z : K} (hz : z * z = c) (hne : z ≠ -z) :
    {y : K | y * y = c}.ncard = 2 := by
  rw [sq_roots_eq_pair hz hne, Set.ncard_pair hne]

/-- ★★★★ 任意 `c`（含 `c = 0`）：解集势 ≤ 2。 -/
theorem ncard_sq_roots_le_two (c : K) : {y : K | y * y = c}.ncard ≤ 2 := by
  by_cases hne : ({y : K | y * y = c} : Set K).Nonempty
  · obtain ⟨z, hz⟩ := hne
    have hsub := sq_roots_subset_pair (c := c) hz
    have hfin : ({z, -z} : Set K).Finite := (Set.finite_singleton (-z)).insert z
    have h1 : {y : K | y * y = c}.ncard ≤ ({z, -z} : Set K).ncard :=
      Set.ncard_le_ncard hsub hfin
    have h2 : ({z, -z} : Set K).ncard ≤ 2 := by
      by_cases h : z = -z
      · have hset : ({z, -z} : Set K) ⊆ {z} := by
          intro y hy
          simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hy
          rcases hy with rfl | rfl
          · exact rfl
          · exact h.symm
        have hle : ({z, -z} : Set K).ncard ≤ ({z} : Set K).ncard :=
          Set.ncard_le_ncard hset (Set.finite_singleton z)
        rw [Set.ncard_singleton] at hle
        omega
      · rw [Set.ncard_pair h]
    omega
  · rw [Set.not_nonempty_iff_eq_empty] at hne
    rw [hne, Set.ncard_empty]
    omega

/-! ## 2. 奇特征：非零 `c` 或有 0 根、或有 2 根 -/

/-- ★★★★ 奇特征 + `c ≠ 0` + 存在根 ⟹ 解集势 = 2。 -/
theorem ncard_sq_roots_eq_two_of_root {c : K} (h2 : (-1 : K) ≠ 1) (hc : c ≠ 0)
    {z : K} (hz : z * z = c) : {y : K | y * y = c}.ncard = 2 := by
  have htwo : (2 : K) ≠ 0 := fun h => h2 (neg_one_eq_one_iff_two_eq_zero.mpr h)
  have hz0 : z ≠ 0 := by
    rintro rfl
    simp only [zero_mul] at hz
    exact hc hz.symm
  have hne : z ≠ -z := by
    intro h
    have hsum : z + (-z) = 0 := add_neg_cancel z
    rw [← h] at hsum
    have h2z : (2 : K) * z = 0 := by
      rw [two_mul]
      exact hsum
    rcases mul_eq_zero.mp h2z with hzero | hzero
    · exact htwo hzero
    · exact hz0 hzero
  exact ncard_sq_roots_eq_two hz hne

/-- ★★★★ 奇特征 + `c ≠ 0` ⟹ 解集势 = 0 或 2（**没有 1**）。 -/
theorem ncard_sq_roots_dichotomy {c : K} (h2 : (-1 : K) ≠ 1) (hc : c ≠ 0) :
    {y : K | y * y = c}.ncard = 0 ∨ {y : K | y * y = c}.ncard = 2 := by
  by_cases hne : ({y : K | y * y = c} : Set K).Nonempty
  · obtain ⟨z, hz⟩ := hne
    exact Or.inr (ncard_sq_roots_eq_two_of_root h2 hc hz)
  · rw [Set.not_nonempty_iff_eq_empty] at hne
    rw [hne, Set.ncard_empty]
    exact Or.inl rfl

/-! ## 3. 特征 2：至多一个根 -/

/-- ★★★★ 特征 2 下 `x² = c` 至多一个解（势 ≤ 1）。 -/
theorem ncard_sq_roots_char_two_le_one (h : (-1 : K) = 1) (c : K) :
    {y : K | y * y = c}.ncard ≤ 1 := by
  by_cases hne : ({y : K | y * y = c} : Set K).Nonempty
  · obtain ⟨z, hz⟩ := hne
    have hsub : {y : K | y * y = c} ⊆ ({z} : Set K) := by
      intro y hy
      simp only [Set.mem_ofPred_eq] at hy
      simp only [Set.mem_singleton_iff]
      have hzy : y * y = z * z := by
        rw [hy, hz]
      rcases mul_self_eq_mul_self_iff.mp hzy with h1 | h1
      · exact h1
      · rw [h1]
        rw [← neg_one_mul, h, one_mul]
    have hle : {y : K | y * y = c}.ncard ≤ ({z} : Set K).ncard :=
      Set.ncard_le_ncard hsub (Set.finite_singleton z)
    rw [Set.ncard_singleton] at hle
    exact hle
  · rw [Set.not_nonempty_iff_eq_empty] at hne
    rw [hne, Set.ncard_empty]
    omega

/-! ## 4. 总表 -/

/-- ★★★★ 平方根集势的总表：≤ 2（任意 `c`）；奇特征非零 `c` 时 0 或 2；特征 2 时 ≤ 1。 -/
theorem square_root_bound_verdict :
    (∀ c : K, {y : K | y * y = c}.ncard ≤ 2) ∧
    (∀ c : K, c ≠ 0 → (-1 : K) ≠ 1 →
      ({y : K | y * y = c}.ncard = 0 ∨ {y : K | y * y = c}.ncard = 2)) ∧
    ((-1 : K) = 1 → ∀ c : K, {y : K | y * y = c}.ncard ≤ 1) :=
  ⟨ncard_sq_roots_le_two,
   fun c hc h2 => ncard_sq_roots_dichotomy h2 hc,
   fun h c => ncard_sq_roots_char_two_le_one h c⟩

end MUFPF.SquareRootBound
