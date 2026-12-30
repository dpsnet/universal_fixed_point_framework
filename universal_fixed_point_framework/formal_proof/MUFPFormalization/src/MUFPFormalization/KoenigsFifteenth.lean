/-
  MUFPF · 第 377 批：十五阶系数闭式（P15 成形，`n = 15` 入链）

  接第 374 批（`KoenigsFourteenth`：`s₁₄ · cDen a 14 = −4 a¹⁰ b¹³ P₁₄(a)`）。本批：

    s₁₅ · cDen a 15 = 8 a^11 b¹⁴ P₁₅(a)

  分子 **79 项**、最高次 80（缺 `a^79`，即「只缺 `a^{d−1}`」第**十一**个连续阶；**另缺 `a^1`**）、
  常数项 `1`；`P₁₅(1) = 10897286400 = 14!/8`，带前置 `8` 时 `= 87178291200 = 14!`
  （阶乘族 `n = 2..15` **十四档全中**）；首项系数 `334305 = C₁₄/8`，带前置时 `8 · 334305 = 2674440 = C₁₄`
  （Catalan 族 `n = 5..15` **连续十一阶**）。`cDen 2 15 = 191944325532806953155510321788928000`
  （`= cDen 2 14 × 32766`，`32766 = 2¹⁵ − 2`）；`s₁₅(2, 1) = 1/15`（`(−1)^{n+1}/n` 族一致）。

  前置幂序推进（第三条新数据，**不是**公式）：
  `p(2..15) = 0,1,1,3,3,4,4,7,7,8,8,10,10,11` —— 增量在奇数阶为 `1,2,1,3,1,2,1`、在偶数阶恒 `0`（第 14 个连续阶）；
  `p(15) = 11`。故约简分母 `a^{n−1−p(n)} · unitPart a n`：`n = 15 → a^3 Q₁₅`，次数账 `105 − 11 = 94 = 3 + 91`。

  先证伪通道（与第 374 批同口径，四条全过）：
  ① 递推 `s_n (a^n − a) = −Σ_{k<n} s_k C(k, n−k) a^{2k−n} b^{n−k}` 从 `s₁ = 1` 重建，先复现 **P₁₂（47 项 / 常数 1 /
     首项 29393）、P₁₃（56 项 / 常数 7 / 首项 52003）与 P₁₄（68 项 / 常数 1 / 首项 185725）逐项全等**，再取 `n = 15`；
  ② 清分母恒等式符号相等（7 项和，∏ 形式；见 `s15_cleared`；脚本按 sympy 整数多项式逐项核）；
  ③ 4 组有理点（`(2,1)`、`(3,2)`、`(5,3)`、`(7,4)`）走**独立的 x 幂级数通道**（直接解 `σ(φ(x)) = a σ(x)` 的逐次系数），
     `s₁₅` 与闭式 `u₁₅/cDen a 15` 精确相等；
  ④ 三条端点族对钉：`8·P₁₅(1) = 14!`、`8·334305 = C₁₄`、缺 `a^79`。

  诚实标价：`P_n(a)` 通项仍未给（数据族不是公式）；命题 B（`n = 15`）的 Lean 侧 `IsCoprime` 全未做（本批只是分子对象，
  与 374 同一步位）；本批多出来的只有一处结构变化 —— `P₁₅` 除缺 `a^79` 外**另缺 `a^1`**，这是十一个连续阶里
  第一次出现第二个缺项，**不解释、只记录**；`a = −1` 处零点阶、复域、`a < −1` 均未覆盖。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFourteenth
import MUFPFormalization.KoenigsDenomMinimal

namespace MUFPF.KoenigsFifteenth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth
open MUFPF.KoenigsFourteenth MUFPF.KoenigsDenomMinimal

