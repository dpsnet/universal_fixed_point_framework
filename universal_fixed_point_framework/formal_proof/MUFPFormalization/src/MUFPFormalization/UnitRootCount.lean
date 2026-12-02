/-
# `UnitRootCount`（§173，第 224 批）：`x² = 1` 的解数——特征 2 下**唯一**，奇特征下 2 个

## 定位

`notes §172.4` 的四格表里，第四格（特征 2、`x² = -1`）只有数值 4/4，机检只到「`1` 是根」，
没证「只有 `1`」。本批闭合这一格，并顺手给出 `x² = 1` 自身的计数（奇特征 2 个、特征 2 一个），
把四格表变成两张定理。

## 结果

1. ★★★★`sq_eq_one_of_char_two (h : (-1:K) = 1) (ha : a*a = 1) : a = 1`
   （`sq_eq_one_iff` 摊 `±1`，再用 §143 `sqRel_eq_eq` 把 `±` 塌成等号——这是 `CharTwoCollapse`
   第一次被用在「解集计数」而不是「类空间塌缩」的语境）；
2. ★★★★`sq_eq_one_set_eq_singleton_of_char_two`／`ncard_sq_eq_one_of_char_two`：`{y | y*y = 1} = {1}`、势 1；
3. ★★★★`sq_eq_neg_one_set_eq_singleton_of_char_two`／`ncard_sq_eq_neg_one_of_char_two`：
   特征 2 下 `{y | y*y = -1} = {1}`、势 1——§172.4 第四格**闭合**；
4. ★★★★`sq_eq_one_set_eq_pair_of_neg_one_ne_one`／`ncard_sq_eq_one_of_neg_one_ne_one`：
   奇特征下 `{y | y*y = 1} = {1, -1}`、势 2；
5. ★★★★`unit_root_count_verdict_char_two`／`unit_root_count_verdict_odd`：四格表的两张定理版。

## 诚实边界（§173.6）

- 本批只做 `1` 与 `-1` 两个目标值；一般 `c` 的 `{y | y*y = c}` 计数（`c` 是平方 vs 非平方）仍是
  **二次特征**问题，纯内生口径不可用——这是 §171.6-2／§172.6-2 同一条阻塞，本批未越过；
- 特征 2 的「重根」几何（`(a-1)² = 0`）没有显式陈述：证明走的是 `±` 塌缩，不是重根；
- `degenerate_ncard` 的 `Fin n` 参数化、`(p, n)` 唯一性、§166「特征 = 2 本身未机检」照旧挂账。

依赖：§172 `NegOneRootCount`（四格表右两格）、§143 `CharTwoCollapse`（`neg_one_eq_one_iff_two_eq_zero`、
`sqRel_eq_eq`）、`FieldOrbitComplete`（`sqRel` 定义）。
-/

import MUFPFormalization.NegOneRootCount
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.FieldOrbitComplete
open MUFPF.NegOneRootCount

namespace MUFPF.UnitRootCount

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 特征 2：`x² = 1` 唯一 -/

/-- ★★★★ 特征 2 下 `a * a = 1` 强制 `a = 1`（`±` 塌成等号）。 -/
theorem sq_eq_one_of_char_two (h : (-1 : K) = 1) {a : K} (ha : a * a = 1) : a = 1 := by
  have hpow : a ^ 2 = 1 := by
    rw [pow_two]
    exact ha
  have hrel : sqRel a 1 := by
    rcases sq_eq_one_iff.mp hpow with h1 | h1
    · exact Or.inl h1
    · exact Or.inr h1
  exact (sqRel_eq_eq h).mp hrel

/-- ★★★★ 特征 2 下 `{y | y*y = 1} = {1}`。 -/
theorem sq_eq_one_set_eq_singleton_of_char_two (h : (-1 : K) = 1) :
    {y : K | y * y = 1} = {1} := by
  ext y
  simp only [Set.mem_ofPred_eq, Set.mem_singleton_iff]
  constructor
  · intro hy
    exact sq_eq_one_of_char_two h hy
  · rintro rfl
    exact one_mul 1

