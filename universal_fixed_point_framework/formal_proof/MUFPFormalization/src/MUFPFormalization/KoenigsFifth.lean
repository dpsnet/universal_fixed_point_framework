/-
  MUFPF · 第 333 批：Koenigs 系数闭式的通分形式（五阶、六阶）

  承接 `KoenigsFourth.lean`（第 332 批，s₂–s₄ 的 cDen 通分形式）继续把
  「s_n · cDen a n 是多项式」推到五阶、六阶：

    s₅ · cDen a 5 = 2 a³ b⁴ (7a³ + 2a + 3)
    s₆ · cDen a 6 = −2 a³ b⁵ (21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1)

  右端仍是纯多项式，b 的幂恒为 n − 1（与 §273 的「b 是纯标度」一致），
  a 的幂序为 0,1,1,3,3,4,4,7（每两步升一次，与 Catalan 首项系数同步）。
  另给出两阶递推一致性、零点刻画，以及把「a ∉ {0, ±1} ⟹ cDen ≠ 0」
  打包成单一入口的定理（§280.7 第 3 条的清偿入口）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsFourth
import MUFPFormalization.KoenigsRealTrichotomy

namespace MUFPF.KoenigsFifth

open MUFPF.KoenigsFourth MUFPF.KoenigsDenom
open MUFPF.KoenigsRealTrichotomy

/-- 累积分母的五阶展开。 -/
theorem cDen_five_eq (a : ℝ) : cDen a 5 = (a ^ 5 - a) * cDen a 4 := by
  have h := cDen_succ a (n := 4) (by norm_num)
  simpa using h

/-- 累积分母的六阶展开。 -/
theorem cDen_six_eq (a : ℝ) : cDen a 6 = (a ^ 6 - a) * cDen a 5 := by
  have h := cDen_succ a (n := 5) (by norm_num)
  simpa using h

/-- 五阶形式系数的分数闭式（第 333 批 sympy 求得）。 -/
noncomputable def s5Closed (a b : ℝ) : ℝ :=
  2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5

/-- 六阶形式系数的分数闭式（第 333 批 sympy 求得）。 -/
noncomputable def s6Closed (a b : ℝ) : ℝ :=
  -2 * a ^ 3 * b ^ 5 * (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6

/-- 第 5 阶：通分后为 `2 a³ b⁴ (7a³ + 2a + 3)`。 -/
theorem s5_denom (a b : ℝ) (hc : cDen a 5 ≠ 0) :
    s5Closed a b * cDen a 5 = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) := by
  unfold s5Closed
  field_simp

/-- 第 6 阶：通分后为 `−2 a³ b⁵ (21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1)`。 -/
theorem s6_denom (a b : ℝ) (hc : cDen a 6 ≠ 0) :
    s6Closed a b * cDen a 6 =
      -2 * a ^ 3 * b ^ 5 *
        (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) := by
  unfold s6Closed
  field_simp

/-- 五阶闭式满足逐阶方程：`s₅ (a⁵ − a) = −(3 s₃ a b² + 4 s₄ a³ b)`。 -/
theorem s5_recur (a b : ℝ) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0) :
    s5Closed a b * (a ^ 5 - a) =
      -(s3Closed a b * (3 * a * b ^ 2) + s4Closed a b * (4 * a ^ 3 * b)) := by
  have h5 : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  have h3d : (a ^ 2 - a) * (a ^ 3 - a) = cDen a 3 := by
    rw [cDen_three_eq, cDen_two]
    ring
  have h3e : s3Closed a b = 2 * a * b ^ 2 / cDen a 3 := by
    unfold s3Closed
    rw [h3d]
  have h4e : s4Closed a b = -a * b ^ 3 * (5 * a ^ 2 + 1) / cDen a 4 := rfl
  rw [h5, h3e, h4e]
  rw [show cDen a 5 = (a ^ 5 - a) * cDen a 4 from by
        have := cDen_succ a (n := 4) (by norm_num); simpa using this,
      show cDen a 4 = (a ^ 4 - a) * cDen a 3 from by
        have := cDen_succ a (n := 3) (by norm_num); simpa using this]
  field_simp
  ring

/-- 六阶闭式满足逐阶方程：`s₆ (a⁶ − a) = −(s₃ b³ + 6 s₄ a² b² + 5 s₅ a⁴ b)`。 -/
theorem s6_recur (a b : ℝ) (h3 : a ^ 3 - 1 ≠ 0) (h4 : a ^ 4 - 1 ≠ 0) (h5 : a ^ 5 - 1 ≠ 0) :
    s6Closed a b * (a ^ 6 - a) =
      -(s3Closed a b * b ^ 3 + s4Closed a b * (6 * a ^ 2 * b ^ 2) +
        s5Closed a b * (5 * a ^ 4 * b)) := by
  have h6d : s6Closed a b = -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) / cDen a 6 := rfl
  have h5d : s5Closed a b = 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) / cDen a 5 := rfl
  have h3d0 : (a ^ 2 - a) * (a ^ 3 - a) = cDen a 3 := by
    rw [cDen_three_eq, cDen_two]
    ring
  have h3e : s3Closed a b = 2 * a * b ^ 2 / cDen a 3 := by
    unfold s3Closed
    rw [h3d0]
  have h4e : s4Closed a b = -a * b ^ 3 * (5 * a ^ 2 + 1) / cDen a 4 := rfl
  rw [h6d, h5d, h3e, h4e]
  rw [show cDen a 6 = (a ^ 6 - a) * cDen a 5 from by
        have := cDen_succ a (n := 5) (by norm_num); simpa using this,
      show cDen a 5 = (a ^ 5 - a) * cDen a 4 from by
        have := cDen_succ a (n := 4) (by norm_num); simpa using this,
      show cDen a 4 = (a ^ 4 - a) * cDen a 3 from by
        have := cDen_succ a (n := 3) (by norm_num); simpa using this]
  field_simp
  ring

