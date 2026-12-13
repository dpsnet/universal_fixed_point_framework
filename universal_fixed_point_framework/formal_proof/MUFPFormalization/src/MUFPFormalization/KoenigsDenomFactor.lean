/-
  MUFPF · 第 352 批：分母的几何和因子化（`KoenigsDenomFactor`）

第 350 批给了对象 `cDenPoly`，第 351 批给了次数。本批给**因子结构**：把每个
`X^k − 1` 拆成 `(X − 1) · geomPoly k`（几何和），于是

  `cDenPoly n = (X − 1)^(n−1) · (X^(n−1) · ∏_{m<n−1} geomPoly (m+1))`

并且**余因子在 `a = 1` 处不为零**（值 = `∏_{m<n−1}(m+1)`），再证**余因子不被 `X − 1` 整除**。
后者是关键：`X − 1` 整除 ⟹ 在 1 处取值为 0，与「不为零」冲突。故这是「`a = 1` 处零点阶恰为
`n − 1`」的**整除形态**（不是 `rootMultiplicity` 口径，本批不用那个 API）。

诚实标价：`a = −1` 处的零点阶 `⌊(n−1)/2⌋` 不在本批（需要 `X^k + 1` 侧的对称因子化，
留待下一批）；`geomPoly` 的首一性与次数不在本批；余因子的次数也不在本批。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomPoly

namespace MUFPF.KoenigsDenomFactor

open Polynomial MUFPF.KoenigsDenomPoly

/-- 几何和多项式 `∑_{i<k} X^i`。 -/
noncomputable def geomPoly (k : ℕ) : Polynomial ℝ := ∑ i ∈ Finset.range k, (X : Polynomial ℝ) ^ i

/-- `geomPoly k * (X − 1) = X^k − 1`（几何和恒等式，多项式级）。 -/
theorem geomPoly_mul_sub_one (k : ℕ) :
    geomPoly k * ((X : Polynomial ℝ) - 1) = (X : Polynomial ℝ) ^ k - 1 := by
  have h := geom_sum_mul_add (x := ((X : Polynomial ℝ) - 1)) k
  simp only [sub_add_cancel] at h
  rw [eq_sub_iff_add_eq]
  exact h

/-- `geomPoly k` 在 `1` 处的值 = `k`。 -/
theorem geomPoly_eval_one (k : ℕ) : (geomPoly k).eval 1 = (k : ℝ) := by
  simp [geomPoly]

/-- `geomPoly k` 在任意 `a` 处的值 = 几何和。 -/
theorem geomPoly_eval (k : ℕ) (a : ℝ) :
    (geomPoly k).eval a = ∑ i ∈ Finset.range k, a ^ i := by
  simp [geomPoly]

/-- 乘积的因子化：`∏ (X^(m+1) − 1) = (X − 1)^(n−1) * ∏ geomPoly (m+1)`。 -/
theorem prod_factor (n : ℕ) :
    (∏ m ∈ Finset.range (n - 1), ((X : Polynomial ℝ) ^ (m + 1) - 1))
      = ((X : Polynomial ℝ) - 1) ^ (n - 1)
        * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1) := by
  have h : ∀ m ∈ Finset.range (n - 1),
      ((X : Polynomial ℝ) ^ (m + 1) - 1) = ((X : Polynomial ℝ) - 1) * geomPoly (m + 1) := by
    intro m _
    rw [← geomPoly_mul_sub_one, mul_comm]
  rw [Finset.prod_congr rfl h, Finset.prod_mul_distrib, Finset.prod_const, Finset.card_range]

/-- 分母对象的主因子化。 -/
theorem cDenPoly_factor (n : ℕ) :
    cDenPoly n
      = ((X : Polynomial ℝ) - 1) ^ (n - 1)
        * ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)) := by
  unfold cDenPoly
  rw [prod_factor]
  ring

/-- 余因子在 `1` 处的值 = `∏_{m<n−1}(m+1)`。 -/
theorem rest_eval_one (n : ℕ) :
    (((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).eval 1)
      = ∏ m ∈ Finset.range (n - 1), ((m + 1 : ℕ) : ℝ) := by
  simp [eval_mul, eval_pow, eval_X, eval_prod, geomPoly_eval_one]

/-- 余因子在 `1` 处**不为零**（每个因子 `m+1 ≠ 0`）。 -/
theorem rest_eval_one_ne_zero (n : ℕ) :
    ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).eval 1 ≠ 0 := by
  rw [rest_eval_one]
  exact Finset.prod_ne_zero_iff.mpr (fun m _ => by exact_mod_cast Nat.succ_ne_zero m)

/-- 余因子**不被** `X − 1` 整除（否则在 1 处取值为 0，与上条冲突）。 -/
theorem rest_not_dvd (n : ℕ) :
    ¬ ∃ q : Polynomial ℝ,
      (X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)
        = ((X : Polynomial ℝ) - 1) * q := by
  rintro ⟨q, hq⟩
  have h2 :
      ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).eval 1 = 0 := by
    rw [hq]
    simp [eval_mul, eval_sub, eval_X, eval_one]
  exact rest_eval_one_ne_zero n h2

/-- 函数级公式：`cDen a n = (a − 1)^(n−1) · (a^(n−1) · ∏_{m<n−1} ∑_{i<m+1} a^i)`。 -/
theorem cDen_eval_formula (n : ℕ) (a : ℝ) :
    MUFPF.KoenigsDenom.cDen a n
      = (a - 1) ^ (n - 1)
        * (a ^ (n - 1)
          * ∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), a ^ i)) := by
  rw [← cDenPoly_eval, cDenPoly_factor]
  simp only [eval_mul, eval_pow, eval_sub, eval_X, eval_one, eval_prod]
  congr 2
  exact Finset.prod_congr rfl (fun m _ => geomPoly_eval (m + 1) a)

/-- 打包判决：几何和恒等式、取值、因子化、余因子非零且不被 `X−1` 整除、函数级公式。 -/
theorem denomFactor_verdict :
    (∀ k : ℕ, geomPoly k * ((X : Polynomial ℝ) - 1) = (X : Polynomial ℝ) ^ k - 1) ∧
      (∀ k : ℕ, (geomPoly k).eval 1 = (k : ℝ)) ∧
      (∀ n : ℕ,
        (∏ m ∈ Finset.range (n - 1), ((X : Polynomial ℝ) ^ (m + 1) - 1))
          = ((X : Polynomial ℝ) - 1) ^ (n - 1)
            * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)) ∧
      (∀ n : ℕ, cDenPoly n = ((X : Polynomial ℝ) - 1) ^ (n - 1)
        * ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1))) ∧
      (∀ n : ℕ,
        ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)).eval 1 ≠ 0) ∧
      (∀ n : ℕ, ¬ ∃ q : Polynomial ℝ,
        (X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)
          = ((X : Polynomial ℝ) - 1) * q) ∧
      (∀ (n : ℕ) (a : ℝ), MUFPF.KoenigsDenom.cDen a n = (a - 1) ^ (n - 1)
        * (a ^ (n - 1)
          * ∏ m ∈ Finset.range (n - 1), (∑ i ∈ Finset.range (m + 1), a ^ i))) :=
  ⟨geomPoly_mul_sub_one, geomPoly_eval_one, prod_factor, cDenPoly_factor,
    rest_eval_one_ne_zero, rest_not_dvd, cDen_eval_formula⟩

end MUFPF.KoenigsDenomFactor