/-- 第十五阶系数分子的 `a` 部分（第 377 批由递推生成器产出，79 项；常数项 1；缺 `a^1` 与 `a^79`）。 -/
def p15Poly (a : ℝ) : ℝ :=
    334305 * a ^ 80 +
    148580 * a ^ 78 +
    408595 * a ^ 77 +
    809761 * a ^ 76 +
    1381794 * a ^ 75 +
    2306220 * a ^ 74 +
    3496475 * a ^ 73 +
    5304952 * a ^ 72 +
    7447734 * a ^ 71 +
    10503314 * a ^ 70 +
    14130604 * a ^ 69 +
    19511937 * a ^ 68 +
    26246776 * a ^ 67 +
    35777010 * a ^ 66 +
    47279771 * a ^ 65 +
    60644219 * a ^ 64 +
    74961177 * a ^ 63 +
    91900470 * a ^ 62 +
    110377022 * a ^ 61 +
    132248203 * a ^ 60 +
    156490542 * a ^ 59 +
    184026051 * a ^ 58 +
    213670492 * a ^ 57 +
    245286816 * a ^ 56 +
    276667668 * a ^ 55 +
    307237732 * a ^ 54 +
    335759303 * a ^ 53 +
    361884065 * a ^ 52 +
    386272204 * a ^ 51 +
    409467026 * a ^ 50 +
    430335395 * a ^ 49 +
    448409677 * a ^ 48 +
    461902592 * a ^ 47 +
    469756593 * a ^ 46 +
    471097853 * a ^ 45 +
    465943964 * a ^ 44 +
    454728342 * a ^ 43 +
    439012752 * a ^ 42 +
    419988675 * a ^ 41 +
    398527853 * a ^ 40 +
    374930914 * a ^ 39 +
    349135834 * a ^ 38 +
    321085331 * a ^ 37 +
    290840199 * a ^ 36 +
    259738824 * a ^ 35 +
    228297186 * a ^ 34 +
    198252776 * a ^ 33 +
    170080958 * a ^ 32 +
    144610088 * a ^ 31 +
    121807984 * a ^ 30 +
    101553599 * a ^ 29 +
    83239731 * a ^ 28 +
    67058077 * a ^ 27 +
    52906892 * a ^ 26 +
    40935481 * a ^ 25 +
    31049013 * a ^ 24 +
    23248912 * a ^ 23 +
    17187437 * a ^ 22 +
    12624915 * a ^ 21 +
    9056307 * a ^ 20 +
    6388529 * a ^ 19 +
    4331652 * a ^ 18 +
    2828724 * a ^ 17 +
    1762326 * a ^ 16 +
    1089719 * a ^ 15 +
    669852 * a ^ 14 +
    405454 * a ^ 13 +
    238710 * a ^ 12 +
    130876 * a ^ 11 +
    62967 * a ^ 10 +
    30557 * a ^ 9 +
    12849 * a ^ 8 +
    5362 * a ^ 7 +
    2493 * a ^ 6 +
    908 * a ^ 5 +
    384 * a ^ 4 +
    60 * a ^ 3 +
    5 * a ^ 2 +
    1

/-- 累积分母的十五阶展开。 -/
theorem cDen_fifteen_eq (a : ℝ) : cDen a 15 = (a ^ 15 - a) * cDen a 14 := by
  have h := cDen_succ a (n := 14) (by norm_num)
  simpa using h

/-- 十五阶形式系数的分数闭式（第 377 批由递推取得，经 `n = 12, 13, 14` 三档逐项反校）。 -/
noncomputable def s15Closed (a b : ℝ) : ℝ :=
  8 * a ^ 11 * b ^ 14 * p15Poly a / cDen a 15

/-- 第 15 阶：通分后为 `8 a^11 b¹⁴ P15(a)`。 -/
theorem s15_denom (a b : ℝ) (hc : cDen a 15 ≠ 0) :
    s15Closed a b * cDen a 15 = 8 * a ^ 11 * b ^ 14 * p15Poly a := by
  unfold s15Closed
  field_simp

/-- `P15` 在 `a ≥ 0` 上恒正（79 项系数全正、常数项 1，故 `P15 ≥ 1`）。 -/
theorem p15Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p15Poly a := by
  unfold p15Poly
  positivity