/-- 五阶系数的零点刻画：分子为零或累积分母为零。 -/
theorem s5Closed_eq_zero_iff (a b : ℝ) :
    s5Closed a b = 0 ↔
      (2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) = 0 ∨ cDen a 5 = 0) := by
  unfold s5Closed
  exact div_eq_zero_iff

/-- 六阶系数的零点刻画。 -/
theorem s6Closed_eq_zero_iff (a b : ℝ) :
    s6Closed a b = 0 ↔
      (-2 * a ^ 3 * b ^ 5 *
          (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) = 0 ∨
        cDen a 6 = 0) := by
  unfold s6Closed
  exact div_eq_zero_iff

/-- 五阶系数在 `a > 0`、`b ≠ 0`、分母非零时非零（`7a³ + 2a + 3 > 0`）。 -/
theorem s5Closed_ne_zero (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0) (hc : cDen a 5 ≠ 0) :
    s5Closed a b ≠ 0 := by
  have hp : 0 < 7 * a ^ 3 + 2 * a + 3 := by
    have h3 : 0 < a ^ 3 := pow_pos ha 3
    nlinarith
  have hn : 2 * a ^ 3 * b ^ 4 * (7 * a ^ 3 + 2 * a + 3) ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num)
      (pow_ne_zero 3 (ne_of_gt ha))) (pow_ne_zero 4 hb)) (ne_of_gt hp)
  intro hzero
  rcases (s5Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hn h
  · exact hc h

/-- 六阶系数在 `a > 0`、`b ≠ 0`、分母非零时非零（分子多项式在 `a > 0` 上恒正）。 -/
theorem s6Closed_ne_zero (a b : ℝ) (ha : 0 < a) (hb : b ≠ 0) (hc : cDen a 6 ≠ 0) :
    s6Closed a b ≠ 0 := by
  have hp : 0 < 21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1 := by
    have h3 : 0 < a ^ 3 := pow_pos ha 3
    have h4 : 0 < a ^ 4 := pow_pos ha 4
    have h5 : 0 < a ^ 5 := pow_pos ha 5
    have h7 : 0 < a ^ 7 := pow_pos ha 7
    nlinarith
  have hn : -2 * a ^ 3 * b ^ 5 *
      (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num)
      (pow_ne_zero 3 (ne_of_gt ha))) (pow_ne_zero 5 hb)) (ne_of_gt hp)
  intro hzero
  rcases (s6Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hn h
  · exact hc h

/-- **打包入口**：`a ∉ {0, ±1}` 时累积分母在任意阶都非零（§278 三分律的直接推论）。 -/
theorem cDen_ne_zero_of_ne_pm_one (a : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) (n : ℕ) :
    cDen a n ≠ 0 := by
  intro hz
  rcases (cDen_zero_iff_pm_one a ha n).mp hz with ⟨_, he⟩ | ⟨_, he⟩
  · exact h1 he
  · exact hm he

/-- 数值见证：`a = 2, b = 1` 时 `s₅ = 1/5`（与可积档 `(−1)^{n+1}/n` 对齐）。 -/
theorem witness_s5 : s5Closed 2 1 = 1 / 5 := by
  unfold s5Closed cDen
  norm_num

/-- 数值见证：`a = 2, b = 1` 时 `s₆ = −1/6`（`−52080/312480`）。 -/
theorem witness_s6 : s6Closed 2 1 = -(1 / 6) := by
  unfold s6Closed cDen
  norm_num

/-- 五阶分子把 `b` 置 1 后的展开：a⁶ 项系数 14 = Catalan `C₄`，总次数 6 = `C(4,2)`。 -/
theorem s5_lead_coeff (a : ℝ) :
    2 * a ^ 3 * (7 * a ^ 3 + 2 * a + 3) = 14 * a ^ 6 + 4 * a ^ 4 + 6 * a ^ 3 := by
  ring

/-- 六阶分子把 `b` 置 1 后的展开：a¹⁰ 项系数 −42 = −`C₅`，总次数 10 = `C(5,2)`。 -/
theorem s6_lead_coeff (a : ℝ) :
    -2 * a ^ 3 * (21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1) =
      -(42 * a ^ 10 + 14 * a ^ 8 + 28 * a ^ 7 + 28 * a ^ 6 + 6 * a ^ 4 + 2 * a ^ 3) := by
  ring

/-- 本批结论汇总。 -/
theorem koenigs_fifth_verdict :
    (s5Closed 2 1 * cDen 2 5 = 1008) ∧
    (s6Closed 2 1 * cDen 2 6 = -52080) ∧
    (cDen 2 5 = 5040) ∧
    (cDen 2 6 = 312480) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold s5Closed cDen
    norm_num
  · unfold s6Closed cDen
    norm_num
  · unfold cDen
    norm_num
  · unfold cDen
    norm_num

end MUFPF.KoenigsFifth
