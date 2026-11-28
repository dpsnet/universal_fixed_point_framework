/-
  SqrtRootAudit.lean — R-af：含 √ 的两根全部机检，把 §46/§47 的因子式与显式根对接（§55）
  ==========================================================================

## 问题

§54 只把每个因子的**一个**根（配根）Lean 化，另一个根含 `√`，标为「未机检」。
于是三对因子仍是「一半显式、一半数值」。本批把三对根全部显式化：

| 因子 | 二次式 | 两根 |
| --- | --- | --- |
| 标量 A | `t² − t − h` | `(1 ± √(1+4h))/2` |
| 标量 B | `t² − (3+h)t + 2 + h − h²` | `(3+h ± √(1+2h+5h²))/2` |
| 转动 C（`bc = h − h²`） | `t² − (1+h)t + h − h²` | `(1+h ± √(1−2h+5h²))/2` |

判别式三条恒等式：`1+4h`、`(3+h)²−4(2+h−h²) = 1+2h+5h²`、`(1+h)²−4(h−h²) = 1−2h+5h²`。

## 结果

1. 三条判别式恒等式与正性（`1+4h`、`1+2h+5h²`、`1−2h+5h²` 均 `> 0`），由此两根互异。
2. 三条**因子分解**：`Q(t) = (t − r₊)(t − r₋)`（Vieta：和为 `−p`、积为 `q`，用 `Real.sq_sqrt`）。
3. 判决 `sqrt_root_verdict`：三个因子都满足 `Q(t) = 0 ⟺ t = r₊ ∨ t = r₋`——**四根穷尽**，
   不再有「另一个根只是数值」的缺口。

## 勘误（对 §54.4-3）

§54.4-3 只说「转动 `bc = h − h²` 一侧无闭式配根、未纳入判决」，**没有写出数值**，故笔记本身
无需改动。本批把该侧算出为 **`1.01663934 / 0.10536913`**（判别式 `1−2h+5h² = 0.8304133954`），
并在 §55.5/§55.6 记录。另附一条：`bc = h` 一侧的两根是 `1` 与 `h = 0.12200847`（不为
`1.0678 / 0.0543`，该组数值是草稿期误用判别式所得，从未入笔记）。

## 诚实边界

1. 只用 `Real.sq_sqrt`（`0 ≤ a ⟹ √a² = a`）与四条判别式正性；未用 `√` 的单调性，未用
   `Real.sqrt_lt`，因此不依赖 `√` 的任何深层性质（`1−4h > 0` 一处例外，见下）。
2. 显式根与 §46/§47 的因子式只在**因子层**对接；载体层完整谱（两因子相乘）已由 §46/§47 机检，
   本批不重证。
3. 混型（`t(t−1)(t−2)(t−(1+h)) + (bc)²`）仍无闭式根，本批不碰。
4. `1 − 4h > 0` 的证明用到 `Real.sqrt_lt'`（`√3 < 5/2`）与 `dlmin` 的定义展开；这是本批唯一
   用到 `√` 比较性质的地方，且只用于判别式正性，不进任何根值。
5. 不新增常数、不新增公设；`Δλ_min` 只引用 `GNBridgeAudit.dlmin`。
-/

import MUFPFormalization.PartnerRootAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.SqrtRootAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)

/-! ## 三条判别式恒等式与正性 -/

/-- 判别式恒等式：`(3+h)² − 4(2+h−h²) = 1 + 2h + 5h²`。 -/
theorem disc2_identity :
    (3 + dlmin) ^ 2 - 4 * (2 + dlmin - dlmin ^ 2) = 1 + 2 * dlmin + 5 * dlmin ^ 2 := by
  ring

/-- 判别式恒等式：`(1+h)² − 4(h−h²) = 1 − 2h + 5h²`。 -/
theorem disc3_identity :
    (1 + dlmin) ^ 2 - 4 * (dlmin - dlmin ^ 2) = 1 - 2 * dlmin + 5 * dlmin ^ 2 := by
  ring

