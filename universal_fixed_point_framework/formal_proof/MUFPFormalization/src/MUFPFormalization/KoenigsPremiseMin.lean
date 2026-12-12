/-
  MUFPF · 第 346 批：递推前提最小化 —— 实数域上 `{a ≠ 0, a ≠ 1, a ≠ −1}` 即充分

  第 344 批把 `s11_recur` 的前提记成 `h1..h10`（十条）、第 345 批把 `s12_recur` 记成 `h1..h11`
  （十一条），并登记「前提仍过宽、最小化是独立待办」。本批把这条待办做完，结论分三层：

  ① **可推出性（机检）**：`a^k − 1 ≠ 0`（`k ≥ 1`）在实数域上由 `a ≠ 1` 与 `a ≠ −1` 两条即可推出
     （`real_unitroot`：`a^k = 1 ⟹ a = ±1`）。故 `h3..h11` 全是推论，不是独立条件。
  ② **充分性（机检）**：`s10_recur`／`s11_recur`／`s12_recur` 在 `{a ≠ 0, a ≠ 1, a ≠ −1}`
     三条前提下均已重述并证明通过（`*_recur_min`）。
  ③ **必要性口径（机检 + 一条重要限定）**：`cDen 1 12 = 0`、`cDen (−1) 12 = 0`、`cDen 0 12 = 0`，
     故在 `a ∈ {0, 1, −1}` 处 `s_nClosed` 的分母为零、商在数学意义上无定义；
     但 Lean 的除法是全域的（除零得 `0`），所以这些点在**命题真值层面**并不构成反例——
     「不可删」只能在「使商有意义」这个数学口径上说，不能在「命题为假」上说。此限定写入判决。

  口径提醒：`h1..h11` 那一版仍是 `field_simp` 实际消费的形式（每条 `h` 都是它需要的一条
  `≠ 0` 事实），所以本批不是「改掉旧版本」，而是把「前提集的数学最小」与「证明路线的可用形式」
  两件事分开记录：前者三条即可，后者需要逐条喂给 `field_simp`。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsTwelfth

namespace MUFPF.KoenigsPremiseMin

open MUFPF.KoenigsDenom MUFPF.KoenigsFifth MUFPF.KoenigsFourth MUFPF.KoenigsSeventh
open MUFPF.KoenigsEighth MUFPF.KoenigsNinth MUFPF.KoenigsTenth MUFPF.KoenigsEleventh
open MUFPF.KoenigsTwelfth MUFPF.KoenigsRealTrichotomy MUFPF.KoenigsWindow

/-- 实数域上 `a ≠ 1` 与 `a ≠ −1` 蕴含 `a^k ≠ 1`（`k ≥ 1`），故 `a^k − 1 ≠ 0`。 -/
theorem pow_ne_one_of_ne_pm_one (a : ℝ) (h1 : a ≠ 1) (hm : a ≠ -1) {k : ℕ}
    (hk : 1 ≤ k) : a ^ k - 1 ≠ 0 := by
  intro hzero
  have hone : a ^ k = 1 := by linarith
  rcases real_unitroot a hk hone with h | h
  · exact h1 h
  · exact hm h

/-- `cDen a 12 = 0` 在 `a = 1` 处（`s_n` 的分母在此为零）。 -/
theorem cDen_twelve_at_one : cDen (1 : ℝ) 12 = 0 := cDen_one_root (by norm_num)

/-- `cDen a 12 = 0` 在 `a = −1` 处。 -/
theorem cDen_twelve_at_neg_one : cDen (-1 : ℝ) 12 = 0 :=
  cDen_neg_one (n := 12) (by norm_num)

