/-
  KoenigsPow.lean —— MUFPF 形式化，第 322 批（§270）

  目的：为 Koenigs / Schröder 一般档的「截断残余通式」建立**幂展开工具层**。
  第 319／320 批只在 `a x + b x²` 的截断下逐项算出 s₂/s₃/s₄，并给出 n ≤ 6 的残余见证；
  通式需要在多项式层把 `(a x + b x²)^k` 的系数写成闭式，本模块给出这一层。

  数学内容：
    `φ(x) = a x + b x²` 的载体为 `φP = C b * X^2 + C a * X = monomial 2 b + monomial 1 a`。
    `(φP)^k = Σ_{m=0}^{k} C(k,m) b^m a^{k-m} X^{k+m}`
    令 `j = k - m` 即得 `Σ_j C(k,j) a^j b^{k-j} X^{2k-j}`（两种下标写法等价）。

  边界（诚实）：
    * 只做单项幂 `(φP)^k` 的系数，不含 `σ(φ)` 的复合（复合留第 323 批，需 `Polynomial.comp` 桥）。
    * `b` 仍未取得 MUFPF 内部的物理来源，此处仅作形式参数。
-/

import Mathlib.Tactic

open Polynomial

namespace MUFPF.KoenigsPow

/-- 二次型一阶 Dolgopyat 载体 `φ(x) = a x + b x²` 的多项式表示。-/
noncomputable def phiP (a b : ℝ) : ℝ[X] := C b * X ^ 2 + C a * X

/-- `phiP` 的单项式写法。-/
theorem phiP_eq_monomial (a b : ℝ) :
    phiP a b = monomial 2 b + monomial 1 a := by
  unfold phiP
  rw [show C b * X ^ 2 = (monomial 2) b from C_mul_X_pow_eq_monomial,
      show C a * X = (monomial 1) a from by
        simpa using (C_mul_X_pow_eq_monomial (a := a) (n := 1))]

