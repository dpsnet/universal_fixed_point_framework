/-
  SpectralEntryAudit.lean — R-ac3：归零幅度 ↔ 谱入口的一一对应（§52）
  ==========================================================================

## 问题

§50/§51 把归零集列全了，但只把它读作「读数是否为零」。归零的谱含义是：`det (t•1₄ − M) = 0`
意味 `t` 是载体的特征根。于是归零集其实是一张**谱入口表**：哪个幅度把哪个退化点推进谱。
本批把这张表机检出来，并与 §45–§48 的谱结论并排。

## 结果

| 幅度 | `t = 1` | `t = 1+h` |
| --- | --- | --- |
| 纯标量 `pq = h` | 入谱 | 不入谱 |
| 纯标量 `pq = h + h²` | 不入谱 | 入谱 |
| 纯转动 `bc = h` | 入谱 | 不入谱 |
| 纯转动 `bc = h − h²` | 不入谱 | 入谱 |
| 混型 `bc = 0` | 入谱 | 入谱 |
| 框架 `pq = ±1` | 不入谱 | 不入谱 |

## 判决

1. **纯型的两个非零归零点各管一个退化点**：`pq = h` 只把 `t = 1` 推进谱，`pq = h + h²` 只把
   `t = 1+h` 推进谱；两个纯型的幅度—点对应是**交错**的（标量在 `h+h²` 才碰到上面那个点，
   转动在 `h−h²` 就碰到）。
2. **混型的零耦合使两个点同时入谱**：`bc = 0` 时耦合消失（`B` 或 `C` 至少一侧为零），
   载体退化为分块三角，谱回到层谱的无序并 `{0, 2, 1, 1+h}`——即 §45 的「谱给全部」在此点上**恢复**。
   §51 记的「混型只在 `bc = 0` 归零」由此得到谱解释：那不是「读数不稳的反例」，而是载体结构退化的
   唯一入口。
3. **框架量子化幅度不入谱**：`pq = ±1` 在两点的四个读数全非零（§50），故 §48 的
   「两个 SM 根都不是特征根」在本批被重述为「框架幅度不占据任何谱入口」。
4. 判决与 §45–§47 的谱结论不冲突：§45 说 `C = 0` 时谱为层并、§46 说 `C ≠ 0` 时点被推离谱；
   本批补的是**唯一能把点推回谱的有限幅度集**（`h`、`h±h²`、`0`）。

## 诚实边界

1. 「入谱」仅按 `det = 0` 判定（特征根定义），不引入 `charpoly` 或代数重数；本批不主张重数。
2. 「不入谱」用 `det ≠ 0` 判定，且只对列出的幅度成立；其它幅度可使读数归零者见 §50/§51 的完整归零集
   （纯型为 `{0, h}` / `{0, h±h²}`，混型为 `{0}`）。
3. `bc = 0` 时「谱恢复为层并」借 §45 的 `C = 0` 结论；`B = 0`、`C ≠ 0` 一侧未单独机检，仅按读数与
   分块结构陈述，登记为口径内未覆盖项。
4. 不新增常数、不新增公设。
-/

import MUFPFormalization.ZeroLocusTrichotomyAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.SpectralEntryAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (scalar_reading_at_one scalar_reading_at_sm_root
  rotation_reading_at_one rotation_reading_at_sm_root
  mixed_reading_at_one mixed_reading_at_sm_root)
open MUFPF.ReadingZeroAudit (scalBlk)
open MUFPF.ZeroLocusTrichotomyAudit (rotBlk mixBlk)

abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ

/-! ## 纯标量：两个归零点各管一个点 -/

/-- ★ `pq = h` ⟹ `t = 1` 入谱，`t = 1+h` 不入谱。 -/
theorem scalar_gap_enters (p q : ℝ) (hpq : p * q = dlmin) :
    Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) = 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) ≠ 0 := by
  constructor
  · rw [scalar_reading_at_one p q, hpq]; ring
  · rw [scalar_reading_at_sm_root p q, hpq]
    intro hz
    have : dlmin ^ 3 = 0 := by nlinarith [hz]
    exact absurd this (ne_of_gt (pow_pos dlmin_pos 3))

/-- ★ `pq = h + h²` ⟹ `t = 1+h` 入谱，`t = 1` 不入谱。 -/
theorem scalar_gap_plus_sq_enters (p q : ℝ) (hpq : p * q = dlmin + dlmin ^ 2) :
    Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) = 0 ∧
      Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) ≠ 0 := by
  constructor
  · rw [scalar_reading_at_sm_root p q, hpq]
    have : (dlmin + dlmin ^ 2) - dlmin - dlmin ^ 2 = 0 := by ring
    rw [this]; ring
  · rw [scalar_reading_at_one p q, hpq]
    have hpos1 : (0 : ℝ) < dlmin + dlmin ^ 2 := by
      have hp := pow_pos dlmin_pos 2
      linarith [dlmin_pos, hp]
    have hsq : (dlmin + dlmin ^ 2) - dlmin = dlmin ^ 2 := by ring
    have hpos2 : (0 : ℝ) < (dlmin + dlmin ^ 2) - dlmin := by
      rw [hsq]; exact pow_pos dlmin_pos 2
    exact mul_ne_zero (ne_of_gt hpos1) (ne_of_gt hpos2)

/-! ## 纯转动：两个归零点各管一个点 -/

