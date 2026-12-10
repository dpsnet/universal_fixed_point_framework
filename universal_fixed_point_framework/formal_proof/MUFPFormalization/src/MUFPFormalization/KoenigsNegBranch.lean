/-
  MUFPF · 第 334 批：Koenigs 系数零点的 `a < 0` 分支（分子实根的定位与唯一性）

  承接 `KoenigsFifth.lean`（第 333 批）。第 333 批的非零性只在 `a > 0` 分支成立，
  因为五阶分子 `7a³ + 2a + 3` 与六阶分子 `21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1`
  在 `a < 0` 上各有唯一实根，零点集在该支非空。

  本批把两个分子多项式作为独立对象机检：

    fivePoly a = 7a³ + 2a + 3            （唯一实根 ≈ −0.6289992896，位在 (−11/16, −5/8)）
    sixPoly  a = 21a⁷ + 7a⁵ + 14a⁴ + 14a³ + 3a + 1（唯一实根 ≈ −0.2654736230，位在 (−9/32, −1/4)）

  手段：HasDerivAt 显式构造导数 → `strictMono_of_hasDerivAt_pos` 给严格单调
  → 唯一性；`intermediate_value_Icc` 给存在性（区间端点为有理数，符号可精确算）。
  全局导数正性用判别式配方：`35a² + 56a + 42 = 35(a + 4/5)² + 98/5`。

  结论：`s_n` 在 `a < 0` 方向的实零点被定位到唯一的有理区间内，此前「只在 a > 0
  成立」的限定由此获得补集侧的机检支撑。
-/
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Topology.Order.IntermediateValue
import Mathlib.Tactic
import MUFPFormalization.KoenigsFifth

namespace MUFPF.KoenigsNegBranch

open Set
open MUFPF.KoenigsFifth
open MUFPF.KoenigsDenom

/-- 五阶分子多项式。 -/
def fivePoly (a : ℝ) : ℝ := 7 * a ^ 3 + 2 * a + 3

/-- 六阶分子多项式。 -/
def sixPoly (a : ℝ) : ℝ := 21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1

/-- `fivePoly` 的导数：`21a² + 2`。 -/
theorem hasDerivAt_fivePoly (x : ℝ) : HasDerivAt fivePoly (21 * x ^ 2 + 2) x := by
  have h1 : HasDerivAt (fun a : ℝ => a ^ 3) (3 * x ^ 2) x := by
    have := (hasDerivAt_id x).pow 3
    simpa [Pi.pow_def, id_eq] using this
  have h2 : HasDerivAt (fun a : ℝ => 7 * a ^ 3) (7 * (3 * x ^ 2)) x := h1.const_mul 7
  have h3 : HasDerivAt (fun a : ℝ => 2 * a) 2 x := by
    have := (hasDerivAt_id x).const_mul 2
    simpa [id_eq] using this
  have h4 := h2.add h3
  have h5 : HasDerivAt (fun a : ℝ => 7 * a ^ 3 + 2 * a + 3) (7 * (3 * x ^ 2) + 2) x := by
    simpa using h4.add_const 3
  unfold fivePoly
  convert h5 using 1; ring

