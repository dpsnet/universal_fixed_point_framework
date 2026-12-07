import MUFPFormalization.RealRootCount
import Mathlib.Tactic

/-!
# §251 T1 的第二件：混型四次式 `∏(t−λᵢ) + q` 的**四根下界**（有理证书）

S3 的标的物是 §47／§71 的混型耦合特征式

  `f(t) = t(t−1)(t−2)(t−(1+e)) + q`,   `q = (gk)² > 0`,

层值 `λ = (0, 1, 1+e, 2)`。`q > 0` 使四个实线性因子**不再分解**，故 §250 的因子分解路线对它无效
（那条路线只给得出「至多 4」）。本条走另一条：**有理证书**——在 `∏(t−λᵢ)` 的两个「谷」里各取
一个**有理点**，只要该点的值比 `−q` 更深，配上四个肩点 `f(λᵢ) = q > 0`，就有四次变号 → 四根。

## 为什么这是「下界」而不是「判决」

谷底（`∏` 在谷上的最小值）才是真阈值（§202.4 的 `q₁ = 0.2935559`、`q₂ = 0.2073840`）。
谷底落在 `∏'` 的零点上（三次式），**没有有理表达**；任何有理点的值都**严格浅于**谷底，
故本条的证书窗口必然**严格窄于**真实四根窗。这不是技术缺陷，是结构性的。

具体取点（`u = t − 1` 坐标，`g(u) = u(u²−1)(u−e) = u⁴ − e u³ − u² + e u`）：

| 谷 | 取点 | `∏` 在该点的值 | 证书（对 `e` 线性） |
|---|---|---|---|
| 一 `(−1,0)` | `u = −2/3` ⟹ `t = 1/3` | `−(20/81 + 10e/27)` | `b₁(e) = 20/81 + 10e/27` |
| 二 `(e,1)` | `u = 21/29` ⟹ `t = 50/29` | `−176400/707281 + 8400e/24389` | `b₂(e) = 176400/707281 − 8400e/24389` |

`b₂` 在 `e = h = 0.1220085` 上给 `0.207383964`，比真阈值 `q₂ = 0.207384025` 只低 `6.1e-8`；
`b₁` 在同点给 `0.2921019`，比 `q₁` 低 `1.45e-3`。故 `e > 1/100` 时 `b₂` 是**较紧**的那一侧。

## 本条**不给**的部分

- **不给零根侧**（`q > q₁` ⟹ 无实根）：需两个谷的**最小值**，即必须过 `∏'` 的三次零点，
  正是本 toolchain 无 Rolle／MVT 真正卡住的地方。
- **不给两根侧**（`q₂ < q < q₁` ⟹ 恰两根）：两侧各缺一条上界工具。
- 故 S3 仍**不清偿**。
-/

namespace MUFPF.MixedQuarticCerts

open Polynomial
open MUFPF.RealRootCount

/-! ### 一、多项式与点值 -/

/-- 四因子乘积 `t(t−1)(t−2)(t−(1+e))`。 -/
noncomputable def mixedBase (e : ℝ) : ℝ[X] := X * (X - C 1) * (X - C 2) * (X - C (1 + e))

/-- 混型耦合特征式 `∏(t−λᵢ) + q`。 -/
noncomputable def mixedShift (e q : ℝ) : ℝ[X] := mixedBase e + C q

theorem mixedBase_eval (e t : ℝ) :
    (mixedBase e).eval t = t * (t - 1) * (t - 2) * (t - (1 + e)) := by
  simp [mixedBase]

theorem mixedShift_eval (e q t : ℝ) :
    (mixedShift e q).eval t = t * (t - 1) * (t - 2) * (t - (1 + e)) + q := by
  rw [mixedShift, Polynomial.eval_add, Polynomial.eval_C, mixedBase_eval]

/-- 四个肩点：层值处的值恰为 `q`。 -/
theorem mixedShift_eval_zero (e q : ℝ) : (mixedShift e q).eval 0 = q := by
  rw [mixedShift_eval]; ring

theorem mixedShift_eval_one (e q : ℝ) : (mixedShift e q).eval 1 = q := by
  rw [mixedShift_eval]; ring

theorem mixedShift_eval_two (e q : ℝ) : (mixedShift e q).eval 2 = q := by
  rw [mixedShift_eval]; ring

