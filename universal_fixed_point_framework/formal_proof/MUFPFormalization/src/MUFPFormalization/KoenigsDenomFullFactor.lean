/-
  MUFPF · 第 355 批：两侧合并的**单条全因子式**（`KoenigsDenomFullFactor`）

第 352 批把 `X^k − 1` 拆成 `(X − 1) · geomPoly k`，第 354 批把偶档再拆成
`(X + 1) · (−altPoly k)`。两批都成立，但**从未写成一条**——本批补这一条：

  `cDenPoly n = (X − 1)^(n−1) · ((X + 1)^((n−1)/2) · (X^(n−1) · qProd (n−1)))`

关键是偶档要**同时**提出 `(X − 1)` 与 `(X + 1)`：`X^(2t) − 1 = (X − 1)(X + 1) · sqPoly t`，
其中 `sqPoly t = ∑_{i<t} X^(2i)`（偶次幂和）。这一条不需要除法，也不需要 `(X − 1)` 可逆：
`sqPoly t * (X² − 1) = X^(2t) − 1` 直接来自 `geom_sum_mul (x := X²)`。

于是每个因子 `X^(m+1) − 1` 都写成 `(X − 1) · cmbG m`（`cmbG m` 偶档带 `X + 1`），
乘积就同时显影两束：`(X − 1)` 恰 `n − 1` 个（每因子一个），`(X + 1)` 恰 `⌊(n−1)/2⌋` 个
（第 354 批的计数桥）。余因子 `X^(n−1) · qProd` 在 `±1` 处**都不为零**，
故它不再被 `X − 1` 或 `X + 1` 整除——两侧的「阶恰」现在可以同时读出。

诚实标价：仍不引 `rootMultiplicity`（阶是整除形态）；余因子的 `natDegree` 不在本批；
复域、`n ≥ 15`、`ℚ[a]` 的 `IsCoprime`、分子对象 `p_n` 亦不在本批。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFactor
import MUFPFormalization.KoenigsDenomNegOrder

namespace MUFPF.KoenigsDenomFullFactor

open Polynomial MUFPF.KoenigsDenomFactor MUFPF.KoenigsDenomPoly MUFPF.KoenigsDenomNegOrder

/-- 偶次幂和 `∑_{i<t} X^(2i)`。 -/
noncomputable def sqPoly (t : ℕ) : Polynomial ℝ := ∑ i ∈ Finset.range t, (X : Polynomial ℝ) ^ (2 * i)

/-- `(−1)^(2i) = 1`（偶次幂）。 -/
theorem neg_one_pow_two_mul (i : ℕ) : (-1 : ℝ) ^ (2 * i) = 1 := by
  rw [pow_mul]
  norm_num

/-- **偶档的联合提公因子**：`sqPoly t * (X² − 1) = X^(2t) − 1`（几何和，`x := X²`）。 -/
theorem sqPoly_mul_sq_sub_one (t : ℕ) :
    sqPoly t * ((X : Polynomial ℝ) ^ 2 - 1) = (X : Polynomial ℝ) ^ (2 * t) - 1 := by
  have h := geom_sum_mul ((X : Polynomial ℝ) ^ 2) t
  simpa only [pow_mul, sqPoly] using h

/-- `sqPoly t` 在任意点的值。 -/
theorem sqPoly_eval (t : ℕ) (a : ℝ) :
    (sqPoly t).eval a = ∑ i ∈ Finset.range t, a ^ (2 * i) := by
  simp only [sqPoly, eval_finsetSum, eval_pow, eval_X]

/-- `sqPoly t` 在 `1` 处的值 = `t`。 -/
theorem sqPoly_eval_one (t : ℕ) : (sqPoly t).eval 1 = (t : ℝ) := by
  simp only [sqPoly, eval_finsetSum, eval_pow, eval_X]
  simp

