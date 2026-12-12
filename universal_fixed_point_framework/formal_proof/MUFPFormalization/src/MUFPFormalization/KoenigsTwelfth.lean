/-
  MUFPF · 第 345 批：十二阶系数闭式（P12 成形，`n = 12` 入链）

  接第 344 批（`n = 11`：`s₁₁ · cDen a 11 = 4 a⁸ b¹⁰ P₁₁`）。本批：

    s₁₂ · cDen a 12 = −2 a⁸ b¹¹ P₁₂(a)

  分子 **47 项**、最高次 47（只缺 `a^46` 一项）、常数项 `1`；
  `P₁₂(1) = 19958400`，带前置 `−2` 时 `= −11! = −39916800`（与 `n = 2..11` 的阶乘族连续）；
  `P₁₂(−1) = -166320`；`cDen 2 12 = 43661738807160513177600`；`s₁₂(2, 1) = −1/12`（`(−1)^{n+1}/n` 族一致）。

  先证伪的通道（与第 344 批同口径）：
  ① `s₂..s₁₁` 按残余方程独立重建，**十档逐项与已入库 Lean 分子全等**（脚本 `ALL_MATCH_2_11 = True`）；
  ② 前置幂序 `0,1,1,3,3,4,4,7,7,8,8`（`n = 2..12`）——本批新增 `n = 12` 的 `a⁸ b¹¹`（`a` 幂与 `n = 11` 同为 8）；
  ③ 清分母恒等式先 sympy 精确核 `CLEARED_DIFF_IS_ZERO = True` 再落 Lean；除法形式 `DIVIDED_DIFF_IS_ZERO = True`；
  ④ 6 组随机精确有理 `(a, b)` 的递推残差 0（`Fraction` 算术，见 §293）。

  三条结构观察（观察级，不升格为公式）：
  · 首项系数 `(−1)^{n+1} C_{n−1}`（Catalan）—— `n = 5..12` **连续八阶**；
  · 前置×核心在 `a = 1` 取 `(−1)^{n+1} (n−1)!` —— `n = 2..12` **十一档全中**；
  · 次高次项系数恒为 0 —— `n = 4..12` **连续九阶**。

  诚实标价：仍只覆盖一个阶；`P_n(a)` 通项仍未给（三条数据族都到八至十一档，仍是数据）；
  `cDen` 最小性仍未证；`P₁₂` 负支零点未谈；复域与 `a < −1` 未覆盖。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsEleventh

namespace MUFPF.KoenigsTwelfth

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth MUFPF.KoenigsEleventh

/-- 第十二阶系数分子的 `a` 部分（第 345 批由 sympy 生成的 Lean 文本，47 项）。 -/
def p12Poly (a : ℝ) : ℝ :=
    29393 * a ^ 47 +
    12597 * a ^ 45 +
    33592 * a ^ 44 +
    63427 * a ^ 43 +
    100555 * a ^ 42 +
    152698 * a ^ 41 +
    202709 * a ^ 40 +
    267397 * a ^ 39 +
    318305 * a ^ 38 +
    400179 * a ^ 37 +
    490165 * a ^ 36 +
    673985 * a ^ 35 +
    795600 * a ^ 34 +
    914277 * a ^ 33 +
    975468 * a ^ 32 +
    1042223 * a ^ 31 +
    1079494 * a ^ 30 +
    1150747 * a ^ 29 +
    1195779 * a ^ 28 +
    1246128 * a ^ 27 +
    1238900 * a ^ 26 +
    1166330 * a ^ 25 +
    1046763 * a ^ 24 +
    945490 * a ^ 23 +
    827610 * a ^ 22 +
    746807 * a ^ 21 +
    652180 * a ^ 20 +
    562725 * a ^ 19 +
    449760 * a ^ 18 +
    343722 * a ^ 17 +
    250290 * a ^ 16 +
    181672 * a ^ 15 +
    136447 * a ^ 14 +
    99679 * a ^ 13 +
    68383 * a ^ 12 +
    45023 * a ^ 11 +
    24144 * a ^ 10 +
    12969 * a ^ 9 +
    7026 * a ^ 8 +
    4028 * a ^ 7 +
    2603 * a ^ 6 +
    812 * a ^ 5 +
    224 * a ^ 4 +
    49 * a ^ 3 +
    42 * a ^ 2 +
    3 * a +
    1

