/-
  MUFPF · 第 364 批：余因子束在 `a = −1` 处的取值 —— 阶乘闭式（`KoenigsQProdAtNegOne`）

第 363 批把 `qProd` 在 `a = 1` 处定死（`qNum N · 2^⌊N/2⌋ = N!`）。`a = −1` 一侧长期只知
「不为零」（355 的 `qF_eval_neg_one_ne_zero`），不知其值。本批把这一侧也定死：

  `qF m = if Even (m+1) then sqPoly ((m+1)/2) else geomPoly (m+1)`

在 `−1` 处：`sqPoly t ↦ t`（每个偶次项 `(−1)^(2i) = 1`，共 `t` 项），而 `geomPoly k` 在
`k` 奇时 `↦ 1`（交替和 `1 − 1 + ⋯ + 1 = 1`）。故

  `(qF m).eval (−1) = if Even (m+1) then (m+1)/2 else 1`   （半数因子取 1，半数取 (m+1)/2）

于是

  `(qProd N).eval (−1) = ⌊N/2⌋!`      （主结果）

读法：`−1` 侧**只留奇档**贡献，`m` 奇那 `⌊N/2⌋` 个因子给出 `1, 2, …, ⌊N/2⌋` —— 正是 `⌊N/2⌋!`。
与 363 的 `+1` 侧对照：`+1` 侧是 `N!/2^⌊N/2⌋`（奇因子原样、偶因子减半），`−1` 侧是
`⌊N/2⌋!`（只留减半后的那半串）。两侧合起来说明 `qProd` 在通分公式的两个失效点上都不是
自由参数，而是明确的整数值。

证明分两层，与 363 同构：多项式层只做 `eval` 的分配律（`qF_eval_neg_one`、
`qProd_eval_neg_one`、`qProd_eval_neg_one_nat`）；算术层在 `ℕ` 上对 `N` 归纳，用
`by_cases h : Even (N+1)` 两档：`Even` 档靠 363 的 `half_succ_of_even` ＋ `Nat.factorial_succ`，
`¬Even` 档靠 `half_succ_of_not_even` ＋ `Nat.mul_one`。两条奇偶档的 `nVal` 值由 `omega`
在 `% 2` 上直接给出。

诚实标价：本批只做「值」，不给 `qProd (−1)` 的整除性/符号以外的性质；`fullRest` 的系数、
`posF`／`prod_posF` 的值、`ℚ[a]` 的 `IsCoprime` 整链、分子 `p_n`、`n ≥ 15`、复域均不在本批。

先证伪（`tmp_v364.py`，803 项，`TOTAL_BAD = 0`）：单因子代数式与逐项几何和/偶次和互校
`m = 0..199`；乘积 vs `⌊N/2⌋!` 精确有理比对 `N = 0..200`；只留奇档的重编号读法
`∏_{奇 m<N}(m+1)/2 = ⌊N/2⌋!` 同范围；数值档 `qNumNeg 0..9 = 1,1,1,1,2,2,6,6,24,24`；
`nVal` 两条半档 `k = 0..99`。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor
import MUFPFormalization.KoenigsQProdAtOne

namespace MUFPF.KoenigsQProdAtNegOne

open Polynomial MUFPF.KoenigsDenomFullFactor MUFPF.KoenigsDenomFactor MUFPF.KoenigsQProdAtOne

/-! ### 一、单因子在 `−1` 处的取值 -/

/-- `qF m` 在 `−1` 处的值：偶档 `sqPoly t ↦ t`，奇档 `geomPoly k ↦ 1`（`k` 奇）。 -/
theorem qF_eval_neg_one (m : ℕ) :
    (qF m).eval (-1) = if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else 1 := by
  rw [qF_def]
  split_ifs with h
  · rw [sqPoly_eval_neg_one]
  · rw [geomPoly_eval_neg_one h]

/-- 单因子数值核：偶档 `(m+1)/2`，奇档 `1`（`qF` 在 `−1` 处取值的 `ℕ` 化）。 -/
def nVal (m : ℕ) : ℕ := if Even (m + 1) then (m + 1) / 2 else 1

/-- `qProd` 在 `−1` 处取值（乘积形态，逐因子展开）。 -/
theorem qProd_eval_neg_one (N : ℕ) :
    (qProd N).eval (-1)
      = ∏ m ∈ Finset.range N,
          (if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else 1) := by
  rw [qProd, eval_prod]
  exact Finset.prod_congr rfl (fun m _ => qF_eval_neg_one m)

/-- 数值侧乘积 `∏_{m<N} nVal m`。 -/
def qNumNeg (N : ℕ) : ℕ := ∏ m ∈ Finset.range N, nVal m

