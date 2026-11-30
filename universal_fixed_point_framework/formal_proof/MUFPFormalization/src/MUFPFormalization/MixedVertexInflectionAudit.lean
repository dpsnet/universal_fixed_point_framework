import MUFPFormalization.MixedSecondOrderAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §87 凸性翻转点 = 判别式 `c` 顶点

§86 留了两条「只算了数、没定住点」的口：`dv''` 的零点 `t₀`，以及 `Δ` 的两方向极值点。
本批把两者一次定住，并且发现它们**不是两个点而是一个点**：

- `dv''(t) = 24t − (23+√3)` 的零点 `t₀ = (23+√3)/24 = 1.030502116982`；
- `Δ(c,h) = −8(c − (4+h)/4)² + (3h²/2 + 4)` 的 `c` 顶点 `(4+h)/4 = 1 + h/4`；
- 而 `h = (√3−1)/6` ⟹ `(4+h)/4 = (24 + √3 − 1)/24 = (23+√3)/24`，**逐字等于 `t₀`**。

即：`dv` 的**凸性翻转点**（`dv''` 由负转正处）恰好是 `Δ` 对 `c` 的**极大点**。
`Δ` 对 `h` 的极小点则是 `2 − 2c = −0.121554 ≈ −h`，与 `t₀` 无关。

由顶点形式立刻得到 §84 的**全局**版（不再依赖 `h` 的数值窗）：

- `Δ` 对 `c` 在 `[ (4+h)/4, ∞ )` 上严格减——细窗 `[1.060776, 1.060778]` 整体在此区间的内部；
- `Δ` 对 `h` 在 `[ 2−2c, ∞ )` 上严格增——`c ≥ 1` 时该阈值 `≤ 0`，故 `h > 0` 全程严格增。

`Δ` 在顶点处的值有闭式 `3h²/2 + 4 = 4 + (2−√3)/12 = 4.0223290994`，本批一并机检。
-/

namespace MUFPF.MixedVertexInflectionAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedSecondOrderAudit (dvSecond)
open MUFPF.MixedDiscMonotoneAudit (discPH discPH_sub_c discPH_sub_h)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine)
open MUFPF.MixedThresholdLocalizeAudit (dlmin_gt_ultra dlmin_lt_ultra)
open MUFPF.MixedTierThresholdAudit (exists_critical_low_tight)
open MUFPF.MixedThresholdLocalizeAudit (sqrt3_gt_1732050807 sqrt3_lt_1732050808)
open MUFPF.MixedPeakAnchorAudit (exists_critical_mid_tight)

/-! ## §87-a `dv''` 的零点：唯一性与区间定位 -/

/-- ★★★ **`dv''` 零点的充要条件**：`dvSecond t = 0 ↔ t = (23+√3)/24`。 -/
theorem dvSecond_zero_iff (t : ℝ) :
    dvSecond t = 0 ↔ t = (23 + Real.sqrt 3) / 24 := by
  unfold dvSecond
  constructor
  · intro h
    have h24 : 24 * t = 23 + Real.sqrt 3 := by linarith
    rw [eq_div_iff (by norm_num : (24 : ℝ) ≠ 0)]
    linarith
  · intro h
    rw [h]
    field_simp
    ring

/-- ★★★ **`dv''` 的零点唯一**。 -/
theorem existsUnique_dvSecond_zero : ∃! t : ℝ, dvSecond t = 0 := by
  refine ⟨(23 + Real.sqrt 3) / 24, (dvSecond_zero_iff _).2 rfl, ?_⟩
  intro y hy
  exact (dvSecond_zero_iff y).1 hy

/-- ★★ **`dv''` 的符号即「在零点左/右」**：`dvSecond t < 0 ↔ t < (23+√3)/24`。 -/
theorem dvSecond_neg_iff (t : ℝ) :
    dvSecond t < 0 ↔ t < (23 + Real.sqrt 3) / 24 := by
  unfold dvSecond
  constructor <;> intro h <;> linarith

