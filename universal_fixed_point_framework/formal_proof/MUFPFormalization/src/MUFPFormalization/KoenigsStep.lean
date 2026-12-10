/-
  KoenigsStep.lean —— MUFPF 形式化，第 324 批（§272）

  目的：把第 323 批的「残余通式」变成 `s_{N+1}` 的**显式递推解**。

  第 323 批给的是「给定 `s_1..s_N` 时，`N+1` 次残余等于什么」：
    `R_{N+1} = Σ_{k<N, N≤2k+1} s_{k+1} · b^{N−k} · a^{2k+1−N} · C(k+1, N−k)`。
  本批补上另一半：第 `N+1` 阶匹配（`[σ(φ)]_{N+1} = a s_{N+1}`）本身是一条**关于 `s_{N+1}` 的线性方程**，
  系数为 `a − a^{N+1}`，于是

    `s_{N+1} · (a^{N+1} − a) = − R_{N+1}`，

  在 `a^{N+1} ≠ a` 时 `s_{N+1}` 被唯一决定（与第 320 批 `coeff_unique` 的 denominators 同一族）。

  边界（诚实）：
    * 本批只给**一阶递推的显式解**，不给「`s` 的 `k` 阶组合闭式」（即把连续 `N` 次递推解析成单一公式）。
    * 仍需 `a^{N+1} ≠ a`；`a` 为单位根时方程退化（第 320 批 `minus_one_obstruction` 已覆盖 `a = −1`）。
    * 不给「递推解收敛到真 σ」的解析性（Koenigs 定理的存在性仍未机检）。
-/

import Mathlib.Tactic
import MUFPFormalization.KoenigsComp

open Polynomial
open MUFPF.KoenigsPow
open MUFPF.KoenigsComp

namespace MUFPF.KoenigsStep

/-- 把 σ 的截断从 `N` 项延伸到 `N+1` 项。-/
noncomputable def sigmaStep (s : ℕ → ℝ) (N : ℕ) : ℝ[X] :=
  sigmaTrunc s N + C (s (N + 1)) * X ^ (N + 1)

/-- 延伸一项后的系数：低阶照旧，`N+1` 处取 `s (N+1)`。-/
theorem coeff_sigmaStep (s : ℕ → ℝ) (N n : ℕ) :
    (sigmaStep s N).coeff n
      = (sigmaTrunc s N).coeff n + (if n = N + 1 then s (N + 1) else 0) := by
  unfold sigmaStep
  rw [coeff_add, coeff_C_mul, coeff_X_pow]
  by_cases h : n = N + 1 <;> simp [h]

/-- 延伸一项后的复合。-/
theorem comp_sigmaStep (s : ℕ → ℝ) (N : ℕ) (q : ℝ[X]) :
    (sigmaStep s N).comp q
      = (sigmaTrunc s N).comp q + C (s (N + 1)) * q ^ (N + 1) := by
  unfold sigmaStep
  rw [comp_add', comp_C_mul_X_pow]

/-- `(phiP a b)^k` 的 `k` 次系数恰为 `a^k`（`b` 不进入）。-/
theorem phiP_pow_self_coeff (a b : ℝ) (k : ℕ) : ((phiP a b) ^ k).coeff k = a ^ k := by
  rw [phiP_pow_coeff_mem a b k k le_rfl (by omega)]
  have h2 : 2 * k - k = k := by omega
  rw [h2]
  simp

/-- 第 `N+1` 阶匹配 ⟺ 关于 `s_{N+1}` 的线性方程。-/
theorem step_solvable (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (_hden : a ^ (N + 1) - a ≠ 0) :
    (((sigmaStep s N).comp (phiP a b)).coeff (N + 1) = (C a * sigmaStep s N).coeff (N + 1))
      ↔ s (N + 1) * (a ^ (N + 1) - a)
          = -∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1) := by
  have hL : ((sigmaStep s N).comp (phiP a b)).coeff (N + 1)
      = (∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1))
        + s (N + 1) * a ^ (N + 1) := by
    rw [comp_sigmaStep, coeff_add, coeff_C_mul, phiP_pow_self_coeff, coeff_comp_sigmaTrunc]
  have hR : (C a * sigmaStep s N).coeff (N + 1) = a * s (N + 1) := by
    rw [coeff_C_mul, coeff_sigmaStep, coeff_sigmaTrunc_shift]
    simp
  rw [hL, hR]
  constructor
  · intro h
    have h' : s (N + 1) * a ^ (N + 1) - s (N + 1) * a
        = -(∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1)) := by
      linarith [h]
    calc s (N + 1) * (a ^ (N + 1) - a)
        = s (N + 1) * a ^ (N + 1) - s (N + 1) * a := by ring
      _ = -(∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1)) := h'
  · intro h
    have h' : s (N + 1) * a ^ (N + 1) - s (N + 1) * a
        = -(∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1)) := by
      calc s (N + 1) * a ^ (N + 1) - s (N + 1) * a
          = s (N + 1) * (a ^ (N + 1) - a) := by ring
        _ = -(∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1)) := h
    linarith [h']

/-- 匹配成立时 `s_{N+1}` 的显式值。-/
theorem step_explicit (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hden : a ^ (N + 1) - a ≠ 0)
    (hmatch : ((sigmaStep s N).comp (phiP a b)).coeff (N + 1)
      = (C a * sigmaStep s N).coeff (N + 1)) :
    s (N + 1)
      = -(∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1))
        / (a ^ (N + 1) - a) := by
  have hm := (step_solvable s N a b hden).mp hmatch
  exact (eq_div_iff hden).mpr hm

/-- 数值见证：`(2x + x²)` 的 `x²` 系数为 `1`（`b = 1`, `a = 2`）。-/
theorem witness_s2_coeff : ((phiP 2 1) ^ 1).coeff 2 = 1 := by
  rw [phiP_pow_coeff_mem 2 1 1 2 (by norm_num) (by norm_num)]
  norm_num

/-- 数值见证：`N = 1`、`a = 2`、`b = 1`、`s₁ = 1` 时 `s₂ = −1/2` 满足 `s₂ · (4 − 2) = −s₁ · 1`（对应第 319 批 `s₂ = −b/(a²−a) = −1/2`）。-/
theorem witness_step_two :
    (-(1 / 2 : ℝ)) * (2 ^ 2 - 2) = -((1 : ℝ) * ((phiP 2 1) ^ 1).coeff 2) := by
  rw [witness_s2_coeff]
  norm_num

/-- 打包判定。-/
theorem koenigs_step_verdict (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hden : a ^ (N + 1) - a ≠ 0) :
    ((((sigmaStep s N).comp (phiP a b)).coeff (N + 1) = (C a * sigmaStep s N).coeff (N + 1))
      ↔ s (N + 1) * (a ^ (N + 1) - a)
          = -∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1))
    ∧ ((phiP a b) ^ (N + 1)).coeff (N + 1) = a ^ (N + 1) := by
  exact ⟨step_solvable s N a b hden, phiP_pow_self_coeff a b (N + 1)⟩

end MUFPF.KoenigsStep
