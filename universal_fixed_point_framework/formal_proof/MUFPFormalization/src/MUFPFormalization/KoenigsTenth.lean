/-
  MUFPF · 第 342 批：十阶系数闭式（P10 首次成形，`n ≥ 10` 边界打开）

  §332–§334 推到 n ≤ 6，第 336 批七阶，第 337 批八阶，第 338 批九阶；本批推到十阶：

    s₁₀ · cDen a 10 = −2 a⁷ b⁹ (2431a²⁹ + 1001a²⁷ + 2574a²⁶ + … + 17a + 3)

  分子 **29 项**、最高次 29（缺 `a²⁸` 一项）、常数项 `3`；带前置 `−2` 后首项系数
  `−2 × 2431 = −4862 = −C₉`（Catalan `|C_{n−1}|` 在 `n = 5..10` **连续六阶**成立）。
  `P10(0) = 3`、`P10(−1) = −7560`、`P10(1) = 181440`，故负支在 `(−1, 0)` 内必有根。

  本批的闭式不是手推的：`s₂..s₉` 先在 Python 里按 Lean 机检的残余方程 `coeff_residual_general`
  独立重建一遍（用 sympy 展开 `φ^k` 取系数，不引用闭式），**八阶全部与 Lean 已入库的
  `s2..s9` 通分形式逐项相等**，才继续推进到 `s₁₀`；随后做 6 组随机精确有理残差检查。
  这是「先证伪再证明」在本链上的第一次完整执行记录（§290.4）。

  诚实标价：仍只覆盖一个阶；`P_n(a)` 的通项仍未给（`P₁₀` 只缺 `a²⁸`，缺项规律仍无）；
  `cDen` 的「最小」性仍未证；`s10_recur` 的前提未逐条最小化；复域未覆盖；负支零点未谈。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsNinth

namespace MUFPF.KoenigsTenth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth

/-- 第十阶系数分子的 `a` 部分（第 342 批由 sympy 生成的 Lean 文本，二十九项）。 -/
def p10Poly (a : ℝ) : ℝ :=
  2431 * a ^ 29 + 1001 * a ^ 27 + 2574 * a ^ 26 + 4576 * a ^ 25 +
  6578 * a ^ 24 + 8734 * a ^ 23 + 9438 * a ^ 22 + 10131 * a ^ 21 +
  9801 * a ^ 20 + 14531 * a ^ 19 + 15895 * a ^ 18 + 16709 * a ^ 17 +
  14168 * a ^ 16 + 12628 * a ^ 15 + 10582 * a ^ 14 + 10002 * a ^ 13 +
  9442 * a ^ 12 + 7899 * a ^ 11 + 5066 * a ^ 10 + 3547 * a ^ 9 +
  1904 * a ^ 8 + 1660 * a ^ 7 + 1220 * a ^ 6 + 557 * a ^ 5 +
  224 * a ^ 4 + 77 * a ^ 3 + 45 * a ^ 2 + 17 * a +
  3

/-- 累积分母的十阶展开。 -/
theorem cDen_ten_eq (a : ℝ) : cDen a 10 = (a ^ 10 - a) * cDen a 9 := by
  have h := cDen_succ a (n := 9) (by norm_num)
  simpa using h

/-- 十阶形式系数的分数闭式（第 342 批 sympy 求得，经 n ≤ 9 全档交叉验证）。 -/
noncomputable def s10Closed (a b : ℝ) : ℝ :=
  -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10

/-- 第 10 阶：通分后为 `−2 a⁷ b⁹ P10(a)`。 -/
theorem s10_denom (a b : ℝ) (hc : cDen a 10 ≠ 0) :
    s10Closed a b * cDen a 10 = -2 * a ^ 7 * b ^ 9 * p10Poly a := by
  unfold s10Closed
  field_simp

/-- `P10` 在 `a ≥ 0` 上恒正（二十九项系数全正、常数项 3，故 `P10 ≥ 3`）。 -/
theorem p10Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p10Poly a := by
  unfold p10Poly
  positivity

