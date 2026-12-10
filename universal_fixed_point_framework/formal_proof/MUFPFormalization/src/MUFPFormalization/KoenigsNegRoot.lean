/-
  第 339 批：负支零点定位（`KoenigsNegRoot`）—— Bernstein 正性判据取代导数配方法

  §282 起挂着的「`n ≥ 7` 负支根位置」在本批首次机检：`P₇` 在开区间 `(−1, 0)` 上
  **恰有一个零点**（既证存在，也证唯一）。

  两条被判据否证的旧路线（本批实测后弃用）：
  1. §282 的「导数严格正 ⇒ 严格单调 ⇒ 端点异号 ⇒ `∃!`」——`dP7` 在 `(−1, 0)` 内变号
     （`dP7 (−1) = 361`，`dP7 (−1/10) ≈ −0.596`），故 `P₇` 在 `(−1, 0)` 上乃至
     `[−1, −1/10]` 上都不单调。该判据在 `n ≥ 7` 上整体失效，不能照搬。
  2. 「`Q(t) = P(−t) = A(t) − t B(t)`，`A/B − t` 单调」——`D₁ = B² − (A′B − AB′)` 的
     幂系数含 3 个负项（`n = 7`）／9 个（`n = 8`）／14 个（`n = 9`），系数级判据不成立。

  本批采用的判据（**Bernstein 正性**，对任意 `n`、任意子区间通用）：
  在 `u ∈ [0, 1]` 上把多项式改写为 `Σᵢ bᵢ · C(d,i) · uⁱ · (1 − u)ᵈⁱ`；若全部基系数
  `bᵢ ≥ 0`，则该多项式在区间非负。两项机检：

  * `dP7 ≥ 0` 于 `[−1, −1/2]`——11 个基系数全正，最小 `(267/1024)` ⇒ `P₇` 严格单增；
  * `P₇ > 0` 于 `[−1/2, 0]`——12 个基系数全正，最小 `1` ⇒ 右半段无零点。

  配合 `P₇(−1) = −30 < 0 < 2295/2048 = P₇(−1/2)`，零点唯一。

  诚实标价：本批只机检 `n = 7`；`P₈`、`P₉` 的同型基系数已数值验证（全正），
  机检留给后续批次。判据本身已写成通用形状，可跨 `n` 复用。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsSeventh

namespace MUFPF.KoenigsNegRoot

open MUFPF.KoenigsSeventh

/-- `P₇` 的形式导数（sympy 求得，九项加一个线性项）。 -/
noncomputable def dP7 (a : ℝ) : ℝ :=
  363 * a ^ 10 + 108 * a ^ 8 + 216 * a ^ 7 + 259 * a ^ 6 + 180 * a ^ 5
    + 40 * a ^ 4 + 48 * a ^ 3 + 45 * a ^ 2 + 10 * a

/-- 单项式求导模板：`d/da (c · aᵏ) = c · k · aᵏ⁻¹`。 -/
theorem hasDerivAt_monomial (c : ℝ) (k : ℕ) (x : ℝ) :
    HasDerivAt (fun a : ℝ => c * a ^ k) (c * k * x ^ (k - 1)) x := by
  have hid : HasDerivAt (fun a : ℝ => a ^ k) ((k : ℝ) * x ^ (k - 1)) x := by
    have h := (hasDerivAt_id x).pow k
    simpa [Pi.pow_def, id_eq, mul_one] using h
  have h := hid.const_mul c
  simpa [mul_assoc] using h

/-- `P₇` 写成 `Pi.add` 嵌套形式（逐点右结合和），供 `HasDerivAt.add` 链对齐。 -/
theorem p7Poly_as_piadd : p7Poly = (fun a : ℝ => 33 * a ^ 11) + ((fun a : ℝ => 12 * a ^ 9) + ((fun a : ℝ => 27 * a ^ 8) + ((fun a : ℝ => 37 * a ^ 7) + ((fun a : ℝ => 30 * a ^ 6) + ((fun a : ℝ => 8 * a ^ 5) + ((fun a : ℝ => 12 * a ^ 4) + ((fun a : ℝ => 15 * a ^ 3) + ((fun a : ℝ => 5 * a ^ 2) + ((fun _ : ℝ => (1 : ℝ))))))))))) := by
  funext a
  simp only [Pi.add_apply]
  unfold p7Poly
  ring

