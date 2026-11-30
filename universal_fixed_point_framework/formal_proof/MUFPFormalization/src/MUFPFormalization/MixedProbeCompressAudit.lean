import MUFPFormalization.MixedThresholdLocalizeAudit
import MUFPFormalization.MixedTaylorAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §89 探针带再压两个量级：先把 `c₁`/`c₃` 收到 `10⁻⁶`，再在窗中点重设探针

§85 的两条残带 `q₂ ∈ (0.20738402, 0.20738403)`、`q₁ ∈ (0.29355592, 0.29355594)`
宽度各为 `1e-8` / `2e-8`。§88.7 诊断出带宽主因不是 `h` 窗，而是**探针到根的距离**：
偏移是 `(s−c)² · Q`，`s₃` 距 `c₃` 约 `7.3e-6`，偏移固定 `4.7e-9`，单靠压 `h` 无效。

本批换了次序：先用 `dv` 在四个相邻有理点上的符号变化把 `c₁`、`c₃` 的窗从 §77 的
`1e-4` 收到 `1e-6`，再把探针挪到新窗**中点**（距根 `≤ 5e-7`）。此时两项误差都变小：

- 探针值本身的带宽 `= |∂base/∂h| · Δh ≈ 0.34 · 1.67e-10 ≈ 5.7e-11`；
- 偏移项 `≤ (5e-7)² · 3 = 7.5e-13`。

合起来 `≈ 6e-11`，比 §85 窄两个数量级：

- `q₁ ∈ (0.293555927302, 0.293555927364)`（宽 `6.2e-11`）；
- `q₂ ∈ (0.207384024977, 0.207384025037)`（宽 `6.0e-11`）。

两条真值 `q₁ = 0.293555927337065`、`q₂ = 0.207384025002523` 都落在新带内。
`micro_band_within_old` 机检新带严格包含于 §85 旧带，故 §85 的三档结论对新带自动成立。
-/

namespace MUFPF.MixedProbeCompressAudit

open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv continuous_dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedBase_double_factor)
open MUFPF.MixedThresholdLocalizeAudit (dlmin_gt_ultra dlmin_lt_ultra)

/-! ## §89-a `dv` 在四个探针上的线性展开与符号（`c₁` 窗 `10⁻⁶`、`c₃` 窗 `10⁻⁶`） -/

/-- `dv(0.306771) = A + B·h`（`B < 0`）。 -/
theorem dv_probe_low_lo_linear :
    dv ((306771 : ℝ) / 1000000)
      = (13471902900152011 : ℝ) / 250000000000000000
        + ((-441699339323 : ℝ) / 1000000000000) * dlmin := by
  unfold dv
  ring

/-- `dv(0.306772) = A + B·h`（`B < 0`）。 -/
theorem dv_probe_low_hi_linear :
    dv ((306772 : ℝ) / 1000000)
      = (210513196834557 : ℝ) / 3906250000000000
        + ((-27605948747 : ℝ) / 62500000000) * dlmin := by
  unfold dv
  ring

/-- `dv(1.723957) = A + B·h`（`B < 0`）。 -/
theorem dv_probe_high_lo_linear :
    dv ((1723957 : ℝ) / 1000000)
      = (17457309311948493 : ℝ) / 250000000000000000
        + ((-572341213547 : ℝ) / 1000000000000) * dlmin := by
  unfold dv
  ring

/-- `dv(1.723958) = A + B·h`（`B < 0`）。 -/
theorem dv_probe_high_hi_linear :
    dv ((1723958 : ℝ) / 1000000)
      = (2182297706916739 : ℝ) / 31250000000000000
        + ((-143086389323 : ℝ) / 250000000000) * dlmin := by
  unfold dv
  ring

/-- ★ `dv(0.306771) < 0`（`B < 0`，取 `h` 下端给最大）。 -/
theorem dv_probe_low_lo_neg : dv ((306771 : ℝ) / 1000000) < 0 := by
  have hlo := dlmin_gt_ultra
  rw [dv_probe_low_lo_linear]
  nlinarith [hlo]

