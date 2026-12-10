/-
  MUFPF · 第 338 批：九阶系数闭式与通分形式（抄写移交脚本的首个批次）

  §332–§334 推到 n ≤ 6，第 336 批推到七阶，第 337 批推到八阶；本批推到九阶：

    s₉ · cDen a 9 = 2 a⁷ b⁸ (715a²¹ + 286a¹⁹ + 715a¹⁸ + 1210a¹⁷ + 1595a¹⁶ + 1859a¹⁵
                        + 1595a¹⁴ + 1379a¹³ + 1879a¹² + 2249a¹¹ + 1845a¹⁰ + 1521a⁹
                        + 907a⁸ + 699a⁷ + 765a⁶ + 475a⁵ + 284a⁴ + 77a³ + 60a² + 30a + 15)

  分子 **21 项**、最高次 21，首项 `2 × 715 = 1430 = C₈`（Catalan 数 `C_{n−1}` 在 `n = 5..9` 连续成立）。
  `P₉(0) = 15`、`P₉(−1) = −840`，故负支在 `(−1, 0)` 内仍必有根（唯一性与区间未机检）。

  本批的执行方式与 §285.8 第 3 条的排期判据一致：**多项式项串由 sympy 生成 Lean 文本落盘，
  不再手抄**。判据是「手抄是否为零错误源」——生成后单文件检查是否一次通过。

  诚实标价：本批仍只覆盖一个阶；`P_n(a)` 的通项仍未给；`cDen` 的「最小」性仍未证；
  `s9_recur` 的前提未逐条最小化；复域未覆盖。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifth
import MUFPFormalization.KoenigsEighth

namespace MUFPF.KoenigsNinth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth

/-- 第九阶系数分子的 `a` 部分（第 338 批由 sympy 生成的 Lean 文本，二十一项）。 -/
def p9Poly (a : ℝ) : ℝ :=
  715 * a ^ 21 + 286 * a ^ 19 + 715 * a ^ 18 + 1210 * a ^ 17 + 
    1595 * a ^ 16 + 1859 * a ^ 15 + 1595 * a ^ 14 + 1379 * a ^ 13 + 
    1879 * a ^ 12 + 2249 * a ^ 11 + 1845 * a ^ 10 + 1521 * a ^ 9 + 
    907 * a ^ 8 + 699 * a ^ 7 + 765 * a ^ 6 + 475 * a ^ 5 + 
    284 * a ^ 4 + 77 * a ^ 3 + 60 * a ^ 2 + 30 * a + 
    15
/-- 累积分母的九阶展开。 -/
theorem cDen_nine_eq (a : ℝ) : cDen a 9 = (a ^ 9 - a) * cDen a 8 := by
  have h := cDen_succ a (n := 8) (by norm_num)
  simpa using h

/-- 九阶形式系数的分数闭式（第 338 批 sympy 求得）。 -/
noncomputable def s9Closed (a b : ℝ) : ℝ :=
  2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9

/-- 第 9 阶：通分后为 `2 a⁷ b⁸ P₉(a)`。 -/
theorem s9_denom (a b : ℝ) (hc : cDen a 9 ≠ 0) :
    s9Closed a b * cDen a 9 = 2 * a ^ 7 * b ^ 8 * p9Poly a := by
  unfold s9Closed
  field_simp

/-- `P₉` 在 `a ≥ 0` 上恒正（二十一项系数全正、常数项 15，故 `P₉ ≥ 15`）。 -/
theorem p9Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p9Poly a := by
  unfold p9Poly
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
  have h16 : (0 : ℝ) ≤ a ^ 16 := pow_nonneg ha 16
  have h17 : (0 : ℝ) ≤ a ^ 17 := pow_nonneg ha 17
  have h18 : (0 : ℝ) ≤ a ^ 18 := pow_nonneg ha 18
  have h19 : (0 : ℝ) ≤ a ^ 19 := pow_nonneg ha 19
  have h21 : (0 : ℝ) ≤ a ^ 21 := pow_nonneg ha 21
  nlinarith [ha, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15, h16,
    h17, h18, h19, h21]