/-- `sixPoly` 的导数：`147a⁶ + 35a⁴ + 56a³ + 42a² + 3`。 -/
theorem hasDerivAt_sixPoly (x : ℝ) :
    HasDerivAt sixPoly (147 * x ^ 6 + 35 * x ^ 4 + 56 * x ^ 3 + 42 * x ^ 2 + 3) x := by
  have p7 : HasDerivAt (fun a : ℝ => a ^ 7) (7 * x ^ 6) x := by
    have := (hasDerivAt_id x).pow 7
    simpa [Pi.pow_def, id_eq] using this
  have p5 : HasDerivAt (fun a : ℝ => a ^ 5) (5 * x ^ 4) x := by
    have := (hasDerivAt_id x).pow 5
    simpa [Pi.pow_def, id_eq] using this
  have p4 : HasDerivAt (fun a : ℝ => a ^ 4) (4 * x ^ 3) x := by
    have := (hasDerivAt_id x).pow 4
    simpa [Pi.pow_def, id_eq] using this
  have p3 : HasDerivAt (fun a : ℝ => a ^ 3) (3 * x ^ 2) x := by
    have := (hasDerivAt_id x).pow 3
    simpa [Pi.pow_def, id_eq] using this
  have t1 : HasDerivAt (fun a : ℝ => 21 * a ^ 7) (21 * (7 * x ^ 6)) x := p7.const_mul 21
  have t2 : HasDerivAt (fun a : ℝ => 7 * a ^ 5) (7 * (5 * x ^ 4)) x := p5.const_mul 7
  have t3 : HasDerivAt (fun a : ℝ => 14 * a ^ 4) (14 * (4 * x ^ 3)) x := p4.const_mul 14
  have t4 : HasDerivAt (fun a : ℝ => 14 * a ^ 3) (14 * (3 * x ^ 2)) x := p3.const_mul 14
  have t5 : HasDerivAt (fun a : ℝ => 3 * a) 3 x := by
    have := (hasDerivAt_id x).const_mul 3
    simpa [id_eq] using this
  have s1 := t1.add t2
  have s2 := s1.add t3
  have s3 := s2.add t4
  have s4 := s3.add t5
  have s5 : HasDerivAt
      (fun a : ℝ => 21 * a ^ 7 + 7 * a ^ 5 + 14 * a ^ 4 + 14 * a ^ 3 + 3 * a + 1)
      (21 * (7 * x ^ 6) + 7 * (5 * x ^ 4) + 14 * (4 * x ^ 3) + 14 * (3 * x ^ 2) + 3) x := by
    simpa using s4.add_const 1
  unfold sixPoly
  convert s5 using 1; ring

/-- `fivePoly` 的导数处处为正。 -/
theorem fivePoly_deriv_pos (a : ℝ) : 0 < 21 * a ^ 2 + 2 := by
  nlinarith [sq_nonneg a]

/-- `sixPoly` 的导数处处为正（关键配方 `35a² + 56a + 42 = 35(a + 4/5)² + 98/5`）。 -/
theorem sixPoly_deriv_pos (a : ℝ) : 0 < 147 * a ^ 6 + 35 * a ^ 4 + 56 * a ^ 3 + 42 * a ^ 2 + 3 := by
  have hq : 0 < 35 * a ^ 2 + 56 * a + 42 := by
    have h : 35 * a ^ 2 + 56 * a + 42 = 35 * (a + 4 / 5) ^ 2 + 98 / 5 := by ring
    nlinarith [sq_nonneg (a + 4 / 5)]
  have h2 : (0 : ℝ) ≤ a ^ 2 * (35 * a ^ 2 + 56 * a + 42) := by
    nlinarith [sq_nonneg a, hq]
  have h6 : (0 : ℝ) ≤ a ^ 6 := by positivity
  have he : 147 * a ^ 6 + a ^ 2 * (35 * a ^ 2 + 56 * a + 42) + 3 =
      147 * a ^ 6 + 35 * a ^ 4 + 56 * a ^ 3 + 42 * a ^ 2 + 3 := by ring
  linarith

/-- `fivePoly` 在 `ℝ` 上严格单调递增。 -/
theorem fivePoly_strictMono : StrictMono fivePoly :=
  strictMono_of_hasDerivAt_pos hasDerivAt_fivePoly fivePoly_deriv_pos

/-- `sixPoly` 在 `ℝ` 上严格单调递增。 -/
theorem sixPoly_strictMono : StrictMono sixPoly :=
  strictMono_of_hasDerivAt_pos hasDerivAt_sixPoly sixPoly_deriv_pos

/-- 区间左端点值：`fivePoly (−11/16) = −2661/4096`。 -/
theorem fivePoly_at_left : fivePoly (-11 / 16) = -2661 / 4096 := by
  unfold fivePoly
  norm_num

