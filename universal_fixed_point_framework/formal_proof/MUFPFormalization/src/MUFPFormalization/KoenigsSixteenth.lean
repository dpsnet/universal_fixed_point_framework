/-
  MUFPF · 第 380 批：十六阶系数闭式（P16 成形，`n = 16` 入链）

  接第 377 批（`KoenigsFifteenth`：`s₁₅ · cDen a 15 = 8 a¹¹ b¹⁴ P₁₅(a)`）。本批：

    s₁₆ · cDen a 16 = −1 a^11 b^15 P₁₆(a)

  分子 **93 项**、最高次 94（缺 `a^93`，即「缺 `a^{d−1}`」第**十二**个连续阶；**另缺 `a^1`**）、
  常数项 `1`；`P₁₆(1) = 1307674368000 = 15!`，带前置 `−1` 时 `= −1307674368000 = −15!`
  （阶乘族 `n = 2..16` **十五档全中**）；首项系数 `9694845 = C₁₅`，带前置时 `−9694845 = −C₁₅`
  （Catalan 族 `n = 5..16` **连续十二阶**）。`P₁₆(−1) = 259459200`，前置后 `−259459200`。
  `cDen 2 16 = 12578879429466970868093213428115607552000`（`= cDen 2 15 × 65534`，`65534 = 2¹⁶ − 2`）；`s₁₆(2, 1) = −1/16`（`(−1)^{n+1}/n` 族一致）。

  前置幂序推进（第四条新数据，**不是**公式）：
  `p(2..16) = 0,1,1,3,3,4,4,7,7,8,8,10,10,11,11` —— 增量在奇数阶为 `1,2,1,3,1,2,1`、在偶数阶恒 `0`（第 15 个连续阶）；
  故 `p(16) = 11 = p(15)`（第二个「偶数阶增量 0」连续出现）。约简分母 `a^{n−1−p(n)} · unitPart a n`：
  `n = 16 → a^4 Q₁₆`，次数账 `120 − 11 = 109 = 4 + 105`。

  `c_n` 序列（带符号）首次出现 `−1`：`c(12..16) = −2, 4, −4, 8, −1`；符号律 `c_n = (−1)^{n+1}|c_n|` 在 `n = 12..16`
  五档全中，但 `|c₁₆| = 1` 是 `n = 7` 之后第一次回到 1 —— 只记录，不解释。

  先证伪通道（与第 374／377 批同口径，四条全过）：
  ① 递推 `s_n (a^n − a) = −Σ_{k<n} s_k C(k, n−k) a^{2k−n} b^{n−k}` 从 `s₁ = 1` 重建，先复现 **P₁₂（47 项 / 常数 1 /
     首项 29393）、P₁₃（56 项 / 常数 7 / 首项 52003）、P₁₄（68 项 / 常数 1 / 首项 185725）、P₁₅（79 项 / 常数 1 / 首项 334305）
     逐项全等**，再取 `n = 16` —— 同一条脚本同一口径；
  ② 清分母恒等式符号精确相等（`8` 项和，∏ 形式；见 `s16_cleared`；脚本按整数多项式逐项核）；
  ③ 4 组有理点（`(2,1)`、`(3,2)`、`(5,3)`、`(7,4)`）走**独立的 x 幂级数通道**（`Fraction` 精确，直接解
     `σ(φ(x)) = a σ(x)` 的逐次系数，不借二项式公式），`s₁₄`／`s₁₆` 与闭式精确相等；
  ④ 四条端点族对钉：`−1·P₁₆(1) = −15!`、`−1·9694845 = −C₁₅`、缺 `a^1` 与 `a^93`、`cDen 2 16 = cDen 2 15 × 65534`。

  诚实标价：`P_n(a)` 通项仍未给（五条数据族都还只是数据）；命题 B（`n = 16`）的 Lean 侧 `IsCoprime` 全未做
  （本批只是分子对象，与 374／377 同一步位）；双缺项（`a^1` 与 `a^{d−1}`）至此**连续三阶**（15／16），仍**不解释、只记录**；
  `a = −1` 处零点阶、复域、`a < −1` 均未覆盖；`ring` 在 `94` 次稠密恒等式上耗时上升，属本批唯一工程新账。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifteenth
