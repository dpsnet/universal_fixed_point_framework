import MUFPFormalization.MixedMultiplicityAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §81 商式判别式符号与切根水平的两支闭式

`§80` 用介值定理证明切根水平 `q = −p₂` 的两支外根存在且唯一；那里「至多两根」
来自「二次式零点 ≤ 2」，而「至少两根」来自端点符号 + 单调。本模块补上**结构式**：

- `mixedQuotDisc_eq_coeff`：判别式 `Δ(c) = b² − 4cc`，其中 `b = 2c − (4+h)`、
  `cc = 3c² − 2(4+h)c + (5+3h)` 是商式 `Q(·,c) = t² + bt + cc` 的两个系数。
- `four_mixedQuot`：`4·Q(t,c) = (2t+b)² − Δ(c)`——判别式的「配方式」来源。
- `mixedQuotDisc_pos_of_neg` / `mid_disc_pos` / `mid_disc_gt_four`：`Q(c,c) < 0`
  迫使 `Δ > 0`（只需平方非负），中窗进一步给出 `Δ > 4`。
- `levelRootPlus/Minus`：两支闭式根 `t± = (−b ± √Δ)/2`，并机检它们确是零点、
  分居顶点两侧、互不相同。
- `mixedQuot_factor`：`Q(t,c) = (t − t₋)(t − t₊)`——结构式因子分解，
  故两支根都是单根（不再借用介值定理）。
- `mixedBase_levelRoots`：`dv c = 0` 时两支根与顶点同属一个水平，
  `base t± = base c`。
-/

namespace MUFPF.MixedDiscriminantAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open Polynomial
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedBase_double_factor)
open MUFPF.MixedPeakAnchorAudit (mid_quot_self_bounds exists_critical_mid_tight)
open MUFPF.MixedOuterBandAudit (dlmin_lt_thirteen_hundredths)

/-- 商式判别式：`Δ(c) = (4c − (4+h))² − 4·Q(c,c)`。 -/
noncomputable def mixedQuotDisc (c : ℝ) : ℝ :=
  (4 * c - (4 + dlmin)) ^ 2 - 4 * mixedQuot c c

/-- 判别式写成两个系数的组合：`Δ = b² − 4cc`。 -/
theorem mixedQuotDisc_eq_coeff (c : ℝ) :
    mixedQuotDisc c
      = (2 * c - (4 + dlmin)) ^ 2
        - 4 * (3 * c ^ 2 - 2 * (4 + dlmin) * c + (5 + 3 * dlmin)) := by
  unfold mixedQuotDisc mixedQuot
  ring

/-- 配方式恒等：`4·Q(t,c) = (2t + b)² − Δ(c)`，`b = 2c − (4+h)`。 -/
theorem four_mixedQuot (t c : ℝ) :
    4 * mixedQuot t c
      = (2 * t + (2 * c - (4 + dlmin))) ^ 2 - mixedQuotDisc c := by
  unfold mixedQuotDisc mixedQuot
  ring

/-- 顶点值取负 ⟹ 判别式为正（平方项抵消不了负值）。 -/
theorem mixedQuotDisc_pos_of_neg {c : ℝ} (h : mixedQuot c c < 0) :
    0 < mixedQuotDisc c := by
  have hsq : (0 : ℝ) ≤ (4 * c - (4 + dlmin)) ^ 2 := sq_nonneg _
  unfold mixedQuotDisc
  linarith