/-- 标量 A 的判别式 `1 + 4h > 0`。 -/
theorem disc1_pos : (0 : ℝ) < 1 + 4 * dlmin := by
  have hp := dlmin_pos
  linarith

/-- 标量 B 的判别式 `1 + 2h + 5h² > 0`。 -/
theorem disc2_pos : (0 : ℝ) < 1 + 2 * dlmin + 5 * dlmin ^ 2 := by
  have hp := dlmin_pos
  nlinarith [hp, sq_nonneg dlmin]

/-- 转动 C 的判别式 `1 − 2h + 5h² > 0`。 -/
theorem disc3_pos : (0 : ℝ) < 1 - 2 * dlmin + 5 * dlmin ^ 2 := by
  have hsplit : 1 - 2 * dlmin + 5 * dlmin ^ 2 = 5 * (dlmin - 1 / 5) ^ 2 + 4 / 5 := by
    ring
  have hsq : (0 : ℝ) ≤ (dlmin - 1 / 5) ^ 2 := sq_nonneg _
  linarith

/-! ## 标量 A：`t² − t − h = (t − r₊)(t − r₋)` -/

/-- ★★ **标量 A 的因子分解**：`t² − t − h = (t − (1+√(1+4h))/2)·(t − (1−√(1+4h))/2)`。 -/
theorem scalar_a_factorization (t : ℝ) :
    t ^ 2 - t - dlmin =
      (t - (1 + Real.sqrt (1 + 4 * dlmin)) / 2) *
        (t - (1 - Real.sqrt (1 + 4 * dlmin)) / 2) := by
  have hs : Real.sqrt (1 + 4 * dlmin) ^ 2 = 1 + 4 * dlmin :=
    Real.sq_sqrt (le_of_lt disc1_pos)
  have hsum : (1 + Real.sqrt (1 + 4 * dlmin)) / 2 +
      (1 - Real.sqrt (1 + 4 * dlmin)) / 2 = 1 := by ring
  have hstep : ((1 + Real.sqrt (1 + 4 * dlmin)) / 2) *
      ((1 - Real.sqrt (1 + 4 * dlmin)) / 2) =
      (1 - Real.sqrt (1 + 4 * dlmin) ^ 2) / 4 := by ring
  have hprod : ((1 + Real.sqrt (1 + 4 * dlmin)) / 2) *
      ((1 - Real.sqrt (1 + 4 * dlmin)) / 2) = -dlmin := by
    rw [hstep, hs]
    ring
  have hexp : (t - (1 + Real.sqrt (1 + 4 * dlmin)) / 2) *
      (t - (1 - Real.sqrt (1 + 4 * dlmin)) / 2) =
      t ^ 2 - ((1 + Real.sqrt (1 + 4 * dlmin)) / 2 +
        (1 - Real.sqrt (1 + 4 * dlmin)) / 2) * t +
        ((1 + Real.sqrt (1 + 4 * dlmin)) / 2) *
          ((1 - Real.sqrt (1 + 4 * dlmin)) / 2) := by ring
  rw [hexp, hsum, hprod]
  ring

/-! ## 标量 B：`t² − (3+h)t + 2 + h − h²` -/

