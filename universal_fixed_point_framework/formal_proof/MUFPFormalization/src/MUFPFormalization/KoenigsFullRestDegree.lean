/-
Koenigs 分母链 · 第 360 批
`qProd` 与 `fullRest` 的次数，走 355 已有的 `cmbG` 链，绕开 `qF` 的 `if Even` 归纳。

路线（每一项都在本文件里机检）：
1. `cmbF m = (X − 1) · cmbG m = X^(m+1) − 1`（355 `cmbF_eq`）⟹ `cmbG m` 首一、次数 `m`；
2. `mixedProd N = ∏_{m<N} cmbG m` 首一，次数 `∑_{m<N} m = N(N−1)/2`；
3. `mixedProd_split`（355）＋ `prod_posF`（355）＋ `card_odd_range`（354）＋ 359 的 `sqPoly` 次数
   ⟹ `∏_{m<N} posF m` 次数 `N/2`；
4. 相减 ⟹ `natDegree (qProd N) = N(N−1)/2 − N/2`；
5. `fullRest n = X^(n−1) · qProd (n−1)` ⟹ 次数 `(n−1) + ((n−1)(n−2)/2 − (n−1)/2)`；
6. 与 358 的 `natDegree_cDenPoly` 在 `n = 3..6` 上逐档对账（`(n−1) + (n−1)/2 + deg fullRest = deg cDenPoly`）。

零 sorry。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor
import MUFPFormalization.KoenigsRestDegree
import MUFPFormalization.KoenigsSqPolyDegree

namespace MUFPF.KoenigsFullRestDegree

open Polynomial
open MUFPF.KoenigsDenomFullFactor MUFPF.KoenigsDenomNegOrder MUFPF.KoenigsDenomPoly
open MUFPF.KoenigsRestDegree MUFPF.KoenigsSqPolyDegree

/-! ## 一、`X + 1` 与其幂 -/

/-- `X + 1` 首一。 -/
theorem monic_X_add_one : Monic ((X : Polynomial ℝ) + 1) := by
  simpa only [C_1] using monic_X_add_C (1 : ℝ)

/-- `natDegree (X + 1) = 1`。 -/
theorem natDegree_X_add_one : ((X : Polynomial ℝ) + 1).natDegree = 1 := by
  simpa only [C_1] using natDegree_X_add_C (1 : ℝ)

/-- `natDegree (X + 1)^k = k`。 -/
theorem natDegree_X_add_one_pow (k : ℕ) :
    (((X : Polynomial ℝ) + 1) ^ k).natDegree = k := by
  have hm := Monic.natDegree_pow (monic_X_add_one) k
  rw [natDegree_X_add_one] at hm
  simpa only [Nat.mul_one] using hm

/-! ## 二、`cmbG` 首一与次数 -/

/-- `cmbG m` 首一：由 `(X − 1) · cmbG m = X^(m+1) − 1`（355）倒推。 -/
theorem monic_cmbG (m : ℕ) : Monic (cmbG m) := by
  have hone : Monic ((X : Polynomial ℝ) - 1) := monic_X_sub_one
  have hprod : Monic (((X : Polynomial ℝ) - 1) * cmbG m) := by
    rw [show ((X : Polynomial ℝ) - 1) * cmbG m = cmbF m from rfl, cmbF_eq m]
    rw [show ((X : Polynomial ℝ) ^ (m + 1) - 1) = ((X : Polynomial ℝ) ^ (m + 1) - C (1 : ℝ)) by
      rw [C_1]]
    exact monic_X_pow_sub_C (1 : ℝ) (n := m + 1) (by omega)
  exact Monic.of_mul_monic_left hone hprod

/-- `natDegree (cmbG m) = m`：次数从乘积两端倒推。 -/
theorem natDegree_cmbG (m : ℕ) : (cmbG m).natDegree = m := by
  have hm := Monic.natDegree_mul (monic_X_sub_one) (monic_cmbG m)
  rw [show ((X : Polynomial ℝ) - 1) * cmbG m = cmbF m from rfl, cmbF_eq m] at hm
  rw [show ((X : Polynomial ℝ) ^ (m + 1) - 1) = ((X : Polynomial ℝ) ^ (m + 1) - C (1 : ℝ)) by
    rw [C_1]] at hm
  rw [natDegree_X_pow_sub_C] at hm
  rw [natDegree_X_sub_one] at hm
  omega

