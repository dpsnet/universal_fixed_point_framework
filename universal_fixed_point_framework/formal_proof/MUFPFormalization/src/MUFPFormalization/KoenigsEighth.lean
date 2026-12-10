/-
  MUFPF · 第 337 批：八阶系数闭式与通分形式（逐阶一模块代价的第二次实测）

  §332–§334 推到 n ≤ 6，第 336 批推到七阶；本批推到八阶：

    s₈ · cDen a 8 = -a⁴ b⁷ (429a¹⁷ + 165a¹⁵ + 396a¹⁴ + 621a¹³ + 705a¹² + 630a¹¹
                              + 267a¹⁰ + 531a⁹ + 495a⁸ + 415a⁷ + 162a⁶ + 89a⁵
                              + 69a⁴ + 60a³ + 5a² + 1)

  首项系数 `|−1 × 429| = 429 = C₇`（Catalan 数），在 n = 5..8 上连续成立；
  乘上前置 `a⁴` 后总次数 `4 + 17 = 21`。本批把「次数 = 二项系数」彻底排除在外
  （n = 6 已是 `3 + 10 = 13 ≠ C(5,2) = 10`），八阶的 21 也不等于 C(7,2) = 21，
  但那是巧合而非规律 —— 次数随分子最高次走，分子最高次没有闭式规律。

  另给：八阶递推一致性（闭式确为逐阶方程的真解）、零点刻画、`a ≥ 0` 档非零性
  （分子十六项系数全正、常数项 1，故 `P₈ ≥ 1`）。

  诚实标价：本批仍只覆盖一个阶；`P_n(a)` 的通项仍未给；`P₈(−1) = −840 < 0 = P₈(0)`，
  故负支在 `(−1,0)` 内仍必有根，但唯一性与区间未进 Lean。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifth
import MUFPFormalization.KoenigsSeventh

namespace MUFPF.KoenigsEighth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh

/-- 第八阶系数分子的 `a` 部分（第 337 批 sympy 求得，十六项）。 -/
def p8Poly (a : ℝ) : ℝ :=
  429 * a ^ 17 + 165 * a ^ 15 + 396 * a ^ 14 + 621 * a ^ 13 + 705 * a ^ 12
    + 630 * a ^ 11 + 267 * a ^ 10 + 531 * a ^ 9 + 495 * a ^ 8 + 415 * a ^ 7
    + 162 * a ^ 6 + 89 * a ^ 5 + 69 * a ^ 4 + 60 * a ^ 3 + 5 * a ^ 2 + 1

/-- 累积分母的八阶展开。 -/
theorem cDen_eight_eq (a : ℝ) : cDen a 8 = (a ^ 8 - a) * cDen a 7 := by
  have h := cDen_succ a (n := 7) (by norm_num)
  simpa using h

/-- 八阶形式系数的分数闭式（第 337 批 sympy 求得）。 -/
noncomputable def s8Closed (a b : ℝ) : ℝ :=
  -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8

/-- 第 8 阶：通分后为 `−a⁴ b⁷ P₈(a)`。 -/
theorem s8_denom (a b : ℝ) (hc : cDen a 8 ≠ 0) :
    s8Closed a b * cDen a 8 = -a ^ 4 * b ^ 7 * p8Poly a := by
  unfold s8Closed
  field_simp

/-- `P₈` 在 `a ≥ 0` 上恒正（十六项系数全正、常数项 1，故 `P₈ ≥ 1`）。 -/
theorem p8Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p8Poly a := by
  unfold p8Poly
  have h2 : (0 : ℝ) ≤ a ^ 2 := pow_nonneg ha 2
  have h3 : (0 : ℝ) ≤ a ^ 3 := pow_nonneg ha 3
  have h4 : (0 : ℝ) ≤ a ^ 4 := pow_nonneg ha 4
  have h5 : (0 : ℝ) ≤ a ^ 5 := pow_nonneg ha 5
  have h6 : (0 : ℝ) ≤ a ^ 6 := pow_nonneg ha 6
  have h7 : (0 : ℝ) ≤ a ^ 7 := pow_nonneg ha 7
  have h8 : (0 : ℝ) ≤ a ^ 8 := pow_nonneg ha 8
  have h9 : (0 : ℝ) ≤ a ^ 9 := pow_nonneg ha 9
  have h10 : (0 : ℝ) ≤ a ^ 10 := pow_nonneg ha 10
  have h11 : (0 : ℝ) ≤ a ^ 11 := pow_nonneg ha 11
  have h12 : (0 : ℝ) ≤ a ^ 12 := pow_nonneg ha 12
  have h13 : (0 : ℝ) ≤ a ^ 13 := pow_nonneg ha 13
  have h14 : (0 : ℝ) ≤ a ^ 14 := pow_nonneg ha 14
  have h15 : (0 : ℝ) ≤ a ^ 15 := pow_nonneg ha 15
  have h17 : (0 : ℝ) ≤ a ^ 17 := pow_nonneg ha 17
  nlinarith [h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15, h17]

