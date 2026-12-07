/-
MUFPFormalization / CubicCritical
=================================

§253：三次临界式 `4u³ − 3e u² − 2u + e = g'(u)` 的三个实根的有理夹逼。

来源与动机（`notes/inverse_constraint_audit.md` §253）：
§251.4 已写死「任一有理取点证书严格浅于谷底」，因谷底在 `∏'(u) = 4u³ − 3e u² − 2u + e`
的零点而该零点一般非有理（`e = h` 时含 `√3`）。§253 的出路不是解出代数数，而是
**把零点夹死**：给出三个互不相交的有理区间，各含一根，从而

  `g'(u) = 0 ⟺ u ∈ 三分区之一`（在 `e ∈ [3/25, 1/8]` 上），

之后临界值就由「临界值降次为关于 `u` 的二次式」在区间端点取值得到（§254 的入口）。

六个端点（`e ∈ [3/25, 1/8]`，含 `h = 0.122008468`）上的符号，逐点精确：

| 夹逼区间 | 左端 `g'` | 右端 `g'` | 符号形态 |
|---|---|---|---|
| `(−3/4, −2/3)` | `−3/16 − 11e/16 < 0` | `4/27 − e/3 > 0` | `− → +` |
| `(1/17, 1/16)` | `−574/4913 + 286e/289 > 0` | `−127/1024 + 253e/256 < 0` | `+ → −` |
| `(5/7, 3/4)` | `10/343 − 26e/49 < 0` | `3/16 − 11e/16 > 0` | `− → +` |

中段 `(1/17,1/16)` 两端的符号**不是全 `e` 恒定**（零点在 `e ≈ 0.1181` 与 `e ≈ 0.1255`），
故本模块把 `e` 限制在 `[3/25, 1/8] = [0.12, 0.125]`；其余两段在 `(0, 1/2)` 上本来就稳。

本模块给出：
1. `criticPoly` 及其点值、次数、非零性；
2. 六个端点值的仿射形式与六条符号引理；
3. 区间序、`Icc → Ioo` 的两条装配引理；
4. `cubic_three_real_roots`：三分区各恰含一根，且三根互异；
5. `card_eq_three_critic`：互异实根总数**恰为 3**（下界由三根构造，上界由次数封顶）；
6. `no_root_outside_brackets`：任何实根必在三区间之一 —— 这是 §254 的单调性依据；
7. 两端实例 `e = 3/25`、`e = 1/8` 上的闭判定。

**本条不给**：临界值的显式下界（需 §254 的「临界值降次为二次式」）；2 档／0 档判定。
故 S3 仍不清偿，T1 的缺口性质不变（工具已够，剩下的是工作量）。
-/

import MUFPFormalization.RealRootCount
import Mathlib.Tactic

namespace MUFPF.CubicCritical

open Polynomial
open MUFPF.RealRootCount

/-! ### 一、三次临界式 -/

/-- `g'(u) = 4u³ − 3e u² − 2u + e`，即 `∏'(u)`（把 `t = 1+u` 平移后的偶部分导数）。 -/
noncomputable def criticPoly (e : ℝ) : ℝ[X] := C 4 * X ^ 3 - C (3 * e) * X ^ 2 - C 2 * X + C e

theorem criticPoly_eval (e u : ℝ) :
    (criticPoly e).eval u = 4 * u ^ 3 - 3 * e * u ^ 2 - 2 * u + e := by
  simp [criticPoly]

theorem criticPoly_natDegree (e : ℝ) : (criticPoly e).natDegree = 3 := by
  rw [criticPoly]
  compute_degree!

theorem criticPoly_ne_zero (e : ℝ) : criticPoly e ≠ 0 := by
  intro h
  have hd := criticPoly_natDegree e
  rw [h, Polynomial.natDegree_zero] at hd
  norm_num at hd

/-! ### 二、六个端点的仿射形式 -/

theorem critic_eval_negThreeQuarter (e : ℝ) :
    (criticPoly e).eval (-3 / 4) = -3 / 16 - 11 * e / 16 := by
  rw [criticPoly_eval]
  ring

theorem critic_eval_negTwoThird (e : ℝ) :
    (criticPoly e).eval (-2 / 3) = 4 / 27 - e / 3 := by
  rw [criticPoly_eval]
  ring

theorem critic_eval_oneSeventeenth (e : ℝ) :
    (criticPoly e).eval (1 / 17) = -574 / 4913 + 286 * e / 289 := by
  rw [criticPoly_eval]
  ring