/-! ## 三、`mixedProd` 首一与次数 -/

/-- `mixedProd N` 首一。 -/
theorem monic_mixedProd (N : ℕ) : Monic (mixedProd N) := by
  rw [mixedProd]
  exact monic_prod_of_monic _ _ (fun m _ => monic_cmbG m)

/-- `natDegree (mixedProd N) = N(N−1)/2`。 -/
theorem natDegree_mixedProd (N : ℕ) : (mixedProd N).natDegree = N * (N - 1) / 2 := by
  rw [mixedProd]
  rw [natDegree_prod_of_monic (Finset.range N) cmbG (fun m _ => monic_cmbG m)]
  have hcongr : (∑ m ∈ Finset.range N, (cmbG m).natDegree) = ∑ m ∈ Finset.range N, m :=
    Finset.sum_congr rfl (fun m _ => natDegree_cmbG m)
  rw [hcongr, Finset.sum_range_id]

/-! ## 四、`posF` / `qProd` 首一与次数 -/

/-- `posF m` 首一（偶档 `X + 1`，奇档 `1`）。 -/
theorem monic_posF (m : ℕ) : Monic (posF m) := by
  rw [posF_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h]
    exact monic_X_add_one
  · rw [ite_eq_right h]
    exact monic_one

/-- `qF m` 首一（偶档 `sqPoly`，奇档 `geomPoly`）。 -/
theorem monic_qF (m : ℕ) : Monic (qF m) := by
  rw [qF_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h]
    have hpos : 2 ≤ m + 1 := by
      rcases h with ⟨k, hk⟩
      have : m + 1 ≠ 0 := Nat.succ_ne_zero m
      omega
    exact monic_sqPoly (t := (m + 1) / 2) (by omega)
  · rw [ite_eq_right h]
    exact monic_geomPoly (m + 1) (by omega)

/-- `∏_{m<N} posF m` 首一。 -/
theorem monic_prod_posF (N : ℕ) : Monic (∏ m ∈ Finset.range N, posF m) :=
  monic_prod_of_monic _ _ (fun m _ => monic_posF m)

/-- `natDegree (∏_{m<N} posF m) = N/2`（`prod_posF` ＋ `card_odd_range`）。 -/
theorem natDegree_prod_posF (N : ℕ) :
    (∏ m ∈ Finset.range N, posF m).natDegree = N / 2 := by
  rw [prod_posF N, card_odd_range N, natDegree_X_add_one_pow]

/-- `qProd N` 首一：`mixedProd = prodPos · qProd`，积首一 ⟹ 右因子首一。 -/
theorem monic_qProd (N : ℕ) : Monic (qProd N) := by
  have hp : Monic (∏ m ∈ Finset.range N, posF m) := monic_prod_posF N
  have hpq : Monic (mixedProd N) := monic_mixedProd N
  rw [mixedProd_split N] at hpq
  exact Monic.of_mul_monic_left hp hpq

