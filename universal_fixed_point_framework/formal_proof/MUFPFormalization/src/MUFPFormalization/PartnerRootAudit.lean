/-
  PartnerRootAudit.lean — R-ae：入口幅度的「配根」——纯型入口同时把非层根拖进谱（§54）
  ==========================================================================

## 问题

§52 把归零集读成「谱入口表」（哪个幅度把哪个退化点 `t = 1`、`t = 1+h` 推进谱），
§53 又把 `B = 0` 一侧的谱补成完整四根。两处合起来容易被读成一句话：
**「只要幅度调对，谱就恢复成层并」**。本批查这句话的后半截——入口幅度下，谱的另一半到底是什么。

## 结果（机检，均在 §46/§47 的因式化可用的 `t` 上取根）

| 幅度 | 入口点 | 配根（同因子给出的另一个根） |
| --- | --- | --- |
| 纯标量 `s² = h` | `t = 1` | `t = 2 + h = 2.12200847` |
| 纯标量 `s² = h + h²` | `t = 1 + h` | `t = −h = −0.12200847` |
| 纯转动 `bc = h` | `t = 1` | `t = h = 0.12200847` |

## 判决

1. **纯型的入口幅度同时引入一个非层根**：`2 + h` 高于物理层最大根 `2`、`−h` 低于 `0`、
   `h` 落在 `(0,1)` 内部——三者都不是层值 `{0, 2, 1, 1+h}`。故「入口 ⟹ 谱恢复为层并」**不成立**：
   入口把一个退化点推进谱的代价，是同时把一个层外值推进谱。
2. **只有混型零耦合真正恢复层并**（§53）：`bc = 0` 使载体退化为三角，谱恰为 `{0, 2, 1, 1+h}`，
   没有额外根；而纯型的两个非零归零幅度都带配根。
3. 这条把 §52 的表读法收严：入口表回答「哪个幅度碰得到退化点」，配根回答「碰到之后谱变成什么」。
   两者合起来才是完整的谱像——**入口不是修复，是一次位移**。

## 诚实边界

1. 配根由 §46/§47 的因式化在**可逆点**上算出（`t ≠ 1`、`t ≠ 1+h`）；`t = 1`、`t = 1+h` 两点上
   D 侧 Schur 失效，本批不在那两点用因式化，故「入口点」的读数仍取 §52 的独立结论。
2. 因式化的另一因子还有第二根：`s² = h` 时第一因子 `t² − t − h` 的两根为 `(1 ± √(1+4h))/2`
   （`1.10992`、`−0.10992`），含 `√`，本批**未 Lean 化**，只在 §54.5 的 numpy 复核里列出。
   同理 `s² = h + h²` 时第二因子 `t² − (3+h)t + 2 + h − h²` 的两根（`2.13512`、`0.98689`）亦未 Lean 化。
3. 转动型在 `bc = h − h²` 一侧的配根为 `(1+h ± √(1−2h+5h²))/2`（`1.0678`、`0.0543`），
   同样含 `√`、未 Lean 化。
4. 不判「配根是否应当被读出」——那是载体/读数的物理指认层；不裁决任何理论选择。
5. 不新增常数、不新增公设；`Δλ_min` 只引用 `GNBridgeAudit.dlmin`。
-/

import MUFPFormalization.BZeroSpectrumAudit
import MUFPFormalization.SpectralEntryAudit
import MUFPFormalization.TwoWaySpectrumAudit
import MUFPFormalization.PureTypeSpectrumAudit
import MUFPFormalization.ZeroLocusTrichotomyAudit
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.PartnerRootAudit

open MUFPF.IntertwinerExistenceAudit (diag2 dlmin_in_unit_interval)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.ReadingZeroAudit (scalBlk)
open MUFPF.ZeroLocusTrichotomyAudit (rotBlk)
open MUFPF.SpectralEntryAudit (scalar_gap_enters scalar_gap_plus_sq_enters
  rotation_gap_enters)
open MUFPF.TwoWaySpectrumAudit (scalar_coupling_spectrum_factorization)
open MUFPF.PureTypeSpectrumAudit (rotation_pure_factorization)

abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ

/-! ## 纯标量的配根 -/

/-- ★★ **`s² = h` 的配根 `2 + h`**：`det ((2+h)•1₄ − scalBlk s s) = 0`。
    `2+h` 高于物理层最大根 `2`，不是层值。 -/
theorem scalar_partner_root_at_gap (s : ℝ) (hs : s * s = dlmin) :
    Matrix.det ((2 + dlmin) • (1 : M4) - scalBlk s s) = 0 := by
  have h1 : (2 + dlmin : ℝ) ≠ 1 := by intro hc; linarith [dlmin_pos]
  have h2 : (2 + dlmin : ℝ) ≠ 1 + dlmin := by intro hc; linarith [dlmin_pos]
  have hs2 : s ^ 2 = dlmin := by rw [pow_two]; exact hs
  rw [MUFPF.ReadingZeroAudit.scalBlk]
  rw [scalar_coupling_spectrum_factorization (2 + dlmin) s h1 h2, hs2]
  ring

/-- ★★ **`s² = h + h²` 的配根 `−h`**：`det ((−h)•1₄ − scalBlk s s) = 0`。
    `−h` 低于物理层最小根 `0`，不是层值。 -/