/-- `P₇` 的导数确为 `dP7`（`rw` 到 `Pi.add` 形式后逐项拼接）。 -/
theorem hasDerivAt_p7Poly (x : ℝ) : HasDerivAt p7Poly (dP7 x) x := by
  rw [p7Poly_as_piadd]
  have h1 := hasDerivAt_monomial 33 11 x
  have h2 := hasDerivAt_monomial 12 9 x
  have h3 := hasDerivAt_monomial 27 8 x
  have h4 := hasDerivAt_monomial 37 7 x
  have h5 := hasDerivAt_monomial 30 6 x
  have h6 := hasDerivAt_monomial 8 5 x
  have h7 := hasDerivAt_monomial 12 4 x
  have h8 := hasDerivAt_monomial 15 3 x
  have h9 := hasDerivAt_monomial 5 2 x
  have h10 : HasDerivAt (fun _ : ℝ => (1 : ℝ)) (0 : ℝ) x := hasDerivAt_const x 1
  have h := h1.add (h2.add (h3.add (h4.add (h5.add (h6.add (h7.add (h8.add (h9.add h10))))))))
  norm_num at h
  have hd : dP7 x = 363 * x ^ 10 + (108 * x ^ 8 + (216 * x ^ 7 + (259 * x ^ 6 + (180 * x ^ 5 + (40 * x ^ 4 + (48 * x ^ 3 + (45 * x ^ 2 + (10 * x)))))))) := by
    unfold dP7
    ring
  rw [hd]
  exact h

/-- `deriv P₇ = dP7`。 -/
theorem deriv_p7Poly (x : ℝ) : deriv p7Poly x = dP7 x :=
  (hasDerivAt_p7Poly x).deriv

/-- `P₇` 连续（多项式）。 -/
theorem continuous_p7Poly : Continuous p7Poly := by
  unfold p7Poly
  fun_prop

/-! ## 左段 `[−1, −1/2]`：`dP7` 的 Bernstein 展开与非负性 -/

