/-
# `EulerCriterion`（§184，第 235 批）：逐元平方判别降为一个幂等式

## 定位

「哪些 `c` 是平方」从 §174.6-1 起挂了六批，一直是这条链上唯一没有载体的空白：
`sqImageSet` 只有存在式定义（`∃ z, y = z*z`），命题级只能「验」不能「判」。
纯内生规则禁止二次特征符号，也禁止枚举元素。

本批不用二次特征，也不用生成元：把判别写成**一个幂等式** `x ^ ((|K| − 1)/2) = 1`（Euler 判据），
并用「多项式根数 ≤ 次数」这条纯代数上界把它反着夹住：正向 `S ⊆ rootSet` 容易，反向靠基数夹逼，
从而得到 `sqImageSet K = rootSet (X^d − 1)` 的集合等式。

## 结构

1. 指数算术：`2 · d = |K| − 1`（`d := (|K| − 1)/2`，奇特征保证 `|K| − 1` 偶）；
2. 正向包含：`(z·z)^d = z^(2d) = z^(|K|−1) = 1`（`FiniteField.pow_card_sub_one_eq_one`）；
3. 上界：`X^d − 1` 的根集基数 ≤ `d`（`Polynomial.ncard_rootSet_le` + `natDegree_X_pow_sub_C`）；
4. 夹逼：`|S| = d`（§177）+ `S ⊆ rootSet` + `|rootSet| ≤ d` ⇒ `S = rootSet`；
5. 判别式：`x ∈ S ↔ x^d = 1`（`x = 0` 两侧同为假，§169 `zero_not_mem_sqImageSet`）；
6. 判定函数：`squareTest h2 x : Bool := decide (x^d = 1)` 与 `squareTest_eq_true_iff`；
7. 一致性：`(−1)^d = 1 ⟺ Even d`，与 §170／§178 的 `4 ∣ |K| − 1` 同源。

## 诚实边界（§184.6）

- `squareTest` 是「用等式代替枚举」，仍依赖 `Fintype.card K` 与 `decide`，不是多项式时间算法；
- 集合等式只在奇特征档（`(2:K) ≠ 0`）成立；特征 2 档 `|S| = |K| − 1`，公式不适用；
- 未把成员判定做成 `DecidablePred` 实例（避免与既有实例冲突），只给 Bool 函数与 iff；
- 未证 `X^d − 1` 可分（不需要：只用了根数上界）。
-/

import MUFPFormalization.SquareImageHalf
import MUFPFormalization.SquareImageShape
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquareImageHalf
open MUFPF.SquareImageShape
open MUFPF.NegOneSquare
open MUFPF.FullInvariantImage

namespace MUFPF.EulerCriterion

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-- 简写：`d := (|K| − 1)/2`。 -/
abbrev halfExp (K : Type u) [Fintype K] : ℕ := (Fintype.card K - 1) / 2

/-- 判据用的多项式 `X^d − 1`。 -/
noncomputable def halfPoly (K : Type u) [Field K] [Fintype K] : Polynomial K :=
  Polynomial.X ^ halfExp K - Polynomial.C (1 : K)

/-- ★★★★ `2 · d = |K| − 1`（奇特征）。 -/
theorem two_mul_half_exp (h2 : (2 : K) ≠ 0) : 2 * halfExp K = Fintype.card K - 1 := by
  have hev : Even (Fintype.card K - 1) := by
    have h := even_card_units_of_odd (K := K) h2
    rw [← Nat.card_eq_fintype_card] at h
    rwa [card_units_nat_eq] at h
  have hdvd : 2 ∣ Fintype.card K - 1 := even_iff_two_dvd.mp hev
  rw [halfExp, mul_comm, Nat.div_mul_cancel hdvd]

/-- ★★★ `d > 0`（奇特征）。 -/
theorem half_exp_pos (h2 : (2 : K) ≠ 0) : 0 < halfExp K := by
  have h2d := two_mul_half_exp (K := K) h2
  have hq : 2 ≤ Fintype.card K := Fintype.one_lt_card
  omega

/-- ★★★★ `halfPoly K ≠ 0`。 -/
theorem halfPoly_ne_zero (h2 : (2 : K) ≠ 0) : halfPoly K ≠ 0 :=
  (Polynomial.monic_X_pow_sub_C (1 : K) (Nat.pos_iff_ne_zero.mp (half_exp_pos h2))).ne_zero

/-- ★★★★ `z ^ (|K| − 1) = 1`（单位看作域元素）。 -/
theorem units_pow_card_sub_one (z : Kˣ) : (z : K) ^ (Fintype.card K - 1) = 1 :=
  FiniteField.pow_card_sub_one_eq_one (z : K) z.ne_zero

/-- ★★★★★ 平方集 ⊆ `rootSet (X^d − 1)`。 -/
theorem sqImageSet_subset_rootSet (h2 : (2 : K) ≠ 0) :
    sqImageSet K ⊆ (halfPoly K).rootSet K := by
  rintro x ⟨z, rfl⟩
  have h2d := two_mul_half_exp (K := K) h2
  have hsplit : halfExp K + halfExp K = Fintype.card K - 1 := by
    rw [← two_mul, h2d]
  rw [Polynomial.mem_rootSet_of_ne (halfPoly_ne_zero h2)]
  have hval : (Polynomial.aeval ((z : K) * (z : K))) (halfPoly K)
      = ((z : K) * (z : K)) ^ halfExp K - 1 := by simp [halfPoly]
  rw [hval, mul_pow, ← pow_add, hsplit, units_pow_card_sub_one]
  ring

