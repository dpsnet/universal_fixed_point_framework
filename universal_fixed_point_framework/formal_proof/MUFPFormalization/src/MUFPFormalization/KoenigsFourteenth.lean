/-
  MUFPF · 第 374 批：十四阶系数闭式（P14 成形，`n = 14` 入链）

  接第 348 批（`KoenigsThirteenth`：`s₁₃ · cDen a 13 = 4 a¹⁰ b¹² P₁₃(a)`）。本批：

    s₁₄ · cDen a 14 = −4 a¹⁰ b¹³ P₁₄(a)

  分子 **68 项**、最高次 68（只缺 `a^67`，即「只缺 `a^{d−1}`」第**十**个连续阶）、常数项 `1`；
  `P₁₄(1) = 1556755200`，带前置 `−4` 时 `= −6227020800 = −13!`（阶乘族 `n = 2..14` **十三档全中**）；
  `P₁₄(−1) = 2162160`，前置后 `-8648640`；首项系数 `185725 = C₁₃/4`，带前置时 `−4 · 185725 = −742900 = −C₁₃`
  （Catalan 族 `n = 5..14` **连续十阶**）。`cDen 2 14 = 5858033496087619885109879808000`
  （`= cDen 2 13 × 16382`，`16382 = 2¹⁴ − 2`）；`s₁₄(2, 1) = −1/14`（`(−1)^{n+1}/n` 族一致）。

  前置幂序推进（第二条新数据，**不是**公式）：
  `p(2..14) = 0,1,1,3,3,4,4,7,7,8,8,10,10` —— 增量在奇数阶为 `1,2,1,3,1,2`、在偶数阶恒 `0`（第 13 个连续阶）；
  `p(14) = 10`。故约简分母 `a^{n−1−p(n)} · unitPart a n`：`n = 14 → a³ Q₁₄`，次数账 `104 − 10 = 94 = 3 + 91`。

  先证伪通道（与第 348 批同口径，四条全过）：
  ① 递推 `s_n (a^n − a) = −Σ_{k<n} s_k C(k, n−k) a^{2k−n} b^{n−k}` 从 `s₁ = 1` 重建，先复现 **P₁₂（47 项 / 常数 1 /
     首项 29393）与 P₁₃（56 项 / 常数 7 / 首项 52003）逐项全等**，再取 `n = 14` —— 同一条脚本同一口径，不是两套；
  ② 清分母恒等式 `CLEARED_DIFF_IS_ZERO = True`（sympy 精确，`−4 a¹⁰ b¹³ P₁₄ = −(Σ_{n=7}^{13} …)`）；
  ③ 5 组随机有理点（sympy 精确化简）残差全 0；
  ④ 三条端点族对钉：`−4·P₁₄(1) = −13!`、`−4·185725 = −C₁₃`、只缺 `a^67`。

  诚实标价：`P_n(a)` 通项仍未给（四条数据族都还只是数据）；命题 B（`n = 14`）仍只有数值证书，
  Lean 侧 `IsCoprime` 未做；`a = −1` 处零点阶、复域、`a < −1` 均未覆盖；本批只多一个阶。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsThirteenth
import MUFPFormalization.KoenigsDenomMinimal

namespace MUFPF.KoenigsFourteenth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth
open MUFPF.KoenigsDenomMinimal

