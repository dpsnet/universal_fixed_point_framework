/-
  第 340 批：负支零点定位（`KoenigsNegRoot8`）—— `P₈` 在 `(−1, 0)` 上恰有一个零点

  第 339 批判据（**Bernstein 正性**）在 `n = 7` 上成立后，本批把它搬到 `n = 8`。
  判据本身与次数无关，`P₈` 只有两点必须重算：分段点与基系数。

  1. 左段 `[−1, −1/4]`：`dP8` 的 17 个 Bernstein 基系数全正（最小 `(24746870317/4294967296)`）
     ⇒ `P₈` 在 `[−1, −1/4]` 上严格单增。
  2. 右段 `[−1/4, 0]`：`P₈` 的 18 个基系数全正（最小 = `P₈(−1/4) = (9921449475/17179869184)`）
     ⇒ `P₈ > 0` 于 `(−1/4, 0)`，右段无零点。
  3. 端值 `P₈(−1) = −840 < 0 < (9921449475/17179869184) = P₈(−1/4)` ⇒ 根在 `(−1, −1/4)`；配合左段
     严格单增，零点唯一（主定理 `p8Poly_neg_root_unique`）。

  分段点的选择不是任意的：`q340.py` 在 `den ≤ 64` 的全部有理点上做基系数全非负筛选，
     `−1/2` **不可行**（`dP8` 在该段基系数含负项），`−1/4` 是可行点中分母最小的一个。

  判据失效见证同时留下：`p8Poly_not_strictMonoOn`（`P₈(−1/16) > P₈(−1/32)`）——
    §282 的「导数严格正 ⇒ 单调」在 `n = 8` 上同样不成立，新判据不是可选项而是必需项。

  诚实标价：本批只覆盖 `n = 8`；`P₉` 已数值筛选出分段点 `−13/16`（基系数全正），
    机检留第 341 批。`P_n` 通项仍未给。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsEighth

namespace MUFPF.KoenigsNegRoot8

open MUFPF.KoenigsEighth

/-- `P₈` 的形式导数（sympy 求得，15 项）。 -/
noncomputable def dP8 (a : ℝ) : ℝ :=
  7293 * a ^ 16
    + 2475 * a ^ 14
    + 5544 * a ^ 13
    + 8073 * a ^ 12
    + 8460 * a ^ 11
    + 6930 * a ^ 10
    + 2670 * a ^ 9
    + 4779 * a ^ 8
    + 3960 * a ^ 7
    + 2905 * a ^ 6
    + 972 * a ^ 5
    + 445 * a ^ 4
    + 276 * a ^ 3
    + 180 * a ^ 2
    + 10 * a

/-- 单项式求导模板：`d/da (c · aᵏ) = c · k · aᵏ⁻¹`。 -/
theorem hasDerivAt_monomial (c : ℝ) (k : ℕ) (x : ℝ) :
    HasDerivAt (fun a : ℝ => c * a ^ k) (c * k * x ^ (k - 1)) x := by
  have hid : HasDerivAt (fun a : ℝ => a ^ k) ((k : ℝ) * x ^ (k - 1)) x := by
    have h := (hasDerivAt_id x).pow k
    simpa [Pi.pow_def, id_eq, mul_one] using h
  have h := hid.const_mul c
  simpa [mul_assoc] using h

/-- `P₈` 写成 `Pi.add` 嵌套形式（逐点右结合和），供 `HasDerivAt.add` 链对齐。 -/
theorem p8Poly_as_piadd : p8Poly = (fun a : ℝ => 429 * a ^ 17) + ((fun a : ℝ => 165 * a ^ 15) + ((fun a : ℝ => 396 * a ^ 14) + ((fun a : ℝ => 621 * a ^ 13) + ((fun a : ℝ => 705 * a ^ 12) + ((fun a : ℝ => 630 * a ^ 11) + ((fun a : ℝ => 267 * a ^ 10) + ((fun a : ℝ => 531 * a ^ 9) + ((fun a : ℝ => 495 * a ^ 8) + ((fun a : ℝ => 415 * a ^ 7) + ((fun a : ℝ => 162 * a ^ 6) + ((fun a : ℝ => 89 * a ^ 5) + ((fun a : ℝ => 69 * a ^ 4) + ((fun a : ℝ => 60 * a ^ 3) + ((fun a : ℝ => 5 * a ^ 2) + ((fun _ : ℝ => (1 : ℝ))))))))))))))))) := by
  funext a
  simp only [Pi.add_apply]
  unfold p8Poly
  ring