/-- ★★★★★ 根集基数 ≤ `d`（纯代数上界，不用分裂域）。 -/
theorem rootSet_ncard_le (h2 : (2 : K) ≠ 0) :
    Set.ncard ((halfPoly K).rootSet K) ≤ halfExp K := by
  have h := Polynomial.ncard_rootSet_le (halfPoly K) K
  rw [halfPoly, Polynomial.natDegree_X_pow_sub_C] at h
  exact h

/-- ★★★★★ 平方集 = `rootSet (X^d − 1)`（奇特征）。 -/
theorem sqImageSet_eq_rootSet (h2 : (2 : K) ≠ 0) :
    sqImageSet K = (halfPoly K).rootSet K := by
  refine Set.eq_of_subset_of_ncard_le (sqImageSet_subset_rootSet h2) ?_
  rw [sqImageSet_ncard_eq_half h2]
  exact rootSet_ncard_le h2

/-- ★★★★★ Euler 判据：`x` 是平方 ⟺ `x^((|K|−1)/2) = 1`。 -/
theorem mem_sqImageSet_iff_pow_half (h2 : (2 : K) ≠ 0) (x : K) :
    x ∈ sqImageSet K ↔ x ^ halfExp K = 1 := by
  rw [sqImageSet_eq_rootSet h2, Polynomial.mem_rootSet_of_ne (halfPoly_ne_zero h2)]
  have hval : (Polynomial.aeval x) (halfPoly K) = x ^ halfExp K - 1 := by simp [halfPoly]
  rw [hval, sub_eq_zero]

/-- ★★★★★ 平方判定：`decide (x^d = 1)`——把「存在某个 `z`」换成一次幂运算。 -/
noncomputable def squareTest (h2 : (2 : K) ≠ 0) (x : K) : Bool :=
  decide (x ^ halfExp K = 1)

/-- ★★★★★ 判定函数与平方集一致。 -/
theorem squareTest_eq_true_iff (h2 : (2 : K) ≠ 0) (x : K) :
    squareTest h2 x = true ↔ x ∈ sqImageSet K := by
  rw [mem_sqImageSet_iff_pow_half h2]
  simp [squareTest]

/-- ★★★★ `(2:K) ≠ 0 ⇒ (−1:K) ≠ 1`。 -/
theorem neg_one_ne_one_of_two_ne_zero (h2 : (2 : K) ≠ 0) : (-1 : K) ≠ 1 := by
  intro h
  apply h2
  have h' := congrArg (fun t : K => t + 1) h
  simpa [one_add_one_eq_two] using h'.symm

/-- ★★★★ `(−1)^d = 1 ⟺ d` 偶（与 §170／§178 的 `4 ∣ |K| − 1` 同源）。 -/
theorem neg_one_pow_half_eq_one_iff (h2 : (2 : K) ≠ 0) :
    (-1 : K) ^ halfExp K = 1 ↔ Even (halfExp K) := by
  have hne := neg_one_ne_one_of_two_ne_zero (K := K) h2
  rcases Nat.even_or_odd (halfExp K) with he | ho
  · rw [he.neg_one_pow]
    exact ⟨fun _ => he, fun _ => rfl⟩
  · rw [ho.neg_one_pow]
    exact ⟨fun h => absurd h hne, fun h => absurd h (Nat.not_even_iff_odd.mpr ho)⟩

/-- ★★★★ `(−1)` 是平方 ⟺ `d` 偶（Euler 侧重述 `4 ∣ |K| − 1`）。 -/
theorem neg_one_mem_sqImageSet_iff (h2 : (2 : K) ≠ 0) :
    (-1 : K) ∈ sqImageSet K ↔ Even (halfExp K) := by
  rw [mem_sqImageSet_iff_pow_half h2]
  exact neg_one_pow_half_eq_one_iff h2

/-- ★★★★★ 五合取判决：指数算术 / 集合等式 / Euler 判据 / 判定函数 / `−1` 一致性。 -/
theorem euler_criterion_verdict (h2 : (2 : K) ≠ 0) :
    (2 * halfExp K = Fintype.card K - 1) ∧
    (sqImageSet K = (halfPoly K).rootSet K) ∧
    (∀ x : K, x ∈ sqImageSet K ↔ x ^ halfExp K = 1) ∧
    (∀ x : K, squareTest h2 x = true ↔ x ∈ sqImageSet K) ∧
    ((-1 : K) ∈ sqImageSet K ↔ Even (halfExp K)) :=
  ⟨two_mul_half_exp h2, sqImageSet_eq_rootSet h2,
   fun x => mem_sqImageSet_iff_pow_half h2 x, fun x => squareTest_eq_true_iff h2 x,
   neg_one_mem_sqImageSet_iff h2⟩

end MUFPF.EulerCriterion
