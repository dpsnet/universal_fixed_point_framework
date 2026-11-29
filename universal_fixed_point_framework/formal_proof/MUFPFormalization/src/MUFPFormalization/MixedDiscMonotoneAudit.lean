import MUFPFormalization.MixedDiscIntervalAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §84 判别式的双向单调（§82 方向订正）与四角窄夹

§82 的散文断言「`Δ` 随 `c`、随 `h` 都减，上界在 `(c_lo,h_lo)`、下界在 `(c_hi,h_hi)`」里，
**`h` 那一半是错的**。把判别式写成纯多项式：

\[
\Delta(c,h) = -8c^2 + 4c(4+h) + (4+h)^2 - 12h - 20,
\]

则 `∂Δ/∂c = 4(4+h) − 16c < 0`（减），`∂Δ/∂h = 4c + 2h − 4 > 0`（**增**）。于是四角排序为
`(c_hi,h_lo) < (c_hi,h_hi) < (c_lo,h_lo) < (c_lo,h_hi)`：§82 记的「最大」`4.01499696986`
只是次大，「最小」`4.01499608225` 只是次小。

本模块给出：

- 因子分解 `Δ(c2,h) − Δ(c1,h) = (c2−c1)·(4(4+h) − 8(c1+c2))` 与
  `Δ(c,h2) − Δ(c,h1) = (h2−h1)·(4c + h1 + h2 − 4)`，两点符号由 `10⁻⁶`/`10⁻⁷` 细窗给出；
- 严格反单调（`c`）与严格单调（`h`）；
- 四角精确有理值与排序；
- 主结论：`c ∈ (1.060776,1.060778)` 时

\[
\frac{36134964009577}{9000000000000} < \Delta(c) < \frac{16059988204193}{4000000000000},
\]

即 `4.01499600106 < Δ < 4.01499705105`，宽度 `1.05×10⁻⁶`（§82 的分离路径给的是宽度 `5×10⁻⁶` 的
`(4.0149940, 4.0149990)`，二者嵌套）。

§82 的定理本身无需改动——它用的是 `k`、`Q` 各自的单调性合成，方向都对；错的只是散文与
「四角即最大/最小」这一句。`MixedDiscIntervalAudit.lean` 的该行注释本批一并订正。
-/

namespace MUFPF.MixedDiscMonotoneAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self)
open MUFPF.MixedDiscriminantAudit (mixedQuotDisc)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine)
open MUFPF.MixedDiscIntervalAudit (exists_critical_mid_fine)

/-- 判别式的纯多项式形式 `Δ(c,h) = −8c² + 4c(4+h) + (4+h)² − 12h − 20`。 -/
def discPH (c h : ℝ) : ℝ := -8 * c ^ 2 + 4 * c * (4 + h) + (4 + h) ^ 2 - 12 * h - 20

/-! ## §84-a 与判别式定义的一致性、两个方向的因子分解 -/

/-- ★★ 判别式的多项式化：`Δ(c) = discPH c h`。 -/
theorem mixedQuotDisc_eq_discPH (c : ℝ) : mixedQuotDisc c = discPH c dlmin := by
  unfold mixedQuotDisc discPH mixedQuot
  ring

/-- ★★ 对 `c` 的差式因子分解。 -/
theorem discPH_sub_c (c1 c2 h : ℝ) :
    discPH c2 h - discPH c1 h = (c2 - c1) * (4 * (4 + h) - 8 * (c1 + c2)) := by
  unfold discPH
  ring

/-- ★★ 对 `h` 的差式因子分解。 -/
theorem discPH_sub_h (c h1 h2 : ℝ) :
    discPH c h2 - discPH c h1 = (h2 - h1) * (4 * c + h1 + h2 - 4) := by
  unfold discPH
  ring

/-! ## §84-b 细矩形上两方向因子的符号 -/

/-- ★★ `c` 方向因子为负（`4(4+h) < 8(c1+c2)`）。 -/
theorem discPH_c_factor_neg {c1 c2 h : ℝ}
    (h1 : c1 ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (h2 : c2 ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (hh : h ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000)) :
    4 * (4 + h) - 8 * (c1 + c2) < 0 := by
  linarith [h1.1, h1.2, h2.1, h2.2, hh.1, hh.2]

/-- ★★ `h` 方向因子为正（`4c + h1 + h2 > 4`）。 -/
theorem discPH_h_factor_pos {c h1 h2 : ℝ}
    (hc : c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (ha : h1 ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000))
    (hb : h2 ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000)) :
    0 < 4 * c + h1 + h2 - 4 := by
  linarith [hc.1, hc.2, ha.1, ha.2, hb.1, hb.2]

/-! ## §84-c 严格反单调（`c`）与严格单调（`h`） -/

