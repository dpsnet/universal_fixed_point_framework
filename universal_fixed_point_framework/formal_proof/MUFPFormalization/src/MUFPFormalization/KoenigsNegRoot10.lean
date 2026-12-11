/-
  第 343 批：负支零点定位（`KoenigsNegRoot10`）—— `P10` 在 `(−1, 0)` 上恰有一个零点

  Bernstein 判据的第四档移植（`n = 7/8/9` 见 §287/§288/§289）。前一批刚把 `P10` 的闭式算出来
  （§290，29 次 29 项），本批给它的负支唯一性 —— 至此 `n = 7..10` 四档全部机检。

  1. 左段 `[−1, −1/2]`：`dP10` 的 29 个 Bernstein 基系数全正（最小 `(585167823/268435456) ≈ 2.1799`）
     ⇒ `P10` 在 `[−1, −1/2]` 上严格单增；
  2. 右段 `[−1/2, 0]`：`P10` 的 30 个基系数全正（最小 `(1011978765/536870912) ≈ 1.8850`）
     ⇒ `P10 > 0` 于 `(−1/2, 0)`；
  3. 端点 `P10(−1) = −7560 < 0 < (1011978765/536870912) ≈ 1.884957 = P10(−1/2)` ⇒ 根在 `(−1, −1/2)`，配合左段严格单增唯一。

  **分段点的结构性读数（本批最该记的东西）**：上一批（§289）从 `n = 7/8/9` 的三档实测归纳出
  「分段点随阶向 `−1` 移动」（`−1/2 → −1/4 → −13/16`），并推测 `n = 10` 会更贴 `−1`、甚至
  `den ≤ 16` 无可行点。**实测证伪这条外推**：`q343.py` 在 `den ≤ 64` 上扫出 **105 个**可行分段点，
  其中 `−1/2`（分母 2）不仅可行，左段余量还有 `≈ 2.18`（`P₈` 是 `5.76`、`P₉` 是 `0.26`）。
  所以「分段点向 `−1` 移动」不是随 `n` 的单调趋势，而是「`dP_n` 在该段上基系数的最小值是否够正」的
  局部事实 —— `P₉` 在 `den ≤ 8` 一个可行点都没有、`P10` 在 `den = 2` 就可行，两档相邻却完全相反。
  **结论：分段点只能逐阶脚本重算，任何跨阶外推都不可信（这条已被自己的预言打脸一次）。**

  判据失效见证：`P10((-1 / 2)) > P10((-1 / 4))` ⇒ `P10` 在 `(−1,0)` 上非单调，
    「导数严格正 ⇒ 单调」的旧判据在 `n = 10` 上同样不可用。

  诚实标价：本批只覆盖 `n = 10`；`P_n` 通项仍未给；`n = 11` 的分子与 `cDen 11` 未算；
    区间外（`a < −1`）的零点唯一性未机检；复域未覆盖；`b ≠ 0` 仍是硬前提。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsTenth

namespace MUFPF.KoenigsNegRoot10

open MUFPF.KoenigsTenth

/-- `P10` 的形式导数（sympy 求得，28 项）。 -/
noncomputable def dP10 (a : ℝ) : ℝ :=
  70499 * a ^ 28
    + 27027 * a ^ 26
    + 66924 * a ^ 25
    + 114400 * a ^ 24
    + 157872 * a ^ 23
    + 200882 * a ^ 22
    + 207636 * a ^ 21
    + 212751 * a ^ 20
    + 196020 * a ^ 19
    + 276089 * a ^ 18
    + 286110 * a ^ 17
    + 284053 * a ^ 16
    + 226688 * a ^ 15
    + 189420 * a ^ 14
    + 148148 * a ^ 13
    + 130026 * a ^ 12
    + 113304 * a ^ 11
    + 86889 * a ^ 10
    + 50660 * a ^ 9
    + 31923 * a ^ 8
    + 15232 * a ^ 7
    + 11620 * a ^ 6
    + 7320 * a ^ 5
    + 2785 * a ^ 4
    + 896 * a ^ 3
    + 231 * a ^ 2
    + 90 * a
    + (17 : ℝ)