/-- `sqPoly t` 在 `−1` 处的值 = `t`（每个偶次项为 1）。 -/
theorem sqPoly_eval_neg_one (t : ℕ) : (sqPoly t).eval (-1) = (t : ℝ) := by
  simp only [sqPoly, eval_finsetSum, eval_pow, eval_X, neg_one_pow_two_mul]
  simp

/-- 偶档单因子：`X^(2t) − 1 = (X − 1) · ((X + 1) · sqPoly t)`。 -/
theorem even_factor_joint (t : ℕ) :
    (X : Polynomial ℝ) ^ (2 * t) - 1
      = ((X : Polynomial ℝ) - 1) * (((X : Polynomial ℝ) + 1) * sqPoly t) := by
  rw [← sqPoly_mul_sq_sub_one t]
  ring

/-- 正支选出器：偶档取 `X + 1`，奇档取 `1`。 -/
noncomputable def posF (m : ℕ) : Polynomial ℝ :=
  if Even (m + 1) then ((X : Polynomial ℝ) + 1) else 1

/-- 余因子因子：偶档取 `sqPoly ((m+1)/2)`，奇档取 `geomPoly (m+1)`。 -/
noncomputable def qF (m : ℕ) : Polynomial ℝ :=
  if Even (m + 1) then sqPoly ((m + 1) / 2) else geomPoly (m + 1)

/-- 合并侧余因子乘积 `∏_{m<N} qF m`。 -/
noncomputable def qProd (N : ℕ) : Polynomial ℝ := ∏ m ∈ Finset.range N, qF m

/-- `posF` 的定义展开（`rfl`）。 -/
theorem posF_def (m : ℕ) :
    posF m = if Even (m + 1) then ((X : Polynomial ℝ) + 1) else 1 := rfl

/-- `qF` 的定义展开（`rfl`）。 -/
theorem qF_def (m : ℕ) :
    qF m = if Even (m + 1) then sqPoly ((m + 1) / 2) else geomPoly (m + 1) := rfl

/-- 合并侧的**单因子**（`(X − 1)` 提到外面）：`cmbG m := if Even (m+1) then (X+1)·sqPoly ((m+1)/2) else geomPoly (m+1)`。 -/
noncomputable def cmbG (m : ℕ) : Polynomial ℝ :=
  if Even (m + 1) then ((X : Polynomial ℝ) + 1) * sqPoly ((m + 1) / 2) else geomPoly (m + 1)

/-- `cmbG` 的定义展开（`rfl`）。 -/
theorem cmbG_def (m : ℕ) :
    cmbG m = if Even (m + 1) then ((X : Polynomial ℝ) + 1) * sqPoly ((m + 1) / 2)
      else geomPoly (m + 1) := rfl

/-- `cmbG` 与两束因子的关系：`cmbG m = posF m · qF m`。 -/
theorem cmbG_split (m : ℕ) : cmbG m = posF m * qF m := by
  rw [cmbG_def, posF_def, qF_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h, ite_eq_left h, ite_eq_left h]
  · rw [ite_eq_right h, ite_eq_right h, ite_eq_right h]
    ring

/-- 完整因子 `cmbF m = (X − 1) · cmbG m`。 -/
noncomputable def cmbF (m : ℕ) : Polynomial ℝ := ((X : Polynomial ℝ) - 1) * cmbG m

/-- **单因子恒等式**：`cmbF m = X^(m+1) − 1`（奇档走 `geomPoly`，偶档走 `sqPoly`）。 -/
theorem cmbF_eq (m : ℕ) : cmbF m = (X : Polynomial ℝ) ^ (m + 1) - 1 := by
  rw [cmbF, cmbG_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h]
    have hd : 2 * ((m + 1) / 2) = m + 1 := Nat.mul_div_cancel' (even_iff_two_dvd.mp h)
    have hexp : (X : Polynomial ℝ) ^ (m + 1) = (X : Polynomial ℝ) ^ (2 * ((m + 1) / 2)) := by
      rw [hd]
    rw [hexp, even_factor_joint]
  · rw [ite_eq_right h, ← geomPoly_mul_sub_one (m + 1), mul_comm]