/-- ★ `bc = h` ⟹ `t = 1` 入谱，`t = 1+h` 不入谱。 -/
theorem rotation_gap_enters (b c : ℝ) (hbc : b * c = dlmin) :
    Matrix.det ((1 : ℝ) • (1 : M4) - rotBlk b c) = 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) - rotBlk b c) ≠ 0 := by
  constructor
  · rw [rotation_reading_at_one b c, hbc]; ring
  · rw [rotation_reading_at_sm_root b c, hbc]
    intro hz
    have : dlmin ^ 3 = 0 := by nlinarith [hz]
    exact absurd this (ne_of_gt (pow_pos dlmin_pos 3))

/-- ★ `bc = h − h²` ⟹ `t = 1+h` 入谱，`t = 1` 不入谱。 -/
theorem rotation_gap_minus_sq_enters (b c : ℝ) (hbc : b * c = dlmin - dlmin ^ 2) :
    Matrix.det ((1 + dlmin) • (1 : M4) - rotBlk b c) = 0 ∧
      Matrix.det ((1 : ℝ) • (1 : M4) - rotBlk b c) ≠ 0 := by
  have hb : b * c - dlmin = -dlmin ^ 2 := by rw [hbc]; ring
  have hpos : 0 < dlmin ^ 2 := pow_pos dlmin_pos 2
  constructor
  · rw [rotation_reading_at_sm_root b c]
    rw [hb]
    ring
  · rw [rotation_reading_at_one b c, hbc]
    have hpos : (0 : ℝ) < dlmin - dlmin ^ 2 :=
      MUFPF.ZeroLocusTrichotomyAudit.gap_sub_sq_pos
    have hneg : (dlmin - dlmin ^ 2) - dlmin < 0 := by
      have : (dlmin - dlmin ^ 2) - dlmin = -dlmin ^ 2 := by ring
      rw [this]
      have hp := pow_pos dlmin_pos 2
      linarith
    exact mul_ne_zero (ne_of_gt hpos) (ne_of_lt hneg)

/-! ## 混型：零耦合使两点同时入谱 -/

/-- ★ `bc = 0` ⟹ 两个退化点同时入谱。 -/
theorem mixed_collapse_both_enter (b c : ℝ) (hbc : b * c = 0) :
    Matrix.det ((1 : ℝ) • (1 : M4) - mixBlk b c) = 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) - mixBlk b c) = 0 := by
  constructor
  · rw [mixed_reading_at_one b c, hbc]; ring
  · rw [mixed_reading_at_sm_root b c, hbc]; ring

/-! ## 框架幅度不入谱（重述 §50 的四条） -/

/-- `pq = 1` / `pq = −1` 两点全不入谱。 -/
theorem framework_amplitude_no_entry (p q : ℝ) (hpq : p * q = 1 ∨ p * q = -1) :
    Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) ≠ 0 ∧
      Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) ≠ 0 := by
  rcases hpq with h1 | h1
  · have := (MUFPF.ReadingZeroAudit.pq_one_reading_at_one_ne_zero p q h1)
    have := (MUFPF.ReadingZeroAudit.pq_one_reading_at_sm_root_ne_zero p q h1)
    exact ⟨‹_›, ‹_›⟩
  · have := (MUFPF.ReadingZeroAudit.pq_neg_one_reading_at_one_ne_zero p q h1)
    have := (MUFPF.ReadingZeroAudit.pq_neg_one_reading_at_sm_root_ne_zero p q h1)
    exact ⟨‹_›, ‹_›⟩

/-! ## 判决 -/

/-- ★★ **谱入口判决**：纯标量 `{h → 1，h+h² → 1+h}`、纯转动 `{h → 1，h−h² → 1+h}`、
    混型零点 `{0 → 两点同时}`、框架幅度 `{±1 → 无}`。 -/
theorem spectral_entry_verdict :
    (∀ p q : ℝ, p * q = dlmin → Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) = 0 ∧
        Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) ≠ 0) ∧
    (∀ p q : ℝ, p * q = dlmin + dlmin ^ 2 →
        Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) = 0 ∧
          Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) ≠ 0) ∧
    (∀ b c : ℝ, b * c = dlmin → Matrix.det ((1 : ℝ) • (1 : M4) - rotBlk b c) = 0 ∧
        Matrix.det ((1 + dlmin) • (1 : M4) - rotBlk b c) ≠ 0) ∧
    (∀ b c : ℝ, b * c = dlmin - dlmin ^ 2 →
        Matrix.det ((1 + dlmin) • (1 : M4) - rotBlk b c) = 0 ∧
          Matrix.det ((1 : ℝ) • (1 : M4) - rotBlk b c) ≠ 0) ∧
    (∀ b c : ℝ, b * c = 0 → Matrix.det ((1 : ℝ) • (1 : M4) - mixBlk b c) = 0 ∧
        Matrix.det ((1 + dlmin) • (1 : M4) - mixBlk b c) = 0) ∧
    (∀ p q : ℝ, p * q = 1 ∨ p * q = -1 →
        Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk p q) ≠ 0 ∧
          Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk p q) ≠ 0) :=
  ⟨scalar_gap_enters, scalar_gap_plus_sq_enters,
    rotation_gap_enters, rotation_gap_minus_sq_enters,
    mixed_collapse_both_enter, framework_amplitude_no_entry⟩

end MUFPF.SpectralEntryAudit
