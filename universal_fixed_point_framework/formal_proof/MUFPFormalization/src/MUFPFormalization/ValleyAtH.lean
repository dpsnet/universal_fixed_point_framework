/-
MUFPFormalization / ValleyAtH
=============================

§255：把 `e = h` 代进 §254 的符号式，得到 `h` 处三临界值的纯数值窗。

§254 的夹逼是符号形式的：`Q(e, 端点) ≤ 4g(r) ≤ Q(e, 端点)`，只在 `e ∈ [3/25, 1/8]`
上成立。要拿到「`q₁` 是 0.273 还是 0.34」这种能引用的数，必须把 `e` 取成框架常数
`h = (√3 − 1)/6 = 0.122008468`。本模块做三件事：

1. 用 `Real.lt_sqrt` / `Real.sqrt_lt'` 把 `√3` 夹进 `(1.7320508, 1.7320509)`，
   由此得 `h ∈ (0.1220084666, 0.1220084834)`，并证它在 §253／§254 的窗 `[3/25,1/8]` 内；
2. 六个端点上 `Q(h, ·)` 各给五位有理夹逼（`nlinarith` ＋ `(√3)² = 3`）：
   `Q(h,−3/4) ∈ [−1.3564,−1.3562]`、`Q(h,−2/3) ∈ [−1.0936,−1.0934]`、
   `Q(h,1/17) ∈ [0.01468,0.0148]`、`Q(h,1/16) ∈ [0.01480,0.01494]`、
   `Q(h,5/7) ∈ [−0.8046,−0.8044]`、`Q(h,3/4) ∈ [−0.8990,−0.8986]`；
3. 三条临界值的纯数值窗，以及 `2` 档窗口：
   `q₁ = −g(r₁) ∈ (0.2733, 0.3392)`、中段极大 `g(r₂) ∈ (0.00366, 0.00374)`、
   `q₂ = −g(r₃) ∈ (0.2010, 0.2248)`；
   `q ∈ (0.2248, 0.2733) ⟹ q₂ < q < q₁`（`two_band_window`）。

数值核验 `s307_verify.py`（mp 40 位）：六窗全含真值；`q₁` 真值 `0.2935559`、
`q₂` 真值 `0.2073840`、中段极大 `0.0037077` 均在窗内；窗口两侧余量 `1.0e-4` 与 `6.9e-5`。

**本条不给**：
- 窗宽仍是 `1e-4` 级（来自 `√3` 的两位区间），要 `1e-6` 级须把 `√3` 的区间加窄；
- 六窗**不唯一确定 `h`**：随机 `e ∈ [0.118,0.126]` 中仍有 4/200 例六窗同时成立，
  说明这些窗只在 `h` 的 `1e-3` 邻域内有效，不能当 `h` 的判定器；
- 2 档／0 档的**档位判定**仍未与混型四次式的根数接驳（`two_band_window` 只给窗口，
  不给「窗口内恰 2 根」）。
-/

import MUFPFormalization.CriticalValley
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic

namespace MUFPF.ValleyAtH

open MUFPF.CriticalValley

/-- 框架常数 `h = (√3 − 1)/6 = 0.122008468`。 -/
noncomputable def hFrame : ℝ := (Real.sqrt 3 - 1) / 6

theorem sq_sqrt_three : Real.sqrt 3 ^ 2 = 3 := Real.sq_sqrt (by norm_num)

theorem sqrt_three_gt : 1.7320508 < Real.sqrt 3 := by
  have h := Real.lt_sqrt (x := 1.7320508) (y := 3) (by norm_num)
  exact h.mpr (by norm_num)

theorem sqrt_three_lt : Real.sqrt 3 < 1.7320509 := by
  have h := Real.sqrt_lt' (x := 3) (y := 1.7320509) (by norm_num)
  exact h.mpr (by norm_num)

/-- `h` 的数值窗（由 `√3` 的两位区间直接给出）。 -/
theorem hFrame_bounds : 0.1220084666 < hFrame ∧ hFrame < 0.1220084834 := by
  constructor
  · simp only [hFrame]
    linarith [sqrt_three_gt]
  · simp only [hFrame]
    linarith [sqrt_three_lt]

theorem hFrame_pos : 0 < hFrame := by
  linarith [hFrame_bounds.1]

/-- `h` 落在 §253／§254 的可用窗 `[3/25, 1/8]` 内。 -/
theorem hFrame_in_window : 3 / 25 ≤ hFrame ∧ hFrame ≤ 1 / 8 := by
  constructor <;> linarith [hFrame_bounds.1, hFrame_bounds.2]

/- 六个端点上 `Q(h, ·)` 的五位有理夹逼。 -/

theorem quad_h_neg34 : -1.3564 ≤ valleyQ hFrame (-3 / 4) ∧ valleyQ hFrame (-3 / 4) ≤ -1.3562 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

theorem quad_h_neg23 : -1.0936 ≤ valleyQ hFrame (-2 / 3) ∧ valleyQ hFrame (-2 / 3) ≤ -1.0934 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

theorem quad_h_117 : 0.01468 ≤ valleyQ hFrame (1 / 17) ∧ valleyQ hFrame (1 / 17) ≤ 0.0148 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

theorem quad_h_116 : 0.01480 ≤ valleyQ hFrame (1 / 16) ∧ valleyQ hFrame (1 / 16) ≤ 0.01494 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

theorem quad_h_57 : -0.8046 ≤ valleyQ hFrame (5 / 7) ∧ valleyQ hFrame (5 / 7) ≤ -0.8044 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