import MUFPFormalization.KoenigsDenomMinimal

namespace MUFPF.KoenigsSixteenth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh MUFPF.KoenigsTwelfth MUFPF.KoenigsThirteenth
open MUFPF.KoenigsFourteenth MUFPF.KoenigsFifteenth MUFPF.KoenigsDenomMinimal

/-- 第十六阶系数分子的 `a` 部分（第 380 批由递推生成器产出，93 项；常数项 1；缺 `a^1` 与 `a^93`；系数全正）。 -/
def p16Poly (a : ℝ) : ℝ :=
    9694845 * a ^ 94 +
    4345965 * a ^ 92 +
    12034980 * a ^ 91 +
    24107105 * a ^ 90 +
    41788125 * a ^ 89 +
    71125246 * a ^ 88 +
    110744103 * a ^ 87 +
    172885104 * a ^ 86 +
    251264284 * a ^ 85 +
    365461257 * a ^ 84 +
    506928474 * a ^ 83 +
    713897830 * a ^ 82 +
    979471337 * a ^ 81 +
    1361522520 * a ^ 80 +
    1844134585 * a ^ 79 +
    2473987169 * a ^ 78 +
    3190494839 * a ^ 77 +
    4058997877 * a ^ 76 +
    5055747368 * a ^ 75 +
    6263283514 * a ^ 74 +
    7660514228 * a ^ 73 +
    9315552016 * a ^ 72 +
    11200713364 * a ^ 71 +
    13362233104 * a ^ 70 +
    15721432380 * a ^ 69 +
    18293747107 * a ^ 68 +
    20979620661 * a ^ 67 +
    23769328073 * a ^ 66 +
    26592264399 * a ^ 65 +
    29484226947 * a ^ 64 +
    32395057234 * a ^ 63 +
    35366226097 * a ^ 62 +
    38270833976 * a ^ 61 +
    41086628705 * a ^ 60 +
    43646272379 * a ^ 59 +
    45911667063 * a ^ 58 +
    47738285182 * a ^ 57 +
    49140804269 * a ^ 56 +
    50050966767 * a ^ 55 +
    50545935827 * a ^ 54 +
    50603856297 * a ^ 53 +
    50294578148 * a ^ 52 +
    49597180678 * a ^ 51 +
    48516197552 * a ^ 50 +
    47002569489 * a ^ 49 +
    45088066856 * a ^ 48 +
    42776191770 * a ^ 47 +
    40159226136 * a ^ 46 +
    37305395857 * a ^ 45 +
    34336955580 * a ^ 44 +
    31319503274 * a ^ 43 +
    28344068440 * a ^ 42 +
    25427680269 * a ^ 41 +
    22611044223 * a ^ 40 +
    19891125207 * a ^ 39 +
    17303781925 * a ^ 38 +
    14855602650 * a ^ 37 +
    12594671663 * a ^ 36 +
    10546515375 * a ^ 35 +
    8730699065 * a ^ 34 +
    7154681812 * a ^ 33 +
    5805939437 * a ^ 32 +
    4663292946 * a ^ 31 +
    3703007295 * a ^ 30 +
    2896430575 * a ^ 29 +
    2225634573 * a ^ 28 +
    1678971557 * a ^ 27 +
    1244010311 * a ^ 26 +
    905307672 * a ^ 25 +
    649843420 * a ^ 24 +
    460634228 * a ^ 23 +
    322537000 * a ^ 22 +
    222209840 * a ^ 21 +
    148998658 * a ^ 20 +
    97187960 * a ^ 19 +
    60677013 * a ^ 18 +
    36629467 * a ^ 17 +
    21366777 * a ^ 16 +
    12589641 * a ^ 15 +
    7294276 * a ^ 14 +
    4077913 * a ^ 13 +
    2139582 * a ^ 12 +
    1020826 * a ^ 11 +
    434349 * a ^ 10 +
    196460 * a ^ 9 +
    70904 * a ^ 8 +
    30403 * a ^ 7 +
    11622 * a ^ 6 +
    3509 * a ^ 5 +
    1149 * a ^ 4 +
    60 * a ^ 3 +
    5 * a ^ 2 +
    1

