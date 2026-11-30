import MUFPFormalization.MixedThresholdLocalizeAudit
import MUFPFormalization.MixedDiscMonotoneAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §86 导数二阶层与判别式二阶：§83/§84 五条遗留的收口

本批把上一批（§85）之外的五条小遗留一次关掉，全部是「二阶对象」的问题：

1. §83 遗留：`dv''` 在 `c₁`/`c₃` 处的值（此前只在中窗 `c₂` 算过 `0.7266`）。本批给出
   `dvSecond t = 24t − (23+√3)` 的闭式与「二阶中心差分」恒等式
   `dv(t+s) − 2dv(t) + dv(t−s) = dvSecond t · s²`（三次多项式的精确性质，不需引入 `deriv` 的层层
   `HasDerivAt`），并在两窗上给出符号：`c₁` 处 `∈ (−17.3713, −17.3688)`、`c₃` 处 `∈ (16.6415, 16.6440)`。
2. §83 遗留：`dv(1+h)` 的闭式。**意外干净**：`dv(1+h) = h³ − h = h(h−1)(h+1)`，故 `0<h<1` 时
   `dv(1+h) < 0`——这把 §83 的「`dv 1 = h > 0`、`dv(1+h/2) = −4.54e-4 < 0`」夹逼补齐为
   「`dv` 在 `1` 与 `1+h` 之间必有一根」的端到端图象。
3. §84 遗留：`∂²Δ/∂c² = −16`、`∂²Δ/∂h² = +2` 只数值未机检。用**二阶中心差分**表达（对二次函数是
   精确等式，不是近似）：`Δ(t+s,h) − 2Δ(t,h) + Δ(t−s,h) = −16s²`、
   `Δ(c,h+s) − 2Δ(c,h) + Δ(c,h−s) = +2s²`。
4. §84 遗留：`c` 方向单调翻转临界 `h* ≈ 0.2431` 只有数值。本批给出**精确判据**：
   `h < 2(c₁+c₂) − 4` ⟹ `Δ` 在 `c₁ < c₂` 上严格减；`h = 2(c₁+c₂) − 4` 时两点等值（平坦）；
   `h > 2(c₁+c₂) − 4` 时单调性确实失效（给出 `Δ(2,3) = 17 > Δ(1,3) = 13` 的具体反例）。
   于是「`h*`」不是某个孤立常数，而是随 `c₁+c₂` 移动的**界面**。
5. §84 遗留：闭窗（`Icc`）版窄夹。`c ∈ [1.060776, 1.060778]` 上仍有
   `4.01499600106 < Δ < 4.01499705105`——端点由「角值本身严格落在证书内」补上，`Δ` 严格单调只在
   内部使用。
-/

namespace MUFPF.MixedSecondOrderAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedDiscriminantAudit (mixedQuotDisc)
open MUFPF.MixedDiscMonotoneAudit (discPH mixedQuotDisc_eq_discPH discPH_sub_c discPH_sub_h
  discPH_strictAnti_c discPH_strictMono_h discPH_corner_hl discPH_corner_lh)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine exists_critical_high_tighter)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight)
open MUFPF.MixedThresholdLocalizeAudit (sqrt3_gt_1732050807 sqrt3_lt_1732050808
  dlmin_gt_ultra dlmin_lt_ultra)

/-! ## §86-a 二阶导数的闭式与二阶中心差分恒等式 -/

/-- 二阶导数对象：`dv''(t) = 24t − (23 + √3)`。 -/
noncomputable def dvSecond (t : ℝ) : ℝ := 24 * t - (23 + Real.sqrt 3)

/-- ★★ **`dvSecond` 的等价形式**：`24t − 6(4+h)`（`6h = √3 − 1` 的桥）。 -/
theorem dvSecond_eq_six (t : ℝ) : dvSecond t = 24 * t - 6 * (4 + dlmin) := by
  unfold dvSecond dlmin
  ring

/-- ★★★ **二阶中心差分恒等式**：三次多项式上 `f(t+s) − 2f(t) + f(t−s) = f''(t)·s²`。

这条恒等式把 `dvSecond` 与 `dv` 的二阶行为锁死，无需 `HasDerivAt` 的层层嵌套。 -/
theorem dv_second_difference (t s : ℝ) :
    dv (t + s) - 2 * dv t + dv (t - s) = dvSecond t * s ^ 2 := by
  unfold dv dvSecond dlmin
  ring

/-- ★★★ **`dv''(c₁)` 为负**：`∈ (−17.3713, −17.3688)`（§83 只在中窗算过）。 -/
theorem dv_second_c1_bounds {c1 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000)) :
    (-17.3713 : ℝ) < dvSecond c1 ∧ dvSecond c1 < (-17.3688 : ℝ) := by
  unfold dvSecond
  constructor
  · linarith [hc1.1, sqrt3_lt_1732050808]
  · linarith [hc1.2, sqrt3_gt_1732050807]

