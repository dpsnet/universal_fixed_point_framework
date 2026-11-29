import MUFPFormalization.MixedTierRefineAudit
import MUFPFormalization.MixedTierThresholdAudit
import MUFPFormalization.MixedEdgeBandAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §79 峰高锚定与零水平档位归属

§76/§77 的六段阶梯里，`q₁`、`q₂` 都已机器略微数值化，唯独第三处临界水平
`−p₂`（`p₂ = base c₂`，驼峰高度）只有十进制抄本。本模块补三件事：

- `c₂` 收进宽度 `1e-4` 的中窗口 `(1.0607, 1.0608)`（`dv` 在该窗两端异号，
  且 `h` 的细界给出的漂移只有 `1.6e-7`，远小于两端余量 `5e-5 / 1.5e-4`）。
- `p₂` 的机器区间：锚点闭式 `base(1.0607)` 落在 `(0.0037077, 0.00370772)`，
  再用 `mixedBase_double_factor` 的中窗二次余项（`|Q| < 1.0002`、`(Δ)² < 1e-8`）
  把峰高压进 `(0.0037077, 0.00370775)`。
- 次导数近整数：`mixedQuot c c = 6c² − 3(4+h)c + (5+3h)`（即 `dv''(c)/2`），
  进而 `2·Q(c₂,c₂) ∈ (−2.0004, −1.9996)`——`§73.7` 记的「`Q(c₂,c₂) ≈ −1`」
  由此得到结构解释：它不是参数巧合，而是 `dv''` 在峰点取值 `≈ −2`。
- 零水平档位归属：`q = 0` 的四根 `0, 1, 1+h, 2` 全落在锚点轨道上，
  两个开窗（`(0,c₁)`、`(c₃,2)`）在 `q = 0` 处**无根**，故四窗档的 `0 < q`
  前提不可弱化到 `q = 0`。
-/

namespace MUFPF.MixedPeakAnchorAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedSymmetryAudit (mixedBase)
open MUFPF.MixedDerivativeAudit (dv continuous_dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self mixedBase_double_factor)
open MUFPF.MixedTierRefineAudit (dlmin_fine_bounds dlmin_gt_fine dlmin_lt_fine
  exists_critical_high_tighter)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight)
open MUFPF.MixedWindowUniqueAudit (existsUnique_critical_mid mid_mem_generic dlmin_gt_122
  dlmin_lt_1221)
open MUFPF.MixedRootBandAudit (mixedBase_zero mixedBase_two mixedBase_one mixedBase_one_add
  mixedBase_neg_between_zero_one mixedBase_neg_between_one_add_two)
open MUFPF.MixedEdgeBandAudit (mixedBase_zero_iff)

/-! ## §79-a 中窗口收紧：`c₂ ∈ (1.0607, 1.0608)` -/

/-- `0 < dv(1.0607)`（`h` 漂移 `1.6e-7` 远小于余量 `1.5e-4`）。 -/
theorem dv_10607_pos : 0 < dv ((10607 : ℝ) / 10000) := by
  unfold dv
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- `dv(1.0608) < 0`。 -/
theorem dv_10608_neg : dv ((10608 : ℝ) / 10000) < 0 := by
  unfold dv
  nlinarith [dlmin_gt_fine, dlmin_lt_fine]

/-- ★★ 宽度 `1e-4` 的中窗口内存在临界点。 -/
theorem exists_critical_mid_tight :
    ∃ c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000), dv c = 0 := by
  have hcont : ContinuousOn (fun t : ℝ => -dv t)
      (Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :=
    continuous_dv.neg.continuousOn
  have himg :=
    intermediate_value_Ioo
      (show (10607 : ℝ) / 10000 ≤ (10608 : ℝ) / 10000 by norm_num) hcont
  have hmem : (0 : ℝ) ∈
      Set.Ioo (-dv ((10607 : ℝ) / 10000)) (-dv ((10608 : ℝ) / 10000)) :=
    ⟨by linarith [dv_10607_pos], by linarith [dv_10608_neg]⟩
  obtain ⟨c, hc, hcz⟩ :=
    show ∃ x ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000), -dv x = 0 from by
      simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem
  exact ⟨c, hc, neg_eq_zero.mp hcz⟩