/-- 单项式求导模板：`d/da (c · aᵏ) = c · k · aᵏ⁻¹`。 -/
theorem hasDerivAt_monomial (c : ℝ) (k : ℕ) (x : ℝ) :
    HasDerivAt (fun a : ℝ => c * a ^ k) (c * k * x ^ (k - 1)) x := by
  have hid : HasDerivAt (fun a : ℝ => a ^ k) ((k : ℝ) * x ^ (k - 1)) x := by
    have h := (hasDerivAt_id x).pow k
    simpa [Pi.pow_def, id_eq, mul_one] using h
  have h := hid.const_mul c
  simpa [mul_assoc] using h

/-- `P10` 写成 `Pi.add` 嵌套形式（逐点右结合和），供 `HasDerivAt.add` 链对齐。 -/
theorem p10Poly_as_piadd : p10Poly = (fun a : ℝ => (2431 * a ^ 29)) + ((fun a : ℝ => (1001 * a ^ 27)) + ((fun a : ℝ => (2574 * a ^ 26)) + ((fun a : ℝ => (4576 * a ^ 25)) + ((fun a : ℝ => (6578 * a ^ 24)) + ((fun a : ℝ => (8734 * a ^ 23)) + ((fun a : ℝ => (9438 * a ^ 22)) + ((fun a : ℝ => (10131 * a ^ 21)) + ((fun a : ℝ => (9801 * a ^ 20)) + ((fun a : ℝ => (14531 * a ^ 19)) + ((fun a : ℝ => (15895 * a ^ 18)) + ((fun a : ℝ => (16709 * a ^ 17)) + ((fun a : ℝ => (14168 * a ^ 16)) + ((fun a : ℝ => (12628 * a ^ 15)) + ((fun a : ℝ => (10582 * a ^ 14)) + ((fun a : ℝ => (10002 * a ^ 13)) + ((fun a : ℝ => (9442 * a ^ 12)) + ((fun a : ℝ => (7899 * a ^ 11)) + ((fun a : ℝ => (5066 * a ^ 10)) + ((fun a : ℝ => (3547 * a ^ 9)) + ((fun a : ℝ => (1904 * a ^ 8)) + ((fun a : ℝ => (1660 * a ^ 7)) + ((fun a : ℝ => (1220 * a ^ 6)) + ((fun a : ℝ => (557 * a ^ 5)) + ((fun a : ℝ => (224 * a ^ 4)) + ((fun a : ℝ => (77 * a ^ 3)) + ((fun a : ℝ => (45 * a ^ 2)) + ((fun a : ℝ => (17 * a)) + ((fun _ : ℝ => (3 : ℝ)))))))))))))))))))))))))))))) := by
  funext a
  simp only [Pi.add_apply]
  unfold p10Poly
  ring

