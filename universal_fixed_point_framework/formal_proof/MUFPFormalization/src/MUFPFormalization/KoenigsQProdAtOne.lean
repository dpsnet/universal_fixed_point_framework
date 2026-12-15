/-
  MUFPF · 第 363 批：余因子束在 `a = 1` 处的取值 —— 阶乘闭式（`KoenigsQProdAtOne`）

第 355 批把分母余因子写成 `X^(n−1) · qProd (n−1)`，并机检了它在 `±1` 处均不为零；
第 360 批给出了 `qProd` 的**次数** `N(N−1)/2 − N/2`。但「值」一直缺席——
只知道余因子在 `±1` 处不取零，不知道它在那里取什么。

本批把 `a = 1` 一侧的值定下来。单因子

  `qF m = if Even (m+1) then sqPoly ((m+1)/2) else geomPoly (m+1)`

在 `1` 处退化为纯算术：`sqPoly t ↦ t`、`geomPoly k ↦ k`，故

  `(qF m).eval 1 = if Even (m+1) then (m+1)/2 else m+1`。

关键在**除法的位置**：偶数 `m` 取 `m+1`，奇数 `m` 取 `(m+1)/2`，于是 `N` 个因子里
恰有 `⌊N/2⌋` 个被减半：

  `(qProd N).eval 1 · 2^⌊N/2⌋ = N!`      （主结果，无除法形态）
  `(qProd N).eval 1 = N! / 2^⌊N/2⌋`      （除法形态，与上条等价）

证明分两层：多项式层只做 `eval` 的分配律（`qF_eval_one`、`qProd_eval_one`、
`qProd_eval_one_nat`）；算术层在 `ℕ` 上归纳（`qNum_mul_two_pow`），只依赖两条半除法事实
（`Even (N+1) ⟹ (N+1)/2 = N/2 + 1`、`¬Even (N+1) ⟹ (N+1)/2 = N/2`），
这两条由 `omega` 在 `Nat.div` 上直接给出（`omega` 原生支持按字面常数的 `div`/`mod`）。