/-- ★ `0 < dv(0.306772)`（`B < 0`，取 `h` 上端给最小）。 -/
theorem dv_probe_low_hi_pos : 0 < dv ((306772 : ℝ) / 1000000) := by
  have hhi := dlmin_lt_ultra
  rw [dv_probe_low_hi_linear]
  nlinarith [hhi]

/-- ★ `dv(1.723957) < 0`。 -/
theorem dv_probe_high_lo_neg : dv ((1723957 : ℝ) / 1000000) < 0 := by
  have hlo := dlmin_gt_ultra
  rw [dv_probe_high_lo_linear]
  nlinarith [hlo]

/-- ★ `0 < dv(1.723958)`。 -/
theorem dv_probe_high_hi_pos : 0 < dv ((1723958 : ℝ) / 1000000) := by
  have hhi := dlmin_lt_ultra
  rw [dv_probe_high_hi_linear]
  nlinarith [hhi]

/-- ★★ **`c₁` 的 `10⁻⁶` 窗**：`∃ c ∈ (0.306771, 0.306772), dv c = 0`。 -/
theorem exists_critical_low_micro :
    ∃ c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000), dv c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => dv t)
      (Set.Icc ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000)) :=
    continuous_dv.continuousOn
  have himg :=
    intermediate_value_Ioo
      (show ((306771 : ℝ) / 1000000) ≤ ((306772 : ℝ) / 1000000) by norm_num) hcont
  have hmem : (0 : ℝ) ∈
      Set.Ioo (dv ((306771 : ℝ) / 1000000)) (dv ((306772 : ℝ) / 1000000)) :=
    ⟨dv_probe_low_lo_neg, dv_probe_low_hi_pos⟩
  exact show ∃ x ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000), dv x = 0 from by
    simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem

/-- ★★ **`c₃` 的 `10⁻⁶` 窗**：`∃ c ∈ (1.723957, 1.723958), dv c = 0`。 -/
theorem exists_critical_high_micro :
    ∃ c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000), dv c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => dv t)
      (Set.Icc ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000)) :=
    continuous_dv.continuousOn
  have himg :=
    intermediate_value_Ioo
      (show ((1723957 : ℝ) / 1000000) ≤ ((1723958 : ℝ) / 1000000) by norm_num) hcont
  have hmem : (0 : ℝ) ∈
      Set.Ioo (dv ((1723957 : ℝ) / 1000000)) (dv ((1723958 : ℝ) / 1000000)) :=
    ⟨dv_probe_high_lo_neg, dv_probe_high_hi_pos⟩
  exact show ∃ x ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000), dv x = 0 from by
    simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem

/-! ## §89-b 窗中点的 `mixedBase` 线性展开与 12 位夹 -/

/-- `base(0.3067715) = A + B·h`（`B < 0`）。 -/
theorem mixedBase_mid1_linear :
    mixedBase ((613543 : ℝ) / 2000000)
      = ((-3993956960828685260903199 : ℝ) / 16000000000000000000000000)
        + ((-2880692989994414007 : ℝ) / 8000000000000000000) * dlmin := by
  unfold mixedBase
  ring

/-- `base(1.7239575) = A + B·h`（`B > 0`）。 -/
theorem mixedBase_mid3_linear :
    mixedBase ((689583 : ℝ) / 400000)
      = ((-6385113413933949695679 : ℝ) / 25600000000000000000000)
        + ((22049337889081713 : ℝ) / 64000000000000000) * dlmin := by
  unfold mixedBase
  ring

/-- ★★ **中点的 12 位夹（`c₁` 侧）**：`base(0.3067715) ∈ (−0.293555927363, −0.293555927302)`。 -/
theorem mixedBase_mid1_bounds :
    ((-293555927363 : ℝ) / 1000000000000) < mixedBase ((613543 : ℝ) / 2000000) ∧
      mixedBase ((613543 : ℝ) / 2000000) < ((-293555927302 : ℝ) / 1000000000000) := by
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  rw [mixedBase_mid1_linear]
  constructor
  · nlinarith [hhi]
  · nlinarith [hlo]

