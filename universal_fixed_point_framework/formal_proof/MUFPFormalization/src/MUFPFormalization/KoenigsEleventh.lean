/-
  MUFPF · 第 344 批：十一阶系数闭式（P11 首次成形，`n = 11` 入链）

  §332–§334 推到 n ≤ 6，第 336 批七阶，第 337 批八阶，第 338 批九阶，第 342 批十阶；本批十一阶：

    s₁₁ · cDen a 11 = 4 a⁸ b¹⁰ (4199a³⁷ + 1768a³⁵ + 4641a³⁴ + … + 9a + 3)

  分子 **37 项**、最高次 37（只缺 `a³⁶` 一项）、常数项 `3`；`P11(0) = 3`、`P11(−1) = -7560`、
  `P11(1) = 907200`。

  本批把三档先证伪全部跑过再落 Lean：
  ① `s₂..s₁₀` 按 `coeff_residual_general` 独立重建，**九档逐项与已入库 Lean 分子全等**
     （`ALL_MATCH_2_10 = True`）；
  ② `s₁₁` 的递推残差用 6 组随机精确有理 `(a,b)`（含负 `a`、分数 `a`）逐条核，`Fraction` 全程精确，
     0 失败；闭式通道与「用 `s₆..s₁₀` 逐阶方程独立求值」通道对 6/6 一致；
  ③ 前置单项式的 `a` 幂**订正**：`n = 9` 的是 `a⁷ b⁸`（不是过去记的 `a⁴ b⁸`），
     幂序应为 `0,1,1,3,3,4,4,7,7,8`（`n = 2..11`）。旧表把 `n = 9` 记成 `4`，是转录错，
     本次由「以 `a⁴` 提取时 `P₉` 变成 21 项 / 次数 24、与 Lean 的 21 项 / 次数 21 不符」当场逮住。

  三条结构性观察（观察级，均不升格为公式）：
  · 首项系数 = `(−1)^{n+1} C_{n−1}`（Catalan），`n = 5..11` **连续七阶**：`14, −42, 132, −429, 1430, −4862, 16796`；
  · 核心多项式在 `a = 1` 的取值 = `(−1)^{n+1} (n−1)!`，`n = 2..11` **十档全中**（`n = 11` 给 `10! = 3628800`）；
  · 次高次项系数恒为 `0`，`n = 4..11` **连续八阶**（`P₄..P₁₁` 都只缺 `a^{d−1}`）。

  诚实标价：仍只覆盖一个阶；`P_n(a)` 的通项仍未给（虽说「次高次为零」「`P_n(1)`」两族数据都齐到八至十档，
  仍只是数据，不是闭式）；`cDen` 的「最小」性仍未证；`n = 12` 未推进；复域未覆盖；负支零点未谈。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsTenth

namespace MUFPF.KoenigsEleventh

open MUFPF.KoenigsFifth MUFPF.KoenigsDenom MUFPF.KoenigsFourth
open MUFPF.KoenigsZeroSet MUFPF.KoenigsSeventh MUFPF.KoenigsEighth MUFPF.KoenigsNinth
open MUFPF.KoenigsTenth

/-- 第十一阶系数分子的 `a` 部分（第 344 批由 sympy 生成的 Lean 文本，37 项）。 -/
def p11Poly (a : ℝ) : ℝ :=
  4199 * a ^ 37 +
    1768 * a ^ 35 +
    4641 * a ^ 34 +
    8541 * a ^ 33 +
    13000 * a ^ 32 +
    18694 * a ^ 31 +
    22893 * a ^ 30 +
    27807 * a ^ 29 +
    30251 * a ^ 28 +
    36933 * a ^ 27 +
    48347 * a ^ 26 +
    59242 * a ^ 25 +
    61330 * a ^ 24 +
    63219 * a ^ 23 +
    60319 * a ^ 22 +
    59086 * a ^ 21 +
    57890 * a ^ 20 +
    58183 * a ^ 19 +
    56495 * a ^ 18 +
    49276 * a ^ 17 +
    40485 * a ^ 16 +
    30892 * a ^ 15 +
    25295 * a ^ 14 +
    20135 * a ^ 13 +
    16285 * a ^ 12 +
    12518 * a ^ 11 +
    8238 * a ^ 10 +
    4639 * a ^ 9 +
    2839 * a ^ 8 +
    1567 * a ^ 7 +
    1257 * a ^ 6 +
    616 * a ^ 5 +
    217 * a ^ 4 +
    56 * a ^ 3 +
    35 * a ^ 2 +
    9 * a +
    3