/-- 中窗（`c₂` 所在窗口）判别式为正：`Q(c,c) ∈ (−1.0002, −0.9998)`。 -/
theorem mid_disc_pos {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    0 < mixedQuotDisc c := by
  have hQ : mixedQuot c c < 0 := by
    have h := (mid_quot_self_bounds hc).2
    linarith
  exact mixedQuotDisc_pos_of_neg hQ

/-- 中窗判别式下界：`Δ > 4`（数值 `4.0149964…`）。 -/
theorem mid_disc_gt_four {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    4 < mixedQuotDisc c := by
  have hQ := (mid_quot_self_bounds hc).2
  have hk : (1 : ℝ) / 10 < 4 * c - (4 + dlmin) := by
    have hd := dlmin_lt_thirteen_hundredths
    linarith [hc.1]
  have hk2 : (1 : ℝ) / 100 < (4 * c - (4 + dlmin)) ^ 2 := by nlinarith [hk]
  unfold mixedQuotDisc
  nlinarith [hQ, hk2]

/-- 中窗判别式开方后大于 2。 -/
theorem two_lt_sqrt_disc {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    2 < Real.sqrt (mixedQuotDisc c) := by
  refine (Real.lt_sqrt (by norm_num : (0 : ℝ) ≤ 2)).mpr ?_
  have h := mid_disc_gt_four hc
  nlinarith

/-- 商式右支闭式根 `t₊ = (−b + √Δ)/2`。 -/
noncomputable def levelRootPlus (c : ℝ) : ℝ :=
  (-(2 * c - (4 + dlmin)) + Real.sqrt (mixedQuotDisc c)) / 2

/-- 商式左支闭式根 `t₋ = (−b − √Δ)/2`。 -/
noncomputable def levelRootMinus (c : ℝ) : ℝ :=
  (-(2 * c - (4 + dlmin)) - Real.sqrt (mixedQuotDisc c)) / 2

/-- 右支闭式根是商式的零点。 -/
theorem levelRootPlus_isRoot {c : ℝ} (hd : 0 < mixedQuotDisc c) :
    mixedQuot (levelRootPlus c) c = 0 := by
  have hsq : (Real.sqrt (mixedQuotDisc c)) ^ 2 = mixedQuotDisc c :=
    Real.sq_sqrt (le_of_lt hd)
  have hfour := four_mixedQuot (levelRootPlus c) c
  have hb : 2 * levelRootPlus c + (2 * c - (4 + dlmin))
      = Real.sqrt (mixedQuotDisc c) := by
    unfold levelRootPlus
    ring
  rw [hb] at hfour
  rw [hsq] at hfour
  linarith

/-- 左支闭式根是商式的零点。 -/
theorem levelRootMinus_isRoot {c : ℝ} (hd : 0 < mixedQuotDisc c) :
    mixedQuot (levelRootMinus c) c = 0 := by
  have hsq : (Real.sqrt (mixedQuotDisc c)) ^ 2 = mixedQuotDisc c :=
    Real.sq_sqrt (le_of_lt hd)
  have hfour := four_mixedQuot (levelRootMinus c) c
  have hb : 2 * levelRootMinus c + (2 * c - (4 + dlmin))
      = -(Real.sqrt (mixedQuotDisc c)) := by
    unfold levelRootMinus
    ring
  rw [hb] at hfour
  rw [neg_sq] at hfour
  rw [hsq] at hfour
  linarith

/-- 两支闭式根互不相同（`√Δ > 0`）。 -/
theorem levelRoots_distinct {c : ℝ} (hd : 0 < mixedQuotDisc c) :
    levelRootMinus c < levelRootPlus c := by
  have hs : 0 < Real.sqrt (mixedQuotDisc c) := Real.sqrt_pos.mpr hd
  unfold levelRootMinus levelRootPlus
  linarith

/-- 右支根严格在顶点右侧。 -/
theorem levelRootPlus_gt_vertex {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    c < levelRootPlus c := by
  have hs := two_lt_sqrt_disc hc
  have hk : 4 * c - (4 + dlmin) < 2 := by
    have hpos := dlmin_pos
    have hd := dlmin_lt_thirteen_hundredths
    linarith [hc.2]
  unfold levelRootPlus
  linarith

/-- 左支根严格在顶点左侧。 -/
theorem levelRootMinus_lt_vertex {c : ℝ}
    (hc : ((10607 : ℝ) / 10000 : ℝ) < c) :
    levelRootMinus c < c := by
  have hs : (0 : ℝ) ≤ Real.sqrt (mixedQuotDisc c) := Real.sqrt_nonneg _
  have hlt : (4 : ℝ) + dlmin < 4 * c := by
    have hd := dlmin_lt_thirteen_hundredths
    linarith
  unfold levelRootMinus
  linarith

/-- 顶点被两支闭式根夹住。 -/
theorem level_vertex_separation {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    levelRootMinus c < c ∧ c < levelRootPlus c :=
  ⟨levelRootMinus_lt_vertex hc.1, levelRootPlus_gt_vertex hc⟩

/-- 两根之和等于 `−b`（韦达）。 -/
theorem levelRoot_sum (c : ℝ) :
    levelRootMinus c + levelRootPlus c = -(2 * c - (4 + dlmin)) := by
  unfold levelRootMinus levelRootPlus
  ring

/-- 两根之积等于 `cc`（韦达）。 -/
theorem levelRoot_prod {c : ℝ} (hd : 0 < mixedQuotDisc c) :
    levelRootMinus c * levelRootPlus c
      = 3 * c ^ 2 - 2 * (4 + dlmin) * c + (5 + 3 * dlmin) := by
  have hsq : (Real.sqrt (mixedQuotDisc c)) ^ 2 = mixedQuotDisc c :=
    Real.sq_sqrt (le_of_lt hd)
  have hcoef := mixedQuotDisc_eq_coeff c
  unfold levelRootMinus levelRootPlus
  field_simp
  nlinarith [hsq, hcoef]

/-- 商式的结构式因子分解：两支闭式根各自单重。 -/
theorem mixedQuot_factor {c : ℝ} (hd : 0 < mixedQuotDisc c) (t : ℝ) :
    mixedQuot t c = (t - levelRootMinus c) * (t - levelRootPlus c) := by
  have hsum := levelRoot_sum c
  have hprod := levelRoot_prod hd
  have hexp : (t - levelRootMinus c) * (t - levelRootPlus c)
      = t ^ 2 - (levelRootMinus c + levelRootPlus c) * t
        + levelRootMinus c * levelRootPlus c := by ring
  rw [hexp, hsum, hprod]
  unfold mixedQuot
  ring

/-- 切根水平的两支外根：闭式、分居顶点两侧、各自单重。 -/
theorem level_p2_two_simple_roots {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    levelRootMinus c < c ∧ c < levelRootPlus c ∧
      mixedQuot (levelRootMinus c) c = 0 ∧ mixedQuot (levelRootPlus c) c = 0 ∧
      (∀ t : ℝ, mixedQuot t c = (t - levelRootMinus c) * (t - levelRootPlus c)) ∧
      levelRootMinus c < levelRootPlus c := by
  have hd := mid_disc_pos hc
  refine ⟨levelRootMinus_lt_vertex hc.1, levelRootPlus_gt_vertex hc,
    levelRootMinus_isRoot hd, levelRootPlus_isRoot hd, mixedQuot_factor hd,
    levelRoots_distinct hd⟩

/-- 两支外根与顶点同属一个水平：`base t± = base c`。 -/
theorem mixedBase_levelRoots {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (hz : dv c = 0) :
    mixedBase (levelRootMinus c) = mixedBase c ∧
      mixedBase (levelRootPlus c) = mixedBase c := by
  have hd := mid_disc_pos hc
  have h1 := mixedBase_double_factor (levelRootMinus c) c hz
  have h2 := mixedBase_double_factor (levelRootPlus c) c hz
  have hr1 := levelRootMinus_isRoot hd
  have hr2 := levelRootPlus_isRoot hd
  constructor
  · rw [hr1, mul_zero] at h1
    linarith
  · rw [hr2, mul_zero] at h2
    linarith

/-- ★ **判决**：中窗临界点的切根水平，其判别式为正当且大于 4，两支根有闭式、
分居顶点两侧、互异、各自单重，并与顶点同水平。 -/
theorem level_p2_disc_verdict :
    ∃ c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000),
      dv c = 0 ∧ 0 < mixedQuotDisc c ∧ 4 < mixedQuotDisc c ∧
        levelRootMinus c < c ∧ c < levelRootPlus c ∧
        mixedQuot (levelRootMinus c) c = 0 ∧ mixedQuot (levelRootPlus c) c = 0 ∧
        (∀ t : ℝ, mixedQuot t c = (t - levelRootMinus c) * (t - levelRootPlus c)) ∧
        mixedBase (levelRootMinus c) = mixedBase c ∧
        mixedBase (levelRootPlus c) = mixedBase c := by
  obtain ⟨c, hc, hz⟩ := exists_critical_mid_tight
  have hd := mid_disc_pos hc
  have h4 := mid_disc_gt_four hc
  have hsep := level_vertex_separation hc
  have hroots := level_p2_two_simple_roots hc
  have hbase := mixedBase_levelRoots hc hz
  exact ⟨c, hc, hz, hd, h4, hsep.1, hsep.2, hroots.2.2.1, hroots.2.2.2.1,
    hroots.2.2.2.2.1, hbase.1, hbase.2⟩

end MUFPF.MixedDiscriminantAudit