/-- 第十四阶系数分子的 `a` 部分（第 374 批由 sympy 生成的 Lean 文本，68 项；常数项 1）。 -/
def p14Poly (a : ℝ) : ℝ :=
    185725 * a ^ 68 +
    81719 * a ^ 66 +
    222870 * a ^ 65 +
    436050 * a ^ 64 +
    729980 * a ^ 63 +
    1189286 * a ^ 62 +
    1744200 * a ^ 61 +
    2554386 * a ^ 60 +
    3436516 * a ^ 59 +
    4677856 * a ^ 58 +
    6090981 * a ^ 57 +
    8264584 * a ^ 56 +
    10871109 * a ^ 55 +
    14576262 * a ^ 54 +
    18168505 * a ^ 53 +
    22148870 * a ^ 52 +
    26069454 * a ^ 51 +
    30636095 * a ^ 50 +
    35265474 * a ^ 49 +
    40702654 * a ^ 48 +
    46293439 * a ^ 47 +
    52269486 * a ^ 46 +
    57861451 * a ^ 45 +
    62982051 * a ^ 44 +
    66749015 * a ^ 43 +
    69575969 * a ^ 42 +
    71341872 * a ^ 41 +
    72790895 * a ^ 40 +
    73524660 * a ^ 39 +
    73892226 * a ^ 38 +
    73019320 * a ^ 37 +
    71321027 * a ^ 36 +
    68031820 * a ^ 35 +
    63837582 * a ^ 34 +
    58726922 * a ^ 33 +
    53300222 * a ^ 32 +
    47884471 * a ^ 31 +
    42824522 * a ^ 30 +
    37825473 * a ^ 29 +
    32933933 * a ^ 28 +
    28077552 * a ^ 27 +
    23421173 * a ^ 26 +
    19032025 * a ^ 25 +
    15176863 * a ^ 24 +
    11882596 * a ^ 23 +
    9287827 * a ^ 22 +
    7139667 * a ^ 21 +
    5423715 * a ^ 20 +
    4023387 * a ^ 19 +
    2867183 * a ^ 18 +
    1948353 * a ^ 17 +
    1275523 * a ^ 16 +
    832513 * a ^ 15 +
    532133 * a ^ 14 +
    344575 * a ^ 13 +
    213557 * a ^ 12 +
    119133 * a ^ 11 +
    63008 * a ^ 10 +
    30959 * a ^ 9 +
    13002 * a ^ 8 +
    6735 * a ^ 7 +
    2858 * a ^ 6 +
    1436 * a ^ 5 +
    432 * a ^ 4 +
    50 * a ^ 3 +
    5 * a ^ 2 +
    7 * a +
    1

/-- 累积分母的十四阶展开。 -/
theorem cDen_fourteen_eq (a : ℝ) : cDen a 14 = (a ^ 14 - a) * cDen a 13 := by
  have h := cDen_succ a (n := 13) (by norm_num)
  simpa using h

/-- 十四阶形式系数的分数闭式（第 374 批 sympy 求得，经 `n ≤ 13` 全档交叉验证）。 -/
noncomputable def s14Closed (a b : ℝ) : ℝ :=
  -4 * a ^ 10 * b ^ 13 * p14Poly a / cDen a 14

/-- 第 14 阶：通分后为 `−4 a¹⁰ b¹³ P14(a)`。 -/
theorem s14_denom (a b : ℝ) (hc : cDen a 14 ≠ 0) :
    s14Closed a b * cDen a 14 = -4 * a ^ 10 * b ^ 13 * p14Poly a := by
  unfold s14Closed
  field_simp

/-- `P14` 在 `a ≥ 0` 上恒正（68 项系数全正、常数项 1，故 `P14 ≥ 1`）。 -/
theorem p14Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p14Poly a := by
  unfold p14Poly
  positivity

/-- 十四阶 Gauss 关系（**清分母形式**，不含除法）：
`s₁₄ · cDen 14 = −4 a¹⁰ b¹³ P14`，故清分母后
`−4 a¹⁰ b¹³ P14 = −(Σ_{n=7}^{13} Num_n · C(n, 14−n) · a^{2n−14} · b^{14−n} · Π_{k=n+1}^{13}(a^k − a))`。
逐阶系数一律由脚本从残余方程重算（第 344 批的血债：漏 `a¹` 一次）。 -/
theorem s14_cleared (a b : ℝ) :
    -4 * a ^ 10 * b ^ 13 * p14Poly a =
