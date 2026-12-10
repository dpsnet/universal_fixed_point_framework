import Mathlib.Tactic
import MUFPFormalization.KoenigsScale

/-!
# 第 326 批：`b` 方向的往返闭合（`KoenigsScaleBi`）

§273 证了单向分离：`s` 在 `(a,b)` 下满足方程 ⟹ `sScale s b` 在 `(a,1)` 下满足方程
（两级：`Rsum` 求和级 `Rsum_scale`、方程级 `step_solvable_scale`）。

本模块补上反方向：`t` 在 `(a,1)` 下满足方程 ⟹ `sUnscale t b` 在 `(a,b)` 下满足方程，
并证明 `sScale` 与 `sUnscale` 在 `b ≠ 0` 时互为逆。由此 `b` 方向的分离是**双向同构**，
不是单向塌缩——`(a,b)` 的解族与 `(a,1)` 的解族一一对应，`b` 只改标度。

这使 §273 的结论加强为：`b` 在 Koenigs 系数链里是一个**可逆的标度参数**（`b ≠ 0`），
其取值不改变任何结构性质，也不被任何结构性质约束。
-/

namespace MUFPF.KoenigsScaleBi

open Polynomial
open MUFPF.KoenigsComp
open MUFPF.KoenigsPow
open MUFPF.KoenigsScale

/-- 反向标度：`t` 的第 `n` 项乘 `b^{n−1}`（`sScale` 的逆）。-/
noncomputable def sUnscale (t : ℕ → ℝ) (b : ℝ) : ℕ → ℝ := fun n => t n * b ^ (n - 1)

/-- `sUnscale` 在 `n + 1` 处的显式形式。-/
theorem sUnscale_succ (t : ℕ → ℝ) (b : ℝ) (k : ℕ) :
    sUnscale t b (k + 1) = t (k + 1) * b ^ k := by
  simp [sUnscale]

/-- `sScale` 与 `sUnscale` 互逆（先反后正）。-/
theorem sScale_sUnscale (t : ℕ → ℝ) (b : ℝ) (hb : b ≠ 0) :
    sScale (sUnscale t b) b = t := by
  funext n
  have hb' : b ^ (n - 1) ≠ 0 := pow_ne_zero (n - 1) hb
  simp only [sScale, sUnscale]
  field_simp

/-- `sScale` 与 `sUnscale` 互逆（先正后反）。-/
theorem sUnscale_sScale (s : ℕ → ℝ) (b : ℝ) (hb : b ≠ 0) :
    sUnscale (sScale s b) b = s := by
  funext n
  have hb' : b ^ (n - 1) ≠ 0 := pow_ne_zero (n - 1) hb
  simp only [sScale, sUnscale]
  field_simp

/-- 逐项反标度齐次性：`(t_{k+1}·b^k)·(b^{N−k}·X) = (t_{k+1}·X)·b^N`（`k ≤ N`）。-/
theorem term_unscale (t : ℕ → ℝ) (N k : ℕ) (b X : ℝ) (hk : k ≤ N) :
    (t (k + 1) * b ^ k) * (b ^ (N - k) * X) = (t (k + 1) * X) * b ^ N := by
  have hp : b ^ k * b ^ (N - k) = b ^ N := pow_mul_pow_sub' b hk
  have step1 : b ^ k * (b ^ (N - k) * X) = b ^ N * X := by
    rw [← mul_assoc, hp]
  calc (t (k + 1) * b ^ k) * (b ^ (N - k) * X)
      = t (k + 1) * (b ^ k * (b ^ (N - k) * X)) := by rw [mul_assoc]
    _ = t (k + 1) * (b ^ N * X) := by rw [step1]
    _ = (t (k + 1) * X) * b ^ N := by rw [mul_comm (b ^ N) X, mul_assoc]

/-- 求和级反标度齐次性。主结论（与 §273 `Rsum_scale` 互为反向）。-/
theorem Rsum_unscale (t : ℕ → ℝ) (N : ℕ) (a b : ℝ) (_hb : b ≠ 0) :
    Rsum (sUnscale t b) N a b = Rsum t N a 1 * b ^ N := by
  unfold Rsum
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl ?_
  intro k hk
  have hklt : k < N := by simpa using hk
  by_cases hc : N ≤ 2 * k + 1
  · simp only [hc, ite_true, one_pow, one_mul]
    rw [sUnscale_succ]
    conv_lhs => enter [2]; rw [mul_assoc]
    exact term_unscale t N k b _ (by omega)
  · simp [hc]

/-- 方程级反向：`t` 在 `(a,1)` 下可解 ⟹ `sUnscale t b` 在 `(a,b)` 下可解。-/
theorem step_solvable_unscale (t : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hb : b ≠ 0)
    (h : t (N + 1) * (a ^ (N + 1) - a) = -Rsum t N a 1) :
    sUnscale t b (N + 1) * (a ^ (N + 1) - a) = -Rsum (sUnscale t b) N a b := by
  calc sUnscale t b (N + 1) * (a ^ (N + 1) - a)
      = (t (N + 1) * b ^ N) * (a ^ (N + 1) - a) := by rw [sUnscale_succ]
    _ = (t (N + 1) * (a ^ (N + 1) - a)) * b ^ N := by ring
    _ = (-Rsum t N a 1) * b ^ N := by rw [h]
    _ = -Rsum (sUnscale t b) N a b := by rw [Rsum_unscale t N a b hb]; ring

/-- 判词：`b` 方向的分离是双向同构（`b ≠ 0`）。-/
theorem koenigs_scale_bi_verdict (s t : ℕ → ℝ) (N : ℕ) (a b : ℝ) (hb : b ≠ 0) :
    (Rsum (sScale s b) N a 1 = Rsum s N a b / b ^ N)
      ∧ (Rsum (sUnscale t b) N a b = Rsum t N a 1 * b ^ N)
      ∧ (sScale (sUnscale t b) b = t)
      ∧ (sUnscale (sScale s b) b = s) := by
  refine ⟨Rsum_scale s N a b hb, Rsum_unscale t N a b hb,
    sScale_sUnscale t b hb, sUnscale_sScale s b hb⟩

end MUFPF.KoenigsScaleBi
