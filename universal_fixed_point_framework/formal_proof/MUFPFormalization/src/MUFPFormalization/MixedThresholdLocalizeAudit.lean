import MUFPFormalization.MixedTierRefineAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §85 阈值 `q₁`、`q₂` 的二次局部化：两条 `7e-7` 空档的判定

§82 遗留第 3 条是「两条 `7e-7` 空档未判定」：`(b·d)²` 落在
`(0.2073837, 0.2073844)` 或 `(0.2935556, 0.2935563)` 时，根数取决于它相对真实阈值
`q₂ = −base c₃`、`q₁ = −base c₁` 的位置，而 §77 只把两条阈值夹到 `7e-7`。

本批的机制性观察：`c` 在临界点处，`base` 的一阶项为零，故

\[
q - \bigl(-\,\mathrm{base}\, s\bigr) = \mathrm{base}\, s - \mathrm{base}\, c
  = (s-c)^2 \cdot Q(s,c) \qquad (dv\,c = 0)
\]

——阈值对临界点定位是**二阶**的。把探针点取在小窗中点（`s₃ = 1.72395`、`s₁ = 0.30675`）、
`√3` 再收到 `1e-9` 级，两条阈值窗宽度从 `7e-7` 压到 `1e-8` 量级：

| 阈值 | §77 窗口 | 本批窗口 | 压缩倍数 |
| --- | --- | --- | --- |
| `q₁` | `(0.2935556, 0.2935563)`（`7e-7`） | `(0.29355592, 0.29355594)`（`2e-8`） | 35× |
| `q₂` | `(0.2073837, 0.2073844)`（`7e-7`） | `(0.20738402, 0.20738403)`（`1e-8`） | 70× |

于是两条空档被「阈值本身」切成两半，各半的根数全部写成机检定理：

- `q₂` 空档：`q < 0.20738402` ⟹ 四窗各一根；`q > 0.20738403` ⟹ 前两窗各一根、其余无根；
  残带只剩 `[0.20738402, 0.20738403]`（宽 `1e-8`，含 `q₂` 本身，**不可再收**——阈值是代数的）。
- `q₁` 空档：`q < 0.29355592` ⟹ 两窗各一根（由上一条覆盖整个 `(q₂, q₁)` 带）；`q > 0.29355594`
  ⟹ 全轴无根；残带 `[0.29355592, 0.29355594]`（宽 `2e-8`）。

「不可再收」是说：任何有理端点都无法把阈值排除在外，能做的只是压缩残带宽度；本批把残带压到了
`1e-8` 量级，并把「两条空档的判定」从「未判定」改写为「除极窄过渡带外全部判定」。
-/

namespace MUFPF.MixedThresholdLocalizeAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedBase_double_factor)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_two mixedBase_pos_between_one
  mixedBase_pos_of_lt_zero mixedBase_pos_of_two_lt
  mixedBase_strictAntiOn_zero_c1 mixedBase_strictMonoOn_c1_c2
  exists_root_of_ends exists_root_of_ends' continuous_mixedBase)
open MUFPF.MixedOuterBandAudit (mixedBase_c1_le_c3 mixedBase_c3_le_on_Icc_c2_c3
  mixedBase_c3_le_on_Icc_c3_two mixedBase_c3_neg mixedChar_four_roots_below)
open MUFPF.MixedWindowUniqueAudit (existsUnique_critical_mid mid_mem_generic high_mem_generic)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight critical_tight_pack)
open MUFPF.MixedTierRefineAudit (exists_critical_high_tighter high_mem_tighter)

/-! ## §85-a `√3` 到 `1e-9` 级：`h` 窗宽 `1.67e-10` -/

/-- `√3 > 1.732050807`。 -/
theorem sqrt3_gt_1732050807 : (1732050807 : ℝ) / 10 ^ 9 < Real.sqrt 3 :=
  (Real.lt_sqrt (by norm_num)).2 (by norm_num)