/-- 累积分母的十一阶展开。 -/
theorem cDen_eleven_eq (a : ℝ) : cDen a 11 = (a ^ 11 - a) * cDen a 10 := by
  have h := cDen_succ a (n := 10) (by norm_num)
  simpa using h

/-- 十一阶形式系数的分数闭式（第 344 批 sympy 求得，经 n ≤ 10 全档交叉验证）。 -/
noncomputable def s11Closed (a b : ℝ) : ℝ :=
  4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11

/-- 第 11 阶：通分后为 `4 a⁸ b¹⁰ P11(a)`。 -/
theorem s11_denom (a b : ℝ) (hc : cDen a 11 ≠ 0) :
    s11Closed a b * cDen a 11 = 4 * a ^ 8 * b ^ 10 * p11Poly a := by
  unfold s11Closed
  field_simp

/-- `P11` 在 `a ≥ 0` 上恒正（37 项系数全正、常数项 3，故 `P11 ≥ 3`）。 -/
theorem p11Poly_pos_of_nonneg (a : ℝ) (ha : 0 ≤ a) : 0 < p11Poly a := by
  unfold p11Poly
  positivity

/-- 十一阶 Gauss 关系（**清分母形式**，不含除法）：把 `s₆..s₁₀` 的分子各补齐缺失的 `(a^k − a)` 因子，
归一到 `cDen a 11 / (a¹¹ − a) = cDen a 10` 这一级后整体相加。
`sₙ · cDen n = Num_n`，故 `sₙ · C_n = Num_n · C_n / cDen n`，乘 `Π_n = cDen 10 / cDen n` 即得本式
`4 a⁸ b¹⁰ P11(a) = −(Σ_{n=6}^{10} Num_n · C_n · Π_n)`。

第 344 批的血债：本式首版把 `n = 6` 项的 `a^{2n−11} = a¹` 漏掉（写成 `6 b⁵`），`ring` / `ring_nf` 双双失败，
sympy 反解得「所需 `Π₆`」次数 35（应为 34）、残差因子恰为 `a⁷ b¹⁰ · Q₆(a) · Φ₇(a) · …`，
才定位到漏幂。逐阶系数 `C(n, 11−n) · a^{2n−11} · b^{11−n}` 一律由脚本从 `KoenigsComp` 的
`coeff_residual_general` 重算，不手抄。 -/
theorem s11_cleared (a b : ℝ) :
    4 * a ^ 8 * b ^ 10 * p11Poly a =
      -((-2 * a ^ 3 * b ^ 5 * (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1)) *
          (6 * a * b ^ 5) * ((a ^ 7 - a) * (a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a)) +
        (4 * a ^ 4 * b ^ 6 * p7Poly a) * (35 * a ^ 3 * b ^ 4) *
          ((a ^ 8 - a) * (a ^ 9 - a) * (a ^ 10 - a)) +
        (-a ^ 4 * b ^ 7 * p8Poly a) * (56 * a ^ 5 * b ^ 3) * ((a ^ 9 - a) * (a ^ 10 - a)) +
        (2 * a ^ 7 * b ^ 8 * p9Poly a) * (36 * a ^ 7 * b ^ 2) * (a ^ 10 - a) +
        (-2 * a ^ 7 * b ^ 9 * p10Poly a) * (10 * a ^ 9 * b)) := by
  unfold p11Poly p10Poly p9Poly p8Poly p7Poly
  ring

