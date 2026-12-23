/-
Koenigs 分母链 · 第 372 批：`P₁₂` 的复域整链装配（`ℚ[X]` 上，`k ≤ 12` 全档）

第 370 批（`KoenigsCyclotomicTwelfth`）只在 `ℚ[X]` 上排除了 `Φ_d`（`d = 1 … 11`）整除 `p12Q`，
第 369 批（`KoenigsCyclotomicAssemble`）把同一套「识别 ＋ 互素」装配做到了 `P₁₁`、`k ≤ 10`。
本模块把 `P₁₂` 装配到底，并把 `k` 档由 `11` 推到 `12`：

1. **识别**：补 `Φ_11 = cyclotomic 11 ℚ`（`properDivisors 11 = {1}`，几何和）与
   `Φ_12 = cyclotomic 12 ℚ`（`properDivisors 12 = {1, 2, 3, 4, 6}`，`X⁴ − X² + 1`）；
   `Φ_1 … Φ_10` 直接复用第 369 批的认定结果。
2. **补第 12 档证书**：第 370 批的非整除只到 `d = 11`，而 `k = 12` 的因子分解含 `Φ_12`。
   本模块为 `p12Q` 对 `Φ_12` 补一条除法证书（商 44 项、余 4 项，余式非零），得 `¬ Φ_12 ∣ p12Q`。
3. **装配**：12 档 `IsCoprime (Φ_d) p12Q` → 12 档 `IsCoprime (X^k − 1) p12Q`（`k = 1 … 12`）
   → 全称口径 → `ℝ` 端（经 `p12Q_map` 落到 `p12P`）。

结论：命题 B（`gcd(P_n, a^k − 1) = 1` 的多项式版：`IsCoprime (X^k − 1) P_n`）在 `n = 12` 的**全档闭合**
—— `X^k − 1` 与 `P₁₂` 互素，`k ≤ 12`。
注意这不比 `n = 11` 的 `k ≤ 10` 只是「多一档」：`k = n` 这一档需要 `Φ_n` 本身，属新的分圆因子。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicAssemble
import MUFPFormalization.KoenigsCyclotomicThirteenth

namespace MUFPF.KoenigsCyclotomicAssembleTwelfth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsCyclotomicAssemble

set_option maxRecDepth 10000

/-! ## 一、补两档识别：`Φ_11`、`Φ_12` -/

/-- `Φ_11`（`X^10` 次，几何和）就是 `mathlib` 的 `cyclotomic 11 ℚ`：
`11` 的真因子只有 `1`，故只需 `Φ_11 · Φ_1 = X^11 − 1`。 -/
theorem phi11_eq_cyclotomic : phi11 = cyclotomic 11 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 11)]
  rw [show Nat.properDivisors 11 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi11
  ring

/-- `Φ_12 = X⁴ − X² + 1` 就是 `mathlib` 的 `cyclotomic 12 ℚ`：
`12` 的真因子为 `1, 2, 3, 4, 6`，故需 `Φ_12 · Φ_1 Φ_2 Φ_3 Φ_4 Φ_6 = X^12 − 1`
（等价地 `Φ_12 = Φ_6(X²)` 的半角化，但本模块不走半角化，直接展开验证）。 -/
theorem phi12_eq_cyclotomic : phi12 = cyclotomic 12 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 12)]
  rw [show Nat.properDivisors 12 = {1, 2, 3, 4, 6} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide),
    Finset.prod_insert (by decide), Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi2_eq_cyclotomic, ← phi3_eq_cyclotomic,
    ← phi4_eq_cyclotomic, ← phi6_eq_cyclotomic]
  unfold phi1 phi2 phi3 phi4 phi6 phi12
  ring

/-! ## 二、`p12Q` 对 `Φ_12` 的除法证书（补齐第 12 档） -/