/-- `√3 < 1.732050808`。 -/
theorem sqrt3_lt_1732050808 : Real.sqrt 3 < (1732050808 : ℝ) / 10 ^ 9 := by
  rw [Real.sqrt_lt' (by norm_num)]
  norm_num

/-- ★★ `h > 732050807/6000000000`。 -/
theorem dlmin_gt_ultra : (732050807 : ℝ) / 6000000000 < dlmin := by
  unfold dlmin
  linarith [sqrt3_gt_1732050807]

/-- ★★ `h < 732050808/6000000000`。 -/
theorem dlmin_lt_ultra : dlmin < (732050808 : ℝ) / 6000000000 := by
  unfold dlmin
  linarith [sqrt3_lt_1732050808]

/-- ★★★ **`h` 的超细界**（宽 `1.67e-10`，比 §77 再窄三个数量级）。 -/
theorem dlmin_ultra_bounds :
    (732050807 : ℝ) / 6000000000 < dlmin ∧ dlmin < (732050808 : ℝ) / 6000000000 :=
  ⟨dlmin_gt_ultra, dlmin_lt_ultra⟩

/-! ## §85-b 商式的自由 `h` 版：`quotH` -/

/-- 商式把 `h` 放开后的版本（`mixedQuot` 只在 `h = dlmin` 处有定义）。 -/
def quotH (t c h : ℝ) : ℝ :=
  t ^ 2 + (2 * c - (4 + h)) * t + (3 * c ^ 2 - 2 * (4 + h) * c + (5 + 3 * h))

/-- ★★ `mixedQuot t c = quotH t c h`（`h := dlmin`）。 -/
theorem mixedQuot_eq_quotH (t c : ℝ) : mixedQuot t c = quotH t c dlmin := by
  unfold mixedQuot quotH
  ring

/-- ★★ `c` 方向的差式因子分解。 -/
theorem quotH_sub_c (t c1 c2 h : ℝ) :
    quotH t c2 h - quotH t c1 h = (c2 - c1) * (2 * t + 3 * (c1 + c2) - 2 * (4 + h)) := by
  unfold quotH
  ring

/-- ★★ `h` 方向的差式因子分解。 -/
theorem quotH_sub_h (t c h1 h2 : ℝ) :
    quotH t c h2 - quotH t c h1 = (3 - t - 2 * c) * (h2 - h1) := by
  unfold quotH
  ring

/-! ## §85-c 探针点上的 `−base` 值（`h` 超细窗） -/

/-- ★★ `base(1.72395)` 的仿射分解 `A₃ + B₃·h`。 -/
theorem mixedBase_probe3_affine :
    mixedBase ((34479 : ℝ) / 20000) =
      (-39907042615443519 : ℝ) / 160000000000000000
        + (2756201575761 : ℝ) / 8000000000000 * dlmin := by
  unfold mixedBase
  ring

/-- ★★ `base(0.30675)` 的仿射分解 `A₁ + B₁·h`（`B₁ < 0`）。 -/
theorem mixedBase_probe1_affine :
    mixedBase ((1227 : ℝ) / 4000) =
      (-63903607758159 : ℝ) / 256000000000000
        + (-23044936083 : ℝ) / 64000000000 * dlmin := by
  unfold mixedBase
  ring

/-- ★★★ **`−base(1.72395)` 的 `1e-9` 级界**：`∈ (0.20738402487, 0.20738402494)`。 -/
theorem neg_base_probe3_bounds :
    (20738402487 : ℝ) / 10 ^ 11 < -mixedBase ((34479 : ℝ) / 20000) ∧
      -mixedBase ((34479 : ℝ) / 20000) < (20738402494 : ℝ) / 10 ^ 11 := by
  have haff := mixedBase_probe3_affine
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  constructor
  · rw [haff]
    linarith [hhi]
  · rw [haff]
    linarith [hlo]

/-- ★★★ **`−base(0.30675)` 的 `1e-9` 级界**：`∈ (0.293555926286, 0.293555926347)`。 -/
theorem neg_base_probe1_bounds :
    (293555926286 : ℝ) / 10 ^ 12 < -mixedBase ((1227 : ℝ) / 4000) ∧
      -mixedBase ((1227 : ℝ) / 4000) < (293555926347 : ℝ) / 10 ^ 12 := by
  have haff := mixedBase_probe1_affine
  have hlo := dlmin_gt_ultra
  have hhi := dlmin_lt_ultra
  constructor
  · rw [haff]
    linarith [hlo]
  · rw [haff]
    linarith [hhi]

/-! ## §85-d 两窗上商式的界 -/

/-- ★★★ **`Q(1.72395, c₃)` 的界**：`∈ (1.87935, 1.87992)`（对 `c₃ ∈ (1.7239,1.724)`、`h` 超细窗）。 -/
theorem quotH_probe3_bounds {c h : ℝ}
    (hc : c ∈ Set.Icc ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (hh : h ∈ Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000)) :
    (1.87935 : ℝ) < quotH ((34479 : ℝ) / 20000) c h ∧
      quotH ((34479 : ℝ) / 20000) c h < (1.87992 : ℝ) := by
  have hcl : ((17239 : ℝ) / 10000) ∈
      Set.Icc ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) := ⟨le_rfl, by norm_num⟩
  have hch : ((1724 : ℝ) / 1000) ∈
      Set.Icc ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) := ⟨by norm_num, le_rfl⟩
  have hll : ((732050807 : ℝ) / 6000000000) ∈
      Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000) :=
    ⟨le_rfl, by norm_num⟩
  have hhh : ((732050808 : ℝ) / 6000000000) ∈
      Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000) :=
    ⟨by norm_num, le_rfl⟩
  have hstep1 : quotH ((34479 : ℝ) / 20000) c ((732050808 : ℝ) / 6000000000)
      ≤ quotH ((34479 : ℝ) / 20000) c h := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_h ((34479 : ℝ) / 20000) c ((732050808 : ℝ) / 6000000000) h
    rw [hfac]
    exact mul_nonneg_of_nonpos_of_nonpos
      (by linarith [hc.1, hc.2, hh.2]) (by linarith [hh.2])
  have hstep2 : quotH ((34479 : ℝ) / 20000) ((17239 : ℝ) / 10000) ((732050808 : ℝ) / 6000000000)
      ≤ quotH ((34479 : ℝ) / 20000) c ((732050808 : ℝ) / 6000000000) := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_c ((34479 : ℝ) / 20000) ((17239 : ℝ) / 10000) c
      ((732050808 : ℝ) / 6000000000)
    rw [hfac]
    exact mul_nonneg (by linarith [hc.1]) (by linarith [hc.1, hh.2])
  have hv : (1.87935 : ℝ) <
      quotH ((34479 : ℝ) / 20000) ((17239 : ℝ) / 10000) ((732050808 : ℝ) / 6000000000) := by
    unfold quotH
    norm_num
  have hstep3 : quotH ((34479 : ℝ) / 20000) c h
      ≤ quotH ((34479 : ℝ) / 20000) c ((732050807 : ℝ) / 6000000000) := by
    rw [← sub_nonpos]
    have hfac := quotH_sub_h ((34479 : ℝ) / 20000) c ((732050807 : ℝ) / 6000000000) h
    rw [hfac]
    exact mul_nonpos_of_nonpos_of_nonneg
      (by linarith [hc.1, hc.2, hh.1]) (by linarith [hh.1])
  have hstep4 : quotH ((34479 : ℝ) / 20000) c ((732050807 : ℝ) / 6000000000)
      ≤ quotH ((34479 : ℝ) / 20000) ((1724 : ℝ) / 1000) ((732050807 : ℝ) / 6000000000) := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_c ((34479 : ℝ) / 20000) c ((1724 : ℝ) / 1000)
      ((732050807 : ℝ) / 6000000000)
    rw [hfac]
    exact mul_nonneg (by linarith [hc.2]) (by linarith [hc.1, hh.2])
  have hv2 : quotH ((34479 : ℝ) / 20000) ((1724 : ℝ) / 1000) ((732050807 : ℝ) / 6000000000)
      < (1.87992 : ℝ) := by
    unfold quotH
    norm_num
  constructor
  · linarith [hstep1, hstep2, hv]
  · linarith [hstep3, hstep4, hv2]