/-- ★★★ **`dv''(c₃)` 为正**：`∈ (16.6415, 16.6440)`。 -/
theorem dv_second_c3_bounds {c3 : ℝ}
    (hc3 : c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000)) :
    (16.6415 : ℝ) < dvSecond c3 ∧ dvSecond c3 < (16.6440 : ℝ) := by
  unfold dvSecond
  constructor
  · linarith [hc3.1, sqrt3_lt_1732050808]
  · linarith [hc3.2, sqrt3_gt_1732050807]

/-! ## §86-b `dv(1+h)` 的闭式：`h³ − h` -/

/-- ★★★ **`dv(1+h)` 闭式**：`dv (1 + h) = h³ − h`——三次项完全相消，只剩一个奇函数。 -/
theorem dv_one_add_h : dv (1 + dlmin) = dlmin ^ 3 - dlmin := by
  unfold dv dlmin
  ring

/-- ★★★ **`dv(1+h) < 0`**（`0 < h < 1`）。 -/
theorem dv_one_add_h_neg : dv (1 + dlmin) < 0 := by
  rw [dv_one_add_h]
  have h0 : (0 : ℝ) < dlmin := dlmin_pos
  have h1 : dlmin < 1 := by linarith [dlmin_lt_ultra]
  have hsq : dlmin ^ 2 < 1 := by nlinarith [dlmin_lt_ultra, dlmin_pos]
  have he : dlmin ^ 3 = dlmin * dlmin ^ 2 := by ring
  rw [he]
  have hlt2 : dlmin * dlmin ^ 2 < 1 * dlmin := by
    simpa using mul_lt_mul_of_pos_left hsq h0
  linarith

/-! ## §86-c 判别式的二阶中心差分：`∂²Δ/∂c² = −16`、`∂²Δ/∂h² = +2` -/

/-- ★★★ **`c` 方向二阶差分**：`Δ(t+s,h) − 2Δ(t,h) + Δ(t−s,h) = −16·s²`（等价 `∂²Δ/∂c² = −16`）。 -/
theorem discPH_second_diff_c (t s h : ℝ) :
    discPH (t + s) h - 2 * discPH t h + discPH (t - s) h = -16 * s ^ 2 := by
  unfold discPH
  ring

/-- ★★★ **`h` 方向二阶差分**：`Δ(c,h+s) − 2Δ(c,h) + Δ(c,h−s) = +2·s²`（等价 `∂²Δ/∂h² = +2`）。 -/
theorem discPH_second_diff_h (c h s : ℝ) :
    discPH c (h + s) - 2 * discPH c h + discPH c (h - s) = 2 * s ^ 2 := by
  unfold discPH
  ring

/-! ## §86-d `c` 方向单调的精确翻转判据 -/

/-- ★★★ **严格反单调的精确判据**：`h < 2(c₁+c₂) − 4` ⟹ `Δ(c₂,h) < Δ(c₁,h)`（`c₁ < c₂`）。

对比 §84 的 `discPH_strictAnti_c`：那条用的是 `h` 窗的数值上下界，只是判据的一个特例。 -/
theorem discPH_strictAnti_c_general {c1 c2 h : ℝ} (h12 : c1 < c2)
    (hlt : h < 2 * (c1 + c2) - 4) : discPH c2 h < discPH c1 h := by
  have hfac := discPH_sub_c c1 c2 h
  have hneg : 4 * (4 + h) - 8 * (c1 + c2) < 0 := by linarith
  have hpos : 0 < c2 - c1 := by linarith
  have hlt2 : discPH c2 h - discPH c1 h < 0 := by
    rw [hfac]
    exact mul_neg_of_pos_of_neg hpos hneg
  linarith

/-- ★★★ **界面上的平坦性**：`h = 2(c₁+c₂) − 4` 时 `Δ(c₂,h) = Δ(c₁,h)`——单调性恰好失效。 -/
theorem discPH_flat_at_flip (c1 c2 : ℝ) :
    discPH c2 (2 * (c1 + c2) - 4) = discPH c1 (2 * (c1 + c2) - 4) := by
  unfold discPH
  ring

/-- ★★★ **越界反例**：`Δ(2,3) = 17 > 13 = Δ(1,3)`（`c₁ = 1`、`c₂ = 2`、`h = 3 > 2 = 2(c₁+c₂) − 4`）。

于是「`h* ≈ 0.2431`」不是孤立常数，而是界面 `h = 2(c₁+c₂) − 4` 在细窗上的取值。 -/
theorem discPH_flip_witness : discPH 2 3 = 17 ∧ discPH 1 3 = 13 ∧ discPH 1 3 < discPH 2 3 := by
  unfold discPH
  refine ⟨by norm_num, by norm_num, by norm_num⟩

/-! ## §86-e 闭窗（`Icc`）上的窄夹 -/

/-- ★★★ **闭窗窄夹**：`c ∈ [1.060776, 1.060778]` 时 `4.01499600106 < Δ < 4.01499705105`。

