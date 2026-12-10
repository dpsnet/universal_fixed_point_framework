/-
  第 341 批：负支零点定位（`KoenigsNegRoot9`）—— `P₉` 在 `(−1, 0)` 上恰有一个零点

  Bernstein 判据的第三档移植（`n = 7` 见 §287、`n = 8` 见 §288）。`P₉`（21 次 21 项）与
  `P₈`（17 次 16 项）结构又不同，本批检验判据在最深一档是否仍成立 —— 成立。

  1. 左段 `[−1, −13/16]`：`dP9` 的 21 个 Bernstein 基系数全正（最小 `(311464741576190811519200599/1208925819614629174706176)`）
     ⇒ `P₉` 在 `[−1, −13/16]` 上严格单增；
  2. 右段 `[−13/16, 0]`：`P₉` 的 22 个基系数全正（最小 `= P₉(0) = 15`）
     ⇒ `P₉ > 0` 于 `(−13/16, 0)`；
  3. 端点 `P₉(−1) = −840 < 0 < (634648130377942991806012545/19342813113834066795298816) = P₉(−13/16)` ⇒ 根在 `(−1, −13/16)`，配合左段严格单增唯一。

  分段点的特殊性（`q340b.py` 实测）：`P₉` 在 `den ≤ 8` 上**没有任何可行点**，
    全部可行点都在 `den ≥ 16`；`−13/16` 是其中分母最小者（min 基系数 `@MINDL@ ≈ 257.6`，
    余量远大于 `P₈` 的 `5.76`，因为 `dP₉` 在 `[−1, −13/16]` 上单调爬升得更快）。

  判据失效见证：`P₉((-1 / 2)) > P₉((-1 / 4))` ⇒ `P₉` 在 `(−1,0)` 上非单调，
    「导数严格正 ⇒ 单调」的旧判据在 `n = 9` 上同样不可用。

  诚实标价：本批只覆盖 `n = 9`（Koenigs 链已知最高阶）；`P_n` 通项仍未给；`n ≥ 10` 的分子
    未生成。至此 `P₇/P₈/P₉` 三档负支零点唯一全部机检，§282 挂起的整条缺口闭合。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsNinth

namespace MUFPF.KoenigsNegRoot9

open MUFPF.KoenigsNinth

/-- `P₉` 的形式导数（sympy 求得，20 项）。 -/
noncomputable def dP9 (a : ℝ) : ℝ :=
  15015 * a ^ 20
    + 5434 * a ^ 18
    + 12870 * a ^ 17
    + 20570 * a ^ 16
    + 25520 * a ^ 15
    + 27885 * a ^ 14
    + 22330 * a ^ 13
    + 17927 * a ^ 12
    + 22548 * a ^ 11
    + 24739 * a ^ 10
    + 18450 * a ^ 9
    + 13689 * a ^ 8
    + 7256 * a ^ 7
    + 4893 * a ^ 6
    + 4590 * a ^ 5
    + 2375 * a ^ 4
    + 1136 * a ^ 3
    + 231 * a ^ 2
    + 120 * a
    + (30 : ℝ)

/-- 单项式求导模板：`d/da (c · aᵏ) = c · k · aᵏ⁻¹`。 -/
theorem hasDerivAt_monomial (c : ℝ) (k : ℕ) (x : ℝ) :
    HasDerivAt (fun a : ℝ => c * a ^ k) (c * k * x ^ (k - 1)) x := by
  have hid : HasDerivAt (fun a : ℝ => a ^ k) ((k : ℝ) * x ^ (k - 1)) x := by
    have h := (hasDerivAt_id x).pow k
    simpa [Pi.pow_def, id_eq, mul_one] using h
  have h := hid.const_mul c
  simpa [mul_assoc] using h

