/-
  MUFPF · 第 332 批：Koenigs 系数闭式的通分形式（s_n · cDen a n 是多项式）

  承接 `KoenigsDenom.lean`（第 327 批，cDen 的递推与零点判定）与
  `KoenigsRecursion.lean`（第 267 批，s₂、s₃ 的分数闭式）。

  本批把 s₂、s₃、s₄ 的分数闭式放到 **cDen 通分口径**下机检：

    s₂ · cDen a 2 = −b
    s₃ · cDen a 3 = 2 a b²
    s₄ · cDen a 4 = −a b³ (5a² + 1)

  右端全是 a、b 的多项式 —— 即「形式系数乘累积分母后不留有理函数残渣」，
  这是 §275.7 第 2 条（c_n · cDen 是多项式）在 n ≤ 4 的机检实现。

  另给出两阶递推一致性（闭式确实满足逐阶方程）与四阶系数的非零性：
  在实数域上 s₄ 只在 a = 0 或 b = 0 处退化（5a² + 1 无实根）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenom

namespace MUFPF.KoenigsFourth

open MUFPF.KoenigsDenom

/-- 二阶形式系数的分数闭式（§267）。 -/
noncomputable def s2Closed (a b : ℝ) : ℝ := -b / (a ^ 2 - a)

/-- 三阶形式系数的分数闭式（§267）。 -/
noncomputable def s3Closed (a b : ℝ) : ℝ := 2 * a * b ^ 2 / ((a ^ 2 - a) * (a ^ 3 - a))

/-- 四阶形式系数的分数闭式（第 332 批 sympy 求得）。 -/
noncomputable def s4Closed (a b : ℝ) : ℝ := -a * b ^ 3 * (5 * a ^ 2 + 1) / cDen a 4

/-- 累积分母的三阶展开。 -/
theorem cDen_three_eq (a : ℝ) : cDen a 3 = (a ^ 3 - a) * cDen a 2 := by
  have h := cDen_succ a (n := 2) (by norm_num)
  simpa using h

/-- 累积分母的四阶展开。 -/
theorem cDen_four_eq (a : ℝ) : cDen a 4 = (a ^ 4 - a) * cDen a 3 := by
  have h := cDen_succ a (n := 3) (by norm_num)
  simpa using h

/-- 第 2 阶：通分后为常数项多项式（`s₂ · cDen = −b`）。 -/
theorem s2_denom (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) :
    s2Closed a b * cDen a 2 = -b := by
  unfold s2Closed
  rw [cDen_two]
  have hden : a ^ 2 - a ≠ 0 := by
    have he : a ^ 2 - a = a * (a - 1) := by ring
    rw [he]
    exact mul_ne_zero ha (sub_ne_zero.mpr h1)
  field_simp