/-- 区间右端点值：`fivePoly (−5/8) = 21/512`。 -/
theorem fivePoly_at_right : fivePoly (-5 / 8) = 21 / 512 := by
  unfold fivePoly
  norm_num

/-- 区间左端点值：`sixPoly (−9/32) = −2846891245/34359738368`。 -/
theorem sixPoly_at_left : sixPoly (-9 / 32) = -2846891245 / 34359738368 := by
  unfold sixPoly
  norm_num

/-- 区间右端点值：`sixPoly (−1/4) = 1275/16384`。 -/
theorem sixPoly_at_right : sixPoly (-1 / 4) = 1275 / 16384 := by
  unfold sixPoly
  norm_num

/-- 介值：`fivePoly` 在 `(−11/16, −5/8)` 内取零。 -/
theorem fivePoly_root_exists : ∃ x ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ), fivePoly x = 0 := by
  have hcont : ContinuousOn fivePoly (Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ)) := by
    unfold fivePoly
    fun_prop
  have hmem : (0 : ℝ) ∈ Icc (fivePoly (-11 / 16 : ℝ)) (fivePoly (-5 / 8 : ℝ)) := by
    constructor
    · rw [fivePoly_at_left]; norm_num
    · rw [fivePoly_at_right]; norm_num
  have := intermediate_value_Icc (by norm_num : (-11 / 16 : ℝ) ≤ -5 / 8) hcont hmem
  simp only [mem_image, mem_Icc] at this
  exact this

/-- 介值：`sixPoly` 在 `(−9/32, −1/4)` 内取零。 -/
theorem sixPoly_root_exists : ∃ x ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ), sixPoly x = 0 := by
  have hcont : ContinuousOn sixPoly (Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ)) := by
    unfold sixPoly
    fun_prop
  have hmem : (0 : ℝ) ∈ Icc (sixPoly (-9 / 32 : ℝ)) (sixPoly (-1 / 4 : ℝ)) := by
    constructor
    · rw [sixPoly_at_left]; norm_num
    · rw [sixPoly_at_right]; norm_num
  have := intermediate_value_Icc (by norm_num : (-9 / 32 : ℝ) ≤ -1 / 4) hcont hmem
  simp only [mem_image, mem_Icc] at this
  exact this

/-- `fivePoly` 的根唯一（严格单调的直接推论）。 -/
theorem fivePoly_root_unique {x y : ℝ} (hx : fivePoly x = 0) (hy : fivePoly y = 0) : x = y := by
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · have := fivePoly_strictMono hlt
    rw [hx, hy] at this
    linarith
  · have := fivePoly_strictMono hlt
    rw [hx, hy] at this
    linarith

/-- `sixPoly` 的根唯一。 -/
theorem sixPoly_root_unique {x y : ℝ} (hx : sixPoly x = 0) (hy : sixPoly y = 0) : x = y := by
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · have := sixPoly_strictMono hlt
    rw [hx, hy] at this
    linarith
  · have := sixPoly_strictMono hlt
    rw [hx, hy] at this
    linarith

/-- **零点定位**：`fivePoly` 在 `ℝ` 上恰有一个零点，且落在 `(−11/16, −5/8)`。 -/
theorem fivePoly_root_bracket :
    ∃! x : ℝ, x ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ) ∧ fivePoly x = 0 := by
  obtain ⟨x, hxmem, hx0⟩ := fivePoly_root_exists
  refine ⟨x, ⟨hxmem, hx0⟩, ?_⟩
  rintro y ⟨_, hy0⟩
  exact (fivePoly_root_unique hx0 hy0).symm

/-- **零点定位**：`sixPoly` 恰有一个零点，且落在 `(−9/32, −1/4)`。 -/
theorem sixPoly_root_bracket :
    ∃! x : ℝ, x ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ) ∧ sixPoly x = 0 := by
  obtain ⟨x, hxmem, hx0⟩ := sixPoly_root_exists
  refine ⟨x, ⟨hxmem, hx0⟩, ?_⟩
  rintro y ⟨_, hy0⟩
  exact (sixPoly_root_unique hx0 hy0).symm

