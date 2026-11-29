import MUFPFormalization.MixedPeakAnchorAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §83 曲率锚点：`−2` 锁的因子分解与峰点偏移

§79 记下 `Q(c₂,c₂) ≈ −1`（从而 `2Q ≈ −2`，`2.00016557`…），并把它当作「近整数」。本模块
把它换成恒等式，并订正一处归属：

- **归属订正**。`2·Q(t,t) = 12t² − 6(4+h)t + 2(5+3h)` 恰是 `dv` 的**一阶**导数（`dv = base'`，
  故它就是 `base''`）；`dv` 的**二阶**导数另行计算为 `24t − 6(4+h) = 24t − (23+√3)`，
  在 `c₂` 处 `≈ 0.7266 > 0`。§79 的 `dv_second_mid_near_two` 命名与注释把
  「`base''`」写成了「`dv''`」，定理内容（`2Q ∈ (−2.0004,−1.9996)`）本身无误。
- **`−2` 锁的精确因子分解**：`Q(c,c) + 1 = 6(c−1)(c−(1+h/2))`。故 `Q(c,c) = −1`
  当且仅当 `c ∈ {1, 1+h/2}`——两个**有理于 `h`** 的锚点，`base''` 在这两点恰为 `−2`。
- **峰点不在锚点上**：`dv 1 = h > 0`、`dv (1+h/2) = −h³/4 < 0`，两点都不是临界点；
  由介值，`dv` 在有理端点窗 `(1, 1+h/2)` 内有零点（宽度 `h/2`，不再靠小数）。
- **全局不可能恰好 `−2`**：`∀ c, dv c = 0 → 2·Q(c,c) ≠ −2`（无界参数，纯结构结论）。
- **峰点偏移定量**：`c₂ ∈ (1.0607,1.0608)` 时 `12(c₂−1)(1+h/2−c₂) ∈ (14/100000, 23/100000)`，
  故 `2Q(c₂,c₂) ∈ (−2.00023, −2.00014)`；`dv''(c₂) ∈ (0.72, 0.73)`。
-/

namespace MUFPF.MixedCurvatureAnchorAudit

open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedDerivativeAudit (dv continuous_dv)
open MUFPF.MixedTaylorAudit (mixedQuot mixedQuot_self)
open MUFPF.MixedTierRefineAudit (dlmin_gt_fine dlmin_lt_fine)
open MUFPF.MixedPeakAnchorAudit (exists_critical_mid_tight)

/-! ## §83-a `−2` 锁的因子分解 -/

/-- ★★★ **恒等**：`Q(c,c) + 1 = 6(c−1)(c−(1+h/2))`（`−2` 锁的全部内容）。 -/
theorem quot_self_plus_one (c : ℝ) :
    mixedQuot c c + 1 = 6 * (c - 1) * (c - (1 + dlmin / 2)) := by
  rw [mixedQuot_self]
  ring

/-- ★★ 锚点 `1` 上 `Q = −1`（即 `base''(1) = −2` 精确）。 -/
theorem quot_self_anchor_one : mixedQuot 1 1 = -1 := by
  rw [mixedQuot_self]
  ring

/-- ★★ 锚点 `1+h/2` 上 `Q = −1`（即 `base''(1+h/2) = −2` 精确）。 -/
theorem quot_self_anchor_half : mixedQuot (1 + dlmin / 2) (1 + dlmin / 2) = -1 := by
  rw [mixedQuot_self]
  ring

/-- ★★ 第三锚点 `1+h` 不在该水平上：`Q(1+h,1+h) = −1 + 3h²`。 -/
theorem quot_self_one_add :
    mixedQuot (1 + dlmin) (1 + dlmin) = -1 + 3 * dlmin ^ 2 := by
  rw [mixedQuot_self]
  ring