/-- `P₈` 的导数确为 `dP8`（`rw` 到 `Pi.add` 形式后逐项拼接）。 -/
theorem hasDerivAt_p8Poly (x : ℝ) : HasDerivAt p8Poly (dP8 x) x := by
  rw [p8Poly_as_piadd]
  have h1 := hasDerivAt_monomial 429 17 x
  have h2 := hasDerivAt_monomial 165 15 x
  have h3 := hasDerivAt_monomial 396 14 x
  have h4 := hasDerivAt_monomial 621 13 x
  have h5 := hasDerivAt_monomial 705 12 x
  have h6 := hasDerivAt_monomial 630 11 x
  have h7 := hasDerivAt_monomial 267 10 x
  have h8 := hasDerivAt_monomial 531 9 x
  have h9 := hasDerivAt_monomial 495 8 x
  have h10 := hasDerivAt_monomial 415 7 x
  have h11 := hasDerivAt_monomial 162 6 x
  have h12 := hasDerivAt_monomial 89 5 x
  have h13 := hasDerivAt_monomial 69 4 x
  have h14 := hasDerivAt_monomial 60 3 x
  have h15 := hasDerivAt_monomial 5 2 x
  have h16 : HasDerivAt (fun _ : ℝ => (1 : ℝ)) (0 : ℝ) x := hasDerivAt_const x 1
  have h := h1.add (h2.add (h3.add (h4.add (h5.add (h6.add (h7.add (h8.add (h9.add (h10.add (h11.add (h12.add (h13.add (h14.add (h15.add (h16)))))))))))))))
  norm_num at h
  have hd : dP8 x = 7293 * x ^ 16 + (2475 * x ^ 14 + (5544 * x ^ 13 + (8073 * x ^ 12 + (8460 * x ^ 11 + (6930 * x ^ 10 + (2670 * x ^ 9 + (4779 * x ^ 8 + (3960 * x ^ 7 + (2905 * x ^ 6 + (972 * x ^ 5 + (445 * x ^ 4 + (276 * x ^ 3 + (180 * x ^ 2 + (10 * x)))))))))))))) := by
    unfold dP8
    ring
  rw [hd]
  exact h

/-- `deriv P₈ = dP8`。 -/
theorem deriv_p8Poly (x : ℝ) : deriv p8Poly x = dP8 x :=
  (hasDerivAt_p8Poly x).deriv

/-- `P₈` 连续（多项式）。 -/
theorem continuous_p8Poly : Continuous p8Poly := by
  unfold p8Poly
  fun_prop

/-! ## 左段 `[−1, −1/4]`：`dP8` 的 Bernstein 展开与非负性 -/

