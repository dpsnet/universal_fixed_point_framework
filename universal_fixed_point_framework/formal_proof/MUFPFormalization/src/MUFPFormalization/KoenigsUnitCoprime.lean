/-
# `P_n` 与单位根因子 `X^k − 1` 的互素关系（实数根格，`n = 11, 12, 13`）

第 367 批。命题 B（`gcd(P_n, a^k − 1) = 1`）在实数根这一格上落地：

- 引擎 `isCoprime_of_eval_ne_zero`：`p.eval a ≠ 0 ⟹ IsCoprime p (X − C a)`，证书是显式 Bezout 组合
  `(1/c)·p − ((1/c)·q)·(X − C a) = 1`（`c = p.eval a`，`q = p /ₘ (X − C a)`）。整条证明只用
  `modByMonic_add_div` 与 `modByMonic_X_sub_C_eq_C_eval`，不依赖任何 gcd 机器。
- `X − 1 ∣ X^k − 1`（几何和 `geomPoly`），于是「`X − 1 ∤ p`」自动升级为「对**一切** `k`，`X^k − 1 ∤ p`」。
- 三档 `p11P`／`p12P`／`p13P` 各自给出：`X − 1 ∤ P`、`X + 1 ∤ P`、`X^2 − 1 ∤ P`、`X^k − 1 ∤ P`（任意 `k`）、
  `IsCoprime P (X − 1)`、`IsCoprime P (X + 1)`、`IsCoprime P (X^2 − 1)`。

范围（诚实标价）：只覆盖 `ℝ` 上的一、二次单位根因子 `±1`。`k ≥ 3` 的非实复根（`ℂ` 中的原始单位根）
未被覆盖 —— 那需要结果式或 `ℚ` 上模 `p` 判别，属另一条通道。故本批给出的是命题 B 的**一部分**，
不是全部；`IsCoprime` 也只对三个具体因子成立。
-/

import Mathlib.Tactic
import Mathlib.Tactic.ComputeDegree
import MUFPFormalization.KoenigsDenomFactor
import MUFPFormalization.KoenigsPolyCoeffs

set_option maxRecDepth 10000

namespace MUFPF.KoenigsUnitCoprime

open Polynomial MUFPF.KoenigsDenomFactor MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth

/-! ## §1 引擎：`eval a ≠ 0` ⟹ 与线性因子 `X − C a` 互素 -/

/-- **引擎**：`p.eval a ≠ 0` 时 `p` 与 `X − C a` 互素。

证书：令 `c = p.eval a`、`q = p /ₘ (X − C a)`，则 `p = C c + (X − C a) * q`，
于是 `C c⁻¹ * p − (C c⁻¹ * q) * (X − C a) = C c⁻¹ * C c = 1`。 -/
theorem isCoprime_of_eval_ne_zero (p : Polynomial ℝ) (a : ℝ) (h : p.eval a ≠ 0) :
    IsCoprime p (X - C a) := by
  generalize hc : p.eval a = c at h ⊢
  have hcne : c ≠ 0 := h
  set q : Polynomial ℝ := p /ₘ (X - C a) with hq
  set r : Polynomial ℝ := p %ₘ (X - C a) with hr
  have hdiv : r + (X - C a) * q = p := modByMonic_add_div p (X - C a)
  have hmod : r = C c := hc ▸ modByMonic_X_sub_C_eq_C_eval p a
  refine ⟨C c⁻¹, -(C c⁻¹ * q), ?_⟩
  have hcop : C c⁻¹ * C c = 1 := by
    rw [← C_mul, inv_mul_cancel₀ hcne, C_1]
  rw [← hdiv, hmod, mul_add, hcop]
  ring

/-! ## §2 三个因子与 `X − C a` 形式的桥 -/

/-- `X − 1 = X − C 1`（`dvd_iff_isRoot` 只认后者，故此桥是必需品）。 -/
theorem X_sub_one_eq_C_one : ((X : Polynomial ℝ) - 1) = X - C (1 : ℝ) := by simp

/-- `X + 1 = X − C (−1)`。 -/
theorem X_add_one_eq_C_neg_one : ((X : Polynomial ℝ) + 1) = X - C (-1 : ℝ) := by simp