/-- `P₉` 写成 `Pi.add` 嵌套形式（逐点右结合和），供 `HasDerivAt.add` 链对齐。 -/
theorem p9Poly_as_piadd : p9Poly = (fun a : ℝ => (715 * a ^ 21)) + ((fun a : ℝ => (286 * a ^ 19)) + ((fun a : ℝ => (715 * a ^ 18)) + ((fun a : ℝ => (1210 * a ^ 17)) + ((fun a : ℝ => (1595 * a ^ 16)) + ((fun a : ℝ => (1859 * a ^ 15)) + ((fun a : ℝ => (1595 * a ^ 14)) + ((fun a : ℝ => (1379 * a ^ 13)) + ((fun a : ℝ => (1879 * a ^ 12)) + ((fun a : ℝ => (2249 * a ^ 11)) + ((fun a : ℝ => (1845 * a ^ 10)) + ((fun a : ℝ => (1521 * a ^ 9)) + ((fun a : ℝ => (907 * a ^ 8)) + ((fun a : ℝ => (699 * a ^ 7)) + ((fun a : ℝ => (765 * a ^ 6)) + ((fun a : ℝ => (475 * a ^ 5)) + ((fun a : ℝ => (284 * a ^ 4)) + ((fun a : ℝ => (77 * a ^ 3)) + ((fun a : ℝ => (60 * a ^ 2)) + ((fun a : ℝ => (30 * a)) + ((fun _ : ℝ => (15 : ℝ)))))))))))))))))))))) := by
  funext a
  simp only [Pi.add_apply]
  unfold p9Poly
  ring

/-- `P₉` 的导数确为 `dP9`（`rw` 到 `Pi.add` 形式后逐项拼接）。 -/
theorem hasDerivAt_p9Poly (x : ℝ) : HasDerivAt p9Poly (dP9 x) x := by
  rw [p9Poly_as_piadd]
  have h1 := hasDerivAt_monomial 715 21 x
  have h2 := hasDerivAt_monomial 286 19 x
  have h3 := hasDerivAt_monomial 715 18 x
  have h4 := hasDerivAt_monomial 1210 17 x
  have h5 := hasDerivAt_monomial 1595 16 x
  have h6 := hasDerivAt_monomial 1859 15 x
  have h7 := hasDerivAt_monomial 1595 14 x
  have h8 := hasDerivAt_monomial 1379 13 x
  have h9 := hasDerivAt_monomial 1879 12 x
  have h10 := hasDerivAt_monomial 2249 11 x
  have h11 := hasDerivAt_monomial 1845 10 x
  have h12 := hasDerivAt_monomial 1521 9 x
  have h13 := hasDerivAt_monomial 907 8 x
  have h14 := hasDerivAt_monomial 699 7 x
  have h15 := hasDerivAt_monomial 765 6 x
  have h16 := hasDerivAt_monomial 475 5 x
  have h17 := hasDerivAt_monomial 284 4 x
  have h18 := hasDerivAt_monomial 77 3 x
  have h19 := hasDerivAt_monomial 60 2 x
  have h20 := hasDerivAt_monomial 30 1 x
  have h21 : HasDerivAt (fun _ : ℝ => (15 : ℝ)) (0 : ℝ) x := hasDerivAt_const x 15
  have h := h1.add (h2.add (h3.add (h4.add (h5.add (h6.add (h7.add (h8.add (h9.add (h10.add (h11.add (h12.add (h13.add (h14.add (h15.add (h16.add (h17.add (h18.add (h19.add (h20.add (h21))))))))))))))))))))
  norm_num at h
  have hd : dP9 x = (15015 * x ^ 20) + ((5434 * x ^ 18) + ((12870 * x ^ 17) + ((20570 * x ^ 16) + ((25520 * x ^ 15) + ((27885 * x ^ 14) + ((22330 * x ^ 13) + ((17927 * x ^ 12) + ((22548 * x ^ 11) + ((24739 * x ^ 10) + ((18450 * x ^ 9) + ((13689 * x ^ 8) + ((7256 * x ^ 7) + ((4893 * x ^ 6) + ((4590 * x ^ 5) + ((2375 * x ^ 4) + ((1136 * x ^ 3) + ((231 * x ^ 2) + ((120 * x) + ((30 : ℝ)))))))))))))))))))) := by
    unfold dP9
    ring
  rw [hd]
  exact h

/-- `deriv P₉ = dP9`。 -/
theorem deriv_p9Poly (x : ℝ) : deriv p9Poly x = dP9 x :=
  (hasDerivAt_p9Poly x).deriv

/-- `P₉` 连续（多项式）。 -/
theorem continuous_p9Poly : Continuous p9Poly := by
  unfold p9Poly
  fun_prop

/-! ## 左段 `[−1, −13/16]`：`dP9` 的 Bernstein 展开与非负性 -/

