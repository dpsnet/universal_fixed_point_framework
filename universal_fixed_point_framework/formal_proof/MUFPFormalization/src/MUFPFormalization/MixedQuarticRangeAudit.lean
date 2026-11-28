/-
  §66 混型四次的实根分期与大耦合的全复化（第 117 批）

## 问题

§54/§55/§56/§61/§62/§63/§64/§65 反复登记同一条开口：混型四次
`t(t−1)(t−2)(t−(1+h)) + (bc)²` 在 `bc ≠ 0` 时**没有闭式根**。
根值没有闭式，并不意味着结构上无从判断：实根的**个数**由基式的两个局部极小深度决定。
本批把这条从「无闭式」推到两件可判定的事：

1. 四个框架点上的读数恒为 `(bc)²`（基式在 `0, 1, 2, 1+h` 处为零）；
2. 耦合一旦超过显式阈值，混型谱**没有任何实点**——即四次全复、成两对共轭。

## 结果

1. `mixed_base_at_zero` / `mixed_base_at_one` / `mixed_base_at_two` / `mixed_base_at_sm_root`：
   基式在四个框架点为零 ⟹ `mixed_reading_at_base_roots`：四点读数恒为 `(bc)²`。
2. `mixed_base_at_half`（`= −3/16 − 3h/8`）、`mixed_base_at_three_halves`（`= −3/16 + 3h/8`）、
   `mixed_base_at_three`（`= 12 − 6h`）及其符号推论。
3. `mixed_base_lower_bound`：`∀ t, −81 ≤ mixedBase t`（分段：`t ≤ 0` 四因子非正 ⟹ 积非负；
   `0 < t ≤ 3` 四因子绝对值各 ≤ 3 ⟹ 积绝对值 ≤ 81；`3 < t` 四因子全正）。
4. `mixed_char_pos_of_large_q` / `mixed_char_no_root_of_large_q`：`81 < (bc)²` ⟹ 无实零点。
5. `mixed_char_coupling15_no_root`：条件式 `B = 15`（即 `bc = 15`，`(bc)² = 225`）⟹ 混型谱全复。
6. `mixed_quartic_range_verdict`：判决合取。

## 诚实边界

1. 阈值 81 是**粗界**（数值真阈值见 §66.4：`q₁ = 0.293556`、`q₂ = 0.207384`），只用于排除大耦合，不用于刻画分期点。
2. 「`0 < q < q₂` ⟹ 4 实根；`q₂ < q < q₁` ⟹ 2 实根」需要介值定理，本批**未机检**（§66.7-1）。
3. 全复 ⟹ 「成两对共轭」是实系数四次的代数事实，本批只证「无实零点」，未证共轭配对。
4. `B = 15` 本身仍是 §26 的**条件式**登记，不是已确立的框架值；本定理只说明「若采纳该条件，谱必全复」。
-/

import MUFPFormalization.MixedSymmetryAudit
import MUFPFormalization.SmRootAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedQuarticRangeAudit

open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.SmRootAudit (dlmin_lt_half)

/-- 基式在 `t = 0` 处为零。 -/
theorem mixed_base_at_zero : mixedBase 0 = 0 := by
  unfold mixedBase
  norm_num

/-- 基式在 `t = 1` 处为零。 -/
theorem mixed_base_at_one : mixedBase 1 = 0 := by
  unfold mixedBase
  norm_num

/-- 基式在 `t = 2` 处为零。 -/
theorem mixed_base_at_two : mixedBase 2 = 0 := by
  unfold mixedBase
  norm_num

/-- 基式在 `t = 1 + h` 处为零。 -/
theorem mixed_base_at_sm_root : mixedBase (1 + dlmin) = 0 := by
  unfold mixedBase
  ring

/-- ★ **四个框架点上的读数恒为 `(bc)²`**：基式在这四点为零，耦合无法把读数拉开。 -/
theorem mixed_reading_at_base_roots (b c : ℝ) :
    mixedChar 0 b c = (b * c) ^ 2 ∧ mixedChar 1 b c = (b * c) ^ 2 ∧
      mixedChar 2 b c = (b * c) ^ 2 ∧ mixedChar (1 + dlmin) b c = (b * c) ^ 2 := by
  unfold mixedChar
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [mixed_base_at_zero]; ring
  · rw [mixed_base_at_one]; ring
  · rw [mixed_base_at_two]; ring
  · rw [mixed_base_at_sm_root]; ring

/-- 基式在 `t = 1/2` 处：`−3/16 − 3h/8`（第一个凹陷内部的采样点）。 -/
theorem mixed_base_at_half : mixedBase (1 / 2) = -(3 / 16) - (3 / 8) * dlmin := by
  unfold mixedBase
  ring

/-- 基式在 `t = 3/2` 处：`−3/16 + 3h/8`（第二个凹陷内部的采样点）。 -/
theorem mixed_base_at_three_halves : mixedBase (3 / 2) = -(3 / 16) + (3 / 8) * dlmin := by
  unfold mixedBase
  ring

/-- 基式在 `t = 3` 处：`12 − 6h`（`t = 2` 右侧，符号已转正）。 -/
theorem mixed_base_at_three : mixedBase 3 = 12 - 6 * dlmin := by
  unfold mixedBase
  ring

/-- `t = 1/2` 处基式为负。 -/
theorem mixed_base_at_half_neg : mixedBase (1 / 2) < 0 := by
  rw [mixed_base_at_half]
  nlinarith [dlmin_pos]