/-- ★★ **标量 B 的因子分解**。 -/
theorem scalar_b_factorization (t : ℝ) :
    t ^ 2 - (3 + dlmin) * t + (2 + dlmin - dlmin ^ 2) =
      (t - (3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
        (t - (3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by
  have hs : Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2) ^ 2 =
      1 + 2 * dlmin + 5 * dlmin ^ 2 := Real.sq_sqrt (le_of_lt disc2_pos)
  have hsum : (3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2 +
      (3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2 =
      3 + dlmin := by ring
  have hstep : ((3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      ((3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      ((3 + dlmin) ^ 2 - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2) ^ 2) / 4 := by
    ring
  have hprod : ((3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      ((3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      2 + dlmin - dlmin ^ 2 := by
    rw [hstep, hs]
    ring
  have hexp : (t - (3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      (t - (3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      t ^ 2 - ((3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2 +
        (3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) * t +
        ((3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
          ((3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by ring
  rw [hexp, hsum, hprod]

/-! ## 转动 C：`bc = h − h²` 一侧的第一因子 `t² − (1+h)t + h − h²` -/

/-- ★★ **转动 C 的因子分解**。 -/
theorem rotation_factorization (t : ℝ) :
    t ^ 2 - (1 + dlmin) * t + (dlmin - dlmin ^ 2) =
      (t - (1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
        (t - (1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by
  have hs : Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2) ^ 2 =
      1 - 2 * dlmin + 5 * dlmin ^ 2 := Real.sq_sqrt (le_of_lt disc3_pos)
  have hsum : (1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2 +
      (1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2 =
      1 + dlmin := by ring
  have hstep : ((1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      ((1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      ((1 + dlmin) ^ 2 - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2) ^ 2) / 4 := by
    ring
  have hprod : ((1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      ((1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      dlmin - dlmin ^ 2 := by
    rw [hstep, hs]
    ring
  have hexp : (t - (1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
      (t - (1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) =
      t ^ 2 - ((1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2 +
        (1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) * t +
        ((1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) *
          ((1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by ring
  rw [hexp, hsum, hprod]

/-! ## 两根互异 -/

/-- 三对根各自互异（判别式正、`√` 正）。 -/
theorem sqrt_pairs_distinct :
    ((1 + Real.sqrt (1 + 4 * dlmin)) / 2) ≠ ((1 - Real.sqrt (1 + 4 * dlmin)) / 2) ∧
    ((3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) ≠
        ((3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) ∧
    ((1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) ≠
        ((1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by
  have h1 : (0 : ℝ) < Real.sqrt (1 + 4 * dlmin) := Real.sqrt_pos_of_pos disc1_pos
  have h2 : (0 : ℝ) < Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2) :=
    Real.sqrt_pos_of_pos disc2_pos
  have h3 : (0 : ℝ) < Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2) :=
    Real.sqrt_pos_of_pos disc3_pos
  refine ⟨by intro hc; linarith, by intro hc; linarith, by intro hc; linarith⟩

/-! ## 判决：四根穷尽 -/

/-- ★★ **含 `√` 根的判决**：三个因子都满足 `Q(t) = 0 ⟺ t = r₊ ∨ t = r₋`（四根穷尽）。 -/
theorem sqrt_root_verdict :
    (∀ t : ℝ, t ^ 2 - t - dlmin = 0 ↔
        t = (1 + Real.sqrt (1 + 4 * dlmin)) / 2 ∨
          t = (1 - Real.sqrt (1 + 4 * dlmin)) / 2) ∧
    (∀ t : ℝ, t ^ 2 - (3 + dlmin) * t + (2 + dlmin - dlmin ^ 2) = 0 ↔
        t = (3 + dlmin + Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2 ∨
          t = (3 + dlmin - Real.sqrt (1 + 2 * dlmin + 5 * dlmin ^ 2)) / 2) ∧
    (∀ t : ℝ, t ^ 2 - (1 + dlmin) * t + (dlmin - dlmin ^ 2) = 0 ↔
        t = (1 + dlmin + Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2 ∨
          t = (1 + dlmin - Real.sqrt (1 - 2 * dlmin + 5 * dlmin ^ 2)) / 2) := by
  refine ⟨?_, ?_, ?_⟩
  · intro t
    constructor
    · intro h
      rw [scalar_a_factorization t] at h
      rcases mul_eq_zero.mp h with h' | h'
      · exact Or.inl (sub_eq_zero.mp h')
      · exact Or.inr (sub_eq_zero.mp h')
    · intro h
      rcases h with h' | h'
      · rw [h', scalar_a_factorization]
        norm_num
      · rw [h', scalar_a_factorization]
        norm_num
  · intro t
    constructor
    · intro h
      rw [scalar_b_factorization t] at h
      rcases mul_eq_zero.mp h with h' | h'
      · exact Or.inl (sub_eq_zero.mp h')
      · exact Or.inr (sub_eq_zero.mp h')
    · intro h
      rcases h with h' | h'
      · rw [h', scalar_b_factorization]
        norm_num
      · rw [h', scalar_b_factorization]
        norm_num
  · intro t
    constructor
    · intro h
      rw [rotation_factorization t] at h
      rcases mul_eq_zero.mp h with h' | h'
      · exact Or.inl (sub_eq_zero.mp h')
      · exact Or.inr (sub_eq_zero.mp h')
    · intro h
      rcases h with h' | h'
      · rw [h', rotation_factorization]
        norm_num
      · rw [h', rotation_factorization]
        norm_num

/-! ## 转动 C 的第二因子：`t² − 3t + (2+h)`（`bc = h` 一侧的另一支） -/

/-- `1 − 4h > 0`：`h = (√3−1)/6 < 1/4`。 -/
theorem disc4_pos : (0 : ℝ) < 1 - 4 * dlmin := by
  have h3 : Real.sqrt 3 < 5 / 2 := by
    rw [Real.sqrt_lt' (by norm_num : (0 : ℝ) < 5 / 2)]
    norm_num
  have hd : dlmin = (Real.sqrt 3 - 1) / 6 := rfl
  rw [hd]
  nlinarith

/-- ★★ **转动第二因子的因子分解**：`t² − 3t + (2+h) = (t − (3+√(1−4h))/2)(t − (3−√(1−4h))/2)`。 -/
theorem rot_b_factorization (t : ℝ) :
    t ^ 2 - 3 * t + (2 + dlmin) =
      (t - (3 + Real.sqrt (1 - 4 * dlmin)) / 2) *
        (t - (3 - Real.sqrt (1 - 4 * dlmin)) / 2) := by
  have hs : Real.sqrt (1 - 4 * dlmin) ^ 2 = 1 - 4 * dlmin :=
    Real.sq_sqrt (le_of_lt disc4_pos)
  have hexp : (t - (3 + Real.sqrt (1 - 4 * dlmin)) / 2) *
      (t - (3 - Real.sqrt (1 - 4 * dlmin)) / 2) =
      t ^ 2 - ((3 + Real.sqrt (1 - 4 * dlmin)) / 2 +
        (3 - Real.sqrt (1 - 4 * dlmin)) / 2) * t +
        ((3 + Real.sqrt (1 - 4 * dlmin)) / 2) *
          ((3 - Real.sqrt (1 - 4 * dlmin)) / 2) := by ring
  have hsum : (3 + Real.sqrt (1 - 4 * dlmin)) / 2 +
      (3 - Real.sqrt (1 - 4 * dlmin)) / 2 = 3 := by ring
  have hstep : ((3 + Real.sqrt (1 - 4 * dlmin)) / 2) *
      ((3 - Real.sqrt (1 - 4 * dlmin)) / 2) =
      (9 - Real.sqrt (1 - 4 * dlmin) ^ 2) / 4 := by ring
  have hprod : ((3 + Real.sqrt (1 - 4 * dlmin)) / 2) *
      ((3 - Real.sqrt (1 - 4 * dlmin)) / 2) = 2 + dlmin := by
    rw [hstep, hs]
    ring
  rw [hexp, hsum, hprod]

/-- 转动第二因子的两根穷尽：`Q(t) = 0 ⟺ t = r₊ ∨ t = r₋`。 -/
theorem rot_b_two_roots_iff (t : ℝ) :
    t ^ 2 - 3 * t + (2 + dlmin) = 0 ↔
      t = (3 + Real.sqrt (1 - 4 * dlmin)) / 2 ∨
        t = (3 - Real.sqrt (1 - 4 * dlmin)) / 2 := by
  constructor
  · intro h
    rw [rot_b_factorization t] at h
    rcases mul_eq_zero.mp h with h' | h'
    · exact Or.inl (sub_eq_zero.mp h')
    · exact Or.inr (sub_eq_zero.mp h')
  · intro h
    rcases h with h' | h'
    · rw [h', rot_b_factorization]
      norm_num
    · rw [h', rot_b_factorization]
      norm_num

end MUFPF.SqrtRootAudit