/-- `qProd` 在 `−1` 处的值 = `qNumNeg` 的自然数提升（`ℕ` 层与 `ℝ` 层的桥）。 -/
theorem qProd_eval_neg_one_nat (N : ℕ) : (qProd N).eval (-1) = ((qNumNeg N : ℕ) : ℝ) := by
  rw [qProd_eval_neg_one, qNumNeg, Nat.cast_prod]
  exact Finset.prod_congr rfl (fun m _ => by
    by_cases h : Even (m + 1) <;> simp [nVal, h])

/-! ### 二、`ℕ` 层：奇偶两档与递推 -/

/-- `2k+1` 不是偶数（`% 2` 直接算）。 -/
theorem not_even_two_mul_add_one (k : ℕ) : ¬ Even (2 * k + 1) :=
  Nat.not_even_iff.mpr (by omega)

/-- `2k+2` 是偶数。 -/
theorem even_two_mul_add_two (k : ℕ) : Even (2 * k + 2) :=
  Nat.even_iff.mpr (by omega)

/-- 偶档（`m = 2k`）取 `1`。 -/
theorem nVal_two_mul (k : ℕ) : nVal (2 * k) = 1 := by
  simp only [nVal]
  split_ifs with h
  · exact absurd h (not_even_two_mul_add_one k)
  · rfl

/-- 奇档（`m = 2k+1`）取 `k+1`。 -/
theorem nVal_two_mul_add_one (k : ℕ) : nVal (2 * k + 1) = k + 1 := by
  simp only [nVal]
  split_ifs with h
  · omega
  · exact absurd (even_two_mul_add_two k) h

/-- `qNumNeg 0 = 1`（空积）。 -/
theorem qNumNeg_zero : qNumNeg 0 = 1 := by
  simp [qNumNeg]

/-- 递推：`qNumNeg (N+1) = qNumNeg N * nVal N`。 -/
theorem qNumNeg_succ (N : ℕ) : qNumNeg (N + 1) = qNumNeg N * nVal N := by
  simp only [qNumNeg, Finset.prod_range_succ]

/-- **主结果**：`qNumNeg N = ⌊N/2⌋!`。 -/
theorem qNumNeg_eq_factorial (N : ℕ) : qNumNeg N = Nat.factorial (N / 2) := by
  induction N with
  | zero => simp [qNumNeg]
  | succ N ih =>
    rw [qNumNeg_succ, ih]
    by_cases h : Even (N + 1)
    · have hn : nVal N = (N + 1) / 2 := by simp [nVal, h]
      rw [hn, half_succ_of_even h, Nat.factorial_succ, Nat.mul_comm]
    · have hn : nVal N = 1 := by simp [nVal, h]
      rw [hn, half_succ_of_not_even h, Nat.mul_one]

/-! ### 三、落回实数与数值档 -/

/-- 实值闭式：`(qProd N).eval (−1) = ⌊N/2⌋!`。 -/
theorem qProd_eval_neg_one_closed (N : ℕ) :
    (qProd N).eval (-1) = ((Nat.factorial (N / 2) : ℕ) : ℝ) := by
  rw [qProd_eval_neg_one_nat, qNumNeg_eq_factorial]

/-- 正性（`⌊N/2⌋! > 0` 的直接读法）：`0 < (qProd N).eval (−1)`。 -/
theorem qProd_eval_neg_one_pos (N : ℕ) : 0 < (qProd N).eval (-1) := by
  rw [qProd_eval_neg_one_closed]
  exact_mod_cast Nat.factorial_pos (N / 2)

/-- 数值档（`N = 0..8`，与 `⌊N/2⌋!` 逐档相同）。 -/
theorem qNumNeg_table :
    qNumNeg 0 = 1 ∧ qNumNeg 1 = 1 ∧ qNumNeg 2 = 1 ∧ qNumNeg 3 = 1 ∧ qNumNeg 4 = 2 ∧
      qNumNeg 5 = 2 ∧ qNumNeg 6 = 6 ∧ qNumNeg 7 = 6 ∧ qNumNeg 8 = 24 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- 本批打包：单因子值、`⌊N/2⌋!`（两种形态）、正性、数值档。 -/
theorem qProdNegOne_verdict :
    (∀ m : ℕ, (qF m).eval (-1)
        = if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else 1) ∧
      (∀ N : ℕ, qNumNeg N = Nat.factorial (N / 2)) ∧
      (∀ N : ℕ, (qProd N).eval (-1) = ((Nat.factorial (N / 2) : ℕ) : ℝ)) ∧
      (∀ N : ℕ, 0 < (qProd N).eval (-1)) ∧
      (qNumNeg 4 = 2 ∧ qNumNeg 8 = 24) :=
  ⟨qF_eval_neg_one, qNumNeg_eq_factorial, qProd_eval_neg_one_closed,
    qProd_eval_neg_one_pos, ⟨by decide, by decide⟩⟩

end MUFPF.KoenigsQProdAtNegOne