/-- 累积分母的十二阶展开。 -/
theorem cDen_twelve_eq (a : ℝ) : cDen a 12 = (a ^ 12 - a) * cDen a 11 := by
  have h := cDen_succ a (n := 11) (by norm_num)
  simpa using h

/-- 十二阶形式系数的分数闭式（第 345 批 sympy 求得，经 `n ≤ 11` 全档交叉验证）。 -/
noncomputable def s12Closed (a b : ℝ) : ℝ :=
  -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12

/-- 第 12 阶：通分后为 `−2 a⁸ b¹¹ P12(a)`。 -/
theorem s12_denom (a b : ℝ) (hc : cDen a 12 ≠ 0) :
    s12Closed a b * cDen a 12 = -2 * a ^ 8 * b ^ 11 * p12Poly a := by
  unfold s12Closed
  field_simp

/-- `P12` 在 `a ≥ 0` 上恒正（47 项系数全正、常数项 1，故 `P12 ≥ 1`）。 -/
theorem p12Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p12Poly a := by
  unfold p12Poly
  positivity

/-- 十二阶 Gauss 关系（**清分母形式**，不含除法）：
`s₁₂ · cDen 12 = −2 a⁸ b¹¹ P12`，两侧同乘 `cDen 11 / cDen n` 的分母补齐后整体相加，
`s12_cleared` 断言 `−2 a⁸ b¹¹ P12 = −(Σ_{n=6}^{11} Num_n · C_n · Π_n)`，
其中 `Π_n = ∏_{k=n+1}^{11}(a^k − a)`，`C_n = C(n, 12−n) · a^{2n−12} · b^{12−n}`。
逐阶系数一律由脚本从残余方程重算（第 344 批的血债：漏 `a¹` 一次，本批先把清分母恒等式交 sympy 核过）。 -/
theorem s12_cleared (a b : ℝ) :
    -2 * a ^ 8 * b ^ 11 * p12Poly a =
-(-2 * a ^ 3 * b ^ 5 * (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) * (1 * b ^ 6) * ((a ^ 7 - a) * (a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a)) +
        (4 * a ^ 4 * b ^ 6 * p7Poly a) * (21 * a ^ 2 * b ^ 5) * ((a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a)) +
        (-a ^ 4 * b ^ 7 * p8Poly a) * (70 * a ^ 4 * b ^ 4) * ((a ^ 9 - a) * (a ^ 10 - a) * (a ^ 11 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (84 * a ^ 6 * b ^ 3) * ((a ^ 10 - a) * (a ^ 11 - a)) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (45 * a ^ 8 * b ^ 2) * ((a ^ 11 - a)) +
        (4 * a ^ 8 * b ^ 10 * p11Poly a) * (11 * a ^ 10 * b)) := by
  unfold p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring

/-- 十二阶闭式满足逐阶方程（除法形式）：
`s₁₂ (a¹² − a) = −(s₆ b⁶ + 21 s₇ a² b⁵ + 70 s₈ a⁴ b⁴ + 84 s₉ a⁶ b³ + 45 s₁₀ a⁸ b² + 11 s₁₁ a¹⁰ b)`。

写法沿用第 344 批：先 `hL` 把 `s12Closed · (a¹² − a)` 约成 `−2 a⁸ b¹¹ P12 / cDen a 11`
（否则 `field_simp` 一次清 11 级嵌套分母会把 `a¹² − a` 留在分子里）。 -/
theorem s12_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0)
    (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) (h11 : a ^ 11 - 1 ≠ 0) :
    s12Closed a b * (a ^ 12 - a) =
-(s6Closed a b * (1 * b ^ 6) +
        s7Closed a b * (21 * a ^ 2 * b ^ 5) +
        s8Closed a b * (70 * a ^ 4 * b ^ 4) +
        s9Closed a b * (84 * a ^ 6 * b ^ 3) +
        s10Closed a b * (45 * a ^ 8 * b ^ 2) +
        s11Closed a b * (11 * a ^ 10 * b)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have h12ne : a ^ 12 - a ≠ 0 := by
    have he : a ^ 12 - a = a * (a ^ 11 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h11
  have hL : s12Closed a b * (a ^ 12 - a) = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 11 := by
    have hAd : s12Closed a b = -2 * a ^ 8 * b ^ 11 * p12Poly a / cDen a 12 := rfl
    rw [hAd, cDen_twelve_eq]
    field_simp
  have hE : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
  have hT : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9 : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8 : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7 : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6 : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  rw [hL, hE, hT, h9, h8, h7, h6]
  rw [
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
  unfold p12Poly p11Poly p10Poly p9Poly p8Poly p7Poly
  ring_nf

/-- 十二阶系数的零点刻画（未化简的析取形）。 -/
theorem s12Closed_eq_zero_iff (a b : ℝ) :
    s12Closed a b = 0 ↔ (-2 * a ^ 8 * b ^ 11 * p12Poly a = 0 ∨ cDen a 12 = 0) := by
  unfold s12Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档十二阶系数非零（`cDen a 12 ≠ 0` 排除 `a = 0`）。 -/
theorem s12Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 12 ≠ 0) : s12Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 12 (by norm_num))
  have hp : 0 < p12Poly a := p12Poly_pos_of_nonneg a ha
  have hprod : -2 * a ^ 8 * b ^ 11 * p12Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (-2 : ℝ) ≠ 0) (pow_ne_zero 8 ha0))
        (pow_ne_zero 11 hb))
      (ne_of_gt hp)
  intro hz
  have h := s12_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `29393 a^55`；带前置 `−2` 时首项系数 `= −58786`。 -/