/-- `X^2 − 1 = (X − 1) * (X + 1)`。 -/
theorem X_sq_sub_one_eq : ((X : Polynomial ℝ) ^ 2 - 1) = ((X : Polynomial ℝ) - 1) * ((X : Polynomial ℝ) + 1) := by
  ring

/-! ## §3 几何和整除与「一切 `k`」的升级 -/

/-- `X − 1 ∣ X^k − 1`（对一切 `k`，含 `k = 0`：那时右侧为 `0`）。 -/
theorem X_sub_one_dvd_pow_sub_one (k : ℕ) :
    ((X : Polynomial ℝ) - 1) ∣ (X : Polynomial ℝ) ^ k - 1 := by
  refine ⟨geomPoly k, ?_⟩
  rw [mul_comm]
  exact (geomPoly_mul_sub_one k).symm

/-- 升级律：`X − 1 ∤ p` ⟹ 对一切 `k`，`X^k − 1 ∤ p`。 -/
theorem not_dvd_pow_sub_one_of_not_dvd_X_sub_one (p : Polynomial ℝ) (k : ℕ)
    (h : ¬ (((X : Polynomial ℝ) - 1) ∣ p)) :
    ¬ (((X : Polynomial ℝ) ^ k - 1) ∣ p) :=
  fun hh => h (dvd_trans (X_sub_one_dvd_pow_sub_one k) hh)

/-! ## §4 `p11P` -/

/-- `p11P(1) ≠ 0`。 -/
theorem p11P_eval_one_ne_zero : p11P.eval 1 ≠ 0 := by
  rw [eval_p11P]
  norm_num [p11Poly]

/-- `p11P(−1) ≠ 0`。 -/
theorem p11P_eval_neg_one_ne_zero : p11P.eval (-1) ≠ 0 := by
  rw [eval_p11P]
  norm_num [p11Poly]

/-- `X − 1 ∤ p11P`。 -/
theorem not_dvd_p11P_X_sub_one : ¬ (((X : Polynomial ℝ) - 1) ∣ p11P) := by
  rw [X_sub_one_eq_C_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p11P, p11Poly]
  norm_num

/-- `X + 1 ∤ p11P`。 -/
theorem not_dvd_p11P_X_add_one : ¬ (((X : Polynomial ℝ) + 1) ∣ p11P) := by
  rw [X_add_one_eq_C_neg_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p11P, p11Poly]
  norm_num

/-- `X^2 − 1 ∤ p11P`。 -/
theorem not_dvd_p11P_X_sq_sub_one : ¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p11P) := by
  intro hh
  exact not_dvd_p11P_X_sub_one (dvd_trans ⟨((X : Polynomial ℝ) + 1), X_sq_sub_one_eq⟩ hh)

/-- 对一切 `k`：`X^k − 1 ∤ p11P`。 -/
theorem not_dvd_p11P_pow_sub_one (k : ℕ) :
    ¬ (((X : Polynomial ℝ) ^ k - 1) ∣ p11P) :=
  not_dvd_pow_sub_one_of_not_dvd_X_sub_one p11P k not_dvd_p11P_X_sub_one

/-- `IsCoprime p11P (X − 1)` —— 命题 B 在 `k = 1` 的一格。 -/
theorem isCoprime_p11P_X_sub_one : IsCoprime p11P ((X : Polynomial ℝ) - 1) := by
  rw [X_sub_one_eq_C_one]
  exact isCoprime_of_eval_ne_zero p11P 1 p11P_eval_one_ne_zero

/-- `IsCoprime p11P (X + 1)` —— 命题 B 在 `k = 2` 的实根一格。 -/
theorem isCoprime_p11P_X_add_one : IsCoprime p11P ((X : Polynomial ℝ) + 1) := by
  rw [X_add_one_eq_C_neg_one]
  exact isCoprime_of_eval_ne_zero p11P (-1) p11P_eval_neg_one_ne_zero

/-- `IsCoprime p11P (X^2 − 1)` —— `±1` 同时排除。 -/
theorem isCoprime_p11P_X_sq_sub_one : IsCoprime p11P ((X : Polynomial ℝ) ^ 2 - 1) := by
  rw [X_sq_sub_one_eq]
  exact IsCoprime.mul_right isCoprime_p11P_X_sub_one isCoprime_p11P_X_add_one

/-! ## §4 `p12P` -/