/-- 九阶闭式满足逐阶方程：
`s₉ (a⁹ − a) = −(5 s₅ a b⁴ + 20 s₆ a³ b³ + 21 s₇ a⁵ b² + 8 s₈ a⁷ b)`。 -/
theorem s9_recur (a b : ℝ) (ha : a ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0) :
    s9Closed a b * (a ^ 9 - a) =
      -(s5Closed a b * (5 * a * b ^ 4) + s6Closed a b * (20 * a ^ 3 * b ^ 3) +
        s7Closed a b * (21 * a ^ 5 * b ^ 2) + s8Closed a b * (8 * a ^ 7 * b)) := by
  have h9d : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8d : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7d : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  have h5d : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  rw [h9d, h8d, h7d, h6d, h5d]
  rw [show cDen a 9 = (a ^ 9 - a) * cDen a 8 from by
        have := cDen_succ a (n := 8) (by norm_num); simpa using this,
      show cDen a 8 = (a ^ 8 - a) * cDen a 7 from by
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
  unfold p9Poly p8Poly p7Poly
  ring_nf

/-- 九阶系数的零点刻画（未化简的析取形）。 -/
theorem s9Closed_eq_zero_iff (a b : ℝ) :
    s9Closed a b = 0 ↔ (2 * a ^ 7 * b ^ 8 * p9Poly a = 0 ∨ cDen a 9 = 0) := by
  unfold s9Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档九阶系数非零（`cDen a 9 ≠ 0` 排除 `a = 0`）。 -/
theorem s9Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 9 ≠ 0) : s9Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 9 (by norm_num))
  have hp : 0 < p9Poly a := p9Poly_pos_of_nonneg a ha
  have hprod : 2 * a ^ 7 * b ^ 8 * p9Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (2 : ℝ) ≠ 0) (pow_ne_zero 7 ha0))
        (pow_ne_zero 8 hb))
      (ne_of_gt hp)
  intro hz
  have h := s9_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `1430 a²⁸`、总次数 `28`、首项系数 `1430 = C₈`。 -/
theorem s9_lead_coeff (a : ℝ) :
    a ^ 7 * p9Poly a =
      715 * a ^ 28 + 286 * a ^ 26 + 715 * a ^ 25 + 1210 * a ^ 24 + 
    1595 * a ^ 23 + 1859 * a ^ 22 + 1595 * a ^ 21 + 1379 * a ^ 20 + 
    1879 * a ^ 19 + 2249 * a ^ 18 + 1845 * a ^ 17 + 1521 * a ^ 16 + 
    907 * a ^ 15 + 699 * a ^ 14 + 765 * a ^ 13 + 475 * a ^ 12 + 
    284 * a ^ 11 + 77 * a ^ 10 + 60 * a ^ 9 + 30 * a ^ 8 + 
    15 * a ^ 7 := by
  unfold p9Poly
  ring

/-- `cDen 2 9 = 5100311059200`（`256 × 1 × 3 × 7 × 15 × 31 × 63 × 127 × 255`）。 -/
theorem cDen_two_nine : cDen (2 : ℝ) 9 = 5100311059200 := by
  rw [cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq, cDen_five_eq,
    cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₉ = 1/9`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s9 : s9Closed 2 1 = 1 / 9 := by
  unfold s9Closed p9Poly
  rw [cDen_two_nine]
  norm_num

/-- 打包判决。 -/
theorem koenigs_ninth_verdict :
    cDen (2 : ℝ) 9 = 5100311059200 ∧ s9Closed 2 1 = 1 / 9 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p9Poly a) ∧
      (∀ a b : ℝ, cDen a 9 ≠ 0 →
        s9Closed a b * cDen a 9 = 2 * a ^ 7 * b ^ 8 * p9Poly a) :=
  ⟨cDen_two_nine, witness_s9, fun a ha => p9Poly_pos_of_nonneg a ha,
    fun a b hc => s9_denom a b hc⟩

end MUFPF.KoenigsNinth