/-- ★★★ **`Q(0.30675, c₁)` 的界**：`∈ (2.13703, 2.13762)`（此处对 `c` 递减、对 `h` 递增）。 -/
theorem quotH_probe1_bounds {c h : ℝ}
    (hc : c ∈ Set.Icc ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (hh : h ∈ Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000)) :
    (2.13703 : ℝ) < quotH ((1227 : ℝ) / 4000) c h ∧
      quotH ((1227 : ℝ) / 4000) c h < (2.13762 : ℝ) := by
  have hcl : ((3067 : ℝ) / 10000) ∈
      Set.Icc ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) := ⟨le_rfl, by norm_num⟩
  have hch : ((3068 : ℝ) / 10000) ∈
      Set.Icc ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) := ⟨by norm_num, le_rfl⟩
  have hll : ((732050807 : ℝ) / 6000000000) ∈
      Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000) :=
    ⟨le_rfl, by norm_num⟩
  have hhh : ((732050808 : ℝ) / 6000000000) ∈
      Set.Icc ((732050807 : ℝ) / 6000000000) ((732050808 : ℝ) / 6000000000) :=
    ⟨by norm_num, le_rfl⟩
  have hstep1 : quotH ((1227 : ℝ) / 4000) c ((732050807 : ℝ) / 6000000000)
      ≤ quotH ((1227 : ℝ) / 4000) c h := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_h ((1227 : ℝ) / 4000) c ((732050807 : ℝ) / 6000000000) h
    rw [hfac]
    exact mul_nonneg (by linarith [hc.1, hc.2, hh.1]) (by linarith [hh.1])
  have hstep2 : quotH ((1227 : ℝ) / 4000) ((3068 : ℝ) / 10000) ((732050807 : ℝ) / 6000000000)
      ≤ quotH ((1227 : ℝ) / 4000) c ((732050807 : ℝ) / 6000000000) := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_c ((1227 : ℝ) / 4000) ((3068 : ℝ) / 10000) c
      ((732050807 : ℝ) / 6000000000)
    rw [hfac]
    exact mul_nonneg_of_nonpos_of_nonpos (by linarith [hc.2]) (by linarith [hc.2, hh.1])
  have hv : (2.13703 : ℝ) <
      quotH ((1227 : ℝ) / 4000) ((3068 : ℝ) / 10000) ((732050807 : ℝ) / 6000000000) := by
    unfold quotH
    norm_num
  have hstep3 : quotH ((1227 : ℝ) / 4000) c h
      ≤ quotH ((1227 : ℝ) / 4000) c ((732050808 : ℝ) / 6000000000) := by
    rw [← sub_nonpos]
    have hfac := quotH_sub_h ((1227 : ℝ) / 4000) c ((732050808 : ℝ) / 6000000000) h
    rw [hfac]
    exact mul_nonpos_of_nonneg_of_nonpos
      (by linarith [hc.1, hc.2, hh.2]) (by linarith [hh.2])
  have hstep4 : quotH ((1227 : ℝ) / 4000) c ((732050808 : ℝ) / 6000000000)
      ≤ quotH ((1227 : ℝ) / 4000) ((3067 : ℝ) / 10000) ((732050808 : ℝ) / 6000000000) := by
    rw [← sub_nonneg]
    have hfac := quotH_sub_c ((1227 : ℝ) / 4000) c ((3067 : ℝ) / 10000)
      ((732050808 : ℝ) / 6000000000)
    rw [hfac]
    exact mul_nonneg_of_nonpos_of_nonpos (by linarith [hc.1]) (by linarith [hc.2, hh.1])
  have hv2 : quotH ((1227 : ℝ) / 4000) ((3067 : ℝ) / 10000) ((732050808 : ℝ) / 6000000000)
      < (2.13762 : ℝ) := by
    unfold quotH
    norm_num
  constructor
  · linarith [hstep1, hstep2, hv]
  · linarith [hstep3, hstep4, hv2]