theorem mixedShift_eval_left (e q : ℝ) : (mixedShift e q).eval (1 + e) = q := by
  rw [mixedShift_eval]; ring

/-- 谷一证书点 `t = 1/3`：`f = q − (20/81 + 10e/27)`。 -/
theorem mixedShift_eval_third (e q : ℝ) :
    (mixedShift e q).eval (1 / 3) = q - (20 / 81 + 10 * e / 27) := by
  rw [mixedShift_eval]; ring

/-- 谷二证书点 `t = 50/29`：`f = q − (176400/707281 − 8400e/24389)`。 -/
theorem mixedShift_eval_fifty (e q : ℝ) :
    (mixedShift e q).eval (50 / 29) = q - (176400 / 707281 - 8400 * e / 24389) := by
  rw [mixedShift_eval]; ring

/-! ### 二、装配工具 -/

/-- 非零性：若 `f(0) = q > 0` 则多项式非零（`mem_distinctRoots` 需要它）。 -/
theorem mixedShift_ne_zero {e q : ℝ} (hq0 : 0 < q) : mixedShift e q ≠ 0 := by
  intro h
  have hz := mixedShift_eval_zero e q
  rw [h] at hz
  simp at hz
  linarith

/-- **共端点去重**：`a ≤ b ≤ c`、`a` 是根、`b` 处不为根 ⟹ `a ≠ c`。
这正是「相邻区间共享端点」时的去重依据（不依赖缺失的 `Finset.card_insert_of_not_mem`）。 -/
theorem ne_of_mid_nonzero {p : ℝ[X]} {a b : ℝ} (ha : p.eval a = 0)
    (hab : a ≤ b) {c : ℝ} (hbc : b ≤ c) (hb : p.eval b ≠ 0) : a ≠ c := by
  intro h
  have hba : b = a := le_antisymm (by rw [← h] at hbc; exact hbc) hab
  rw [hba] at hb
  exact hb ha

/-! ### 三、主定理：证书窗口内至少有四根 -/

/-- **四根下界（双证书版）**：`0 < e < 1/2`、`0 < q`，且 `q` 同时低于两条证书，
则 `f` 至少有 4 个互异实根。