/-- `p12P(1) ≠ 0`。 -/
theorem p12P_eval_one_ne_zero : p12P.eval 1 ≠ 0 := by
  rw [eval_p12P]
  norm_num [p12Poly]

/-- `p12P(−1) ≠ 0`。 -/
theorem p12P_eval_neg_one_ne_zero : p12P.eval (-1) ≠ 0 := by
  rw [eval_p12P]
  norm_num [p12Poly]

/-- `X − 1 ∤ p12P`。 -/
theorem not_dvd_p12P_X_sub_one : ¬ (((X : Polynomial ℝ) - 1) ∣ p12P) := by
  rw [X_sub_one_eq_C_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p12P, p12Poly]
  norm_num

/-- `X + 1 ∤ p12P`。 -/
theorem not_dvd_p12P_X_add_one : ¬ (((X : Polynomial ℝ) + 1) ∣ p12P) := by
  rw [X_add_one_eq_C_neg_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p12P, p12Poly]
  norm_num

/-- `X^2 − 1 ∤ p12P`。 -/
theorem not_dvd_p12P_X_sq_sub_one : ¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p12P) := by
  intro hh
  exact not_dvd_p12P_X_sub_one (dvd_trans ⟨((X : Polynomial ℝ) + 1), X_sq_sub_one_eq⟩ hh)

/-- 对一切 `k`：`X^k − 1 ∤ p12P`。 -/
theorem not_dvd_p12P_pow_sub_one (k : ℕ) :
    ¬ (((X : Polynomial ℝ) ^ k - 1) ∣ p12P) :=
  not_dvd_pow_sub_one_of_not_dvd_X_sub_one p12P k not_dvd_p12P_X_sub_one

/-- `IsCoprime p12P (X − 1)` —— 命题 B 在 `k = 1` 的一格。 -/
theorem isCoprime_p12P_X_sub_one : IsCoprime p12P ((X : Polynomial ℝ) - 1) := by
  rw [X_sub_one_eq_C_one]
  exact isCoprime_of_eval_ne_zero p12P 1 p12P_eval_one_ne_zero

/-- `IsCoprime p12P (X + 1)` —— 命题 B 在 `k = 2` 的实根一格。 -/
theorem isCoprime_p12P_X_add_one : IsCoprime p12P ((X : Polynomial ℝ) + 1) := by
  rw [X_add_one_eq_C_neg_one]
  exact isCoprime_of_eval_ne_zero p12P (-1) p12P_eval_neg_one_ne_zero

/-- `IsCoprime p12P (X^2 − 1)` —— `±1` 同时排除。 -/
theorem isCoprime_p12P_X_sq_sub_one : IsCoprime p12P ((X : Polynomial ℝ) ^ 2 - 1) := by
  rw [X_sq_sub_one_eq]
  exact IsCoprime.mul_right isCoprime_p12P_X_sub_one isCoprime_p12P_X_add_one

/-! ## §4 `p13P` -/

/-- `p13P(1) ≠ 0`。 -/
theorem p13P_eval_one_ne_zero : p13P.eval 1 ≠ 0 := by
  rw [eval_p13P]
  norm_num [p13Poly]

/-- `p13P(−1) ≠ 0`。 -/
theorem p13P_eval_neg_one_ne_zero : p13P.eval (-1) ≠ 0 := by
  rw [eval_p13P]
  norm_num [p13Poly]

/-- `X − 1 ∤ p13P`。 -/
theorem not_dvd_p13P_X_sub_one : ¬ (((X : Polynomial ℝ) - 1) ∣ p13P) := by
  rw [X_sub_one_eq_C_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p13P, p13Poly]
  norm_num

/-- `X + 1 ∤ p13P`。 -/
theorem not_dvd_p13P_X_add_one : ¬ (((X : Polynomial ℝ) + 1) ∣ p13P) := by
  rw [X_add_one_eq_C_neg_one, dvd_iff_isRoot]
  simp only [IsRoot, eval_p13P, p13Poly]
  norm_num

/-- `X^2 − 1 ∤ p13P`。 -/
theorem not_dvd_p13P_X_sq_sub_one : ¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p13P) := by
  intro hh
  exact not_dvd_p13P_X_sub_one (dvd_trans ⟨((X : Polynomial ℝ) + 1), X_sq_sub_one_eq⟩ hh)

