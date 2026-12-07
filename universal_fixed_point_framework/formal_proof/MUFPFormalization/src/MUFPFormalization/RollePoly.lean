import MUFPFormalization.RealRootCount
import MUFPFormalization.MixedQuarticCerts
import Mathlib.Analysis.Calculus.Deriv.MeanValue
import Mathlib.Analysis.Calculus.Deriv.Polynomial
import Mathlib.Tactic

/-!
# §252 T1 的剩余关口的改写：Rolle 回归、区间唯一根、四档精确化

## 一、推翻第 302 批的前提（本轮的首要结论）

第 302 批判定「本 toolchain 无 Rolle／MVT」，据此把 S3 的两根／零根两档记为**工具缺失**
（`Polynomial.differentiable`、`exists_root_derivative_between`、`exists_deriv_eq_zero` 全部
`unknown constant`）。第 304 批复核推翻该前提：在 `Mathlib.Analysis.Calculus.Deriv.MeanValue`
之下（注意：不是 `Mathlib.Analysis.Calculus.MeanValue`）

- `exists_deriv_eq_zero`（Rolle）**存在**；
- `exists_hasDerivAt_eq_slope`（MVT）**存在**；
- `Polynomial.differentiable`、`Polynomial.hasDerivAt`、`HasDerivAt.deriv` 也都在。

故第 302 批的 `unknown constant` 是**窄 import 的产物**，不是 Mathlib 缺失。这一条按「推翻旧前提」
规格记录：它不改变任何已机检结论的真值（§250／§251 的定理都是无条件正确的），只改变**缺口类型**
——从「工具缺失」降级为「工作量堆积」。

## 二、本条给出什么

1. `poly_rolle_between`：多项式版 Rolle（端点等值 ⟹ 开区间有临界点）。
2. `poly_mvt_slope`：多项式版中值定理（斜率型）。
3. `exists_unique_root_Ioo_of_mul_neg`（及两个定型）：端点异号 ＋ 开区间无临界点 ⟹ **恰一根**。
   这是「单调段至多一根」的机检形式，也是后续两档／零档唯一的通用工具。
4. `mixedShift_natDegree`、`card_eq_four_mixed`：把 §251 的四根**下界**升为**恰四根**
   （下界 4 加上 `distinctRoots_card_le_natDegree` 的上界 4）。

## 三、本条**不给**的部分（下一次的落点）

- 零根侧（`q > q₁` ⟹ 无实根）与两根侧（`q₂ < q < q₁` ⟹ 恰两根）仍**不给**：两档的真阈值是
  `∏' = 4u³ − 3e u² − 2u + e` 的三次零点上的谷值，需要把三次式的三个实根用有理区间卡住，
  再用 §252.3 的唯一根定理逐段判决。这是下一批的对象，不是本条。
- 故 T1 仍不划掉、S3 仍不清偿。
-/

namespace MUFPF.RollePoly

open Polynomial
open MUFPF.RealRootCount
open MUFPF.MixedQuarticCerts

/-! ### 一、Rolle 与中值定理（多项式版） -/

theorem poly_rolle_between {p : ℝ[X]} {a b : ℝ} (hab : a < b) (h : p.eval a = p.eval b) :
    ∃ c ∈ Set.Ioo a b, (derivative p).eval c = 0 := by
  have hcont : ContinuousOn (fun x => p.eval x) (Set.Icc a b) := p.continuousOn
  obtain ⟨c, hc, hd⟩ := exists_deriv_eq_zero hab hcont h
  have hbr : deriv (fun x => p.eval x) c = (derivative p).eval c := (p.hasDerivAt c).deriv
  exact ⟨c, hc, by rw [← hbr]; exact hd⟩