四个见证由介值取根给出（不显式求解）：
`r₁ ∈ [0, 1/3]`、`r₂ ∈ [1/3, 1]`、`r₃ ∈ [1+e, 50/29]`、`r₄ ∈ [50/29, 2]`；
互异性由「区间严格分离」与「共端点非根」两条给出。 -/
theorem four_le_card_mixed {e q : ℝ} (he0 : 0 < e) (he : e < 1 / 2) (hq0 : 0 < q)
    (hq : q < min (20 / 81 + 10 * e / 27) (176400 / 707281 - 8400 * e / 24389)) :
    4 ≤ (distinctRoots (mixedShift e q)).card := by
  classical
  have hb1 : q < 20 / 81 + 10 * e / 27 := lt_of_lt_of_le hq (min_le_left _ _)
  have hb2 : q < 176400 / 707281 - 8400 * e / 24389 := lt_of_lt_of_le hq (min_le_right _ _)
  have hmid : (1 + e : ℝ) ≤ 50 / 29 := by
    have he' : e ≤ 21 / 29 := le_of_lt (lt_of_lt_of_le he (by norm_num))
    linarith
  have hne : mixedShift e q ≠ 0 := mixedShift_ne_zero (e := e) hq0
  have h0 : (mixedShift e q).eval 0 = q := mixedShift_eval_zero e q
  have h1 : (mixedShift e q).eval 1 = q := mixedShift_eval_one e q
  have h2 : (mixedShift e q).eval 2 = q := mixedShift_eval_two e q
  have hl : (mixedShift e q).eval (1 + e) = q := mixedShift_eval_left e q
  have h3 : (mixedShift e q).eval (1 / 3) = q - (20 / 81 + 10 * e / 27) :=
    mixedShift_eval_third e q
  have h5 : (mixedShift e q).eval (50 / 29) = q - (176400 / 707281 - 8400 * e / 24389) :=
    mixedShift_eval_fifty e q
  have h3neg : (mixedShift e q).eval (1 / 3) < 0 := by rw [h3]; linarith
  have h5neg : (mixedShift e q).eval (50 / 29) < 0 := by rw [h5]; linarith
  have h3ne : (mixedShift e q).eval (1 / 3) ≠ 0 := by rw [h3]; linarith
  have h5ne : (mixedShift e q).eval (50 / 29) ≠ 0 := by rw [h5]; linarith
  obtain ⟨r1, hr1mem, hr1⟩ :=
    exists_root_of_eval_pos_of_eval_neg (show (0 : ℝ) ≤ 1 / 3 by norm_num)
      (by rw [h0]; exact hq0) h3neg
  obtain ⟨r2, hr2mem, hr2⟩ :=
    exists_root_of_eval_neg_of_eval_pos (show (1 / 3 : ℝ) ≤ 1 by norm_num)
      h3neg (by rw [h1]; exact hq0)
  obtain ⟨r3, hr3mem, hr3⟩ :=
    exists_root_of_eval_pos_of_eval_neg hmid (by rw [hl]; exact hq0) h5neg
  obtain ⟨r4, hr4mem, hr4⟩ :=
    exists_root_of_eval_neg_of_eval_pos (show (50 / 29 : ℝ) ≤ 2 by norm_num)
      h5neg (by rw [h2]; exact hq0)
  have b1hi : r1 ≤ 1 / 3 := hr1mem.2
  have b2lo : (1 / 3 : ℝ) ≤ r2 := hr2mem.1
  have b2hi : r2 ≤ 1 := hr2mem.2
  have b3lo : 1 + e ≤ r3 := hr3mem.1
  have b3hi : r3 ≤ 50 / 29 := hr3mem.2
  have b4lo : (50 / 29 : ℝ) ≤ r4 := hr4mem.1
  have n12 : r1 ≠ r2 := ne_of_mid_nonzero hr1 b1hi b2lo h3ne
  have n13 : r1 ≠ r3 := by intro h; linarith
  have n14 : r1 ≠ r4 := by intro h; linarith
  have n23 : r2 ≠ r3 := by intro h; linarith
  have n24 : r2 ≠ r4 := by intro h; linarith
  have n34 : r3 ≠ r4 := ne_of_mid_nonzero hr3 b3hi b4lo h5ne
  have hcard : 3 < (distinctRoots (mixedShift e q)).card := by
    rw [Finset.three_lt_card]
    exact ⟨r1, (mem_distinctRoots hne).mpr hr1,
      r2, (mem_distinctRoots hne).mpr hr2,
      r3, (mem_distinctRoots hne).mpr hr3,
      r4, (mem_distinctRoots hne).mpr hr4,
      n12, n13, n14, n23, n24, n34⟩
  omega

/-- **较紧的那一侧**：`e > 1/100` 时 `b₂(e) ≤ b₁(e)`，故 `q < b₂` 单独就够。 -/
theorem binding_is_second {e : ℝ} (he : 1 / 100 < e) :
    176400 / 707281 - 8400 * e / 24389 ≤ 20 / 81 + 10 * e / 27 := by
  linarith

/-- **四根下界（单证书版）**：`e ∈ (1/100, 1/2)`、`0 < q < b₂(e)`。 -/
theorem four_le_card_mixed_single {e q : ℝ} (he0 : 0 < e) (he1 : 1 / 100 < e)
    (he : e < 1 / 2) (hq0 : 0 < q) (hq : q < 176400 / 707281 - 8400 * e / 24389) :
    4 ≤ (distinctRoots (mixedShift e q)).card :=
  four_le_card_mixed he0 he hq0 (lt_min (lt_of_lt_of_le hq (binding_is_second he1)) hq)

/-! ### 四、具体实例（`norm_num` 闭判定） -/

/-- `e = 1/8`、`q = 1/5`（`b₂ = 0.206348 > 0.2`）。 -/
theorem instance_at_eighth : 4 ≤ (distinctRoots (mixedShift (1 / 8) (1 / 5))).card :=
  four_le_card_mixed_single (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

/-- `e = 3/25`（贴近 `h = 0.1220085`）、`q = 41/200 = 0.205`。 -/
theorem instance_near_h : 4 ≤ (distinctRoots (mixedShift (3 / 25) (41 / 200))).card :=
  four_le_card_mixed_single (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

end MUFPF.MixedQuarticCerts