/-- ★★★ **`Δ` 对 `c` 严格递减**（细矩形上）。 -/
theorem discPH_strictAnti_c {c1 c2 h : ℝ}
    (h1 : c1 ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (h2 : c2 ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (hh : h ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000))
    (h12 : c1 < c2) : discPH c2 h < discPH c1 h := by
  have hfac := discPH_sub_c c1 c2 h
  have hneg := discPH_c_factor_neg h1 h2 hh
  have hpos : 0 < c2 - c1 := by linarith
  have hlt : discPH c2 h - discPH c1 h < 0 := by
    rw [hfac]
    exact mul_neg_of_pos_of_neg hpos hneg
  linarith

/-- ★★★ **`Δ` 对 `h` 严格递增**（细矩形上）——§82 散文方向误记之处。 -/
theorem discPH_strictMono_h {c h1 h2 : ℝ}
    (hc : c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (ha : h1 ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000))
    (hb : h2 ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000))
    (h12 : h1 < h2) : discPH c h1 < discPH c h2 := by
  have hfac := discPH_sub_h c h1 h2
  have hpos := discPH_h_factor_pos hc ha hb
  have hstep : 0 < h2 - h1 := by linarith
  have hgt : 0 < discPH c h2 - discPH c h1 := by
    rw [hfac]
    exact mul_pos hstep hpos
  linarith