/-- 紧中窗口落在 §70 的通用中窗口 `(1, 1+h)` 内。 -/
theorem mid_tight_mem_generic {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    c ∈ Set.Ioo (1 : ℝ) (1 + dlmin) :=
  ⟨by linarith [hc.1], by linarith [dlmin_gt_122, hc.2]⟩

/-! ## §79-b `Q` 在中窗矩形上的单调性与双侧界 -/

/-- `Q(·,c)` 在中窗区间上单调不减。 -/
theorem mixedQuot_mid_mono_t {t1 t2 c : ℝ}
    (h1 : t1 ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h2 : t2 ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (hc : c ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h12 : t1 ≤ t2) : mixedQuot t1 c ≤ mixedQuot t2 c := by
  have hfac : mixedQuot t2 c - mixedQuot t1 c
      = (t2 - t1) * (t2 + t1 + 2 * c - (4 + dlmin)) := by
    unfold mixedQuot
    ring
  have hsign : 0 ≤ t2 + t1 + 2 * c - (4 + dlmin) := by
    linarith [h1.1, h2.1, hc.1, dlmin_lt_fine]
  have hprod : 0 ≤ (t2 - t1) * (t2 + t1 + 2 * c - (4 + dlmin)) :=
    mul_nonneg (by linarith) hsign
  linarith

/-- `Q(t,·)` 在中窗区间上单调不减。 -/
theorem mixedQuot_mid_mono_c {t c1 c2 : ℝ}
    (ht : t ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h1 : c1 ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h2 : c2 ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h12 : c1 ≤ c2) : mixedQuot t c1 ≤ mixedQuot t c2 := by
  have hfac : mixedQuot t c2 - mixedQuot t c1
      = (c2 - c1) * (3 * c1 + 3 * c2 + 2 * t - (8 + 2 * dlmin)) := by
    unfold mixedQuot
    ring
  have hsign : 0 ≤ 3 * c1 + 3 * c2 + 2 * t - (8 + 2 * dlmin) := by
    linarith [h1.1, h2.1, ht.1, dlmin_lt_fine]
  have hprod : 0 ≤ (c2 - c1) * (3 * c1 + 3 * c2 + 2 * t - (8 + 2 * dlmin)) :=
    mul_nonneg (by linarith) hsign
  linarith

/-- ★★★ **`Q` 的矩形夹**：中窗上 `Q ∈ (−1.0002, −0.9998)`（近整数 `−1`）。 -/
theorem mixedQuot_mid_tight_bounds {t c : ℝ}
    (ht : t ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (hc : c ∈ Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (-10002 : ℝ) / 10000 < mixedQuot t c ∧ mixedQuot t c < (-9998 : ℝ) / 10000 := by
  have hlo_mem : ((10607 : ℝ) / 10000) ∈
      Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) := ⟨le_rfl, by norm_num⟩
  have hhi_mem : ((10608 : ℝ) / 10000) ∈
      Set.Icc ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) := ⟨by norm_num, le_rfl⟩
  have hleft : mixedQuot ((10607 : ℝ) / 10000) ((10607 : ℝ) / 10000) ≤ mixedQuot t c := by
    have ha : mixedQuot ((10607 : ℝ) / 10000) ((10607 : ℝ) / 10000)
        ≤ mixedQuot ((10607 : ℝ) / 10000) c :=
      mixedQuot_mid_mono_c hlo_mem hlo_mem hc hc.1
    have hb : mixedQuot ((10607 : ℝ) / 10000) c ≤ mixedQuot t c :=
      mixedQuot_mid_mono_t hlo_mem ht hc ht.1
    linarith
  have hright : mixedQuot t c ≤ mixedQuot ((10608 : ℝ) / 10000) ((10608 : ℝ) / 10000) := by
    have ha : mixedQuot t c ≤ mixedQuot ((10608 : ℝ) / 10000) c :=
      mixedQuot_mid_mono_t ht hhi_mem hc ht.2
    have hb : mixedQuot ((10608 : ℝ) / 10000) c
        ≤ mixedQuot ((10608 : ℝ) / 10000) ((10608 : ℝ) / 10000) :=
      mixedQuot_mid_mono_c hhi_mem hc hhi_mem hc.2
    linarith
  have hlow : (-10002 : ℝ) / 10000 < mixedQuot ((10607 : ℝ) / 10000) ((10607 : ℝ) / 10000) := by
    rw [mixedQuot_self]
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  have hhigh : mixedQuot ((10608 : ℝ) / 10000) ((10608 : ℝ) / 10000) < (-9998 : ℝ) / 10000 := by
    rw [mixedQuot_self]
    nlinarith [dlmin_gt_fine, dlmin_lt_fine]
  exact ⟨by linarith, by linarith⟩

/-- ★★ **峰点自对值**：`c ∈ (1.0607,1.0608)` ⟹ `Q(c,c) ∈ (−1.0002, −0.9998)`。 -/
theorem mid_quot_self_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (-10002 : ℝ) / 10000 < mixedQuot c c ∧ mixedQuot c c < (-9998 : ℝ) / 10000 :=
  mixedQuot_mid_tight_bounds ⟨le_of_lt hc.1, le_of_lt hc.2⟩
    ⟨le_of_lt hc.1, le_of_lt hc.2⟩

/-- ★★★ **次导数近整数 `−2`**：`dv''(c₂) = 2·Q(c₂,c₂) ∈ (−2.0004, −1.9996)`。 -/
theorem dv_second_mid_near_two {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (-20004 : ℝ) / 10000 < 2 * mixedQuot c c ∧
      2 * mixedQuot c c < (-19996 : ℝ) / 10000 := by
  obtain ⟨h1, h2⟩ := mid_quot_self_bounds hc
  constructor <;> linarith

/-! ## §79-c 锚点闭式与峰高 `p₂` 的机器区间 -/

/-- ★★ 锚点 `1.0607` 处的读数界（`base(1.0607) ∈ (0.0037077, 0.00370772)`）。 -/
theorem mixedBase_10607_bounds :
    (0.0037077 : ℝ) < mixedBase ((10607 : ℝ) / 10000) ∧
      mixedBase ((10607 : ℝ) / 10000) < (0.00370772 : ℝ) := by
  constructor <;> (unfold mixedBase; nlinarith [dlmin_gt_fine, dlmin_lt_fine])

/-- ★★★ **峰高 `p₂ = base c₂ ∈ (0.0037077, 0.00370775)`**（`q = −p₂` 的机器读数）。 -/
theorem p2_bounds {c : ℝ} (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (hz : dv c = 0) :
    (0.0037077 : ℝ) < mixedBase c ∧ mixedBase c < (0.00370775 : ℝ) := by
  have hfac := mixedBase_double_factor ((10607 : ℝ) / 10000) c hz
  have hQ := mixedQuot_mid_tight_bounds (t := (10607 : ℝ) / 10000) (c := c)
    ⟨le_rfl, by norm_num⟩ ⟨le_of_lt hc.1, le_of_lt hc.2⟩
  have hlt : ((10607 : ℝ) / 10000) - c < 0 := by linarith [hc.1]
  have hne : ((10607 : ℝ) / 10000) - c ≠ 0 := ne_of_lt hlt
  have hsq0 : 0 < (((10607 : ℝ) / 10000) - c) ^ 2 := sq_pos_of_ne_zero hne
  have hQneg : mixedQuot ((10607 : ℝ) / 10000) c < 0 := by linarith [hQ.2]
  have hSneg : (((10607 : ℝ) / 10000) - c) ^ 2 * mixedQuot ((10607 : ℝ) / 10000) c < 0 :=
    mul_neg_of_pos_of_neg hsq0 hQneg
  have hsq : (((10607 : ℝ) / 10000) - c) ^ 2 < (1 : ℝ) / 100000000 := by
    have ha : -(1 : ℝ) / 10000 < ((10607 : ℝ) / 10000) - c := by linarith [hc.2]
    nlinarith [ha, hlt]
  have hQ1 : -((10002 : ℝ) / 10000) < mixedQuot ((10607 : ℝ) / 10000) c := by linarith [hQ.1]
  have hmid : -((10002 : ℝ) / 10000) * ((1 : ℝ) / 100000000)
      < (((10607 : ℝ) / 10000) - c) ^ 2 * (-((10002 : ℝ) / 10000)) := by
    nlinarith [hsq]
  have hlow : -((10002 : ℝ) / 10000) * ((1 : ℝ) / 100000000)
      < (((10607 : ℝ) / 10000) - c) ^ 2 * mixedQuot ((10607 : ℝ) / 10000) c :=
    lt_trans hmid (mul_lt_mul_of_pos_left hQ1 hsq0)
  obtain ⟨hanchor_lo, hanchor_hi⟩ := mixedBase_10607_bounds
  constructor
  · linarith [hfac, hanchor_lo, hSneg]
  · linarith [hfac, hanchor_hi, hlow]

/-- ★★★ **切根水平读数**：`−p₂ ∈ (−0.00370775, −0.0037077)`。 -/
theorem tangent_level_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (hz : dv c = 0) :
    (-0.00370775 : ℝ) < -mixedBase c ∧ -mixedBase c < (-0.0037077 : ℝ) := by
  obtain ⟨h1, h2⟩ := p2_bounds hc hz
  constructor <;> linarith

/-! ## §79-d 零水平的档位归属：四锚点轨道 -/

/-- ★★ `q = 0` 时低外窗 `(0,c₁)` 无根（`base < 0` 在 `(0,1)` 上）。 -/
theorem zero_level_no_root_low_outer {c1 : ℝ} (hc1 : c1 ≤ 1) :
    ∀ t ∈ Set.Ioo (0 : ℝ) c1, mixedBase t ≠ 0 := by
  intro t ht hz
  have hneg := mixedBase_neg_between_zero_one ht.1 (by linarith [ht.2, hc1])
  linarith [hneg, hz]

/-- ★★ `q = 0` 时高外窗 `(c₃,2)` 无根（`base < 0` 在 `(1+h,2)` 上）。 -/
theorem zero_level_no_root_high_outer {c3 : ℝ} (hc3 : 1 + dlmin ≤ c3) :
    ∀ t ∈ Set.Ioo c3 (2 : ℝ), mixedBase t ≠ 0 := by
  intro t ht hz
  have hneg := mixedBase_neg_between_one_add_two (by linarith [ht.1, hc3]) ht.2
  linarith [hneg, hz]

/-- ★★ 锚点 `1` 落在中窗开区间内且为零点。 -/
theorem zero_level_one_in_mid {c1 c2 : ℝ} (h1 : c1 < 1) (h2 : (1 : ℝ) < c2) :
    (1 : ℝ) ∈ Set.Ioo c1 c2 ∧ mixedBase 1 = 0 :=
  ⟨⟨h1, h2⟩, mixedBase_one⟩

/-- ★★ 锚点 `1+h` 落在上窗开区间内且为零点。 -/
theorem zero_level_one_add_in_high {c2 c3 : ℝ} (h2 : c2 < 1 + dlmin) (h3 : 1 + dlmin < c3) :
    (1 + dlmin) ∈ Set.Ioo c2 c3 ∧ mixedBase (1 + dlmin) = 0 :=
  ⟨⟨h2, h3⟩, mixedBase_one_add⟩

/-- ★★★ **零水平档位归属**：`q = 0` 的四根全在锚点轨道上，两开窗无根。 -/
theorem zero_level_verdict {c1 c2 c3 : ℝ}
    (h1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000))
    (h2 : c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000))
    (h3 : c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100)) :
    (∀ t ∈ Set.Ioo (0 : ℝ) c1, mixedBase t ≠ 0) ∧
      (∀ t ∈ Set.Ioo c3 (2 : ℝ), mixedBase t ≠ 0) ∧
        ((1 : ℝ) ∈ Set.Ioo c1 c2 ∧ mixedBase 1 = 0) ∧
          ((1 + dlmin) ∈ Set.Ioo c2 c3 ∧ mixedBase (1 + dlmin) = 0) ∧
            mixedBase 0 = 0 ∧ mixedBase 2 = 0 ∧
              (∀ t : ℝ, mixedBase t = 0 → t = 0 ∨ t = 1 ∨ t = 1 + dlmin ∨ t = 2) := by
  have h2g := mid_tight_mem_generic h2
  refine ⟨zero_level_no_root_low_outer (by linarith [h1.2]),
    zero_level_no_root_high_outer (by linarith [h3.1, dlmin_lt_1221]),
    zero_level_one_in_mid (by linarith [h1.2]) (by linarith [h2.1]),
    zero_level_one_add_in_high h2g.2 (by linarith [h3.1, dlmin_lt_1221]),
    mixedBase_zero, mixedBase_two, ?_⟩
  intro t ht
  exact (mixedBase_zero_iff t).mp ht

/-- ★★★ **零水平轨道打包**：三紧窗 + 上面全部结论（`∃` 形式）。 -/
theorem zero_level_orbit_pack :
    ∃ c1 c2 c3 : ℝ,
      c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
        c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) ∧
          c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧
            dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
              (∀ t ∈ Set.Ioo (0 : ℝ) c1, mixedBase t ≠ 0) ∧
                (∀ t ∈ Set.Ioo c3 (2 : ℝ), mixedBase t ≠ 0) ∧
                  ((1 : ℝ) ∈ Set.Ioo c1 c2 ∧ mixedBase 1 = 0) ∧
                    ((1 + dlmin) ∈ Set.Ioo c2 c3 ∧ mixedBase (1 + dlmin) = 0) ∧
                      mixedBase 0 = 0 ∧ mixedBase 2 = 0 := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, ⟨hc2, hz2⟩, -⟩ := existsUnique_critical_mid
  obtain ⟨c3m, hc3m', hz3⟩ := exists_critical_high_tighter
  have hc3m : c3m ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) :=
    ⟨by linarith [hc3m'.1], by linarith [hc3m'.2]⟩
  obtain ⟨c2t, hc2t, hz2t⟩ := exists_critical_mid_tight
  have hc2tg : c2t ∈ Set.Ioo (1 : ℝ) ((11 : ℝ) / 10) :=
    ⟨(mid_tight_mem_generic hc2t).1, by linarith [hc2t.2]⟩
  have huniq : c2 = c2t :=
    (existsUnique_critical_mid).unique ⟨hc2, hz2⟩ ⟨hc2tg, hz2t⟩
  have hc2tight : c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) := by
    rw [huniq]
    exact hc2t
  have hv := zero_level_verdict hc1 hc2tight hc3m
  exact ⟨c1, c2, c3m, hc1, hc2tight, hc3m, hz1, hz2, hz3, hv.1, hv.2.1, hv.2.2.1,
    hv.2.2.2.1, mixedBase_zero, mixedBase_two⟩

