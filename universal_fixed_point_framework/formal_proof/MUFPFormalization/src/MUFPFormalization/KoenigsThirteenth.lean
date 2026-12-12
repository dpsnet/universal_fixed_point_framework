/-
  MUFPF · 第 348 批：十三阶系数闭式（P13 成形，`n = 13` 入链）

  接第 347 批（`cDen` 冗余定位：`cDen a n = a^{n−1} · unitPart a n`）。本批：

    s₁₃ · cDen a 13 = 4 a¹⁰ b¹² P₁₃(a)

  分子 **56 项**、最高次 56（只缺 `a^55` 一项，即「只缺 `a^{d−1}`」第**九**个连续阶）、常数项 `7`；
  `P₁₃(1) = 119750400`，带前置 `4` 时 `= 12! = 479001600`（阶乘族 `n = 2..13` **十二档全中**）；
  `P₁₃(−1) = 166320`（正号，与 `n = 11/12` 同向）；首项系数 `52003 = C₁₂/4`，带前置时 `4 · 52003 = 208012 = C₁₂`
  （Catalan 族 `n = 5..13` **连续九阶**）。`cDen 2 13 = 357589640830644602924544000`（`= cDen 2 12 × 8190`，
  `8190 = 2¹³ − 2`）；`s₁₃(2, 1) = 1/13`（`(−1)^{n+1}/n` 族一致）。

  前置幂序推进（本批的第一条新数据，**不是**公式）：
  `p(2..13) = 0,1,1,3,3,4,4,7,7,8,8,10` ——增量在奇数阶为 `1,2,1,3,1,2`、在偶数阶恒 `0`；
  `p(13) = 10`（`n = 11/12` 都是 `8`，故 12→13 跳 2）。于是约简分母 `a^{n−1−p(n)} · unitPart a n`：
  `n = 13 → a² Q₁₃`，次数账 `90 − 10 = 80`。

  先证伪通道（与第 344/345 批同口径）：
  ① `s₂..s₁₂` 按残余方程独立重建，十档逐项与已入库 Lean 分子全等；
  ② 清分母恒等式先 sympy 精确核 `CLEARED_DIFF_IS_ZERO = True`，除法形式 `DIVIDED_DIFF_IS_ZERO = True`；
  ③ `gcd(P₁₃, a^k − 1) = 1`（`k = 1..12`）——命题 B 的第 12 个数值证书，仍**不是** Lean 定理。

  诚实标价：`P_n(a)` 通项仍未给（四条数据族都还只是数据）；命题 B 仍只有数值证书；
  `a = −1` 处零点阶、复域、`a < −1` 均未覆盖；本批只多一个阶。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsTwelfth
import MUFPFormalization.KoenigsDenomMinimal

namespace MUFPF.KoenigsThirteenth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth
open MUFPF.KoenigsDenomMinimal

/-- 第十三阶系数分子的 `a` 部分（第 348 批由 sympy 生成的 Lean 文本，56 项；常数项 7）。 -/
def p13Poly (a : ℝ) : ℝ :=
    52003 * a ^ 56 +
    22610 * a ^ 54 +
    61047 * a ^ 53 +
    117572 * a ^ 52 +
    192185 * a ^ 51 +
    303705 * a ^ 50 +
    426819 * a ^ 49 +
    597534 * a ^ 48 +
    761957 * a ^ 47 +
    997115 * a ^ 46 +
    1256682 * a ^ 45 +
    1680760 * a ^ 44 +
    2190768 * a ^ 43 +
    2738985 * a ^ 42 +
    3185766 * a ^ 41 +
    3658567 * a ^ 40 +
    4062803 * a ^ 39 +
    4545810 * a ^ 38 +
    4993939 * a ^ 37 +
    5509059 * a ^ 36 +
    5975337 * a ^ 35 +
    6332610 * a ^ 34 +
    6525309 * a ^ 33 +
    6489981 * a ^ 32 +
    6316444 * a ^ 31 +
    6092353 * a ^ 30 +
    5852463 * a ^ 29 +
    5580674 * a ^ 28 +
    5258474 * a ^ 27 +
    4837153 * a ^ 26 +
    4334036 * a ^ 25 +
    3753894 * a ^ 24 +
    3155913 * a ^ 23 +
    2628137 * a ^ 22 +
    2176498 * a ^ 21 +
    1776571 * a ^ 20 +
    1449677 * a ^ 19 +
    1137027 * a ^ 18 +
    860950 * a ^ 17 +
    610394 * a ^ 16 +
    427456 * a ^ 15 +
    287983 * a ^ 14 +
    199469 * a ^ 13 +
    137082 * a ^ 12 +
    88601 * a ^ 11 +
    52581 * a ^ 10 +
    29971 * a ^ 9 +
    13708 * a ^ 8 +
    7320 * a ^ 7 +
    3526 * a ^ 6 +
    1967 * a ^ 5 +
    924 * a ^ 4 +
    175 * a ^ 3 +
    35 * a ^ 2 +
    14 * a +
    7

