/-
  MUFPF · 第 358 批：次数的除法形态与两侧余因子次数（`KoenigsRestDegree`）

第 351 批把分母次数写成**无除法**的 `2 · natDegree = (n−1)(n+2)`；第 352 批把
`cDenPoly n` 拆成 `(X − 1)^(n−1) · restGeo n`（`restGeo n = X^(n−1) · ∏ geomPoly (m+1)`），
第 357 批又给出补位余因子 `zeroRest n = (X − 1)^(n−1) · ∏ geomPoly (m+1)`。三批都**没有**
给出任一余因子的次数，351 的除法形态也一直悬着。本批补三件：

  ① `geomPoly k` 的首一性与次数 `k − 1`（`k ≥ 1`）；
  ② 分母次数落地：`natDegree (cDenPoly n) = (n−1)(n+2)/2`（`n ≥ 2`）；
  ③ 两侧余因子次数：`natDegree (restGeo n) = natDegree (zeroRest n) = (n−1)n/2`（`n ≥ 2`）。

口径与 351 一致：先出无除法式（`2 · deg = …`），再用 `Nat.mul_div_cancel_left` 换成除法式。

`geomPoly` 的首一性不走归纳：借 352 的 `geomPoly k * (X − 1) = X^k − 1`——右侧首一、
左因子 `(X − 1)` 首一，由 `Monic.of_mul_monic_right` 倒推；次数则用 `Monic.natDegree_mul`
把同一等式两侧的次数对上（`k = natDegree geomPoly k + 1`）。