/-- 对一切 `k`：`X^k − 1 ∤ p13P`。 -/
theorem not_dvd_p13P_pow_sub_one (k : ℕ) :
    ¬ (((X : Polynomial ℝ) ^ k - 1) ∣ p13P) :=
  not_dvd_pow_sub_one_of_not_dvd_X_sub_one p13P k not_dvd_p13P_X_sub_one

/-- `IsCoprime p13P (X − 1)` —— 命题 B 在 `k = 1` 的一格。 -/
theorem isCoprime_p13P_X_sub_one : IsCoprime p13P ((X : Polynomial ℝ) - 1) := by
  rw [X_sub_one_eq_C_one]
  exact isCoprime_of_eval_ne_zero p13P 1 p13P_eval_one_ne_zero

/-- `IsCoprime p13P (X + 1)` —— 命题 B 在 `k = 2` 的实根一格。 -/
theorem isCoprime_p13P_X_add_one : IsCoprime p13P ((X : Polynomial ℝ) + 1) := by
  rw [X_add_one_eq_C_neg_one]
  exact isCoprime_of_eval_ne_zero p13P (-1) p13P_eval_neg_one_ne_zero

/-- `IsCoprime p13P (X^2 − 1)` —— `±1` 同时排除。 -/
theorem isCoprime_p13P_X_sq_sub_one : IsCoprime p13P ((X : Polynomial ℝ) ^ 2 - 1) := by
  rw [X_sq_sub_one_eq]
  exact IsCoprime.mul_right isCoprime_p13P_X_sub_one isCoprime_p13P_X_add_one

/-! ## §5 打包 -/

/-- 三档 × 六个因子面的总账（18 项合取：每档 `X ± 1`、`X^2 − 1` 的「不可整除」与「互素」各三）。 -/
theorem unitCoprime_verdict :
    (¬ (((X : Polynomial ℝ) - 1) ∣ p11P)) ∧ (¬ (((X : Polynomial ℝ) + 1) ∣ p11P)) ∧
    (¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p11P)) ∧
    IsCoprime p11P ((X : Polynomial ℝ) - 1) ∧ IsCoprime p11P ((X : Polynomial ℝ) + 1) ∧
    IsCoprime p11P ((X : Polynomial ℝ) ^ 2 - 1) ∧
    (¬ (((X : Polynomial ℝ) - 1) ∣ p12P)) ∧ (¬ (((X : Polynomial ℝ) + 1) ∣ p12P)) ∧
    (¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p12P)) ∧
    IsCoprime p12P ((X : Polynomial ℝ) - 1) ∧ IsCoprime p12P ((X : Polynomial ℝ) + 1) ∧
    IsCoprime p12P ((X : Polynomial ℝ) ^ 2 - 1) ∧
    (¬ (((X : Polynomial ℝ) - 1) ∣ p13P)) ∧ (¬ (((X : Polynomial ℝ) + 1) ∣ p13P)) ∧
    (¬ (((X : Polynomial ℝ) ^ 2 - 1) ∣ p13P)) ∧
    IsCoprime p13P ((X : Polynomial ℝ) - 1) ∧ IsCoprime p13P ((X : Polynomial ℝ) + 1) ∧
    IsCoprime p13P ((X : Polynomial ℝ) ^ 2 - 1) :=

  ⟨not_dvd_p11P_X_sub_one,
   not_dvd_p11P_X_add_one,
   not_dvd_p11P_X_sq_sub_one,
   isCoprime_p11P_X_sub_one,
   isCoprime_p11P_X_add_one,
   isCoprime_p11P_X_sq_sub_one,
   not_dvd_p12P_X_sub_one,
   not_dvd_p12P_X_add_one,
   not_dvd_p12P_X_sq_sub_one,
   isCoprime_p12P_X_sub_one,
   isCoprime_p12P_X_add_one,
   isCoprime_p12P_X_sq_sub_one,
   not_dvd_p13P_X_sub_one,
   not_dvd_p13P_X_add_one,
   not_dvd_p13P_X_sq_sub_one,
   isCoprime_p13P_X_sub_one,
   isCoprime_p13P_X_add_one,
   isCoprime_p13P_X_sq_sub_one⟩

end MUFPF.KoenigsUnitCoprime