-(        (4 * a ^ 4 * b ^ 6 * p7Poly a) * (1 * b ^ 7) * ((a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a)) +
        (-a ^ 4 * b ^ 7 * p8Poly a) * (28 * a ^ 2 * b ^ 6) * ((a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (126 * a ^ 4 * b ^ 5) * ((a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a)) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (210 * a ^ 6 * b ^ 4) * ((a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a)) +
        (4 * a ^ 8 * b ^ 10 * p11Poly a) * (165 * a ^ 8 * b ^ 3) * ((a ^ 12 - a) * (a ^ 13 - a)) +
        (-2 * a ^ 8 * b ^ 11 * p12Poly a) * (66 * a ^ 10 * b ^ 2) * ((a ^ 13 - a)) +
        (4 * a ^ 10 * b ^ 12 * p13Poly a) * (13 * a ^ 12 * b)) := by
  unfold p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring

/-- 十四阶闭式满足逐阶方程（除法形式），写法沿用第 345／348 批：先 `hL` 把
`s14Closed · (a¹⁴ − a)` 约成 `−4 a¹⁰ b¹³ P14 / cDen a 13`（否则 `field_simp` 一次清 13 级嵌套分母会把
`a¹⁴ − a` 留在分子里）。 -/
theorem s14_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0)
    (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) (h11 : a ^ 11 - 1 ≠ 0)
    (h12 : a ^ 12 - 1 ≠ 0) (h13 : a ^ 13 - 1 ≠ 0) :
    s14Closed a b * (a ^ 14 - a) =
-(        s7Closed a b * (1 * b ^ 7) +
        s8Closed a b * (28 * a ^ 2 * b ^ 6) +
        s9Closed a b * (126 * a ^ 4 * b ^ 5) +
        s10Closed a b * (210 * a ^ 6 * b ^ 4) +
        s11Closed a b * (165 * a ^ 8 * b ^ 3) +
        s12Closed a b * (66 * a ^ 10 * b ^ 2) +
        s13Closed a b * (13 * a ^ 12 * b)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have h14ne : a ^ 14 - a ≠ 0 := by
    have he : a ^ 14 - a = a * (a ^ 13 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h13
  have hL : s14Closed a b * (a ^ 14 - a) = -4 * a ^ 10 * b ^ 13 * p14Poly a / cDen a 13 := by
    have hAd : s14Closed a b = -4 * a ^ 10 * b ^ 13 * p14Poly a / cDen a 14 := rfl
    rw [hAd, cDen_fourteen_eq]
    field_simp
  have h13' : s13Closed a b = 4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 13 := rfl
  have h12' : s12Closed a b = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12 := rfl
  have hE : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
  have hT : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9' : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8' : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7' : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  rw [hL, h13', h12', hE, hT, h9', h8', h7']
  rw [
      show cDen a 13 = (a ^ 13 - a) * cDen a 12 from by
        have := cDen_succ a (n := 12) (by norm_num); simpa using this,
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
  unfold p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring_nf

/-- 十四阶系数的零点刻画（未化简的析取形）。 -/
theorem s14Closed_eq_zero_iff (a b : ℝ) :
    s14Closed a b = 0 ↔ (-4 * a ^ 10 * b ^ 13 * p14Poly a = 0 ∨ cDen a 14 = 0) := by
  unfold s14Closed
  exact div_eq_zero_iff

/-- `a > 0` 档十四阶系数非零（`a = 0` 时分子与分母同为 0，故须 `a ≠ 0`）。 -/
theorem s14Closed_ne_zero_of_pos (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0)
    (hc : cDen a 14 ≠ 0) : s14Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := ne_of_gt ha
  have hp : 0 < p14Poly a := p14Poly_pos_of_nonneg a (le_of_lt ha)
  have hprod : -4 * a ^ 10 * b ^ 13 * p14Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (-4 : ℝ) ≠ 0) (pow_ne_zero 10 ha0))
        (pow_ne_zero 13 hb))
      (ne_of_gt hp)
  intro hz
  have h := s14_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：`a¹⁰ × P14` 的首项 `185725 a^78`；带前置 `−4` 时首项系数 `= −742900`。 -/
theorem s14_lead_coeff (a : ℝ) :
    a ^ 10 * p14Poly a =
    185725 * a ^ 78 +
    81719 * a ^ 76 +
    222870 * a ^ 75 +
    436050 * a ^ 74 +
    729980 * a ^ 73 +
    1189286 * a ^ 72 +
    1744200 * a ^ 71 +
    2554386 * a ^ 70 +
    3436516 * a ^ 69 +
    4677856 * a ^ 68 +
    6090981 * a ^ 67 +
    8264584 * a ^ 66 +
    10871109 * a ^ 65 +
    14576262 * a ^ 64 +
    18168505 * a ^ 63 +
    22148870 * a ^ 62 +
    26069454 * a ^ 61 +
    30636095 * a ^ 60 +
    35265474 * a ^ 59 +
    40702654 * a ^ 58 +
    46293439 * a ^ 57 +
    52269486 * a ^ 56 +
    57861451 * a ^ 55 +
    62982051 * a ^ 54 +
    66749015 * a ^ 53 +
    69575969 * a ^ 52 +
    71341872 * a ^ 51 +
    72790895 * a ^ 50 +
    73524660 * a ^ 49 +
    73892226 * a ^ 48 +
    73019320 * a ^ 47 +
    71321027 * a ^ 46 +
    68031820 * a ^ 45 +
    63837582 * a ^ 44 +
    58726922 * a ^ 43 +
    53300222 * a ^ 42 +
    47884471 * a ^ 41 +
    42824522 * a ^ 40 +
    37825473 * a ^ 39 +
    32933933 * a ^ 38 +
    28077552 * a ^ 37 +
    23421173 * a ^ 36 +
    19032025 * a ^ 35 +
    15176863 * a ^ 34 +
    11882596 * a ^ 33 +
    9287827 * a ^ 32 +
    7139667 * a ^ 31 +
    5423715 * a ^ 30 +
    4023387 * a ^ 29 +
    2867183 * a ^ 28 +
    1948353 * a ^ 27 +
    1275523 * a ^ 26 +
    832513 * a ^ 25 +
    532133 * a ^ 24 +
    344575 * a ^ 23 +
    213557 * a ^ 22 +
    119133 * a ^ 21 +
    63008 * a ^ 20 +
    30959 * a ^ 19 +
    13002 * a ^ 18 +
    6735 * a ^ 17 +
    2858 * a ^ 16 +
    1436 * a ^ 15 +
    432 * a ^ 14 +
    50 * a ^ 13 +
    5 * a ^ 12 +
    7 * a ^ 11 +
    1 * a ^ 10 := by
  unfold p14Poly
  ring

