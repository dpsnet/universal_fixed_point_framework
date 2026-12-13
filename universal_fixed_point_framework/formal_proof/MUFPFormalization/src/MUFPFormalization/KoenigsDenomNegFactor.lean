/-
  MUFPF · 第 353 批：`a = −1` 侧因子模板（`KoenigsDenomNegFactor`）

第 352 批把 `X^k − 1` 拆成 `(X − 1) · geomPoly k`，把「`a = 1` 处零点阶 `n − 1`」做成整除形态。
那一批明确留了对称缺口：`a = −1` 处。本批给它的**逐因子模板**：

- `X^k − 1` 在 `a = −1` 处取零 ⟺ `k` 偶。因为 `(−1)^k − 1 = −2`（`k` 奇）或 `0`（`k` 偶）。
- 偶 `k` 时**恰一阶**：`X^k − 1 = (X + 1) · (−altPoly k)`，且 `(−altPoly k)` 在 `−1` 处取值 `−k ≠ 0`。

其中 `altPoly k := ∑_{i<k} (−X)^i`。取 `X ↦ −X` 后 `geom_sum_mul` 直接给
`altPoly k · (−X − 1) = (−X)^k − 1`，偶 `k` 时 `(−X)^k = X^k`，于是得到上式。**这一步不需要归纳**，
是本批相对第 352 批的主要工程收益（352 的 `geomPoly` 侧同样可用 `geom_sum_mul_add` 一步拿下）。

逻辑链（本批 → 下一批）：每个偶 `k` 各贡献一个 `(X + 1)`、每个奇 `k` 在 `−1` 处取值 `−2 ≠ 0`，
故 `cDenPoly n` 在 `−1` 处的零点阶应等于 `1 ≤ k ≤ n−1` 中偶数的个数 `⌊(n−1)/2⌋`。
本批只做**逐因子**；把乘积装配成 `(X + 1)^⌊(n−1)/2⌋ · 余因子` 并证明余因子在 `−1` 处非零
要跨 `Finset` 的偶/奇拆分与计数（`card` 与 `⌊·/2⌋` 的桥），留待下一批。

先证伪（`v353.py`，sympy 精确有理，118 项，`TOTAL_BAD = 0`）：因子化恒等式偶 `k = 2..14`、
余因子在 `−1` 处 `= −k`、奇 `k` 取值 `−2`（`k = 1..14`）、`cDenPoly n` 在 `−1` 零点阶
`n = 2..14` 与 `⌊(n−1)/2⌋` 逐档一致（`0,1,1,2,2,…,6`）、随机有理点残差、`altPoly` 端点值、
偶数计数 `n = 2..19`。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFactor

namespace MUFPF.KoenigsDenomNegFactor

open Polynomial

/-- 交替几何和 `∑_{i<k} (−X)^i`，即 `geomPoly k` 在 `−X` 处取值。 -/
noncomputable def altPoly (k : ℕ) : Polynomial ℝ :=
  ∑ i ∈ Finset.range k, (-(X : Polynomial ℝ)) ^ i

/-- `altPoly 0 = 0`（空和）。 -/
theorem altPoly_zero : altPoly 0 = 0 := by
  simp [altPoly]

/-- `altPoly 1 = 1`（只含常数项）。 -/
theorem altPoly_one : altPoly 1 = 1 := by
  simp [altPoly]

/-- `altPoly k` 在任意 `a` 处的值 = 交替和 `∑_{i<k} (−a)^i`。 -/
theorem altPoly_eval (k : ℕ) (a : ℝ) :
    (altPoly k).eval a = ∑ i ∈ Finset.range k, (-a) ^ i := by
  rw [altPoly, eval_finsetSum]
  simp [eval_pow, eval_neg, eval_X]

/-- `altPoly k` 在 `−1` 处的值 = `k`（每项 `(−(−1))^i = 1`）。 -/
theorem altPoly_eval_neg_one (k : ℕ) : (altPoly k).eval (-1) = (k : ℝ) := by
  rw [altPoly_eval]
  simp

/-- 交替几何和恒等式：`altPoly k · (−(X + 1)) = (−X)^k − 1`。 -/
theorem geomAlt_mul_one_add (k : ℕ) :
    altPoly k * (-((X : Polynomial ℝ) + 1)) = (-(X : Polynomial ℝ)) ^ k - 1 := by
  have h := geom_sum_mul (x := -(X : Polynomial ℝ)) k
  have hx : (-(X : Polynomial ℝ)) - 1 = -((X : Polynomial ℝ) + 1) := by ring
  rw [hx] at h
  exact h