/-- 十五阶 Gauss 关系（**清分母形式**，不含除法）：
`s₁₅ · cDen 15 = 8 a^11 b¹⁴ P15`，故清分母后
`8 a^11 b¹⁴ P15 = −(Σ_{n=8}^{14} Num_n · C(n, 15−n) · a^{2n−15} · b^{15−n} · Π_{k=n+1}^{14}(a^k − a))`。
逐阶系数一律由脚本从残余方程重算（第 344 批的血债：漏 `a^1` 一次）。 -/
theorem s15_cleared (a b : ℝ) :
    8 * a ^ 11 * b ^ 14 * p15Poly a =
-(        (-a ^ 4 * b ^ 7 * p8Poly a) * (8 * a ^ 1 * b ^ 7) * ((a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (84 * a ^ 3 * b ^ 6) * ((a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a)) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (252 * a ^ 5 * b ^ 5) * ((a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a)) +
        (4 * a ^ 8 * b ^ 10 * p11Poly a) * (330 * a ^ 7 * b ^ 4) * ((a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a)) +
        (-2 * a ^ 8 * b ^ 11 * p12Poly a) * (220 * a ^ 9 * b ^ 3) * ((a ^ 13 - a) * (a ^ 14 - a)) +
        (4 * a ^ 10 * b ^ 12 * p13Poly a) * (78 * a ^ 11 * b ^ 2) * ((a ^ 14 - a)) +
        (-4 * a ^ 10 * b ^ 13 * p14Poly a) * (14 * a ^ 13 * b ^ 1)) := by
  unfold p15Poly p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly
  ring

/-- 十五阶闭式满足逐阶方程（除法形式），写法沿用第 345／348／374 批：先 `hL` 把
`s15Closed · (a¹⁵ − a)` 约成 `8 a^11 b¹⁴ P15 / cDen a 14`（否则 `field_simp` 一次清 14 级嵌套分母会把
`a¹⁵ − a` 留在分子里）。 -/
theorem s15_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0) (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0) (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) (h11 : a ^ 11 - 1 ≠ 0) (h12 : a ^ 12 - 1 ≠ 0) (h13 : a ^ 13 - 1 ≠ 0) (h14 : a ^ 14 - 1 ≠ 0) :
    s15Closed a b * (a ^ 15 - a) =
-(
        s8Closed a b * (8 * a ^ 1 * b ^ 7) +
        s9Closed a b * (84 * a ^ 3 * b ^ 6) +
        s10Closed a b * (252 * a ^ 5 * b ^ 5) +
        s11Closed a b * (330 * a ^ 7 * b ^ 4) +
        s12Closed a b * (220 * a ^ 9 * b ^ 3) +
        s13Closed a b * (78 * a ^ 11 * b ^ 2) +
        s14Closed a b * (14 * a ^ 13 * b ^ 1)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have h15ne : a ^ 15 - a ≠ 0 := by
    have he : a ^ 15 - a = a * (a ^ 14 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h14
  have hL : s15Closed a b * (a ^ 15 - a) = 8 * a ^ 11 * b ^ 14 * p15Poly a / cDen a 14 := by
    have hAd : s15Closed a b = 8 * a ^ 11 * b ^ 14 * p15Poly a / cDen a 15 := rfl
    rw [hAd, cDen_fifteen_eq]
    field_simp
  have h14' : s14Closed a b = -4 * a ^ 10 * b ^ 13 * p14Poly a / cDen a 14 := rfl
  have h13' : s13Closed a b = 4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 13 := rfl
  have h12' : s12Closed a b = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12 := rfl
  have hE : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
  have hT : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9' : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8' : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  rw [hL, h14', h13', h12', hE, hT, h9', h8']
  rw [
      show cDen a 14 = (a ^ 14 - a) * cDen a 13 from by
        have := cDen_succ a (n := 13) (by norm_num); simpa using this,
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
  unfold p15Poly p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly
  ring_nf

/-- 十五阶系数的零点刻画（未化简的析取形）。 -/
theorem s15Closed_eq_zero_iff (a b : ℝ) :
    s15Closed a b = 0 ↔ (8 * a ^ 11 * b ^ 14 * p15Poly a = 0 ∨ cDen a 15 = 0) := by
  unfold s15Closed
  exact div_eq_zero_iff

/-- `a > 0` 档十五阶系数非零（`a = 0` 时分子与分母同为 0，故须 `a ≠ 0`）。 -/
theorem s15Closed_ne_zero_of_pos (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0)
    (hc : cDen a 15 ≠ 0) : s15Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := ne_of_gt ha
  have hp : 0 < p15Poly a := p15Poly_pos_of_nonneg a (le_of_lt ha)
  have hprod : 8 * a ^ 11 * b ^ 14 * p15Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (8 : ℝ) ≠ 0) (pow_ne_zero 11 ha0))
        (pow_ne_zero 14 hb))
      (ne_of_gt hp)
  intro hz
  have h := s15_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：`a^11 × P15` 的首项 `334305 a^91`；带前置 `8` 时首项系数 `= 2674440`。 -/
theorem s15_lead_coeff (a : ℝ) :
    a ^ 11 * p15Poly a =
    334305 * a ^ 91 +
    148580 * a ^ 89 +
    408595 * a ^ 88 +
    809761 * a ^ 87 +
    1381794 * a ^ 86 +
    2306220 * a ^ 85 +
    3496475 * a ^ 84 +
    5304952 * a ^ 83 +
    7447734 * a ^ 82 +
    10503314 * a ^ 81 +
    14130604 * a ^ 80 +
    19511937 * a ^ 79 +
    26246776 * a ^ 78 +
    35777010 * a ^ 77 +
    47279771 * a ^ 76 +
    60644219 * a ^ 75 +
    74961177 * a ^ 74 +
    91900470 * a ^ 73 +
    110377022 * a ^ 72 +
    132248203 * a ^ 71 +
    156490542 * a ^ 70 +
    184026051 * a ^ 69 +
    213670492 * a ^ 68 +
    245286816 * a ^ 67 +
    276667668 * a ^ 66 +
    307237732 * a ^ 65 +
    335759303 * a ^ 64 +
    361884065 * a ^ 63 +
    386272204 * a ^ 62 +
    409467026 * a ^ 61 +
    430335395 * a ^ 60 +
    448409677 * a ^ 59 +
    461902592 * a ^ 58 +
    469756593 * a ^ 57 +
    471097853 * a ^ 56 +
    465943964 * a ^ 55 +
    454728342 * a ^ 54 +
    439012752 * a ^ 53 +
    419988675 * a ^ 52 +
    398527853 * a ^ 51 +
    374930914 * a ^ 50 +
    349135834 * a ^ 49 +
    321085331 * a ^ 48 +
    290840199 * a ^ 47 +
    259738824 * a ^ 46 +
    228297186 * a ^ 45 +
    198252776 * a ^ 44 +
    170080958 * a ^ 43 +
    144610088 * a ^ 42 +
    121807984 * a ^ 41 +
    101553599 * a ^ 40 +
    83239731 * a ^ 39 +
    67058077 * a ^ 38 +
    52906892 * a ^ 37 +
    40935481 * a ^ 36 +
    31049013 * a ^ 35 +
    23248912 * a ^ 34 +
    17187437 * a ^ 33 +
    12624915 * a ^ 32 +
    9056307 * a ^ 31 +
    6388529 * a ^ 30 +
    4331652 * a ^ 29 +
    2828724 * a ^ 28 +
    1762326 * a ^ 27 +
    1089719 * a ^ 26 +
    669852 * a ^ 25 +
    405454 * a ^ 24 +
    238710 * a ^ 23 +
    130876 * a ^ 22 +
    62967 * a ^ 21 +
    30557 * a ^ 20 +
    12849 * a ^ 19 +
    5362 * a ^ 18 +
    2493 * a ^ 17 +
    908 * a ^ 16 +
    384 * a ^ 15 +
    60 * a ^ 14 +
    5 * a ^ 13 +
    1 * a ^ 11 := by
  unfold p15Poly
  ring

/-- `cDen 2 15 = 191944325532806953155510321788928000`（`= cDen 2 14 × (2¹⁵ − 2) = 5858033496087619885109879808000 × 32766`）。 -/
theorem cDen_two_fifteen : cDen (2 : ℝ) 15 = 191944325532806953155510321788928000 := by
  rw [cDen_fifteen_eq, cDen_fourteen_eq, cDen_thirteen_eq, cDen_twelve_eq, cDen_eleven_eq,
    cDen_ten_eq, cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq, cDen_five_eq,
    cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₅ = 1/15`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s15 : s15Closed 2 1 = 1 / 15 := by
  unfold s15Closed p15Poly
  rw [cDen_two_fifteen]
  norm_num

/-- 第 15 阶的冗余因子：`cDen a 15 = a^11 · (a^3 Q₁₅)`（分子前置幂次 `p(15) = 11`）。 -/
theorem cDen_fifteen_slack (a : ℝ) : cDen a 15 = a ^ 11 * (a ^ 3 * unitPart a 15) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- **第 15 阶约简分母（清分母形式）**：`s₁₅ · (a^3 Q₁₅) = 8 b¹⁴ P₁₅`。 -/
theorem s15_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s15Closed a b * (a ^ 3 * unitPart a 15) = 8 * b ^ 14 * p15Poly a := by
  have hQ : unitPart a 15 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 15
  have hc : cDen a 15 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden := s15_denom a b hc
  have hA : s15Closed a b * (a ^ 11 * (a ^ 3 * unitPart a 15)) =
      8 * a ^ 11 * b ^ 14 * p15Poly a := by
    rw [← cDen_fifteen_slack]
    exact hden
  have hB : a ^ 11 * (s15Closed a b * (a ^ 3 * unitPart a 15)) =
      a ^ 11 * (8 * b ^ 14 * p15Poly a) := by
    calc a ^ 11 * (s15Closed a b * (a ^ 3 * unitPart a 15))
        = s15Closed a b * (a ^ 11 * (a ^ 3 * unitPart a 15)) := by ring
      _ = 8 * a ^ 11 * b ^ 14 * p15Poly a := hA
      _ = a ^ 11 * (8 * b ^ 14 * p15Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 11 ha) hB

/-- **第 15 阶约简分母（除法形式）**：`s₁₅ = (8 b¹⁴ P₁₅) / (a^3 Q₁₅)`。 -/
theorem s15_reduced (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s15Closed a b = (8 * b ^ 14 * p15Poly a) / (a ^ 3 * unitPart a 15) := by
  have hQ : unitPart a 15 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 15
  have hden : a ^ 3 * unitPart a 15 ≠ 0 := mul_ne_zero (pow_ne_zero 3 ha) hQ
  rw [eq_div_iff hden]
  exact s15_reduced_cleared a b ha h1 hm

/-- 打包判决。 -/
theorem koenigs_fifteenth_verdict :
    cDen (2 : ℝ) 15 = 191944325532806953155510321788928000 ∧ s15Closed 2 1 = 1 / 15 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p15Poly a) ∧
      (∀ a b : ℝ, cDen a 15 ≠ 0 →
        s15Closed a b * cDen a 15 = 8 * a ^ 11 * b ^ 14 * p15Poly a) ∧
      (∀ a b : ℝ, a ≠ 0 → a ≠ 1 → a ≠ -1 →
        s15Closed a b * (a ^ 3 * unitPart a 15) = 8 * b ^ 14 * p15Poly a) :=
  ⟨cDen_two_fifteen, witness_s15, fun a ha => p15Poly_pos_of_nonneg a ha,
    fun a b hc => s15_denom a b hc, fun a b h1 h2 h3 => s15_reduced_cleared a b h1 h2 h3⟩

end MUFPF.KoenigsFifteenth