/-- ★★ **`h` 方向的全局递增**：`c ∈ (1.060776,1.060778)`、`0 < h₁ < h₂` 无 `h` 上界时
`Δ(c,h₁) < Δ(c,h₂)`（因 `4c ≥ 4.2431 > 4`，`∂Δ/∂h = 4c + 2h − 4 > 0` 恒正）。 -/
theorem discPH_mono_h_global {c h1 h2 : ℝ}
    (hc : c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (ha : 0 < h1) (h12 : h1 < h2) : discPH c h1 < discPH c h2 := by
  have hfac := discPH_sub_h c h1 h2
  have hpos : 0 < 4 * c + h1 + h2 - 4 := by linarith [hc.1, ha, h12]
  have hstep : 0 < h2 - h1 := by linarith
  have hgt : 0 < discPH c h2 - discPH c h1 := by
    rw [hfac]
    exact mul_pos hstep hpos
  linarith

/-- ★★ `mixedQuotDisc` 的严格反单调（`dlmin` 落在 `h` 细窗内）。 -/
theorem mixedQuotDisc_strictAnti_c {c1 c2 : ℝ}
    (h1 : c1 ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (h2 : c2 ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000))
    (h12 : c1 < c2) : mixedQuotDisc c2 < mixedQuotDisc c1 := by
  rw [mixedQuotDisc_eq_discPH, mixedQuotDisc_eq_discPH]
  exact discPH_strictAnti_c ⟨le_of_lt h1.1, le_of_lt h1.2⟩ ⟨le_of_lt h2.1, le_of_lt h2.2⟩
    ⟨le_of_lt dlmin_gt_fine, le_of_lt dlmin_lt_fine⟩ h12

/-! ## §84-d 四角精确有理值与排序 -/

/-- ★★ 角 `(c_lo,h_lo)`：`4.014996969861…`（§82 曾记为最大）。 -/
theorem discPH_corner_ll :
    discPH ((1060776 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
      = 36134972728753 / 9000000000000 := by
  unfold discPH
  norm_num

/-- ★★ 角 `(c_lo,h_hi)`：`4.014997051048…`（**真正的最大**）。 -/
theorem discPH_corner_lh :
    discPH ((1060776 : ℝ) / 1000000) ((244017 : ℝ) / 2000000)
      = 16059988204193 / 4000000000000 := by
  unfold discPH
  norm_num

/-- ★★ 角 `(c_hi,h_lo)`：`4.014996001064…`（**真正的最小**）。 -/
theorem discPH_corner_hl :
    discPH ((1060778 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
      = 36134964009577 / 9000000000000 := by
  unfold discPH
  norm_num

/-- ★★ 角 `(c_hi,h_hi)`：`4.014996082252…`（§82 曾记为最小）。 -/
theorem discPH_corner_hh :
    discPH ((1060778 : ℝ) / 1000000) ((244017 : ℝ) / 2000000)
      = 16059984329009 / 4000000000000 := by
  unfold discPH
  norm_num

/-- ★★★ **四角排序**：`hl < hh < ll < lh`——§82 记的最大/最小其实是次大/次小。 -/
theorem discPH_corner_order :
    discPH ((1060778 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
        < discPH ((1060778 : ℝ) / 1000000) ((244017 : ℝ) / 2000000) ∧
      discPH ((1060778 : ℝ) / 1000000) ((244017 : ℝ) / 2000000)
        < discPH ((1060776 : ℝ) / 1000000) ((14641 : ℝ) / 120000) ∧
        discPH ((1060776 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
          < discPH ((1060776 : ℝ) / 1000000) ((244017 : ℝ) / 2000000) := by
  rw [discPH_corner_hl, discPH_corner_hh, discPH_corner_ll, discPH_corner_lh]
  refine ⟨by norm_num, by norm_num, by norm_num⟩

/-! ## §84-e 主结论：`10⁻⁶` 窗上的窄夹 -/

/-- ★★★ **四角窄夹**：`c ∈ (1.060776,1.060778)` 时

`4.01499600106 < Δ(c) < 4.01499705105`（宽度 `1.05e-6`）。 -/
theorem disc_narrow_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    (36134964009577 : ℝ) / 9000000000000 < mixedQuotDisc c ∧
      mixedQuotDisc c < (16059988204193 : ℝ) / 4000000000000 := by
  have hcw : c ∈ Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) :=
    ⟨le_of_lt hc.1, le_of_lt hc.2⟩
  have hdl : dlmin ∈ Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) :=
    ⟨le_of_lt dlmin_gt_fine, le_of_lt dlmin_lt_fine⟩
  have hhi_mem : ((244017 : ℝ) / 2000000) ∈
      Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) := ⟨by norm_num, le_rfl⟩
  have hlo_mem : ((14641 : ℝ) / 120000) ∈
      Set.Icc ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) := ⟨le_rfl, by norm_num⟩
  have hclo_mem : ((1060776 : ℝ) / 1000000) ∈
      Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) := ⟨le_rfl, by norm_num⟩
  have hchi_mem : ((1060778 : ℝ) / 1000000) ∈
      Set.Icc ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) := ⟨by norm_num, le_rfl⟩
  rw [mixedQuotDisc_eq_discPH]
  constructor
  · -- 下界：Δ(c,h) > Δ(c,h_lo) > Δ(c_hi,h_lo)
    have h1 : discPH c ((14641 : ℝ) / 120000) < discPH c dlmin :=
      discPH_strictMono_h hcw hlo_mem hdl dlmin_gt_fine
    have h2 : discPH ((1060778 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
        < discPH c ((14641 : ℝ) / 120000) :=
      discPH_strictAnti_c hcw hchi_mem hlo_mem hc.2
    rw [discPH_corner_hl] at h2
    linarith
  · -- 上界：Δ(c,h) < Δ(c,h_hi) < Δ(c_lo,h_hi)
    have h1 : discPH c dlmin < discPH c ((244017 : ℝ) / 2000000) :=
      discPH_strictMono_h hcw hdl hhi_mem dlmin_lt_fine
    have h2 : discPH c ((244017 : ℝ) / 2000000)
        < discPH ((1060776 : ℝ) / 1000000) ((244017 : ℝ) / 2000000) :=
      discPH_strictAnti_c hclo_mem hcw hhi_mem hc.1
    rw [discPH_corner_lh] at h2
    linarith

/-- ★★ 两个偏导（作为多项式斜率）在细窗上的符号。 -/
theorem disc_partial_signs {c : ℝ}
    (hc : c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000)) :
    4 * (4 + dlmin) - 16 * c < 0 ∧ 0 < 4 * c + 2 * dlmin - 4 := by
  constructor
  · have := dlmin_lt_fine
    linarith [hc.1, this]
  · have := dlmin_gt_fine
    linarith [hc.1, this]

/-! ## §84-f 判决 -/

/-- ★★★ **§84 判决**：`Δ` 对 `c` 严格减、对 `h` 严格增；四角排序；`10⁻⁶` 窗上的窄夹；
偏导符号。 -/
theorem disc_monotone_verdict :
    (∀ c1 c2 : ℝ,
        c1 ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) →
          c2 ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000) →
            c1 < c2 → mixedQuotDisc c2 < mixedQuotDisc c1) ∧
      (∀ h1 h2 : ℝ,
          h1 ∈ Set.Ioo ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) →
            h2 ∈ Set.Ioo ((14641 : ℝ) / 120000) ((244017 : ℝ) / 2000000) →
              h1 < h2 →
                discPH ((1060776 : ℝ) / 1000000) h1 < discPH ((1060776 : ℝ) / 1000000) h2) ∧
        discPH ((1060778 : ℝ) / 1000000) ((14641 : ℝ) / 120000)
            < discPH ((1060776 : ℝ) / 1000000) ((244017 : ℝ) / 2000000) ∧
          (∃ c ∈ Set.Ioo ((1060776 : ℝ) / 1000000) ((1060778 : ℝ) / 1000000),
            dv c = 0 ∧
              (36134964009577 : ℝ) / 9000000000000 < mixedQuotDisc c ∧
                mixedQuotDisc c < (16059988204193 : ℝ) / 4000000000000) := by
  refine ⟨fun c1 c2 h1 h2 h12 => mixedQuotDisc_strictAnti_c h1 h2 h12, ?_, ?_, ?_⟩
  · intro h1 h2 ha hb h12
    exact discPH_strictMono_h ⟨le_rfl, by norm_num⟩ ⟨le_of_lt ha.1, le_of_lt ha.2⟩
      ⟨le_of_lt hb.1, le_of_lt hb.2⟩ h12
  · have ha := discPH_corner_hl
    have hb := discPH_corner_lh
    rw [ha, hb]
    norm_num
  · obtain ⟨c, hc, hz⟩ := exists_critical_mid_fine
    exact ⟨c, hc, hz, disc_narrow_bounds hc⟩

end MUFPF.MixedDiscMonotoneAudit
