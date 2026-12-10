import Mathlib.Tactic
import MUFPFormalization.KoenigsComp
import MUFPFormalization.KoenigsStep

/-!
# 第 325 批：`b` 的纯标度结构（`KoenigsScale`）

§271 的残余通式 `coeff_residual_general` 把第 `N+1` 阶残余写成
`Σ_{k<N} s_{k+1} · b^{N−k} · a^{2k+1−N} · C(k+1, N−k)`；§272 的 `step_solvable` 把它变成
关于 `s_{N+1}` 的一阶线性方程。

本模块证明：**`b` 在这一族方程中只以纯标度出现**。令 `sScale s b n := s n / b^{n−1}`，
则「`s` 在 `(a,b)` 下满足方程」与「`sScale s b` 在 `(a,1)` 下满足方程」只差整体因子 `b^N`。
逐项机制是 `b^{N−k} · b^k = b^N`。

诚实标价：本批说明 `b` 不承载结构——结构全在 `a` 与 `b = 1` 的系数列 `c_n(a)` 里；
`b = 2` 这类取值只能由外部（幂基）给定，不能由 Koenigs 递推内部生成。这不等于证明
「`b` 在物理上无来源」，只是把它在**本族方程内**的地位钉死。
-/

namespace MUFPF.KoenigsScale

open Polynomial
open MUFPF.KoenigsComp
open MUFPF.KoenigsPow

/-- 残余求和（与 §271 `coeff_residual_general` 的右端同形，把 `b` 显式提为参数）。-/
noncomputable def Rsum (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) : ℝ :=
  ∑ k ∈ Finset.range N,
    (if N ≤ 2 * k + 1 then
      s (k + 1) * (b ^ (N - k) * a ^ (2 * k + 1 - N) *
        (((k + 1).choose (N - k) : ℕ) : ℝ))
    else 0)

/-- `Rsum` 就是第 `N+1` 阶残余（`coeff_residual_general` 的等价形式）。-/
theorem Rsum_eq_residual (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) :
    Rsum s N a b
      = ((sigmaTrunc s N).comp (phiP a b) - C a * sigmaTrunc s N).coeff (N + 1) := by
  rw [Rsum, coeff_residual_general]

/-- 标度重参数化：`s` 的第 `n` 项除以 `b^{n−1}`。-/
noncomputable def sScale (s : ℕ → ℝ) (b : ℝ) : ℕ → ℝ := fun n => s n / b ^ (n - 1)

/-- `sScale` 在 `n + 1` 处的显式形式。-/
theorem sScale_succ (s : ℕ → ℝ) (b : ℝ) (k : ℕ) :
    sScale s b (k + 1) = s (k + 1) / b ^ k := by
  simp [sScale]

/-- `b = 1` 时标度不动作。-/
theorem sScale_one (s : ℕ → ℝ) : sScale s 1 = s := by
  funext n
  simp [sScale]

/-- 幂次相加的减法形式：`b^{N−k} · b^k = b^N`（`k ≤ N`）。-/
theorem pow_mul_pow_sub (b : ℝ) {N k : ℕ} (hk : k ≤ N) :
    b ^ (N - k) * b ^ k = b ^ N := by
  rw [← pow_add, Nat.sub_add_cancel hk]

/-- 幂次相加（交换序）：`b^k · b^{N−k} = b^N`（`k ≤ N`）。-/
theorem pow_mul_pow_sub' (b : ℝ) {N k : ℕ} (hk : k ≤ N) :
    b ^ k * b ^ (N - k) = b ^ N := by
  rw [mul_comm, pow_mul_pow_sub b hk]

/-- 幂次约化：`b^{N−k} / b^N = 1 / b^k`（`b ≠ 0`、`k ≤ N`）。-/
theorem pow_div_pow (b : ℝ) (hb : b ≠ 0) {N k : ℕ} (hk : k ≤ N) :
    b ^ (N - k) / b ^ N = 1 / b ^ k := by
  have hbN : b ^ N ≠ 0 := pow_ne_zero N hb
  have hbk : b ^ k ≠ 0 := pow_ne_zero k hb
  field_simp
  rw [pow_mul_pow_sub b hk]

/-- 逐项齐次性：`(s_{k+1}/b^k)·X = (s_{k+1}·(b^{N−k}·X))/b^N`（`b ≠ 0`、`k ≤ N`）。-/
theorem term_scale (s : ℕ → ℝ) (N k : ℕ) (_a b X : ℝ) (hb : b ≠ 0) (hk : k ≤ N) :
    (s (k + 1) / b ^ k) * X = (s (k + 1) * (b ^ (N - k) * X)) / b ^ N := by
  have hbN : b ^ N ≠ 0 := pow_ne_zero N hb
  have hbk : b ^ k ≠ 0 := pow_ne_zero k hb
  field_simp
  ring_nf
  conv_rhs => rw [mul_assoc]
  rw [pow_mul_pow_sub' b hk]

/-- 残余求和的齐次性：`b` 严格是整体标度。主结论。-/
theorem Rsum_scale (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hb : b ≠ 0) :
    Rsum (sScale s b) N a 1 = Rsum s N a b / b ^ N := by
  unfold Rsum
  rw [Finset.sum_div]
  refine Finset.sum_congr rfl ?_
  intro k hk
  have hklt : k < N := by simpa using hk
  by_cases hc : N ≤ 2 * k + 1
  · simp only [hc, one_pow, one_mul]
    rw [sScale_succ, mul_assoc]
    exact term_scale s N k a b _ hb (by omega)
  · simp [hc]
/-- `b = 1` 档自洽：标度不动作时残余不变。-/
theorem Rsum_scale_one (s : ℕ → ℝ) (N : ℕ) (a : ℝ) :
    Rsum (sScale s 1) N a 1 = Rsum s N a 1 := by
  rw [sScale_one]

/-- 方程级含义：`s` 在 `(a,b)` 下可解 ⟹ `sScale s b` 在 `(a,1)` 下可解（同一方程，差因子 `b^N`）。-/
theorem step_solvable_scale (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hb : b ≠ 0)
    (h : s (N + 1) * (a ^ (N + 1) - a) = -Rsum s N a b) :
    sScale s b (N + 1) * (a ^ (N + 1) - a) = -Rsum (sScale s b) N a 1 := by
  have hbN : b ^ N ≠ 0 := pow_ne_zero N hb
  calc sScale s b (N + 1) * (a ^ (N + 1) - a)
      = (s (N + 1) * (a ^ (N + 1) - a)) / b ^ N := by
        rw [sScale_succ]
        field_simp
    _ = (-Rsum s N a b) / b ^ N := by rw [h]
    _ = -(Rsum s N a b / b ^ N) := by rw [neg_div]
    _ = -Rsum (sScale s b) N a 1 := by rw [Rsum_scale s N a b hb]

/-- 数值见证：`n = 3`、`b = 2` 时标度因子为 `b² = 4`。-/
theorem witness_scale_two :
    sScale (fun _ => 1) 2 3 = (1 : ℝ) / 4 := by
  simp [sScale]
  norm_num

/-- 判词：`b` 是纯标度，不承载结构。-/
theorem koenigs_scale_verdict (s : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hb : b ≠ 0) :
    (Rsum s N a b
        = ((sigmaTrunc s N).comp (phiP a b) - C a * sigmaTrunc s N).coeff (N + 1))
      ∧ (Rsum (sScale s b) N a 1 = Rsum s N a b / b ^ N) := by
  refine ⟨Rsum_eq_residual s N a b, Rsum_scale s N a b hb⟩

end MUFPF.KoenigsScale
