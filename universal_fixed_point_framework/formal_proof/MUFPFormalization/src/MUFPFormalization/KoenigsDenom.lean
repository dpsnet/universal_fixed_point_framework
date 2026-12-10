import Mathlib.Tactic
import MUFPFormalization.KoenigsStep
import MUFPFormalization.KoenigsScale

/-!
# 第 327 批：一般档分母的闭式累积（`KoenigsDenom`）

§272.5 的 `step_explicit` 每步除以 `a^{N+1} − a`。本模块把这个逐步分母累积成闭式：

`cDen a n := a^{n−1} · ∏_{m ∈ range (n−1)} (a^{m+1} − 1)`

并证明它的结构性质：

1. **递推闭式** `cDen_succ`：`cDen a (n+1) = (a^{n+1} − a) · cDen a n`。
   即 `cDen` 恰是 §272.5 逐步分母的累积乘积，每一步只多乘一个因子。
2. **零点集 = 单位根集**（`a ≠ 0`）：`cDen a n = 0 ↔ ∃ m < n−1, a^{m+1} = 1`。
   于是「系数链到第 `n` 阶全部可解」⟺「`a ≠ 0` 且 `a` 不是 `1..n−1` 次单位根」。
3. **两个既有边界的统一来源**：`a = 1` 在第 2 阶奇异（`1` 是 1 次单位根）、
   `a = −1` 在第 3 阶奇异（`−1` 是 2 次单位根）——§268 的 `minus_one_obstruction`
   与 §267 的 `a ∉ {0,1}` 都是本定理的特例，不再是分散个案。

诚实标价：本批只给出**分母的乘积结构**与**奇点集**，不给出 `c_n(a)` 的分子闭式；
「`c_n · cDen` 是多项式」数值上证到 `n = 8`（sympy 精确有理函数），未机检化。
-/

namespace MUFPF.KoenigsDenom

open Polynomial

/-- 一般档系数链的累积分母：`a^{n−1} · ∏_{m=1}^{n−1} (a^m − 1)`。 -/
noncomputable def cDen (a : ℝ) (n : ℕ) : ℝ :=
  a ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), (a ^ (m + 1) - 1)

/-- `n = 0` 时为空乘积，`cDen = 1`。 -/
theorem cDen_zero (a : ℝ) : cDen a 0 = 1 := by
  simp [cDen]

/-- `n = 1` 时为空乘积，`cDen = 1`。 -/
theorem cDen_one (a : ℝ) : cDen a 1 = 1 := by
  simp [cDen]

/-- `n = 2` 时 `cDen = a (a − 1)`，与 §267 的 `a ∉ {0,1}` 直接对上。 -/
theorem cDen_two (a : ℝ) : cDen a 2 = a * (a - 1) := by
  simp [cDen]

/-- 乘积的末项拆解：`∏_{m<n}(a^{m+1}−1) = (∏_{m<n−1}(...)) · (a^n − 1)`。 -/
theorem prod_succ_split (a : ℝ) {n : ℕ} (hn : 1 ≤ n) :
    (∏ m ∈ Finset.range n, (a ^ (m + 1) - 1))
      = (∏ m ∈ Finset.range (n - 1), (a ^ (m + 1) - 1)) * (a ^ n - 1) := by
  conv_lhs => rw [show n = n - 1 + 1 from by omega]
  rw [Finset.prod_range_succ]
  rw [Nat.sub_add_cancel hn]

/-- **主结构定理**：`cDen` 恰是 §272.5 逐步分母的累积乘积。 -/
theorem cDen_succ (a : ℝ) {n : ℕ} (hn : 1 ≤ n) :
    cDen a (n + 1) = (a ^ (n + 1) - a) * cDen a n := by
  have hsub : n + 1 - 1 = n := by omega
  have hsplit := prod_succ_split a hn
  rw [cDen, hsub, cDen, hsplit]
  have hp1 : a ^ (n + 1) = a ^ n * a := pow_succ a n
  have hp2 : a ^ n = a ^ (n - 1) * a := by
    rw [← pow_succ, Nat.sub_add_cancel hn]
  rw [hp1, hp2]
  ring

/-- **零点集 = 单位根集**（`a ≠ 0`）。 -/
theorem cDen_eq_zero_iff (a : ℝ) (ha : a ≠ 0) (n : ℕ) :
    cDen a n = 0 ↔ ∃ m ∈ Finset.range (n - 1), a ^ (m + 1) = 1 := by
  unfold cDen
  rw [mul_eq_zero, Finset.prod_eq_zero_iff]
  constructor
  · rintro (h1 | ⟨m, hm, h2⟩)
    · exact absurd h1 (pow_ne_zero _ ha)
    · exact ⟨m, hm, sub_eq_zero.mp h2⟩
  · rintro ⟨m, hm, hval⟩
    exact Or.inr ⟨m, hm, sub_eq_zero.mpr hval⟩