/-! ## §85-e 二阶偏移：`q = −base s + (s − c)²·Q` -/

/-- ★★★ **二阶恒等**（`c₃` 处）：`q − (−base s₃) = base s₃ − base c₃ = (s₃ − c₃)²·Q`。 -/
theorem q2_second_order (c3 : ℝ) (z3 : dv c3 = 0) :
    mixedBase ((34479 : ℝ) / 20000) - mixedBase c3 =
      (((34479 : ℝ) / 20000) - c3) ^ 2 * mixedQuot ((34479 : ℝ) / 20000) c3 :=
  mixedBase_double_factor ((34479 : ℝ) / 20000) c3 z3

/-- ★★★ **二阶恒等**（`c₁` 处）。 -/
theorem q1_second_order (c1 : ℝ) (z1 : dv c1 = 0) :
    mixedBase ((1227 : ℝ) / 4000) - mixedBase c1 =
      (((1227 : ℝ) / 4000) - c1) ^ 2 * mixedQuot ((1227 : ℝ) / 4000) c1 :=
  mixedBase_double_factor ((1227 : ℝ) / 4000) c1 z1

/-- ★★★ **`c₃` 处偏移 `∈ [0, 5e-9)`**。 -/
theorem probe3_offset_bounds {c3 : ℝ}
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (z3 : dv c3 = 0) :
    0 ≤ mixedBase ((34479 : ℝ) / 20000) - mixedBase c3 ∧
      mixedBase ((34479 : ℝ) / 20000) - mixedBase c3 < (5 : ℝ) / 10 ^ 9 := by
  have hfac := mixedBase_double_factor ((34479 : ℝ) / 20000) c3 z3
  have hQh := quotH_probe3_bounds (c := c3) (h := dlmin)
    ⟨le_of_lt hc3.1, le_of_lt hc3.2⟩ ⟨le_of_lt dlmin_gt_ultra, le_of_lt dlmin_lt_ultra⟩
  have hQeq : mixedQuot ((34479 : ℝ) / 20000) c3 =
      quotH ((34479 : ℝ) / 20000) c3 dlmin := mixedQuot_eq_quotH _ _
  have hQ1 : (1.87935 : ℝ) < mixedQuot ((34479 : ℝ) / 20000) c3 := by
    rw [hQeq]
    exact hQh.1
  have hQ2 : mixedQuot ((34479 : ℝ) / 20000) c3 < (1.87992 : ℝ) := by
    rw [hQeq]
    exact hQh.2
  have hsq : (((34479 : ℝ) / 20000) - c3) ^ 2 ≤ (25 : ℝ) / 10 ^ 10 := by
    have h1 : -((1 : ℝ) / 20000) ≤ ((34479 : ℝ) / 20000) - c3 := by linarith [hc3.2]
    have h2 : ((34479 : ℝ) / 20000) - c3 ≤ (1 : ℝ) / 20000 := by linarith [hc3.1]
    have h3 : (((34479 : ℝ) / 20000) - c3) ^ 2 ≤ ((1 : ℝ) / 20000) ^ 2 :=
      sq_le_sq' (a := ((34479 : ℝ) / 20000) - c3) (b := (1 : ℝ) / 20000) h1 h2
    have h4 : ((1 : ℝ) / 20000) ^ 2 = (25 : ℝ) / 10 ^ 10 := by norm_num
    linarith [h3, h4]
  rw [hfac]
  constructor
  · exact mul_nonneg (sq_nonneg _) (by linarith [hQ1])
  · have hmul : (((34479 : ℝ) / 20000) - c3) ^ 2 *
        mixedQuot ((34479 : ℝ) / 20000) c3 ≤ (25 : ℝ) / 10 ^ 10 * (1.87992 : ℝ) :=
      mul_le_mul hsq (le_of_lt hQ2) (by linarith [hQ1]) (by norm_num)
    linarith [hmul]