/-- 十阶闭式满足逐阶方程：
`s₁₀ (a¹⁰ − a) = −(s₅ b⁵ + 15 s₆ a² b⁴ + 35 s₇ a⁴ b³ + 28 s₈ a⁶ b² + 9 s₉ a⁸ b)`。 -/
theorem s10_recur (a b : ℝ) (ha : a ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0)
    (h9 : a ^ 9 - 1 ≠ 0) :
    s10Closed a b * (a ^ 10 - a) =
      -(s5Closed a b * (1 * b ^ 5) + s6Closed a b * (15 * a ^ 2 * b ^ 4) +
        s7Closed a b * (35 * a ^ 4 * b ^ 3) + s8Closed a b * (28 * a ^ 6 * b ^ 2) +
        s9Closed a b * (9 * a ^ 8 * b)) := by
  have hAd : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9d : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8d : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7d : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  have h5d : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  rw [hAd, h9d, h8d, h7d, h6d, h5d]
  rw [show cDen a 10 = (a ^ 10 - a) * cDen a 9 from by
        have := cDen_succ a (n := 9) (by norm_num); simpa using this,
      show cDen a 9 = (a ^ 9 - a) * cDen a 8 from by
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
  unfold p10Poly p9Poly p8Poly p7Poly
  ring_nf

/-- 十阶系数的零点刻画（未化简的析取形）。 -/
theorem s10Closed_eq_zero_iff (a b : ℝ) :
    s10Closed a b = 0 ↔ (-2 * a ^ 7 * b ^ 9 * p10Poly a = 0 ∨ cDen a 10 = 0) := by
  unfold s10Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档十阶系数非零（`cDen a 10 ≠ 0` 排除 `a = 0`）。 -/
theorem s10Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 10 ≠ 0) : s10Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 10 (by norm_num))
  have hp : 0 < p10Poly a := p10Poly_pos_of_nonneg a ha
  have hprod : -2 * a ^ 7 * b ^ 9 * p10Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (-2 : ℝ) ≠ 0) (pow_ne_zero 7 ha0))
        (pow_ne_zero 9 hb))
      (ne_of_gt hp)
  intro hz
  have h := s10_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `2431 a³⁶`、总次数 `36`；带前置 `−2` 时首项系数 `−4862 = −C₉`。 -/
theorem s10_lead_coeff (a : ℝ) :
    a ^ 7 * p10Poly a =
  2431 * a ^ 36 + 1001 * a ^ 34 + 2574 * a ^ 33 + 4576 * a ^ 32 +
  6578 * a ^ 31 + 8734 * a ^ 30 + 9438 * a ^ 29 + 10131 * a ^ 28 +
  9801 * a ^ 27 + 14531 * a ^ 26 + 15895 * a ^ 25 + 16709 * a ^ 24 +
  14168 * a ^ 23 + 12628 * a ^ 22 + 10582 * a ^ 21 + 10002 * a ^ 20 +
  9442 * a ^ 19 + 7899 * a ^ 18 + 5066 * a ^ 17 + 3547 * a ^ 16 +
  1904 * a ^ 15 + 1660 * a ^ 14 + 1220 * a ^ 13 + 557 * a ^ 12 +
  224 * a ^ 11 + 77 * a ^ 10 + 45 * a ^ 9 + 17 * a ^ 8 +
  3 * a ^ 7
    := by
  unfold p10Poly
  ring

/-- `cDen 2 10 = 5212517902502400`（`512 × 1 × 3 × 7 × 15 × 31 × 63 × 127 × 255 × 511`）。 -/
theorem cDen_two_ten : cDen (2 : ℝ) 10 = 5212517902502400 := by
  rw [cDen_ten_eq, cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq, cDen_five_eq,
    cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₀ = −1/10`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s10 : s10Closed 2 1 = -1 / 10 := by
  unfold s10Closed p10Poly
  rw [cDen_two_ten]
  norm_num

/-- 打包判决。 -/
theorem koenigs_tenth_verdict :
    cDen (2 : ℝ) 10 = 5212517902502400 ∧ s10Closed 2 1 = -1 / 10 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p10Poly a) ∧
      (∀ a b : ℝ, cDen a 10 ≠ 0 →
        s10Closed a b * cDen a 10 = -2 * a ^ 7 * b ^ 9 * p10Poly a) :=
  ⟨cDen_two_ten, witness_s10, fun a ha => p10Poly_pos_of_nonneg a ha,
    fun a b hc => s10_denom a b hc⟩

end MUFPF.KoenigsTenth