/-- ★★ **中点的 12 位夹（`c₃` 侧）**：`base(1.7239575) ∈ (−0.207384025036, −0.207384024977)`。 -/
theorem mixedBase_mid3_bounds :
    ((-207384025036 : ℝ) / 1000000000000) < mixedBase ((689583 : ℝ) / 400000) ∧
      mixedBase ((689583 : ℝ) / 400000) < ((-207384024977 : ℝ) / 1000000000000) := by
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  rw [mixedBase_mid3_linear]
  constructor
  · nlinarith [hlo]
  · nlinarith [hhi]

/-! ## §89-c 窗内 `mixedQuot` 的粗界（`0 ≤ Q ≤ 3`） -/

/-- ★★ `c₁` 侧窗内 `mixedQuot ∈ [0, 3]`。 -/
theorem mixedQuot_micro_low_bounds {t c : ℝ}
    (ht : t ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000))
    (hc : c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000)) :
    0 ≤ mixedQuot t c ∧ mixedQuot t c ≤ 3 := by
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  unfold mixedQuot
  constructor <;> nlinarith [ht.1, ht.2, hc.1, hc.2, hlo, hhi]

/-- ★★ `c₃` 侧窗内 `mixedQuot ∈ [0, 3]`。 -/
theorem mixedQuot_micro_high_bounds {t c : ℝ}
    (ht : t ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000))
    (hc : c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000)) :
    0 ≤ mixedQuot t c ∧ mixedQuot t c ≤ 3 := by
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  unfold mixedQuot
  constructor <;> nlinarith [ht.1, ht.2, hc.1, hc.2, hlo, hhi]

/-! ## §89-d 偏移项 `base(中点) − base(根) ∈ [0, 3/4·10⁻¹²]` -/

/-- ★★★ **偏移界（`c₁` 侧）**：`0 ≤ base(0.3067715) − base(c) ≤ 3/4·10⁻¹²`。 -/
theorem offset_mid1_le {c : ℝ}
    (hc : c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000))
    (hz : dv c = 0) :
    0 ≤ mixedBase ((613543 : ℝ) / 2000000) - mixedBase c ∧
      mixedBase ((613543 : ℝ) / 2000000) - mixedBase c ≤ (3 : ℝ) / 4000000000000 := by
  have hm : ((613543 : ℝ) / 2000000) ∈
      Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000) := by
    constructor <;> norm_num
  have hdf := mixedBase_double_factor ((613543 : ℝ) / 2000000) c hz
  obtain ⟨hQ0, hQ3⟩ := mixedQuot_micro_low_bounds hm hc
  have hsq : (((613543 : ℝ) / 2000000) - c) ^ 2 ≤ (25 : ℝ) / 100000000000000 := by
    nlinarith [hc.1, hc.2]
  have hprod : ((((613543 : ℝ) / 2000000) - c) ^ 2) *
      mixedQuot ((613543 : ℝ) / 2000000) c ≤ (25 : ℝ) / 100000000000000 * 3 := by
    refine mul_le_mul hsq hQ3 hQ0 ?_
    norm_num
  constructor
  · have : 0 ≤ ((((613543 : ℝ) / 2000000) - c) ^ 2) *
        mixedQuot ((613543 : ℝ) / 2000000) c := mul_nonneg (sq_nonneg _) hQ0
    linarith [hdf]
  · linarith [hdf, hprod]

/-- ★★★ **偏移界（`c₃` 侧）**：`0 ≤ base(1.7239575) − base(c) ≤ 3/4·10⁻¹²`。 -/
theorem offset_mid3_le {c : ℝ}
    (hc : c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000))
    (hz : dv c = 0) :
    0 ≤ mixedBase ((689583 : ℝ) / 400000) - mixedBase c ∧
      mixedBase ((689583 : ℝ) / 400000) - mixedBase c ≤ (3 : ℝ) / 4000000000000 := by
  have hm : ((689583 : ℝ) / 400000) ∈
      Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000) := by
    constructor <;> norm_num
  have hdf := mixedBase_double_factor ((689583 : ℝ) / 400000) c hz
  obtain ⟨hQ0, hQ3⟩ := mixedQuot_micro_high_bounds hm hc
  have hsq : (((689583 : ℝ) / 400000) - c) ^ 2 ≤ (25 : ℝ) / 100000000000000 := by
    nlinarith [hc.1, hc.2]
  have hprod : ((((689583 : ℝ) / 400000) - c) ^ 2) *
      mixedQuot ((689583 : ℝ) / 400000) c ≤ (25 : ℝ) / 100000000000000 * 3 := by
    refine mul_le_mul hsq hQ3 hQ0 ?_
    norm_num
  constructor
  · have : 0 ≤ ((((689583 : ℝ) / 400000) - c) ^ 2) *
        mixedQuot ((689583 : ℝ) / 400000) c := mul_nonneg (sq_nonneg _) hQ0
    linarith [hdf]
  · linarith [hdf, hprod]