/-- 累积分母的十六阶展开。 -/
theorem cDen_sixteen_eq (a : ℝ) : cDen a 16 = (a ^ 16 - a) * cDen a 15 := by
  have h := cDen_succ a (n := 15) (by norm_num)
  simpa using h

/-- 十六阶形式系数的分数闭式（第 380 批由递推取得，经 `n = 12, 13, 14, 15` 四档逐项反校）。 -/
noncomputable def s16Closed (a b : ℝ) : ℝ :=
  -1 * a ^ 11 * b ^ 15 * p16Poly a / cDen a 16

/-- 第 16 阶：通分后为 `−1 a^11 b¹⁵ P16(a)`。 -/
theorem s16_denom (a b : ℝ) (hc : cDen a 16 ≠ 0) :
    s16Closed a b * cDen a 16 = -1 * a ^ 11 * b ^ 15 * p16Poly a := by
  unfold s16Closed
  field_simp

/-- `P16` 在 `a ≥ 0` 上恒正（93 项系数全正、常数项 1，故 `P16 ≥ 1`）。 -/
theorem p16Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p16Poly a := by
  unfold p16Poly
  positivity

/-- 十六阶 Gauss 关系（**清分母形式**，不含除法）：
`s₁₆ · cDen 16 = −1 a^11 b¹⁵ P16`，故清分母后
`−1 a^11 b¹⁵ P16 = −(Σ_{n=8}^{15} Num_n · C(n, 16−n) · a^{2n−16} · b^{16−n} · Π_{k=n+1}^{15}(a^k − a))`。
逐阶系数一律由脚本从残余方程重算（第 344 批的血债：漏 `a^1` 一次）。 -/
theorem s16_cleared (a b : ℝ) :
    -1 * a ^ 11 * b ^ 15 * p16Poly a =