/-- ★★ **`dvSecond` 严格增**（斜率恒 `24`）。 -/
theorem dvSecond_strictMono : StrictMono dvSecond := by
  intro a b hab
  unfold dvSecond
  linarith

/-- ★★★ **零点落在 `(1.03050211, 1.03050212)`**（宽 `1e-8`，由 `√3` 到 `1e-9` 供）。 -/
theorem dvSecond_zero_bounds :
    (1.03050211 : ℝ) < (23 + Real.sqrt 3) / 24 ∧
      (23 + Real.sqrt 3) / 24 < (1.03050212 : ℝ) := by
  have h1 : 24 * (1.03050211 : ℝ) < 23 + Real.sqrt 3 := by
    nlinarith [sqrt3_gt_1732050807]
  have h2 : 23 + Real.sqrt 3 < 24 * (1.03050212 : ℝ) := by
    nlinarith [sqrt3_lt_1732050808]
  constructor
  · nlinarith [h1]
  · nlinarith [h2]

/-- ★★★ **核心恒等：`dv''` 的零点 = `Δ` 的 `c` 顶点**。

`(23+√3)/24 = (4+h)/4`，因 `h = (√3−1)/6` ⟹ `(4+h)/4 = 1 + h/4 = (24 + √3 − 1)/24`。 -/
theorem dvSecond_zero_eq_discPH_vertex :
    (23 + Real.sqrt 3) / 24 = (4 + dlmin) / 4 := by
  have h6 : 6 * dlmin = Real.sqrt 3 - 1 := by
    unfold dlmin
    ring
  rw [div_eq_div_iff (by norm_num : (24 : ℝ) ≠ 0) (by norm_num : (4 : ℝ) ≠ 0)]
  have h4 : 4 * (23 + Real.sqrt 3) = 24 * (4 + dlmin) := by
    linarith
  linarith

/-- ★★ **`dv''` 零点在 c₁ 之上**（`c₁ < 0.3068 < 1.03050211`）。 -/
theorem dvSecond_zero_above_c1 {c1 : ℝ}
    (hc1 : c1 ∈ Set.Ioo ((3067 : ℝ) / 10000) ((3068 : ℝ) / 10000)) :
    c1 < (23 + Real.sqrt 3) / 24 := by
  have hb := dvSecond_zero_bounds
  linarith [hc1.2, hb.1]

