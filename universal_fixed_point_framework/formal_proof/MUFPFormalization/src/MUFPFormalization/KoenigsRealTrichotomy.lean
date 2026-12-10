/-
  KoenigsRealTrichotomy：实数域内 Koenigs 链可解性的**三分律**。

  §275–§277 已证：`cDen a k ≠ 0 ↔ k ≤ m`（`m` 为 `a` 的最小单位根阶），
  断裂不自愈，无单位根则窗口无界。但「最小单位根阶 `m`」在实数域里能取哪些值，
  此前一直是经验事实：数值样本只见到 `a = 1`（`m = 1`）与 `a = −1`（`m = 2`）。

  本批把它升为定理：**实数域内 `a^j = 1`（`j ≥ 1`）⟹ `a = ±1`**。
  理由是 `|a^j| = |a|^j`，故单位根必落在单位圆上；实数单位圆只有 `±1`。
  于是 `a` 方向的全部可能被压成三类（`a ≠ 0` 为前提）：

  | `a` | 可解窗口 | 断点 |
  | --- | --- | --- |
  | `a = 1`  | `{0, 1}`    | 第 2 阶 |
  | `a = −1` | `{0, 1, 2}` | 第 3 阶 |
  | 其他     | 全体 `ℕ`    | 无     |

  这是 `a` 方向的结构性封闭：实数域里不存在「第三种单位根」，
  因而也不存在比 `{0,1,2}` 更长、又必然断裂的窗口。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsWindow

namespace MUFPF.KoenigsRealTrichotomy

open MUFPF.KoenigsDenom MUFPF.KoenigsSolvable MUFPF.KoenigsWindow

/-- 单位根的模为 1：`a^j = 1`、`1 ≤ j` ⟹ `|a| = 1`。 -/
theorem abs_eq_one_of_pow_eq_one (a : ℝ) {j : ℕ} (hj : 1 ≤ j) (h : a ^ j = 1) : |a| = 1 := by
  have h1 : |a| ^ j = 1 := by
    have := congrArg abs h
    rwa [abs_pow, abs_one] at this
  have hnn : (0 : ℝ) ≤ |a| := abs_nonneg a
  rcases lt_trichotomy |a| 1 with hlt | heq | hgt
  · have h2 : |a| ^ j < 1 := pow_lt_one₀ hnn hlt (by omega)
    linarith
  · exact heq
  · have h2 : 1 < |a| ^ j := one_lt_pow₀ hgt (by omega)
    linarith

/-- **实数域单位根只有 `±1`**：`a^j = 1`、`1 ≤ j` ⟹ `a = 1 ∨ a = −1`。 -/
theorem real_unitroot (a : ℝ) {j : ℕ} (hj : 1 ≤ j) (h : a ^ j = 1) : a = 1 ∨ a = -1 := by
  have h1 : |a| = 1 := abs_eq_one_of_pow_eq_one a hj h
  have h2 : |a| = |(1 : ℝ)| := by rw [h1, abs_one]
  exact abs_eq_abs.mp h2

/-- `a ∉ {1, −1}` 时窗口无界：所有阶可解（`a ≠ 0`）。 -/
theorem cDen_ne_zero_of_ne_pm_one (a : ℝ) (ha : a ≠ 0) (h1 : a ≠ 1) (hm : a ≠ -1) (n : ℕ) :
    cDen a n ≠ 0 := by
  refine (cDen_ne_zero_iff a ha n).mpr ?_
  intro m hm_mem hval
  have hm1 : 1 ≤ m + 1 := Nat.succ_le_succ (Nat.zero_le m)
  rcases real_unitroot a hm1 hval with h | h
  · exact h1 h
  · exact hm h

/-- `a = 1` 的窗口：`cDen 1 n ≠ 0 ↔ n ≤ 1`。 -/
theorem window_one (n : ℕ) : cDen (1 : ℝ) n ≠ 0 ↔ n ≤ 1 := by
  refine solvable_window (1 : ℝ) (by norm_num) (m := 1) (by norm_num) ?_ (by norm_num) n
  intro j hj1 hj2
  omega

