/-
MUFPFormalization / CriticalValley
==================================

§254：临界值降次为二次式，以及三个分区的临界值夹逼。

§253 只把 `g'(u) = 4u³ − 3e u² − 2u + e` 的三个实根夹进三个互不相交的有理区间，
没给临界值本身。§253.10 已订正降次式的一次项（`3e − e²/2` → `5e/2`），本模块把它
机检成**无条件**恒等式（不是只在一根上成立的等式）：

  `4 g(u) − [(−3e²/4 − 2)u² + (5e/2)u + e²/4] = (u − e/4) ⋅ g'(u)`，

其中 `g(u) = u⁴ − e u³ − u² + e u`。故 `g'(u) = 0` 时临界值由二次式给出，
`Q(u) := (−3e²/4 − 2)u² + (5e/2)u + e²/4` 是开口向下的抛物线（二次项系数 `< −2`）。

本模块给出：
1. `four_mul_g_sub_quad`：上述恒等式，全 `e, u` 无条件；
2. `four_mul_g_eq_quad_of_critical`：`g'(u) = 0 → 4 g(u) = Q(u)`；
3. 二次式的三段单调性：`(−∞,0]` 增、`[1/17,1/16]` 增（`e ∈ [3/25,1/8]`）、`[5/7,∞)` 减；
4. 三个分区上的临界值夹逼 `bracket_left`／`bracket_mid`／`bracket_right`：
   `Q(−3/4) ≤ 4g(r) ≤ Q(−2/3)`、`Q(1/17) ≤ 4g(r) ≤ Q(1/16)`、`Q(3/4) ≤ 4g(r) ≤ Q(5/7)`；
5. 六端点二次值在 `e = 3/25`、`e = 1/8` 两档上的十二条精确有理值。

由此得到 `q₁, q₂` 的**粗**有理夹逼（`e = h`，端点取界）：
`q₁ = −g(r₁) ∈ (0.273369, 0.339081)`、`q₂ = −g(r₃) ∈ (0.201128, 0.224698)`。

**本条不给**：区间的细化（粗夹逼宽度 `~0.066`／`~0.024`，细化需在分区内再切子区间
并逐点证 `g'` 的符号）；2 档／0 档判定（要拿 `q` 与上面两个区间比较，另立一条）。
故 S3 仍不清偿；T1 的「谷值夹逼」只剩细化与档位判定两步。
-/

import MUFPFormalization.CubicCritical
import Mathlib.Tactic

namespace MUFPF.CriticalValley

open MUFPF.CubicCritical

/-- 谷形读数 `g(u) = u⁴ − e u³ − u² + e u`（§253 的被夹逼对象）。 -/
noncomputable def valleyG (e u : ℝ) : ℝ := u ^ 4 - e * u ^ 3 - u ^ 2 + e * u

/-- 临界值降次后的二次式 `(−3e²/4 − 2)u² + (5e/2)u + e²/4`。 -/
noncomputable def valleyQ (e u : ℝ) : ℝ := (-3 * e ^ 2 / 4 - 2) * u ^ 2 + (5 * e / 2) * u + e ^ 2 / 4

/-- 临界式 `g'(u) = 4u³ − 3e u² − 2u + e`，直接取 `CubicCritical.criticPoly` 的点值。 -/
noncomputable def critP (e u : ℝ) : ℝ := (criticPoly e).eval u

theorem critP_eq (e u : ℝ) : critP e u = 4 * u ^ 3 - 3 * e * u ^ 2 - 2 * u + e := by
  simp only [critP, criticPoly_eval]

/-- 恒等式（**无条件**）：`4 g − 二次式 = (u − e/4) ⋅ g'`。 -/
theorem four_mul_g_sub_quad (e u : ℝ) :
    4 * valleyG e u - valleyQ e u = (u - e / 4) * critP e u := by
  simp only [valleyG, valleyQ, critP_eq]
  ring

/-- 在临界点上，降次式给出临界值：`g'(u) = 0 → 4 g(u) = 二次式(u)`。 -/
theorem four_mul_g_eq_quad_of_critical (e u : ℝ) (hc : critP e u = 0) :
    4 * valleyG e u = valleyQ e u := by
  have h := four_mul_g_sub_quad e u
  rw [hc, mul_zero] at h
  linarith