/-- 合并侧余因子乘积 `∏_{m<N} cmbG m`。 -/
noncomputable def mixedProd (N : ℕ) : Polynomial ℝ := ∏ m ∈ Finset.range N, cmbG m

/-- **乘积级**：`∏ cmbF = (X − 1)^N · mixedProd N`（每个因子恰含一个 `X − 1`）。 -/
theorem prod_cmbF (N : ℕ) :
    (∏ m ∈ Finset.range N, cmbF m) = ((X : Polynomial ℝ) - 1) ^ N * mixedProd N := by
  simp only [cmbF, mixedProd]
  rw [Finset.prod_mul_distrib, Finset.prod_const, Finset.card_range]

/-- 原始因子乘积与 `cmbF` 乘积相等。 -/
theorem rawProd_eq (N : ℕ) :
    (∏ m ∈ Finset.range N, ((X : Polynomial ℝ) ^ (m + 1) - 1)) = ∏ m ∈ Finset.range N, cmbF m :=
  Finset.prod_congr rfl (fun m _ => (cmbF_eq m).symm)

/-- **分母的双束因子化（尚未合并计数）**：`cDenPoly n = (X − 1)^(n−1) · (X^(n−1) · mixedProd (n−1))`。 -/
theorem cDenPoly_full (n : ℕ) :
    cDenPoly n
      = ((X : Polynomial ℝ) - 1) ^ (n - 1) * ((X : Polynomial ℝ) ^ (n - 1) * mixedProd (n - 1)) := by
  unfold cDenPoly
  rw [rawProd_eq (n - 1), prod_cmbF (n - 1)]
  ring

/-- **正支计数**：`∏_{m<N} posF m = (X + 1)^{#{m<N | Even (m+1)}}`（递推 ＋ 计数步）。 -/
theorem prod_posF (N : ℕ) :
    (∏ m ∈ Finset.range N, posF m)
      = ((X : Polynomial ℝ) + 1) ^ ((Finset.range N).filter (fun m => Even (m + 1))).card := by
  induction N with
  | zero => simp [posF_def]
  | succ N ih =>
    rw [Finset.prod_range_succ posF N, ih, card_step N]
    by_cases h : Even (N + 1)
    · rw [ite_eq_left h, posF_def, ite_eq_left h, pow_succ]
    · rw [ite_eq_right h, Nat.add_zero, posF_def, ite_eq_right h, mul_one]

/-- 余因子乘积拆成两束：`mixedProd N = (∏ posF) · (∏ qF)`。 -/
theorem mixedProd_split (N : ℕ) :
    mixedProd N
      = (∏ m ∈ Finset.range N, posF m) * (∏ m ∈ Finset.range N, qF m) := by
  have hrw : mixedProd N = ∏ m ∈ Finset.range N, (posF m * qF m) := by
    simp only [mixedProd]
    exact Finset.prod_congr rfl (fun m _ => cmbG_split m)
  rw [hrw, Finset.prod_mul_distrib]