/-- `P10` 的导数确为 `dP10`（`rw` 到 `Pi.add` 形式后逐项拼接）。 -/
theorem hasDerivAt_p10Poly (x : ℝ) : HasDerivAt p10Poly (dP10 x) x := by
  rw [p10Poly_as_piadd]
  have h1 := hasDerivAt_monomial 2431 29 x
  have h2 := hasDerivAt_monomial 1001 27 x
  have h3 := hasDerivAt_monomial 2574 26 x
  have h4 := hasDerivAt_monomial 4576 25 x
  have h5 := hasDerivAt_monomial 6578 24 x
  have h6 := hasDerivAt_monomial 8734 23 x
  have h7 := hasDerivAt_monomial 9438 22 x
  have h8 := hasDerivAt_monomial 10131 21 x
  have h9 := hasDerivAt_monomial 9801 20 x
  have h10 := hasDerivAt_monomial 14531 19 x
  have h11 := hasDerivAt_monomial 15895 18 x
  have h12 := hasDerivAt_monomial 16709 17 x
  have h13 := hasDerivAt_monomial 14168 16 x
  have h14 := hasDerivAt_monomial 12628 15 x
  have h15 := hasDerivAt_monomial 10582 14 x
  have h16 := hasDerivAt_monomial 10002 13 x
  have h17 := hasDerivAt_monomial 9442 12 x
  have h18 := hasDerivAt_monomial 7899 11 x
  have h19 := hasDerivAt_monomial 5066 10 x
  have h20 := hasDerivAt_monomial 3547 9 x
  have h21 := hasDerivAt_monomial 1904 8 x
  have h22 := hasDerivAt_monomial 1660 7 x
  have h23 := hasDerivAt_monomial 1220 6 x
  have h24 := hasDerivAt_monomial 557 5 x
  have h25 := hasDerivAt_monomial 224 4 x
  have h26 := hasDerivAt_monomial 77 3 x
  have h27 := hasDerivAt_monomial 45 2 x
  have h28 := hasDerivAt_monomial 17 1 x
  have h29 : HasDerivAt (fun _ : ℝ => (3 : ℝ)) (0 : ℝ) x := hasDerivAt_const x 3
  have h := h1.add (h2.add (h3.add (h4.add (h5.add (h6.add (h7.add (h8.add (h9.add (h10.add (h11.add (h12.add (h13.add (h14.add (h15.add (h16.add (h17.add (h18.add (h19.add (h20.add (h21.add (h22.add (h23.add (h24.add (h25.add (h26.add (h27.add (h28.add (h29))))))))))))))))))))))))))))
  norm_num at h
  have hd : dP10 x = (70499 * x ^ 28) + ((27027 * x ^ 26) + ((66924 * x ^ 25) + ((114400 * x ^ 24) + ((157872 * x ^ 23) + ((200882 * x ^ 22) + ((207636 * x ^ 21) + ((212751 * x ^ 20) + ((196020 * x ^ 19) + ((276089 * x ^ 18) + ((286110 * x ^ 17) + ((284053 * x ^ 16) + ((226688 * x ^ 15) + ((189420 * x ^ 14) + ((148148 * x ^ 13) + ((130026 * x ^ 12) + ((113304 * x ^ 11) + ((86889 * x ^ 10) + ((50660 * x ^ 9) + ((31923 * x ^ 8) + ((15232 * x ^ 7) + ((11620 * x ^ 6) + ((7320 * x ^ 5) + ((2785 * x ^ 4) + ((896 * x ^ 3) + ((231 * x ^ 2) + ((90 * x) + ((17 : ℝ)))))))))))))))))))))))))))) := by
    unfold dP10
    ring
  rw [hd]
  exact h

/-- `deriv P10 = dP10`。 -/
theorem deriv_p10Poly (x : ℝ) : deriv p10Poly x = dP10 x :=
  (hasDerivAt_p10Poly x).deriv

/-- `P10` 连续（多项式）。 -/
theorem continuous_p10Poly : Continuous p10Poly := by
  unfold p10Poly
  fun_prop

/-! ## 左段 `[−1, −1/2]`：`dP10` 的 Bernstein 展开与非负性 -/