/-- `p12Q / Φ_12` 的商（44 项，最高次 `X^43`）。 -/
noncomputable def quot12_12 : Polynomial ℚ :=
    29393 * X ^ 43
      + 41990 * X ^ 41
      + 33592 * X ^ 40
      + 76024 * X ^ 39
      + 134147 * X ^ 38
      + 186732 * X ^ 37
      + 303264 * X ^ 36
      + 378105 * X ^ 35
      + 487422 * X ^ 34
      + 591552 * X ^ 33
      + 674323 * X ^ 32
      + 887432 * X ^ 31
      + 982501 * X ^ 30
      + 1210157 * X ^ 29
      + 1283646 * X ^ 28
      + 1364948 * X ^ 27
      + 1380639 * X ^ 26
      + 1305538 * X ^ 25
      + 1292772 * X ^ 24
      + 1186718 * X ^ 23
      + 1151033 * X ^ 22
      + 1047510 * X ^ 21
      + 905024 * X ^ 20
      + 806282 * X ^ 19
      + 581601 * X ^ 18
      + 505579 * X ^ 17
      + 328757 * X ^ 16
      + 262022 * X ^ 15
      + 196916 * X ^ 14
      + 100165 * X ^ 13
      + 118449 * X ^ 12
      + 19815 * X ^ 11
      + 57980 * X ^ 10
      + 19329 * X ^ 9
      + 7914 * X ^ 8
      + 44537 * X ^ 7
      - 25922 * X ^ 6
      + 38177 * X ^ 5
      - 26810 * X ^ 4
      - 2332 * X ^ 3
      + 1715 * X ^ 2
      - 39697 * X
      + 28749

/-- `p12Q / Φ_12` 的余式（三次，首项系数 `-37316`）。 -/
noncomputable def rem12_12 : Polynomial ℚ :=
    -37316 * X ^ 3
      + 27076 * X ^ 2
      + 39700 * X
      - 28748

/-- 除法证书：`p12Q = Φ_12 · 商 + 余`。 -/
theorem div_cert12_12 : p12Q = phi12 * quot12_12 + rem12_12 := by
  unfold p12Q phi12 quot12_12 rem12_12
  ring

/-- 余式的次数：`3`（低于 `deg Φ_12 = 4`）。 -/
theorem rem12_12_natDegree : rem12_12.natDegree = 3 := by
  unfold rem12_12
  compute_degree!

/-- `Φ_12 ∤ P₁₂`（余数非零，且次数低于 `Φ_12`）。第 370 批的非整除只到 `d = 11`，
这一条补上 `k = 12` 因子分解里唯一缺的那档。 -/
theorem not_dvd_phi12_12 : ¬ phi12 ∣ p12Q := by
  have hq : phi12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [phi12_natDegree]
    norm_num)
  have hr : rem12_12 ≠ 0 := ne_zero_of_natDegree_pos (by
    rw [rem12_12_natDegree]
    norm_num)
  have hd : rem12_12.natDegree < phi12.natDegree := by
    rw [rem12_12_natDegree, phi12_natDegree]
    norm_num
  exact not_dvd_of_eq_mul_add div_cert12_12 hq hr hd

/-! ## 三、`IsCoprime (Φ_d) p12Q`（`d = 1 … 12`） -/

/-- `Φ_1` 与 `p12Q` 互素：`Φ_1` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_1 ∣ p12Q`。 -/
theorem coprime_phi1_12 : IsCoprime (cyclotomic 1 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1_12)

/-- `Φ_2` 与 `p12Q` 互素：`Φ_2` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_2 ∣ p12Q`。 -/
theorem coprime_phi2_12 : IsCoprime (cyclotomic 2 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2_12)

/-- `Φ_3` 与 `p12Q` 互素：`Φ_3` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_3 ∣ p12Q`。 -/
theorem coprime_phi3_12 : IsCoprime (cyclotomic 3 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3_12)

/-- `Φ_4` 与 `p12Q` 互素：`Φ_4` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_4 ∣ p12Q`。 -/
theorem coprime_phi4_12 : IsCoprime (cyclotomic 4 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4_12)

/-- `Φ_5` 与 `p12Q` 互素：`Φ_5` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_5 ∣ p12Q`。 -/
theorem coprime_phi5_12 : IsCoprime (cyclotomic 5 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5_12)

/-- `Φ_6` 与 `p12Q` 互素：`Φ_6` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_6 ∣ p12Q`。 -/
theorem coprime_phi6_12 : IsCoprime (cyclotomic 6 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6_12)

