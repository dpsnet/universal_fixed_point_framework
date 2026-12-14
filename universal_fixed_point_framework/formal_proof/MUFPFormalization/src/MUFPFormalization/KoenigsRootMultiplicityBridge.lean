/-
第 356 批：`KoenigsRootMultiplicityBridge`
把第 352／354／355 批建立的「整除形态」（`(X − 1)^(n−1) ∣ cDenPoly n`、`(X + 1)^((n−1)/2) ∣ cDenPoly n`）
升级为 mathlib 的 `rootMultiplicity`「重数形态」：两侧零点阶被**判别式**等价地表为自然数等式。

夹逼口径（两侧夹逼，均只用整除，不用极限/解析）：
* 下界：`(X − a)^k ∣ P` ⟹ `k ≤ rootMultiplicity a P`（`le_rootMultiplicity_iff`）；
* 上界：`¬ (X − a)^(k+1) ∣ P` ⟹ `rootMultiplicity a P ≤ k`（`rootMultiplicity_le_iff`）。

上界的「非整除」由余因子在零点处取值非零给出（352 的 `rest_not_dvd`、355 的
`fullRest_not_dvd_left/right`），消去幂因子用 `mul_left_cancel₀`（`ℝ[X]` 自带 `NoZeroDivisors`，
故无需 `IsLeftCancelMulZero` 实例）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor

namespace MUFPF.KoenigsRootMultiplicityBridge

open Polynomial MUFPF.KoenigsDenomFactor MUFPF.KoenigsDenomPoly MUFPF.KoenigsDenomNegOrder

/-! ### 一、`C` 写法规整（`rootMultiplicity` 内部用 `X − C a`） -/

/-- `X − C 1 = X − 1`。 -/
theorem X_sub_C_one : ((X : Polynomial ℝ) - C (1 : ℝ)) = ((X : Polynomial ℝ) - 1) := by
  simp

/-- `X − C (−1) = X + 1`。 -/
theorem X_sub_C_neg_one : ((X : Polynomial ℝ) - C (-1 : ℝ)) = ((X : Polynomial ℝ) + 1) := by
  simp

/-- `X − 1 ≠ 0`（在 `0` 处取值 `−1`）。 -/
theorem X_sub_one_ne_zero : ((X : Polynomial ℝ) - 1) ≠ 0 := by
  intro h0
  have h1 := congrArg (fun p : Polynomial ℝ => p.eval (0 : ℝ)) h0
  simp [eval_sub, eval_X, eval_one] at h1

/-! ### 二、`a = 0` 侧的整除（`X^(n−1) ∣ cDenPoly n`） -/

/-- `X^(n−1)` 整除 `cDenPoly n`（全因子式的首段）。 -/
theorem zero_root_dvd (n : ℕ) :
    ((X : Polynomial ℝ) ^ (n - 1)) ∣ cDenPoly n := by
  have hfac := cDenPoly_factor n
  refine ⟨((X : Polynomial ℝ) - 1) ^ (n - 1)
      * (∏ m ∈ Finset.range (n - 1), geomPoly (m + 1)), ?_⟩
  rw [hfac]
  ring

/-! ### 三、`a = 1` 侧：夹逼与重数 -/

/-- `(X − C 1)^(n−1)` 整除 `cDenPoly n`（下界）。 -/
theorem pow_dvd_one_root (n : ℕ) :
    ((X : Polynomial ℝ) - C (1 : ℝ)) ^ (n - 1) ∣ cDenPoly n := by
  rw [X_sub_C_one]
  exact ⟨_, cDenPoly_factor n⟩

/-- `(X − C 1)^n` **不**整除 `cDenPoly n`（上界；`n ≥ 1`）。 -/
theorem pow_not_dvd_one_root (n : ℕ) (hn : 1 ≤ n) :
    ¬ ((X : Polynomial ℝ) - C (1 : ℝ)) ^ n ∣ cDenPoly n := by
  rw [X_sub_C_one]
  rintro ⟨q, hq⟩
  have hpow : ((X : Polynomial ℝ) - 1) ^ n
      = ((X : Polynomial ℝ) - 1) ^ (n - 1) * ((X : Polynomial ℝ) - 1) := by
    conv_lhs => rw [show n = n - 1 + 1 from (Nat.sub_add_cancel hn).symm]
    rw [pow_succ]
  have hrest : ∃ q : Polynomial ℝ,
      ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1))
        = ((X : Polynomial ℝ) - 1) * q := by
    refine ⟨q, mul_left_cancel₀ (pow_ne_zero (n - 1) X_sub_one_ne_zero) ?_⟩
    calc ((X : Polynomial ℝ) - 1) ^ (n - 1)
          * ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1))
        = cDenPoly n := (cDenPoly_factor n).symm
      _ = ((X : Polynomial ℝ) - 1) ^ n * q := hq
      _ = ((X : Polynomial ℝ) - 1) ^ (n - 1) * (((X : Polynomial ℝ) - 1) * q) := by
          rw [hpow]
          ring
  exact rest_not_dvd n hrest

