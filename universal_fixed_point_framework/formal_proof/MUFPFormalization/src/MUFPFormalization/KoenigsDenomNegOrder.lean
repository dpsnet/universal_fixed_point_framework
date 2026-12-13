/-
  MUFPF · 第 354 批：负支（`a = −1`）零点阶的拼装层与计数桥（`KoenigsDenomNegOrder`）

第 353 批给了 `a = −1` 侧的**逐因子**模板：`X^(2j) − 1 = (X + 1) · (−altPoly (2j))`，
以及奇档 `(X^k − 1)` 在 `−1` 处取值 `−2`。本批把逐因子结果**装成乘积级定理**，
并补上此前只有数值证据的**计数桥**：

  `∏_{m<N} (X^(m+1) − 1) = (X + 1)^{#{m < N | Even (m+1)}} · ∏_{m<N} (if Even (m+1) then −altPoly (m+1) else X^(m+1) − 1)`

计数侧：`#{m < N | Even (m+1)} = N / 2`（`N = 0, 1` 两档为基，步长 2 递推）。
于是 `cDenPoly n = (X + 1)^{(n−1)/2} · negRest n`，且 `negRest n` 在 `−1` 处**不为零**，
从而 `(X + 1)^{(n−1)/2 + 1}` 不整除 `cDenPoly n`——这是「`a = −1` 处零点阶恰为
`(n−1)/2`」的**整除形态**（与第 352 批 `a = 1` 侧同一口径，仍不引 `Polynomial.rootMultiplicity`）。

诚实标价：本批的「阶」是整除形态而非 `rootMultiplicity`；复域未覆盖（`IsRoot` 只实根）；
`negRest` 的**次数**、`cDenPoly` 的**首一性/次数**已在前批，本批不重述；`n ≥ 15` 的
数值未再核（先证伪脚本核到 `n = 16` 的计数、`n = 14` 的恒等式与阶）。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomNegFactor
import MUFPFormalization.KoenigsDenomFactor

namespace MUFPF.KoenigsDenomNegOrder

open Polynomial MUFPF.KoenigsDenomNegFactor MUFPF.KoenigsDenomPoly

/-- 计数递推（步长 1）：`range (N+1)` 比 `range N` 多一个 `m = N`，当 `Even (N+1)` 时计入。 -/
theorem card_step (N : ℕ) :
    ((Finset.range (N + 1)).filter (fun m => Even (m + 1))).card
      = ((Finset.range N).filter (fun m => Even (m + 1))).card
        + (if Even (N + 1) then 1 else 0) := by
  rw [Finset.range_add_one]
  by_cases h : Even (N + 1)
  · have hnot : N ∉ (Finset.range N).filter (fun m => Even (m + 1)) := by
      intro hm
      exact absurd (Finset.mem_range.mp (Finset.mem_filter.mp hm).1) (by omega)
    rw [Finset.filter_insert, ite_eq_left h, ite_eq_left h, Finset.card_insert_of_notMem hnot]
  · rw [Finset.filter_insert, ite_eq_right h, ite_eq_right h]
    simp

/-- 计数递推（步长 2）：`range (N+2)` 比 `range N` 恰多一个计入项。 -/
theorem card_step_two (N : ℕ) :
    ((Finset.range (N + 2)).filter (fun m => Even (m + 1))).card
      = ((Finset.range N).filter (fun m => Even (m + 1))).card + 1 := by
  have h2 := card_step (N + 1)
  have h1 := card_step N
  rw [h1] at h2
  rw [h2]
  simp only [Nat.even_add_one]
  by_cases h : Even N
  · have hnn : ¬¬Even N := fun hh => hh h
    rw [ite_eq_right hnn, ite_eq_left hnn]
  · rw [ite_eq_left h, ite_eq_right (fun hnn => hnn h)]

/-- **计数桥**：`range N` 中使 `m + 1` 为偶数的 `m` 恰有 `N / 2` 个。 -/
theorem card_odd_range (n : ℕ) :
    ((Finset.range n).filter (fun m => Even (m + 1))).card = n / 2 := by
  induction n using Nat.strong_induction_on with
  | _ n ih =>
    cases n with
    | zero => simp
    | succ m =>
      cases m with
      | zero => simp
      | succ k =>
        have hk : ((Finset.range k).filter (fun m => Even (m + 1))).card = k / 2 :=
          ih k (by omega)
        have hdiv : (k + 2) / 2 = k / 2 + 1 := by
          have h := Nat.add_div_of_dvd_right (a := 2) (b := k) (c := 2) (by decide : (2 : ℕ) ∣ 2)
          rw [Nat.add_comm 2 k] at h
          have h1 : (2 : ℕ) / 2 = 1 := by norm_num
          rw [h1] at h
          omega
        show ((Finset.range (k + 2)).filter (fun m => Even (m + 1))).card = (k + 2) / 2
        rw [card_step_two k, hk, hdiv]