/-- 十一阶闭式满足逐阶方程（除法形式）：
`s₁₁ (a¹¹ − a) = −(6 a s₆ b⁵ + 35 s₇ a³ b⁴ + 56 s₈ a⁵ b³ + 36 s₉ a⁷ b² + 10 s₁₀ a⁹ b)`。

写法上的两处硬坑（都是本批实测踩出来的）：
① 先把 `s11Closed · (a¹¹ − a)` 单独约成 `4 a⁸ b¹⁰ P11 / cDen a 10`（`hL`），
   否则 `field_simp` 一次清 10 级嵌套分母会把 `a¹¹ − a` 留在分子里，目标与恒等式不等；
② `n = 6` 项必须带 `a¹`（`a^{2n−11}`），漏掉就必失败。
前提写全到 `a` 不是 `1..10` 次单位根（旧批 `s10_recur` 只列 `h5..h9` 仍通过，属偶然消化，
「前提最小化」仍是独立待办）。 -/
theorem s11_recur (a b : ℝ) (ha : a ≠ 0)
    (h1 : a - 1 ≠ 0) (h2 : a ^ 2 - 1 ≠ 0) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0)
    (h5 : a ^ 5 - 1 ≠ 0) (h6 : a ^ 6 - 1 ≠ 0) (h7 : a ^ 7 - 1 ≠ 0) (h8 : a ^ 8 - 1 ≠ 0)
    (h9 : a ^ 9 - 1 ≠ 0) (h10 : a ^ 10 - 1 ≠ 0) :
    s11Closed a b * (a ^ 11 - a) =
      -(s6Closed a b * (6 * a * b ^ 5) + s7Closed a b * (35 * a ^ 3 * b ^ 4) +
        s8Closed a b * (56 * a ^ 5 * b ^ 3) + s9Closed a b * (36 * a ^ 7 * b ^ 2) +
        s10Closed a b * (10 * a ^ 9 * b)) := by
  have ha1 : a ≠ 1 := fun h => h1 (by rw [h]; norm_num)
  have ham : a ≠ -1 := fun h => h2 (by rw [h]; norm_num)
  have hcd10 : cDen a 10 ≠ 0 := cDen_ne_zero_of_ne_pm_one a ha ha1 ham 10
  have h11ne : a ^ 11 - a ≠ 0 := by
    have he : a ^ 11 - a = a * (a ^ 10 - 1) := by ring
    rw [he]
    exact mul_ne_zero ha h10
  have hL : s11Closed a b * (a ^ 11 - a) = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 10 := by
    have hAd : s11Closed a b = 4 * a ^ 8 * b ^ 10 * p11Poly a / cDen a 11 := rfl
    rw [hAd, cDen_eleven_eq]
    field_simp
  have hTd : s10Closed a b = -2 * a ^ 7 * b ^ 9 * p10Poly a / cDen a 10 := rfl
  have h9d : s9Closed a b = 2 * a ^ 7 * b ^ 8 * p9Poly a / cDen a 9 := rfl
  have h8d : s8Closed a b = -a ^ 4 * b ^ 7 * p8Poly a / cDen a 8 := rfl
  have h7d : s7Closed a b = 4 * a ^ 4 * b ^ 6 * p7Poly a / cDen a 7 := rfl
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  rw [hL, hTd, h9d, h8d, h7d, h6d]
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
  unfold p11Poly p10Poly p9Poly p8Poly p7Poly
  ring_nf

/-- 十一阶系数的零点刻画（未化简的析取形）。 -/
theorem s11Closed_eq_zero_iff (a b : ℝ) :
    s11Closed a b = 0 ↔ (4 * a ^ 8 * b ^ 10 * p11Poly a = 0 ∨ cDen a 11 = 0) := by
  unfold s11Closed
  exact div_eq_zero_iff

