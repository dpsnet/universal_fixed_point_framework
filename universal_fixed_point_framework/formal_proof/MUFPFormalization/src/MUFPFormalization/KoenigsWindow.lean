/-
  KoenigsWindow：Koenigs 链的**可解窗口完整刻画**。

  §276（`KoenigsSolvable`）已证：累积口径 `cDen` 与逐步分母口径是同一可解域；
  可解域随阶数单调收缩；`a` 为单位根时链在第 `m+1` 阶断裂（须带「最小」前提）。
  本批补最后一块：断裂**不会自愈** —— 一旦断在第 `m+1` 阶，此后所有阶都不可解。
  于是可解域不是「若干个孤立的可解阶」，而是一个**前缀窗口** `{0, 1, …, m}`：
  充要判据 `cDen a k ≠ 0 ↔ k ≤ m`（在 `a` 为最小 `m` 次单位根下）。

  这一条把 §275（零点集 = 单位根集）与 §276（单调收缩 ＋ 断点定位）合成
  一个双向的完整结论：窗口上界恰是最小单位根阶 `m`。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenom
import MUFPFormalization.KoenigsSolvable

namespace MUFPF.KoenigsWindow

open MUFPF.KoenigsDenom MUFPF.KoenigsSolvable

/-- 非零判据（否定化形式）：`a ≠ 0` 时，`cDen a n` 非零 ⟺ 所有 `a^(m+1)`（`m < n−1`）都不是 1。 -/
theorem cDen_ne_zero_iff (a : ℝ) (ha : a ≠ 0) (n : ℕ) :
    cDen a n ≠ 0 ↔ ∀ m ∈ Finset.range (n - 1), a ^ (m + 1) ≠ 1 := by
  constructor
  · intro h m hm hval
    exact h (cDen_eq_zero_of_unitroot a hm hval)
  · intro h
    exact cDen_ne_zero a ha n h

/-- 单位根导致从该阶起**永久**为零：`a^m = 1`、`1 ≤ m`、`m ≤ k − 1` ⟹ `cDen a k = 0`。 -/
theorem cDen_zero_of_unitroot_le (a : ℝ) {m k : ℕ} (hm1 : 1 ≤ m)
    (hmk : m ≤ k - 1) (hunit : a ^ m = 1) : cDen a k = 0 := by
  have hmem : m - 1 ∈ Finset.range (k - 1) := by
    rw [Finset.mem_range]
    omega
  have hk : a ^ (m - 1 + 1) = 1 := by
    rw [Nat.sub_add_cancel hm1]
    exact hunit
  exact cDen_eq_zero_of_unitroot a hmem hk

/-- **可解窗口**：`a` 为最小 `m` 次单位根时，`cDen a k ≠ 0` 恰在 `k ≤ m`。 -/
theorem solvable_window (a : ℝ) (ha : a ≠ 0) {m : ℕ} (hm1 : 1 ≤ m)
    (hmin : ∀ j, 1 ≤ j → j < m → a ^ j ≠ 1) (hunit : a ^ m = 1) (k : ℕ) :
    cDen a k ≠ 0 ↔ k ≤ m := by
  have hlow : ∀ k, k ≤ m → cDen a k ≠ 0 :=
    (unitroot_breaks a ha hm1 hmin hunit).2
  constructor
  · intro h
    by_contra hgt
    have hgtx : m < k := Nat.lt_of_not_le hgt
    -- `m < k`：分 `k = m + 1` 与 `k ≥ m + 2`
    have hzero : cDen a k = 0 := by
      rcases Nat.lt_or_ge k (m + 2) with hk | hk
      · have hk1 : k = m + 1 := by omega
        subst hk1
        exact (unitroot_breaks a ha hm1 hmin hunit).1
      · have hmk : m ≤ k - 1 := by omega
        exact cDen_zero_of_unitroot_le a hm1 hmk hunit
    exact h hzero
  · exact hlow k

/-- 窗口的上界即最小单位根阶：`m` 是最后一个可解阶。 -/
theorem window_max (a : ℝ) (ha : a ≠ 0) {m : ℕ} (hm1 : 1 ≤ m)
    (hmin : ∀ j, 1 ≤ j → j < m → a ^ j ≠ 1) (hunit : a ^ m = 1) :
    cDen a m ≠ 0 ∧ cDen a (m + 1) = 0 := by
  have h := unitroot_breaks a ha hm1 hmin hunit
  exact ⟨solvable_window a ha hm1 hmin hunit m |>.mpr (Nat.le_refl m), h.1⟩

/-- 非单位根时窗口无界：所有阶都可解。 -/
theorem nonunit_all (a : ℝ) (ha : a ≠ 0)
    (h : ∀ j, 1 ≤ j → a ^ j ≠ 1) (n : ℕ) : cDen a n ≠ 0 := by
  refine cDen_ne_zero a ha n ?_
  intro m hm hval
  have hm1 : 1 ≤ m + 1 := Nat.succ_le_succ (Nat.zero_le m)
  exact h (m + 1) hm1 hval

/-- 数值见证：`a = −1`（最小阶 `m = 2`）窗口为 `{0,1,2}`，第 4 阶起恒零。 -/
theorem witness_neg_one_window :
    cDen (-1 : ℝ) 2 ≠ 0 ∧ cDen (-1 : ℝ) 3 = 0 ∧ cDen (-1 : ℝ) 4 = 0 := by
  refine ⟨?_, cDen_neg_one (by norm_num), cDen_neg_one (by norm_num)⟩
  norm_num [cDen]

/-- 数值见证：`a = 1`（最小阶 `m = 1`）窗口为 `{0,1}`。 -/
theorem witness_one_window :
    cDen (1 : ℝ) 1 ≠ 0 ∧ cDen (1 : ℝ) 2 = 0 ∧ cDen (1 : ℝ) 3 = 0 := by
  refine ⟨?_, cDen_one_root (by norm_num), cDen_one_root (by norm_num)⟩
  norm_num [cDen]

/-- 打包：窗口双向判据 ＋ 上界 ＋ 非单位根无界 ＋ 两个数值窗口。 -/
theorem koenigs_window_verdict :
    (∀ k : ℕ, cDen (-1 : ℝ) k ≠ 0 ↔ k ≤ 2)
      ∧ (cDen (-1 : ℝ) 2 ≠ 0 ∧ cDen (-1 : ℝ) 3 = 0 ∧ cDen (-1 : ℝ) 4 = 0)
      ∧ (cDen (1 : ℝ) 1 ≠ 0 ∧ cDen (1 : ℝ) 2 = 0 ∧ cDen (1 : ℝ) 3 = 0)
      ∧ (∀ n : ℕ, cDen (2 : ℝ) n ≠ 0) := by
  refine ⟨?_, witness_neg_one_window, witness_one_window, ?_⟩
  · intro k
    refine solvable_window (-1 : ℝ) (by norm_num) (m := 2) (by norm_num) ?_ ?_ k
    · intro j hj1 hj2
      interval_cases j
      norm_num
    · norm_num
  · intro n
    refine nonunit_all (2 : ℝ) (by norm_num) ?_ n
    intro j hj1
    have hpos : (2 : ℝ) ^ j ≠ 1 := by
      have hj : (1 : ℕ) ≤ j := hj1
      have h2 : (2 : ℝ) ^ (1 : ℕ) ≤ (2 : ℝ) ^ j := by
        exact pow_le_pow_right₀ (by norm_num) hj
      norm_num at h2 ⊢
      linarith
    exact hpos

end MUFPF.KoenigsWindow