/-- `cDen 2 14 = 5858033496087619885109879808000`（`= cDen 2 13 × (2¹⁴ − 2) = 357589640830644602924544000 × 16382`）。 -/
theorem cDen_two_fourteen : cDen (2 : ℝ) 14 = 5858033496087619885109879808000 := by
  rw [cDen_fourteen_eq, cDen_thirteen_eq, cDen_twelve_eq, cDen_eleven_eq, cDen_ten_eq,
    cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq, cDen_five_eq, cDen_four_eq,
    cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₄ = −1/14`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s14 : s14Closed 2 1 = -1 / 14 := by
  unfold s14Closed p14Poly
  rw [cDen_two_fourteen]
  norm_num

/-- 第 14 阶的冗余因子：`cDen a 14 = a¹⁰ · (a³ Q₁₄)`（分子前置幂次 `p(14) = 10`）。 -/
theorem cDen_fourteen_slack (a : ℝ) : cDen a 14 = a ^ 10 * (a ^ 3 * unitPart a 14) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- **第 14 阶约简分母（清分母形式）**：`s₁₄ · (a³ Q₁₄) = −4 b¹³ P₁₄`。 -/
theorem s14_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s14Closed a b * (a ^ 3 * unitPart a 14) = -4 * b ^ 13 * p14Poly a := by
  have hQ : unitPart a 14 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 14
  have hc : cDen a 14 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden := s14_denom a b hc
  have hA : s14Closed a b * (a ^ 10 * (a ^ 3 * unitPart a 14)) =
      -4 * a ^ 10 * b ^ 13 * p14Poly a := by
    rw [← cDen_fourteen_slack]
    exact hden
  have hB : a ^ 10 * (s14Closed a b * (a ^ 3 * unitPart a 14)) =
      a ^ 10 * (-4 * b ^ 13 * p14Poly a) := by
    calc a ^ 10 * (s14Closed a b * (a ^ 3 * unitPart a 14))
        = s14Closed a b * (a ^ 10 * (a ^ 3 * unitPart a 14)) := by ring
      _ = -4 * a ^ 10 * b ^ 13 * p14Poly a := hA
      _ = a ^ 10 * (-4 * b ^ 13 * p14Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 10 ha) hB

/-- **第 14 阶约简分母（除法形式）**：`s₁₄ = (−4 b¹³ P₁₄) / (a³ Q₁₄)`。 -/
theorem s14_reduced (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s14Closed a b = (-4 * b ^ 13 * p14Poly a) / (a ^ 3 * unitPart a 14) := by
  have hQ : unitPart a 14 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 14
  have hden : a ^ 3 * unitPart a 14 ≠ 0 := mul_ne_zero (pow_ne_zero 3 ha) hQ
  rw [eq_div_iff hden]
  exact s14_reduced_cleared a b ha h1 hm

/-- 打包判决。 -/
theorem koenigs_fourteenth_verdict :
    cDen (2 : ℝ) 14 = 5858033496087619885109879808000 ∧ s14Closed 2 1 = -1 / 14 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p14Poly a) ∧
      (∀ a b : ℝ, cDen a 14 ≠ 0 →
        s14Closed a b * cDen a 14 = -4 * a ^ 10 * b ^ 13 * p14Poly a) ∧
      (∀ a b : ℝ, a ≠ 0 → a ≠ 1 → a ≠ -1 →
        s14Closed a b * (a ^ 3 * unitPart a 14) = -4 * b ^ 13 * p14Poly a) :=
  ⟨cDen_two_fourteen, witness_s14, fun a ha => p14Poly_pos_of_nonneg a ha,
    fun a b hc => s14_denom a b hc, fun a b h1 h2 h3 => s14_reduced_cleared a b h1 h2 h3⟩

end MUFPF.KoenigsFourteenth