诚实标价：本批只做 `a = 1`。`a = −1` 侧的交替和（`geomPoly k` 在 `−1` 处为
`1 if k odd else 0`）需要「只保留奇数 `m` 的因子并按 `(m+1)/2` 重编号」，留下一批
（届时目标为 `qProd (−1) = ⌊N/2⌋!`）。复域、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime`、
分子对象 `p_n` 亦不在本批。

先证伪（`tmp_v363.py`，522 项，`TOTAL_BAD = 0`）：单因子公式 `m = 0..199`；
`qNum N · 2^⌊N/2⌋ = N!` 与 `2^⌊N/2⌋ ∣ N!` 双查 `N = 0..200`；
`N!/2^⌊N/2⌋` 的有理精确比对 `N = 0..120`。
数值档 `qNum 0..9 = 1,1,1,3,6,30,90,630,2520,22680`（与 `N!/2^⌊N/2⌋` 逐档相同）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor

namespace MUFPF.KoenigsQProdAtOne

open Polynomial MUFPF.KoenigsDenomFullFactor MUFPF.KoenigsDenomFactor

/-! ### 一、单因子在 `1` 处的取值 -/

/-- `qF m` 在 `1` 处的值：偶档 `sqPoly t ↦ t`，奇档 `geomPoly k ↦ k`。 -/
theorem qF_eval_one (m : ℕ) :
    (qF m).eval 1
      = if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else ((m + 1 : ℕ) : ℝ) := by
  rw [qF_def]
  split_ifs with h
  · rw [sqPoly_eval_one]
  · rw [geomPoly_eval_one]

/-- 单因子数值核：偶档 `(m+1)/2`，奇档 `m+1`（`qF` 在 `1` 处取值的 `ℕ` 化）。 -/
def qVal (m : ℕ) : ℕ := if Even (m + 1) then (m + 1) / 2 else m + 1

/-- `qProd` 在 `1` 处取值（乘积形态，逐因子展开）。 -/
theorem qProd_eval_one (N : ℕ) :
    (qProd N).eval 1
      = ∏ m ∈ Finset.range N,
          (if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else ((m + 1 : ℕ) : ℝ)) := by
  rw [qProd, eval_prod]
  exact Finset.prod_congr rfl (fun m _ => qF_eval_one m)

/-- 数值侧乘积 `∏_{m<N} qVal m`。 -/
def qNum (N : ℕ) : ℕ := ∏ m ∈ Finset.range N, qVal m

/-- `qProd` 在 `1` 处的值 = `qNum` 的自然数提升（`ℕ` 层与 `ℝ` 层的桥）。 -/
theorem qProd_eval_one_nat (N : ℕ) : (qProd N).eval 1 = ((qNum N : ℕ) : ℝ) := by
  rw [qProd_eval_one, qNum, Nat.cast_prod]
  exact Finset.prod_congr rfl (fun m _ => by
    by_cases h : Even (m + 1) <;> simp [qVal, h])

/-! ### 二、`ℕ` 层：半除法与递推 -/

/-- `Even (N+1)`（即 `N` 奇）时 `(N+1)/2 = N/2 + 1`。 -/
theorem half_succ_of_even {N : ℕ} (h : Even (N + 1)) : (N + 1) / 2 = N / 2 + 1 := by
  have h2 : 2 * ((N + 1) / 2) = N + 1 := Nat.two_mul_div_two_of_even h
  have h3 : N % 2 = 1 := Nat.not_even_iff.mp (Nat.even_add_one.mp h)
  omega

/-- `¬Even (N+1)`（即 `N` 偶）时 `(N+1)/2 = N/2`。 -/
theorem half_succ_of_not_even {N : ℕ} (h : ¬ Even (N + 1)) : (N + 1) / 2 = N / 2 := by
  have h3 : (N + 1) % 2 = 1 := Nat.not_even_iff.mp h
  have h4 : N % 2 = 0 := (Nat.succ_mod_two_eq_one_iff (m := N)).mp h3
  omega

/-- `qNum 0 = 1`（空积）。 -/
theorem qNum_zero : qNum 0 = 1 := by
  simp [qNum]

/-- 递推：`qNum (N+1) = qNum N * qVal N`。 -/
theorem qNum_succ (N : ℕ) : qNum (N + 1) = qNum N * qVal N := by
  simp only [qNum, Finset.prod_range_succ]

/-- **主结果（无除法形态）**：`qNum N · 2^⌊N/2⌋ = N!`。 -/
theorem qNum_mul_two_pow (N : ℕ) : qNum N * 2 ^ (N / 2) = Nat.factorial N := by
  induction N with
  | zero => simp [qNum]
  | succ N ih =>
    rw [qNum_succ, Nat.factorial_succ]
    by_cases h : Even (N + 1)
    · have hq : qVal N = (N + 1) / 2 := by simp [qVal, h]
      have h1 : 2 * ((N + 1) / 2) = N + 1 := Nat.two_mul_div_two_of_even h
      have h1' : 2 * (N / 2 + 1) = N + 1 := by
        rw [← half_succ_of_even h]
        exact h1
      rw [hq, half_succ_of_even h, pow_succ]
      calc qNum N * (N / 2 + 1) * (2 ^ (N / 2) * 2)
          = (qNum N * 2 ^ (N / 2)) * (2 * (N / 2 + 1)) := by ring
        _ = (N + 1) * Nat.factorial N := by rw [ih, h1', Nat.mul_comm]
    · have hq : qVal N = N + 1 := by simp [qVal, h]
      rw [hq, half_succ_of_not_even h]
      calc qNum N * (N + 1) * 2 ^ (N / 2)
          = (qNum N * 2 ^ (N / 2)) * (N + 1) := by ring
        _ = (N + 1) * Nat.factorial N := by rw [ih, Nat.mul_comm]

/-- **主结果（实值形态）**：`(qProd N).eval 1 · 2^⌊N/2⌋ = N!`。 -/
theorem qProd_eval_one_mul (N : ℕ) :
    (qProd N).eval 1 * (2 : ℝ) ^ (N / 2) = (Nat.factorial N : ℝ) := by
  rw [qProd_eval_one_nat]
  rw [show (2 : ℝ) ^ (N / 2) = ((2 ^ (N / 2) : ℕ) : ℝ) from by
    rw [Nat.cast_pow]
    norm_num]
  rw [← Nat.cast_mul, qNum_mul_two_pow]

/-- 除法形态：`(qProd N).eval 1 = N! / 2^⌊N/2⌋`。 -/
theorem qProd_eval_one_closed (N : ℕ) :
    (qProd N).eval 1 = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2) := by
  rw [eq_div_iff_mul_eq (by positivity)]
  exact qProd_eval_one_mul N

/-- `2^⌊N/2⌋ ∣ N!`（整除形态，直接由主结果读出）。 -/
theorem two_pow_dvd_factorial (N : ℕ) : 2 ^ (N / 2) ∣ Nat.factorial N :=
  ⟨qNum N, by rw [(qNum_mul_two_pow N).symm, Nat.mul_comm]⟩

/-- 数值档（`N = 0..8`，与 `N!/2^⌊N/2⌋` 逐档相同）。 -/
theorem qNum_table :
    qNum 0 = 1 ∧ qNum 1 = 1 ∧ qNum 2 = 1 ∧ qNum 3 = 3 ∧ qNum 4 = 6 ∧
      qNum 5 = 30 ∧ qNum 6 = 90 ∧ qNum 7 = 630 ∧ qNum 8 = 2520 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- 本批打包：单因子值、阶乘闭式（三种形态）、整除性、数值档。 -/
theorem qProdAtOne_verdict :
    (∀ m : ℕ, (qF m).eval 1
        = if Even (m + 1) then (((m + 1) / 2 : ℕ) : ℝ) else ((m + 1 : ℕ) : ℝ)) ∧
      (∀ N : ℕ, qNum N * 2 ^ (N / 2) = Nat.factorial N) ∧
      (∀ N : ℕ, (qProd N).eval 1 * (2 : ℝ) ^ (N / 2) = (Nat.factorial N : ℝ)) ∧
      (∀ N : ℕ, 2 ^ (N / 2) ∣ Nat.factorial N) ∧
      (∀ N : ℕ, (qProd N).eval 1 = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2)) ∧
      (qNum 3 = 3 ∧ qNum 6 = 90) :=
  ⟨qF_eval_one, qNum_mul_two_pow, qProd_eval_one_mul, two_pow_dvd_factorial,
    qProd_eval_one_closed, ⟨by decide, by decide⟩⟩

end MUFPF.KoenigsQProdAtOne