/-- `2 * j` 是偶数。 -/
theorem even_two_mul (j : ℕ) : Even (2 * j) := ⟨j, by omega⟩

/-- 偶指数因子化：`X^k − 1 = (X + 1) · (−altPoly k)`（`k` 偶）。 -/
theorem even_den_factor {k : ℕ} (hk : Even k) :
    (X : Polynomial ℝ) ^ k - 1 = ((X : Polynomial ℝ) + 1) * (-(altPoly k)) := by
  have h := geomAlt_mul_one_add k
  have hp : (-(X : Polynomial ℝ)) ^ k = (X : Polynomial ℝ) ^ k :=
    Even.neg_pow hk (X : Polynomial ℝ)
  rw [hp] at h
  rw [← h]
  ring

/-- 偶指数因子化的直接可用形态：`k = 2j`。 -/
theorem even_den_factor_two_mul (j : ℕ) :
    (X : Polynomial ℝ) ^ (2 * j) - 1 = ((X : Polynomial ℝ) + 1) * (-(altPoly (2 * j))) :=
  even_den_factor (even_two_mul j)

/-- 余因子在 `−1` 处的值 = `−k`。 -/
theorem even_den_cofactor_eval (k : ℕ) : (-(altPoly k)).eval (-1) = -((k : ℝ)) := by
  rw [eval_neg, altPoly_eval_neg_one]

/-- 余因子在 `−1` 处**不为零**（`k ≥ 1` ⟹ 值 `−k ≠ 0`，即偶指数的零点恰一阶）。 -/
theorem even_den_cofactor_ne_zero {k : ℕ} (h1 : 1 ≤ k) :
    (-(altPoly k)).eval (-1) ≠ 0 := by
  rw [even_den_cofactor_eval]
  have hk0 : (0 : ℝ) < (k : ℝ) := by exact_mod_cast h1
  exact neg_ne_zero.mpr (ne_of_gt hk0)

/-- 奇指数在 `−1` 处取值 `−2 ≠ 0`（该因子不贡献零点）。 -/
theorem odd_den_eval_neg_one {k : ℕ} (hk : ¬ Even k) :
    ((X : Polynomial ℝ) ^ k - 1).eval (-1) = (-2 : ℝ) := by
  have ho : Odd k := by simpa using hk
  simp only [eval_sub, eval_pow, eval_X, eval_one, Odd.neg_one_pow ho]
  norm_num

/-- 打包判决：交替和的端点值、几何和恒等式、偶指数因子化（含 `k = 2j` 形态）、
余因子取值与非零、奇指数取值。 -/
theorem negFactor_verdict :
    (altPoly 0 = 0) ∧ (altPoly 1 = 1) ∧
      (∀ (k : ℕ) (a : ℝ), (altPoly k).eval a = ∑ i ∈ Finset.range k, (-a) ^ i) ∧
      (∀ k : ℕ, (altPoly k).eval (-1) = (k : ℝ)) ∧
      (∀ k : ℕ, altPoly k * (-((X : Polynomial ℝ) + 1)) = (-(X : Polynomial ℝ)) ^ k - 1) ∧
      (∀ k : ℕ, Even k →
        (X : Polynomial ℝ) ^ k - 1 = ((X : Polynomial ℝ) + 1) * (-(altPoly k))) ∧
      (∀ j : ℕ,
        (X : Polynomial ℝ) ^ (2 * j) - 1 = ((X : Polynomial ℝ) + 1) * (-(altPoly (2 * j)))) ∧
      (∀ k : ℕ, (-(altPoly k)).eval (-1) = -((k : ℝ))) ∧
      (∀ k : ℕ, 1 ≤ k → (-(altPoly k)).eval (-1) ≠ 0) ∧
      (∀ k : ℕ, ¬ Even k → ((X : Polynomial ℝ) ^ k - 1).eval (-1) = (-2 : ℝ)) :=
  ⟨altPoly_zero, altPoly_one, altPoly_eval, altPoly_eval_neg_one, geomAlt_mul_one_add,
    fun k hk => even_den_factor (k := k) hk, even_den_factor_two_mul, even_den_cofactor_eval,
    fun k h1 => even_den_cofactor_ne_zero (k := k) h1,
    fun k hk => odd_den_eval_neg_one (k := k) hk⟩

end MUFPF.KoenigsDenomNegFactor
