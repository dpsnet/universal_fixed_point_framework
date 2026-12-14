/-
第 357 批：`KoenigsZeroRootMultiplicity`
第 356 批把 `a = ±1` 两侧的零点阶升成 `rootMultiplicity` 重数形态；本批补上 **`a = 0` 侧**：

  `rootMultiplicity 0 (cDenPoly n) = n − 1`（`1 ≤ n`），并顺带得到
  `(cDenPoly n).natTrailingDegree = n − 1`。

夹逼口径与 356 完全一致（下界 `le_rootMultiplicity_iff`、上界 `rootMultiplicity_le_iff`），
只是 `a = 0` 处 `X − C 0 = X`，且「非整除」由 352 因子化的另一半——`zeroRest n`（把 `X^(n−1)`
从 352 的余因子里提出来后的剩余部分）在 `0` 处取值 `(−1)^(n−1) ≠ 0` 给出。
消去幂因子仍用 `mul_left_cancel₀`（`NoZeroDivisors ℝ[X]`）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsRootMultiplicityBridge

namespace MUFPF.KoenigsZeroRootMultiplicity

open Polynomial MUFPF.KoenigsDenomFactor MUFPF.KoenigsDenomPoly MUFPF.KoenigsRootMultiplicityBridge

/-! ### 一、`C` 写法与基本非零性 -/

/-- `X − C 0 = X`（`a = 0` 侧的写法规整）。 -/
theorem X_sub_C_zero : ((X : Polynomial ℝ) - C (0 : ℝ)) = (X : Polynomial ℝ) := by
  simp

/-- `X ≠ 0`（在 `1` 处取值 `1`）。 -/
theorem X_ne_zero : (X : Polynomial ℝ) ≠ 0 := by
  intro h0
  have h1 := congrArg (fun p : Polynomial ℝ => p.eval (1 : ℝ)) h0
  simp at h1

/-- `geomPoly k` 在 `0` 处的值 = `1`（`k ≥ 1`，即 `m + 1` 档）。 -/
theorem geomPoly_eval_zero (k : ℕ) (hk : 1 ≤ k) : (geomPoly k).eval 0 = 1 := by
  have h := congrArg (fun p : Polynomial ℝ => p.eval (0 : ℝ)) (geomPoly_mul_sub_one k)
  simp only [eval_mul, eval_sub, eval_pow, eval_X, eval_one] at h
  rw [zero_pow (by omega : k ≠ 0)] at h
  linarith

/-! ### 二、`a = 0` 侧的余因子 -/

/-- `a = 0` 侧的余因子：把 `X^(n−1)` 从 352 的余因子里提出后剩下的部分。 -/
noncomputable def zeroRest (n : ℕ) : Polynomial ℝ :=
  ((X : Polynomial ℝ) - 1) ^ (n - 1)
    * (∏ m ∈ Finset.range (n - 1), geomPoly (m + 1))

/-- 因子化：`cDenPoly n = X^(n−1) · zeroRest n`。 -/
theorem cDenPoly_zero_factor (n : ℕ) :
    cDenPoly n = (X : Polynomial ℝ) ^ (n - 1) * zeroRest n := by
  rw [cDenPoly_factor n]
  simp only [zeroRest]
  ring

/-- `zeroRest n` 在 `0` 处的值 = `(−1)^(n−1)`。 -/
theorem zeroRest_eval_zero (n : ℕ) : (zeroRest n).eval 0 = (-1 : ℝ) ^ (n - 1) := by
  have hprod : (∏ m ∈ Finset.range (n - 1), (geomPoly (m + 1)).eval (0 : ℝ)) = 1 :=
    Finset.prod_eq_one (fun m _ => geomPoly_eval_zero (m + 1) (by omega))
  simp only [zeroRest, eval_mul, eval_pow, eval_sub, eval_X, eval_one, eval_prod]
  rw [hprod]
  simp

/-- `zeroRest n` 在 `0` 处**不为零**（取值 `±1`）。 -/
theorem zeroRest_eval_zero_ne_zero (n : ℕ) : (zeroRest n).eval 0 ≠ 0 := by
  rw [zeroRest_eval_zero]
  exact pow_ne_zero _ (by norm_num)

/-- 余因子 `zeroRest n` **不被** `X` 整除（否则在 `0` 处取值为 0，与上条冲突）。 -/
theorem zeroRest_not_dvd (n : ℕ) :
    ¬ ∃ q : Polynomial ℝ, zeroRest n = (X : Polynomial ℝ) * q := by
  rintro ⟨q, hq⟩
  have hz : (zeroRest n).eval 0 = 0 := by
    rw [hq]
    simp [eval_mul, eval_X]
  exact zeroRest_eval_zero_ne_zero n hz