/-- `dP8 (−1 + 3t/4)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（17 项基系数）。 -/
theorem dP8_bern_left (t : ℝ) : dP8 (-1 + 3 * t / 4) = 11188 * (1 * (1 - t) ^ 16) +
      64456 * (t * (1 - t) ^ 15) +
      (1664025/8) * (t ^ 2 * (1 - t) ^ 14) +
      (3866029/8) * (t ^ 3 * (1 - t) ^ 13) +
      (27462583/32) * (t ^ 4 * (1 - t) ^ 12) +
      (304732155/256) * (t ^ 5 * (1 - t) ^ 11) +
      (2691305387/2048) * (t ^ 6 * (1 - t) ^ 10) +
      (1204875547/1024) * (t ^ 7 * (1 - t) ^ 9) +
      (56823511329/65536) * (t ^ 8 * (1 - t) ^ 8) +
      (34664902999/65536) * (t ^ 9 * (1 - t) ^ 7) +
      (278464145923/1048576) * (t ^ 10 * (1 - t) ^ 6) +
      (112894472847/1048576) * (t ^ 11 * (1 - t) ^ 5) +
      (286136927227/8388608) * (t ^ 12 * (1 - t) ^ 4) +
      (269779815661/33554432) * (t ^ 13 * (1 - t) ^ 3) +
      (351256455075/268435456) * (t ^ 14 * (1 - t) ^ 2) +
      (17355653705/134217728) * (t ^ 15 * (1 - t)) +
      (24746870317/4294967296) * (t ^ 16 * 1) := by
  unfold dP8
  ring

/-- `dP8 ≥ 0` 于 `[−1, −1/4]`（`x = −1 + 3t/4`，`t ∈ [0,1]`）。 -/
theorem dP8_nonneg_left {x : ℝ} (hx : x ∈ Set.Icc (-1 : ℝ) (-1 / 4)) : 0 ≤ dP8 x := by
  have h1 : (-1 : ℝ) ≤ x := hx.1
  have h2 : x ≤ -1 / 4 := hx.2
  have ht0 : (0 : ℝ) ≤ 4 * (x + 1) / 3 := by linarith
  have ht1 : 4 * (x + 1) / 3 ≤ 1 := by linarith
  have hrepr := dP8_bern_left (4 * (x + 1) / 3)
  have harg : -1 + 3 * (4 * (x + 1) / 3) / 4 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) ≤ 1 - 4 * (x + 1) / 3 := by linarith
  repeat' apply add_nonneg
  all_goals positivity

/-- `dP8 > 0` 于开区间 `(−1, −1/4)`（`t ∈ (0,1)` 且首项 `dP8(−1) = 11188 > 0`）。 -/
theorem dP8_pos_left {x : ℝ} (hx : x ∈ Set.Ioo (-1 : ℝ) (-1 / 4)) : 0 < dP8 x := by
  have h1 : (-1 : ℝ) < x := hx.1
  have h2 : x < -1 / 4 := hx.2
  have ht0 : (0 : ℝ) < 4 * (x + 1) / 3 := by linarith
  have ht1 : 4 * (x + 1) / 3 < 1 := by linarith
  have hrepr := dP8_bern_left (4 * (x + 1) / 3)
  have harg : -1 + 3 * (4 * (x + 1) / 3) / 4 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - 4 * (x + 1) / 3 := by linarith
  positivity

/-- `P₈` 在 `[−1, −1/4]` 上严格单增。 -/
theorem p8Poly_strictMonoOn_left : StrictMonoOn p8Poly (Set.Icc (-1 : ℝ) (-1 / 4)) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc _ _) ?_ ?_
  · exact continuous_p8Poly.continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [deriv_p8Poly]
    exact dP8_pos_left hx

/-! ## 右段 `[−1/4, 0]`：`P₈` 的 Bernstein 展开与严格正性 -/

/-- `P₈ (−1/4 + t/4)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（18 项基系数）。 -/
theorem p8Poly_bern_right (t : ℝ) : p8Poly (-1 / 4 + t / 4) = (9921449475/17179869184) * (1 * (1 - t) ^ 17) +
      (6044109731/536870912) * (t * (1 - t) ^ 16) +
      (107418451339/1073741824) * (t ^ 2 * (1 - t) ^ 15) +
      (36434475415/67108864) * (t ^ 3 * (1 - t) ^ 14) +
      (135987166279/67108864) * (t ^ 4 * (1 - t) ^ 13) +
      (92951572001/16777216) * (t ^ 5 * (1 - t) ^ 12) +
      (24160217919/2097152) * (t ^ 6 * (1 - t) ^ 11) +
      (19551103595/1048576) * (t ^ 7 * (1 - t) ^ 10) +
      (6242943961/262144) * (t ^ 8 * (1 - t) ^ 9) +
      (1584182775/65536) * (t ^ 9 * (1 - t) ^ 8) +
      (319811737/16384) * (t ^ 10 * (1 - t) ^ 7) +
      (25561769/2048) * (t ^ 11 * (1 - t) ^ 6) +
      (6398251/1024) * (t ^ 12 * (1 - t) ^ 5) +
      (614389/256) * (t ^ 13 * (1 - t) ^ 4) +
      (2735/4) * (t ^ 14 * (1 - t) ^ 3) +
      (2181/16) * (t ^ 15 * (1 - t) ^ 2) +
      17 * (t ^ 16 * (1 - t)) +
      1 * (t ^ 17 * 1) := by
  unfold p8Poly
  ring

/-- `P₈ > 0` 于 `(−1/4, 0)`（基系数最小即 `P₈(−1/4)`）。 -/
theorem p8Poly_pos_right {x : ℝ} (hx : x ∈ Set.Ioo (-1 / 4 : ℝ) 0) : 0 < p8Poly x := by
  have h1 : (-1 / 4 : ℝ) < x := hx.1
  have h2 : x < 0 := hx.2
  have ht0 : (0 : ℝ) < 4 * x + 1 := by linarith
  have ht1 : 4 * x + 1 < 1 := by linarith
  have hrepr := p8Poly_bern_right (4 * x + 1)
  have harg : -1 / 4 + (4 * x + 1) / 4 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - (4 * x + 1) := by linarith
  positivity

/-! ## 端点值与主定理 -/

/-- `P₈(−1) = −840`。 -/
theorem p8Poly_at_neg_one : p8Poly (-1) = -840 := by
  unfold p8Poly
  norm_num