/-- ★★★ **`c₁` 处偏移 `∈ [0, 6e-9)`**。 -/
theorem probe1_offset_bounds {c1 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (z1 : dv c1 = 0) :
    0 ≤ mixedBase ((1227 : ℝ) / 4000) - mixedBase c1 ∧
      mixedBase ((1227 : ℝ) / 4000) - mixedBase c1 < (6 : ℝ) / 10 ^ 9 := by
  have hfac := mixedBase_double_factor ((1227 : ℝ) / 4000) c1 z1
  have hQh := quotH_probe1_bounds (c := c1) (h := dlmin)
    ⟨le_of_lt hc1.1, le_of_lt hc1.2⟩ ⟨le_of_lt dlmin_gt_ultra, le_of_lt dlmin_lt_ultra⟩
  have hQeq : mixedQuot ((1227 : ℝ) / 4000) c1 =
      quotH ((1227 : ℝ) / 4000) c1 dlmin := mixedQuot_eq_quotH _ _
  have hQ1 : (2.13703 : ℝ) < mixedQuot ((1227 : ℝ) / 4000) c1 := by
    rw [hQeq]
    exact hQh.1
  have hQ2 : mixedQuot ((1227 : ℝ) / 4000) c1 < (2.13762 : ℝ) := by
    rw [hQeq]
    exact hQh.2
  have hsq : (((1227 : ℝ) / 4000) - c1) ^ 2 ≤ (25 : ℝ) / 10 ^ 10 := by
    have h1 : -((1 : ℝ) / 20000) ≤ ((1227 : ℝ) / 4000) - c1 := by linarith [hc1.2]
    have h2 : ((1227 : ℝ) / 4000) - c1 ≤ (1 : ℝ) / 20000 := by linarith [hc1.1]
    have h3 : (((1227 : ℝ) / 4000) - c1) ^ 2 ≤ ((1 : ℝ) / 20000) ^ 2 :=
      sq_le_sq' (a := ((1227 : ℝ) / 4000) - c1) (b := (1 : ℝ) / 20000) h1 h2
    have h4 : ((1 : ℝ) / 20000) ^ 2 = (25 : ℝ) / 10 ^ 10 := by norm_num
    linarith [h3, h4]
  rw [hfac]
  constructor
  · exact mul_nonneg (sq_nonneg _) (by linarith [hQ1])
  · have hmul : (((1227 : ℝ) / 4000) - c1) ^ 2 *
        mixedQuot ((1227 : ℝ) / 4000) c1 ≤ (25 : ℝ) / 10 ^ 10 * (2.13762 : ℝ) :=
      mul_le_mul hsq (le_of_lt hQ2) (by linarith [hQ1]) (by norm_num)
    linarith [hmul]

/-! ## §85-f 两条阈值的 `1e-8` 级括号 -/

/-- ★★★ **`q₂ ∈ (0.20738402, 0.20738403)`**（宽 `1e-8`，§77 为 `7e-7`）。 -/
theorem q2_ultra_bracket {c3 : ℝ}
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000))
    (z3 : dv c3 = 0) :
    (20738402 : ℝ) / 10 ^ 8 < -mixedBase c3 ∧
      -mixedBase c3 < (20738403 : ℝ) / 10 ^ 8 := by
  have hp := neg_base_probe3_bounds
  have ho := probe3_offset_bounds hc3 z3
  constructor
  · linarith [hp.1, ho.1]
  · linarith [hp.2, ho.2]