/-- `t = 3/2` 处基式为负（用 `h < 1/2`）。 -/
theorem mixed_base_at_three_halves_neg : mixedBase (3 / 2) < 0 := by
  rw [mixed_base_at_three_halves]
  nlinarith [dlmin_pos, dlmin_lt_half]

/-- `t = 3` 处基式为正。 -/
theorem mixed_base_at_three_pos : 0 < mixedBase 3 := by
  rw [mixed_base_at_three]
  nlinarith [dlmin_pos, dlmin_lt_half]

/-- ★ **基式的全局下界**：`∀ t, −81 ≤ mixedBase t`。 -/
theorem mixed_base_lower_bound (t : ℝ) : -81 ≤ mixedBase t := by
  have hpos : 0 < dlmin := dlmin_pos
  have hlt : dlmin < 1 / 2 := dlmin_lt_half
  rcases le_total t 0 with hle | hge
  · -- t ≤ 0：四个因子全非正 ⟹ 积非负
    have h1 : 0 ≤ t * (t - 1) := mul_nonneg_of_nonpos_of_nonpos hle (by linarith)
    have h2 : 0 ≤ (t - 2) * (t - (1 + dlmin)) :=
      mul_nonneg_of_nonpos_of_nonpos (by linarith) (by linarith)
    have hfac : mixedBase t = (t * (t - 1)) * ((t - 2) * (t - (1 + dlmin))) := by
      unfold mixedBase
      ring
    rw [hfac]
    nlinarith [h1, h2]
  · rcases le_total t 3 with h3 | h3
    · -- 0 < t ≤ 3：四因子绝对值各 ≤ 3 ⟹ 积绝对值 ≤ 81
      have ht : |t| ≤ 3 := abs_le.mpr ⟨by linarith, by linarith⟩
      have hd1 : |t - 1| ≤ 3 := abs_le.mpr ⟨by linarith, by linarith⟩
      have hd2 : |t - 2| ≤ 3 := abs_le.mpr ⟨by linarith, by linarith⟩
      have hd3 : |t - (1 + dlmin)| ≤ 3 := abs_le.mpr ⟨by linarith, by linarith⟩
      have habs : |mixedBase t| = |t| * |t - 1| * |t - 2| * |t - (1 + dlmin)| := by
        unfold mixedBase
        rw [abs_mul, abs_mul, abs_mul]
      have h01 : |t| * |t - 1| ≤ 3 * 3 :=
        mul_le_mul ht hd1 (abs_nonneg (t - 1)) (by norm_num)
      have h012 : |t| * |t - 1| * |t - 2| ≤ 3 * 3 * 3 :=
        mul_le_mul h01 hd2 (abs_nonneg (t - 2)) (by norm_num)
      have hprod : |mixedBase t| ≤ 81 := by
        rw [habs]
        calc |t| * |t - 1| * |t - 2| * |t - (1 + dlmin)|
            ≤ (3 * 3 * 3) * 3 :=
              mul_le_mul h012 hd3 (abs_nonneg (t - (1 + dlmin))) (by norm_num)
          _ = 81 := by norm_num
      linarith [neg_abs_le (mixedBase t), hprod]
    · -- 3 < t：四个因子全正 ⟹ 积非负
      have hfac : mixedBase t = t * ((t - 1) * ((t - 2) * (t - (1 + dlmin)))) := by
        unfold mixedBase
        ring
      have h2 : 0 < (t - 2) * (t - (1 + dlmin)) :=
        mul_pos (by linarith) (by linarith)
      have h1 : 0 < (t - 1) * ((t - 2) * (t - (1 + dlmin))) :=
        mul_pos (by linarith) h2
      rw [hfac]
      nlinarith [h1, hge]

/-- ★ **大耦合 ⟹ 混型读数恒正**：`81 < (bc)²` 时任何 `t` 上 `mixedChar t b c > 0`。 -/
theorem mixed_char_pos_of_large_q (t b c : ℝ) (hq : 81 < (b * c) ^ 2) :
    0 < mixedChar t b c := by
  unfold mixedChar
  have hlb := mixed_base_lower_bound t
  nlinarith

/-- ★ **大耦合 ⟹ 混型谱无实点**。 -/
theorem mixed_char_no_root_of_large_q (t b c : ℝ) (hq : 81 < (b * c) ^ 2) :
    mixedChar t b c ≠ 0 := by
  intro hzero
  have hpos := mixed_char_pos_of_large_q t b c hq
  linarith

/-- ★★ **条件式 `B = 15` 的混型谱全复**：`bc = 15`（`(bc)² = 225 > 81`）⟹ 无实零点。 -/
theorem mixed_char_coupling15_no_root (t b c : ℝ) (hb : b * c = 15) :
    mixedChar t b c ≠ 0 := by
  apply mixed_char_no_root_of_large_q
  rw [hb]
  norm_num

/-- ★★ **§66 判决**：框架点读数恒为 `(bc)²`；大耦合（含 `B = 15`）⟹ 混型谱全复。 -/
theorem mixed_quartic_range_verdict (b c b' c' : ℝ) (hb : b' * c' = 15) :
    (mixedChar 0 b c = (b * c) ^ 2 ∧ mixedChar 1 b c = (b * c) ^ 2 ∧
        mixedChar 2 b c = (b * c) ^ 2 ∧ mixedChar (1 + dlmin) b c = (b * c) ^ 2) ∧
      (∀ t : ℝ, mixedChar t b' c' ≠ 0) := by
  refine ⟨mixed_reading_at_base_roots b c, ?_⟩
  intro t
  exact mixed_char_coupling15_no_root t b' c' hb

end MUFPF.MixedQuarticRangeAudit
