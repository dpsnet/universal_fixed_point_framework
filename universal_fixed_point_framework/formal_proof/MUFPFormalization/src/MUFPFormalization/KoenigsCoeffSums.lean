/-
MUFPF · 第 365 批：`qProd` 的系数矩 —— 和与交错和，以及偶/奇分半（`KoenigsCoeffSums`）

363／364 两批定死的是 `qProd` 的**取值**（`a = 1` 得 `N!/2^⌊N/2⌋`，`a = −1` 得 `⌊N/2⌋!`）。
取值与系数之间只差 `eval` 的展开式：`p.eval 1` 就是系数和，`p.eval (−1)` 就是带符号交错和。本批把
这条桥显式化，并把两者合成**偶次系数和 / 奇次系数和**：

  `∑ i≤deg, c_i = N!/2^⌊N/2⌋`，`∑ i≤deg, (−1)^i c_i = ⌊N/2⌋!`
  ⟹ `E_N := ∑_{i 偶} c_i = (N!/2^⌊N/2⌋ + ⌊N/2⌋!)/2`，`O_N := ∑_{i 奇} c_i = (N!/2^⌊N/2⌋ − ⌊N/2⌋!)/2`

数值档（`tmp_v365.py` 精确整数多项式乘，`N = 0..10` 全中）：
`E = 1,1,1,2,4,16,48,318,1272`，`O = 0,0,0,1,2,14,42,312,1248`。

配套给出 `fullRest n = X^(n−1) · qProd (n−1)` 的两条同型闭式（和 = `(n−1)!/2^⌊(n−1)/2⌋`；
交错和 = `(−1)^(n−1) · ⌊(n−1)/2⌋!`），这样 §303.8 挂着的「`fullRest` 的系数」在**矩**这一层
（系数和、交错和、偶/奇分半）已经闭合；**逐项系数**仍未给。

手法：`Polynomial.eval_eq_sum_range` 提供 `eval` ↔ 系数和 的恒等式（`x = 1` 时 `1^i = 1`，`x = −1` 时
`(−1)^i` 原样留下）；偶/奇分半用 `Finset.sum_filter_add_sum_filter_not` 拆 `range`，再用
`neg_one_pow_eq_ite`（mathlib `Algebra/Ring/Parity.lean` L392：`(−1)^n = if Even n then 1 else −1`）
在偶支取 `1`、奇支取 `−1`，两端相减即得。

诚实标价：本批只到「矩」（`ℝ` 上三条线性泛函作用在系数向量上），不给逐项系数；`ℂ` 未覆盖；
`posF`／`qF` 各自的系数仍未展开；`n ≥ 15` 外推未做。

先证伪 `tmp_v365.py`（68 项，`TOTAL_BAD = 0`）：多项式按整数系数精确相乘（`sqPoly`／`geomPoly`
逐项构造、`qF`／`qProd` 同上），五条量各自独立算：和、交错和、偶和、奇和、`fullRest` 两式。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsDenomFullFactor
import MUFPFormalization.KoenigsQProdAtOne
import MUFPFormalization.KoenigsQProdAtNegOne

namespace MUFPF.KoenigsCoeffSums

open Polynomial MUFPF.KoenigsDenomFullFactor MUFPF.KoenigsQProdAtOne
  MUFPF.KoenigsQProdAtNegOne

/-! ### 一、`eval` ↔ 系数和 两座桥 -/

/-- 系数和 = `p.eval 1`（`eval` 的展开式在 `x = 1` 处退化）。 -/
theorem coeff_sum_eq_eval_one (p : Polynomial ℝ) :
    (∑ i ∈ Finset.range (p.natDegree + 1), p.coeff i) = p.eval 1 := by
  rw [Polynomial.eval_eq_sum_range (p := p) (1 : ℝ)]
  simp

/-- 带符号交错和 = `p.eval (−1)`（`x = −1` 时 `x^i` 就是 `(−1)^i`，无需化简）。 -/
theorem coeff_alt_eq_eval_neg_one (p : Polynomial ℝ) :
    (∑ i ∈ Finset.range (p.natDegree + 1), p.coeff i * (-1 : ℝ) ^ i) = p.eval (-1) :=
  (Polynomial.eval_eq_sum_range (p := p) (-1)).symm

/-! ### 二、偶/奇分半与两者的加、差 -/

/-- 偶次系数和。 -/
noncomputable def evenSum (p : Polynomial ℝ) : ℝ :=
  ∑ i ∈ (Finset.range (p.natDegree + 1)).filter (fun i => i % 2 = 0), p.coeff i

/-- 奇次系数和。 -/
noncomputable def oddSum (p : Polynomial ℝ) : ℝ :=
  ∑ i ∈ (Finset.range (p.natDegree + 1)).filter (fun i => i % 2 = 1), p.coeff i