/-- `Φ_7` 与 `p12Q` 互素：`Φ_7` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_7 ∣ p12Q`。 -/
theorem coprime_phi7_12 : IsCoprime (cyclotomic 7 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7_12)

/-- `Φ_8` 与 `p12Q` 互素：`Φ_8` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_8 ∣ p12Q`。 -/
theorem coprime_phi8_12 : IsCoprime (cyclotomic 8 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8_12)

/-- `Φ_9` 与 `p12Q` 互素：`Φ_9` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_9 ∣ p12Q`。 -/
theorem coprime_phi9_12 : IsCoprime (cyclotomic 9 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9_12)

/-- `Φ_10` 与 `p12Q` 互素：`Φ_10` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_10 ∣ p12Q`。 -/
theorem coprime_phi10_12 : IsCoprime (cyclotomic 10 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10_12)

/-- `Φ_11` 与 `p12Q` 互素：`Φ_11` 不可约（`cyclotomic.irreducible_rat`），而第 370 批已机检
`¬ Φ_11 ∣ p12Q`。 -/
theorem coprime_phi11_12 : IsCoprime (cyclotomic 11 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi11_eq_cyclotomic] using not_dvd_phi11_12)

/-- `Φ_12` 与 `p12Q` 互素：`Φ_12` 不可约（`cyclotomic.irreducible_rat`），而本模块已机检
`¬ Φ_12 ∣ p12Q`。 -/
theorem coprime_phi12_12 : IsCoprime (cyclotomic 12 ℚ) p12Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi12_eq_cyclotomic] using not_dvd_phi12_12)

/-! ## 四、`IsCoprime (X^k − 1) p12Q`（`k = 1 … 12`）：整链装配 -/

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 1` 档。 -/
theorem coprime_pow1_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 1 - 1 = ∏ i ∈ Nat.divisors 1, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 1) ℚ).symm
  rw [h, show Nat.divisors 1 = {1} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_singleton] at hx
  rcases hx with rfl
  exacts [coprime_phi1_12]

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 2` 档。 -/
theorem coprime_pow2_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 2 - 1 = ∏ i ∈ Nat.divisors 2, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 2) ℚ).symm
  rw [h, show Nat.divisors 2 = {1, 2} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12]

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 3` 档。 -/
theorem coprime_pow3_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 3 - 1 = ∏ i ∈ Nat.divisors 3, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 3) ℚ).symm
  rw [h, show Nat.divisors 3 = {1, 3} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_phi1_12, coprime_phi3_12]

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 4` 档。 -/
theorem coprime_pow4_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 4 - 1 = ∏ i ∈ Nat.divisors 4, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 4) ℚ).symm
  rw [h, show Nat.divisors 4 = {1, 2, 4} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12, coprime_phi4_12]

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 5` 档。 -/
theorem coprime_pow5_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 5 - 1 = ∏ i ∈ Nat.divisors 5, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 5) ℚ).symm
  rw [h, show Nat.divisors 5 = {1, 5} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_phi1_12, coprime_phi5_12]

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 6` 档。 -/
theorem coprime_pow6_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 6 - 1 = ∏ i ∈ Nat.divisors 6, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 6) ℚ).symm
  rw [h, show Nat.divisors 6 = {1, 2, 3, 6} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12, coprime_phi3_12, coprime_phi6_12]

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 7` 档。 -/
theorem coprime_pow7_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 7 - 1 = ∏ i ∈ Nat.divisors 7, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 7) ℚ).symm
  rw [h, show Nat.divisors 7 = {1, 7} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_phi1_12, coprime_phi7_12]

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 8` 档。 -/
theorem coprime_pow8_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 8 - 1 = ∏ i ∈ Nat.divisors 8, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 8) ℚ).symm
  rw [h, show Nat.divisors 8 = {1, 2, 4, 8} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12, coprime_phi4_12, coprime_phi8_12]

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 9` 档。 -/
theorem coprime_pow9_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 9 - 1 = ∏ i ∈ Nat.divisors 9, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 9) ℚ).symm
  rw [h, show Nat.divisors 9 = {1, 3, 9} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi3_12, coprime_phi9_12]

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 10` 档。 -/
theorem coprime_pow10_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 10 - 1 = ∏ i ∈ Nat.divisors 10, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 10) ℚ).symm
  rw [h, show Nat.divisors 10 = {1, 2, 5, 10} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12, coprime_phi5_12, coprime_phi10_12]

