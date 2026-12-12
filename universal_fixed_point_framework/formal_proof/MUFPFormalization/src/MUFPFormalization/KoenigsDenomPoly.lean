/-
  MUFPF · 第 350 批：分母的多项式底座（`KoenigsDenomPoly`）

第 347／349 批都在用「`cDen` 是 `a` 的整系数多项式」这件事，但 `cDen` 本身是函数
`ℝ → ℕ → ℝ`，没有多项式对象。没有对象，`natDegree`、`Monic`、`IsCoprime` 这三个词
根本无法进入 Lean。本批把对象补上：

  `cDenPoly n := X^{n−1} · ∏_{m ∈ range (n−1)} (X^{m+1} − 1)`

并把它与既有数值函数**焊死**（`cDenPoly_eval`），再顺手把第 347 批的「零点集完整化」
搬到多项式层（`cDenPoly_eval_eq_zero_iff`，不带 `a ≠ 0` 前提）。

本批只立**对象 ＋ 焊点 ＋ 零点集**，不含次数：
`natDegree`（`deg = (n−1)(n+2)/2`）、`IsCoprime`、分子侧的 `p_n` 多项式对象，三条都留给下一批，
理由见 §298.8（ℕ 除法账 ＋ 分子系数两处手写）。

机检口径正文化见 `notes/inverse_constraint_audit.md` §298。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenom

namespace MUFPF.KoenigsDenomPoly

open Polynomial

/-- 分母的多项式对象：`X^{n−1} · ∏_{m<n−1}(X^{m+1} − 1)`。 -/
noncomputable def cDenPoly (n : ℕ) : Polynomial ℝ :=
  X ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), (X ^ (m + 1) - 1)

/-- **焊点**：多项式对象在 `a` 处的值与既有数值函数 `cDen` 逐点相等。 -/
theorem cDenPoly_eval (a : ℝ) (n : ℕ) :
    (cDenPoly n).eval a = MUFPF.KoenigsDenom.cDen a n := by
  unfold cDenPoly MUFPF.KoenigsDenom.cDen
  rw [eval_mul, eval_pow, eval_X, eval_prod]
  simp

/-- `X` 是首一的（`X + C 0 = X`）。 -/
theorem monic_X_real : (X : Polynomial ℝ).Monic := by
  simp

/-- 分母多项式首一。 -/
theorem cDenPoly_monic (n : ℕ) : (cDenPoly n).Monic := by
  unfold cDenPoly
  refine Monic.mul (monic_X_real.pow (n - 1)) (monic_prod_of_monic _ _ ?_)
  intro m _
  exact monic_X_pow_sub_C (1 : ℝ) (by omega)

/-- 首一 ⟹ 非零。 -/
theorem cDenPoly_ne_zero (n : ℕ) : cDenPoly n ≠ 0 :=
  (cDenPoly_monic n).ne_zero

/-- **根 = 零点**：多项式层与数值层同一件事。 -/
theorem cDenPoly_isRoot_iff (a : ℝ) (n : ℕ) :
    (cDenPoly n).IsRoot a ↔ MUFPF.KoenigsDenom.cDen a n = 0 := by
  simp only [Polynomial.IsRoot, cDenPoly_eval]

/-- **零点集完整化（多项式层，无 `a ≠ 0` 前提）**：
`cDenPoly n` 在 `a` 处为零 ⟺ (`n ≥ 2` 且 `a = 0`)，或 `a` 是某个 `1..n−1` 次单位根。 -/
theorem cDenPoly_eval_eq_zero_iff (a : ℝ) (n : ℕ) :
    (cDenPoly n).eval a = 0 ↔
      (2 ≤ n ∧ a = 0) ∨ ∃ m ∈ Finset.range (n - 1), a ^ (m + 1) = 1 := by
  rw [cDenPoly_eval, MUFPF.KoenigsDenom.cDen, mul_eq_zero, Finset.prod_eq_zero_iff]
  constructor
  · rintro (h1 | ⟨m, hm, h2⟩)
    · left
      by_cases hn : n - 1 = 0
      · rw [hn, pow_zero] at h1
        exact absurd h1 one_ne_zero
      · refine ⟨by omega, ?_⟩
        by_contra ha
        exact absurd h1 (pow_ne_zero _ ha)
    · exact Or.inr ⟨m, hm, sub_eq_zero.mp h2⟩
  · rintro (⟨hn, ha⟩ | ⟨m, hm, hval⟩)
    · subst ha
      simp [zero_pow (by omega : n - 1 ≠ 0)]
    · exact Or.inr ⟨m, hm, sub_eq_zero.mpr hval⟩

/-- `n ≥ 2` 时常数项为零（`X^{n−1}` 因子所致）。 -/
theorem cDenPoly_coeff_zero (n : ℕ) (hn : 2 ≤ n) : (cDenPoly n).coeff 0 = 0 := by
  have h := (cDenPoly_eval_eq_zero_iff 0 n).mpr (Or.inl ⟨hn, rfl⟩)
  rw [Polynomial.coeff_zero_eq_eval_zero]
  exact h

/-- `n = 2` 档与 §327 的 `cDen a 2 = a (a − 1)` 对齐。 -/
theorem cDenPoly_eval_two (a : ℝ) : (cDenPoly 2).eval a = a * (a - 1) := by
  rw [cDenPoly_eval, MUFPF.KoenigsDenom.cDen_two]

/-- 打包判决：对象存在、首一、非零、求值焊接、根-零点互译、零点集完整、常数项为零。 -/
theorem cDenPoly_verdict :
    ((cDenPoly 3).Monic ∧ (cDenPoly 3) ≠ 0) ∧
      (∀ a : ℝ, ∀ n : ℕ, (cDenPoly n).eval a = MUFPF.KoenigsDenom.cDen a n) ∧
      (∀ a : ℝ, ∀ n : ℕ, (cDenPoly n).IsRoot a ↔ MUFPF.KoenigsDenom.cDen a n = 0) ∧
      (∀ a : ℝ, ∀ n : ℕ, (cDenPoly n).eval a = 0 ↔
        (2 ≤ n ∧ a = 0) ∨ ∃ m ∈ Finset.range (n - 1), a ^ (m + 1) = 1) ∧
      (∀ n : ℕ, 2 ≤ n → (cDenPoly n).coeff 0 = 0) :=
  ⟨⟨cDenPoly_monic 3, cDenPoly_ne_zero 3⟩,
    fun a n => cDenPoly_eval a n,
    fun a n => cDenPoly_isRoot_iff a n,
    fun a n => cDenPoly_eval_eq_zero_iff a n,
    fun n hn => cDenPoly_coeff_zero n hn⟩

end MUFPF.KoenigsDenomPoly