/-- ★★★ **水平 `−1` 的完备刻画**：`Q(c,c) = −1 ↔ c = 1 ∨ c = 1 + h/2`。 -/
theorem quot_self_eq_neg_one_iff (c : ℝ) :
    mixedQuot c c = -1 ↔ c = 1 ∨ c = 1 + dlmin / 2 := by
  constructor
  · intro h
    have h1 : mixedQuot c c + 1 = 0 := by linarith
    rw [quot_self_plus_one] at h1
    have hprod : 6 * (c - 1) * (c - (1 + dlmin / 2)) = 0 := by linarith
    rcases mul_eq_zero.mp hprod with hA | hB
    · have hc1 : c - 1 = 0 := by
        rcases mul_eq_zero.mp hA with h6 | hc1
        · exact absurd h6 (by norm_num)
        · exact hc1
      left
      linarith
    · right
      linarith
  · rintro (rfl | hc)
    · exact quot_self_anchor_one
    · rw [hc]
      exact quot_self_anchor_half

/-! ## §83-b 两锚点处的 `dv` 值（都非零，故都不是临界点） -/

/-- ★★ `dv 1 = h`（锚点 `1` 上斜率恰为框架小量本身）。 -/
theorem dv_one : dv 1 = dlmin := by
  unfold dv
  ring

/-- ★★ `dv (1+h/2) = −h³/4`（锚点 `1+h/2` 上斜率是 `h` 的三阶小量）。 -/
theorem dv_one_add_half : dv (1 + dlmin / 2) = -(dlmin ^ 3) / 4 := by
  unfold dv
  ring

/-- ★★ 有理端点窗内存在临界点：`∃ c ∈ (1, 1+h/2), dv c = 0`。 -/
theorem exists_critical_between_anchors :
    ∃ c ∈ Set.Ioo (1 : ℝ) (1 + dlmin / 2), dv c = 0 := by
  have hle : (1 : ℝ) ≤ 1 + dlmin / 2 := by linarith [dlmin_pos]
  have hcont : ContinuousOn (fun t : ℝ => -dv t) (Set.Icc (1 : ℝ) (1 + dlmin / 2)) :=
    continuous_dv.neg.continuousOn
  have himg := intermediate_value_Ioo hle hcont
  have hz1 : -dv 1 < 0 := by
    rw [dv_one]
    linarith [dlmin_pos]
  have hz2 : 0 < -dv (1 + dlmin / 2) := by
    rw [dv_one_add_half]
    have h3 : 0 < dlmin ^ 3 := pow_pos dlmin_pos 3
    linarith
  have hmem : (0 : ℝ) ∈ Set.Ioo (-dv 1) (-dv (1 + dlmin / 2)) := ⟨hz1, hz2⟩
  obtain ⟨c, hc, hcz⟩ :=
    show ∃ x ∈ Set.Ioo (1 : ℝ) (1 + dlmin / 2), -dv x = 0 from by
      simpa only [Set.mem_image, Set.mem_Ioo] using himg hmem
  exact ⟨c, hc, neg_eq_zero.mp hcz⟩

/-! ## §83-c 顶点形式与全轴极小 -/

/-- ★★ 顶点形式：`Q(c,c) = 6(c−(1+h/4))² − 1 − 3h²/8`。 -/
theorem quot_self_vertex (c : ℝ) :
    mixedQuot c c = 6 * (c - (1 + dlmin / 4)) ^ 2 - 1 - 3 * dlmin ^ 2 / 8 := by
  rw [mixedQuot_self]
  ring

/-- ★★ 全轴极小：`Q(c,c) ≥ −1 − 3h²/8`。 -/
theorem quot_self_ge_min (c : ℝ) : -1 - 3 * dlmin ^ 2 / 8 ≤ mixedQuot c c := by
  have hsq : 0 ≤ (c - (1 + dlmin / 4)) ^ 2 := sq_nonneg _
  have h6sq : 0 ≤ 6 * (c - (1 + dlmin / 4)) ^ 2 :=
    mul_nonneg (by norm_num) hsq
  have hver := quot_self_vertex c
  linarith [h6sq, hver]