/-- `a ≥ 0` 时 `fivePoly a > 0`（零点只在负半轴上）。 -/
theorem fivePoly_pos_of_nonneg {a : ℝ} (ha : 0 ≤ a) : 0 < fivePoly a := by
  have h0 : fivePoly 0 = 3 := by unfold fivePoly; norm_num
  rcases eq_or_lt_of_le ha with h | h
  · rw [← h, h0]; norm_num
  · have hmono := fivePoly_strictMono h
    rw [h0] at hmono
    linarith

/-- `a ≥ 0` 时 `sixPoly a > 0`。 -/
theorem sixPoly_pos_of_nonneg {a : ℝ} (ha : 0 ≤ a) : 0 < sixPoly a := by
  have h0 : sixPoly 0 = 1 := by unfold sixPoly; norm_num
  rcases eq_or_lt_of_le ha with h | h
  · rw [← h, h0]; norm_num
  · have hmono := sixPoly_strictMono h
    rw [h0] at hmono
    linarith

/-- `s₅` 在 `a ≥ 0`、`b ≠ 0`、分母非零时非零（第 333 批 `a > 0` 版的补集延伸）。 -/
theorem s5Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0) (hc : cDen a 5 ≠ 0) :
    s5Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (by unfold cDen; norm_num)
  have hapos : 0 < a := lt_of_le_of_ne ha (Ne.symm ha0)
  have hp : 0 < fivePoly a := fivePoly_pos_of_nonneg ha
  have hnum : 2 * a ^ 3 * b ^ 4 * fivePoly a ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num)
      (pow_ne_zero 3 (ne_of_gt hapos))) (pow_ne_zero 4 hb)) (ne_of_gt hp)
  intro hzero
  rcases (s5Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hnum h
  · exact hc h

/-- `s₆` 在 `a ≥ 0`、`b ≠ 0`、分母非零时非零。 -/
theorem s6Closed_ne_zero_of_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : b ≠ 0) (hc : cDen a 6 ≠ 0) :
    s6Closed a b ≠ 0 := by
  have ha0 : a ≠ 0 := by
    rintro rfl
    exact hc (by unfold cDen; norm_num)
  have hapos : 0 < a := lt_of_le_of_ne ha (Ne.symm ha0)
  have hp : 0 < sixPoly a := sixPoly_pos_of_nonneg ha
  have hnum : -2 * a ^ 3 * b ^ 5 * sixPoly a ≠ 0 := by
    refine mul_ne_zero (mul_ne_zero (mul_ne_zero (by norm_num)
      (pow_ne_zero 3 (ne_of_gt hapos))) (pow_ne_zero 5 hb)) (ne_of_gt hp)
  intro hzero
  rcases (s6Closed_eq_zero_iff a b).mp hzero with h | h
  · exact hnum h
  · exact hc h

/-- 本批结论汇总：两个分子多项式的符号、根区间与正半轴正性。 -/
theorem neg_branch_verdict :
    (fivePoly (-11 / 16) = -2661 / 4096) ∧
    (fivePoly (-5 / 8) = 21 / 512) ∧
    (sixPoly (-9 / 32) = -2846891245 / 34359738368) ∧
    (sixPoly (-1 / 4) = 1275 / 16384) ∧
    (∃ x ∈ Icc (-11 / 16 : ℝ) (-5 / 8 : ℝ), fivePoly x = 0) ∧
    (∃ x ∈ Icc (-9 / 32 : ℝ) (-1 / 4 : ℝ), sixPoly x = 0) := by
  exact ⟨fivePoly_at_left, fivePoly_at_right, sixPoly_at_left, sixPoly_at_right,
    fivePoly_root_exists, sixPoly_root_exists⟩

end MUFPF.KoenigsNegBranch