/-- `P₈(−1/4) = (9921449475/17179869184)`。 -/
theorem p8Poly_at_split : p8Poly (-1 / 4) = (9921449475/17179869184) := by
  unfold p8Poly
  norm_num

/-- `P₈(0) = 1`。 -/
theorem p8Poly_at_zero : p8Poly 0 = 1 := by
  unfold p8Poly
  norm_num

/-- `P₈` 在 `(−1, 0)` 上至少一个零点（端点 `−840` 与 `1`，中间值定理）。 -/
theorem p8Poly_neg_root_exists : ∃ x ∈ Set.Ioo (-1 : ℝ) 0, p8Poly x = 0 := by
  have hle : (-1 : ℝ) ≤ 0 := by norm_num
  have hcont : ContinuousOn p8Poly (Set.Icc (-1 : ℝ) 0) := continuous_p8Poly.continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p8Poly (-1)) (p8Poly 0) := by
    rw [p8Poly_at_neg_one, p8Poly_at_zero]
    norm_num
  have himg := intermediate_value_Icc hle hcont hmem
  obtain ⟨x, hxIcc, hx0⟩ := himg
  have hx1 : (-1 : ℝ) < x := by
    refine lt_of_le_of_ne hxIcc.1 ?_
    intro heq
    have h2 : p8Poly (-1) = 0 := heq ▸ hx0
    rw [p8Poly_at_neg_one] at h2
    norm_num at h2
  have hx2 : x < 0 := by
    refine lt_of_le_of_ne hxIcc.2 ?_
    intro heq
    have h2 : p8Poly 0 = 0 := heq.symm ▸ hx0
    rw [p8Poly_at_zero] at h2
    norm_num at h2
  exact ⟨x, ⟨hx1, hx2⟩, hx0⟩

/-- **主定理**：`P₈` 在 `(−1, 0)` 上恰有一个零点。 -/
theorem p8Poly_neg_root_unique : ∃! x ∈ Set.Ioo (-1 : ℝ) 0, p8Poly x = 0 := by
  obtain ⟨x0, hx0mem, hx0val⟩ := p8Poly_neg_root_exists
  refine ⟨x0, ⟨hx0mem, hx0val⟩, ?_⟩
  intro y hy
  obtain ⟨hymem, hyval⟩ := hy
  have hle_of : x0 ≤ -1 / 4 := by
    by_contra hc
    push Not at hc
    have hIoo : x0 ∈ Set.Ioo (-1 / 4 : ℝ) 0 := ⟨hc, hx0mem.2⟩
    have hpos : 0 < p8Poly x0 := p8Poly_pos_right hIoo
    rw [hx0val] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hle_y : y ≤ -1 / 4 := by
    by_contra hc
    push Not at hc
    have hIoo : y ∈ Set.Ioo (-1 / 4 : ℝ) 0 := ⟨hc, hymem.2⟩
    have hpos : 0 < p8Poly y := p8Poly_pos_right hIoo
    rw [hyval] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hs := p8Poly_strictMonoOn_left
  have hx0s : x0 ∈ Set.Icc (-1 : ℝ) (-1 / 4) := ⟨le_of_lt hx0mem.1, hle_of⟩
  have hys : y ∈ Set.Icc (-1 : ℝ) (-1 / 4) := ⟨le_of_lt hymem.1, hle_y⟩
  have hval : p8Poly x0 = p8Poly y := by rw [hx0val, hyval]
  rcases lt_trichotomy x0 y with hlt | heq | hgt
  · have hmono : p8Poly x0 < p8Poly y := hs hx0s hys hlt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)
  · exact heq.symm
  · have hmono : p8Poly y < p8Poly x0 := hs hys hx0s hgt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)

/-! ## 判据失效的机检见证 -/

/-- `P₈` 在 `(−1, 0)` 上**不**严格单增：`P₈((-1 / 16)) > P₈((-1 / 32))`，
故「导数正 ⇒ 单调」的旧判据在 `n = 8` 上同样不可用。 -/
theorem p8Poly_not_strictMonoOn : ¬ StrictMonoOn p8Poly (Set.Ioo (-1 : ℝ) 0) := by
  intro h
  have hm1 : ((-1 / 16) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hm2 : ((-1 / 32) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hlt : ((-1 / 16) : ℝ) < (-1 / 32) := by norm_num
  have hmono : p8Poly ((-1 / 16)) < p8Poly ((-1 / 32)) := h hm1 hm2 hlt
  have hdrop : p8Poly ((-1 / 32)) < p8Poly ((-1 / 16)) := by
    unfold p8Poly
    norm_num
  linarith

end MUFPF.KoenigsNegRoot8