/-- 八阶闭式满足逐阶方程：
`s₈ (a⁸ − a) = −(s₄ b⁴ + 10 s₅ a² b³ + 15 s₆ a⁴ b² + 7 s₇ a⁶ b)`。 -/
theorem s8_recur (a b : ℝ) (ha : a ≠ 0)
    (h4 : a ^ 4 - 1 ≠ 0) (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) :
    s8Closed a b * (a ^ 8 - a) =
      -(s4Closed a b * (b ^ 4) + s5Closed a b * (10 * a ^ 2 * b ^ 3) +
        s6Closed a b * (15 * a ^ 4 * b ^ 2) + s7Closed a b * (7 * a ^ 6 * b)) := by
  have h8d : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7d : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  have h5d : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  have h4e : s4Closed a b = -a * b ^ 3 * (5 * a ^ 2 + 1) / cDen a 4 := rfl
  rw [h8d, h7d, h6d, h5d, h4e]
  rw [show cDen a 8 = (a ^ 8 - a) * cDen a 7 from by
        have := cDen_succ a (n := 7) (by norm_num); simpa using this,
      show cDen a 7 = (a ^ 7 - a) * cDen a 6 from by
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
  field_simp
  unfold p8Poly p7Poly
  ring_nf

/-- 八阶系数的零点刻画（未化简的析取形）。 -/
theorem s8Closed_eq_zero_iff (a b : ℝ) :
    s8Closed a b = 0 ↔ (-a ^ 4 * b ^ 7 * p8Poly a = 0 ∨ cDen a 8 = 0) := by
  unfold s8Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档八阶系数非零（`cDen a 8 ≠ 0` 排除 `a = 0`）。 -/
theorem s8Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 8 ≠ 0) : s8Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 8 (by norm_num))
  have hp : 0 < p8Poly a := p8Poly_pos_of_nonneg a ha
  have hprod : -a ^ 4 * b ^ 7 * p8Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (neg_ne_zero.mpr (pow_ne_zero 4 ha0)) (pow_ne_zero 7 hb))
      (ne_of_gt hp)
  intro hz
  have h := s8_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `429 a²¹`、总次数 `21`、首项系数 `429 = C₇`。 -/
theorem s8_lead_coeff (a : ℝ) :
    a ^ 4 * p8Poly a =
      429 * a ^ 21 + 165 * a ^ 19 + 396 * a ^ 18 + 621 * a ^ 17 + 705 * a ^ 16
        + 630 * a ^ 15 + 267 * a ^ 14 + 531 * a ^ 13 + 495 * a ^ 12 + 415 * a ^ 11
        + 162 * a ^ 10 + 89 * a ^ 9 + 69 * a ^ 8 + 60 * a ^ 7 + 5 * a ^ 6 + a ^ 4 := by
  unfold p8Poly
  ring

/-- `cDen 2 8 = 10000609920`（`128 × 1 × 3 × 7 × 15 × 31 × 63 × 127`）。 -/
theorem cDen_two_eight : cDen (2 : ℝ) 8 = 10000609920 := by
  rw [cDen_eight_eq, cDen_seven_eq, cDen_six_eq, cDen_five_eq, cDen_four_eq,
    cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₈ = −1/8`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s8 : s8Closed 2 1 = -(1 / 8) := by
  unfold s8Closed p8Poly
  rw [cDen_two_eight]
  norm_num

/-- 打包判决。 -/
theorem koenigs_eighth_verdict :
    cDen (2 : ℝ) 8 = 10000609920 ∧ s8Closed 2 1 = -(1 / 8) ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p8Poly a) ∧
      (∀ a b : ℝ, cDen a 8 ≠ 0 →
        s8Closed a b * cDen a 8 = -a ^ 4 * b ^ 7 * p8Poly a) :=
  ⟨cDen_two_eight, witness_s8, fun a ha => p8Poly_pos_of_nonneg a ha,
    fun a b hc => s8_denom a b hc⟩

end MUFPF.KoenigsEighth