/-- `a ≥ 0` 档十一阶系数非零（`cDen a 11 ≠ 0` 排除 `a = 0`）。 -/
theorem s11Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0)
    (hc : cDen a 11 ≠ 0) : s11Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (cDen_zero_at_zero 11 (by norm_num))
  have hp : 0 < p11Poly a := p11Poly_pos_of_nonneg a ha
  have hprod : 4 * a ^ 8 * b ^ 10 * p11Poly a ≠ 0 :=
    mul_ne_zero
      (mul_ne_zero (mul_ne_zero (by norm_num : (4 : ℝ) ≠ 0) (pow_ne_zero 8 ha0))
        (pow_ne_zero 10 hb))
      (ne_of_gt hp)
  intro hz
  have h := s11_denom a b hc
  rw [hz, zero_mul] at h
  exact hprod h.symm

/-- 前置因子展开：首项 `4199 a⁴⁵`、总次数 `45`；带前置 `4` 时首项系数 `16796 = C₁₀`。 -/
theorem s11_lead_coeff (a : ℝ) :
    a ^ 8 * p11Poly a =
  4199 * a ^ 45 +
    1768 * a ^ 43 +
    4641 * a ^ 42 +
    8541 * a ^ 41 +
    13000 * a ^ 40 +
    18694 * a ^ 39 +
    22893 * a ^ 38 +
    27807 * a ^ 37 +
    30251 * a ^ 36 +
    36933 * a ^ 35 +
    48347 * a ^ 34 +
    59242 * a ^ 33 +
    61330 * a ^ 32 +
    63219 * a ^ 31 +
    60319 * a ^ 30 +
    59086 * a ^ 29 +
    57890 * a ^ 28 +
    58183 * a ^ 27 +
    56495 * a ^ 26 +
    49276 * a ^ 25 +
    40485 * a ^ 24 +
    30892 * a ^ 23 +
    25295 * a ^ 22 +
    20135 * a ^ 21 +
    16285 * a ^ 20 +
    12518 * a ^ 19 +
    8238 * a ^ 18 +
    4639 * a ^ 17 +
    2839 * a ^ 16 +
    1567 * a ^ 15 +
    1257 * a ^ 14 +
    616 * a ^ 13 +
    217 * a ^ 12 +
    56 * a ^ 11 +
    35 * a ^ 10 +
    9 * a ^ 9 +
    3 * a ^ 8
    := by
  unfold p11Poly
  ring

/-- `cDen 2 11 = 10664811628519910400`（`= cDen 2 10 × (2¹¹ − 2) = 5212517902502400 × 2046`）。 -/
theorem cDen_two_eleven : cDen (2 : ℝ) 11 = 10664811628519910400 := by
  rw [cDen_eleven_eq, cDen_ten_eq, cDen_nine_eq, cDen_eight_eq, cDen_seven_eq, cDen_six_eq,
    cDen_five_eq, cDen_four_eq, cDen_three_eq, cDen_two]
  norm_num

/-- 可积档见证：`a = 2, b = 1` 时 `s₁₁ = 1/11`（与 `(−1)^{n+1}/n` 序列一致）。 -/
theorem witness_s11 : s11Closed 2 1 = 1 / 11 := by
  unfold s11Closed p11Poly
  rw [cDen_two_eleven]
  norm_num

/-- 打包判决。 -/
theorem koenigs_eleventh_verdict :
    cDen (2 : ℝ) 11 = 10664811628519910400 ∧ s11Closed 2 1 = 1 / 11 ∧
      (∀ a : ℝ, 0 ≤ a → 0 < p11Poly a) ∧
      (∀ a b : ℝ, cDen a 11 ≠ 0 →
        s11Closed a b * cDen a 11 = 4 * a ^ 8 * b ^ 10 * p11Poly a) :=
  ⟨cDen_two_eleven, witness_s11, fun a ha => p11Poly_pos_of_nonneg a ha,
    fun a b hc => s11_denom a b hc⟩

end MUFPF.KoenigsEleventh
