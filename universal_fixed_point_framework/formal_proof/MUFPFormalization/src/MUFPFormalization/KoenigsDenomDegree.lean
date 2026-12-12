/-
  MUFPF · 第 351 批：分母多项式的次数（`KoenigsDenomDegree`）

第 350 批把 `cDen` 升成对象 `cDenPoly`，但没给次数。本批补上次数链，并把
「`deg_a cDen = (n−1)(n+2)/2`」做成机检形式。**除法形式不写**（Lea 侧要 `2 ∣ …` 与
`div_mul_cancel` 两件配菜，本批改写成等价的无除法形式）：

  `2 * (cDenPoly n).natDegree = (n − 1) * (n + 2)`      `(n ≥ 2)`

链条四步：
  ① `X^{n−1}` 的次数 = `n−1`（`Monic.natDegree_pow` ＋ `natDegree_X`）；
  ② 乘积的次数 = 各因子次数之和（`natDegree_prod_of_monic` ＋ `natDegree_X_pow_sub_C`）；
  ③ `∑_{m<n−1}(m+1) = ∑_{i<n} i`（`sum_range_succ'` 的一次平移）；
  ④ 高斯求和（`sum_range_id_mul_two`）＋ 换元 `n = x + 1` 后 `ring` 收尾。

诚实标价：`a = −1` 处零点阶 `⌊(n−1)/2⌋`、`P_n` 的 `natDegree`、`IsCoprime` 均不在本批；
本批只给**分母**的次数，与分子次数无关。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomPoly

namespace MUFPF.KoenigsDenomDegree

open Polynomial MUFPF.KoenigsDenomPoly

/-- `X^{n−1}` 的次数。 -/
theorem natDegree_X_pow_pred (n : ℕ) :
    ((X : Polynomial ℝ) ^ (n - 1)).natDegree = n - 1 := by
  rw [monic_X_real.natDegree_pow, natDegree_X, mul_one]

/-- 乘积的次数 = 各因子次数之和。 -/
theorem natDegree_factor_prod (n : ℕ) :
    (∏ m ∈ Finset.range (n - 1), ((X : Polynomial ℝ) ^ (m + 1) - 1)).natDegree
      = ∑ m ∈ Finset.range (n - 1), (m + 1) := by
  rw [natDegree_prod_of_monic]
  · apply Finset.sum_congr rfl
    intro m _
    exact natDegree_X_pow_sub_C
  · intro m _
    exact monic_X_pow_sub_C (1 : ℝ) (by omega)

/-- 一次平移：`∑_{m<x}(m+1) = ∑_{i<x+1} i`。 -/
theorem sum_shift (x : ℕ) :
    (∑ m ∈ Finset.range x, (m + 1)) = ∑ i ∈ Finset.range (x + 1), i := by
  rw [Finset.sum_range_succ']
  simp

/-- 分母多项式的次数写成**求和形式**（本批的中间站）。 -/
theorem natDegree_eq_sum (n : ℕ) (hn : 1 ≤ n) :
    (cDenPoly n).natDegree = (n - 1) + ∑ i ∈ Finset.range n, i := by
  unfold cDenPoly
  have hX : Monic ((X : Polynomial ℝ) ^ (n - 1)) := monic_X_real.pow (n - 1)
  have hP : Monic (∏ m ∈ Finset.range (n - 1), ((X : Polynomial ℝ) ^ (m + 1) - 1)) :=
    monic_prod_of_monic _ _ (fun m _ => monic_X_pow_sub_C (1 : ℝ) (by omega))
  rw [Monic.natDegree_mul hX hP, natDegree_X_pow_pred, natDegree_factor_prod]
  congr 1
  simpa [Nat.sub_add_cancel hn] using sum_shift (n - 1)

/-- **主结果（无除法形式）**：`2 · deg = (n−1)(n+2)`，`n ≥ 2`。 -/
theorem natDegree_two_mul (n : ℕ) (hn : 2 ≤ n) :
    2 * (cDenPoly n).natDegree = (n - 1) * (n + 2) := by
  obtain ⟨x, rfl⟩ : ∃ x, n = x + 1 := ⟨n - 1, by omega⟩
  have h1 : (x + 1) - 1 = x := by omega
  have h2 : (x + 1) + 2 = x + 3 := by omega
  rw [h1, h2]
  have hdeg : (cDenPoly (x + 1)).natDegree = x + ∑ i ∈ Finset.range (x + 1), i := by
    have h := natDegree_eq_sum (x + 1) (by omega)
    simpa using h
  rw [hdeg]
  have hsum2 : (∑ i ∈ Finset.range (x + 1), i) * 2 = (x + 1) * x :=
    Finset.sum_range_id_mul_two (x + 1)
  calc 2 * (x + ∑ i ∈ Finset.range (x + 1), i)
      = 2 * x + (∑ i ∈ Finset.range (x + 1), i) * 2 := by ring
    _ = 2 * x + (x + 1) * x := by rw [hsum2]
    _ = x * (x + 3) := by ring

/-- 次数为正（`n ≥ 2`）。 -/
theorem natDegree_pos (n : ℕ) (hn : 2 ≤ n) : 0 < (cDenPoly n).natDegree := by
  have h := natDegree_two_mul n hn
  have hpos : 0 < (n - 1) * (n + 2) := Nat.mul_pos (by omega) (by omega)
  omega

/-- 具体档核对：`n = 2..6` 的 `2 · deg` 值。 -/
theorem natDegree_two_mul_small :
    2 * (cDenPoly 2).natDegree = 4 ∧
      2 * (cDenPoly 3).natDegree = 10 ∧
      2 * (cDenPoly 4).natDegree = 18 ∧
      2 * (cDenPoly 5).natDegree = 28 ∧
      2 * (cDenPoly 6).natDegree = 40 := by
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · rw [natDegree_two_mul 2 (by omega)]
  · rw [natDegree_two_mul 3 (by omega)]
  · rw [natDegree_two_mul 4 (by omega)]
  · rw [natDegree_two_mul 5 (by omega)]
  · rw [natDegree_two_mul 6 (by omega)]

/-- 打包判决：单因子次数、乘积次数、求和形式、无除法主式、正性、六档数值。 -/
theorem natDegree_verdict :
    (∀ n : ℕ, ((X : Polynomial ℝ) ^ (n - 1)).natDegree = n - 1) ∧
      (∀ n : ℕ,
        (∏ m ∈ Finset.range (n - 1), ((X : Polynomial ℝ) ^ (m + 1) - 1)).natDegree
          = ∑ m ∈ Finset.range (n - 1), (m + 1)) ∧
      (∀ n : ℕ, 1 ≤ n → (cDenPoly n).natDegree = (n - 1) + ∑ i ∈ Finset.range n, i) ∧
      (∀ n : ℕ, 2 ≤ n → 2 * (cDenPoly n).natDegree = (n - 1) * (n + 2)) ∧
      (∀ n : ℕ, 2 ≤ n → 0 < (cDenPoly n).natDegree) ∧
      (2 * (cDenPoly 2).natDegree = 4 ∧ 2 * (cDenPoly 3).natDegree = 10 ∧
        2 * (cDenPoly 4).natDegree = 18 ∧ 2 * (cDenPoly 5).natDegree = 28 ∧
        2 * (cDenPoly 6).natDegree = 40) :=
  ⟨natDegree_X_pow_pred, natDegree_factor_prod, natDegree_eq_sum, natDegree_two_mul,
    natDegree_pos, natDegree_two_mul_small⟩

end MUFPF.KoenigsDenomDegree