/-- `X^e * C s₀` 的系数。-/
theorem coeff_X_pow_mul_C (e : ℕ) (s0 : ℝ) (n : ℕ) :
    ((X ^ e * C s0 : ℝ[X]).coeff n) = if e = n then s0 else 0 := by
  rw [mul_comm (X ^ e) (C s0), coeff_C_mul, coeff_X_pow]
  by_cases h : e = n
  · simp [h]
  · have h' : ¬ n = e := by omega
    simp [h, h']

/-- 单项式乘自然数标量（多项式环内）的系数。-/
theorem coeff_monomial_mul_natCast (c : ℝ) (e s : ℕ) (n : ℕ) :
    (((monomial e c : ℝ[X]) * (s : ℝ[X])).coeff n) = if e = n then c * ((s : ℕ) : ℝ) else 0 := by
  have hs : (s : ℝ[X]) = C ((s : ℕ) : ℝ) := rfl
  rw [← C_mul_X_pow_eq_monomial (a := c) (n := e), hs, mul_assoc, coeff_C_mul,
      coeff_X_pow_mul_C]
  by_cases h : e = n <;> simp [h]

/-- 二项式幂展开：`(a X + b X²)^k = Σ_m C(k,m) b^m a^{k-m} X^{k+m}`。-/
theorem phiP_pow_expand (a b : ℝ) (k : ℕ) :
    phiP a b ^ k
      = ∑ m ∈ Finset.range (k + 1),
          monomial (k + m) (b ^ m * a ^ (k - m)) * (k.choose m : ℝ[X]) := by
  rw [phiP_eq_monomial, add_pow]
  refine Finset.sum_congr rfl ?_
  intro m hm
  have hmle : m ≤ k := by simpa using hm
  simp only [monomial_pow]
  rw [monomial_mul_monomial]
  simp only [one_mul]
  rw [show 2 * m + (k - m) = k + m from by omega]

/-- 落在 `[k, 2k]` 的系数闭式。-/
theorem phiP_pow_coeff_mem (a b : ℝ) (k n : ℕ) (hk : k ≤ n) (hn : n ≤ 2 * k) :
    (phiP a b ^ k).coeff n
      = b ^ (n - k) * a ^ (2 * k - n) * ((k.choose (n - k) : ℕ) : ℝ) := by
  rw [phiP_pow_expand, finsetSum_coeff]
  have hstep : ∀ m ∈ Finset.range (k + 1),
      (((monomial (k + m) (b ^ m * a ^ (k - m)) : ℝ[X]) * (k.choose m : ℝ[X])).coeff n)
        = if k + m = n then b ^ m * a ^ (k - m) * ((k.choose m : ℕ) : ℝ) else 0 := by
    intro m hm
    rw [coeff_monomial_mul_natCast]
  rw [Finset.sum_congr rfl hstep]
  rw [Finset.sum_eq_single (n - k)
      (by
        intro m hm hmne
        have hmle : m ≤ k := by simpa using hm
        have hne : k + m ≠ n := by
          intro hc
          exact hmne (by omega)
        simp [hne])
      (by
        intro hnot
        have hmem : n - k ∈ Finset.range (k + 1) := by
          simp only [Finset.mem_range]
          omega
        exact absurd hmem hnot)]
  rw [show k + (n - k) = n from by omega,
      show k - (n - k) = 2 * k - n from by omega]
  simp

/-- `n < k` 时系数为 0。-/
theorem phiP_pow_coeff_lt (a b : ℝ) (k n : ℕ) (h : n < k) :
    (phiP a b ^ k).coeff n = 0 := by
  rw [phiP_pow_expand, finsetSum_coeff]
  refine Finset.sum_eq_zero ?_
  intro m hm
  have hmle : m ≤ k := by simpa using hm
  have hne : k + m ≠ n := by omega
  rw [coeff_monomial_mul_natCast]
  simp [hne]

/-- `2k < n` 时系数为 0。-/
theorem phiP_pow_coeff_gt (a b : ℝ) (k n : ℕ) (h : 2 * k < n) :
    (phiP a b ^ k).coeff n = 0 := by
  rw [phiP_pow_expand, finsetSum_coeff]
  refine Finset.sum_eq_zero ?_
  intro m hm
  have hmle : m ≤ k := by simpa using hm
  have hne : k + m ≠ n := by omega
  rw [coeff_monomial_mul_natCast]
  simp [hne]

/-- 数值见证：`(2X + X²)^2` 的 x³ 系数 = 4。-/
theorem witness_sq_coeff_three : (phiP 2 1 ^ 2).coeff 3 = 4 := by
  rw [phiP_pow_coeff_mem 2 1 2 3 (by norm_num) (by norm_num)]
  norm_num

/-- 数值见证：`(2X + X²)^3` 的 x⁴ 系数 = 12。-/
theorem witness_cube_coeff_four : (phiP 2 1 ^ 3).coeff 4 = 12 := by
  rw [phiP_pow_coeff_mem 2 1 3 4 (by norm_num) (by norm_num)]
  norm_num

/-- 数值见证：`(2X + X²)^3` 的 x⁵ 系数 = 6。-/
theorem witness_cube_coeff_five : (phiP 2 1 ^ 3).coeff 5 = 6 := by
  rw [phiP_pow_coeff_mem 2 1 3 5 (by norm_num) (by norm_num)]
  norm_num

/-- 一次项的系数就是 `a`（`k = 1`）。-/
theorem coeff_one_eq (a b : ℝ) : (phiP a b).coeff 1 = a := by
  have h := phiP_pow_coeff_mem a b 1 1 (by norm_num) (by norm_num)
  simpa using h

/-- 打包判定：区间内闭式、两侧为 0。-/
theorem koenigs_pow_verdict (a b : ℝ) (k n : ℕ) :
    (k ≤ n ∧ n ≤ 2 * k →
        (phiP a b ^ k).coeff n
          = b ^ (n - k) * a ^ (2 * k - n) * ((k.choose (n - k) : ℕ) : ℝ))
      ∧ (n < k → (phiP a b ^ k).coeff n = 0)
      ∧ (2 * k < n → (phiP a b ^ k).coeff n = 0) :=
  ⟨fun h => phiP_pow_coeff_mem a b k n h.1 h.2,
   fun h => phiP_pow_coeff_lt a b k n h,
   fun h => phiP_pow_coeff_gt a b k n h⟩

end MUFPF.KoenigsPow