/-- 二次式的一阶差分：`Q(u) − Q(v) = (u − v) ⋅ (a(u+v) + b)`。 -/
theorem quad_diff (e u v : ℝ) :
    valleyQ e u - valleyQ e v
      = (u - v) * ((-3 * e ^ 2 / 4 - 2) * (u + v) + 5 * e / 2) := by
  simp only [valleyQ]
  ring

/-- 二次项系数严格为负（开口向下）。 -/
theorem quad_coeff_neg (e : ℝ) : -3 * e ^ 2 / 4 - 2 < 0 := by
  nlinarith [sq_nonneg e]

/-- `Q` 在 `(−∞, 0]` 上单调递增。 -/
theorem quad_mono_of_le_of_nonpos (e u₁ u₂ : ℝ) (he : 0 < e)
    (h12 : u₁ ≤ u₂) (h2 : u₂ ≤ 0) :
    valleyQ e u₁ ≤ valleyQ e u₂ := by
  have hd := quad_diff e u₂ u₁
  have ha : -3 * e ^ 2 / 4 - 2 ≤ 0 := le_of_lt (quad_coeff_neg e)
  have hs : u₁ + u₂ ≤ 0 := by linarith
  have hprod : 0 ≤ (-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) :=
    mul_nonneg_of_nonpos_of_nonpos ha hs
  have hb : 0 < 5 * e / 2 := by linarith
  have hstep : 0 ≤ (u₂ - u₁) * ((-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) + 5 * e / 2) := by
    apply mul_nonneg
    · linarith
    · linarith
  linarith

/-- `Q` 在 `[1/17, 1/16]` 上单调递增（`e ∈ [3/25, 1/8]`）。 -/
theorem quad_mono_of_le_of_low (e u₁ u₂ : ℝ) (he1 : 3 / 25 ≤ e) (he2 : e ≤ 1 / 8)
    (h11 : 1 / 17 ≤ u₁) (h12 : u₁ ≤ u₂) (h2 : u₂ ≤ 1 / 16) :
    valleyQ e u₁ ≤ valleyQ e u₂ := by
  have hd := quad_diff e u₂ u₁
  have ha : -3 * e ^ 2 / 4 - 2 ≤ 0 := le_of_lt (quad_coeff_neg e)
  have hsq : e ^ 2 ≤ 1 / 64 := by nlinarith
  have ha' : -515 / 256 ≤ -3 * e ^ 2 / 4 - 2 := by linarith
  have hs : u₁ + u₂ ≤ 1 / 8 := by linarith
  have hs0 : 0 ≤ u₁ + u₂ := by linarith
  have hb : 3 / 10 ≤ 5 * e / 2 := by linarith
  have hkey : 0 ≤ (-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) + 5 * e / 2 := by
    have h1 : (-515 / 256) * (u₁ + u₂) ≤ (-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) :=
      mul_le_mul_of_nonneg_right ha' hs0
    have h2 : (-515 / 256) * (1 / 8) ≤ (-515 / 256) * (u₁ + u₂) := by
      nlinarith [mul_le_mul_of_nonneg_left hs hs0]
    linarith
  have hstep : 0 ≤ (u₂ - u₁) * ((-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) + 5 * e / 2) :=
    mul_nonneg (by linarith) hkey
  linarith

/-- `Q` 在 `[5/7, ∞)` 上单调递减（`e ∈ [3/25, 1/8]`）。 -/
theorem quad_anti_of_le_of_ge (e u₁ u₂ : ℝ) (_he1 : 3 / 25 ≤ e) (he2 : e ≤ 1 / 8)
    (h1 : 5 / 7 ≤ u₁) (h12 : u₁ ≤ u₂) :
    valleyQ e u₂ ≤ valleyQ e u₁ := by
  have hd := quad_diff e u₁ u₂
  have ha2 : -3 * e ^ 2 / 4 - 2 ≤ -2 := by nlinarith [sq_nonneg e]
  have hs : 0 ≤ u₁ + u₂ := by linarith
  have hchain : (-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) ≤ -2 * (u₁ + u₂) :=
    mul_le_mul_of_nonneg_right ha2 hs
  have hb : 5 * e / 2 ≤ 5 / 16 := by linarith
  have hkey : (-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) + 5 * e / 2 ≤ 0 := by linarith
  have hstep : (u₂ - u₁) * ((-3 * e ^ 2 / 4 - 2) * (u₁ + u₂) + 5 * e / 2) ≤ 0 :=
    mul_nonpos_of_nonneg_of_nonpos (by linarith) hkey
  linarith