/-- ★★★ **`q₁ ∈ (0.29355592, 0.29355594)`**（宽 `2e-8`，§77 为 `7e-7`）。 -/
theorem q1_ultra_bracket {c1 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (z1 : dv c1 = 0) :
    (29355592 : ℝ) / 10 ^ 8 < -mixedBase c1 ∧
      -mixedBase c1 < (29355594 : ℝ) / 10 ^ 8 := by
  have hp := neg_base_probe1_bounds
  have ho := probe1_offset_bounds hc1 z1
  constructor
  · linarith [hp.1, ho.1]
  · linarith [hp.2, ho.2]

/-! ## §85-g 三档判定：空档两侧 + 残带 -/

/-- ★★★ **`q₂` 空档下方**：`0 < q < 0.20738402` 时四窗各一根。 -/
theorem tier_four_roots_below_q2 {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hhi : (b * d) ^ 2 < (20738402 : ℝ) / 10 ^ 8) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (∃ x3 ∈ Set.Ioo c2 c3, mixedBase x3 + (b * d) ^ 2 = 0) ∧
                    (∃ x4 ∈ Set.Ioo c3 (2 : ℝ), mixedBase x4 + (b * d) ^ 2 = 0) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tighter hc3)
  have h3n : mixedBase c3 + (b * d) ^ 2 < 0 := by
    have hb := (q2_ultra_bracket hc3 hz3).1
    linarith
  have hc13 := mixedBase_c1_le_c3 h1g h2g h3g hz1 hz2 hz3
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3,
    mixedChar_four_roots_below hbc h3n hc13 h1g h2g h3g⟩