/-- 非零判据：`a ≠ 0` 且 `a` 不是 `1..n−1` 次单位根 ⟹ 分母非零。 -/
theorem cDen_ne_zero (a : ℝ) (ha : a ≠ 0) (n : ℕ)
    (h : ∀ m ∈ Finset.range (n - 1), a ^ (m + 1) ≠ 1) : cDen a n ≠ 0 := by
  intro h0
  rw [cDen_eq_zero_iff a ha n] at h0
  obtain ⟨m, hm, hval⟩ := h0
  exact h m hm hval

/-- 单位根直接导致累积分母为零。 -/
theorem cDen_eq_zero_of_unitroot (a : ℝ) {k n : ℕ}
    (hmem : k ∈ Finset.range (n - 1)) (hk : a ^ (k + 1) = 1) : cDen a n = 0 := by
  unfold cDen
  exact mul_eq_zero.mpr (Or.inr (Finset.prod_eq_zero hmem (sub_eq_zero.mpr hk)))

/-- `a = −1` 在第 3 阶（及之后）奇异：§268 `minus_one_obstruction` 的一般来源。 -/
theorem cDen_neg_one {n : ℕ} (hn : 3 ≤ n) : cDen (-1 : ℝ) n = 0 := by
  have hmem : 1 ∈ Finset.range (n - 1) := by
    rw [Finset.mem_range]
    omega
  have hk : (-1 : ℝ) ^ (1 + 1) = 1 := by norm_num
  exact cDen_eq_zero_of_unitroot (-1) hmem hk

/-- `a = 1` 在第 2 阶（及之后）奇异：§267 的 `a ∉ {0,1}` 的一般来源。 -/
theorem cDen_one_root {n : ℕ} (hn : 2 ≤ n) : cDen (1 : ℝ) n = 0 := by
  have hmem : 0 ∈ Finset.range (n - 1) := by
    rw [Finset.mem_range]
    omega
  have hk : (1 : ℝ) ^ (0 + 1) = 1 := by norm_num
  exact cDen_eq_zero_of_unitroot (1) hmem hk

/-- 逐步奇异 ⟺ 单位根（`a ≠ 0`）：`a^{n+1} − a = 0 ↔ a^n = 1`。 -/
theorem singular_iff_unitroot (a : ℝ) (ha : a ≠ 0) (n : ℕ) :
    a ^ (n + 1) - a = 0 ↔ a ^ n = 1 := by
  have hp : a ^ (n + 1) = a ^ n * a := pow_succ a n
  rw [hp, sub_eq_zero]
  constructor
  · intro h
    have h' : a ^ n * a = 1 * a := by rw [h, one_mul]
    exact (mul_left_inj' ha).mp h'
  · intro h
    rw [h, one_mul]

/-- 分母零点的递推判据：`cDen a (n+1) = 0 ↔ a^{n+1} = a ∨ cDen a n = 0`（`n ≥ 1`）。 -/
theorem cDen_succ_zero_iff (a : ℝ) {n : ℕ} (hn : 1 ≤ n) :
    cDen a (n + 1) = 0 ↔ (a ^ (n + 1) = a ∨ cDen a n = 0) := by
  rw [cDen_succ a hn, mul_eq_zero]
  constructor
  · rintro (h | h)
    · exact Or.inl (sub_eq_zero.mp h)
    · exact Or.inr h
  · rintro (h | h)
    · exact Or.inl (sub_eq_zero.mpr h)
    · exact Or.inr h

/-- 数值见证：`a = 2, b = 2` 档（§270 的 `φ = 2x + x²`）分母链在 `n = 4` 非零。 -/
theorem witness_den_two : cDen (2 : ℝ) 4 = 168 := by
  simp [cDen]
  norm_num

/-- 打包：乘积结构 ＋ 零点集刻画 ＋ 两个既有边界的统一来源。 -/
theorem koenigs_denom_verdict :
    (cDen (2 : ℝ) 2 = 2 * (2 - 1))
      ∧ (∀ n : ℕ, 1 ≤ n → cDen 3 (n + 1) = (3 ^ (n + 1) - 3) * cDen 3 n)
      ∧ (cDen (2 : ℝ) 2 ≠ 0)
      ∧ (cDen (-1 : ℝ) 5 = 0)
      ∧ (cDen (1 : ℝ) 4 = 0)
      ∧ (cDen (2 : ℝ) 4 = 168) := by
  refine ⟨cDen_two 2, fun n hn => cDen_succ 3 hn, ?_, cDen_neg_one (by norm_num),
    cDen_one_root (by norm_num), witness_den_two⟩
  rw [cDen_two]
  norm_num

end MUFPF.KoenigsDenom