theorem critic_eval_oneSixteenth (e : ℝ) :
    (criticPoly e).eval (1 / 16) = -127 / 1024 + 253 * e / 256 := by
  rw [criticPoly_eval]
  ring

theorem critic_eval_fiveSeventh (e : ℝ) :
    (criticPoly e).eval (5 / 7) = 10 / 343 - 26 * e / 49 := by
  rw [criticPoly_eval]
  ring

theorem critic_eval_threeQuarter (e : ℝ) :
    (criticPoly e).eval (3 / 4) = 3 / 16 - 11 * e / 16 := by
  rw [criticPoly_eval]
  ring

/-! ### 三、六条符号引理（各带最小前提） -/

/-- `u = −3/4`：对 `e ≥ 0` 恒负。 -/
theorem critic_neg_negThreeQuarter {e : ℝ} (he : 0 ≤ e) :
    (criticPoly e).eval (-3 / 4) < 0 := by
  rw [critic_eval_negThreeQuarter]
  linarith

/-- `u = −2/3`：对 `e < 4/9` 恒正。 -/
theorem critic_pos_negTwoThird {e : ℝ} (he : e < 4 / 9) :
    0 < (criticPoly e).eval (-2 / 3) := by
  rw [critic_eval_negTwoThird]
  linarith

/-- `u = 1/17`：对 `e ≥ 3/25` 恒正（阈值 `e ≈ 0.11687`）。 -/
theorem critic_pos_oneSeventeenth {e : ℝ} (he : 3 / 25 ≤ e) :
    0 < (criticPoly e).eval (1 / 17) := by
  rw [critic_eval_oneSeventeenth]
  linarith

/-- `u = 1/16`：对 `e ≤ 1/8` 恒负（阈值 `e ≈ 0.12549`）。 -/
theorem critic_neg_oneSixteenth {e : ℝ} (he : e ≤ 1 / 8) :
    (criticPoly e).eval (1 / 16) < 0 := by
  rw [critic_eval_oneSixteenth]
  linarith

/-- `u = 5/7`：对 `e ≥ 3/25` 恒负（阈值 `e ≈ 0.05495`）。 -/
theorem critic_neg_fiveSeventh {e : ℝ} (he : 3 / 25 ≤ e) :
    (criticPoly e).eval (5 / 7) < 0 := by
  rw [critic_eval_fiveSeventh]
  linarith

/-- `u = 3/4`：对 `e < 3/11` 恒正。 -/
theorem critic_pos_threeQuarter {e : ℝ} (he : e < 3 / 11) :
    0 < (criticPoly e).eval (3 / 4) := by
  rw [critic_eval_threeQuarter]
  linarith

/-! ### 四、装配：区间序与 `Icc → Ioo` -/

/-- 五个端点的严格递增链，三区间因此互不相交。 -/
theorem brackets_strictly_ordered :
    ((-3 / 4 : ℝ) < -2 / 3 ∧ (-2 / 3 : ℝ) < 1 / 17 ∧ (1 / 17 : ℝ) < 1 / 16 ∧
      (1 / 16 : ℝ) < 5 / 7 ∧ (5 / 7 : ℝ) < 3 / 4) := by
  norm_num

/-- **端点非根 ⟹ 开区间的左端**：`p.eval a ≠ 0` 与 `r ∈ [a,b]`、`p.eval r = 0` 给 `a < r`。 -/
theorem lt_left_of_mem_Icc_of_eval_ne {p : ℝ[X]} {a b r : ℝ} (ha : p.eval a ≠ 0)
    (hr : r ∈ Set.Icc a b) (hr0 : p.eval r = 0) : a < r := by
  rcases lt_or_eq_of_le hr.1 with h | h
  · exact h
  · exfalso
    have : p.eval a = 0 := by rw [h]; exact hr0
    exact ha this

/-- **端点非根 ⟹ 开区间的右端**：对称版。 -/
theorem lt_right_of_mem_Icc_of_eval_ne {p : ℝ[X]} {a b r : ℝ} (hb : p.eval b ≠ 0)
    (hr : r ∈ Set.Icc a b) (hr0 : p.eval r = 0) : r < b := by
  rcases lt_or_eq_of_le hr.2 with h | h
  · exact h
  · exfalso
    have : p.eval b = 0 := by rw [← h]; exact hr0
    exact hb this

/-- **`Icc → Ioo` 合成版**：两端都非根时，根落在开区间。 -/
theorem mem_Ioo_of_mem_Icc_of_eval_ne {p : ℝ[X]} {a b r : ℝ} (ha : p.eval a ≠ 0)
    (hb : p.eval b ≠ 0) (hr : r ∈ Set.Icc a b) (hr0 : p.eval r = 0) :
    r ∈ Set.Ioo a b :=
  ⟨lt_left_of_mem_Icc_of_eval_ne ha hr hr0, lt_right_of_mem_Icc_of_eval_ne hb hr hr0⟩