/-! ### 三、`a = 0` 侧的夹逼与重数 -/

/-- `(X − C 0)^(n−1)` 整除 `cDenPoly n`（下界）。 -/
theorem pow_dvd_zero_root (n : ℕ) :
    ((X : Polynomial ℝ) - C (0 : ℝ)) ^ (n - 1) ∣ cDenPoly n := by
  rw [X_sub_C_zero]
  exact ⟨zeroRest n, cDenPoly_zero_factor n⟩

/-- `(X − C 0)^n` **不**整除 `cDenPoly n`（上界；`n ≥ 1`）。 -/
theorem pow_not_dvd_zero_root (n : ℕ) (hn : 1 ≤ n) :
    ¬ ((X : Polynomial ℝ) - C (0 : ℝ)) ^ n ∣ cDenPoly n := by
  rw [X_sub_C_zero]
  rintro ⟨q, hq⟩
  have hpow : (X : Polynomial ℝ) ^ n
      = (X : Polynomial ℝ) ^ (n - 1) * (X : Polynomial ℝ) := by
    conv_lhs => rw [show n = n - 1 + 1 from (Nat.sub_add_cancel hn).symm]
    rw [pow_succ]
  have hrest : ∃ q : Polynomial ℝ, zeroRest n = (X : Polynomial ℝ) * q := by
    refine ⟨q, mul_left_cancel₀ (pow_ne_zero (n - 1) X_ne_zero) ?_⟩
    calc (X : Polynomial ℝ) ^ (n - 1) * zeroRest n = cDenPoly n :=
          (cDenPoly_zero_factor n).symm
      _ = (X : Polynomial ℝ) ^ n * q := hq
      _ = (X : Polynomial ℝ) ^ (n - 1) * ((X : Polynomial ℝ) * q) := by
          rw [hpow]
          ring
  exact zeroRest_not_dvd n hrest

/-- **`0` 处零点阶（重数形态）**：`rootMultiplicity 0 (cDenPoly n) = n − 1`（`n ≥ 1`）。 -/
theorem rm_zero_root (n : ℕ) (hn : 1 ≤ n) :
    rootMultiplicity (0 : ℝ) (cDenPoly n) = n - 1 := by
  have hp : cDenPoly n ≠ 0 := cDenPoly_ne_zero n
  refine le_antisymm ?_ ?_
  · rw [rootMultiplicity_le_iff hp (0 : ℝ) (n - 1), Nat.sub_add_cancel hn]
    exact pow_not_dvd_zero_root n hn
  · rw [le_rootMultiplicity_iff (p := cDenPoly n) (a := (0 : ℝ)) (n := n - 1) hp]
    exact pow_dvd_zero_root n

/-- **尾次数**：`natTrailingDegree (cDenPoly n) = n − 1`（经 `rootMultiplicity 0` 桥）。 -/
theorem natTrailingDegree_cDenPoly (n : ℕ) (hn : 1 ≤ n) :
    (cDenPoly n).natTrailingDegree = n - 1 := by
  have h := rootMultiplicity_eq_natTrailingDegree' (p := cDenPoly n)
  rw [← h]
  exact rm_zero_root n hn

/-! ### 四、打包判决 -/

/-- 打包判决：`0` 侧的整除、非整除、重数等式与尾次数。 -/
theorem zero_root_verdict :
    (∀ n : ℕ, ((X : Polynomial ℝ) - C (0 : ℝ)) ^ (n - 1) ∣ cDenPoly n) ∧
      (∀ n : ℕ, (zeroRest n).eval 0 = (-1 : ℝ) ^ (n - 1)) ∧
      (∀ n : ℕ, (zeroRest n).eval 0 ≠ 0) ∧
      (∀ n : ℕ, 1 ≤ n → ¬ ((X : Polynomial ℝ) - C (0 : ℝ)) ^ n ∣ cDenPoly n) ∧
      (∀ n : ℕ, 1 ≤ n → rootMultiplicity (0 : ℝ) (cDenPoly n) = n - 1) ∧
      (∀ n : ℕ, 1 ≤ n → (cDenPoly n).natTrailingDegree = n - 1) :=
  ⟨pow_dvd_zero_root, zeroRest_eval_zero, zeroRest_eval_zero_ne_zero,
    fun n hn => pow_not_dvd_zero_root n hn, fun n hn => rm_zero_root n hn,
    fun n hn => natTrailingDegree_cDenPoly n hn⟩

end MUFPF.KoenigsZeroRootMultiplicity
