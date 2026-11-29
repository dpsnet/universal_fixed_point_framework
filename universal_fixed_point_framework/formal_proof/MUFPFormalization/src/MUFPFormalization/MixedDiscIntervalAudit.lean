import MUFPFormalization.MixedDiscriminantAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §82 判别式的有理上下界（`Δ ∈ (4.0149, 4.015)`）

§81 只机检了 `Δ > 4`，`Δ` 的精确值仍只是数值（`4.0149964468…`）。本模块把 `c₂` 的窗口
从 `10⁻⁴` 收到 `10⁻⁶`，用 §77 的 `h` 细界做区间算术，把判别式夹进宽度 `10⁻⁴` 的有理区间：

- `k_fine_bounds`：`k = 4c − (4+h) ∈ (242191/2000000, 363311/3000000)`；
- `mixedQuot_self_fine_bounds`：`Q(c,c) ∈ (−1.00008323…, −1.00008247…)`；
- `mixedQuotDisc_fine_bounds`：`4.0149 < Δ(c) < 4.015`。

单调方向（本批先错后正的要点）：`Δ = k² − 4Q(c,c)`，其中

- `k` 随 `c` 增、随 `h` 减；故 `k²` 的上界在 `(c_hi, h_lo)`、下界在 `(c_lo, h_hi)`；
- `Q(c,c) = 6c² − 3(4+h)c + (5+3h)` 随 `c` 增、但**随 `h` 减**（`∂Q/∂h = 3(1−c) < 0`）；
- `Δ` 随 `c` 减、但**随 `h` 增**（`Δ = −8c² + 4c(4+h) + (4+h)² − 12h − 20`，`∂Δ/∂h = 4c + 2h − 4 > 0`）；
  四角排序为 `(c_hi,h_lo) < (c_hi,h_hi) < (c_lo,h_lo) < (c_lo,h_hi)`。本段原有「随 `h` 都减、
  上界在 `(c_lo,h_lo)`」一句系方向误记，第 134 批（§84）订正；本模块的定理只借 `k`、`Q` 各自
  的单调性合成，方向无误，结论不受影响（§84 的 `disc_narrow_bounds` 给出更窄的四角夹）。
-/

namespace MUFPF.MixedDiscIntervalAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open Polynomial
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv continuous_dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedBase_double_factor)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine)
open MUFPF.MixedDiscriminantAudit (mixedQuotDisc mixedQuotDisc_eq_coeff)

/-- `dv(1.060776) = A + B·h` 的线性展开（`B > 0`）。 -/
theorem dv_1060776_linear :
    dv ((1060776 : ℝ) / 1000000)
      = -58913106134827 / 488281250000000
        + (15451856773 / 15625000000) * dlmin := by
  unfold dv
  ring

/-- `dv(1.060778) = A + B·h` 的线性展开（`B > 0`）。 -/
theorem dv_1060778_linear :
    dv ((1060778 : ℝ) / 1000000)
      = -3770561022246131 / 31250000000000000
        + (247229526037 / 250000000000) * dlmin := by
  unfold dv
  ring

/-- `dv(1.060776) > 0`（下界取在 `h` 下端）。 -/
theorem dv_1060776_pos : 0 < dv ((1060776 : ℝ) / 1000000) := by
  have hlo := dlmin_gt_fine
  rw [dv_1060776_linear]
  nlinarith

/-- `dv(1.060778) < 0`（上界取在 `h` 上端）。 -/
theorem dv_1060778_neg : dv ((1060778 : ℝ) / 1000000) < 0 := by
  have hhi := dlmin_lt_fine
  rw [dv_1060778_linear]
  nlinarith

/-- `10⁻⁶` 细窗内仍有临界点（`c₂ ∈ (1.060776, 1.060778)`）。 -/
theorem exists_critical_mid_fine :
    ∃ c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000), dv c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => -dv t)
      (Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :=
    continuous_dv.neg.continuousOn
  have himg :=
    intermediate_value_Ioo
      (show ((1060776 : ℝ) / 1000000) ≤ ((1060778 : ℝ) / 1000000) by norm_num) hcont
  have hmem : (0 : ℝ) ∈
      Set.Ioo (-dv ((1060776 : ℝ) / 1000000)) (-dv ((1060778 : ℝ) / 1000000)) :=
    ⟨by linarith [dv_1060776_pos], by linarith [dv_1060778_neg]⟩
  obtain ⟨c, hc, hcz⟩ :=
    show ∃ x ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000), -dv x = 0 from by
      simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem
  exact ⟨c, hc, neg_eq_zero.mp hcz⟩

/-- `k = 4c − (4+h)` 的细界：`k ∈ (242191/2000000, 363311/3000000)`。 -/
theorem k_fine_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    (242191 : ℝ) / 2000000 < 4 * c - (4 + dlmin) ∧
      4 * c - (4 + dlmin) < (363311 : ℝ) / 3000000 := by
  have hlo := dlmin_gt_fine
  have hhi := dlmin_lt_fine
  exact ⟨by linarith [hc.1, hhi], by linarith [hc.2, hlo]⟩

/-- 顶点值 `Q(c,c) = 6c² − 3(4+h)c + (5+3h)` 的细界（随 `h` 递减，故下界取 `h` 上端）。 -/
theorem mixedQuot_self_fine_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    (-250020808183 : ℝ) / 250000000000 < mixedQuot c c ∧
      mixedQuot c c < (-500041237873 : ℝ) / 500000000000 := by
  have hlo := dlmin_gt_fine
  have hhi := dlmin_lt_fine
  have hQ := mixedQuot_self c
  rw [hQ]
  exact ⟨by nlinarith [hc.1, hc.2, hlo, hhi], by nlinarith [hc.1, hc.2, hlo, hhi]⟩

/-- ★ 判别式的有理上下界：`c ∈ (1.060776, 1.060778)` 时 `4.0149 < Δ(c) < 4.015`。 -/
theorem mixedQuotDisc_fine_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    (40149 : ℝ) / 10000 < mixedQuotDisc c ∧ mixedQuotDisc c < (803 : ℝ) / 200 := by
  obtain ⟨hk1, hk2⟩ := k_fine_bounds hc
  obtain ⟨hq1, hq2⟩ := mixedQuot_self_fine_bounds hc
  have hkpos : (0 : ℝ) < (242191 : ℝ) / 2000000 := by norm_num
  have hsq1 : ((242191 : ℝ) / 2000000) ^ 2 ≤ (4 * c - (4 + dlmin)) ^ 2 := by
    nlinarith [hk1, hkpos]
  have hsq2 : (4 * c - (4 + dlmin)) ^ 2 ≤ ((363311 : ℝ) / 3000000) ^ 2 := by
    nlinarith [hk1, hk2]
  unfold mixedQuotDisc
  constructor
  · nlinarith [hsq1, hq2]
  · nlinarith [hsq2, hq1]

/-- ★ **判决**：存在 `10⁻⁶` 细窗内的临界点，其切根水平判别式夹在 `(4.0149, 4.015)`。 -/
theorem disc_fine_verdict :
    ∃ c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000),
      dv c = 0 ∧ (40149 : ℝ) / 10000 < mixedQuotDisc c ∧
        mixedQuotDisc c < (803 : ℝ) / 200 := by
  obtain ⟨c, hc, hz⟩ := exists_critical_mid_fine
  obtain ⟨h1, h2⟩ := mixedQuotDisc_fine_bounds hc
  exact ⟨c, hc, hz, h1, h2⟩

end MUFPF.MixedDiscIntervalAudit
