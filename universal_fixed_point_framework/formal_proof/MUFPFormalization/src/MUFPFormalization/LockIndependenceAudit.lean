/-
# LockIndependenceAudit.lean — §260 三条「D = 4」锁定路径的独立性审计
=========================================================================

## 本文件做什么

§257–§259 把 B1／B2 的共同剩余项从 `N_active = 3` 上移到 `catOrder = 4`
（为何时空 4 维）。库里已有**三条**独立表述的锁定路径，各自唯一给出 3：

  A. `2^N = 2(N+1) → N = 3`（SpacetimeDimensionTwoPostulates.layer_count_unique，
     经 KMaxAlgebra.power_unique）；
  B. `n^2 - 1 = 2^m → (n,m) = (3,3)`（KMaxTwoPower.kmax_two_power_unique）；
  C. `4^N - 2^(N+3) + 4` 为完全平方 → `N = 3`（ActiveSilentVieta 的
     vieta_discriminant_family_nonsquare 只管 N ≥ 4，本文件补 N = 1,2,3 三个小情形）。

三条都指向 3，很容易被读成「多重独立收敛 ⇒ 结论稳健」。本文件机检这个读法**为假**。

## 核心结论

去掉「`k_max` 是 2 的幂」这一条后，A 的第二条件与 B 的第三条件
（`2(N+1) = n^2 - 1`）**立即分岔**：该方程有无穷多正整数解，

  `(N, n) = (2k(k+1) - 1, 2k+1)`，`k ≥ 1`，

前几组为 `(3,3)`、`(11,5)`、`(23,7)`、`(39,9)`、`(59,11)`、`(83,13)`。
`ab_family` 机检这一解族恒等式；`not_third_only` 机检 `(11,5)` 确为解。
故三条锁**不独立**：它们共享唯一承重前提——`k_max` 是 2 的幂。

## 为什么这很重要

`k_max = 2^(空间层数)` 在库里是 `SpacetimeDimensionTwoPostulates.kMax` 的**定义**
（L68），其语义依据是「Clifford 全态数 = 2^D、偶子代数取半 = 2^(D-1)」的**计数指认**，
该模块文件头明写「不构造 Clifford 代数」。

本批检索 Mathlib `Mathlib/LinearAlgebra/CliffordAlgebra/` 全部 14 个文件，
`finrank ... = 2 ^` 型定理 **0 命中**：Mathlib 没有 Clifford 代数维数定理。
故「全态数 = 2^D」目前既无 Lean 定理级依据，也无法从 Mathlib 直接取得。

于是 G4 的缺口被进一步定位：不是「三个缺口」，而是**一个**——
`k_max = 2^D` 这一条没有定理级来源。三条锁的「多重性」是表述的多重性，不是证据的多重性。

## 诚实边界（必须原样保留）

  · 本文件不证明「k_max = 2^D」，也不构造 Clifford 代数；
  · 「三条锁不独立」只否定「独立收敛」这一读法，不否定三条锁各自成立
    （各自仍为机检定理）；
  · 反例 `(11,5)` 证明的是：若只有 `k_max = 2(N+1)` 与 `k_max = n^2 - 1`
    而无幂前提，N 可取 11，故「幂前提」是唯一排除它的条件；
    这不等于「幂前提必真」，只等于「幂前提必在」；
  · C 的完整锁（`vieta_lock`）依赖 `4^N`、`2^(N+3)` 已含底 2，故 C 同样以
    「k_max = 2^N」为承重前提，不构成独立证据；
  · G4 仍未闭合；不关闭任何项（226 挂起、k(2) 开放）。
-/

import Mathlib.Tactic
import MUFPFormalization.SpacetimeDimensionTwoPostulates
import MUFPFormalization.KMaxTwoPowerUnique
import MUFPFormalization.ActiveSilentVieta

namespace MUFPF.LockIndependenceAudit

/-! =========================================================
    §1 三条锁各自成立（引用既有定理，不重证）
   ========================================================= -/

/-- 锁 A：`k_max = 2^N` 与 `k_max = 2(N+1)` 唯一锁定 `N = 3`。
    引用 `SpacetimeDimensionTwoPostulates.layer_count_unique`。 -/
theorem lockA (N : ℕ) (h : 2 ^ N = 2 * (N + 1)) : N = 3 :=
  MUFPF.SpacetimeDimensionTwoPostulates.layer_count_unique N h

/-- 锁 B：`n^2 - 1 = 2^m` 且 `n ≥ 2` 唯一给出 `(n,m) = (3,3)`。
    引用 `KMaxTwoPower.kmax_two_power_unique`。 -/
theorem lockB (n m : ℕ) (h : n ^ 2 - 1 = 2 ^ m) (hn2 : 2 ≤ n) : n = 3 ∧ m = 3 :=
  MUFPF.KMaxTwoPower.kmax_two_power_unique n m h hn2

/-- 锁 C（完整版）：`4^N - 2^(N+3) + 4` 为完全平方且 `N ≥ 1` ⟹ `N = 3`。
    `N ≥ 4` 引用 `ActiveSilentVieta.vieta_discriminant_family_nonsquare`；
    `N = 1,2` 时该式分别为 `-8`、`-12`（负值不可能为平方）。 -/