theorem scalar_partner_root_at_gap_plus_sq (s : ℝ) (hs : s * s = dlmin + dlmin ^ 2) :
    Matrix.det ((-dlmin) • (1 : M4) - scalBlk s s) = 0 := by
  have h1 : (-dlmin : ℝ) ≠ 1 := by intro hc; linarith [dlmin_pos]
  have h2 : (-dlmin : ℝ) ≠ 1 + dlmin := by intro hc; linarith [dlmin_pos]
  have hs2 : s ^ 2 = dlmin + dlmin ^ 2 := by rw [pow_two]; exact hs
  rw [MUFPF.ReadingZeroAudit.scalBlk]
  rw [scalar_coupling_spectrum_factorization (-dlmin) s h1 h2, hs2]
  ring

/-! ## 纯转动的配根 -/

/-- ★★ **`bc = h` 的配根 `h`**：`det (h • 1₄ − rotBlk b c) = 0`。
    `h` 落在 `(0,1)` 内部，不是层值。 -/
theorem rotation_partner_root_at_gap (b c : ℝ) (hbc : b * c = dlmin) :
    Matrix.det (dlmin • (1 : M4) - rotBlk b c) = 0 := by
  have h1 : dlmin ≠ 1 := ne_of_lt dlmin_in_unit_interval.2
  have h2 : dlmin ≠ 1 + dlmin := by intro hc; linarith [dlmin_pos]
  rw [MUFPF.ZeroLocusTrichotomyAudit.rotBlk]
  rw [rotation_pure_factorization dlmin b c h1 h2, hbc]
  ring

/-! ## 三个配根都不是层值 -/

/-- `2 + h` 不是层值：高于 `2`、非 `0/1/1+h`。 -/
theorem gap_partner_data :
    0 < 2 + dlmin ∧ (2 + dlmin) ≠ 2 ∧ (2 + dlmin) ≠ 1 ∧ (2 + dlmin) ≠ 1 + dlmin := by
  refine ⟨by linarith [dlmin_pos], by linarith [dlmin_pos], by linarith [dlmin_pos],
    by linarith [dlmin_pos]⟩

/-- `2 + h` 严格高于物理层最大根 `2`。 -/
theorem gap_partner_above_two : (2 : ℝ) < 2 + dlmin := by
  have hp := dlmin_pos
  linarith

/-- `−h` 不是层值：低于 `0`、非 `1/2/1+h`。 -/
theorem minus_gap_data :
    -dlmin < 0 ∧ (-dlmin) ≠ 1 ∧ (-dlmin) ≠ 2 ∧ (-dlmin) ≠ 1 + dlmin := by
  refine ⟨by linarith [dlmin_pos], by linarith [dlmin_pos], by linarith [dlmin_pos],
    by linarith [dlmin_pos]⟩

/-- `−h` 严格低于物理层最小根 `0`。 -/
theorem minus_gap_below_zero : -dlmin < (0 : ℝ) := by
  have hp := dlmin_pos
  linarith

/-- `h` 不是层值：落在 `(0,1)`、非 `1/1+h`。 -/
theorem gap_data :
    0 < dlmin ∧ dlmin < 1 ∧ dlmin ≠ 1 ∧ dlmin ≠ 1 + dlmin := by
  have hp := dlmin_pos
  have hlt := dlmin_in_unit_interval.2
  refine ⟨hp, hlt, ne_of_lt hlt, by intro hc; linarith⟩

/-! ## 判决 -/

/-- ★★ **配根判决**：纯标量两幅度各带一个层外配根（`2+h`、`−h`），纯转动 `bc = h` 带 `h`；
    三者都不在层值集 `{0, 2, 1, 1+h}` 内。故「入口 ⟹ 谱恢复层并」不成立。 -/
theorem partner_root_verdict :
    (∀ s : ℝ, s * s = dlmin →
        Matrix.det ((1 : ℝ) • (1 : M4) - scalBlk s s) = 0 ∧
          Matrix.det ((2 + dlmin) • (1 : M4) - scalBlk s s) = 0 ∧
          0 < 2 + dlmin ∧ (2 + dlmin) ≠ 2 ∧ (2 + dlmin) ≠ 1 ∧
            (2 + dlmin) ≠ 1 + dlmin) ∧
    (∀ s : ℝ, s * s = dlmin + dlmin ^ 2 →
        Matrix.det ((1 + dlmin) • (1 : M4) - scalBlk s s) = 0 ∧
          Matrix.det ((-dlmin) • (1 : M4) - scalBlk s s) = 0 ∧
          -dlmin < 0 ∧ (-dlmin) ≠ 1 ∧ (-dlmin) ≠ 2 ∧ (-dlmin) ≠ 1 + dlmin) ∧
    (∀ b c : ℝ, b * c = dlmin →
        Matrix.det ((1 : ℝ) • (1 : M4) - rotBlk b c) = 0 ∧
          Matrix.det (dlmin • (1 : M4) - rotBlk b c) = 0 ∧
          0 < dlmin ∧ dlmin < 1 ∧ dlmin ≠ 1 ∧ dlmin ≠ 1 + dlmin) :=
  ⟨fun s hs => by
      obtain ⟨e, _⟩ := scalar_gap_enters s s hs
      exact ⟨e, scalar_partner_root_at_gap s hs, gap_partner_data⟩,
    fun s hs => by
      obtain ⟨e, _⟩ := scalar_gap_plus_sq_enters s s hs
      exact ⟨e, scalar_partner_root_at_gap_plus_sq s hs, minus_gap_data⟩,
    fun b c hbc => by
      obtain ⟨e, _⟩ := rotation_gap_enters b c hbc
      exact ⟨e, rotation_partner_root_at_gap b c hbc, gap_data⟩⟩

end MUFPF.PartnerRootAudit