/-- `natDegree (qProd N) = N(N−1)/2 − N/2`。 -/
theorem natDegree_qProd (N : ℕ) :
    (qProd N).natDegree = N * (N - 1) / 2 - N / 2 := by
  have hq : qProd N = ∏ m ∈ Finset.range N, qF m := rfl
  have hm := Monic.natDegree_mul (monic_prod_posF N) (monic_qProd N)
  rw [hq] at hm
  rw [← mixedProd_split N] at hm
  rw [natDegree_mixedProd N] at hm
  rw [natDegree_prod_posF N] at hm
  have hq' : (∏ m ∈ Finset.range N, qF m).natDegree = (qProd N).natDegree := by rw [hq]
  rw [hq'] at hm
  rw [show N * (N - 1) / 2 = N / 2 + (qProd N).natDegree from hm]
  exact (Nat.add_sub_cancel_left (N / 2) (qProd N).natDegree).symm

/-! ## 五、`fullRest` 首一与次数 -/

/-- `fullRest n` 首一。 -/
theorem monic_fullRest (n : ℕ) : Monic (fullRest n) := by
  rw [fullRest]
  exact Monic.mul (monic_X_pow (n - 1)) (monic_qProd (n - 1))

/-- `natDegree (fullRest n) = (n−1) + ((n−1)(n−2)/2 − (n−1)/2)`（`2 ≤ n`）。 -/
theorem natDegree_fullRest (n : ℕ) (hn : 2 ≤ n) :
    (fullRest n).natDegree = (n - 1) + ((n - 1) * (n - 2) / 2 - (n - 1) / 2) := by
  rw [fullRest]
  have hm := Monic.natDegree_mul (monic_X_pow (n - 1)) (monic_qProd (n - 1))
  rw [hm, natDegree_X_pow, natDegree_qProd]
  have hsub : (n - 1) - 1 = n - 2 := by omega
  rw [hsub]

/-! ## 六、数值档与与 358 的对账 -/

/-- 数值档：`fullRest` 次数 `n = 2..6` → `1, 2, 5, 8, 13`。 -/
theorem natDegree_fullRest_table :
    (fullRest 2).natDegree = 1 ∧ (fullRest 3).natDegree = 2 ∧ (fullRest 4).natDegree = 5 ∧
      (fullRest 5).natDegree = 8 ∧ (fullRest 6).natDegree = 13 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · exact (natDegree_fullRest 2 (by norm_num)).trans (by norm_num)
  · exact (natDegree_fullRest 3 (by norm_num)).trans (by norm_num)
  · exact (natDegree_fullRest 4 (by norm_num)).trans (by norm_num)
  · exact (natDegree_fullRest 5 (by norm_num)).trans (by norm_num)
  · exact (natDegree_fullRest 6 (by norm_num)).trans (by norm_num)

/-- 与 358 对账（`n = 3..6`）：`(n−1) + (n−1)/2 + deg fullRest = deg cDenPoly`。 -/
theorem den_fullRest_consistency :
    (2 + 1 + (fullRest 3).natDegree = (cDenPoly 3).natDegree) ∧
      (3 + 1 + (fullRest 4).natDegree = (cDenPoly 4).natDegree) ∧
      (4 + 2 + (fullRest 5).natDegree = (cDenPoly 5).natDegree) ∧
      (5 + 2 + (fullRest 6).natDegree = (cDenPoly 6).natDegree) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [natDegree_fullRest 3 (by norm_num), natDegree_cDenPoly 3 (by norm_num)]
  · rw [natDegree_fullRest 4 (by norm_num), natDegree_cDenPoly 4 (by norm_num)]
  · rw [natDegree_fullRest 5 (by norm_num), natDegree_cDenPoly 5 (by norm_num)]
  · rw [natDegree_fullRest 6 (by norm_num), natDegree_cDenPoly 6 (by norm_num)]

/-! ## 七、汇总 -/

/-- 本批打包：`cmbG` / `mixedProd` / `qProd` / `fullRest` 的首一与次数，含对账档。 -/
theorem fullRestDegree_verdict :
    Monic (cmbG 5) ∧ (cmbG 5).natDegree = 5 ∧
      (mixedProd 5).natDegree = 10 ∧ (qProd 5).natDegree = 8 ∧
      (fullRest 6).natDegree = 13 ∧ Monic (fullRest 6) ∧
      (6 - 1 + (6 - 1) / 2 + (fullRest 6).natDegree = (cDenPoly 6).natDegree) := by
  refine ⟨monic_cmbG 5, natDegree_cmbG 5, ?_, ?_, natDegree_fullRest_table.2.2.2.2,
    monic_fullRest 6, ?_⟩
  · exact (natDegree_mixedProd 5).trans (by norm_num)
  · exact (natDegree_qProd 5).trans (by norm_num)
  · exact den_fullRest_consistency.2.2.2

end MUFPF.KoenigsFullRestDegree