/-- `dP7 (−1 + t/2)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（10 次，11 项基系数）。 -/
theorem dP7_bern_left (t : ℝ) : dP7 (-1 + t / 2) = 361 * (1 * (1 - t) ^ 10) +
      1744 * (t * (1 - t) ^ 9) +
      (14853/4) * (t ^ 2 * (1 - t) ^ 8) +
      (9099/2) * (t ^ 3 * (1 - t) ^ 7) +
      (56239/16) * (t ^ 4 * (1 - t) ^ 6) +
      (28341/16) * (t ^ 5 * (1 - t) ^ 5) +
      (37777/64) * (t ^ 6 * (1 - t) ^ 4) +
      (2157/16) * (t ^ 7 * (1 - t) ^ 3) +
      (6051/256) * (t ^ 8 * (1 - t) ^ 2) +
      (863/256) * (t ^ 9 * (1 - t)) +
      (267/1024) * (t ^ 10 * 1) := by
  unfold dP7
  ring

/-- `dP7 ≥ 0` 于 `[−1, −1/2]`（`x = −1 + t/2`，`t ∈ [0,1]`）。 -/
theorem dP7_nonneg_left {x : ℝ} (hx : x ∈ Set.Icc (-1 : ℝ) (-1 / 2)) : 0 ≤ dP7 x := by
  have h1 : (-1 : ℝ) ≤ x := hx.1
  have h2 : x ≤ -1 / 2 := hx.2
  have ht0 : (0 : ℝ) ≤ 2 * (x + 1) := by linarith
  have ht1 : 2 * (x + 1) ≤ 1 := by linarith
  have hrepr := dP7_bern_left (2 * (x + 1))
  have harg : -1 + 2 * (x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) ≤ 1 - 2 * (x + 1) := by linarith
  repeat' apply add_nonneg
  all_goals positivity

/-- `dP7 > 0` 于开区间 `(−1, −1/2)`（`t ∈ (0,1)` 时基系数全正且第一项严格正）。 -/
theorem dP7_pos_left {x : ℝ} (hx : x ∈ Set.Ioo (-1 : ℝ) (-1 / 2)) : 0 < dP7 x := by
  have h1 : (-1 : ℝ) < x := hx.1
  have h2 : x < -1 / 2 := hx.2
  have ht0 : (0 : ℝ) < 2 * (x + 1) := by linarith
  have ht1 : 2 * (x + 1) < 1 := by linarith
  have hrepr := dP7_bern_left (2 * (x + 1))
  have harg : -1 + 2 * (x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - 2 * (x + 1) := by linarith
  positivity

/-- `P₇` 在 `[−1, −1/2]` 上严格单增。 -/
theorem p7Poly_strictMonoOn_left : StrictMonoOn p7Poly (Set.Icc (-1 : ℝ) (-1 / 2)) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc _ _) ?_ ?_
  · exact continuous_p7Poly.continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [deriv_p7Poly]
    exact dP7_pos_left hx

/-! ## 右段 `[−1/2, 0]`：`P₇` 的 Bernstein 展开与严格正性 -/

/-- `P₇ (−1/2 + t/2)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（11 次，12 项基系数）。 -/
theorem p7Poly_bern_right (t : ℝ) : p7Poly (-1 / 2 + t / 2) = (2295/2048) * (1 * (1 - t) ^ 11) +
      (3189/256) * (t * (1 - t) ^ 10) +
      (16063/256) * (t ^ 2 * (1 - t) ^ 9) +
      (48611/256) * (t ^ 3 * (1 - t) ^ 8) +
      (48743/128) * (t ^ 4 * (1 - t) ^ 7) +
      (16935/32) * (t ^ 5 * (1 - t) ^ 6) +
      (1039/2) * (t ^ 6 * (1 - t) ^ 5) +
      (1443/4) * (t ^ 7 * (1 - t) ^ 4) +
      (1395/8) * (t ^ 8 * (1 - t) ^ 3) +
      (225/4) * (t ^ 9 * (1 - t) ^ 2) +
      11 * (t ^ 10 * (1 - t)) +
      1 * (t ^ 11 * 1) := by
  unfold p7Poly
  ring

/-- `P₇ > 0` 于 `(−1/2, 0)`（`x = −1/2 + t/2`，`t ∈ (0,1)`；基系数最小为 `1`）。 -/
theorem p7Poly_pos_right {x : ℝ} (hx : x ∈ Set.Ioo (-1 / 2 : ℝ) 0) : 0 < p7Poly x := by
  have h1 : (-1 / 2 : ℝ) < x := hx.1
  have h2 : x < 0 := hx.2
  have ht0 : (0 : ℝ) < 2 * x + 1 := by linarith
  have ht1 : 2 * x + 1 < 1 := by linarith
  have hrepr := p7Poly_bern_right (2 * x + 1)
  have harg : -1 / 2 + (2 * x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - (2 * x + 1) := by linarith
  positivity

/-! ## 端点值与主定理 -/

/-- `P₇(−1) = −30`。 -/
theorem p7Poly_at_neg_one : p7Poly (-1) = -30 := by
  unfold p7Poly
  norm_num

/-- `P₇(−1/2) = 2295/2048`。 -/
theorem p7Poly_at_neg_half : p7Poly (-1 / 2) = 2295 / 2048 := by
  unfold p7Poly
  norm_num

/-- `P₇(0) = 1`。 -/
theorem p7Poly_at_zero : p7Poly 0 = 1 := by
  unfold p7Poly
  norm_num

/-- `P₇` 在 `(−1, 0)` 上至少一个零点（端点为 `−30` 与 `1`，中间值定理）。 -/
theorem p7Poly_neg_root_exists : ∃ x ∈ Set.Ioo (-1 : ℝ) 0, p7Poly x = 0 := by
  have hle : (-1 : ℝ) ≤ 0 := by norm_num
  have hcont : ContinuousOn p7Poly (Set.Icc (-1 : ℝ) 0) := continuous_p7Poly.continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p7Poly (-1)) (p7Poly 0) := by
    rw [p7Poly_at_neg_one, p7Poly_at_zero]
    norm_num
  have himg := intermediate_value_Icc hle hcont hmem
  obtain ⟨x, hxIcc, hx0⟩ := himg
  have hx1 : (-1 : ℝ) < x := by
    refine lt_of_le_of_ne hxIcc.1 ?_
    intro heq
    have h2 : p7Poly (-1) = 0 := heq ▸ hx0
    rw [p7Poly_at_neg_one] at h2
    norm_num at h2
  have hx2 : x < 0 := by
    refine lt_of_le_of_ne hxIcc.2 ?_
    intro heq
    have h2 : p7Poly 0 = 0 := heq.symm ▸ hx0
    rw [p7Poly_at_zero] at h2
    norm_num at h2
  exact ⟨x, ⟨hx1, hx2⟩, hx0⟩