/-- **单条全因子式**：两束因子同时显影，剩余部分是 `X^(n−1) · qProd (n−1)`。 -/
theorem cDenPoly_fullOrder (n : ℕ) :
    cDenPoly n
      = ((X : Polynomial ℝ) - 1) ^ (n - 1)
        * (((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2)
          * ((X : Polynomial ℝ) ^ (n - 1) * qProd (n - 1))) := by
  rw [cDenPoly_full n, mixedProd_split (n - 1), prod_posF (n - 1), card_odd_range (n - 1)]
  simp only [qProd]
  ring

/-- `geomPoly k` 在 `−1` 处的值 = `1`（`k` 奇）。 -/
theorem geomPoly_eval_neg_one {k : ℕ} (h : ¬ Even k) : (geomPoly k).eval (-1) = 1 := by
  have hg := congrArg (fun p : Polynomial ℝ => p.eval (-1)) (geomPoly_mul_sub_one k)
  simp only [eval_mul, eval_sub, eval_pow, eval_X, eval_one] at hg
  have hp : (-1 : ℝ) ^ k = -1 := by
    rw [Odd.neg_pow (Nat.not_even_iff_odd.mp h) (1 : ℝ)]
    simp
  rw [hp] at hg
  linarith

/-- `qF m` 在 `1` 处不为零。 -/
theorem qF_eval_one_ne_zero (m : ℕ) : (qF m).eval 1 ≠ 0 := by
  rw [qF_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h, sqPoly_eval_one]
    intro hz
    have hd : 2 * ((m + 1) / 2) = m + 1 := Nat.mul_div_cancel' (even_iff_two_dvd.mp h)
    have hz' : (m + 1) / 2 = 0 := Nat.cast_eq_zero.mp hz
    rw [hz'] at hd
    exact absurd hd.symm (Nat.succ_ne_zero m)
  · rw [ite_eq_right h, geomPoly_eval_one]
    intro hz
    exact absurd (Nat.cast_eq_zero.mp hz) (Nat.succ_ne_zero m)

/-- `qF m` 在 `−1` 处不为零。 -/
theorem qF_eval_neg_one_ne_zero (m : ℕ) : (qF m).eval (-1) ≠ 0 := by
  rw [qF_def]
  by_cases h : Even (m + 1)
  · rw [ite_eq_left h, sqPoly_eval_neg_one]
    intro hz
    have hd : 2 * ((m + 1) / 2) = m + 1 := Nat.mul_div_cancel' (even_iff_two_dvd.mp h)
    have hz' : (m + 1) / 2 = 0 := Nat.cast_eq_zero.mp hz
    rw [hz'] at hd
    exact absurd hd.symm (Nat.succ_ne_zero m)
  · rw [ite_eq_right h, geomPoly_eval_neg_one h]
    norm_num

/-- `qProd N` 在 `1` 处不为零。 -/
theorem qProd_eval_one_ne_zero (N : ℕ) : (qProd N).eval 1 ≠ 0 := by
  simp only [qProd]
  rw [eval_prod, Finset.prod_ne_zero_iff]
  exact fun m _ => qF_eval_one_ne_zero m

/-- `qProd N` 在 `−1` 处不为零。 -/
theorem qProd_eval_neg_one_ne_zero (N : ℕ) : (qProd N).eval (-1) ≠ 0 := by
  simp only [qProd]
  rw [eval_prod, Finset.prod_ne_zero_iff]
  exact fun m _ => qF_eval_neg_one_ne_zero m

/-- 单条全因子式里 `X^(n−1)` 之外的余因子 `fullRest n = X^(n−1) · qProd (n−1)`。 -/
noncomputable def fullRest (n : ℕ) : Polynomial ℝ := (X : Polynomial ℝ) ^ (n - 1) * qProd (n - 1)

/-- `fullRest n` 在 `1` 处不为零。 -/
theorem fullRest_eval_one_ne_zero (n : ℕ) : (fullRest n).eval 1 ≠ 0 := by
  simp only [fullRest]
  rw [eval_mul, eval_pow, eval_X]
  exact mul_ne_zero (pow_ne_zero _ (by norm_num : (1 : ℝ) ≠ 0)) (qProd_eval_one_ne_zero (n - 1))

/-- `fullRest n` 在 `−1` 处不为零。 -/
theorem fullRest_eval_neg_one_ne_zero (n : ℕ) : (fullRest n).eval (-1) ≠ 0 := by
  simp only [fullRest]
  rw [eval_mul, eval_pow, eval_X]
  exact mul_ne_zero (pow_ne_zero _ (by norm_num : (-1 : ℝ) ≠ 0))
    (qProd_eval_neg_one_ne_zero (n - 1))

/-- **余因子不被 `X − 1` 整除**（在 `1` 处取值非零）。 -/
theorem fullRest_not_dvd_left (n : ℕ) :
    ¬ ∃ q : Polynomial ℝ, fullRest n = ((X : Polynomial ℝ) - 1) * q := by
  rintro ⟨q, hq⟩
  have hz : (fullRest n).eval 1 = 0 := by
    rw [hq]
    simp [eval_mul, eval_sub, eval_X, eval_one]
  exact fullRest_eval_one_ne_zero n hz

/-- **余因子不被 `X + 1` 整除**（在 `−1` 处取值非零）。 -/
theorem fullRest_not_dvd_right (n : ℕ) :
    ¬ ∃ q : Polynomial ℝ, fullRest n = ((X : Polynomial ℝ) + 1) * q := by
  rintro ⟨q, hq⟩
  have hz : (fullRest n).eval (-1) = 0 := by
    rw [hq]
    simp [eval_mul, eval_add, eval_X, eval_one]
  exact fullRest_eval_neg_one_ne_zero n hz

/-- 第 352 批显式余因子的整体形态：`posRest n = (X − 1)^(n−1) · (X^(n−1) · ∏ geomPoly (m+1))`。 -/
noncomputable def posRest (n : ℕ) : Polynomial ℝ :=
  ((X : Polynomial ℝ) - 1) ^ (n - 1)
    * ((X : Polynomial ℝ) ^ (n - 1) * ∏ m ∈ Finset.range (n - 1), geomPoly (m + 1))

/-- **两侧桥接**：第 352 批的显式余因子与第 354 批的负支余因子是同一个 `cDenPoly` 的两副面孔。 -/
theorem dual_bridge (n : ℕ) :
    posRest n = ((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2) * negRest n := by
  simp only [posRest]
  rw [← cDenPoly_factor n, ← cDenPoly_neg_order n]

/-- 打包判决：偶档联合提公因子、单条全因子式、正支计数、余因子在 `±1` 非零且两侧不可除、两侧桥接。 -/
theorem fullOrder_verdict :
    (∀ t : ℕ, (X : Polynomial ℝ) ^ (2 * t) - 1
        = ((X : Polynomial ℝ) - 1) * (((X : Polynomial ℝ) + 1) * sqPoly t)) ∧
      (∀ m : ℕ, cmbF m = (X : Polynomial ℝ) ^ (m + 1) - 1) ∧
      (∀ n : ℕ, cDenPoly n = ((X : Polynomial ℝ) - 1) ^ (n - 1)
        * (((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2)
          * ((X : Polynomial ℝ) ^ (n - 1) * qProd (n - 1)))) ∧
      (∀ N : ℕ, (∏ m ∈ Finset.range N, posF m)
        = ((X : Polynomial ℝ) + 1) ^ ((Finset.range N).filter (fun m => Even (m + 1))).card) ∧
      (∀ N : ℕ, mixedProd N
        = (∏ m ∈ Finset.range N, posF m) * (∏ m ∈ Finset.range N, qF m)) ∧
      (∀ n : ℕ, (fullRest n).eval 1 ≠ 0 ∧ (fullRest n).eval (-1) ≠ 0) ∧
      (∀ n : ℕ, ¬ ∃ q : Polynomial ℝ, fullRest n = ((X : Polynomial ℝ) - 1) * q) ∧
      (∀ n : ℕ, ¬ ∃ q : Polynomial ℝ, fullRest n = ((X : Polynomial ℝ) + 1) * q) ∧
      (∀ n : ℕ, posRest n = ((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2) * negRest n) :=
  ⟨even_factor_joint, cmbF_eq, cDenPoly_fullOrder, prod_posF, mixedProd_split,
    fun n => ⟨fullRest_eval_one_ne_zero n, fullRest_eval_neg_one_ne_zero n⟩,
    fullRest_not_dvd_left, fullRest_not_dvd_right, dual_bridge⟩

end MUFPF.KoenigsDenomFullFactor