/-- 第 3 阶：通分后为 `2 a b²`。 -/
theorem s3_denom (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (h2 : a ^ 2 - 1 ≠ 0) :
    s3Closed a b * cDen a 3 = 2 * a * b ^ 2 := by
  unfold s3Closed
  rw [cDen_three_eq, cDen_two]
  field_simp

/-- 第 4 阶：通分后为 `−a b³ (5a² + 1)`。 -/
theorem s4_denom (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (h2 : a ^ 2 - 1 ≠ 0)
    (h3 : a ^ 3 - 1 ≠ 0) :
    s4Closed a b * cDen a 4 = -a * b ^ 3 * (5 * a ^ 2 + 1) := by
  unfold s4Closed
  rw [cDen_four_eq, cDen_three_eq, cDen_two]
  field_simp

/-- 三阶闭式满足逐阶方程：`s₃ (a³ − a) = −2 s₂ a b`。 -/
theorem s3_recur (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (h2 : a ^ 2 - 1 ≠ 0) :
    s3Closed a b * (a ^ 3 - a) = -(2 * (s2Closed a b * (a * b))) := by
  unfold s3Closed s2Closed
  field_simp

/-- 四阶闭式满足逐阶方程：`s₄ (a⁴ − a) = −(s₂ b² + 3 s₃ a² b)`。 -/
theorem s4_recur (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (h2 : a ^ 2 - 1 ≠ 0)
    (h3 : a ^ 3 - 1 ≠ 0) :
    s4Closed a b * (a ^ 4 - a) = -(s2Closed a b * b ^ 2 + s3Closed a b * (3 * a ^ 2 * b)) := by
  unfold s4Closed s3Closed s2Closed
  rw [cDen_four_eq, cDen_three_eq, cDen_two]
  field_simp
  ring

/-- 实数域上 `5a² + 1` 恒正，故四阶系数的分子只在 `a = 0` 或 `b = 0` 处为零。 -/
theorem five_sq_add_one_ne_zero (a : ℝ) : 5 * a ^ 2 + 1 ≠ 0 := by
  have h : 0 ≤ 5 * a ^ 2 := by positivity
  intro hz
  nlinarith

/-- 四阶系数的零点刻画：分子为零或累积分母为零。 -/
theorem s4Closed_eq_zero_iff (a b : ℝ) :
    s4Closed a b = 0 ↔ (-a * b ^ 3 * (5 * a ^ 2 + 1) = 0 ∨ cDen a 4 = 0) := by
  unfold s4Closed
  exact div_eq_zero_iff

/-- 四阶系数在分子与累积分母都非零时非零（实数域）。 -/
theorem s4Closed_ne_zero (a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0) (hc : cDen a 4 ≠ 0) :
    s4Closed a b ≠ 0 := by
  have hn : -a * b ^ 3 * (5 * a ^ 2 + 1) ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (neg_ne_zero.mpr ha) ?_) (five_sq_add_one_ne_zero a)
    exact pow_ne_zero 3 hb
  intro hzero
  rcases (s4Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hn h
  · exact hc h

/-- 三阶系数的零点刻画。 -/
theorem s3Closed_eq_zero_iff (a b : ℝ) :
    s3Closed a b = 0 ↔ (2 * a * b ^ 2 = 0 ∨ (a ^ 2 - a) * (a ^ 3 - a) = 0) := by
  unfold s3Closed
  exact div_eq_zero_iff

/-- 三阶系数在分子与分母都非零时非零。 -/
theorem s3Closed_ne_zero (a b : ℝ) (ha : a ≠ 0) (hb : b ≠ 0)
    (hc : (a ^ 2 - a) * (a ^ 3 - a) ≠ 0) :
    s3Closed a b ≠ 0 := by
  have hnum : 2 * a * b ^ 2 ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (by norm_num) ha) ?_
    exact pow_ne_zero 2 hb
  intro hzero
  rcases (s3Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hnum h
  · exact hc h

/-- 数值见证：`a = 2, b = 1` 时 `s₂ = −1/2`（与 §267 一致）。 -/
theorem witness_s2 : s2Closed 2 1 = -(1 / 2) := by
  unfold s2Closed
  norm_num

/-- 数值见证：`a = 2, b = 1` 时 `s₃ = 1/3`（与可积档 `σ = log(1+x)` 的 `(−1)^{n+1}/n` 对齐）。 -/
theorem witness_s3 : s3Closed 2 1 = 1 / 3 := by
  unfold s3Closed
  norm_num

/-- 数值见证：`a = 2, b = 1` 时 `s₄ = −1/4`（`−42/168`）。 -/
theorem witness_s4 : s4Closed 2 1 = -(1 / 4) := by
  unfold s4Closed cDen
  norm_num

/-- 本批结论汇总。 -/
theorem koenigs_fourth_verdict :
    (s2Closed 2 1 * cDen 2 2 = -1) ∧
    (s3Closed 2 1 * cDen 2 3 = 4) ∧
    (s4Closed 2 1 * cDen 2 4 = -42) ∧
    (cDen 2 4 = 168) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold s2Closed cDen
    norm_num
  · unfold s3Closed cDen
    norm_num
  · unfold s4Closed cDen
    norm_num
  · unfold cDen
    norm_num

end MUFPF.KoenigsFourth