/-- `X^11 − 1 = ∏ d ∣ 11 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 11` 档。 -/
theorem coprime_pow11_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 11 - 1 = ∏ i ∈ Nat.divisors 11, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 11) ℚ).symm
  rw [h, show Nat.divisors 11 = {1, 11} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_phi1_12, coprime_phi11_12]

/-- `X^12 − 1 = ∏ d ∣ 12 Φ_d`，每个因子都与 `p12Q` 互素，故整链互素 —— 命题 B 的 `k = 12` 档。 -/
theorem coprime_pow12_12 :
    IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p12Q := by
  have h : (X : Polynomial ℚ) ^ 12 - 1 = ∏ i ∈ Nat.divisors 12, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 12) ℚ).symm
  rw [h, show Nat.divisors 12 = {1, 2, 3, 4, 6, 12} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p12Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl | rfl
  exacts [coprime_phi1_12, coprime_phi2_12, coprime_phi3_12, coprime_phi4_12, coprime_phi6_12, coprime_phi12_12]

/-- 整链的**全称口径**：凡 `1 ≤ k ≤ 12`，`X^k − 1` 与 `p12Q` 在 `ℚ[X]` 上互素。
`k ≤ 12` 恰是 `P₁₂` 的**全档**（`k = 12` 的因子分解含 `Φ_12`，由第二节补齐）。 -/
theorem coprime_pow_range_12 (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 12) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p12Q := by
  interval_cases k
  exacts [coprime_pow1_12, coprime_pow2_12, coprime_pow3_12, coprime_pow4_12,
    coprime_pow5_12, coprime_pow6_12, coprime_pow7_12, coprime_pow8_12,
    coprime_pow9_12, coprime_pow10_12, coprime_pow11_12, coprime_pow12_12]

/-! ## 五、`ℝ` 端对钉：同一互素性沿 `ℚ → ℝ` 提升 -/

/-- 把 `ℚ` 端的整链经 `ℚ → ℝ` 的环同态打过去即得 `ℝ` 端结论：`X^k − 1` 与 `p12P` 互素
（`p12Q_map` 保证 `p12Q` 落到 `p12P`）。 -/
theorem coprime_real_p12P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 12) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p12P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_pow_range_12 k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p12Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：`Φ_11`／`Φ_12` 两档识别 ＋ `Φ_12 ∤ p12Q` ＋ 12 档 `Φ_d` 互素 ＋ 12 档 `X^k − 1` 互素
（`ℚ`）＋ `ℚ` 全称口径 ＋ `ℝ` 端全称口径，共 29 项合取。 -/
theorem cyclotomicAssembleTwelfth_verdict :
    (phi11 = cyclotomic 11 ℚ) ∧
    (phi12 = cyclotomic 12 ℚ) ∧
    (¬ phi12 ∣ p12Q) ∧
    (IsCoprime (cyclotomic 1 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 11 ℚ) p12Q) ∧
    (IsCoprime (cyclotomic 12 ℚ) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p12Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p12Q) ∧
    (∀ k, 1 ≤ k → k ≤ 12 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p12Q) ∧
    (∀ k, 1 ≤ k → k ≤ 12 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p12P) :=
  ⟨phi11_eq_cyclotomic,
   phi12_eq_cyclotomic,
   not_dvd_phi12_12,
   coprime_phi1_12,
   coprime_phi2_12,
   coprime_phi3_12,
   coprime_phi4_12,
   coprime_phi5_12,
   coprime_phi6_12,
   coprime_phi7_12,
   coprime_phi8_12,
   coprime_phi9_12,
   coprime_phi10_12,
   coprime_phi11_12,
   coprime_phi12_12,
   coprime_pow1_12,
   coprime_pow2_12,
   coprime_pow3_12,
   coprime_pow4_12,
   coprime_pow5_12,
   coprime_pow6_12,
   coprime_pow7_12,
   coprime_pow8_12,
   coprime_pow9_12,
   coprime_pow10_12,
   coprime_pow11_12,
   coprime_pow12_12,
   coprime_pow_range_12,
   coprime_real_p12P_range⟩

end MUFPF.KoenigsCyclotomicAssembleTwelfth