/-- 累积分母的十三阶展开。 -/
theorem cDen_thirteen_eq (a : ℝ) : cDen a 13 = (a ^ 13 - a) * cDen a 12 := by
  have h := cDen_succ a (n := 12) (by norm_num)
  simpa using h

/-- 十三阶形式系数的分数闭式（第 348 批 sympy 求得，经 `n ≤ 12` 全档交叉验证）。 -/
noncomputable def s13Closed (a b : ℝ) : ℝ :=
  4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 13

/-- 第 13 阶：通分后为 `4 a¹⁰ b¹² P13(a)`。 -/
theorem s13_denom (a b : ℝ) (hc : cDen a 13 ≠ 0) :
    s13Closed a b * cDen a 13 = 4 * a ^ 10 * b ^ 12 * p13Poly a := by
  unfold s13Closed
  field_simp

/-- `P13` 在 `a ≥ 0` 上恒正（56 项系数全正、常数项 7，故 `P13 ≥ 7`）。 -/
theorem p13Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p13Poly a := by
  unfold p13Poly
  positivity

/-- 十三阶 Gauss 关系（**清分母形式**，不含除法）：
`s₁₃ · cDen 13 = 4 a¹⁰ b¹² P13`，故清分母后
`4 a¹⁰ b¹² P13 = −(Σ_{n=7}^{12} Num_n · C_n · Π_n)`，
其中 `Π_n = ∏_{k=n+1}^{12}(a^k − a)`，`C_n = C(n, 13−n) · a^{2n−13} · b^{13−n}`。
逐阶系数一律由脚本从残余方程重算（第 344 批的血债：漏 `a¹` 一次）。 -/
theorem s13_cleared (a b : ℝ) :
    4 * a ^ 10 * b ^ 12 * p13Poly a =
