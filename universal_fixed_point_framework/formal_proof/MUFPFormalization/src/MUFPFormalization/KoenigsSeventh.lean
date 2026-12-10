/-
  MUFPF · 第 336 批：七阶系数闭式与通分形式（第一次越过 `n ≤ 6`）

  §332／§333 把「`s_n · cDen a n` 是多项式」推到 n ≤ 6；本批推到七阶：

    s₇ · cDen a 7 = 4 a⁴ b⁶ (33a¹¹ + 12a⁹ + 27a⁸ + 37a⁷ + 30a⁶ + 8a⁵ + 12a⁴ + 15a³ + 5a² + 1)

  两条与 §333 相同的结构支点在 n = 7 上继续成立：
  乘上前置 `4 a⁴` 后总次数 `4 + 11 = 15 = C(6,2)`、首项系数 `4 × 33 = 132 = C₆`（Catalan 数）。

  另给：七阶递推一致性（闭式确为逐阶方程的真解，不是事后拟合）、零点刻画、
  以及 `a ≥ 0` 档的非零性（分子十项系数全正、常数项 1，故 `P₇ ≥ 1`）。

  诚实标价：本批仍只覆盖一个阶；`P_n(a)` 的通项仍未给，「逐阶一模块」的代价
  在 `n = 7` 上第一次显形（分子从 7 次升到 11 次、项数从 7 升到 10）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifth
import MUFPFormalization.KoenigsZeroSet

namespace MUFPF.KoenigsSeventh

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth MUFPF.KoenigsZeroSet

/-- 第七阶系数分子的 `a` 部分（第 336 批 sympy 求得）。 -/
def p7Poly (a : ℝ) : ℝ :=
  33 * a ^ 11 + 12 * a ^ 9 + 27 * a ^ 8 + 37 * a ^ 7 + 30 * a ^ 6
    + 8 * a ^ 5 + 12 * a ^ 4 + 15 * a ^ 3 + 5 * a ^ 2 + 1

/-- 累积分母的七阶展开。 -/
theorem cDen_seven_eq (a : ℝ) : cDen a 7 = (a ^ 7 - a) * cDen a 6 := by
  have h := cDen_succ a (n := 6) (by norm_num)
  simpa using h

/-- 七阶形式系数的分数闭式（第 336 批 sympy 求得）。 -/
noncomputable def s7Closed (a b : ℝ) : ℝ :=
  4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7

/-- 第 7 阶：通分后为 `4 a⁴ b⁶ P₇(a)`。 -/
theorem s7_denom (a b : ℝ) (hc : cDen a 7 ≠ 0) :
    s7Closed a b * cDen a 7 = 4 * a ^ 4 * b ^ 6 * p7Poly a := by
  unfold s7Closed
  field_simp

/-- `P₇` 在 `a ≥ 0` 上恒正（十项系数全正、常数项 1，故 `P₇ ≥ 1`）。 -/
theorem p7Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p7Poly a := by
  unfold p7Poly
  have h2 : (0 : ℝ) ≤ a ^ 2 := pow_nonneg ha 2
  have h3 : (0 : ℝ) ≤ a ^ 3 := pow_nonneg ha 3
  have h4 : (0 : ℝ) ≤ a ^ 4 := pow_nonneg ha 4
  have h5 : (0 : ℝ) ≤ a ^ 5 := pow_nonneg ha 5
  have h6 : (0 : ℝ) ≤ a ^ 6 := pow_nonneg ha 6
  have h7 : (0 : ℝ) ≤ a ^ 7 := pow_nonneg ha 7
  have h8 : (0 : ℝ) ≤ a ^ 8 := pow_nonneg ha 8
  have h9 : (0 : ℝ) ≤ a ^ 9 := pow_nonneg ha 9
  have h11 : (0 : ℝ) ≤ a ^ 11 := pow_nonneg ha 11
  nlinarith [h2, h3, h4, h5, h6, h7, h8, h9, h11]

