/-
  KoenigsComp.lean —— MUFPF 形式化，第 323 批（§271）

  目的：把 `sigmaTrunc`（σ 的有限截断）与 `Polynomial.comp` 的复合关系机检清楚。
  第 322 批给出了 `(phiP a b)^k` 的系数闭式；要把「σ(φ) − a σ 的第 N+1 项残余」
  写成通式，必须先有一条桥：`(sigmaTrunc s N).comp q = Σ_k C(s_k) · q^k`。
  Mathlib 没有 `Polynomial.coeff_comp`，也没有 `comp_add` / `comp_sum` 的现成形式，
  本模块自建这组桥（`comp_add'`、`comp_C_mul_X_pow`、`comp_finset_sum`、`comp_sigmaTrunc`）。

  边界（诚实）：
    * 给出「残余分解」（`coeff_residual_decomp`）与「残余通式」（`coeff_residual_general`）：
      `N+1` 次残余 = `Σ_k s_{k+1} · b^{N−k} · a^{2k+1−N} · C(k+1, N−k)`（仅 `N ≤ 2k+1` 的项非零）。
    * 仍不给：`s_k` 的一般组合闭式、截断残余的收敛性/可解性判据（第 324 批及以后）。
    * 截断仍然只是截断：`sigmaTrunc s N` 与真正的 σ 的差别不在本模块结论内。
-/

import Mathlib.Tactic
import MUFPFormalization.KoenigsPow

open Polynomial
open MUFPF.KoenigsPow

namespace MUFPF.KoenigsComp

/-- σ 的有限截断 `σ_N(x) = Σ_{k=1}^{N} s_k x^k`。-/
noncomputable def sigmaTrunc (s : ℕ → ℝ) (N : ℕ) : ℝ[X] :=
  ∑ k ∈ Finset.range N, C (s (k + 1)) * X ^ (k + 1)

/-- `comp` 对加法分配。-/
theorem comp_add' (p q r : ℝ[X]) : ((p + q).comp r) = p.comp r + q.comp r := by
  simp [Polynomial.comp, eval₂_add]

