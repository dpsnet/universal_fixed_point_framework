import MUFPFormalization.MixedVertexInflectionAudit
import Mathlib.Tactic
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

/-!
# §88 一阶导的两个锚点：`dv'(1) = −2` 与 `dv'(t₀) = √3/24 − 25/12`

§87 把 `dv''` 的零点与 `Δ` 的 `c` 顶点锁成同一个点 `t₀ = (23+√3)/24`，并登记了一条遗留：
`dv'(t₀) = √3/24 − 25/12` 只有 sympy 验算，未机检。本批补上，并顺带得到 `dv'` 的**顶点形式**：

`dvFirst t = 12·(t − t₀)² + (√3/24 − 25/12)`。

这与 `dvSecond t = 24·(t − t₀)` 是同一套结构的一阶/二阶版本：`dv` 的三次曲线在 `t₀` 处
曲率为零，而 `dv'` 的抛物线在 `t₀` 处取最小值 `−2.0111645497`。

两点数值：
- `dv'(1) = −2`：`h` 项在 `t = 1` 处两两抵消（`−6h + 6h = 0`），与 `h` 的取值无关；
- `dv'(t₀) = √3/24 − 25/12 = −2.01116454968463`，即 `dv'` 的全局最小比 `dv'(1)` 只低
  `0.0111645497`——`dv` 在 `(1, t₀)` 上几乎不「加陡」，这解释了 §86 的 `dv(1+h) = h³ − h`
  为何能与 `dv 1 = h` 只差 `h³`。
-/

namespace MUFPF.MixedInflectionSlopeAudit

open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.MixedDerivativeAudit (dv)
open MUFPF.MixedSecondOrderAudit (dvSecond)
open MUFPF.MixedThresholdLocalizeAudit (sqrt3_gt_1732050807 sqrt3_lt_1732050808)

/-- 一阶导数对象：`dvFirst t = 12t² − 6(4+h)t + 2(5+3h)`（即 `dv` 的导数，不引入 `deriv`）。 -/
noncomputable def dvFirst (t : ℝ) : ℝ := 12 * t ^ 2 - 6 * (4 + dlmin) * t + 2 * (5 + 3 * dlmin)

/-! ## §88-a `dv'(1) = −2` -/

/-- ★★★ **`dv'(1) = −2`，与 `h` 无关**（`−6h` 与 `+6h` 恰好抵消）。 -/
theorem dvFirst_one : dvFirst 1 = -2 := by
  unfold dvFirst
  ring

/-! ## §88-b `dv'` 的顶点形式与最小值 -/

/-- ★★★ **`dv'` 的顶点形式**：`dvFirst t = 12(t − t₀)² + (√3/24 − 25/12)`（`t₀ = (23+√3)/24`）。

这同时给出 `dv''` 与 `dv'` 的关系（顶点平移量就是 `dv''` 的零点）和一阶导的最小值。 -/
theorem dvFirst_vertex (t : ℝ) :
    dvFirst t = 12 * (t - (23 + Real.sqrt 3) / 24) ^ 2 +
      (Real.sqrt 3 / 24 - 25 / 12) := by
  have hs : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)
  unfold dvFirst dlmin
  field_simp
  ring_nf
  rw [hs]
  ring

/-- ★★★ **`dv'(t₀) = √3/24 − 25/12`**（顶点处平方项为零）。 -/
theorem dvFirst_at_inflection :
    dvFirst ((23 + Real.sqrt 3) / 24) = Real.sqrt 3 / 24 - 25 / 12 := by
  have hv := dvFirst_vertex ((23 + Real.sqrt 3) / 24)
  rw [hv]
  ring

/-- ★★ **`dv'` 的全局最小值即 `dv'(t₀)`**：`∀ t, √3/24 − 25/12 ≤ dvFirst t`。 -/
theorem dvFirst_min (t : ℝ) :
    Real.sqrt 3 / 24 - 25 / 12 ≤ dvFirst t := by
  have hv := dvFirst_vertex t
  have hsq : (0 : ℝ) ≤ (t - (23 + Real.sqrt 3) / 24) ^ 2 := sq_nonneg _
  linarith

