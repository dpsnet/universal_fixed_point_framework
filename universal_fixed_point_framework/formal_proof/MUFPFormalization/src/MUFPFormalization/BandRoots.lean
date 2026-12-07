/-
MUFPF / BandRoots
=================

§256：把 `q` 窗接到混型四次式的根数上（第一层：同一性、符号分块、两档根存在）。

§47／§71 的混型耦合特征式是

  `F(t) = t (t−1) (t−2) (t−(1+e))`，

分档看的是 `F(t) + q = 0`（`q = (gk)² ≥ 0`）的实根个数。§253–§255 一直在 `u = t − 1`
坐标里算谷形读数 `g(u) = u⁴ − e u³ − u² + e u`，本模块第一件事就是把两者钉成同一个式子：

  `F(1 + u) = g(u)`，即 `t = 1 + u` 平移 `fam e q (1+u) = valleyG e u + q`。

第二件事是符号分块。`g` 有四个显式根 `−1, 0, e, 1`，故

  `g = u (u−1) (u+1) (u−e)`，

`(−∞,−1)` 正、`(−1,0)` 负、`(0,e)` 正、`(e,1)` 负、`(1,∞)` 正。于是 `q > 0` 时
`F + q` 在 `t < 0`、`1 < t < 1+e`、`t > 2` 三个区段上恒正，**不可能有根**。

第三件事是两档根存在性（不是恰两根）：`e ∈ [3/25, 1/8]`、`q ∈ (0.226, 0.2725)` 时，
`F(t) + q` 在 `(0, 1)` 内**至少有两个互异实根**。证法是左右临界值夹逼：

- 左谷 `g(r₁)`：`4g(r₁) ≤ Q(e,−2/3) ≤ −1.09`，故 `q₁ = −g(r₁) ≥ 0.2725 > q`，
  于是 `F(1+r₁) + q < 0`，而 `F(0) + q = F(1) + q = q > 0`；两次介值即得两根本。
- 右谷只用于确认 `q` 不低于它（`q₂ ≤ 0.22565 < 0.226`），保证 `q` 落在「两谷之间」，
  这不是根存在性的必要条件，但把它记下来，下一步的 0 档判定要用。

**本模块不给**（诚实边界）：
1. **恰两根**（最多两根）没做——那要 Rolle 或 `g` 在三段上的单调性；
2. **0 档**（`q > q₁` 时零根）没做——同样要全局下界（`(e,1)` 上 `g` 的最小值即右谷值）；
3. 4 档（`q < q₂` 时四根）没做。
故 S3 仍**不清偿**（三档仍 1/3），T1 的「档位接驳」只清偿「根存在性」一层。
-/

import MUFPFormalization.ValleyAtH
import Mathlib.Tactic

namespace MUFPF.BandRoots

open MUFPF.CriticalValley MUFPF.CubicCritical MUFPF.ValleyAtH MUFPF.RealRootCount Polynomial

/-- 混型耦合特征式加 `q`：`F(t) + q = t (t−1) (t−2) (t−(1+e)) + q`。 -/
noncomputable def fam (e q t : ℝ) : ℝ := t * (t - 1) * (t - 2) * (t - (1 + e)) + q

/-- 上式对应的多项式（只为调用 `Polynomial.exists_root_of_eval_…` 这两个介值引理）。 -/
noncomputable def famPoly (e q : ℝ) : ℝ[X] :=
  X * (X - C 1) * (X - C 2) * (X - C (1 + e)) + C q

theorem famPoly_eval (e q t : ℝ) : (famPoly e q).eval t = fam e q t := by
  simp only [famPoly, fam, eval_mul, eval_add, eval_sub, eval_X, eval_C]

/-- `g` 的四根显式分解：`g(u) = u (u−1) (u+1) (u−e)`。 -/
theorem valleyG_factored (e u : ℝ) : valleyG e u = u * (u - 1) * (u + 1) * (u - e) := by
  simp only [valleyG]
  ring

/-- 平移同一性：`F(1+u) + q = g(u) + q`。 -/
theorem fam_eq_shift (e q t : ℝ) : fam e q t = valleyG e (t - 1) + q := by
  simp only [fam, valleyG]
  ring

/-! ### 一、`g` 的五段符号 -/

theorem valleyG_pos_of_lt_neg_one (e u : ℝ) (he : 0 < e) (hu : u < -1) :
    0 < valleyG e u := by
  have h1 : 0 < u * (u - 1) := mul_pos_of_neg_of_neg (by linarith) (by linarith)
  have h2 : 0 < (u + 1) * (u - e) := mul_pos_of_neg_of_neg (by linarith) (by linarith)
  rw [valleyG_factored]
  calc u * (u - 1) * (u + 1) * (u - e) = (u * (u - 1)) * ((u + 1) * (u - e)) := by ring
    _ > 0 := mul_pos h1 h2