/-- `dP10 (−1 + t/2)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（29 项基系数）。 -/
theorem dP10_bern_left (t : ℝ) : dP10 (-1 + t / 2) = 161712 * (1 * (1 - t) ^ 28) +
      2727114 * (t * (1 - t) ^ 27) +
      22783305 * (t ^ 2 * (1 - t) ^ 26) +
      125443178 * (t ^ 3 * (1 - t) ^ 25) +
      (8168314095/16) * (t ^ 4 * (1 - t) ^ 24) +
      (13057435269/8) * (t ^ 5 * (1 - t) ^ 23) +
      (136109479661/32) * (t ^ 6 * (1 - t) ^ 22) +
      (148087468095/16) * (t ^ 7 * (1 - t) ^ 21) +
      (1094202480039/64) * (t ^ 8 * (1 - t) ^ 20) +
      (3471624791555/128) * (t ^ 9 * (1 - t) ^ 19) +
      (19072626229879/512) * (t ^ 10 * (1 - t) ^ 18) +
      (22805789044365/512) * (t ^ 11 * (1 - t) ^ 17) +
      (190588595615825/4096) * (t ^ 12 * (1 - t) ^ 16) +
      (87119335585765/2048) * (t ^ 13 * (1 - t) ^ 15) +
      (34858723965165/1024) * (t ^ 14 * (1 - t) ^ 14) +
      (6097214200775/256) * (t ^ 15 * (1 - t) ^ 13) +
      (952285893840111/65536) * (t ^ 16 * (1 - t) ^ 12) +
      (504547441606809/65536) * (t ^ 17 * (1 - t) ^ 11) +
      (230824959445995/65536) * (t ^ 18 * (1 - t) ^ 10) +
      (180965597560755/131072) * (t ^ 19 * (1 - t) ^ 9) +
      (240671553772803/524288) * (t ^ 20 * (1 - t) ^ 8) +
      (66962442617039/524288) * (t ^ 21 * (1 - t) ^ 7) +
      (15311342323015/524288) * (t ^ 22 * (1 - t) ^ 6) +
      (350757009921/65536) * (t ^ 23 * (1 - t) ^ 5) +
      (3180208424785/4194304) * (t ^ 24 * (1 - t) ^ 4) +
      (1317336347581/16777216) * (t ^ 25 * (1 - t) ^ 3) +
      (362391158589/67108864) * (t ^ 26 * (1 - t) ^ 2) +
      (3392503101/16777216) * (t ^ 27 * (1 - t)) +
      (585167823/268435456) * (t ^ 28 * 1) := by
  unfold dP10
  ring

/-- `dP10 ≥ 0` 于 `[−1, −1/2]`（`x = −1 + t/2`，`t = 2(x+1)`）。 -/
theorem dP10_nonneg_left {x : ℝ} (hx : x ∈ Set.Icc (-1 : ℝ) (-1 / 2)) : 0 ≤ dP10 x := by
  have h1 : (-1 : ℝ) ≤ x := hx.1
  have h2 : x ≤ -1 / 2 := hx.2
  have ht0 : (0 : ℝ) ≤ 2 * (x + 1) := by linarith
  have ht1 : 2 * (x + 1) ≤ 1 := by linarith
  have hrepr := dP10_bern_left (2 * (x + 1))
  have harg : -1 + 2 * (x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) ≤ 1 - 2 * (x + 1) := by linarith
  repeat' apply add_nonneg
  all_goals positivity

/-- `dP10 > 0` 于开区间 `(−1, −1/2)`。 -/
theorem dP10_pos_left {x : ℝ} (hx : x ∈ Set.Ioo (-1 : ℝ) (-1 / 2)) : 0 < dP10 x := by
  have h1 : (-1 : ℝ) < x := hx.1
  have h2 : x < -1 / 2 := hx.2
  have ht0 : (0 : ℝ) < 2 * (x + 1) := by linarith
  have ht1 : 2 * (x + 1) < 1 := by linarith
  have hrepr := dP10_bern_left (2 * (x + 1))
  have harg : -1 + 2 * (x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - 2 * (x + 1) := by linarith
  positivity

/-- `P10` 在 `[−1, −1/2]` 上严格单增。 -/
theorem p10Poly_strictMonoOn_left : StrictMonoOn p10Poly (Set.Icc (-1 : ℝ) (-1 / 2)) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc _ _) ?_ ?_
  · exact continuous_p10Poly.continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [deriv_p10Poly]
    exact dP10_pos_left hx

/-! ## 右段 `[−1/2, 0]`：`P10` 的 Bernstein 展开与严格正性 -/

/-- `P10 (−1/2 + t/2)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（30 项基系数）。 -/
theorem p10Poly_bern_right (t : ℝ) : p10Poly (-1 / 2 + t / 2) = (1011978765/536870912) * (1 * (1 - t) ^ 29) +
      (3741569001/67108864) * (t * (1 - t) ^ 28) +
      (102075100587/134217728) * (t ^ 2 * (1 - t) ^ 27) +
      (217235970143/33554432) * (t ^ 3 * (1 - t) ^ 26) +
      (327332154879/8388608) * (t ^ 4 * (1 - t) ^ 25) +
      (1498054848097/8388608) * (t ^ 5 * (1 - t) ^ 24) +
      (2721991927707/4194304) * (t ^ 6 * (1 - t) ^ 23) +
      (4052370569071/2097152) * (t ^ 7 * (1 - t) ^ 22) +
      (10120460319579/2097152) * (t ^ 8 * (1 - t) ^ 21) +
      (10795832427377/1048576) * (t ^ 9 * (1 - t) ^ 20) +
      (9983356077455/524288) * (t ^ 10 * (1 - t) ^ 19) +
      (8097301666879/262144) * (t ^ 11 * (1 - t) ^ 18) +
      (5812012365707/131072) * (t ^ 12 * (1 - t) ^ 17) +
      (58039795851/1024) * (t ^ 13 * (1 - t) ^ 16) +
      (33139361715/512) * (t ^ 14 * (1 - t) ^ 15) +
      (541272682411/8192) * (t ^ 15 * (1 - t) ^ 14) +
      (246518764835/4096) * (t ^ 16 * (1 - t) ^ 13) +
      (99798103159/2048) * (t ^ 17 * (1 - t) ^ 12) +
      (71429204281/2048) * (t ^ 18 * (1 - t) ^ 11) +
      (11220847785/512) * (t ^ 19 * (1 - t) ^ 10) +
      (6139018549/512) * (t ^ 20 * (1 - t) ^ 9) +
      (90487835/16) * (t ^ 21 * (1 - t) ^ 8) +
      (72710083/32) * (t ^ 22 * (1 - t) ^ 7) +
      (12254301/16) * (t ^ 23 * (1 - t) ^ 6) +
      (6794823/32) * (t ^ 24 * (1 - t) ^ 5) +
      (94239/2) * (t ^ 25 * (1 - t) ^ 4) +
      (64345/8) * (t ^ 26 * (1 - t) ^ 3) +
      (3965/4) * (t ^ 27 * (1 - t) ^ 2) +
      (157/2) * (t ^ 28 * (1 - t)) +
      3 * (t ^ 29 * 1) := by
  unfold p10Poly
  ring