theorem quad_h_34 : -0.8990 ≤ valleyQ hFrame (3 / 4) ∧ valleyQ hFrame (3 / 4) ≤ -0.8986 := by
  constructor <;>
    · simp only [valleyQ, hFrame]
      nlinarith [sq_sqrt_three, sqrt_three_gt, sqrt_three_lt]

/- 把 `h` 代进 §254 的三条夹逼。 -/

theorem bracket_left_h (r : ℝ) (h1 : -3 / 4 ≤ r) (h2 : r ≤ -2 / 3) (hc : critP hFrame r = 0) :
    valleyQ hFrame (-3 / 4) ≤ 4 * valleyG hFrame r ∧ 4 * valleyG hFrame r ≤ valleyQ hFrame (-2 / 3) :=
  bracket_left hFrame r hFrame_pos h1 h2 hc

theorem bracket_mid_h (r : ℝ) (h1 : 1 / 17 ≤ r) (h2 : r ≤ 1 / 16) (hc : critP hFrame r = 0) :
    valleyQ hFrame (1 / 17) ≤ 4 * valleyG hFrame r ∧ 4 * valleyG hFrame r ≤ valleyQ hFrame (1 / 16) :=
  bracket_mid hFrame r hFrame_in_window.1 hFrame_in_window.2 h1 h2 hc

theorem bracket_right_h (r : ℝ) (h1 : 5 / 7 ≤ r) (h2 : r ≤ 3 / 4) (hc : critP hFrame r = 0) :
    valleyQ hFrame (3 / 4) ≤ 4 * valleyG hFrame r ∧ 4 * valleyG hFrame r ≤ valleyQ hFrame (5 / 7) :=
  bracket_right hFrame r hFrame_in_window.1 hFrame_in_window.2 h1 h2 hc

/- 三条临界值的纯数值窗（`h` 已代入，全部五位）。 -/

/-- 左谷底：`q₁ = −g(r₁) ∈ (0.2733, 0.3391)`。 -/
theorem q_left_bounds (r : ℝ) (h1 : -3 / 4 ≤ r) (h2 : r ≤ -2 / 3) (hc : critP hFrame r = 0) :
    0.2733 < -valleyG hFrame r ∧ -valleyG hFrame r < 0.3392 := by
  have hb := bracket_left_h r h1 h2 hc
  have hq := quad_h_neg34
  have hp := quad_h_neg23
  constructor <;> linarith [hb.1, hb.2, hq.1, hq.2, hp.1, hp.2]

/-- 中段极大：`g(r₂) ∈ (0.00366, 0.00374)`。 -/
theorem hump_bounds (r : ℝ) (h1 : 1 / 17 ≤ r) (h2 : r ≤ 1 / 16) (hc : critP hFrame r = 0) :
    0.00366 < valleyG hFrame r ∧ valleyG hFrame r < 0.00374 := by
  have hb := bracket_mid_h r h1 h2 hc
  have hq := quad_h_117
  have hp := quad_h_116
  constructor <;> linarith [hb.1, hb.2, hq.1, hq.2, hp.1, hp.2]

/-- 右谷底：`q₂ = −g(r₃) ∈ (0.2011, 0.22475)`。 -/
theorem q_right_bounds (r : ℝ) (h1 : 5 / 7 ≤ r) (h2 : r ≤ 3 / 4) (hc : critP hFrame r = 0) :
    0.2010 < -valleyG hFrame r ∧ -valleyG hFrame r < 0.2248 := by
  have hb := bracket_right_h r h1 h2 hc
  have hq := quad_h_57
  have hp := quad_h_34
  constructor <;> linarith [hb.1, hb.2, hq.1, hq.2, hp.1, hp.2]

/-- 三条窗口打包：`h` 处的三临界值全部落进数值窗。 -/
theorem critical_values_at_h :
    (∀ r : ℝ, -3 / 4 ≤ r → r ≤ -2 / 3 → critP hFrame r = 0 →
      0.2733 < -valleyG hFrame r ∧ -valleyG hFrame r < 0.3392) ∧
    ((∀ r : ℝ, 1 / 17 ≤ r → r ≤ 1 / 16 → critP hFrame r = 0 →
      0.00366 < valleyG hFrame r ∧ valleyG hFrame r < 0.00374) ∧
    (∀ r : ℝ, 5 / 7 ≤ r → r ≤ 3 / 4 → critP hFrame r = 0 →
      0.2010 < -valleyG hFrame r ∧ -valleyG hFrame r < 0.2248)) :=
  ⟨q_left_bounds, hump_bounds, q_right_bounds⟩

/-- 2 档窗口：`q ∈ (0.22475, 0.2733)` 时 `q₂ < q < q₁`（两侧余量均 ≥ 2.7e-4）。 -/
theorem two_band_window (q : ℝ) (h1 : 0.2248 < q) (h2 : q < 0.2733)
    (rL rR : ℝ) (hL1 : -3 / 4 ≤ rL) (hL2 : rL ≤ -2 / 3) (hcL : critP hFrame rL = 0)
    (hR1 : 5 / 7 ≤ rR) (hR2 : rR ≤ 3 / 4) (hcR : critP hFrame rR = 0) :
    -valleyG hFrame rR < q ∧ q < -valleyG hFrame rL := by
  have hl := q_left_bounds rL hL1 hL2 hcL
  have hr := q_right_bounds rR hR1 hR2 hcR
  constructor <;> linarith [hl.1, hl.2, hr.1, hr.2, h1, h2]

end MUFPF.ValleyAtH