/-- 原始因子 `X^(m+1) − 1`（具名，使归纳步不进目标内部做替换）。 -/
noncomputable def rawDenF (m : ℕ) : Polynomial ℝ := (X : Polynomial ℝ) ^ (m + 1) - 1

/-- 交错侧因子：偶档取 `−altPoly (m+1)`，奇档取 `X^(m+1) − 1`。 -/
noncomputable def negDenF (m : ℕ) : Polynomial ℝ :=
  if Even (m + 1) then -(altPoly (m + 1)) else (X : Polynomial ℝ) ^ (m + 1) - 1

/-- `rawDenF` 就是 `X^(m+1) − 1`（定义展开）。 -/
theorem rawDenF_def (m : ℕ) : rawDenF m = (X : Polynomial ℝ) ^ (m + 1) - 1 := rfl

/-- 偶档：`negDenF m = −altPoly (m+1)`。 -/
theorem negDenF_of_even {m : ℕ} (h : Even (m + 1)) : negDenF m = -(altPoly (m + 1)) := by
  rw [negDenF, ite_eq_left h]

/-- 奇档：`negDenF m = X^(m+1) − 1`。 -/
theorem negDenF_of_odd {m : ℕ} (h : ¬ Even (m + 1)) : negDenF m = (X : Polynomial ℝ) ^ (m + 1) - 1 := by
  rw [negDenF, ite_eq_right h]

/-- 偶档的单因子提公因子：`X^(m+1) − 1 = (X + 1) · negDenF m`。 -/
theorem rawDenF_eq_of_even {m : ℕ} (h : Even (m + 1)) :
    rawDenF m = ((X : Polynomial ℝ) + 1) * negDenF m := by
  rw [rawDenF_def, negDenF_of_even h, even_den_factor h]

/-- **乘积级因子化**（具名形态，归纳证明用）。 -/
theorem prod_neg_factor_aux (N : ℕ) :
    (∏ m ∈ Finset.range N, rawDenF m)
      = ((X : Polynomial ℝ) + 1) ^ ((Finset.range N).filter (fun m => Even (m + 1))).card
        * ∏ m ∈ Finset.range N, negDenF m := by
  induction N with
  | zero => simp
  | succ N ih =>
    rw [Finset.prod_range_succ rawDenF N, ih, Finset.prod_range_succ negDenF N, card_step N]
    by_cases h : Even (N + 1)
    · rw [ite_eq_left h, rawDenF_eq_of_even h, negDenF_of_even h, pow_succ]
      ring
    · rw [ite_eq_right h, Nat.add_zero, rawDenF_def, negDenF_of_odd h]
      ring

/-- 交错侧余因子 `∏_{m<N} negDenF m`。 -/
noncomputable def negProd (N : ℕ) : Polynomial ℝ := ∏ m ∈ Finset.range N, negDenF m

/-- **乘积级因子化**（显式形态）：`∏ (X^(m+1) − 1) = (X+1)^{#偶} · negProd N`。 -/
theorem prod_neg_factor (N : ℕ) :
    (∏ m ∈ Finset.range N, ((X : Polynomial ℝ) ^ (m + 1) - 1))
      = ((X : Polynomial ℝ) + 1) ^ ((Finset.range N).filter (fun m => Even (m + 1))).card
        * negProd N := by
  simpa only [rawDenF, negProd] using prod_neg_factor_aux N

/-- 负支余因子 `negRest n = X^(n−1) · negProd (n−1)`。 -/
noncomputable def negRest (n : ℕ) : Polynomial ℝ := (X : Polynomial ℝ) ^ (n - 1) * negProd (n - 1)

/-- 负支零点阶的计数 `negCount n = #{m < n−1 | Even (m+1)}`。 -/
noncomputable def negCount (n : ℕ) : ℕ :=
  ((Finset.range (n - 1)).filter (fun m => Even (m + 1))).card

/-- **拼装层**：`cDenPoly n = (X + 1)^{negCount n} · negRest n`。 -/
theorem cDenPoly_order (n : ℕ) :
    cDenPoly n = ((X : Polynomial ℝ) + 1) ^ (negCount n) * negRest n := by
  simp only [cDenPoly, negCount, negRest]
  rw [prod_neg_factor (N := n - 1)]
  ring

/-- 计数桥的负支特化：`negCount n = (n − 1) / 2`。 -/
theorem negCount_eq (n : ℕ) : negCount n = (n - 1) / 2 := by
  simp only [negCount]
  exact card_odd_range (n - 1)