/-- `P10 > 0` 于 `(−1/2, 0)`（基系数最小值 `(1011978765/536870912) ≈ 1.8850`）。 -/
theorem p10Poly_pos_right {x : ℝ} (hx : x ∈ Set.Ioo (-1 / 2 : ℝ) 0) : 0 < p10Poly x := by
  have h1 : (-1 / 2 : ℝ) < x := hx.1
  have h2 : x < 0 := hx.2
  have ht0 : (0 : ℝ) < 2 * x + 1 := by linarith
  have ht1 : 2 * x + 1 < 1 := by linarith
  have hrepr := p10Poly_bern_right (2 * x + 1)
  have harg : -1 / 2 + (2 * x + 1) / 2 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - (2 * x + 1) := by linarith
  positivity

/-! ## 端点值与主定理 -/

/-- `P10(−1) = −7560`。 -/
theorem p10Poly_at_neg_one : p10Poly (-1) = -7560 := by
  unfold p10Poly
  norm_num

/-- `P10(−1/2) = (1011978765/536870912)`。 -/
theorem p10Poly_at_split : p10Poly (-1 / 2) = (1011978765/536870912) := by
  unfold p10Poly
  norm_num

/-- `P10(0) = 3`。 -/
theorem p10Poly_at_zero : p10Poly 0 = 3 := by
  unfold p10Poly
  norm_num