/-- `dP9 (−1 + 3t/16)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（21 项基系数）。 -/
theorem dP9_bern_left (t : ℝ) : dP9 (-1 + 3 * t / 16) = 17968 * (1 * (1 - t) ^ 20) +
      (1178135/4) * (t * (1 - t) ^ 19) +
      (146817403/64) * (t ^ 2 * (1 - t) ^ 18) +
      (2889591477/256) * (t ^ 3 * (1 - t) ^ 17) +
      (2578623223143/65536) * (t ^ 4 * (1 - t) ^ 16) +
      (27073867182837/262144) * (t ^ 5 * (1 - t) ^ 15) +
      (1776495641339937/8388608) * (t ^ 6 * (1 - t) ^ 14) +
      (1456748681936385/4194304) * (t ^ 7 * (1 - t) ^ 13) +
      (993414215152361775/2147483648) * (t ^ 8 * (1 - t) ^ 12) +
      (8678894702646226259/17179869184) * (t ^ 9 * (1 - t) ^ 11) +
      (249946122873615910907/549755813888) * (t ^ 10 * (1 - t) ^ 10) +
      (742507660644252328483/2199023255552) * (t ^ 11 * (1 - t) ^ 9) +
      (29056576122931434552813/140737488355328) * (t ^ 12 * (1 - t) ^ 8) +
      (116306946315715165901517/1125899906842624) * (t ^ 13 * (1 - t) ^ 7) +
      (3015309126769482736123989/72057594037927936) * (t ^ 14 * (1 - t) ^ 6) +
      (972623675944959679029291/72057594037927936) * (t ^ 15 * (1 - t) ^ 5) +
      (62365872394142343214951737/18446744073709551616) * (t ^ 16 * (1 - t) ^ 4) +
      (93346812973620868657848105/147573952589676412928) * (t ^ 17 * (1 - t) ^ 3) +
      (97928967160767059841140155/1180591620717411303424) * (t ^ 18 * (1 - t) ^ 2) +
      (127945458940322027240607887/18889465931478580854784) * (t ^ 19 * (1 - t)) +
      (311464741576190811519200599/1208925819614629174706176) * (t ^ 20 * 1) := by
  unfold dP9
  ring

/-- `dP9 ≥ 0` 于 `[−1, −13/16]`（`x = −1 + 3t/16`，`t ∈ [0,1]`）。 -/
theorem dP9_nonneg_left {x : ℝ} (hx : x ∈ Set.Icc (-1 : ℝ) (-13 / 16)) : 0 ≤ dP9 x := by
  have h1 : (-1 : ℝ) ≤ x := hx.1
  have h2 : x ≤ -13 / 16 := hx.2
  have ht0 : (0 : ℝ) ≤ 16 * (x + 1) / 3 := by linarith
  have ht1 : 16 * (x + 1) / 3 ≤ 1 := by linarith
  have hrepr := dP9_bern_left (16 * (x + 1) / 3)
  have harg : -1 + 3 * (16 * (x + 1) / 3) / 16 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) ≤ 1 - 16 * (x + 1) / 3 := by linarith
  repeat' apply add_nonneg
  all_goals positivity

/-- `dP9 > 0` 于开区间 `(−1, −13/16)`。 -/
theorem dP9_pos_left {x : ℝ} (hx : x ∈ Set.Ioo (-1 : ℝ) (-13 / 16)) : 0 < dP9 x := by
  have h1 : (-1 : ℝ) < x := hx.1
  have h2 : x < -13 / 16 := hx.2
  have ht0 : (0 : ℝ) < 16 * (x + 1) / 3 := by linarith
  have ht1 : 16 * (x + 1) / 3 < 1 := by linarith
  have hrepr := dP9_bern_left (16 * (x + 1) / 3)
  have harg : -1 + 3 * (16 * (x + 1) / 3) / 16 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - 16 * (x + 1) / 3 := by linarith
  positivity

/-- `P₉` 在 `[−1, −13/16]` 上严格单增。 -/
theorem p9Poly_strictMonoOn_left : StrictMonoOn p9Poly (Set.Icc (-1 : ℝ) (-13 / 16)) := by
  apply strictMonoOn_of_deriv_pos (convex_Icc _ _) ?_ ?_
  · exact continuous_p9Poly.continuousOn
  · intro x hx
    rw [interior_Icc] at hx
    rw [deriv_p9Poly]
    exact dP9_pos_left hx

/-! ## 右段 `[−13/16, 0]`：`P₉` 的 Bernstein 展开与严格正性 -/

/-- `P₉ (−13/16 + 13t/16)` 在 `t ∈ [0,1]` 上的 Bernstein 展开（22 项基系数）。 -/
theorem p9Poly_bern_right (t : ℝ) : p9Poly (-13 / 16 + 13 * t / 16) = (634648130377942991806012545/19342813113834066795298816) * (1 * (1 - t) ^ 21) +
      (16969387088307893923511593/18889465931478580854784) * (t * (1 - t) ^ 20) +
      (310688275964865798159509069/37778931862957161709568) * (t ^ 2 * (1 - t) ^ 19) +
      (214911089936343082010531395/4722366482869645213696) * (t ^ 3 * (1 - t) ^ 18) +
      (25755231158087626766110143/147573952589676412928) * (t ^ 4 * (1 - t) ^ 17) +
      (9219760420282754992996955/18446744073709551616) * (t ^ 5 * (1 - t) ^ 16) +
      (1292866352756053299170561/1152921504606846976) * (t ^ 6 * (1 - t) ^ 15) +
      (146857209190539733653379/72057594037927936) * (t ^ 7 * (1 - t) ^ 14) +
      (13838645404102961507097/4503599627370496) * (t ^ 8 * (1 - t) ^ 13) +
      (1099763087716363440903/281474976710656) * (t ^ 9 * (1 - t) ^ 12) +
      (74462864777036033363/17592186044416) * (t ^ 10 * (1 - t) ^ 11) +
      (4315582713359074781/1099511627776) * (t ^ 11 * (1 - t) ^ 10) +
      (214033859109170451/68719476736) * (t ^ 12 * (1 - t) ^ 9) +
      (9040863928636363/4294967296) * (t ^ 13 * (1 - t) ^ 8) +
      (322320993181417/268435456) * (t ^ 14 * (1 - t) ^ 7) +
      (9566970349525/16777216) * (t ^ 15 * (1 - t) ^ 6) +
      (231878354481/1048576) * (t ^ 16 * (1 - t) ^ 5) +
      (1116423023/16384) * (t ^ 17 * (1 - t) ^ 4) +
      (65658991/4096) * (t ^ 18 * (1 - t) ^ 3) +
      (172935/64) * (t ^ 19 * (1 - t) ^ 2) +
      (2325/8) * (t ^ 20 * (1 - t)) +
      15 * (t ^ 21 * 1) := by
  unfold p9Poly
  ring

/-- `P₉ > 0` 于 `(−13/16, 0)`（基系数最小即 `P₉(0) = 15`）。 -/
theorem p9Poly_pos_right {x : ℝ} (hx : x ∈ Set.Ioo (-13 / 16 : ℝ) 0) : 0 < p9Poly x := by
  have h1 : (-13 / 16 : ℝ) < x := hx.1
  have h2 : x < 0 := hx.2
  have ht0 : (0 : ℝ) < (16 * x + 13) / 13 := by linarith
  have ht1 : (16 * x + 13) / 13 < 1 := by linarith
  have hrepr := p9Poly_bern_right ((16 * x + 13) / 13)
  have harg : -13 / 16 + 13 * ((16 * x + 13) / 13) / 16 = x := by ring
  rw [harg] at hrepr
  rw [hrepr]
  have ht : (0 : ℝ) < 1 - (16 * x + 13) / 13 := by linarith
  positivity

/-! ## 端点值与主定理 -/

/-- `P₉(−1) = −840`。 -/
theorem p9Poly_at_neg_one : p9Poly (-1) = -840 := by
  unfold p9Poly
  norm_num

/-- `P₉(−13/16) = (634648130377942991806012545/19342813113834066795298816)`。 -/
theorem p9Poly_at_split : p9Poly (-13 / 16) = (634648130377942991806012545/19342813113834066795298816) := by
  unfold p9Poly
  norm_num

/-- `P₉(0) = 15`。 -/
theorem p9Poly_at_zero : p9Poly 0 = 15 := by
  unfold p9Poly
  norm_num

/-- `P₉` 在 `(−1, 0)` 上至少一个零点（端点 `−840` 与 `15`，中间值定理）。 -/
theorem p9Poly_neg_root_exists : ∃ x ∈ Set.Ioo (-1 : ℝ) 0, p9Poly x = 0 := by
  have hle : (-1 : ℝ) ≤ 0 := by norm_num
  have hcont : ContinuousOn p9Poly (Set.Icc (-1 : ℝ) 0) := continuous_p9Poly.continuousOn
  have hmem : (0 : ℝ) ∈ Set.Icc (p9Poly (-1)) (p9Poly 0) := by
    rw [p9Poly_at_neg_one, p9Poly_at_zero]
    norm_num
  have himg := intermediate_value_Icc hle hcont hmem
  obtain ⟨x, hxIcc, hx0⟩ := himg
  have hx1 : (-1 : ℝ) < x := by
    refine lt_of_le_of_ne hxIcc.1 ?_
    intro heq
    have h2 : p9Poly (-1) = 0 := heq ▸ hx0
    rw [p9Poly_at_neg_one] at h2
    norm_num at h2
  have hx2 : x < 0 := by
    refine lt_of_le_of_ne hxIcc.2 ?_
    intro heq
    have h2 : p9Poly 0 = 0 := heq.symm ▸ hx0
    rw [p9Poly_at_zero] at h2
    norm_num at h2
  exact ⟨x, ⟨hx1, hx2⟩, hx0⟩

/-- **主定理**：`P₉` 在 `(−1, 0)` 上恰有一个零点。 -/
theorem p9Poly_neg_root_unique : ∃! x ∈ Set.Ioo (-1 : ℝ) 0, p9Poly x = 0 := by
  obtain ⟨x0, hx0mem, hx0val⟩ := p9Poly_neg_root_exists
  refine ⟨x0, ⟨hx0mem, hx0val⟩, ?_⟩
  intro y hy
  obtain ⟨hymem, hyval⟩ := hy
  have hle_of : x0 ≤ -13 / 16 := by
    by_contra hc
    push Not at hc
    have hIoo : x0 ∈ Set.Ioo (-13 / 16 : ℝ) 0 := ⟨hc, hx0mem.2⟩
    have hpos : 0 < p9Poly x0 := p9Poly_pos_right hIoo
    rw [hx0val] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hle_y : y ≤ -13 / 16 := by
    by_contra hc
    push Not at hc
    have hIoo : y ∈ Set.Ioo (-13 / 16 : ℝ) 0 := ⟨hc, hymem.2⟩
    have hpos : 0 < p9Poly y := p9Poly_pos_right hIoo
    rw [hyval] at hpos
    exact absurd hpos (lt_irrefl 0)
  have hs := p9Poly_strictMonoOn_left
  have hx0s : x0 ∈ Set.Icc (-1 : ℝ) (-13 / 16) := ⟨le_of_lt hx0mem.1, hle_of⟩
  have hys : y ∈ Set.Icc (-1 : ℝ) (-13 / 16) := ⟨le_of_lt hymem.1, hle_y⟩
  have hval : p9Poly x0 = p9Poly y := by rw [hx0val, hyval]
  rcases lt_trichotomy x0 y with hlt | heq | hgt
  · have hmono : p9Poly x0 < p9Poly y := hs hx0s hys hlt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)
  · exact heq.symm
  · have hmono : p9Poly y < p9Poly x0 := hs hys hx0s hgt
    rw [hval] at hmono
    exact absurd hmono (lt_irrefl _)

/-! ## 判据失效的机检见证 -/

/-- `P₉` 在 `(−1, 0)` 上**不**严格单增：`P₉((-1 / 2)) > P₉((-1 / 4))`。 -/
theorem p9Poly_not_strictMonoOn : ¬ StrictMonoOn p9Poly (Set.Ioo (-1 : ℝ) 0) := by
  intro h
  have hm1 : ((-1 / 2) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hm2 : ((-1 / 4) : ℝ) ∈ Set.Ioo (-1 : ℝ) 0 := by
    constructor <;> norm_num
  have hlt : ((-1 / 2) : ℝ) < (-1 / 4) := by norm_num
  have hmono : p9Poly ((-1 / 2)) < p9Poly ((-1 / 4)) := h hm1 hm2 hlt
  have hdrop : p9Poly ((-1 / 4)) < p9Poly ((-1 / 2)) := by
    unfold p9Poly
    norm_num
  linarith

end MUFPF.KoenigsNegRoot9