/-- 左分区上的临界值夹逼：`Q(−3/4) ≤ 4g(r) ≤ Q(−2/3)`。 -/
theorem bracket_left (e r : ℝ) (he : 0 < e)
    (h1 : -3 / 4 ≤ r) (h2 : r ≤ -2 / 3) (hc : critP e r = 0) :
    valleyQ e (-3 / 4) ≤ 4 * valleyG e r ∧ 4 * valleyG e r ≤ valleyQ e (-2 / 3) := by
  have hq := four_mul_g_eq_quad_of_critical e r hc
  constructor
  · rw [hq]
    exact quad_mono_of_le_of_nonpos e (-3 / 4) r he (by linarith) (by linarith)
  · rw [hq]
    exact quad_mono_of_le_of_nonpos e r (-2 / 3) he (by linarith) (by linarith)

/-- 右分区上的临界值夹逼：`Q(3/4) ≤ 4g(r) ≤ Q(5/7)`。 -/
theorem bracket_right (e r : ℝ) (he1 : 3 / 25 ≤ e) (he2 : e ≤ 1 / 8)
    (h1 : 5 / 7 ≤ r) (h2 : r ≤ 3 / 4) (hc : critP e r = 0) :
    valleyQ e (3 / 4) ≤ 4 * valleyG e r ∧ 4 * valleyG e r ≤ valleyQ e (5 / 7) := by
  have hq := four_mul_g_eq_quad_of_critical e r hc
  constructor
  · rw [hq]
    exact quad_anti_of_le_of_ge e r (3 / 4) he1 he2 (by linarith) (by linarith)
  · rw [hq]
    exact quad_anti_of_le_of_ge e (5 / 7) r he1 he2 (by linarith) (by linarith)

/-- 中分区上的临界值夹逼：`Q(1/17) ≤ 4g(r) ≤ Q(1/16)`。 -/
theorem bracket_mid (e r : ℝ) (he1 : 3 / 25 ≤ e) (he2 : e ≤ 1 / 8)
    (h1 : 1 / 17 ≤ r) (h2 : r ≤ 1 / 16) (hc : critP e r = 0) :
    valleyQ e (1 / 17) ≤ 4 * valleyG e r ∧ 4 * valleyG e r ≤ valleyQ e (1 / 16) := by
  have hq := four_mul_g_eq_quad_of_critical e r hc
  constructor
  · rw [hq]
    exact quad_mono_of_le_of_low e (1 / 17) r he1 he2 (by linarith) (by linarith) (by linarith)
  · rw [hq]
    exact quad_mono_of_le_of_low e r (1 / 16) he1 he2 (by linarith) (by linarith) (by linarith)

/- 六个端点上的二次值，两档 `e`（`3/25` 与 `1/8`）逐点取精确有理值。 -/

theorem quad_lo_neg34 : valleyQ (3 / 25) (-3 / 4) = -54099 / 40000 := by
  norm_num [valleyQ]

theorem quad_lo_neg23 : valleyQ (3 / 25) (-2 / 3) = -24527 / 22500 := by
  norm_num [valleyQ]

theorem quad_lo_117 : valleyQ (3 / 25) (1 / 17) = 2581 / 180625 := by
  norm_num [valleyQ]

theorem quad_lo_116 : valleyQ (3 / 25) (1 / 16) = 9277 / 640000 := by
  norm_num [valleyQ]

theorem quad_lo_57 : valleyQ (3 / 25) (5 / 7) = -24746 / 30625 := by
  norm_num [valleyQ]

theorem quad_lo_34 : valleyQ (3 / 25) (3 / 4) = -36099 / 40000 := by
  norm_num [valleyQ]

theorem quad_hi_neg34 : valleyQ (1 / 8) (-3 / 4) = -5579 / 4096 := by
  norm_num [valleyQ]

theorem quad_hi_neg23 : valleyQ (1 / 8) (-2 / 3) = -2531 / 2304 := by
  norm_num [valleyQ]

theorem quad_hi_117 : valleyQ (1 / 8) (1 / 17) = 567 / 36992 := by
  norm_num [valleyQ]

theorem quad_hi_116 : valleyQ (1 / 8) (1 / 16) = 1021 / 65536 := by
  norm_num [valleyQ]

theorem quad_hi_57 : valleyQ (1 / 8) (5 / 7) = -5013 / 6272 := by
  norm_num [valleyQ]

theorem quad_hi_34 : valleyQ (1 / 8) (3 / 4) = -3659 / 4096 := by
  norm_num [valleyQ]

end MUFPF.CriticalValley