/-- `P10` 在 `(−1, 0)` 上至少一个零点（端点 `−7560` 与 `3`，中间值定理）。 -/
theorem p10Poly_neg_root_exists : ∃ x ∈ Set.Ioo (-1 : ℝ) 0, p10Poly x = 0 := by
  have hle : (-1 : ℝ) ≤ 0 := by norm_num
  have hcont : ContinuousOn p10Poly (Set.Icc (-1 : ℝ) 0) := continuous_p10Poly.continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p10Poly (-1)) (p10Poly 0) := by
    rw [p10Poly_at_neg_one, p10Poly_at_zero]
    norm_num
  have himg := intermediate_value_Icc hle hcont hmem
  obtain ⟨x, hxIcc, hx0⟩ := himg
  have hx1 : (-1 : ℝ) < x := by
    refine lt_of_le_of_ne hxIcc.1 ?_
    intro heq
    have h2 : p10Poly (-1) = 0 := heq ▸ hx0
    rw [p10Poly_at_neg_one] at h2
    norm_num at h2
  have hx2 : x < 0 := by
    refine lt_of_le_of_ne hxIcc.2 ?_
    intro heq
    have h2 : p10Poly 0 = 0 := heq.symm ▸ hx0
    rw [p10Poly_at_zero] at h2
    norm_num at h2
  exact ⟨x, ⟨hx1, hx2⟩, hx0⟩

/-- **主定理**：`P10` 在 `(−1, 0)` 上恰有一个零点。 -/
theorem p10Poly_neg_root_unique : ∃! x ∈ Set.Ioo (-1 : ℝ) 0, p10Poly x = 0 := by
  obtain ⟨x0, hx0mem, hx0val⟩ := p10Poly_neg_root_exists
  refine ⟨x0, ⟨hx0mem, hx0val⟩, ?_⟩
  intro y hy
  obtain ⟨hymem, hyval⟩ := hy
  have hle_of : x0 ≤ -1 / 2 := by
    by_contra hc
    push Not at hc
    have hIoo : x0 ∈ Set.Ioo (-1 / 2 : ℝ) 0 := ⟨hc, hx0mem.2⟩
    have hpos : 0 < p10Poly x0 := p10Poly_pos_right hIoo
    rw [hx0val] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hle_y : y ≤ -1 / 2 := by
    by_contra hc
    push Not at hc
    have hIoo : y ∈ Set.Ioo (-1 / 2 : ℝ) 0 := ⟨hc, hymem.2⟩
    have hpos : 0 < p10Poly y := p10Poly_pos_right hIoo
    rw [hyval] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hs := p10Poly_strictMonoOn_left
  have hx0s : x0 ∈ Set.Icc (-1 : ℝ) (-1 / 2) := ⟨le_of_lt hx0mem.1, hle_of⟩
  have hys : y ∈ Set.Icc (-1 : ℝ) (-1 / 2) := ⟨le_of_lt hymem.1, hle_y⟩
  have hval : p10Poly x0 = p10Poly y := by rw [hx0val, hyval]
  rcases lt_trichotomy x0 y with hlt | heq | hgt
  · have hmono : p10Poly x0 < p10Poly y := hs hx0s hys hlt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)
  · exact heq.symm
  · have hmono : p10Poly y < p10Poly x0 := hs hys hx0s hgt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)

/-! ## 判据失效的机检见证 -/

/-- `P10` 在 `(−1, 0)` 上**不**严格单增：`P10((-1 / 2)) > P10((-1 / 4))`。 -/
theorem p10Poly_not_strictMonoOn : ¬ StrictMonoOn p10Poly (Set.Ioo (-1 : ℝ) 0) := by
  intro h
  have hm1 : ((-1 / 2) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hm2 : ((-1 / 4) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hlt : ((-1 / 2) : ℝ) < (-1 / 4) := by norm_num
  have hmono : p10Poly ((-1 / 2)) < p10Poly ((-1 / 4)) := h hm1 hm2 hlt
  have hdrop : p10Poly ((-1 / 4)) < p10Poly ((-1 / 2)) := by
    unfold p10Poly
    norm_num
  linarith

end MUFPF.KoenigsNegRoot10