theorem s12_lead_coeff (a : ℝ) :
    a ^ 8 * p12Poly a =
    29393 * a ^ 55 +
    12597 * a ^ 53 +
    33592 * a ^ 52 +
    63427 * a ^ 51 +
    100555 * a ^ 50 +
    152698 * a ^ 49 +
    202709 * a ^ 48 +
    267397 * a ^ 47 +
    318305 * a ^ 46 +
    400179 * a ^ 45 +
    490165 * a ^ 44 +
    673985 * a ^ 43 +
    795600 * a ^ 42 +
    914277 * a ^ 41 +
    975468 * a ^ 40 +
    1042223 * a ^ 39 +
    1079494 * a ^ 38 +
    1150747 * a ^ 37 +
    1195779 * a ^ 36 +
    1246128 * a ^ 35 +
    1238900 * a ^ 34 +
    1166330 * a ^ 33 +
    1046763 * a ^ 32 +
    945490 * a ^ 31 +
    827610 * a ^ 30 +
    746807 * a ^ 29 +
    652180 * a ^ 28 +
    562725 * a ^ 27 +
    449760 * a ^ 26 +
    343722 * a ^ 25 +
    250290 * a ^ 24 +
    181672 * a ^ 23 +
    136447 * a ^ 22 +
    99679 * a ^ 21 +
    68383 * a ^ 20 +
    45023 * a ^ 19 +
    24144 * a ^ 18 +
    12969 * a ^ 17 +
    7026 * a ^ 16 +
    4028 * a ^ 15 +
    2603 * a ^ 14 +
    812 * a ^ 13 +
    224 * a ^ 12 +
    49 * a ^ 11 +
    42 * a ^ 10 +
    3 * a ^ 9 +
    1 * a ^ 8 := by
  unfold p12Poly
  ring

/-- `cDen 2 12 = 43661738807160513177600`（`= cDen 2 11 × (2¹² − 2) = 10664811628519910400 × 4094`）。 -/
theorem cDen_two_twelve : cDen (2 : ℝ) 12 = 43661738807160513177600 := by
  rw [cDen_twelve_eq, cDen_eleven_eq, cDen_ten_eq, cDen_nine_eq, cDen_eight_eq, cDen_seven_eq,
    cDen_six_eq, cDen_five_eq, cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₂ = −1/12`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s12 : s12Closed 2 1 = -(1 / 12) := by
  unfold s12Closed p12Poly
  rw [cDen_two_twelve]
  norm_num

/-- 打包判决。 -/
theorem koenigs_twelfth_verdict :
    cDen (2 : ℝ) 12 = 43661738807160513177600 ∧ s12Closed 2 1 = -(1 / 12) ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p12Poly a) ∧
      (∀ a b : ℝ, cDen a 12 ≠ 0 →
        s12Closed a b * cDen a 12 = -2 * a ^ 8 * b ^ 11 * p12Poly a) :=
  ⟨cDen_two_twelve, witness_s12, fun a ha => p12Poly_pos_of_nonneg a ha,
    fun a b hc => s12_denom a b hc⟩

end MUFPF.KoenigsTwelfth
