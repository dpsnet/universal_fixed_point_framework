/-
  KoenigsLinear：`b = 0` 时链**整体退化**（不是断裂，而是零链）。

  §273／§274 已证 `b` 是纯标度（`b ≠ 0` 时可逆重标度、双向同构），
  §277／§278 已证 `a` 方向的窗口结构（实数域只有 `a = ±1` 两类断点）。
  但 `b = 0` 这一支一直只在 `b ≠ 0` 的框架内被顺带排除，没有正面结论。

  本批给正面结论：`b = 0` 时 `φ(x) = a x` 是线性，
  `(φ)^k = (a x)^k` 只有 `x^k` 一项，所以第 `N+1` 阶匹配方程的右端求和
  里每一项的系数都落在 `x^(k+1)`（`k < N`，故 `k+1 ≤ N < N+1`），全为零。
  于是 `s_{N+1} · (a^{N+1} − a) = 0`，分母非零 ⟹ `s_{N+1} = 0`。

  即：`b = 0` 不是「链断在某一阶」，而是「链从第 2 阶起就没有内容」——
  `σ` 只能是线性 `s_1 x`，`s_1` 还自由（一次项匹配是 `a s_1 = a s_1` 恒等式）。
  这解释了为什么 §267 的 `s_2 = −b/(a² − a)` 里 `b` 出现在**分子**：
  `b` 是链的发动机，`b = 0` 则发动机停转。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsStep
import MUFPFormalization.KoenigsRealTrichotomy

namespace MUFPF.KoenigsLinear

open Polynomial
open MUFPF.KoenigsPow MUFPF.KoenigsComp MUFPF.KoenigsStep MUFPF.KoenigsRealTrichotomy

/-- `b = 0` 时 `φ` 退化为线性 `a x`。 -/
theorem phiP_zero_b (a : ℝ) : phiP a 0 = C a * X := by
  simp [phiP]

/-- 线性 `φ` 的幂：`(a x)^k = a^k x^k`。 -/
theorem phiP_zero_pow (a : ℝ) (k : ℕ) : (phiP a 0) ^ k = C (a ^ k) * X ^ k := by
  rw [phiP_zero_b, mul_pow, map_pow]

/-- 线性 `φ` 的幂的系数：只有 `x^k` 一项。 -/
theorem phiP_zero_coeff (a : ℝ) (k n : ℕ) :
    ((phiP a 0) ^ k).coeff n = if n = k then a ^ k else 0 := by
  rw [phiP_zero_pow, coeff_C_mul, coeff_X_pow]
  by_cases h : n = k <;> simp [h]

/-- `b = 0` 时第 `N+1` 阶匹配方程的右端求和恒为零。 -/
theorem linear_sum_zero (s : ℕ → ℝ) (N : ℕ) (a : ℝ) :
    ∑ k ∈ Finset.range N, s (k + 1) * ((phiP a 0) ^ (k + 1)).coeff (N + 1) = 0 := by
  refine Finset.sum_eq_zero (fun k hk => ?_)
  rw [Finset.mem_range] at hk
  have hne : N + 1 ≠ k + 1 := by omega
  have hz : ((phiP a 0) ^ (k + 1)).coeff (N + 1) = 0 := by
    rw [phiP_zero_coeff]
    simp only [hne, ↓reduceIte]
  rw [hz]
  ring

/-- **`b = 0` 的单步结论**：分母非零时 `s_{N+1} = 0`。 -/
theorem linear_step_zero (s : ℕ → ℝ) (N : ℕ) (a : ℝ) (hden : a ^ (N + 1) - a ≠ 0)
    (heq : ((sigmaStep s N).comp (phiP a 0)).coeff (N + 1)
      = (C a * sigmaStep s N).coeff (N + 1)) : s (N + 1) = 0 := by
  have h := (step_solvable s N a 0 hden).mp heq
  rw [linear_sum_zero, neg_zero] at h
  exact (mul_eq_zero.mp h).resolve_right hden

/-- **`b = 0` 的整链结论**：`a ∉ {0,1,−1}` 且方程逐阶成立 ⟹ 从第 2 阶起系数全为零。 -/
theorem linear_trivial_from_two (s : ℕ → ℝ) (a : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1)
    (hchain : ∀ N, ((sigmaStep s N).comp (phiP a 0)).coeff (N + 1)
      = (C a * sigmaStep s N).coeff (N + 1)) {N : ℕ} (hN : 2 ≤ N) : s N = 0 := by
  obtain ⟨M, rfl⟩ : ∃ M, N = M + 1 := ⟨N - 1, by omega⟩
  have hM1 : 1 ≤ M := by omega
  have hden : a ^ (M + 1) - a ≠ 0 := by
    intro h
    have h0 : a ^ (M + 1) = a := sub_eq_zero.mp h
    have hpow : a ^ M * a = a := by rw [← pow_succ]; exact h0
    have hM : a ^ M = 1 := by
      have h2 : a ^ M * a = 1 * a := by rw [hpow, one_mul]
      exact (mul_left_inj' ha).mp h2
    rcases real_unitroot a hM1 hM with h' | h'
    · exact h1 h'
    · exact hm h'
  exact linear_step_zero s M a hden (hchain M)

/-- 数值见证：`b = 0` 时 `(φ)^2` 的 `x` 次项为零；`b = 1` 时 `(φ)^2` 的 `x²` 次项为 `4`。 -/
theorem koenigs_linear_verdict :
    (phiP (2 : ℝ) 0 = C (2 : ℝ) * X)
      ∧ (((phiP (2 : ℝ) 0) ^ 2).coeff 1 = 0)
      ∧ (((phiP (2 : ℝ) 1) ^ 2).coeff 2 = 4) := by
  refine ⟨phiP_zero_b 2, ?_, ?_⟩
  · rw [phiP_zero_coeff]
    norm_num
  · rw [phiP_pow_coeff_mem (2 : ℝ) 1 2 2 (by norm_num) (by norm_num)]
    norm_num


end MUFPF.KoenigsLinear