/-- **负支零点阶（闭式）**：`cDenPoly n = (X + 1)^{(n−1)/2} · negRest n`。 -/
theorem cDenPoly_neg_order (n : ℕ) :
    cDenPoly n = ((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2) * negRest n := by
  rw [cDenPoly_order, negCount_eq]

/-- 单个交错侧因子在 `−1` 处不为零。 -/
theorem negDenF_eval_ne_zero (m : ℕ) : (negDenF m).eval (-1) ≠ 0 := by
  by_cases h : Even (m + 1)
  · rw [negDenF_of_even h, even_den_cofactor_eval]
    exact neg_ne_zero.mpr (by exact_mod_cast (Nat.succ_ne_zero m))
  · rw [negDenF_of_odd h, odd_den_eval_neg_one h]
    norm_num

/-- `negProd` 在 `−1` 处不为零（每个因子都不为零）。 -/
theorem negProd_eval_ne_zero (N : ℕ) : (negProd N).eval (-1) ≠ 0 := by
  simp only [negProd]
  rw [eval_prod, Finset.prod_ne_zero_iff]
  exact fun m _ => negDenF_eval_ne_zero m

/-- 负支余因子在 `−1` 处**不为零**。 -/
theorem negRest_eval_ne_zero (n : ℕ) : (negRest n).eval (-1) ≠ 0 := by
  simp only [negRest]
  rw [eval_mul, eval_pow, eval_X]
  exact mul_ne_zero (pow_ne_zero _ (by norm_num : (-1 : ℝ) ≠ 0)) (negProd_eval_ne_zero (n - 1))

/-- `X + 1` 是**非零**多项式（在 `0` 处取值 `1`）。 -/
theorem X_add_one_ne_zero : ((X : Polynomial ℝ) + 1) ≠ 0 := by
  intro h
  have h1 := congrArg (fun p : Polynomial ℝ => p.eval (0 : ℝ)) h
  simp [eval_add, eval_X, eval_one] at h1

/-- **非整除**：`(X + 1)^{negCount n + 1}` 不整除 `cDenPoly n`（阶恰为 `negCount n`）。 -/
theorem negCount_succ_not_dvd (n : ℕ) :
    ¬ ∃ q : Polynomial ℝ, cDenPoly n = ((X : Polynomial ℝ) + 1) ^ (negCount n + 1) * q := by
  rintro ⟨q, hq⟩
  have hfac := cDenPoly_order n
  have hw : ((X : Polynomial ℝ) + 1) ^ (negCount n) ≠ 0 := pow_ne_zero _ X_add_one_ne_zero
  have hq' : negRest n = ((X : Polynomial ℝ) + 1) * q := by
    refine mul_left_cancel₀ hw ?_
    calc ((X : Polynomial ℝ) + 1) ^ (negCount n) * negRest n
        = cDenPoly n := hfac.symm
      _ = ((X : Polynomial ℝ) + 1) ^ (negCount n + 1) * q := hq
      _ = ((X : Polynomial ℝ) + 1) ^ (negCount n) * (((X : Polynomial ℝ) + 1) * q) := by
          rw [pow_succ]
          ring
  have hz : (negRest n).eval (-1) = 0 := by
    rw [hq']
    simp [eval_mul, eval_add, eval_X, eval_one]
  exact negRest_eval_ne_zero n hz

/-- 打包判决：乘积级因子化、计数桥、拼装层、闭式、余因子非零、非整除。 -/
theorem negOrder_verdict :
    (∀ N : ℕ, (∏ m ∈ Finset.range N, ((X : Polynomial ℝ) ^ (m + 1) - 1))
        = ((X : Polynomial ℝ) + 1) ^ ((Finset.range N).filter (fun m => Even (m + 1))).card
          * negProd N) ∧
      (∀ N : ℕ, ((Finset.range N).filter (fun m => Even (m + 1))).card = N / 2) ∧
      (∀ n : ℕ, cDenPoly n = ((X : Polynomial ℝ) + 1) ^ (negCount n) * negRest n) ∧
      (∀ n : ℕ, negCount n = (n - 1) / 2) ∧
      (∀ n : ℕ, cDenPoly n = ((X : Polynomial ℝ) + 1) ^ ((n - 1) / 2) * negRest n) ∧
      (∀ n : ℕ, (negRest n).eval (-1) ≠ 0) ∧
      (∀ n : ℕ, ¬ ∃ q : Polynomial ℝ,
        cDenPoly n = ((X : Polynomial ℝ) + 1) ^ (negCount n + 1) * q) :=
  ⟨prod_neg_factor, card_odd_range, cDenPoly_order, negCount_eq, cDenPoly_neg_order,
    negRest_eval_ne_zero, negCount_succ_not_dvd⟩

end MUFPF.KoenigsDenomNegOrder