/-- **主定理**：`P₇` 在 `(−1, 0)` 上恰有一个零点。 -/
theorem p7Poly_neg_root_unique : ∃! x ∈ Set.Ioo (-1 : ℝ) 0, p7Poly x = 0 := by
  obtain ⟨x0, hx0mem, hx0val⟩ := p7Poly_neg_root_exists
  refine ⟨x0, ⟨hx0mem, hx0val⟩, ?_⟩
  intro y hy
  obtain ⟨hymem, hyval⟩ := hy
  have hle_of : x0 ≤ -1 / 2 := by
    by_contra hc
    push Not at hc
    have hIoo : x0 ∈ Set.Ioo (-1 / 2 : ℝ) 0 := ⟨hc, hx0mem.2⟩
    have hpos : 0 < p7Poly x0 := p7Poly_pos_right hIoo
    rw [hx0val] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hle_y : y ≤ -1 / 2 := by
    by_contra hc
    push Not at hc
    have hIoo : y ∈ Set.Ioo (-1 / 2 : ℝ) 0 := ⟨hc, hymem.2⟩
    have hpos : 0 < p7Poly y := p7Poly_pos_right hIoo
    rw [hyval] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hs := p7Poly_strictMonoOn_left
  have hx0s : x0 ∈ Set.Icc (-1 : ℝ) (-1 / 2) := ⟨le_of_lt hx0mem.1, hle_of⟩
  have hys : y ∈ Set.Icc (-1 : ℝ) (-1 / 2) := ⟨le_of_lt hymem.1, hle_y⟩
  have hval : p7Poly x0 = p7Poly y := by rw [hx0val, hyval]
  rcases lt_trichotomy x0 y with hlt | heq | hgt
  · have hmono : p7Poly x0 < p7Poly y := hs hx0s hys hlt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)
  · exact heq.symm
  · have hmono : p7Poly y < p7Poly x0 := hs hys hx0s hgt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)

/-! ## 判据失效的机检见证 -/

/-- `P₇` 在 `(−1, 0)` 上**不**严格单增：`P₇(−1/2) > P₇(−1/10)`，故 §282 的
「导数正 ⇒ 单调」判据在 `n = 7` 上不可直接沿用。 -/
theorem p7Poly_not_strictMonoOn : ¬ StrictMonoOn p7Poly (Set.Ioo (-1 : ℝ) 0) := by
  intro h
  have hm1 : (-1 / 2 : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hm2 : (-1 / 10 : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hlt : (-1 / 2 : ℝ) < -1 / 10 := by norm_num
  have hmono : p7Poly (-1 / 2) < p7Poly (-1 / 10) := h hm1 hm2 hlt
  have hdrop : p7Poly (-1 / 10) < p7Poly (-1 / 2) := by
    unfold p7Poly
    norm_num
  linarith

end MUFPF.KoenigsNegRoot