/-- ★★ **`dv''` 零点在 c₂ 之下**（`1 < 1.03050212 < c₂`）。 -/
theorem dvSecond_zero_below_c2 {c2 : ℝ}
    (hc2 : c2 ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (23 + Real.sqrt 3) / 24 < c2 := by
  have hb := dvSecond_zero_bounds
  linarith [hc2.1, hb.2]

/-- ★★★ **零点落在两个临界点之间**：`∃ c₁ < t₀ < c₂`，且 `dv c₁ = dv c₂ = 0`。 -/
theorem dvSecond_zero_between_criticals :
    ∃ c1 c2 : ℝ, c1 < (23 + Real.sqrt 3) / 24 ∧ (23 + Real.sqrt 3) / 24 < c2 ∧
      dv c1 = 0 ∧ dv c2 = 0 := by
  obtain ⟨c1, hc1, hz1⟩ := exists_critical_low_tight
  obtain ⟨c2, hc2, hz2⟩ := exists_critical_mid_tight
  exact ⟨c1, c2, dvSecond_zero_above_c1 hc1, dvSecond_zero_below_c2 hc2, hz1, hz2⟩

/-! ## §87-b `Δ` 的两个顶点形式（精确等式） -/

/-- ★★★ **`c` 方向顶点形式**：`Δ(c,h) = Δ((4+h)/4,h) − 8(c − (4+h)/4)²`。 -/
theorem discPH_c_vertex (c h : ℝ) :
    discPH c h = discPH ((4 + h) / 4) h - 8 * (c - (4 + h) / 4) ^ 2 := by
  unfold discPH
  ring

/-- ★★★ **`h` 方向顶点形式**：`Δ(c,h) = Δ(c,2−2c) + (h − (2−2c))²`。 -/
theorem discPH_h_vertex (c h : ℝ) :
    discPH c h = discPH c (2 - 2 * c) + (h - (2 - 2 * c)) ^ 2 := by
  unfold discPH
  ring

/-- ★★★ **`c` 方向全局极大**（对任意 `h`，顶点即最大值）。 -/
theorem discPH_c_max (c h : ℝ) : discPH c h ≤ discPH ((4 + h) / 4) h := by
  rw [discPH_c_vertex]
  nlinarith [sq_nonneg (c - (4 + h) / 4)]

/-- ★★★ **`h` 方向全局极小**（对任意 `c`，顶点即最小值）。 -/
theorem discPH_h_min (c h : ℝ) : discPH c (2 - 2 * c) ≤ discPH c h := by
  have hv := discPH_h_vertex c h
  have hsq : (0 : ℝ) ≤ (h - (2 - 2 * c)) ^ 2 := sq_nonneg _
  linarith

/-- ★★★ **极大点就是凸性翻转点**：`Δ c h ≤ Δ((23+√3)/24,h)`（对 `h = h`）。 -/
theorem discPH_c_max_at_inflection (c : ℝ) :
    discPH c dlmin ≤ discPH ((23 + Real.sqrt 3) / 24) dlmin := by
  rw [dvSecond_zero_eq_discPH_vertex]
  exact discPH_c_max c dlmin

/-- ★★★ **顶点值闭式**：`Δ((4+h)/4,h) = 3h²/2 + 4`。 -/
theorem discPH_vertex_value : discPH ((4 + dlmin) / 4) dlmin = 3 * dlmin ^ 2 / 2 + 4 := by
  unfold discPH
  ring

/-- ★★ **顶点值落在 `(4.02232909, 4.02232910)`**（即 `4 + (2−√3)/12`）。 -/
theorem discPH_vertex_value_bounds :
    (4.02232909 : ℝ) < discPH ((4 + dlmin) / 4) dlmin ∧
      discPH ((4 + dlmin) / 4) dlmin < (4.02232910 : ℝ) := by
  rw [discPH_vertex_value]
  have hlo : ((732050807 : ℝ) / 6000000000) < dlmin := dlmin_gt_ultra
  have hhi : dlmin < (732050808 : ℝ) / 6000000000 := dlmin_lt_ultra
  have hp : (0 : ℝ) < dlmin := dlmin_pos
  constructor
  · nlinarith [hlo, hp]
  · nlinarith [hhi, hp]

/-! ## §87-c 由顶点形式得到的全局单调（§84 窗口版的推广） -/

/-- ★★★ **`c` 方向全局严格反单调**：`c₁ ≥ (4+h)/4` ⟹ `Δ(c₂,h) < Δ(c₁,h)`（`c₁ < c₂`，任意 `h`）。 -/
theorem discPH_strictAnti_c_right {c1 c2 h : ℝ} (hge : (4 + h) / 4 ≤ c1)
    (h12 : c1 < c2) : discPH c2 h < discPH c1 h := by
  have hfac := discPH_sub_c c1 c2 h
  have hneg : 4 * (4 + h) - 8 * (c1 + c2) < 0 := by linarith
  have hpos : 0 < c2 - c1 := by linarith
  have hlt : discPH c2 h - discPH c1 h < 0 := by
    rw [hfac]
    exact mul_neg_of_pos_of_neg hpos hneg
  linarith

/-- ★★★ **`h` 方向全局严格单调**：`h₁ ≥ 2−2c` ⟹ `Δ(c,h₁) < Δ(c,h₂)`（`h₁ < h₂`，任意 `c`）。 -/
theorem discPH_strictMono_h_right {c h1 h2 : ℝ} (hge : 2 - 2 * c ≤ h1)
    (h12 : h1 < h2) : discPH c h1 < discPH c h2 := by
  have hfac := discPH_sub_h c h1 h2
  have hpos : 0 < 4 * c + h1 + h2 - 4 := by linarith
  have hdiff : 0 < h2 - h1 := by linarith
  have hlt : 0 < discPH c h2 - discPH c h1 := by
    rw [hfac]
    exact mul_pos hdiff hpos
  linarith

/-- ★★★ **物理区间上的 `h` 单调**：`1 ≤ c` 且 `0 < h₁ < h₂` ⟹ `Δ(c,h₁) < Δ(c,h₂)`。 -/
theorem discPH_strictMono_h_pos {c h1 h2 : ℝ} (hc : (1 : ℝ) ≤ c) (hh : 0 < h1)
    (h12 : h1 < h2) : discPH c h1 < discPH c h2 := by
  have hge : 2 - 2 * c ≤ h1 := by linarith
  exact discPH_strictMono_h_right hge h12

/-- ★★ **细窗整体在顶点右侧**：`(4+h)/4 < 1.060776`（`h = dlmin`）。 -/
theorem discPH_vertex_left_of_window :
    (4 + dlmin) / 4 < (1060776 : ℝ) / 1000000 := by
  have hlo : ((14641 : ℝ) / 120000) < dlmin := dlmin_gt_fine
  have hhi : dlmin < (244017 : ℝ) / 2000000 := dlmin_lt_fine
  linarith

/-! ## §87-d 判决 -/

/-- ★★★ **§87 判决**：凸性翻转点唯一且等于 `Δ` 的 `c` 极大点；两方向顶点形式与全局极值；
窗口版单调的自由化；顶点值闭式与界。 -/
theorem vertex_inflection_verdict :
    (∀ t : ℝ, (dvSecond t = 0 ↔ t = (23 + Real.sqrt 3) / 24)) ∧
      (∃! t : ℝ, dvSecond t = 0) ∧
        (∀ t : ℝ, (dvSecond t < 0 ↔ t < (23 + Real.sqrt 3) / 24)) ∧
          ((23 + Real.sqrt 3) / 24 = (4 + dlmin) / 4) ∧
            ((1.03050211 : ℝ) < (23 + Real.sqrt 3) / 24 ∧
              (23 + Real.sqrt 3) / 24 < (1.03050212 : ℝ)) ∧
              (∀ c h : ℝ, discPH c h = discPH ((4 + h) / 4) h - 8 * (c - (4 + h) / 4) ^ 2) ∧
                (∀ c h : ℝ, discPH c h = discPH c (2 - 2 * c) + (h - (2 - 2 * c)) ^ 2) ∧
                  (∀ c h : ℝ, discPH c h ≤ discPH ((4 + h) / 4) h) ∧
                    (∀ c : ℝ, discPH c dlmin ≤ discPH ((23 + Real.sqrt 3) / 24) dlmin) ∧
                      (discPH ((4 + dlmin) / 4) dlmin = 3 * dlmin ^ 2 / 2 + 4) ∧
                        (∀ c1 c2 h : ℝ, (4 + h) / 4 ≤ c1 → c1 < c2 → discPH c2 h < discPH c1 h) ∧
                          (∀ c : ℝ, (1 : ℝ) ≤ c → ∀ h1 : ℝ, 0 < h1 →
                            ∀ h2 : ℝ, h1 < h2 → discPH c h1 < discPH c h2) ∧
                            ((4 + dlmin) / 4 < (1060776 : ℝ) / 1000000) ∧
                              (∃ c1 c2 : ℝ,
                                c1 < (23 + Real.sqrt 3) / 24 ∧ (23 + Real.sqrt 3) / 24 < c2 ∧
                                  dv c1 = 0 ∧ dv c2 = 0) := by
  refine ⟨dvSecond_zero_iff, existsUnique_dvSecond_zero, dvSecond_neg_iff,
    dvSecond_zero_eq_discPH_vertex, dvSecond_zero_bounds,
    discPH_c_vertex, discPH_h_vertex, discPH_c_max, discPH_c_max_at_inflection,
    discPH_vertex_value,
    (fun c1 c2 h hge h12 => discPH_strictAnti_c_right hge h12), ?_, discPH_vertex_left_of_window,
    dvSecond_zero_between_criticals⟩
  intro c hc h1 hh1 h2 h12
  exact discPH_strictMono_h_pos hc hh1 h12

end MUFPF.MixedVertexInflectionAudit