/-- `cDen a n = 0`（`a = 0`、`n ≥ 2`）—— 从 `cDen a 2 = a (a − 1)` 逐级乘出。 -/
theorem cDen_zero_at_zero : ∀ n : ℕ, 2 ≤ n → cDen (0 : ℝ) n = 0 := by
  intro n hn
  induction n, hn using Nat.le_induction with
  | base => norm_num [cDen_two]
  | succ m hm ih =>
    have hm1 : 1 ≤ m := by omega
    rw [cDen_succ (0 : ℝ) (n := m) hm1]
    simp [ih]

/-- `cDen a 12 = 0` 在 `a = 0` 处。 -/
theorem cDen_twelve_at_zero : cDen (0 : ℝ) 12 = 0 := cDen_zero_at_zero 12 (by norm_num)

/-- 十阶逐阶方程，前提压到三条。 -/
theorem s10_recur_min (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s10Closed a b * (a ^ 10 - a) =
      -(s5Closed a b * (1 * b ^ 5) + s6Closed a b * (15 * a ^ 2 * b ^ 4) +
        s7Closed a b * (35 * a ^ 4 * b ^ 3) + s8Closed a b * (28 * a ^ 6 * b ^ 2) +
        s9Closed a b * (9 * a ^ 8 * b)) := by
  exact s10_recur a b ha
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 5) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 6) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 7) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 8) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 9) (by norm_num))

/-- 十一阶逐阶方程，前提压到三条。 -/
theorem s11_recur_min (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s11Closed a b * (a ^ 11 - a) =
      -(s6Closed a b * (6 * a * b ^ 5) + s7Closed a b * (35 * a ^ 3 * b ^ 4) +
        s8Closed a b * (56 * a ^ 5 * b ^ 3) + s9Closed a b * (36 * a ^ 7 * b ^ 2) +
        s10Closed a b * (10 * a ^ 9 * b)) := by
  exact s11_recur a b ha
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 1) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 2) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 3) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 4) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 5) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 6) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 7) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 8) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 9) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 10) (by norm_num))

/-- 十二阶逐阶方程，前提压到三条。 -/
theorem s12_recur_min (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    s12Closed a b * (a ^ 12 - a) =
-(s6Closed a b * (1 * b ^ 6) +
        s7Closed a b * (21 * a ^ 2 * b ^ 5) +
        s8Closed a b * (70 * a ^ 4 * b ^ 4) +
        s9Closed a b * (84 * a ^ 6 * b ^ 3) +
        s10Closed a b * (45 * a ^ 8 * b ^ 2) +
        s11Closed a b * (11 * a ^ 10 * b)) := by
  exact s12_recur a b ha
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 1) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 2) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 3) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 4) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 5) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 6) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 7) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 8) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 9) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 10) (by norm_num))
    (by simpa using pow_ne_one_of_ne_pm_one a h1 hm (k := 11) (by norm_num))

/-- 判决：三条前提充分 ＋ 三个被排除点处分母为零（必要性只在「使商有意义」的口径上）。 -/
theorem premise_min_verdict (a b : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) :
    (∀ k : ℕ, 1 ≤ k → a ^ k - 1 ≠ 0) ∧
    s12Closed a b * (a ^ 12 - a) =
      -(s6Closed a b * (1 * b ^ 6) + s7Closed a b * (21 * a ^ 2 * b ^ 5) +
        s8Closed a b * (70 * a ^ 4 * b ^ 4) + s9Closed a b * (84 * a ^ 6 * b ^ 3) +
        s10Closed a b * (45 * a ^ 8 * b ^ 2) + s11Closed a b * (11 * a ^ 10 * b)) ∧
    cDen (1 : ℝ) 12 = 0 ∧ cDen (-1 : ℝ) 12 = 0 ∧ cDen (0 : ℝ) 12 = 0 := by
  refine ⟨fun k hk => pow_ne_one_of_ne_pm_one a h1 hm hk,
    s12_recur_min a b ha h1 hm, cDen_twelve_at_one, cDen_twelve_at_neg_one,
    cDen_twelve_at_zero⟩

end MUFPF.KoenigsPremiseMin