theorem valleyG_neg_of_between_neg_one_zero (e u : ℝ) (he : 0 < e)
    (h1 : -1 < u) (h2 : u < 0) (h3 : u < e) : valleyG e u < 0 := by
  have h3' : u < e := h3
  have hm : 0 < u * (u - 1) := mul_pos_of_neg_of_neg (by linarith) (by linarith)
  have hp : 0 < u + 1 := by linarith
  have hq : u - e < 0 := by linarith
  rw [valleyG_factored]
  calc u * (u - 1) * (u + 1) * (u - e)
      = (u * (u - 1) * (u + 1)) * (u - e) := by ring
    _ < 0 := mul_neg_of_pos_of_neg (mul_pos hm hp) hq

theorem valleyG_pos_of_between_zero_e (e u : ℝ) (he : e < 1)
    (h1 : 0 < u) (h2 : u < e) : 0 < valleyG e u := by
  have hm : u * (u - 1) < 0 := mul_neg_of_pos_of_neg h1 (by linarith)
  have hn : (u + 1) * (u - e) < 0 := mul_neg_of_pos_of_neg (by linarith) (by linarith)
  rw [valleyG_factored]
  calc u * (u - 1) * (u + 1) * (u - e)
      = (u * (u - 1)) * ((u + 1) * (u - e)) := by ring
    _ > 0 := mul_pos_of_neg_of_neg hm hn

theorem valleyG_neg_of_between_e_one (e u : ℝ) (he : 0 < e) (h1 : e < u) (h2 : u < 1) :
    valleyG e u < 0 := by
  have hm : u * (u - 1) < 0 := mul_neg_of_pos_of_neg (by linarith) (by linarith)
  have hn : 0 < (u + 1) * (u - e) := mul_pos (by linarith) (by linarith)
  rw [valleyG_factored]
  calc u * (u - 1) * (u + 1) * (u - e)
      = (u * (u - 1)) * ((u + 1) * (u - e)) := by ring
    _ < 0 := mul_neg_of_neg_of_pos hm hn

theorem valleyG_pos_of_gt_one (e u : ℝ) (h1 : 1 < u) (h2 : u > e) :
    0 < valleyG e u := by
  have hm : 0 < u * (u - 1) := mul_pos (by linarith) (by linarith)
  have hn : 0 < (u + 1) * (u - e) := mul_pos (by linarith) (by linarith)
  rw [valleyG_factored]
  calc u * (u - 1) * (u + 1) * (u - e)
      = (u * (u - 1)) * ((u + 1) * (u - e)) := by ring
    _ > 0 := mul_pos hm hn

/-! ### 二、`F + q` 的无根区段（`q > 0`） -/

theorem fam_pos_of_lt_zero (e q t : ℝ) (he : 0 < e) (hq : 0 < q) (ht : t < 0) :
    0 < fam e q t := by
  rw [fam_eq_shift]
  have h := valleyG_pos_of_lt_neg_one e (t - 1) he (by linarith)
  linarith

theorem fam_pos_of_gt_two (e q t : ℝ) (he : e < 1) (hq : 0 < q) (ht : 2 < t) :
    0 < fam e q t := by
  rw [fam_eq_shift]
  have h := valleyG_pos_of_gt_one e (t - 1) (by linarith) (by linarith)
  linarith

theorem fam_pos_of_hump (e q t : ℝ) (he : e < 1) (hq : 0 < q)
    (h1 : 1 < t) (h2 : t < 1 + e) : 0 < fam e q t := by
  rw [fam_eq_shift]
  have h := valleyG_pos_of_between_zero_e e (t - 1) he (by linarith) (by linarith)
  linarith

/-! ### 三、两个临界值的粗界（`e` 跑整个窗） -/

/-- `Q(e,−2/3) ≤ −1.09`：`e ∈ [3/25, 1/8]` 上的代数事实（`Q = −e²/12 − 5e/3 − 8/9`）。 -/
theorem quad_neg23_le (e : ℝ) (hlo : 3 / 25 ≤ e) (_hhi : e ≤ 1 / 8) :
    valleyQ e (-2 / 3) ≤ -1.09 := by
  have h := sq_nonneg (e - 3 / 25)
  simp only [valleyQ]
  nlinarith [h]

/-- `−0.9026 ≤ Q(e,3/4)`：`Q = −11e²/64 + 15e/8 − 9/8`，在窗上递增，最小值在 `e = 3/25`。 -/
theorem quad_34_ge (e : ℝ) (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8) :
    -0.9026 ≤ valleyQ e (3 / 4) := by
  have h := sq_nonneg (e - 3 / 25)
  simp only [valleyQ]
  nlinarith [h]

/-- 左谷临界值上界：`4 g(r₁) ≤ −1.09`（故 `q₁ = −g(r₁) ≥ 0.2725`）。 -/
theorem four_mul_valleyG_left_le (e r : ℝ) (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8)
    (h1 : -3 / 4 ≤ r) (h2 : r ≤ -2 / 3) (hc : critP e r = 0) :
    4 * valleyG e r ≤ -1.09 := by
  have he : 0 < e := by linarith
  have hb := (bracket_left e r he h1 h2 hc).2
  have hq := quad_neg23_le e hlo hhi
  linarith