/-- `i % 2 = 1` 与 `¬ i % 2 = 0` 等价（`Finset.filter` 换谓词用）。 -/
theorem odd_filter_eq {s : Finset ℕ} :
    s.filter (fun i => i % 2 = 1) = s.filter (fun i => ¬ i % 2 = 0) := by
  apply Finset.filter_congr
  intro i _
  rcases Nat.mod_two_eq_zero_or_one i with h0 | h1
  · simp [h0]
  · simp [h1]

/-- 偶和 ＋ 奇和 ＝ 系数和（`range` 按 `% 2` 二分）。 -/
theorem even_add_odd (p : Polynomial ℝ) :
    evenSum p + oddSum p = ∑ i ∈ Finset.range (p.natDegree + 1), p.coeff i := by
  simp only [evenSum, oddSum]
  rw [odd_filter_eq]
  exact Finset.sum_filter_add_sum_filter_not (s := Finset.range (p.natDegree + 1))
    (p := fun i => i % 2 = 0) (f := fun i => p.coeff i)

/-- 偶和 − 奇和 ＝ 交错和（偶支 `(−1)^i = 1`、奇支 `= −1`）。 -/
theorem alt_eq_even_sub_odd (p : Polynomial ℝ) :
    (∑ i ∈ Finset.range (p.natDegree + 1), p.coeff i * (-1 : ℝ) ^ i)
      = evenSum p - oddSum p := by
  have heven :
      (∑ i ∈ (Finset.range (p.natDegree + 1)).filter (fun i => i % 2 = 0),
        p.coeff i * (-1 : ℝ) ^ i) = evenSum p := by
    simp only [evenSum]
    apply Finset.sum_congr rfl
    intro i hi
    have h0 : i % 2 = 0 := (Finset.mem_filter.mp hi).2
    rw [neg_one_pow_eq_ite, ite_eq_left (Nat.even_iff.mpr h0), mul_one]
  have hodd :
      (∑ i ∈ (Finset.range (p.natDegree + 1)).filter (fun i => ¬ i % 2 = 0),
        p.coeff i * (-1 : ℝ) ^ i) = -oddSum p := by
    simp only [oddSum]
    rw [odd_filter_eq, ← Finset.sum_neg_distrib]
    apply Finset.sum_congr rfl
    intro i hi
    have h0 : ¬ i % 2 = 0 := (Finset.mem_filter.mp hi).2
    rw [neg_one_pow_eq_ite, ite_eq_right (fun he => h0 (Nat.even_iff.mp he))]
    ring
  rw [← Finset.sum_filter_add_sum_filter_not (s := Finset.range (p.natDegree + 1))
    (p := fun i => i % 2 = 0) (f := fun i => p.coeff i * (-1 : ℝ) ^ i)]
  rw [heven, hodd]
  ring

/-! ### 三、`qProd` 的系数矩 -/

/-- `qProd N` 的系数和。 -/
theorem qProd_coeff_sum (N : ℕ) :
    (∑ i ∈ Finset.range ((qProd N).natDegree + 1), (qProd N).coeff i)
      = ((qNum N : ℕ) : ℝ) := by
  rw [coeff_sum_eq_eval_one, qProd_eval_one_nat]

/-- `qProd N` 的交错和。 -/
theorem qProd_coeff_alt_sum (N : ℕ) :
    (∑ i ∈ Finset.range ((qProd N).natDegree + 1), (qProd N).coeff i * (-1 : ℝ) ^ i)
      = ((qNumNeg N : ℕ) : ℝ) := by
  rw [coeff_alt_eq_eval_neg_one, qProd_eval_neg_one_nat]

/-- 系数和闭式：`N!/2^⌊N/2⌋`。 -/
theorem qProd_coeff_sum_closed (N : ℕ) :
    (∑ i ∈ Finset.range ((qProd N).natDegree + 1), (qProd N).coeff i)
      = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2) := by
  rw [qProd_coeff_sum, ← qProd_eval_one_nat, qProd_eval_one_closed]

/-- 交错和闭式：`⌊N/2⌋!`。 -/
theorem qProd_coeff_alt_closed (N : ℕ) :
    (∑ i ∈ Finset.range ((qProd N).natDegree + 1), (qProd N).coeff i * (-1 : ℝ) ^ i)
      = ((Nat.factorial (N / 2) : ℕ) : ℝ) := by
  rw [qProd_coeff_alt_sum, ← qProd_eval_neg_one_nat, qProd_eval_neg_one_closed]