/-! ## §79-e 判决 -/

/-- ★★★ **§79 判决**：峰高与切根水平的机器区间、次导数近整数、零水平轨道归属。 -/
theorem peak_anchor_verdict :
    (∃ c : ℝ, c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) ∧ dv c = 0 ∧
        (0.0037077 : ℝ) < mixedBase c ∧ mixedBase c < (0.00370775 : ℝ) ∧
          (-20004 : ℝ) / 10000 < 2 * mixedQuot c c ∧
            2 * mixedQuot c c < (-19996 : ℝ) / 10000 ∧
              (-0.00370775 : ℝ) < -mixedBase c ∧ -mixedBase c < (-0.0037077 : ℝ)) ∧
      (∃ c1 c2 c3 : ℝ,
        c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000) ∧
          c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000) ∧
            c3 ∈ Set.Ioo ((1723 : ℝ) / 1000) ((173 : ℝ) / 100) ∧
              dv c1 = 0 ∧ dv c2 = 0 ∧ dv c3 = 0 ∧
                (∀ t ∈ Set.Ioo (0 : ℝ) c1, mixedBase t ≠ 0) ∧
                  (∀ t ∈ Set.Ioo c3 (2 : ℝ), mixedBase t ≠ 0) ∧
                    ((1 : ℝ) ∈ Set.Ioo c1 c2 ∧ mixedBase 1 = 0) ∧
                      ((1 + dlmin) ∈ Set.Ioo c2 c3 ∧ mixedBase (1 + dlmin) = 0) ∧
                        mixedBase 0 = 0 ∧ mixedBase 2 = 0) := by
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid_tight
  refine ⟨⟨c2, hc2, hz2, (p2_bounds hc2 hz2).1, (p2_bounds hc2 hz2).2,
    (dv_second_mid_near_two hc2).1, (dv_second_mid_near_two hc2).2,
    (tangent_level_bounds hc2 hz2).1, (tangent_level_bounds hc2 hz2).2⟩, ?_⟩
  exact zero_level_orbit_pack

end MUFPF.MixedPeakAnchorAudit