-(        (-a ^ 4 * b ^ 7 * p8Poly a) * (1 * b ^ 8) * ((a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a) * (a ^ 15 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (36 * a ^ 2 * b ^ 7) * ((a ^ 10 - a) * (a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a) * (a ^ 15 - a)) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (210 * a ^ 4 * b ^ 6) * ((a ^ 11 - a) * (a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a) * (a ^ 15 - a)) +
        (4 * a ^ 8 * b ^ 10 * p11Poly a) * (462 * a ^ 6 * b ^ 5) * ((a ^ 12 - a) * (a ^ 13 - a) * (a ^ 14 - a) * (a ^ 15 - a)) +
        (-2 * a ^ 8 * b ^ 11 * p12Poly a) * (495 * a ^ 8 * b ^ 4) * ((a ^ 13 - a) * (a ^ 14 - a) * (a ^ 15 - a)) +
        (4 * a ^ 10 * b ^ 12 * p13Poly a) * (286 * a ^ 10 * b ^ 3) * ((a ^ 14 - a) * (a ^ 15 - a)) +
        (-4 * a ^ 10 * b ^ 13 * p14Poly a) * (91 * a ^ 12 * b ^ 2) * ((a ^ 15 - a)) +
        (8 * a ^ 11 * b ^ 14 * p15Poly a) * (15 * a ^ 14 * b ^ 1)) := by
  unfold p16Poly p15Poly p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly
  ring

/-- 十六阶闭式满足逐阶方程（除法形式），写法沿用第 345／348／374／377 批：先 `hL` 把
`s16Closed · (a¹⁶ − a)` 约成 `−1 a^11 b¹⁵ P16 / cDen a 15`（否则 `field_simp` 一次清 15 级嵌套分母会把
`a¹⁶ − a` 留在分子里）。 -/
theorem s16_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0) (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0) (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) (h11 : a ^ 11 - 1 ≠ 0) (h12 : a ^ 12 - 1 ≠ 0) (h13 : a ^ 13 - 1 ≠ 0) (h14 : a ^ 14 - 1 ≠ 0) (h15 : a ^ 15 - 1 ≠ 0) :
    s16Closed a b * (a ^ 16 - a) =
-(
        s8Closed a b * (1 * b ^ 8) +
        s9Closed a b * (36 * a ^ 2 * b ^ 7) +
        s10Closed a b * (210 * a ^ 4 * b ^ 6) +
        s11Closed a b * (462 * a ^ 6 * b ^ 5) +
        s12Closed a b * (495 * a ^ 8 * b ^ 4) +
        s13Closed a b * (286 * a ^ 10 * b ^ 3) +
        s14Closed a b * (91 * a ^ 12 * b ^ 2) +
        s15Closed a b * (15 * a ^ 14 * b ^ 1)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have h16ne : a ^ 16 - a ≠ 0 := by
    have he : a ^ 16 - a = a * (a ^ 15 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h15
  have hL : s16Closed a b * (a ^ 16 - a) = -1 * a ^ 11 * b ^ 15 * p16Poly a / cDen a 15 := by
    have hAd : s16Closed a b = -1 * a ^ 11 * b ^ 15 * p16Poly a / cDen a 16 := rfl
    rw [hAd, cDen_sixteen_eq]
    field_simp
  have h15' : s15Closed a b = 8 * a ^ 11 * b ^ 14 * p15Poly a / cDen a 15 := rfl
  have h14' : s14Closed a b = -4 * a ^ 10 * b ^ 13 * p14Poly a / cDen a 14 := rfl
  have h13' : s13Closed a b = 4 * a ^ 10 * b ^ 12 * p13Poly a / cDen a 13 := rfl
  have h12' : s12Closed a b = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12 := rfl
  have hE : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
  have hT : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9' : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8' : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  rw [hL, h15', h14', h13', h12', hE, hT, h9', h8']
  rw [
      show cDen a 15 = (a ^ 15 - a) * cDen a 14 from by
        have := cDen_succ a (n := 14) (by norm_num); simpa using this,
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
  unfold p16Poly p15Poly p14Poly p13Poly p12Poly p11Poly p10Poly p9Poly p8Poly
  ring_nf

/-- 十六阶系数的零点刻画（未化简的析取形）。 -/
theorem s16Closed_eq_zero_iff (a b : ℝ) :
    s16Closed a b = 0 ↔ (-1 * a ^ 11 * b ^ 15 * p16Poly a = 0 ∨ cDen a 16 = 0) := by
  unfold s16Closed
  exact div_eq_zero_iff

/-- `a > 0` 档十六阶系数非零（`a = 0` 时分子与分母同为 0，故须 `a ≠ 0`）。 -/
theorem s16Closed_ne_zero_of_pos (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0)
    (hc : cDen a 16 ≠ 0) : s16Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := ne_of_gt ha
  have hp : 0 < p16Poly a := p16Poly_pos_of_nonneg a (le_of_lt ha)
  have hprod : -1 * a ^ 11 * b ^ 15 * p16Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (-1 : ℝ) ≠ 0) (pow_ne_zero 11 ha0))
        (pow_ne_zero 15 hb))
      (ne_of_gt hp)
  intro hz
  have h := s16_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：`a^11 × P16` 的首项 `9694845 a^105`；带前置 `−1` 时首项系数 `= −9694845`。 -/
theorem s16_lead_coeff (a : ℝ) :
    a ^ 11 * p16Poly a =
    9694845 * a ^ 105 +
    4345965 * a ^ 103 +
    12034980 * a ^ 102 +
    24107105 * a ^ 101 +
    41788125 * a ^ 100 +
    71125246 * a ^ 99 +
    110744103 * a ^ 98 +
    172885104 * a ^ 97 +
    251264284 * a ^ 96 +
    365461257 * a ^ 95 +
    506928474 * a ^ 94 +
    713897830 * a ^ 93 +
    979471337 * a ^ 92 +
    1361522520 * a ^ 91 +
    1844134585 * a ^ 90 +
    2473987169 * a ^ 89 +
    3190494839 * a ^ 88 +
    4058997877 * a ^ 87 +
    5055747368 * a ^ 86 +
    6263283514 * a ^ 85 +
    7660514228 * a ^ 84 +
    9315552016 * a ^ 83 +
    11200713364 * a ^ 82 +
    13362233104 * a ^ 81 +
    15721432380 * a ^ 80 +
    18293747107 * a ^ 79 +
    20979620661 * a ^ 78 +
    23769328073 * a ^ 77 +
    26592264399 * a ^ 76 +
    29484226947 * a ^ 75 +
    32395057234 * a ^ 74 +
    35366226097 * a ^ 73 +
    38270833976 * a ^ 72 +
    41086628705 * a ^ 71 +
    43646272379 * a ^ 70 +
    45911667063 * a ^ 69 +
    47738285182 * a ^ 68 +
    49140804269 * a ^ 67 +
    50050966767 * a ^ 66 +
    50545935827 * a ^ 65 +
    50603856297 * a ^ 64 +
    50294578148 * a ^ 63 +
    49597180678 * a ^ 62 +
    48516197552 * a ^ 61 +
    47002569489 * a ^ 60 +
    45088066856 * a ^ 59 +
    42776191770 * a ^ 58 +
    40159226136 * a ^ 57 +
    37305395857 * a ^ 56 +
    34336955580 * a ^ 55 +
    31319503274 * a ^ 54 +
    28344068440 * a ^ 53 +
    25427680269 * a ^ 52 +
    22611044223 * a ^ 51 +
    19891125207 * a ^ 50 +
    17303781925 * a ^ 49 +
    14855602650 * a ^ 48 +
    12594671663 * a ^ 47 +
    10546515375 * a ^ 46 +
    8730699065 * a ^ 45 +
    7154681812 * a ^ 44 +
    5805939437 * a ^ 43 +
    4663292946 * a ^ 42 +
    3703007295 * a ^ 41 +
    2896430575 * a ^ 40 +
    2225634573 * a ^ 39 +
    1678971557 * a ^ 38 +
    1244010311 * a ^ 37 +
    905307672 * a ^ 36 +
    649843420 * a ^ 35 +
    460634228 * a ^ 34 +
    322537000 * a ^ 33 +
    222209840 * a ^ 32 +
    148998658 * a ^ 31 +
    97187960 * a ^ 30 +
    60677013 * a ^ 29 +
    36629467 * a ^ 28 +
    21366777 * a ^ 27 +
    12589641 * a ^ 26 +
    7294276 * a ^ 25 +
    4077913 * a ^ 24 +
    2139582 * a ^ 23 +
    1020826 * a ^ 22 +
    434349 * a ^ 21 +
    196460 * a ^ 20 +
    70904 * a ^ 19 +
    30403 * a ^ 18 +
    11622 * a ^ 17 +
    3509 * a ^ 16 +
    1149 * a ^ 15 +
    60 * a ^ 14 +
    5 * a ^ 13 +
    1 * a ^ 11 := by
  unfold p16Poly
  ring

/-- `cDen 2 16 = 12578879429466970868093213428115607552000`（`= cDen 2 15 × (2¹⁶ − 2) = 191944325532806953155510321788928000 × 65534`）。 -/
theorem cDen_two_sixteen : cDen (2 : ℝ) 16 = 12578879429466970868093213428115607552000 := by
  rw [cDen_sixteen_eq, cDen_fifteen_eq, cDen_fourteen_eq, cDen_thirteen_eq, cDen_twelve_eq,
    cDen_eleven_eq, cDen_ten_eq, cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq,
    cDen_five_eq, cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₆ = −1/16`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s16 : s16Closed 2 1 = -1 / 16 := by
  unfold s16Closed p16Poly
  rw [cDen_two_sixteen]
  norm_num

/-- 第 16 阶的冗余因子：`cDen a 16 = a^11 · (a^4 Q₁₆)`（分子前置幂次 `p(16) = 11`）。 -/
theorem cDen_sixteen_slack (a : ℝ) : cDen a 16 = a ^ 11 * (a ^ 4 * unitPart a 16) := by
  rw [cDen_eq_pow_mul_unit]
  ring

/-- **第 16 阶约简分母（清分母形式）**：`s₁₆ · (a^4 Q₁₆) = −1 b¹⁵ P₁₆`。 -/
theorem s16_reduced_cleared (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s16Closed a b * (a ^ 4 * unitPart a 16) = -1 * b ^ 15 * p16Poly a := by
  have hQ : unitPart a 16 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 16
  have hc : cDen a 16 ≠ 0 := by
    rw [cDen_eq_pow_mul_unit]
    exact mul_ne_zero (pow_ne_zero _ ha) hQ
  have hden := s16_denom a b hc
  have hA : s16Closed a b * (a ^ 11 * (a ^ 4 * unitPart a 16)) =
      -1 * a ^ 11 * b ^ 15 * p16Poly a := by
    rw [← cDen_sixteen_slack]
    exact hden
  have hB : a ^ 11 * (s16Closed a b * (a ^ 4 * unitPart a 16)) =
      a ^ 11 * (-1 * b ^ 15 * p16Poly a) := by
    calc a ^ 11 * (s16Closed a b * (a ^ 4 * unitPart a 16))
        = s16Closed a b * (a ^ 11 * (a ^ 4 * unitPart a 16)) := by ring
      _ = -1 * a ^ 11 * b ^ 15 * p16Poly a := hA
      _ = a ^ 11 * (-1 * b ^ 15 * p16Poly a) := by ring
  exact mul_left_cancel₀ (pow_ne_zero 11 ha) hB

/-- **第 16 阶约简分母（除法形式）**：`s₁₆ = (−1 b¹⁵ P₁₆) / (a^4 Q₁₆)`。 -/
theorem s16_reduced (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s16Closed a b = (-1 * b ^ 15 * p16Poly a) / (a ^ 4 * unitPart a 16) := by
  have hQ : unitPart a 16 ≠ 0 := unitPart_ne_zero_of_ne_pm_one a h1 hm 16
  have hden : a ^ 4 * unitPart a 16 ≠ 0 := mul_ne_zero (pow_ne_zero 4 ha) hQ
  rw [eq_div_iff hden]
  exact s16_reduced_cleared a b ha h1 hm

/-- 打包判决。 -/
theorem koenigs_sixteenth_verdict :
    cDen (2 : ℝ) 16 = 12578879429466970868093213428115607552000 ∧ s16Closed 2 1 = -1 / 16 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p16Poly a) ∧
      (∀ a b : ℝ, cDen a 16 ≠ 0 →
        s16Closed a b * cDen a 16 = -1 * a ^ 11 * b ^ 15 * p16Poly a) ∧
      (∀ a b : ℝ, a ≠ 0 → a ≠ 1 → a ≠ -1 →
        s16Closed a b * (a ^ 4 * unitPart a 16) = -1 * b ^ 15 * p16Poly a) :=
  ⟨cDen_two_sixteen, witness_s16, fun a ha => p16Poly_pos_of_nonneg a ha,
    fun a b hc => s16_denom a b hc, fun a b h1 h2 h3 => s16_reduced_cleared a b h1 h2 h3⟩

end MUFPF.KoenigsSixteenth