-((4 * a ^ 4 * b ^ 6 * p7Poly a) * (7 * a * b ^ 6) * ((a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a)) +
        (-a ^ 4 * b ^ 7 * p8Poly a) * (56 * a ^ 3 * b ^ 5) * ((a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (126 * a ^ 5 * b ^ 4) * ((a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a)) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (120 * a ^ 7 * b ^ 3) * ((a ^ 11 - a) * (a ^ 12 - a)) +
        (4 * a ^ 8 * b ^ 10 * p11Poly a) * (55 * a ^ 9 * b ^ 2) * ((a ^ 12 - a)) +
        (-2 * a ^ 8 * b ^ 11 * p12Poly a) * (12 * a ^ 11 * b)) := by
  unfold p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring

/-- 十三阶闭式满足逐阶方程（除法形式）：
`s₁₃ (a¹³ − a) = −(s₇ · 7ab⁶ + s₈ · 56a³b⁵ + s₉ · 126a⁵b⁴ + s₁₀ · 120a⁷b³ + s₁₁ · 55a⁹b² + s₁₂ · 12a¹¹b)`。

写法沿用第 345 批：先 `hL` 把 `s13Closed · (a¹³ − a)` 约成 `4 a¹⁰ b¹² P13 / cDen a 12`
（否则 `field_simp` 一次清 12 级嵌套分母会把 `a¹³ − a` 留在分子里）。 -/
theorem s13_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0)
    (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) (h11 : a ^ 11 - 1 ≠ 0)
    (h12 : a ^ 12 - 1 ≠ 0) :
    s13Closed a b * (a ^ 13 - a) =
-(s7Closed a b * (7 * a * b ^ 6) +
        s8Closed a b * (56 * a ^ 3 * b ^ 5) +
        s9Closed a b * (126 * a ^ 5 * b ^ 4) +
        s10Closed a b * (120 * a ^ 7 * b ^ 3) +
        s11Closed a b * (55 * a ^ 9 * b ^ 2) +
        s12Closed a b * (12 * a ^ 11 * b)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have h13ne : a ^ 13 - a ≠ 0 := by
    have he : a ^ 13 - a = a * (a ^ 12 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h12
  have hL : s13Closed a b * (a ^ 13 - a) = 4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 12 := by
    have hAd : s13Closed a b = 4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 13 := rfl
    rw [hAd, cDen_thirteen_eq]
    field_simp
  have h12' : s12Closed a b = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12 := rfl
  have hE : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
  have hT : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9' : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8' : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7' : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  rw [hL, h12', hE, hT, h9', h8', h7']
  rw [
      show cDen a 12 = (a ^ 12 - a) * cDen a 11 from by
        have := cDen_succ a (n := 11) (by norm_num); simpa using this,
      show cDen a 11 = (a ^ 11 - a) * cDen a 10 from by
        have := cDen_succ a (n := 10) (by norm_num); simpa using this,
      show cDen a 10 = (a ^ 10 - a) * cDen a 9 from by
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
  unfold p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring_nf

/-- 十三阶系数的零点刻画（未化简的析取形）。 -/
theorem s13Closed_eq_zero_iff (a b : ℝ) :
    s13Closed a b = 0 ↔ (4 * a ^ 10 * b ^ 12 * p13Poly a = 0 ∨ cDen a 13 = 0) := by
  unfold s13Closed
  exact div_eq_zero_iff

/-- `a > 0` 档十三阶系数非零（`a = 0` 时分子与分母同为 0，故须 `a ≠ 0`）。 -/
theorem s13Closed_ne_zero_of_pos (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0)
    (hc : cDen a 13 ≠ 0) : s13Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := ne_of_gt ha
  have hp : 0 < p13Poly a := p13Poly_pos_of_nonneg a (le_of_lt ha)
  have hprod : 4 * a ^ 10 * b ^ 12 * p13Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (4 : ℝ) ≠ 0) (pow_ne_zero 10 ha0))
        (pow_ne_zero 12 hb))
      (ne_of_gt hp)
  intro hz
  have h := s13_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：`a¹⁰ × P13` 的首项 `52003 a^66`；带前置 `4` 时首项系数 `= 208012`。 -/
theorem s13_lead_coeff (a : ℝ) :
    a ^ 10 * p13Poly a =
    52003 * a ^ 66 +
    22610 * a ^ 64 +
    61047 * a ^ 63 +
    117572 * a ^ 62 +
    192185 * a ^ 61 +
    303705 * a ^ 60 +
    426819 * a ^ 59 +
    597534 * a ^ 58 +
    761957 * a ^ 57 +
    997115 * a ^ 56 +
    1256682 * a ^ 55 +
    1680760 * a ^ 54 +
    2190768 * a ^ 53 +
    2738985 * a ^ 52 +
    3185766 * a ^ 51 +
    3658567 * a ^ 50 +
    4062803 * a ^ 49 +
    4545810 * a ^ 48 +
    4993939 * a ^ 47 +
    5509059 * a ^ 46 +
    5975337 * a ^ 45 +
    6332610 * a ^ 44 +
    6525309 * a ^ 43 +
    6489981 * a ^ 42 +
    6316444 * a ^ 41 +
    6092353 * a ^ 40 +
    5852463 * a ^ 39 +
    5580674 * a ^ 38 +
    5258474 * a ^ 37 +
    4837153 * a ^ 36 +
    4334036 * a ^ 35 +
    3753894 * a ^ 34 +
    3155913 * a ^ 33 +
    2628137 * a ^ 32 +
    2176498 * a ^ 31 +
    1776571 * a ^ 30 +
    1449677 * a ^ 29 +
    1137027 * a ^ 28 +
    860950 * a ^ 27 +
    610394 * a ^ 26 +
    427456 * a ^ 25 +
    287983 * a ^ 24 +
    199469 * a ^ 23 +
    137082 * a ^ 22 +
    88601 * a ^ 21 +
    52581 * a ^ 20 +
    29971 * a ^ 19 +
    13708 * a ^ 18 +
    7320 * a ^ 17 +
    3526 * a ^ 16 +
    1967 * a ^ 15 +
    924 * a ^ 14 +
    175 * a ^ 13 +
    35 * a ^ 12 +
    14 * a ^ 11 +
    7 * a ^ 10 := by
  unfold p13Poly
  ring

/-- `cDen 2 13 = 357589640830644602924544000`（`= cDen 2 12 × (2¹³ − 2) = 43661738807160513177600 × 8190`）。 -/
theorem cDen_two_thirteen : cDen (2 : ℝ) 13 = 357589640830644602924544000 := by
  rw [cDen_thirteen_eq, cDen_twelve_eq, cDen_eleven_eq, cDen_ten_eq, cDen_nine_eq, cDen_eight_eq,
    cDen_seven_eq, cDen_six_eq, cDen_five_eq, cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₃ = 1/13`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s13 : s13Closed 2 1 = 1 / 13 := by
  unfold s13Closed p13Poly
  rw [cDen_two_thirteen]
  norm_num

/-- 第 13 阶的冗余因子：`cDen a 13 = a¹⁰ · (a² Q₁₃)`（分子前置幂次 `p(13) = 10`）。 -/
theorem cDen_thirteen_slack (a : ℝ) : cDen a 13 = a ^ 10 * (a ^ 2 * unitPart a 13) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- **第 13 阶约简分母（清分母形式）**：`s₁₃ · (a² Q₁₃) = 4 b¹² P₁₃`。 -/
theorem s13_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s13Closed a b * (a ^ 2 * unitPart a 13) = 4 * b ^ 12 * p13Poly a := by
  have hQ : unitPart a 13 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 13
  have hc : cDen a 13 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden := s13_denom a b hc
  have hA : s13Closed a b * (a ^ 10 * (a ^ 2 * unitPart a 13)) =
      4 * a ^ 10 * b ^ 12 * p13Poly a := by
    rw [← cDen_thirteen_slack]
    exact hden
  have hB : a ^ 10 * (s13Closed a b * (a ^ 2 * unitPart a 13)) =
      a ^ 10 * (4 * b ^ 12 * p13Poly a) := by
    calc a ^ 10 * (s13Closed a b * (a ^ 2 * unitPart a 13))
        = s13Closed a b * (a ^ 10 * (a ^ 2 * unitPart a 13)) := by ring
      _ = 4 * a ^ 10 * b ^ 12 * p13Poly a := hA
      _ = a ^ 10 * (4 * b ^ 12 * p13Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 10 ha) hB

/-- **第 13 阶约简分母（除法形式）**：`s₁₃ = (4 b¹² P₁₃) / (a² Q₁₃)`。 -/
theorem s13_reduced (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s13Closed a b = (4 * b ^ 12 * p13Poly a) / (a ^ 2 * unitPart a 13) := by
  have hQ : unitPart a 13 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 13
  have hden : a ^ 2 * unitPart a 13 ≠ 0 := mul_ne_zero (pow_ne_zero 2 ha) hQ
  rw [eq_div_iff hden]
  exact s13_reduced_cleared a b ha h1 hm

/-- 打包判决。 -/
theorem koenigs_thirteenth_verdict :
    cDen (2 : ℝ) 13 = 357589640830644602924544000 ∧ s13Closed 2 1 = 1 / 13 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p13Poly a) ∧
      (∀ a b : ℝ, cDen a 13 ≠ 0 →
        s13Closed a b * cDen a 13 = 4 * a ^ 10 * b ^ 12 * p13Poly a) ∧
      (∀ a b : ℝ, a ≠ 0 → a ≠ 1 → a ≠ -1 →
        s13Closed a b * (a ^ 2 * unitPart a 13) = 4 * b ^ 12 * p13Poly a) :=
  ⟨cDen_two_thirteen, witness_s13, fun a ha => p13Poly_pos_of_nonneg a ha,
    fun a b hc => s13_denom a b hc, fun a b h1 h2 h3 => s13_reduced_cleared a b h1 h2 h3⟩

end MUFPF.KoenigsThirteenth