/-- 七阶闭式满足逐阶方程：
`s₇ (a⁷ − a) = −(4 s₄ a b³ + 10 s₅ a³ b² + 6 s₆ a⁵ b)`。 -/
theorem s7_recur (a b : ℝ) (ha : a ≠ 0)
    (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0) (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) :
    s7Closed a b * (a ^ 7 - a) =
      -(s4Closed a b * (4 * a * b ^ 3) + s5Closed a b * (10 * a ^ 3 * b ^ 2) +
        s6Closed a b * (6 * a ^ 5 * b)) := by
  have h7d : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  have h5d : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  have h4e : s4Closed a b = -a * b ^ 3 * (5 * a ^ 2 + 1) / cDen a 4 := rfl
  rw [h7d, h6d, h5d, h4e]
  rw [show cDen a 7 = (a ^ 7 - a) * cDen a 6 from by
        have := cDen_succ a (n := 6) (by norm_num); simpa using this,
      show cDen a 6 = (a ^ 6 - a) * cDen a 5 from by
        have := cDen_succ a (n := 5) (by norm_num); simpa using this,
      show cDen a 5 = (a ^ 5 - a) * cDen a 4 from by
        have := cDen_succ a (n := 4) (by norm_num); simpa using this,
      show cDen a 4 = (a ^ 4 - a) * cDen a 3 from by
        have := cDen_succ a (n := 3) (by norm_num); simpa using this,
      show cDen a 3 = (a ^ 3 - a) * cDen a 2 from by
        have := cDen_succ a (n := 2) (by norm_num); simpa using this,
      show cDen a 2 = a * (a - 1) from cDen_two a]
  have hne : (1 - a - a ^ 2 + a ^ 3 : ℝ) ≠ 0 := by
    have h1 : a ≠ 1 := by
      intro h
      exact h4 (by rw [h]; norm_num)
    have hm : a ≠ -1 := by
      intro h
      exact h4 (by rw [h]; norm_num)
    have hfac : (1 - a - a ^ 2 + a ^ 3 : ℝ) = (a - 1) * (a ^ 2 - 1) := by ring
    rw [hfac]
    refine mul_ne_zero (sub_ne_zero.mpr h1) ?_
    have hfac2 : a ^ 2 - 1 = (a - 1) * (a + 1) := by ring
    rw [hfac2]
    refine mul_ne_zero (sub_ne_zero.mpr h1) ?_
    have hfac3 : a + 1 = a - (-1) := by ring
    rw [hfac3]
    exact sub_ne_zero.mpr hm
  field_simp
  unfold p7Poly
  ring_nf

/-- 七阶系数的零点刻画（未化简的析取形）。 -/
theorem s7Closed_eq_zero_iff (a b : ℝ) :
    s7Closed a b = 0 ↔ (4 * a ^ 4 * b ^ 6 * p7Poly a = 0 ∨ cDen a 7 = 0) := by
  unfold s7Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档七阶系数非零（`cDen a 7 ≠ 0` 排除 `a = 0`）。 -/
theorem s7Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 7 ≠ 0) : s7Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 7 (by norm_num))
  have hp : 0 < p7Poly a := p7Poly_pos_of_nonneg a ha
  have hprod : 4 * a ^ 4 * b ^ 6 * p7Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (4 : ℝ) ≠ 0) (pow_ne_zero 4 ha0))
        (pow_ne_zero 6 hb))
      (ne_of_gt hp)
  intro hz
  have h := s7_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `132 a¹⁵`，总次数 `15 = C(6,2)`、首项系数 `132 = C₆`。 -/
theorem s7_lead_coeff (a : ℝ) :
    4 * a ^ 4 * p7Poly a =
      132 * a ^ 15 + 48 * a ^ 13 + 108 * a ^ 12 + 148 * a ^ 11 + 120 * a ^ 10
        + 32 * a ^ 9 + 48 * a ^ 8 + 60 * a ^ 7 + 20 * a ^ 6 + 4 * a ^ 4 := by
  unfold p7Poly
  ring

/-- `cDen 2 7 = 39372480`（`64 × 1 × 3 × 7 × 15 × 31 × 63`）。 -/
theorem cDen_two_seven : cDen (2 : ℝ) 7 = 39372480 := by
  rw [cDen_seven_eq, cDen_six_eq, cDen_five_eq, cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₇ = 1/7`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s7 : s7Closed 2 1 = 1 / 7 := by
  unfold s7Closed p7Poly
  rw [cDen_two_seven]
  norm_num

/-- 打包判决。 -/
theorem koenigs_seventh_verdict :
    cDen (2 : ℝ) 7 = 39372480 ∧ s7Closed 2 1 = 1 / 7 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p7Poly a) ∧
      (∀ a b : ℝ, cDen a 7 ≠ 0 →
        s7Closed a b * cDen a 7 = 4 * a ^ 4 * b ^ 6 * p7Poly a) :=
  ⟨cDen_two_seven, witness_s7, fun a ha => p7Poly_pos_of_nonneg a ha,
    fun a b hc => s7_denom a b hc⟩

end MUFPF.KoenigsSeventh