/-- `comp` 对 Finset 求和分配。-/
theorem comp_finset_sum (q : ℝ[X]) (f : ℕ → ℝ[X]) (s : Finset ℕ) :
    ((∑ i ∈ s, f i).comp q) = ∑ i ∈ s, (f i).comp q := by
  refine Finset.induction_on s ?_ ?_
  · simp [Polynomial.comp]
  · intro a t ha ih
    rw [Finset.sum_insert ha, Finset.sum_insert ha, comp_add', ih]

/-- 单项式的复合。-/
theorem comp_C_mul_X_pow (c : ℝ) (m : ℕ) (q : ℝ[X]) :
    ((C c * X ^ m : ℝ[X]).comp q) = C c * q ^ m := by
  simp [Polynomial.comp, eval₂_mul, eval₂_C, eval₂_X, eval₂_pow]

/-- 桥：截断 σ 的复合就是逐项代入。-/
theorem comp_sigmaTrunc (s : ℕ → ℝ) (N : ℕ) (q : ℝ[X]) :
    (sigmaTrunc s N).comp q
      = ∑ k ∈ Finset.range N, C (s (k + 1)) * q ^ (k + 1) := by
  unfold sigmaTrunc
  rw [comp_finset_sum]
  refine Finset.sum_congr rfl ?_
  intro k _
  rw [comp_C_mul_X_pow]

/-- 截断 σ 的系数：只在 `1 ≤ n ≤ N` 处取 `s n`。-/
theorem coeff_sigmaTrunc (s : ℕ → ℝ) (N n : ℕ) :
    (sigmaTrunc s N).coeff n = if 1 ≤ n ∧ n ≤ N then s n else 0 := by
  unfold sigmaTrunc
  rw [finsetSum_coeff]
  have hterm : ∀ k ∈ Finset.range N,
      ((C (s (k + 1)) * X ^ (k + 1) : ℝ[X]).coeff n)
        = if n = k + 1 then s (k + 1) else 0 := by
    intro k hk
    rw [coeff_C_mul, coeff_X_pow]
    by_cases h : n = k + 1 <;> simp [h]
  rw [Finset.sum_congr rfl hterm]
  by_cases hn : 1 ≤ n ∧ n ≤ N
  · have hmem : n - 1 ∈ Finset.range N := by
      obtain ⟨h1, h2⟩ := hn
      simp only [Finset.mem_range]
      omega
    rw [Finset.sum_eq_single (n - 1)
        (by
          intro k hk hkne
          have h1 : ¬ n = k + 1 := by
            intro hc
            exact hkne (by omega)
          simp [h1])
        (by
          intro hnot
          exact absurd hmem hnot)]
    rw [show n = n - 1 + 1 from by omega]
    simp [hn]
  · have hif : (if 1 ≤ n ∧ n ≤ N then s n else 0) = 0 := by simp [hn]
    rw [hif]
    refine Finset.sum_eq_zero ?_
    intro k hk
    have hklt : k < N := by simpa using hk
    have h1 : ¬ n = k + 1 := by
      intro hc
      exact hn ⟨by omega, by omega⟩
    simp [h1]

/-- 复合后的系数：逐项贡献之和（无 `Polynomial.coeff_comp`，本模块自建）。-/
theorem coeff_comp_sigmaTrunc (s : ℕ → ℝ) (N n : ℕ) (q : ℝ[X]) :
    ((sigmaTrunc s N).comp q).coeff n
      = ∑ k ∈ Finset.range N, s (k + 1) * (q ^ (k + 1)).coeff n := by
  rw [comp_sigmaTrunc, finsetSum_coeff]
  refine Finset.sum_congr rfl ?_
  intro k hk
  rw [coeff_C_mul]

/-- 截断 σ 在 `N+1` 项的系数为 0（截断到 `N` 次）。-/
theorem coeff_sigmaTrunc_shift (s : ℕ → ℝ) (N : ℕ) :
    (sigmaTrunc s N).coeff (N + 1) = 0 := by
  rw [coeff_sigmaTrunc]
  simp

/-- 残余分解：`(σ_N(φ) − a σ_N)` 的 `N+1` 项系数 = 逐阶贡献之和。-/
theorem coeff_residual_decomp (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) :
    (((sigmaTrunc s N).comp (phiP a b) - C a * sigmaTrunc s N).coeff (N + 1))
      = ∑ k ∈ Finset.range N, s (k + 1) * ((phiP a b) ^ (k + 1)).coeff (N + 1) := by
  rw [coeff_sub, coeff_comp_sigmaTrunc, coeff_C_mul, coeff_sigmaTrunc_shift, mul_zero,
      sub_zero]

/-- 残余通式：`N+1` 次残余 = 各阶 `s_k` 按 `phiP` 幂系数加权求和（闭式）。-/
theorem coeff_residual_general (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) :
    (((sigmaTrunc s N).comp (phiP a b) - C a * sigmaTrunc s N).coeff (N + 1))
      = ∑ k ∈ Finset.range N,
          (if N ≤ 2 * k + 1 then
            s (k + 1) * (b ^ (N - k) * a ^ (2 * k + 1 - N) *
              (((k + 1).choose (N - k) : ℕ) : ℝ))
          else 0) := by
  rw [coeff_residual_decomp]
  refine Finset.sum_congr rfl ?_
  intro k hk
  have hklt : k < N := by simpa using hk
  by_cases hc : N ≤ 2 * k + 1
  · simp only [hc]
    have hK1 : k + 1 ≤ N + 1 := by omega
    have hK2 : N + 1 ≤ 2 * (k + 1) := by omega
    rw [phiP_pow_coeff_mem a b (k + 1) (N + 1) hK1 hK2]
    have e1 : N + 1 - (k + 1) = N - k := by omega
    have e2 : 2 * (k + 1) - (N + 1) = 2 * k + 1 - N := by omega
    rw [e1, e2]
    simp
  · simp only [hc]
    have hgt : 2 * (k + 1) < N + 1 := by omega
    rw [phiP_pow_coeff_gt a b (k + 1) (N + 1) hgt, mul_zero]
    simp

end MUFPF.KoenigsComp