诚实标价：第 355 批的合并余因子 `fullRest`（含 `qProd`）次数不在本批——它还要
`sqPoly` 的次数与 `∑ (m % 2) = N / 2` 的计数；复域、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime` 仍不在。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFactor
import MUFPFormalization.KoenigsDenomDegree
import MUFPFormalization.KoenigsZeroRootMultiplicity

namespace MUFPF.KoenigsRestDegree

open Polynomial MUFPF.KoenigsDenomFactor MUFPF.KoenigsDenomPoly MUFPF.KoenigsDenomDegree
  MUFPF.KoenigsZeroRootMultiplicity

/-! ### 一、`X − 1` 与 `geomPoly` 的次数 -/

/-- `(X − 1)` 首一。 -/
theorem monic_X_sub_one : ((X : Polynomial ℝ) - 1).Monic := by
  simpa using monic_X_sub_C (1 : ℝ)

/-- `(X − 1)` 的次数 = `1`。 -/
theorem natDegree_X_sub_one : ((X : Polynomial ℝ) - 1).natDegree = 1 := by
  simpa using natDegree_X_sub_C (1 : ℝ)

/-- `(X − 1)^m` 的次数 = `m`。 -/
theorem natDegree_X_sub_one_pow (m : ℕ) :
    (((X : Polynomial ℝ) - 1) ^ m).natDegree = m := by
  rw [monic_X_sub_one.natDegree_pow, natDegree_X_sub_one, Nat.mul_one]

/-- `geomPoly k` 首一（`k ≥ 1`）：由 `geomPoly k * (X − 1) = X^k − 1` 倒推。 -/
theorem monic_geomPoly (k : ℕ) (hk : 1 ≤ k) : (geomPoly k).Monic := by
  have hpq : (geomPoly k * ((X : Polynomial ℝ) - 1)).Monic := by
    rw [geomPoly_mul_sub_one k]
    exact monic_X_pow_sub_C (1 : ℝ) (by omega)
  exact Monic.of_mul_monic_right monic_X_sub_one hpq

/-- `geomPoly k` 的次数 = `k − 1`（`k ≥ 1`）。 -/
theorem natDegree_geomPoly (k : ℕ) (hk : 1 ≤ k) : (geomPoly k).natDegree = k - 1 := by
  have hpow : (geomPoly k * ((X : Polynomial ℝ) - 1)).natDegree = k := by
    rw [geomPoly_mul_sub_one k]
    exact natDegree_X_pow_sub_C
  have h := Monic.natDegree_mul (monic_geomPoly k hk) monic_X_sub_one
  rw [hpow, natDegree_X_sub_one] at h
  omega

/-- 因子乘积 `∏_{m<N} geomPoly (m+1)` 的次数 = `∑_{m<N} m`（任意上界 `N`）。 -/
theorem natDegree_geomProd_gen (N : ℕ) :
    (∏ m ∈ Finset.range N, geomPoly (m + 1)).natDegree
      = ∑ m ∈ Finset.range N, m := by
  rw [natDegree_prod_of_monic]
  · apply Finset.sum_congr rfl
    intro m _
    exact natDegree_geomPoly (m + 1) (by omega)
  · intro m _
    exact monic_geomPoly (m + 1) (by omega)

/-- 因子乘积 `∏_{m<n−1} geomPoly (m+1)` 的次数 = `∑_{m<n−1} m`。 -/
theorem natDegree_geomProd (n : ℕ) :
    (∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).natDegree
      = ∑ m ∈ Finset.range (n - 1), m :=
  natDegree_geomProd_gen (n - 1)

/-! ### 二、`(X − 1)` 侧的余因子 `restGeo` -/

/-- `(X − 1)^(n−1)` 的补因子（352 的余因子，本批命名）。 -/
noncomputable def restGeo (n : ℕ) : Polynomial ℝ :=
  (X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)

/-- 分解式：`cDenPoly n = (X − 1)^(n−1) · restGeo n`（352 的 `cDenPoly_factor`）。 -/
theorem cDenPoly_restGeo (n : ℕ) :
    cDenPoly n = ((X : Polynomial ℝ) - 1) ^ (n - 1) * restGeo n := by
  rw [cDenPoly_factor n]
  simp only [restGeo]

/-- `restGeo n` 首一。 -/
theorem monic_restGeo (n : ℕ) : (restGeo n).Monic := by
  unfold restGeo
  exact (monic_X_real.pow (n - 1)).mul
    (monic_prod_of_monic _ _ (fun m _ => monic_geomPoly (m + 1) (by omega)))

/-- 次数可加：`natDegree (cDenPoly n) = (n−1) + natDegree (restGeo n)`。 -/
theorem natDegree_split_restGeo (n : ℕ) :
    (cDenPoly n).natDegree = (n - 1) + (restGeo n).natDegree := by
  rw [cDenPoly_restGeo n,
    Monic.natDegree_mul (monic_X_sub_one.pow (n - 1)) (monic_restGeo n),
    natDegree_X_sub_one_pow]

/-- **余因子次数（无除法）**：`2 · deg restGeo = (n−1)n`，`n ≥ 2`。 -/
theorem natDegree_restGeo_two_mul (n : ℕ) (hn : 2 ≤ n) :
    2 * (restGeo n).natDegree = (n - 1) * n := by
  obtain ⟨x, rfl⟩ : ∃ x, n = x + 2 := ⟨n - 2, by omega⟩
  have hsub : x + 2 - 1 = x + 1 := by omega
  have hdeg : (restGeo (x + 2)).natDegree = (x + 1) + ∑ m ∈ Finset.range (x + 1), m := by
    unfold restGeo
    rw [hsub,
      Monic.natDegree_mul (monic_X_real.pow (x + 1))
        (monic_prod_of_monic _ _ (fun m _ => monic_geomPoly (m + 1) (by omega))),
      natDegree_X_pow, natDegree_geomProd_gen]
  rw [hsub, hdeg]
  have hsum : (∑ m ∈ Finset.range (x + 1), m) * 2 = (x + 1) * x :=
    Finset.sum_range_id_mul_two (x + 1)
  nlinarith [hsum]

/-- **余因子次数（除法形态）**：`natDegree (restGeo n) = (n−1)n / 2`，`n ≥ 2`。 -/
theorem natDegree_restGeo (n : ℕ) (hn : 2 ≤ n) :
    (restGeo n).natDegree = ((n - 1) * n) / 2 := by
  rw [← natDegree_restGeo_two_mul n hn]
  exact (Nat.mul_div_cancel_left _ (by norm_num : 0 < 2)).symm

/-! ### 三、`X` 侧的余因子 `zeroRest`（357） -/

/-- `zeroRest n` 首一。 -/
theorem monic_zeroRest (n : ℕ) : (zeroRest n).Monic := by
  unfold zeroRest
  exact (monic_X_sub_one.pow (n - 1)).mul
    (monic_prod_of_monic _ _ (fun m _ => monic_geomPoly (m + 1) (by omega)))

/-- 次数可加：`natDegree (cDenPoly n) = (n−1) + natDegree (zeroRest n)`。 -/
theorem natDegree_split_zeroRest (n : ℕ) :
    (cDenPoly n).natDegree = (n - 1) + (zeroRest n).natDegree := by
  rw [cDenPoly_zero_factor n,
    Monic.natDegree_mul (monic_X_real.pow (n - 1)) (monic_zeroRest n),
    natDegree_X_pow]

/-- **余因子次数（无除法）**：`2 · deg zeroRest = (n−1)n`，`n ≥ 2`。 -/
theorem natDegree_zeroRest_two_mul (n : ℕ) (hn : 2 ≤ n) :
    2 * (zeroRest n).natDegree = (n - 1) * n := by
  obtain ⟨x, rfl⟩ : ∃ x, n = x + 2 := ⟨n - 2, by omega⟩
  have hsub : x + 2 - 1 = x + 1 := by omega
  have hdeg : (zeroRest (x + 2)).natDegree = (x + 1) + ∑ m ∈ Finset.range (x + 1), m := by
    unfold zeroRest
    rw [hsub,
      Monic.natDegree_mul (monic_X_sub_one.pow (x + 1))
        (monic_prod_of_monic _ _ (fun m _ => monic_geomPoly (m + 1) (by omega))),
      natDegree_X_sub_one_pow, natDegree_geomProd_gen]
  rw [hsub, hdeg]
  have hsum : (∑ m ∈ Finset.range (x + 1), m) * 2 = (x + 1) * x :=
    Finset.sum_range_id_mul_two (x + 1)
  nlinarith [hsum]

/-- **余因子次数（除法形态）**：`natDegree (zeroRest n) = (n−1)n / 2`，`n ≥ 2`。 -/
theorem natDegree_zeroRest (n : ℕ) (hn : 2 ≤ n) :
    (zeroRest n).natDegree = ((n - 1) * n) / 2 := by
  rw [← natDegree_zeroRest_two_mul n hn]
  exact (Nat.mul_div_cancel_left _ (by norm_num : 0 < 2)).symm

/-- 两侧余因子次数相等（分解互补的直接推论）。 -/
theorem restGeo_zeroRest_deg_eq (n : ℕ) (hn : 2 ≤ n) :
    (restGeo n).natDegree = (zeroRest n).natDegree := by
  rw [natDegree_restGeo n hn, natDegree_zeroRest n hn]

/-! ### 四、分母次数的除法形态 -/

/-- **分母次数落地**：`natDegree (cDenPoly n) = (n−1)(n+2) / 2`，`n ≥ 2`。 -/
theorem natDegree_cDenPoly (n : ℕ) (hn : 2 ≤ n) :
    (cDenPoly n).natDegree = ((n - 1) * (n + 2)) / 2 := by
  rw [← natDegree_two_mul n hn]
  exact (Nat.mul_div_cancel_left _ (by norm_num : 0 < 2)).symm

/-- 具体档核对：`n = 2..6`（余因子 `1,3,6,10,15`；分母 `2,5,9,14,20`）。 -/
theorem natDegree_table :
    (restGeo 2).natDegree = 1 ∧ (restGeo 3).natDegree = 3 ∧
      (restGeo 4).natDegree = 6 ∧ (restGeo 5).natDegree = 10 ∧
      (restGeo 6).natDegree = 15 ∧
      (cDenPoly 2).natDegree = 2 ∧ (cDenPoly 3).natDegree = 5 ∧
      (cDenPoly 4).natDegree = 9 ∧ (cDenPoly 5).natDegree = 14 ∧
      (cDenPoly 6).natDegree = 20 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · exact (natDegree_restGeo 2 (by omega)).trans (by norm_num)
  · exact (natDegree_restGeo 3 (by omega)).trans (by norm_num)
  · exact (natDegree_restGeo 4 (by omega)).trans (by norm_num)
  · exact (natDegree_restGeo 5 (by omega)).trans (by norm_num)
  · exact (natDegree_restGeo 6 (by omega)).trans (by norm_num)
  · exact (natDegree_cDenPoly 2 (by omega)).trans (by norm_num)
  · exact (natDegree_cDenPoly 3 (by omega)).trans (by norm_num)
  · exact (natDegree_cDenPoly 4 (by omega)).trans (by norm_num)
  · exact (natDegree_cDenPoly 5 (by omega)).trans (by norm_num)
  · exact (natDegree_cDenPoly 6 (by omega)).trans (by norm_num)

/-- 打包判决：首一性、`geomPoly` 次数、乘积次数、分解、两侧余因子次数、分母次数、数值档。 -/
theorem restDegree_verdict :
    ((∀ k : ℕ, 1 ≤ k → (geomPoly k).Monic) ∧
      (∀ k : ℕ, 1 ≤ k → (geomPoly k).natDegree = k - 1) ∧
      (∀ n : ℕ, (∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).natDegree
        = ∑ m ∈ Finset.range (n - 1), m) ∧
      (∀ n : ℕ, cDenPoly n = ((X : Polynomial ℝ) - 1) ^ (n - 1) * restGeo n) ∧
      (∀ n : ℕ, (cDenPoly n).natDegree = (n - 1) + (restGeo n).natDegree) ∧
      (∀ n : ℕ, (cDenPoly n).natDegree = (n - 1) + (zeroRest n).natDegree) ∧
      (∀ n : ℕ, 2 ≤ n → 2 * (restGeo n).natDegree = (n - 1) * n) ∧
      (∀ n : ℕ, 2 ≤ n → (restGeo n).natDegree = ((n - 1) * n) / 2) ∧
      (∀ n : ℕ, 2 ≤ n → 2 * (zeroRest n).natDegree = (n - 1) * n) ∧
      (∀ n : ℕ, 2 ≤ n → (zeroRest n).natDegree = ((n - 1) * n) / 2) ∧
      (∀ n : ℕ, 2 ≤ n → (cDenPoly n).natDegree = ((n - 1) * (n + 2)) / 2) ∧
      (∀ n : ℕ, 2 ≤ n → (restGeo n).natDegree = (zeroRest n).natDegree)) :=
  ⟨monic_geomPoly, natDegree_geomPoly, natDegree_geomProd, cDenPoly_restGeo,
    natDegree_split_restGeo, natDegree_split_zeroRest, natDegree_restGeo_two_mul,
    natDegree_restGeo, natDegree_zeroRest_two_mul, natDegree_zeroRest, natDegree_cDenPoly,
    restGeo_zeroRest_deg_eq⟩

end MUFPF.KoenigsRestDegree