/-- ★★★★ 特征 2 下 `x² = 1` 的解数 = 1。 -/
theorem ncard_sq_eq_one_of_char_two (h : (-1 : K) = 1) :
    {y : K | y * y = 1}.ncard = 1 := by
  rw [sq_eq_one_set_eq_singleton_of_char_two h, Set.ncard_singleton]

/-- ★★★★ 特征 2 下 `{y | y*y = -1} = {1}`（§172.4 第四格）。 -/
theorem sq_eq_neg_one_set_eq_singleton_of_char_two (h : (-1 : K) = 1) :
    {y : K | y * y = -1} = {1} := by
  ext y
  simp only [Set.mem_ofPred_eq, Set.mem_singleton_iff]
  constructor
  · intro hy
    rw [h] at hy
    exact sq_eq_one_of_char_two h hy
  · rintro rfl
    rw [h]
    exact one_mul 1

/-- ★★★★ 特征 2 下 `x² = -1` 的解数 = 1。 -/
theorem ncard_sq_eq_neg_one_of_char_two (h : (-1 : K) = 1) :
    {y : K | y * y = -1}.ncard = 1 := by
  rw [sq_eq_neg_one_set_eq_singleton_of_char_two h, Set.ncard_singleton]

/-! ## 2. 奇特征：`x² = 1` 恰 2 个 -/

/-- ★★★★ 奇特征下 `{y | y*y = 1} = {1, -1}`。 -/
theorem sq_eq_one_set_eq_pair_of_neg_one_ne_one (h2 : (-1 : K) ≠ 1) :
    {y : K | y * y = 1} = {1, -1} := by
  ext y
  simp only [Set.mem_ofPred_eq, Set.mem_insert_iff, Set.mem_singleton_iff]
  constructor
  · intro hy
    have hpow : y ^ 2 = 1 := by
      rw [pow_two]
      exact hy
    exact sq_eq_one_iff.mp hpow
  · rintro (rfl | rfl)
    · exact one_mul 1
    · show (-1) * (-1) = 1
      rw [neg_mul_neg, one_mul]

/-- ★★★★ 奇特征下 `x² = 1` 的解数 = 2。 -/
theorem ncard_sq_eq_one_of_neg_one_ne_one (h2 : (-1 : K) ≠ 1) :
    {y : K | y * y = 1}.ncard = 2 := by
  rw [sq_eq_one_set_eq_pair_of_neg_one_ne_one h2, Set.ncard_pair (a := (1 : K)) (b := (-1 : K)) (Ne.symm h2)]

/-! ## 3. 四格表的两张定理 -/

/-- ★★★★ 特征 2 格：`x² = 1` 与 `x² = -1` 都只有唯一解 `1`。 -/
theorem unit_root_count_verdict_char_two (h : (-1 : K) = 1) :
    ({y : K | y * y = 1}.ncard = 1) ∧
    ({y : K | y * y = -1}.ncard = 1) ∧
    ({y : K | y * y = -1} = {1}) :=
  ⟨ncard_sq_eq_one_of_char_two h,
   ncard_sq_eq_neg_one_of_char_two h,
   sq_eq_neg_one_set_eq_singleton_of_char_two h⟩

/-- ★★★★ 奇特征格：`x² = 1` 恰 2 解，`x² = -1` 的解数由 `4 ∣ q−1` 判定。 -/
theorem unit_root_count_verdict_odd (h2 : (-1 : K) ≠ 1) :
    ({y : K | y * y = 1}.ncard = 2) ∧
    (({y : K | y * y = -1}.ncard = 2) ↔ 4 ∣ Fintype.card K - 1) :=
  ⟨ncard_sq_eq_one_of_neg_one_ne_one h2, (neg_one_root_count_verdict h2).1⟩

end MUFPF.UnitRootCount
