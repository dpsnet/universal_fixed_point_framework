/-
Koenigs 分母链 · 第 359 批
`sqPoly` 的首一性与次数（`2t − 2`），以及 `∑_{m<N} (m % 2) = N / 2` 计数引理。

背景：355 只给了 `sqPoly t * (X² − 1) = X^(2t) − 1` 与 `qF` 的 `if Even` 定义，未给 `sqPoly`
本身的次数；`qProd` / `fullRest` 的次数因此挂空。本批补上"偶数次档"这一侧的次数，并把
`if Even` 折算需要的奇偶计数独立成引理（`∑ m % 2 = N / 2`），为第 360 批合成 `qProd` 次数铺路。

全部定理机检通过，零 sorry。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor

namespace MUFPF.KoenigsSqPolyDegree

open Polynomial MUFPF.KoenigsDenomFullFactor

/-! ## 一、`X² − 1` 的首一性与次数 -/

/-- `X² − 1` 首一。 -/
theorem monic_X_sq_sub_one : Monic ((X : Polynomial ℝ) ^ 2 - 1) := by
  have h : ((X : Polynomial ℝ) ^ 2 - C (1 : ℝ)) = ((X : Polynomial ℝ) ^ 2 - 1) := by
    rw [C_1]
  rw [← h]
  exact monic_X_pow_sub_C (1 : ℝ) (n := 2) (by norm_num)

/-- `natDegree (X² − 1) = 2`。 -/
theorem natDegree_X_sq_sub_one : ((X : Polynomial ℝ) ^ 2 - 1).natDegree = 2 := by
  have h : ((X : Polynomial ℝ) ^ 2 - C (1 : ℝ)) = ((X : Polynomial ℝ) ^ 2 - 1) := by
    rw [C_1]
  rw [← h]
  exact natDegree_X_pow_sub_C

/-! ## 二、`sqPoly` 的首一性与次数 -/

/-- `sqPoly t = ∑_{i<t} X^(2i)` 首一（`t ≥ 1`）。由 355 的乘积等式倒推，不走归纳。 -/
theorem monic_sqPoly {t : ℕ} (ht : 1 ≤ t) : Monic (sqPoly t) := by
  have hone : Monic ((X : Polynomial ℝ) ^ 2 - 1) := monic_X_sq_sub_one
  have hprod : Monic (sqPoly t * ((X : Polynomial ℝ) ^ 2 - 1)) := by
    rw [sqPoly_mul_sq_sub_one t]
    rw [show ((X : Polynomial ℝ) ^ (2 * t) - 1) = ((X : Polynomial ℝ) ^ (2 * t) - C (1 : ℝ)) by
      rw [C_1]]
    exact monic_X_pow_sub_C (1 : ℝ) (n := 2 * t) (by omega)
  exact Monic.of_mul_monic_right hone hprod

/-- 次数可加式：`deg (sqPoly t) + 2 = 2t`（`t ≥ 1`）。 -/
theorem natDegree_sqPoly_add_two {t : ℕ} (ht : 1 ≤ t) :
    (sqPoly t).natDegree + 2 = 2 * t := by
  have hp : Monic (sqPoly t) := monic_sqPoly ht
  have hq : Monic ((X : Polynomial ℝ) ^ 2 - 1) := monic_X_sq_sub_one
  have hm := Monic.natDegree_mul hp hq
  rw [sqPoly_mul_sq_sub_one t] at hm
  rw [natDegree_X_sq_sub_one] at hm
  have h2 : ((X : Polynomial ℝ) ^ (2 * t) - 1).natDegree = 2 * t := by
    rw [show ((X : Polynomial ℝ) ^ (2 * t) - 1) = ((X : Polynomial ℝ) ^ (2 * t) - C (1 : ℝ)) by
      rw [C_1]]
    exact natDegree_X_pow_sub_C
  rw [h2] at hm
  omega

/-- `natDegree (sqPoly t) = 2t − 2`（`t ≥ 1`）。 -/
theorem natDegree_sqPoly {t : ℕ} (ht : 1 ≤ t) : (sqPoly t).natDegree = 2 * t - 2 := by
  have h := natDegree_sqPoly_add_two ht
  omega

/-- 数值档：`t = 1..5` 的次数 `0, 2, 4, 6, 8`。 -/
theorem natDegree_sqPoly_table :
    (sqPoly 1).natDegree = 0 ∧ (sqPoly 2).natDegree = 2 ∧ (sqPoly 3).natDegree = 4 ∧
      (sqPoly 4).natDegree = 6 ∧ (sqPoly 5).natDegree = 8 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · exact (natDegree_sqPoly (t := 1) (by norm_num)).trans (by norm_num)
  · exact (natDegree_sqPoly (t := 2) (by norm_num)).trans (by norm_num)
  · exact (natDegree_sqPoly (t := 3) (by norm_num)).trans (by norm_num)
  · exact (natDegree_sqPoly (t := 4) (by norm_num)).trans (by norm_num)
  · exact (natDegree_sqPoly (t := 5) (by norm_num)).trans (by norm_num)

/-! ## 三、奇偶计数：`∑_{m<N} (m % 2) = N / 2` -/

/-- `range N` 内各数取模 2 之和 = `⌊N/2⌋`（即其中奇数的个数）。 -/
theorem sum_mod_two (N : ℕ) : (∑ m ∈ Finset.range N, m % 2) = N / 2 := by
  induction N with
  | zero => simp
  | succ N ih =>
      rw [Finset.sum_range_succ, ih]
      omega

/-- 数值档：`N = 0..6` 的计数 `0, 0, 1, 1, 2, 2, 3`。 -/
theorem sum_mod_two_table :
    (∑ m ∈ Finset.range 1, m % 2) = 0 ∧ (∑ m ∈ Finset.range 2, m % 2) = 1 ∧
      (∑ m ∈ Finset.range 3, m % 2) = 1 ∧ (∑ m ∈ Finset.range 4, m % 2) = 2 ∧
      (∑ m ∈ Finset.range 5, m % 2) = 2 ∧ (∑ m ∈ Finset.range 6, m % 2) = 3 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact (sum_mod_two 1).trans (by norm_num)
  · exact (sum_mod_two 2).trans (by norm_num)
  · exact (sum_mod_two 3).trans (by norm_num)
  · exact (sum_mod_two 4).trans (by norm_num)
  · exact (sum_mod_two 5).trans (by norm_num)
  · exact (sum_mod_two 6).trans (by norm_num)

/-! ## 四、汇总 -/

/-- 本批打包：`sqPoly` 首一与次数、计数引理、两处数值档。 -/
theorem sqPolyDegree_verdict :
    Monic (sqPoly 3) ∧ (sqPoly 3).natDegree = 4 ∧
      (sqPoly 1).natDegree = 0 ∧ (∑ m ∈ Finset.range 6, m % 2) = 3 ∧
      (∀ t : ℕ, 1 ≤ t → (sqPoly t).natDegree = 2 * t - 2) :=
  ⟨monic_sqPoly (by norm_num), natDegree_sqPoly_table.2.2.1,
    natDegree_sqPoly_table.1, sum_mod_two_table.2.2.2.2.2,
    fun t ht => natDegree_sqPoly ht⟩

end MUFPF.KoenigsSqPolyDegree