/-! ### 五、主定理：三分区各恰含一根 -/

/-- **三根夹逼**：`e ∈ [3/25, 1/8]` 时 `criticPoly e` 在三个互不相交的有理区间
`(−3/4,−2/3)`、`(1/17,1/16)`、`(5/7,3/4)` 内各恰有一个实根，且三根互异。

「恰一个」在本条只兑现**至少一个**（介值）；「最多一个」由 §六的 `card = 3` 与互异性合并给出。 -/
theorem cubic_three_real_roots {e : ℝ} (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8) :
    ∃ r1 r2 r3 : ℝ,
      r1 ∈ Set.Ioo (-3 / 4) (-2 / 3) ∧ r2 ∈ Set.Ioo (1 / 17) (1 / 16) ∧
        r3 ∈ Set.Ioo (5 / 7) (3 / 4) ∧ r1 ≠ r2 ∧ r2 ≠ r3 ∧ r1 ≠ r3 ∧
        (criticPoly e).eval r1 = 0 ∧ (criticPoly e).eval r2 = 0 ∧
        (criticPoly e).eval r3 = 0 := by
  classical
  have h0 : 0 ≤ e := le_trans (by norm_num) hlo
  have he49 : e < 4 / 9 := lt_of_le_of_lt hhi (by norm_num)
  have he311 : e < 3 / 11 := lt_of_le_of_lt hhi (by norm_num)
  have ha : (criticPoly e).eval (-3 / 4) < 0 := critic_neg_negThreeQuarter h0
  have hb : 0 < (criticPoly e).eval (-2 / 3) := critic_pos_negTwoThird he49
  have hc : 0 < (criticPoly e).eval (1 / 17) := critic_pos_oneSeventeenth hlo
  have hd : (criticPoly e).eval (1 / 16) < 0 := critic_neg_oneSixteenth hhi
  have he : (criticPoly e).eval (5 / 7) < 0 := critic_neg_fiveSeventh hlo
  have hf : 0 < (criticPoly e).eval (3 / 4) := critic_pos_threeQuarter he311
  obtain ⟨r1, hr1mem, hr1⟩ :=
    exists_root_of_eval_neg_of_eval_pos (show (-3 / 4 : ℝ) ≤ -2 / 3 by linarith) ha hb
  obtain ⟨r2, hr2mem, hr2⟩ :=
    exists_root_of_eval_pos_of_eval_neg (show (1 / 17 : ℝ) ≤ 1 / 16 by norm_num) hc hd
  obtain ⟨r3, hr3mem, hr3⟩ :=
    exists_root_of_eval_neg_of_eval_pos (show (5 / 7 : ℝ) ≤ 3 / 4 by linarith) he hf
  have h1a : (criticPoly e).eval (-3 / 4) ≠ 0 := by
    rw [critic_eval_negThreeQuarter]; linarith
  have h1b : (criticPoly e).eval (-2 / 3) ≠ 0 := by
    rw [critic_eval_negTwoThird]; linarith
  have h2a : (criticPoly e).eval (1 / 17) ≠ 0 := by
    rw [critic_eval_oneSeventeenth]; linarith
  have h2b : (criticPoly e).eval (1 / 16) ≠ 0 := by
    rw [critic_eval_oneSixteenth]; linarith
  have h3a : (criticPoly e).eval (5 / 7) ≠ 0 := by
    rw [critic_eval_fiveSeventh]; linarith
  have h3b : (criticPoly e).eval (3 / 4) ≠ 0 := by
    rw [critic_eval_threeQuarter]; linarith
  refine ⟨r1, r2, r3, mem_Ioo_of_mem_Icc_of_eval_ne h1a h1b hr1mem hr1,
    mem_Ioo_of_mem_Icc_of_eval_ne h2a h2b hr2mem hr2,
    mem_Ioo_of_mem_Icc_of_eval_ne h3a h3b hr3mem hr3, ?_, ?_, ?_, hr1, hr2, hr3⟩
  · intro h
    linarith [hr1mem.2, hr2mem.1]
  · intro h
    linarith [hr2mem.2, hr3mem.1]
  · intro h
    linarith [hr1mem.2, hr3mem.1]

/-! ### 六、恰三根：`card = 3` -/