theorem poly_mvt_slope {p : ℝ[X]} {a b : ℝ} (hab : a < b) :
    ∃ c ∈ Set.Ioo a b, (derivative p).eval c = (p.eval b - p.eval a) / (b - a) := by
  have hcont : ContinuousOn (fun x => p.eval x) (Set.Icc a b) := p.continuousOn
  have hder : ∀ x ∈ Set.Ioo a b, HasDerivAt (fun y => p.eval y) ((derivative p).eval x) x :=
    fun x _ => p.hasDerivAt x
  obtain ⟨c, hc, hd⟩ :=
    exists_hasDerivAt_eq_slope (fun x => p.eval x) (fun x => (derivative p).eval x) hab hcont hder
  exact ⟨c, hc, hd⟩

/-! ### 二、区间唯一根（单调段的「至多一根」） -/

/-- 端点「左负右正」＋ 开区间无临界点 ⟹ 开区间内**恰有一根**。 -/
theorem exists_unique_root_Ioo_neg_pos {p : ℝ[X]} {a b : ℝ} (hab : a < b)
    (ha : p.eval a < 0) (hb : 0 < p.eval b)
    (hcrit : ∀ x ∈ Set.Ioo a b, (derivative p).eval x ≠ 0) :
    ∃! r : ℝ, r ∈ Set.Ioo a b ∧ p.eval r = 0 := by
  obtain ⟨r, hrI, hr0⟩ := exists_root_of_eval_neg_of_eval_pos (le_of_lt hab) ha hb
  have hane : a ≠ r := by
    intro h
    rw [← h] at hr0
    linarith
  have hrne : r ≠ b := by
    intro h
    rw [h] at hr0
    linarith
  have hra : a < r := lt_of_le_of_ne hrI.1 hane
  have hrb : r < b := lt_of_le_of_ne hrI.2 hrne
  refine ⟨r, ⟨⟨hra, hrb⟩, hr0⟩, ?_⟩
  rintro y ⟨⟨hya, hyb⟩, hy0⟩
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · obtain ⟨c, hc, hcz⟩ := poly_rolle_between hlt (by rw [hr0, hy0])
    exact hcrit c ⟨by linarith [hra, hrb, hya, hyb, hlt, hc.1],
      by linarith [hra, hrb, hya, hyb, hlt, hc.2]⟩ hcz
  · obtain ⟨c, hc, hcz⟩ := poly_rolle_between hlt (by rw [hr0, hy0])
    exact hcrit c ⟨by linarith [hra, hrb, hya, hyb, hlt, hc.1],
      by linarith [hra, hrb, hya, hyb, hlt, hc.2]⟩ hcz

/-- 端点「左正右负」＋ 开区间无临界点 ⟹ 开区间内**恰有一根**。 -/
theorem exists_unique_root_Ioo_pos_neg {p : ℝ[X]} {a b : ℝ} (hab : a < b)
    (ha : 0 < p.eval a) (hb : p.eval b < 0)
    (hcrit : ∀ x ∈ Set.Ioo a b, (derivative p).eval x ≠ 0) :
    ∃! r : ℝ, r ∈ Set.Ioo a b ∧ p.eval r = 0 := by
  obtain ⟨r, hrI, hr0⟩ := exists_root_of_eval_pos_of_eval_neg (le_of_lt hab) ha hb
  have hane : a ≠ r := by
    intro h
    rw [← h] at hr0
    linarith
  have hrne : r ≠ b := by
    intro h
    rw [h] at hr0
    linarith
  have hra : a < r := lt_of_le_of_ne hrI.1 hane
  have hrb : r < b := lt_of_le_of_ne hrI.2 hrne
  refine ⟨r, ⟨⟨hra, hrb⟩, hr0⟩, ?_⟩
  rintro y ⟨⟨hya, hyb⟩, hy0⟩
  by_contra hne
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · obtain ⟨c, hc, hcz⟩ := poly_rolle_between hlt (by rw [hr0, hy0])
    exact hcrit c ⟨by linarith [hra, hrb, hya, hyb, hlt, hc.1],
      by linarith [hra, hrb, hya, hyb, hlt, hc.2]⟩ hcz
  · obtain ⟨c, hc, hcz⟩ := poly_rolle_between hlt (by rw [hr0, hy0])
    exact hcrit c ⟨by linarith [hra, hrb, hya, hyb, hlt, hc.1],
      by linarith [hra, hrb, hya, hyb, hlt, hc.2]⟩ hcz