/-- `a = −1` 的窗口：`cDen (−1) n ≠ 0 ↔ n ≤ 2`。 -/
theorem window_neg_one (n : ℕ) : cDen (-1 : ℝ) n ≠ 0 ↔ n ≤ 2 := by
  refine solvable_window (-1 : ℝ) (by norm_num) (m := 2) (by norm_num) ?_ (by norm_num) n
  intro j hj1 hj2
  interval_cases j
  norm_num

/-- **违反单边窗口**：`cDen a n = 0` 当且仅当 `a = 1` 且 `n ≥ 2`，或 `a = −1` 且 `n ≥ 3`。 -/
theorem cDen_zero_iff_pm_one (a : ℝ) (ha : a ≠ 0) (n : ℕ) :
    cDen a n = 0 ↔ (2 ≤ n ∧ a = 1) ∨ (3 ≤ n ∧ a = -1) := by
  constructor
  · intro hz
    by_cases h1 : a = 1
    · left
      refine ⟨?_, h1⟩
      by_contra hlt
      subst h1
      have hn1 : n ≤ 1 := by omega
      exact (window_one n |>.mpr hn1) hz
    · by_cases hm : a = -1
      · right
        refine ⟨?_, hm⟩
        by_contra hlt
        subst hm
        have hn2 : n ≤ 2 := by omega
        exact (window_neg_one n |>.mpr hn2) hz
      · exact absurd hz (cDen_ne_zero_of_ne_pm_one a ha h1 hm n)
  · rintro (⟨h2, h1⟩ | ⟨h3, hm⟩)
    · subst h1
      exact cDen_one_root h2
    · subst hm
      exact cDen_neg_one h3

/-- **三分律**打包：`a ∉ {1,−1}` 则窗口无界；`a = 1` 窗口为 `{0,1}`；`a = −1` 窗口为 `{0,1,2}`。 -/
theorem real_trichotomy (a : ℝ) (ha : a ≠ 0) :
    ((a ≠ 1 ∧ a ≠ -1) → ∀ n, cDen a n ≠ 0)
      ∧ (∀ n, cDen (1 : ℝ) n ≠ 0 ↔ n ≤ 1)
      ∧ (∀ n, cDen (-1 : ℝ) n ≠ 0 ↔ n ≤ 2) := by
  refine ⟨?_, window_one, window_neg_one⟩
  rintro ⟨h1, hm⟩ n
  exact cDen_ne_zero_of_ne_pm_one a ha h1 hm n

/-- 数值见证：三分律的三个类别各自的实际取值。 -/
theorem koenigs_trichotomy_verdict :
    ((3 : ℝ) ≠ 1 ∧ (3 : ℝ) ≠ -1 → ∀ n, cDen (3 : ℝ) n ≠ 0)
      ∧ (cDen (1 : ℝ) 1 ≠ 0 ∧ cDen (1 : ℝ) 2 = 0)
      ∧ (cDen (-1 : ℝ) 2 ≠ 0 ∧ cDen (-1 : ℝ) 3 = 0)
      ∧ (cDen (3 : ℝ) 4 = 11232) := by
  refine ⟨?_, ⟨?_, cDen_one_root (by norm_num)⟩,
    ⟨?_, cDen_neg_one (by norm_num)⟩, ?_⟩
  · have h1 : (3 : ℝ) ≠ 1 := by norm_num
    have hm : (3 : ℝ) ≠ -1 := by norm_num
    intro _
    exact (real_trichotomy (3 : ℝ) (by norm_num)).1 ⟨h1, hm⟩
  · norm_num [cDen]
  · norm_num [cDen]
  · norm_num [cDen]


end MUFPF.KoenigsRealTrichotomy