/-- **三根之集**：三个互异根构造出的 Finset 基数为 3（`card_insert_of_notMem` ＋ `card_pair`）。 -/
theorem card_three_set {r1 r2 r3 : ℝ} (h12 : r1 ≠ r2) (h23 : r2 ≠ r3) (h13 : r1 ≠ r3) :
    ({r1, r2, r3} : Finset ℝ).card = 3 := by
  classical
  have h1not : r1 ∉ ({r2, r3} : Finset ℝ) := by
    intro hmem
    rw [Finset.mem_insert, Finset.mem_singleton] at hmem
    rcases hmem with h | h
    · exact h12 h
    · exact h13 h
  rw [Finset.card_insert_of_notMem h1not, Finset.card_pair h23]

/-- **恰三根**：`e ∈ [3/25, 1/8]` 时 `criticPoly e` 在 ℝ 上恰有 3 个互异实根。 -/
theorem card_eq_three_critic {e : ℝ} (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8) :
    (distinctRoots (criticPoly e)).card = 3 := by
  classical
  obtain ⟨r1, r2, r3, hr1mem, hr2mem, hr3mem, h12, h23, h13, hr1, hr2, hr3⟩ :=
    cubic_three_real_roots hlo hhi
  have hne : criticPoly e ≠ 0 := criticPoly_ne_zero e
  have h3le : (criticPoly e).natDegree ≤ (distinctRoots (criticPoly e)).card := by
    have hsub : ({r1, r2, r3} : Finset ℝ) ⊆ distinctRoots (criticPoly e) := by
      intro x hx
      simp only [Finset.mem_insert, Finset.mem_singleton] at hx
      rcases hx with h | h | h
      · rw [h]; exact (mem_distinctRoots hne).mpr hr1
      · rw [h]; exact (mem_distinctRoots hne).mpr hr2
      · rw [h]; exact (mem_distinctRoots hne).mpr hr3
    have hle := Finset.card_le_card hsub
    rw [card_three_set h12 h23 h13] at hle
    rwa [criticPoly_natDegree]
  have hcard := eq_natDegree_of_natDegree_le_card (p := criticPoly e) h3le
  rwa [criticPoly_natDegree] at hcard

/-- **根必在三分区之一**：`e ∈ [3/25, 1/8]` 时，`criticPoly e` 的每一个实根落在
`(−3/4,−2/3) ∪ (1/17,1/16) ∪ (5/7,3/4)` 中。四根假设与 `card = 3` 矛盾。 -/
theorem no_root_outside_brackets {e : ℝ} (hlo : 3 / 25 ≤ e) (hhi : e ≤ 1 / 8) {u : ℝ}
    (hu : (criticPoly e).eval u = 0) (h1 : u ∉ Set.Ioo (-3 / 4) (-2 / 3))
    (h2 : u ∉ Set.Ioo (1 / 17) (1 / 16)) (h3 : u ∉ Set.Ioo (5 / 7) (3 / 4)) : False := by
  classical
  obtain ⟨r1, r2, r3, hr1mem, hr2mem, hr3mem, h12, h23, h13, hr1, hr2, hr3⟩ :=
    cubic_three_real_roots hlo hhi
  have hne : criticPoly e ≠ 0 := criticPoly_ne_zero e
  have hu1 : u ≠ r1 := by
    intro h
    exact h1 (by rw [h]; exact hr1mem)
  have hu2 : u ≠ r2 := by
    intro h
    exact h2 (by rw [h]; exact hr2mem)
  have hu3 : u ≠ r3 := by
    intro h
    exact h3 (by rw [h]; exact hr3mem)
  have h4 : 3 < (distinctRoots (criticPoly e)).card := by
    rw [Finset.three_lt_card]
    exact ⟨u, (mem_distinctRoots hne).mpr hu, r1, (mem_distinctRoots hne).mpr hr1,
      r2, (mem_distinctRoots hne).mpr hr2, r3, (mem_distinctRoots hne).mpr hr3,
      hu1, hu2, hu3, h12, h13, h23⟩
  have hc := card_eq_three_critic hlo hhi
  omega

/-! ### 七、两端实例（`norm_num` 闭判定） -/

/-- `e = 3/25 = 0.12`（`h` 下方端点）。 -/
theorem card_eq_three_at_lo : (distinctRoots (criticPoly (3 / 25))).card = 3 :=
  card_eq_three_critic (by norm_num) (by norm_num)

/-- `e = 1/8 = 0.125`（`h` 上方端点）。 -/
theorem card_eq_three_at_hi : (distinctRoots (criticPoly (1 / 8))).card = 3 :=
  card_eq_three_critic (by norm_num) (by norm_num)

end MUFPF.CubicCritical