/-- ★★★ **两窗带**：`0.20738403 < q < 0.29355592` 时前两窗各一根、其余无根（含两条空档）。 -/
theorem tier_two_roots_band {b d : ℝ} (hbc : 0 < (b * d) ^ 2)
    (hlo : (20738403 : ℝ) / 10 ^ 8 < (b * d) ^ 2)
    (hhi : (b * d) ^ 2 < (29355592 : ℝ) / 10 ^ 8) :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) ∧
          c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∃ x1 ∈ Set.Ioo (0 : ℝ) c1, mixedBase x1 + (b * d) ^ 2 = 0) ∧
                (∃ x2 ∈ Set.Ioo c1 c2, mixedBase x2 + (b * d) ^ 2 = 0) ∧
                  (Set.InjOn mixedBase (Set.Ioo (0 : ℝ) c1)) ∧
                    (Set.InjOn mixedBase (Set.Ioo c1 c2)) ∧
                      (∀ y : ℝ, mixedBase y + (b * d) ^ 2 = 0 →
                        y ∈ Set.Ioo (0 : ℝ) c1 ∨ y ∈ Set.Ioo c1 c2) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  have h1g : c1 ∈ Set.Ioo (0 : ℝ) (1 / 2) := ⟨by linarith [hc1.1], by linarith [hc1.2]⟩
  have h2g := mid_mem_generic hc2
  have h3g := high_mem_generic (high_mem_tighter hc3)
  have hq1 : mixedBase c1 + (b * d) ^ 2 < 0 := by
    have hb := (q1_ultra_bracket hc1 hz1).1
    linarith
  have hq2 : mixedBase c3 + (b * d) ^ 2 > 0 := by
    have hb := (q2_ultra_bracket hc3 hz3).2
    linarith
  have hc2pos : 0 < mixedBase c2 + (b * d) ^ 2 := by
    have hp := mixedBase_pos_between_one h2g.1 h2g.2
    linarith
  have hz0 : 0 < mixedBase 0 + (b * d) ^ 2 := by
    rw [mixedBase_zero]
    linarith
  have hcont1 : ContinuousOn (fun x : ℝ => mixedBase x + (b * d) ^ 2) (Set.Icc (0 : ℝ) c1) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  have hcont2 : ContinuousOn (fun x : ℝ => mixedBase x + (b * d) ^ 2) (Set.Icc c1 c2) :=
    (continuous_mixedBase.add continuous_const).continuousOn
  obtain ⟨x1, hx1, hx1z⟩ := exists_root_of_ends' h1g.1 hcont1 hz0 hq1
  obtain ⟨x2, hx2, hx2z⟩ :=
    exists_root_of_ends (a := c1) (b := c2) (by linarith [h1g.2, h2g.1]) hcont2 hq1 hc2pos
  have hno : ∀ y : ℝ, mixedBase y + (b * d) ^ 2 = 0 →
      y ∈ Set.Ioo (0 : ℝ) c1 ∨ y ∈ Set.Ioo c1 c2 := by
    intro y hy
    rcases lt_trichotomy y 0 with hy0 | hy0 | hy0
    · have hp := mixedBase_pos_of_lt_zero hy0
      linarith
    · rw [hy0, mixedBase_zero] at hy
      linarith
    · rcases lt_trichotomy y c1 with h1l | h1l | h1l
      · exact Or.inl ⟨hy0, h1l⟩
      · rw [h1l] at hy
        linarith
      · rcases lt_trichotomy y c2 with h2l | h2l | h2l
        · exact Or.inr ⟨h1l, h2l⟩
        · rw [h2l] at hy
          linarith
        · have hge : mixedBase c3 ≤ mixedBase y := by
            by_cases h3l : y ≤ c3
            · exact mixedBase_c3_le_on_Icc_c2_c3 h1g h2g h3g hz1 hz2 hz3 y
                ⟨le_of_lt h2l, h3l⟩
            · have h3gt : c3 < y := not_le.mp h3l
              by_cases h4 : y ≤ 2
              · exact mixedBase_c3_le_on_Icc_c3_two h1g h2g h3g hz1 hz2 hz3 y ⟨le_of_lt h3gt, h4⟩
              · have h4gt : 2 < y := not_le.mp h4
                have hpos := mixedBase_pos_of_two_lt h4gt
                have hc3neg := mixedBase_c3_neg h1g h2g h3g hz1 hz2 hz3
                linarith
          linarith
  exact ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3,
    ⟨x1, hx1, hx1z⟩, ⟨x2, hx2, hx2z⟩,
    (mixedBase_strictAntiOn_zero_c1 h1g h2g h3g hz1 hz2 hz3).injOn,
    (mixedBase_strictMonoOn_c1_c2 h1g h2g h3g hz1 hz2 hz3).injOn, hno⟩