/-! ## §89-e 两条新带（宽 `≈ 6e-11`） -/

/-- ★★★ **`q₁` 的新带**：`q₁ = −base c ∈ (0.293555927302, 0.293555927364)`（宽 `6.2e-11`）。 -/
theorem q1_micro_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000))
    (hz : dv c = 0) :
    (293555927302 : ℝ) / 1000000000000 < -mixedBase c ∧
      -mixedBase c < (293555927364 : ℝ) / 1000000000000 := by
  obtain ⟨h0, h1⟩ := offset_mid1_le hc hz
  obtain ⟨hb1, hb2⟩ := mixedBase_mid1_bounds
  constructor <;> linarith [h0, h1, hb1, hb2]

/-- ★★★ **`q₂` 的新带**：`q₂ = −base c ∈ (0.207384024977, 0.207384025037)`（宽 `6.0e-11`）。 -/
theorem q2_micro_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000))
    (hz : dv c = 0) :
    (207384024977 : ℝ) / 1000000000000 < -mixedBase c ∧
      -mixedBase c < (207384025037 : ℝ) / 1000000000000 := by
  obtain ⟨h0, h1⟩ := offset_mid3_le hc hz
  obtain ⟨hb1, hb2⟩ := mixedBase_mid3_bounds
  constructor <;> linarith [h0, h1, hb1, hb2]

/-- ★★ **新带包含于 §85 旧带**（故 §85 三档结论对新带自动成立）。 -/
theorem micro_band_within_old :
    (((29355592 : ℝ) / 100000000 ≤ (293555927302 : ℝ) / 1000000000000 ∧
      (293555927364 : ℝ) / 1000000000000 ≤ (29355594 : ℝ) / 100000000) ∧
      ((20738402 : ℝ) / 100000000 ≤ (207384024977 : ℝ) / 1000000000000 ∧
        (207384025037 : ℝ) / 1000000000000 ≤ (20738403 : ℝ) / 100000000)) := by
  norm_num

/-- ★★★ **§89 判决**：两条 `10⁻⁶` 根窗、两条 `1e-11` 量级的新带、以及新带包含于旧带。 -/
theorem probe_compress_verdict :
    (∃ c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000), dv c = 0) ∧
      (∃ c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000), dv c = 0) ∧
        (∀ c : ℝ, c ∈ Set.Ioo ((306771 : ℝ) / 1000000) ((306772 : ℝ) / 1000000) →
          dv c = 0 →
            (293555927302 : ℝ) / 1000000000000 < -mixedBase c ∧
              -mixedBase c < (293555927364 : ℝ) / 1000000000000) ∧
          (∀ c : ℝ, c ∈ Set.Ioo ((1723957 : ℝ) / 1000000) ((1723958 : ℝ) / 1000000) →
            dv c = 0 →
              (207384024977 : ℝ) / 1000000000000 < -mixedBase c ∧
                -mixedBase c < (207384025037 : ℝ) / 1000000000000) ∧
            (((29355592 : ℝ) / 100000000 ≤ (293555927302 : ℝ) / 1000000000000 ∧
              (293555927364 : ℝ) / 1000000000000 ≤ (29355594 : ℝ) / 100000000) ∧
              ((20738402 : ℝ) / 100000000 ≤ (207384024977 : ℝ) / 1000000000000 ∧
                (207384025037 : ℝ) / 1000000000000 ≤ (20738403 : ℝ) / 100000000)) := by
  refine ⟨exists_critical_low_micro, exists_critical_high_micro,
    fun c hc hz => q1_micro_bounds hc hz, fun c hc hz => q2_micro_bounds hc hz, ?_⟩
  exact micro_band_within_old

end MUFPF.MixedProbeCompressAudit