/-- ★★★ **顶点值落在 `(−2.01116455, −2.01116454)`**（真值 `−2.01116454968463`）。 -/
theorem dvFirst_at_inflection_bounds :
    (-2.01116455 : ℝ) < dvFirst ((23 + Real.sqrt 3) / 24) ∧
      dvFirst ((23 + Real.sqrt 3) / 24) < (-2.01116454 : ℝ) := by
  rw [dvFirst_at_inflection]
  constructor
  · nlinarith [sqrt3_gt_1732050807]
  · nlinarith [sqrt3_lt_1732050808]

/-- ★★ **`dv'(t₀) < dv'(1)`（差 `≈ 0.01116`）**。 -/
theorem dvFirst_at_inflection_lt_one :
    dvFirst ((23 + Real.sqrt 3) / 24) < dvFirst 1 := by
  rw [dvFirst_at_inflection, dvFirst_one]
  nlinarith [sqrt3_lt_1732050808]

/-! ## §88-c 与 §86 的交叉核对：`dv'` 的差式就是 `dv''` -/

/-- ★★★ **交叉核对**：`dvFirst (t+s) − dvFirst (t−s) = 2s·dvSecond t`。

`dv'` 是二次的、`dv''` 是一次的，抛物线的差式斜率恰为其导数——这把 §86 的 `dvSecond`
与本节的一阶对象锁在同一条恒等式上（不需要 `HasDerivAt`）。 -/
theorem dvFirst_second_difference (t s : ℝ) :
    dvFirst (t + s) - dvFirst (t - s) = 2 * s * dvSecond t := by
  unfold dvFirst dvSecond dlmin
  ring

/-- ★★ **`dv''` 是 `dv'` 的「差式斜率」的常系数版**：`dvSecond t = 24t − (23+√3)`。 -/
theorem dvFirst_slope_identity (t : ℝ) :
    dvFirst (t + 1) - dvFirst (t - 1) = 2 * dvSecond t := by
  have h := dvFirst_second_difference t 1
  linarith [h]

/-! ## §88-d 与判别式曲率的比值闭式 -/

/-- ★★ **比值闭式**：`24·dv'(t₀) = √3 − 50`，即
`dv'(t₀) / (∂²Δ/∂c²) = (50−√3)/384`（`∂²Δ/∂c² = −16` 为 §86 已机检的常数）。

`(50−√3)/384 = 0.1256977789…`，与 `1/8` 差 `(2−√3)/384 = 0.0006978…`——**不是** `1/8`。 -/
theorem dvFirst_at_inflection_scaled :
    24 * dvFirst ((23 + Real.sqrt 3) / 24) = Real.sqrt 3 - 50 := by
  rw [dvFirst_at_inflection]
  ring

/-! ## §88-e 判决 -/

/-- ★★★ **§88 判决**：`dv'(1) = −2`、`dv'` 顶点形式与最小值、`dv'(t₀)` 闭式与界、
`dv'(t₀) < dv'(1)`、与 `dv''` 的交叉恒等式。 -/
theorem inflection_slope_verdict :
    (dvFirst 1 = -2) ∧
      (∀ t : ℝ, dvFirst t = 12 * (t - (23 + Real.sqrt 3) / 24) ^ 2 +
        (Real.sqrt 3 / 24 - 25 / 12)) ∧
        (dvFirst ((23 + Real.sqrt 3) / 24) = Real.sqrt 3 / 24 - 25 / 12) ∧
          (∀ t : ℝ, Real.sqrt 3 / 24 - 25 / 12 ≤ dvFirst t) ∧
            ((-2.01116455 : ℝ) < dvFirst ((23 + Real.sqrt 3) / 24) ∧
              dvFirst ((23 + Real.sqrt 3) / 24) < (-2.01116454 : ℝ)) ∧
              (dvFirst ((23 + Real.sqrt 3) / 24) < dvFirst 1) ∧
                (∀ t s : ℝ, dvFirst (t + s) - dvFirst (t - s) = 2 * s * dvSecond t) := by
  exact ⟨dvFirst_one, dvFirst_vertex, dvFirst_at_inflection, dvFirst_min,
    dvFirst_at_inflection_bounds, dvFirst_at_inflection_lt_one, dvFirst_second_difference⟩

end MUFPF.MixedInflectionSlopeAudit