/-- ★★★ **`q₁` 空档上方**：`q > 0.29355594` 时全轴无根。 -/
theorem tier_no_roots_above_q1 {b d : ℝ} (hlo : (29355594 : ℝ) / 10 ^ 8 < (b * d) ^ 2) :
    ∀ t : ℝ, mixedBase t + (b * d) ^ 2 ≠ 0 := by
  obtain ⟨c1, c2, c3, hc1, hc2, hc3, hz1, hz2, hz3, hmin⟩ := critical_tight_pack
  have hq1 : -mixedBase c1 < (29355594 : ℝ) / 10 ^ 8 := (q1_ultra_bracket hc1 hz1).2
  intro t hzero
  have hpos : 0 < mixedBase c1 + (b * d) ^ 2 := by linarith
  have hge : mixedBase c1 ≤ mixedBase t := hmin t
  linarith

/-! ## §85-h 判决 -/

/-- ★★★ **§85 判决**：`h` 超细界、两条阈值的 `1e-8` 级括号、残带宽度与三档判定打包。 -/
theorem threshold_localize_verdict :
    ((732050807 : ℝ) / 6000000000 < dlmin ∧ dlmin < (732050808 : ℝ) / 6000000000) ∧
      (∃ c1 : ℝ, c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧ dv c1 = 0 ∧
        (29355592 : ℝ) / 10 ^ 8 < -mixedBase c1 ∧
          -mixedBase c1 < (29355594 : ℝ) / 10 ^ 8) ∧
        (∃ c3 : ℝ, c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧ dv c3 = 0 ∧
          (20738402 : ℝ) / 10 ^ 8 < -mixedBase c3 ∧
            -mixedBase c3 < (20738403 : ℝ) / 10 ^ 8) ∧
          ((20738403 : ℝ) / 10 ^ 8 - (20738402 : ℝ) / 10 ^ 8 < (2 : ℝ) / 10 ^ 8 ∧
            (29355594 : ℝ) / 10 ^ 8 - (29355592 : ℝ) / 10 ^ 8 < (3 : ℝ) / 10 ^ 8) ∧
            (∀ b d : ℝ, 0 < (b * d) ^ 2 → (b * d) ^ 2 < (20738402 : ℝ) / 10 ^ 8 →
              (∃ x1 ∈ Set.Ioo (0 : ℝ) (2 : ℝ), mixedBase x1 + (b * d) ^ 2 = 0)) ∧
              (∀ b d : ℝ, (20738403 : ℝ) / 10 ^ 8 < (b * d) ^ 2 →
                (b * d) ^ 2 < (29355592 : ℝ) / 10 ^ 8 →
                  (∃ x1 ∈ Set.Ioo (0 : ℝ) 1, mixedBase x1 + (b * d) ^ 2 = 0)) ∧
                (∀ b d : ℝ, (29355594 : ℝ) / 10 ^ 8 < (b * d) ^ 2 →
                  ∀ t : ℝ, mixedBase t + (b * d) ^ 2 ≠ 0) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  have hq1 := q1_ultra_bracket hc1 hz1
  refine ⟨dlmin_ultra_bounds,
    ⟨c1, hc1, hz1, hq1.1, hq1.2⟩,
    ⟨c3, hc3, hz3, (q2_ultra_bracket hc3 hz3).1, (q2_ultra_bracket hc3 hz3).2⟩,
    ⟨by norm_num, by norm_num⟩, ?_, ?_, ?_⟩
  · intro b d hbc hhi
    obtain ⟨c1', c2', c3', hc1', hc2', hc3', _, _, _, r1, r2, r3, r4⟩ :=
      tier_four_roots_below_q2 hbc hhi
    obtain ⟨hx1m, hx1z⟩ := r1.choose_spec
    exact ⟨r1.choose, ⟨hx1m.1, by linarith [hc1'.2, hx1m.2]⟩, hx1z⟩
  · intro b d hlo hhi
    obtain ⟨c1', c2', c3', hc1', hc2', hc3', _, _, _, r1, r2, _, _, _⟩ :=
      tier_two_roots_band (by linarith) hlo hhi
    obtain ⟨hx1m, hx1z⟩ := r1.choose_spec
    exact ⟨r1.choose, ⟨hx1m.1, by linarith [hc1'.2, hx1m.2]⟩, hx1z⟩
  · intro b d hlo
    exact tier_no_roots_above_q1 hlo

end MUFPF.MixedThresholdLocalizeAudit