/-- 右谷临界值下界：`−0.9026 ≤ 4 g(r₃)`（故 `q₂ = −g(r₃) ≤ 0.22565`）。 -/
theorem four_mul_valleyG_right_ge (e r : ℝ) (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8)
    (h1 : 5 / 7 ≤ r) (h2 : r ≤ 3 / 4) (hc : critP e r = 0) :
    -0.9026 ≤ 4 * valleyG e r := by
  have hb := (bracket_right e r hlo hhi h1 h2 hc).1
  have hq := quad_34_ge e hlo hhi
  linarith

/-! ### 四、两档根存在性（不是恰两根） -/

/-- `e ∈ [3/25, 1/8]`、`q ∈ (0.226, 0.2725)` ⟹ `F(t) + q` 在 `(0,1)` 内至少有两根。

两根夹在左临界点两侧：`0 < t₁ < 1 + r₁ < t₂ < 1`（`r₁ ∈ (−3/4,−2/3)`）。
用的是 `F(0) + q = F(1) + q = q > 0` 与 `F(1+r₁) + q < 0` 的三次符号。 -/
theorem exists_two_roots (e q : ℝ) (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8)
    (hq1 : 0.226 < q) (hq2 : q < 0.2725) :
    ∃ t₁ t₂ : ℝ, 0 < t₁ ∧ t₁ < t₂ ∧ t₂ < 1 ∧ fam e q t₁ = 0 ∧ fam e q t₂ = 0 := by
  classical
  obtain ⟨r₁, r₂, r₃, hr₁, _hr₂, hr₃, _h12, _h23, _h13, he₁, he₂, he₃⟩ :=
    cubic_three_real_roots hlo hhi
  have hcrit : critP e r₁ = 0 := by
    simp only [critP]
    exact he₁
  have hval : 4 * valleyG e r₁ ≤ -1.09 :=
    four_mul_valleyG_left_le e r₁ hlo hhi (le_of_lt hr₁.1) (le_of_lt hr₁.2) hcrit
  have hneg : fam e q (1 + r₁) < 0 := by
    have h := fam_eq_shift e q (1 + r₁)
    rw [h]
    have : valleyG e (1 + r₁ - 1) + q < 0 := by
      have hsub : (1 + r₁) - 1 = r₁ := by ring
      rw [hsub]
      linarith
    exact this
  have hz : (famPoly e q).eval 0 = q := by
    rw [famPoly_eval]
    simp only [fam]
    ring
  have ho : (famPoly e q).eval 1 = q := by
    rw [famPoly_eval]
    simp only [fam]
    ring
  have hleft : (famPoly e q).eval (1 + r₁) < 0 := by
    rw [famPoly_eval]
    exact hneg
  have hpos0 : 0 < (famPoly e q).eval 0 := by
    rw [hz]
    linarith
  have hpos1 : 0 < (famPoly e q).eval 1 := by
    rw [ho]
    linarith
  have hle : (0 : ℝ) ≤ 1 + r₁ := by linarith [hr₁.1]
  have hle2 : (1 + r₁) ≤ 1 := by linarith [hr₁.2]
  obtain ⟨t₁, ht₁, hx₁⟩ :=
    exists_root_of_eval_pos_of_eval_neg (p := famPoly e q) hle hpos0 hleft
  obtain ⟨t₂, ht₂, hx₂⟩ :=
    exists_root_of_eval_neg_of_eval_pos (p := famPoly e q) hle2 hleft hpos1
  have hzr : 1 + r₁ < t₂ := by
    refine lt_of_le_of_ne ht₂.1 ?_
    intro h
    rw [← h] at hx₂
    linarith [hleft]
  have hz0 : t₁ ≠ 0 := by
    intro h
    rw [h] at hx₁
    rw [hz] at hx₁
    linarith
  have hz1 : t₂ ≠ 1 := by
    intro h
    rw [h] at hx₂
    rw [ho] at hx₂
    linarith
  refine ⟨t₁, t₂, lt_of_le_of_ne ht₁.1 (Ne.symm hz0),
    lt_of_le_of_lt ht₁.2 hzr, lt_of_le_of_ne ht₂.2 hz1, ?_, ?_⟩
  · rw [← famPoly_eval]
    exact hx₁
  · rw [← famPoly_eval]
    exact hx₂

/-- `e = h` 处的实例：框内两档，`F(t) + h` 在 `(0,1)` 内至少有两根。 -/
theorem exists_two_roots_at_h (q : ℝ) (hq1 : 0.226 < q) (hq2 : q < 0.2725) :
    ∃ t₁ t₂ : ℝ, 0 < t₁ ∧ t₁ < t₂ ∧ t₂ < 1 ∧
      fam hFrame q t₁ = 0 ∧ fam hFrame q t₂ = 0 :=
  exists_two_roots hFrame q hFrame_in_window.1 hFrame_in_window.2 hq1 hq2

end MUFPF.BandRoots