/-- **`1` 处零点阶（重数形态）**：`rootMultiplicity 1 (cDenPoly n) = n − 1`（`n ≥ 1`）。 -/
theorem rm_one_root (n : ℕ) (hn : 1 ≤ n) :
    rootMultiplicity (1 : ℝ) (cDenPoly n) = n - 1 := by
  have hp : cDenPoly n ≠ 0 := cDenPoly_ne_zero n
  refine le_antisymm ?_ ?_
  · rw [rootMultiplicity_le_iff hp (1 : ℝ) (n - 1), Nat.sub_add_cancel hn]
    exact pow_not_dvd_one_root n hn
  · rw [le_rootMultiplicity_iff (p := cDenPoly n) (a := (1 : ℝ)) (n := n - 1) hp]
    exact pow_dvd_one_root n

/-! ### 四、`a = −1` 侧：夹逼与重数 -/

/-- `(X − C (−1))^((n−1)/2)` 整除 `cDenPoly n`（下界）。 -/
theorem pow_dvd_neg_root (n : ℕ) :
    ((X : Polynomial ℝ) - C (-1 : ℝ)) ^ ((n - 1) / 2) ∣ cDenPoly n := by
  rw [X_sub_C_neg_one]
  exact ⟨_, cDenPoly_neg_order n⟩

/-- `(X − C (−1))^((n−1)/2 + 1)` **不**整除 `cDenPoly n`（上界，第 354 批非整除的重述）。 -/
theorem pow_not_dvd_neg_root (n : ℕ) :
    ¬ ((X : Polynomial ℝ) - C (-1 : ℝ)) ^ ((n - 1) / 2 + 1) ∣ cDenPoly n := by
  rw [X_sub_C_neg_one]
  have h := negCount_succ_not_dvd n
  rwa [negCount_eq] at h

/-- **`−1` 处零点阶（重数形态）**：`rootMultiplicity (−1) (cDenPoly n) = (n − 1)/2`。 -/
theorem rm_neg_one_root (n : ℕ) :
    rootMultiplicity (-1 : ℝ) (cDenPoly n) = (n - 1) / 2 := by
  have hp : cDenPoly n ≠ 0 := cDenPoly_ne_zero n
  refine le_antisymm ?_ ?_
  · rw [rootMultiplicity_le_iff hp (-1 : ℝ) ((n - 1) / 2)]
    exact pow_not_dvd_neg_root n
  · rw [le_rootMultiplicity_iff (p := cDenPoly n) (a := (-1 : ℝ)) (n := (n - 1) / 2) hp]
    exact pow_dvd_neg_root n

/-! ### 五、打包判决 -/

/-- 打包判决：三段整除、两侧非整除、两侧重数等式。第 352／354／355 批的整除形态
在此被一次性翻译成 `rootMultiplicity` 语言。 -/
theorem rootMultiplicity_verdict :
    (∀ n : ℕ, ((X : Polynomial ℝ) ^ (n - 1)) ∣ cDenPoly n) ∧
      (∀ n : ℕ, ((X : Polynomial ℝ) - C (1 : ℝ)) ^ (n - 1) ∣ cDenPoly n) ∧
      (∀ n : ℕ, 1 ≤ n → ¬ ((X : Polynomial ℝ) - C (1 : ℝ)) ^ n ∣ cDenPoly n) ∧
      (∀ n : ℕ, ((X : Polynomial ℝ) - C (-1 : ℝ)) ^ ((n - 1) / 2) ∣ cDenPoly n) ∧
      (∀ n : ℕ, ¬ ((X : Polynomial ℝ) - C (-1 : ℝ)) ^ ((n - 1) / 2 + 1) ∣ cDenPoly n) ∧
      (∀ n : ℕ, 1 ≤ n → rootMultiplicity (1 : ℝ) (cDenPoly n) = n - 1) ∧
      (∀ n : ℕ, rootMultiplicity (-1 : ℝ) (cDenPoly n) = (n - 1) / 2) :=
  ⟨zero_root_dvd, pow_dvd_one_root, fun n hn => pow_not_dvd_one_root n hn,
    pow_dvd_neg_root, pow_not_dvd_neg_root, fun n hn => rm_one_root n hn,
    fun n => rm_neg_one_root n⟩

end MUFPF.KoenigsRootMultiplicityBridge
