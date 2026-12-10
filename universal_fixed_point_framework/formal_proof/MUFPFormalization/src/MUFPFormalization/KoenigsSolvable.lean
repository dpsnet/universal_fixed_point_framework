import Mathlib.Tactic
import MUFPFormalization.KoenigsDenom
import MUFPFormalization.KoenigsStep

/-!
# 第 328 批：累积分母与逐步递推前提的对接（`KoenigsSolvable`）

§275 给出了累积分母 `cDen` 的闭式与零点集，但它是**累积**口径；
§272.5 的 `step_explicit` 用的是**逐步**口径（求 `s_{N+1}` 时除以 `a^{N+1} − a`）。
两套口径此前没有显式对接，读文献时须自己换算索引。本模块把这条缝焊上：

1. `step_den_iff`（`a ≠ 0`）：第 `k` 步分母 `a^{k+2} − a ≠ 0` ⟺ `a^{k+1} ≠ 1`。
   （`k = 0` 对应求 `s₂` 的那一步，故 `k+2` 起步、`k+1` 起阶次。）
2. `cDen_steps_iff`（`a ≠ 0`）：`cDen a n ≠ 0` ⟺ 前 `n−1` 步分母全部非零。
   这是**累积口径 ↔ 逐步口径**的等价。
3. `cDen_mono`：`cDen a n ≠ 0` ⟹ 所有 `m ≤ n` 的 `cDen a m` 也非零。
   即可解域随阶数**单调收缩**——能推到第 `n` 阶，就一定能推到更低的每一阶。
4. `unitroot_breaks`：若 `a` 的**最小**单位根阶次为 `m`（`1 ≤ m`），则链断在第 `m+1` 阶，
   且断点之前的各阶仍全部可解。**「最小」不可省**：`a = −1` 同时是 2 次与 4 次单位根，
   断点在第 3 阶而非第 5 阶。

诚实标价：本批是**口径对接 ＋ 单调性**，不产生新的数值结论；
「最小断裂阶」只对给定 `m` 断言，未给「由 `a` 算出 `m`」的算法。
-/

namespace MUFPF.KoenigsSolvable

open MUFPF.KoenigsDenom

/-- 第 `k` 步分母的非零 ⟺ 单位根判据（`a ≠ 0`）。 -/
theorem step_den_iff (a : ℝ) (ha : a ≠ 0) (k : ℕ) :
    a ^ (k + 2) - a ≠ 0 ↔ a ^ (k + 1) ≠ 1 := by
  rw [Ne, Ne, singular_iff_unitroot a ha (k + 1)]

/-- **累积口径 ↔ 逐步口径**：`cDen a n ≠ 0` ⟺ 前 `n−1` 步分母全部非零。 -/
theorem cDen_steps_iff (a : ℝ) (ha : a ≠ 0) (n : ℕ) :
    cDen a n ≠ 0 ↔ ∀ k ∈ Finset.range (n - 1), a ^ (k + 2) - a ≠ 0 := by
  have hiff := cDen_eq_zero_iff a ha n
  constructor
  · intro h k hk
    rw [step_den_iff a ha k]
    intro hk1
    exact h (hiff.mpr ⟨k, hk, hk1⟩)
  · intro h hzero
    obtain ⟨m, hm, hm1⟩ := hiff.mp hzero
    have hstep := h m hm
    rw [step_den_iff a ha m] at hstep
    exact hstep hm1

/-- 一步单调：`cDen a (n+1) ≠ 0` ⟹ `cDen a n ≠ 0`（`n ≥ 1`）。 -/
theorem cDen_mono_step (a : ℝ) {n : ℕ} (hn : 1 ≤ n) (h : cDen a (n + 1) ≠ 0) :
    cDen a n ≠ 0 := by
  rw [cDen_succ a hn, mul_ne_zero_iff] at h
  exact h.2

/-- **可解域单调收缩**：`cDen a n ≠ 0` ⟹ 所有 `m ≤ n` 的 `cDen a m` 非零。 -/
theorem cDen_mono (a : ℝ) {m n : ℕ} (hmn : m ≤ n) (h : cDen a n ≠ 0) : cDen a m ≠ 0 := by
  induction n with
  | zero =>
    have hm0 : m = 0 := Nat.le_zero.mp hmn
    subst hm0
    simp [cDen_zero]
  | succ n ih =>
    rcases Nat.eq_or_lt_of_le hmn with rfl | hlt
    · exact h
    · rcases Nat.eq_or_lt_of_le (Nat.zero_le n) with hn0 | hnpos
      · have hm0 : m = 0 := by omega
        subst hm0
        simp [cDen_zero]
      · exact ih (Nat.lt_succ_iff.mp hlt) (cDen_mono_step a hnpos h)

/-- **单位根断链，断点前可解**（`m ≥ 1` 为最小单位根阶次，`a ≠ 0`）。 -/
theorem unitroot_breaks (a : ℝ) (ha : a ≠ 0) {m : ℕ} (hm1 : 1 ≤ m)
    (hmin : ∀ j : ℕ, 1 ≤ j → j < m → a ^ j ≠ 1) (hunit : a ^ m = 1) :
    cDen a (m + 1) = 0 ∧ ∀ k : ℕ, k ≤ m → cDen a k ≠ 0 := by
  constructor
  · have hmem : m - 1 ∈ Finset.range (m + 1 - 1) := by
      rw [Finset.mem_range]
      omega
    have hpow : a ^ (m - 1 + 1) = 1 := by
      rw [Nat.sub_add_cancel hm1]
      exact hunit
    exact cDen_eq_zero_of_unitroot a hmem hpow
  · intro k _ hzero
    rw [cDen_eq_zero_iff a ha k] at hzero
    obtain ⟨j, hj, hju⟩ := hzero
    rw [Finset.mem_range] at hj
    have hj1 : 1 ≤ j + 1 := Nat.succ_le_succ (Nat.zero_le j)
    have hjm : j + 1 < m := by omega
    exact hmin (j + 1) hj1 hjm hju

/-- 数值见证：`cDen 2 3 = 12`。 -/
theorem witness_three : cDen (2 : ℝ) 3 = 12 := by
  norm_num [cDen]

/-- 数值见证：`cDen 2 5 = 5040`。 -/
theorem witness_five : cDen (2 : ℝ) 5 = 5040 := by
  norm_num [cDen]

/-- 打包：两个口径等价 ＋ 单调收缩 ＋ 单位根断点 ＋ 数值见证。 -/
theorem koenigs_solvable_verdict :
    (∀ k : ℕ, (3 : ℝ) ^ (k + 2) - 3 ≠ 0 ↔ (3 : ℝ) ^ (k + 1) ≠ 1)
      ∧ (cDen (3 : ℝ) 4 ≠ 0)
      ∧ (cDen (-1 : ℝ) 3 = 0)
      ∧ (cDen (-1 : ℝ) 2 ≠ 0)
      ∧ (∀ m ≤ 5, cDen (2 : ℝ) m ≠ 0) := by
  refine ⟨fun k => step_den_iff 3 (by norm_num) k, ?_, cDen_neg_one (by norm_num), ?_,
    fun m hm => cDen_mono (a := 2) hm (by norm_num [witness_five])⟩
  · (simp [cDen]; norm_num)
  · simp [cDen]

end MUFPF.KoenigsSolvable