与 §84 的开窗版同一证书：端点处由角值本身严格落在证书内（`hl >` 下证书、`lh <` 上证书），
内部用严格单调。 -/
theorem disc_narrow_bounds_Icc {c : ℝ}
    (hc : c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    (36134964009577 : ℝ) / 9000000000000 < mixedQuotDisc c ∧
      mixedQuotDisc c < (16059988204193 : ℝ) / 4000000000000 := by
  have hdl : dlmin ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) :=
    ⟨le_of_lt dlmin_gt_fine, le_of_lt dlmin_lt_fine⟩
  have hlo_mem : ((14641 : ℝ) / 120000) ∈
      Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) := ⟨le_rfl, by norm_num⟩
  have hhi_mem : ((244017 : ℝ) / 2000000) ∈
      Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) := ⟨by norm_num, le_rfl⟩
  have hchi_mem : ((1060778 : ℝ) / 1000000) ∈
      Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) := ⟨by norm_num, le_rfl⟩
  have hclo_mem : ((1060776 : ℝ) / 1000000) ∈
      Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) := ⟨le_rfl, by norm_num⟩
  rw [mixedQuotDisc_eq_discPH]
  constructor
  · have h1 : discPH c ((14641 : ℝ) / 120000) < discPH c dlmin :=
      discPH_strictMono_h hc hlo_mem hdl dlmin_gt_fine
    have h2 : discPH ((1060778 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
        ≤ discPH c ((14641 : ℝ) / 120000) := by
      by_cases heq : c = (1060778 : ℝ) / 1000000
      · rw [heq]
      · have hclt : c < (1060778 : ℝ) / 1000000 := lt_of_le_of_ne hc.2 heq
        exact le_of_lt (discPH_strictAnti_c hc hchi_mem hlo_mem hclt)
    rw [discPH_corner_hl] at h2
    linarith
  · have h1 : discPH c dlmin < discPH c ((244017 : ℝ) / 2000000) :=
      discPH_strictMono_h hc hdl hhi_mem dlmin_lt_fine
    have h2 : discPH c ((244017 : ℝ) / 2000000)
        ≤ discPH ((1060776 : ℝ) / 1000000) ((244017 : ℝ) / 2000000) := by
      by_cases heq : c = (1060776 : ℝ) / 1000000
      · rw [heq]
      · have hclt : (1060776 : ℝ) / 1000000 < c := lt_of_le_of_ne hc.1 (Ne.symm heq)
        exact le_of_lt (discPH_strictAnti_c hclo_mem hc hhi_mem hclt)
    rw [discPH_corner_lh] at h2
    linarith

/-! ## §86-f 判决 -/

/-- ★★★ **§86 判决**：五条遗留打包——`dv''` 闭式与二阶差分、两窗上的 `dv''` 符号、`dv(1+h)` 闭式与符号、
`Δ` 两方向二阶差分、单调翻转的精确判据与界面平坦性、闭窗窄夹。 -/
theorem second_order_verdict :
    ((∀ t : ℝ, dvSecond t = 24 * t - 6 * (4 + dlmin)) ∧
      (∀ t s : ℝ, dv (t + s) - 2 * dv t + dv (t - s) = dvSecond t * s ^ 2) ∧
        (dv (1 + dlmin) = dlmin ^ 3 - dlmin ∧ dv (1 + dlmin) < 0) ∧
          (∀ t s h : ℝ, discPH (t + s) h - 2 * discPH t h + discPH (t - s) h = -16 * s ^ 2) ∧
            (∀ c h s : ℝ, discPH c (h + s) - 2 * discPH c h + discPH c (h - s) = 2 * s ^ 2) ∧
              (∀ c1 c2 h : ℝ, c1 < c2 → h < 2 * (c1 + c2) - 4 → discPH c2 h < discPH c1 h) ∧
                (∀ c1 c2 : ℝ, discPH c2 (2 * (c1 + c2) - 4) = discPH c1 (2 * (c1 + c2) - 4)) ∧
                  (discPH 1 3 < discPH 2 3) ∧
                    (∀ c : ℝ, c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) →
                      (36134964009577 : ℝ) / 9000000000000 < mixedQuotDisc c ∧
                        mixedQuotDisc c < (16059988204193 : ℝ) / 4000000000000)) ∧
      (∃ c1 : ℝ, c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        (-17.3713 : ℝ) < dvSecond c1 ∧ dvSecond c1 < (-17.3688 : ℝ)) ∧
      (∃ c3 : ℝ, c3 ∈ Set.Ioo ((17239 : ℝ) / 10000) ((1724 : ℝ) / 1000) ∧
        (16.6415 : ℝ) < dvSecond c3 ∧ dvSecond c3 < (16.6440 : ℝ)) := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c3, hc3, hz3⟩ := exists_critical_high_tighter
  refine ⟨⟨dvSecond_eq_six, dv_second_difference,
    ⟨dv_one_add_h, dv_one_add_h_neg⟩,
    discPH_second_diff_c, discPH_second_diff_h,
    (fun c1 c2 h h12 hlt => discPH_strictAnti_c_general h12 hlt), discPH_flat_at_flip,
    discPH_flip_witness.2.2, (fun c hc => disc_narrow_bounds_Icc hc)⟩,
    ⟨c1, hc1, dv_second_c1_bounds hc1⟩,
    ⟨c3, hc3, dv_second_c3_bounds hc3⟩⟩

end MUFPF.MixedSecondOrderAudit