/-- 端点乘积为负（异号）＋ 开区间无临界点 ⟹ 开区间内**恰有一根**。 -/
theorem exists_unique_root_Ioo_of_mul_neg {p : ℝ[X]} {a b : ℝ} (hab : a < b)
    (hneg : p.eval a * p.eval b < 0)
    (hcrit : ∀ x ∈ Set.Ioo a b, (derivative p).eval x ≠ 0) :
    ∃! r : ℝ, r ∈ Set.Ioo a b ∧ p.eval r = 0 := by
  have hane : p.eval a ≠ 0 := by
    intro h
    rw [h, zero_mul] at hneg
    exact absurd hneg (lt_irrefl 0)
  rcases lt_or_gt_of_ne hane with hlt | hgt
  · have hbpos : 0 < p.eval b := by nlinarith [hneg, hlt]
    exact exists_unique_root_Ioo_neg_pos hab hlt hbpos hcrit
  · have hbneg : p.eval b < 0 := by nlinarith [hneg, hgt]
    exact exists_unique_root_Ioo_pos_neg hab hgt hbneg hcrit

/-! ### 三、把四根下界升为恰四根 -/

/-- `mixedShift` 的次数恒为 4（首项为 `X⁴`，与 `e`、`q` 无关）。 -/
theorem mixedShift_natDegree (e q : ℝ) : (mixedShift e q).natDegree = 4 := by
  rw [mixedShift, mixedBase]
  compute_degree!

/-- **恰四根**：§251 的证书窗口内，`f` 的互异实根数**恰为 4**（下界＋次数上界）。 -/
theorem card_eq_four_mixed {e q : ℝ} (he0 : 0 < e) (he : e < 1 / 2) (hq0 : 0 < q)
    (hq : q < min (20 / 81 + 10 * e / 27) (176400 / 707281 - 8400 * e / 24389)) :
    (distinctRoots (mixedShift e q)).card = 4 := by
  have h4 : 4 ≤ (distinctRoots (mixedShift e q)).card := four_le_card_mixed he0 he hq0 hq
  have hnd : (mixedShift e q).natDegree = 4 := mixedShift_natDegree e q
  have hle : (mixedShift e q).natDegree ≤ (distinctRoots (mixedShift e q)).card := by
    rw [hnd]; exact h4
  have hcard : (distinctRoots (mixedShift e q)).card = (mixedShift e q).natDegree :=
    eq_natDegree_of_natDegree_le_card hle
  rw [hcard, hnd]

/-- **单证书版的恰四根**：`e ∈ (1/100, 1/2)`、`0 < q < b₂(e)`。 -/
theorem card_eq_four_mixed_single {e q : ℝ} (he0 : 0 < e) (he1 : 1 / 100 < e)
    (he : e < 1 / 2) (hq0 : 0 < q) (hq : q < 176400 / 707281 - 8400 * e / 24389) :
    (distinctRoots (mixedShift e q)).card = 4 :=
  card_eq_four_mixed he0 he hq0
    (lt_min (lt_of_lt_of_le hq (binding_is_second he1)) hq)

theorem card_four_at_eighth :
    (distinctRoots (mixedShift (1 / 8) (1 / 5))).card = 4 :=
  card_eq_four_mixed_single (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

theorem card_four_near_h :
    (distinctRoots (mixedShift (3 / 25) (41 / 200))).card = 4 :=
  card_eq_four_mixed_single (by norm_num) (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)

end MUFPF.RollePoly