theorem vieta_lock (N : ℕ) (hN : 1 ≤ N)
    (h : ∃ m : ℤ, (4 : ℤ) ^ N - (2 : ℤ) ^ (N + 3) + 4 = m ^ 2) : N = 3 := by
  by_cases h4 : 4 ≤ N
  · exact absurd h (MUFPF.ActiveSilentVieta.vieta_discriminant_family_nonsquare N h4)
  · have hN123 : N = 1 ∨ N = 2 ∨ N = 3 := by omega
    rcases hN123 with rfl | rfl | rfl
    · obtain ⟨m, hm⟩ := h
      norm_num at hm
      nlinarith [sq_nonneg m]
    · obtain ⟨m, hm⟩ := h
      norm_num at hm
      nlinarith [sq_nonneg m]
    · rfl

/-! =========================================================
    §2 反例：去掉「k_max 是 2 的幂」后锁立即失效
   ========================================================= -/

/-- ★ 解族：对任意整数 `k`，`2·((2k(k+1) − 1) + 1) = (2k+1)^2 − 1`。
    即 `N = 2k(k+1) − 1`、`n = 2k+1` 恒满足 `2(N+1) = n^2 − 1`。 -/
theorem ab_family (k : ℤ) : 2 * ((2 * k * (k + 1) - 1) + 1) = (2 * k + 1) ^ 2 - 1 := by
  ring

/-- 族内 k = 1：(N, n) = (3, 3)——唯一的「幂相容」成员。 -/
theorem ab_family_k1 : 2 * ((2 * (1 : ℤ) * (1 + 1) - 1) + 1) = (2 * (1 : ℤ) + 1) ^ 2 - 1 := by
  norm_num

/-- 族内 k = 2：(N, n) = (11, 5)——幂不容容的成员。 -/
theorem ab_family_k2 : 2 * ((2 * (2 : ℤ) * (2 + 1) - 1) + 1) = (2 * (2 : ℤ) + 1) ^ 2 - 1 := by
  norm_num

/-- ★★ 否定性定理：`N = 3` 不是 `2(N+1) = n^2 − 1` 的唯一解——`(11, 5)` 也是解。
    故「只用 A 的第二条件 + B 的第三条件」不能锁定 3。 -/
theorem not_third_only : ∃ N n : ℕ, 2 ≤ n ∧ N ≠ 3 ∧ 2 * (N + 1) = n ^ 2 - 1 :=
  ⟨11, 5, by norm_num, by norm_num, by norm_num⟩

/-- `N = 11` 时 `2^N = 2048 ≠ 24 = 2(N+1)`：幂前提正是排除 `N = 11` 的那一条。 -/
theorem eleven_not_power : 2 ^ 11 ≠ 2 * (11 + 1) := by
  norm_num

/-! =========================================================
    §3 Vieta 族的一般式：平方差 ↔ 因子分解
   ========================================================= -/

/-- Vieta 判别式的 `t` 形式等价：`t^2 − 8t + 4 = m^2 ↔ (t−4)^2 − m^2 = 12`。 -/
theorem vieta_in_t (t m : ℤ) : t ^ 2 - 8 * t + 4 = m ^ 2 ↔ (t - 4) ^ 2 - m ^ 2 = 12 := by
  constructor <;> intro h <;> nlinarith

/-- 平方差 ↔ 因子分解：`(t−4)^2 − m^2 = 12 ↔ (t−4−m)(t−4+m) = 12`。 -/
theorem vieta_factor_bridge (t m : ℤ) :
    (t - 4) ^ 2 - m ^ 2 = 12 ↔ (t - 4 - m) * (t - 4 + m) = 12 := by
  constructor <;> intro h <;> nlinarith

/-- 合并：`t^2 − 8t + 4 = m^2 ↔ (t−4−m)(t−4+m) = 12`（12 的因子有限 ⇒ 解有限）。 -/
theorem vieta_full_bridge (t m : ℤ) :
    t ^ 2 - 8 * t + 4 = m ^ 2 ↔ (t - 4 - m) * (t - 4 + m) = 12 := by
  rw [vieta_in_t, vieta_factor_bridge]

/-! =========================================================
    §4 结论：三条锁成立，但共享唯一承重前提
   ========================================================= -/

/-- 三条锁并置：各自唯一给出 3。 -/
theorem three_locks_agree :
    (∀ N : ℕ, 2 ^ N = 2 * (N + 1) → N = 3) ∧
    (∀ n m : ℕ, n ^ 2 - 1 = 2 ^ m → 2 ≤ n → n = 3 ∧ m = 3) ∧
    (∀ N : ℕ, 1 ≤ N →
      (∃ m : ℤ, (4 : ℤ) ^ N - (2 : ℤ) ^ (N + 3) + 4 = m ^ 2) → N = 3) :=
  ⟨lockA, lockB, vieta_lock⟩

/-- ★★ 审计结论：把 A 与 B 的第二／第三条件单独拿掉幂前提，锁失效（存在 `N = 11`）；
    加上幂前提，唯一（`N = 3`）。故「幂前提」是唯一承重条件。 -/
theorem one_premise_load_bearing :
    (∃ N n : ℕ, 2 ≤ n ∧ N ≠ 3 ∧ 2 * (N + 1) = n ^ 2 - 1) ∧
      (∀ N : ℕ, 2 ^ N = 2 * (N + 1) → N = 3) :=
  ⟨not_third_only, lockA⟩

end MUFPF.LockIndependenceAudit