/-- ★★ 两锚点之间 `Q < −1`（`6>0` 且两因子异号）。 -/
theorem quot_self_lt_neg_one_between {c : ℝ} (h1 : 1 < c) (h2 : c < 1 + dlmin / 2) :
    mixedQuot c c < -1 := by
  have hfac := quot_self_plus_one c
  have hx : 0 < c - 1 := by linarith
  have hy : c - (1 + dlmin / 2) < 0 := by linarith
  have hneg : (c - 1) * (c - (1 + dlmin / 2)) < 0 := mul_neg_of_pos_of_neg hx hy
  nlinarith [hfac, hneg]

/-! ## §83-d 峰点的位置与偏移定量 -/

/-- ★★ 紧中窗落在有理端点窗内：`1 < c < 1+h/2`。 -/
theorem mid_between_anchors {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    1 < c ∧ c < 1 + dlmin / 2 := by
  constructor
  · linarith [hc.1]
  · linarith [hc.2, dlmin_gt_fine]

/-- ★★★ **偏移量定量**：`12(c−1)(1+h/2−c) ∈ (14/100000, 23/100000)`。 -/
theorem mid_gap_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (14 : ℝ) / 100000 < 12 * (c - 1) * (1 + dlmin / 2 - c) ∧
      12 * (c - 1) * (1 + dlmin / 2 - c) < (23 : ℝ) / 100000 := by
  have hxpos : 0 < c - 1 := by linarith [hc.1]
  have hxlo : (607 : ℝ) / 10000 < c - 1 := by linarith [hc.1]
  have hxhi : c - 1 < (608 : ℝ) / 10000 := by linarith [hc.2]
  have hypos : 0 < 1 + dlmin / 2 - c := by linarith [dlmin_gt_fine, hc.2]
  have hylo : (20416 : ℝ) / 100000000 < 1 + dlmin / 2 - c := by
    linarith [dlmin_gt_fine, hc.2]
  have hyhi : 1 + dlmin / 2 - c < (30425 : ℝ) / 100000000 := by
    linarith [dlmin_lt_fine, hc.1]
  have hlow1 : ((607 : ℝ) / 10000) * ((20416 : ℝ) / 100000000)
      < ((607 : ℝ) / 10000) * (1 + dlmin / 2 - c) :=
    mul_lt_mul_of_pos_left hylo (by norm_num)
  have hlow2 : ((607 : ℝ) / 10000) * (1 + dlmin / 2 - c)
      < (c - 1) * (1 + dlmin / 2 - c) :=
    mul_lt_mul_of_pos_right hxlo hypos
  have hlow : ((607 : ℝ) / 10000) * ((20416 : ℝ) / 100000000)
      < (c - 1) * (1 + dlmin / 2 - c) :=
    lt_trans hlow1 hlow2
  have hup1 : (c - 1) * (1 + dlmin / 2 - c)
      < ((608 : ℝ) / 10000) * (1 + dlmin / 2 - c) :=
    mul_lt_mul_of_pos_right hxhi hypos
  have hup2 : ((608 : ℝ) / 10000) * (1 + dlmin / 2 - c)
      < ((608 : ℝ) / 10000) * ((30425 : ℝ) / 100000000) :=
    mul_lt_mul_of_pos_left hyhi (by norm_num)
  have hup : (c - 1) * (1 + dlmin / 2 - c)
      < ((608 : ℝ) / 10000) * ((30425 : ℝ) / 100000000) :=
    lt_trans hup1 hup2
  constructor
  · have := mul_lt_mul_of_pos_left hlow (by norm_num : (0 : ℝ) < 12)
    nlinarith [this]
  · have := mul_lt_mul_of_pos_left hup (by norm_num : (0 : ℝ) < 12)
    nlinarith [this]

/-- ★★★ **峰点自对值的机器区间**：`Q(c₂,c₂) ∈ (−1.000115, −1.00007)`（严格低于 `−1`）。 -/
theorem mid_quot_self_bounds83 {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (-1000115 : ℝ) / 1000000 < mixedQuot c c ∧
      mixedQuot c c < (-100007 : ℝ) / 100000 := by
  obtain ⟨hlo, hhi⟩ := mid_gap_bounds hc
  have hfac := quot_self_plus_one c
  constructor <;> nlinarith [hfac, hlo, hhi]

/-- ★★★ **`base''(c₂) ∈ (−2.00023, −2.00014)`**（离 `−2` 至少 `1e-4`）。 -/
theorem mid_base_second_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (-200023 : ℝ) / 100000 < 2 * mixedQuot c c ∧
      2 * mixedQuot c c < (-200014 : ℝ) / 100000 := by
  obtain ⟨h1, h2⟩ := mid_quot_self_bounds83 hc
  constructor <;> linarith

/-- ★★ **`dv''` 的真实值**：`24c − 6(4+h) ∈ (0.72, 0.73)`（正，非 `−2`）。 -/
theorem mid_dv_second_bounds {c : ℝ}
    (hc : c ∈ Set.Ioo ((10607 : ℝ) / 10000) ((10608 : ℝ) / 10000)) :
    (72 : ℝ) / 100 < 24 * c - 6 * (4 + dlmin) ∧
      24 * c - 6 * (4 + dlmin) < (73 : ℝ) / 100 := by
  constructor <;> nlinarith [hc.1, hc.2, dlmin_gt_fine, dlmin_lt_fine]

/-! ## §83-e 全局判决 -/

/-- ★★★ **恰好 `−2` 在临界点集上不可能**（无界参数，纯结构结论）。 -/
theorem no_critical_exact_two (c : ℝ) (hz : dv c = 0) : 2 * mixedQuot c c ≠ -2 := by
  intro h2
  have hQ : mixedQuot c c = -1 := by linarith
  rcases (quot_self_eq_neg_one_iff c).mp hQ with h | h
  · rw [h] at hz
    rw [dv_one] at hz
    linarith [dlmin_pos, hz]
  · rw [h] at hz
    rw [dv_one_add_half] at hz
    have h3 : 0 < dlmin ^ 3 := pow_pos dlmin_pos 3
    linarith

/-- ★★★ **§83 判决**：`−2` 锁的完备刻画 + 峰点偏移的机器区间 + `dv''` 的真实值。 -/
theorem curvature_anchor_verdict :
    mixedQuot 1 1 = -1 ∧ mixedQuot (1 + dlmin / 2) (1 + dlmin / 2) = -1 ∧
      mixedQuot (1 + dlmin) (1 + dlmin) = -1 + 3 * dlmin ^ 2 ∧
        dv 1 = dlmin ∧ dv (1 + dlmin / 2) = -(dlmin ^ 3) / 4 ∧
          (∀ c : ℝ, mixedQuot c c = -1 → c = 1 ∨ c = 1 + dlmin / 2) ∧
            (∀ c : ℝ, dv c = 0 → 2 * mixedQuot c c ≠ -2) ∧
              (∃ c : ℝ, c ∈ Set.Ioo (1 : ℝ) (1 + dlmin / 2) ∧ dv c = 0 ∧
                (-200023 : ℝ) / 100000 < 2 * mixedQuot c c ∧
                  2 * mixedQuot c c < (-200014 : ℝ) / 100000 ∧
                    (72 : ℝ) / 100 < 24 * c - 6 * (4 + dlmin) ∧
                      24 * c - 6 * (4 + dlmin) < (73 : ℝ) / 100) := by
  obtain ⟨c, hc, hz⟩ := exists_critical_mid_tight
  obtain ⟨h1, h2⟩ := mid_base_second_bounds hc
  obtain ⟨h3, h4⟩ := mid_dv_second_bounds hc
  refine ⟨quot_self_anchor_one, quot_self_anchor_half, quot_self_one_add, dv_one,
    dv_one_add_half, fun c h => (quot_self_eq_neg_one_iff c).mp h,
    fun c hz => no_critical_exact_two c hz, c, mid_between_anchors hc, hz, h1, h2, h3, h4⟩

end MUFPF.MixedCurvatureAnchorAudit