/-- 偶次系数和闭式：两条闭式的平均值。 -/
theorem qProd_evenSum_closed (N : ℕ) :
    evenSum (qProd N)
      = ((Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2)
          + ((Nat.factorial (N / 2) : ℕ) : ℝ)) / 2 := by
  have hA : evenSum (qProd N) + oddSum (qProd N)
      = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2) := by
    rw [even_add_odd, qProd_coeff_sum_closed]
  have hB : evenSum (qProd N) - oddSum (qProd N) = ((Nat.factorial (N / 2) : ℕ) : ℝ) := by
    rw [← alt_eq_even_sub_odd (qProd N), qProd_coeff_alt_closed]
  linarith

/-- 奇次系数和闭式：两条闭式的差之半。 -/
theorem qProd_oddSum_closed (N : ℕ) :
    oddSum (qProd N)
      = ((Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2)
          - ((Nat.factorial (N / 2) : ℕ) : ℝ)) / 2 := by
  have hA : evenSum (qProd N) + oddSum (qProd N)
      = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2) := by
    rw [even_add_odd, qProd_coeff_sum_closed]
  have hB : evenSum (qProd N) - oddSum (qProd N) = ((Nat.factorial (N / 2) : ℕ) : ℝ) := by
    rw [← alt_eq_even_sub_odd (qProd N), qProd_coeff_alt_closed]
  linarith

/-! ### 四、`fullRest` 的同型矩 -/

/-- `fullRest n = X^(n−1) · qProd (n−1)` 的系数和：`(n−1)!/2^⌊(n−1)/2⌋`。 -/
theorem fullRest_coeff_sum (n : ℕ) :
    (∑ i ∈ Finset.range ((fullRest n).natDegree + 1), (fullRest n).coeff i)
      = (Nat.factorial (n - 1) : ℝ) / (2 : ℝ) ^ ((n - 1) / 2) := by
  rw [coeff_sum_eq_eval_one, fullRest, eval_mul, eval_pow]
  simp only [eval_X, one_pow, one_mul]
  rw [qProd_eval_one_closed (n - 1)]

/-- `fullRest n` 的交错和：`(−1)^(n−1) · ⌊(n−1)/2⌋!`。 -/
theorem fullRest_coeff_alt_sum (n : ℕ) :
    (∑ i ∈ Finset.range ((fullRest n).natDegree + 1),
        (fullRest n).coeff i * (-1 : ℝ) ^ i)
      = (-1 : ℝ) ^ (n - 1) * ((Nat.factorial ((n - 1) / 2) : ℕ) : ℝ) := by
  rw [coeff_alt_eq_eval_neg_one, fullRest, eval_mul, eval_pow]
  simp only [eval_X]
  rw [qProd_eval_neg_one_closed (n - 1)]

/-! ### 五、数值档与打包 -/

/-- 数值档：`E`／`O` 在 `N = 3, 4, 8` 三档的值。 -/
theorem coeffSums_table :
    evenSum (qProd 3) = 2 ∧ oddSum (qProd 3) = 1 ∧
      evenSum (qProd 4) = 4 ∧ oddSum (qProd 4) = 2 ∧
      evenSum (qProd 8) = 1272 ∧ oddSum (qProd 8) = 1248 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [qProd_evenSum_closed]
    norm_num
  · rw [qProd_oddSum_closed]
    norm_num
  · rw [qProd_evenSum_closed]
    norm_num
  · rw [qProd_oddSum_closed]
    norm_num
  · rw [qProd_evenSum_closed]
    norm_num
  · rw [qProd_oddSum_closed]
    norm_num

/-- 本批打包：`qProd` 的两条矩闭式、偶/奇差的恒等式、`fullRest` 的和。 -/
theorem coeffSums_verdict :
    (∀ N : ℕ, (∑ i ∈ Finset.range ((qProd N).natDegree + 1), (qProd N).coeff i)
        = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2)) ∧
      (∀ N : ℕ, (∑ i ∈ Finset.range ((qProd N).natDegree + 1),
          (qProd N).coeff i * (-1 : ℝ) ^ i) = ((Nat.factorial (N / 2) : ℕ) : ℝ)) ∧
      (∀ N : ℕ, evenSum (qProd N) + oddSum (qProd N) - (evenSum (qProd N) - oddSum (qProd N))
        = (Nat.factorial N : ℝ) / (2 : ℝ) ^ (N / 2)
          - ((Nat.factorial (N / 2) : ℕ) : ℝ)) ∧
      (∀ n : ℕ, (∑ i ∈ Finset.range ((fullRest n).natDegree + 1), (fullRest n).coeff i)
        = (Nat.factorial (n - 1) : ℝ) / (2 : ℝ) ^ ((n - 1) / 2)) :=
  ⟨qProd_coeff_sum_closed, qProd_coeff_alt_closed, fun N => by
    rw [even_add_odd, ← alt_eq_even_sub_odd (qProd N), qProd_coeff_sum_closed,
      qProd_coeff_alt_closed], fullRest_coeff_sum⟩

end MUFPF.KoenigsCoeffSums
