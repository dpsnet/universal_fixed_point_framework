/-
Koenigs 分母链 · 第 369 批：`P₁₁` 的复域整链装配（`ℚ[X]` 上）

第 368 批（`KoenigsCyclotomic`）在 `ℚ[X]` 上逐因子排除了 `Φ_d`（`d = 1 … 10`）整除 `p11Q`，
但那只是「非整除」，不是「互素」。本模块把两件事补齐：

1. **识别** `Φ_d = cyclotomic d ℚ`（`d = 1 … 10`）：`mathlib` 的 `eq_cyclotomic_iff`
   说 `P = cyclotomic n R ↔ P * ∏ i ∈ properDivisors n, cyclotomic i R = X^n - 1`；
   按分母递增的顺序逐档认定，每档只需 `properDivisors` 的显式展开 ＋ `ring`。
2. **装配**：`Φ_d` 不可约（`cyclotomic.irreducible_rat`）＋ 非整除（第 368 批）
   ⟹ `IsCoprime (Φ_d) p11Q`（走 `Irreducible.coprime_iff_not_dvd`，不需 `gcd`）；
   再由 `X^k - 1 = ∏ d ∣ k Φ_d`（`prod_cyclotomic_eq_X_pow_sub_one`）
   与 `Finset.prod_induction`（乘法封闭性）得 `IsCoprime (X^k - 1) p11Q`，`k = 1 … 10`。

这正好是 §303.8 命题 B 在 `n = 11`、`k ≤ 10` 的复域闭合：`gcd(P₁₁, a^k − 1) = 1`。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomic

namespace MUFPF.KoenigsCyclotomicAssemble

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs

set_option maxRecDepth 10000

/-! ## 一、`Φ_d` 与 `mathlib` 的 `cyclotomic d ℚ` 逐档认定 -/

/-- `Φ_1`（`X^1` 次）就是 `mathlib` 的 `cyclotomic 1 ℚ`。 -/
theorem phi1_eq_cyclotomic : phi1 = cyclotomic 1 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 1)]
  rw [show Nat.properDivisors 1 = ∅ from by decide]
  rw [Finset.prod_empty]
  unfold phi1
  ring

/-- `Φ_2`（`X^1` 次）就是 `mathlib` 的 `cyclotomic 2 ℚ`。 -/
theorem phi2_eq_cyclotomic : phi2 = cyclotomic 2 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 2)]
  rw [show Nat.properDivisors 2 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi2
  ring

/-- `Φ_3`（`X^2` 次）就是 `mathlib` 的 `cyclotomic 3 ℚ`。 -/
theorem phi3_eq_cyclotomic : phi3 = cyclotomic 3 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 3)]
  rw [show Nat.properDivisors 3 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi3
  ring

/-- `Φ_4`（`X^2` 次）就是 `mathlib` 的 `cyclotomic 4 ℚ`。 -/
theorem phi4_eq_cyclotomic : phi4 = cyclotomic 4 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 4)]
  rw [show Nat.properDivisors 4 = {1, 2} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi2_eq_cyclotomic]
  unfold phi1 phi2 phi4
  ring

/-- `Φ_5`（`X^4` 次）就是 `mathlib` 的 `cyclotomic 5 ℚ`。 -/
theorem phi5_eq_cyclotomic : phi5 = cyclotomic 5 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 5)]
  rw [show Nat.properDivisors 5 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi5
  ring

/-- `Φ_6`（`X^2` 次）就是 `mathlib` 的 `cyclotomic 6 ℚ`。 -/
theorem phi6_eq_cyclotomic : phi6 = cyclotomic 6 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 6)]
  rw [show Nat.properDivisors 6 = {1, 2, 3} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi2_eq_cyclotomic, ← phi3_eq_cyclotomic]
  unfold phi1 phi2 phi3 phi6
  ring

/-- `Φ_7`（`X^6` 次）就是 `mathlib` 的 `cyclotomic 7 ℚ`。 -/
theorem phi7_eq_cyclotomic : phi7 = cyclotomic 7 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 7)]
  rw [show Nat.properDivisors 7 = {1} from by decide]
  rw [Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic]
  unfold phi1 phi7
  ring

/-- `Φ_8`（`X^4` 次）就是 `mathlib` 的 `cyclotomic 8 ℚ`。 -/
theorem phi8_eq_cyclotomic : phi8 = cyclotomic 8 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 8)]
  rw [show Nat.properDivisors 8 = {1, 2, 4} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi2_eq_cyclotomic, ← phi4_eq_cyclotomic]
  unfold phi1 phi2 phi4 phi8
  ring

/-- `Φ_9`（`X^6` 次）就是 `mathlib` 的 `cyclotomic 9 ℚ`。 -/
theorem phi9_eq_cyclotomic : phi9 = cyclotomic 9 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 9)]
  rw [show Nat.properDivisors 9 = {1, 3} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi3_eq_cyclotomic]
  unfold phi1 phi3 phi9
  ring

/-- `Φ_10`（`X^4` 次）就是 `mathlib` 的 `cyclotomic 10 ℚ`。 -/
theorem phi10_eq_cyclotomic : phi10 = cyclotomic 10 ℚ := by
  rw [eq_cyclotomic_iff (by norm_num : (0 : ℕ) < 10)]
  rw [show Nat.properDivisors 10 = {1, 2, 5} from by decide]
  rw [Finset.prod_insert (by decide), Finset.prod_insert (by decide), Finset.prod_singleton]
  rw [← phi1_eq_cyclotomic, ← phi2_eq_cyclotomic, ← phi5_eq_cyclotomic]
  unfold phi1 phi2 phi5 phi10
  ring

/-! ## 二、`ℚ` 上的互素引擎：不可约 ＋ 非整除 -/

/-- `mathlib` 没有 `Polynomial` 上的 `isCoprime_iff_gcd_eq_one`，但 `ℚ[X]` 是主理想整环，
`Irreducible.coprime_iff_not_dvd` 给出：不可约元与非整除即互素。本模块的引擎。 -/
theorem coprime_of_not_dvd {d : ℕ} (hpos : 0 < d) {q : Polynomial ℚ}
    (h : ¬ (cyclotomic d ℚ) ∣ q) : IsCoprime (cyclotomic d ℚ) q :=
  (Irreducible.coprime_iff_not_dvd (cyclotomic.irreducible_rat hpos)).mpr h

/-! ## 三、`IsCoprime (Φ_d) p11Q`（`d = 1 … 10`） -/

/-- `Φ_1` 与 `p11Q` 互素：`Φ_1` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_1 ∣ p11Q`。 -/
theorem coprime_cyclotomic_1 : IsCoprime (cyclotomic 1 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1)

/-- `Φ_2` 与 `p11Q` 互素：`Φ_2` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_2 ∣ p11Q`。 -/
theorem coprime_cyclotomic_2 : IsCoprime (cyclotomic 2 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2)

/-- `Φ_3` 与 `p11Q` 互素：`Φ_3` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_3 ∣ p11Q`。 -/
theorem coprime_cyclotomic_3 : IsCoprime (cyclotomic 3 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3)

/-- `Φ_4` 与 `p11Q` 互素：`Φ_4` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_4 ∣ p11Q`。 -/
theorem coprime_cyclotomic_4 : IsCoprime (cyclotomic 4 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4)

/-- `Φ_5` 与 `p11Q` 互素：`Φ_5` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_5 ∣ p11Q`。 -/
theorem coprime_cyclotomic_5 : IsCoprime (cyclotomic 5 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5)

/-- `Φ_6` 与 `p11Q` 互素：`Φ_6` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_6 ∣ p11Q`。 -/
theorem coprime_cyclotomic_6 : IsCoprime (cyclotomic 6 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6)

/-- `Φ_7` 与 `p11Q` 互素：`Φ_7` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_7 ∣ p11Q`。 -/
theorem coprime_cyclotomic_7 : IsCoprime (cyclotomic 7 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7)

/-- `Φ_8` 与 `p11Q` 互素：`Φ_8` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_8 ∣ p11Q`。 -/
theorem coprime_cyclotomic_8 : IsCoprime (cyclotomic 8 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8)

/-- `Φ_9` 与 `p11Q` 互素：`Φ_9` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_9 ∣ p11Q`。 -/
theorem coprime_cyclotomic_9 : IsCoprime (cyclotomic 9 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9)

/-- `Φ_10` 与 `p11Q` 互素：`Φ_10` 不可约（`cyclotomic.irreducible_rat`），而第 368 批已机检
`¬ Φ_10 ∣ p11Q`。 -/
theorem coprime_cyclotomic_10 : IsCoprime (cyclotomic 10 ℚ) p11Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10)

/-! ## 四、`IsCoprime (X^k − 1) p11Q`（`k = 1 … 10`）：整链装配 -/

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 1` 档。 -/
theorem coprime_X_pow_sub_one_1 :
    IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 1 - 1 = ∏ i ∈ Nat.divisors 1, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 1) ℚ).symm
  rw [h, show Nat.divisors 1 = {1} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_singleton] at hx
  rcases hx with rfl
  exact coprime_cyclotomic_1

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 2` 档。 -/
theorem coprime_X_pow_sub_one_2 :
    IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 2 - 1 = ∏ i ∈ Nat.divisors 2, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 2) ℚ).symm
  rw [h, show Nat.divisors 2 = {1, 2} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_2]

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 3` 档。 -/
theorem coprime_X_pow_sub_one_3 :
    IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 3 - 1 = ∏ i ∈ Nat.divisors 3, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 3) ℚ).symm
  rw [h, show Nat.divisors 3 = {1, 3} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_3]

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 4` 档。 -/
theorem coprime_X_pow_sub_one_4 :
    IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 4 - 1 = ∏ i ∈ Nat.divisors 4, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 4) ℚ).symm
  rw [h, show Nat.divisors 4 = {1, 2, 4} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_2, coprime_cyclotomic_4]

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 5` 档。 -/
theorem coprime_X_pow_sub_one_5 :
    IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 5 - 1 = ∏ i ∈ Nat.divisors 5, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 5) ℚ).symm
  rw [h, show Nat.divisors 5 = {1, 5} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_5]

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 6` 档。 -/
theorem coprime_X_pow_sub_one_6 :
    IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 6 - 1 = ∏ i ∈ Nat.divisors 6, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 6) ℚ).symm
  rw [h, show Nat.divisors 6 = {1, 2, 3, 6} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_2, coprime_cyclotomic_3, coprime_cyclotomic_6]

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 7` 档。 -/
theorem coprime_X_pow_sub_one_7 :
    IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 7 - 1 = ∏ i ∈ Nat.divisors 7, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 7) ℚ).symm
  rw [h, show Nat.divisors 7 = {1, 7} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_7]

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 8` 档。 -/
theorem coprime_X_pow_sub_one_8 :
    IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 8 - 1 = ∏ i ∈ Nat.divisors 8, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 8) ℚ).symm
  rw [h, show Nat.divisors 8 = {1, 2, 4, 8} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_2, coprime_cyclotomic_4, coprime_cyclotomic_8]

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 9` 档。 -/
theorem coprime_X_pow_sub_one_9 :
    IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 9 - 1 = ∏ i ∈ Nat.divisors 9, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 9) ℚ).symm
  rw [h, show Nat.divisors 9 = {1, 3, 9} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_3, coprime_cyclotomic_9]

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p11Q` 互素，故整链互素 —— 命题 B 的 `k = 10` 档。 -/
theorem coprime_X_pow_sub_one_10 :
    IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p11Q := by
  have h : (X : Polynomial ℚ) ^ 10 - 1 = ∏ i ∈ Nat.divisors 10, cyclotomic i ℚ :=
    (prod_cyclotomic_eq_X_pow_sub_one (by norm_num : (0 : ℕ) < 10) ℚ).symm
  rw [h, show Nat.divisors 10 = {1, 2, 5, 10} from by decide]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x p11Q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  simp only [Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl
  exacts [coprime_cyclotomic_1, coprime_cyclotomic_2, coprime_cyclotomic_5, coprime_cyclotomic_10]

/-- 整链的**全称口径**：凡 `1 ≤ k ≤ 10`，`X^k − 1` 与 `p11Q` 在 `ℚ[X]` 上互素。
这就不必逐档引用，`interval_cases` 把 `k` 分到十档后直接命中上面的定理。 -/
theorem coprime_X_pow_sub_one_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 10) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p11Q := by
  interval_cases k
  exacts [coprime_X_pow_sub_one_1, coprime_X_pow_sub_one_2, coprime_X_pow_sub_one_3,
    coprime_X_pow_sub_one_4, coprime_X_pow_sub_one_5, coprime_X_pow_sub_one_6,
    coprime_X_pow_sub_one_7, coprime_X_pow_sub_one_8, coprime_X_pow_sub_one_9,
    coprime_X_pow_sub_one_10]

/-! ## 五、`ℝ` 端对钉：同一互素性沿 `ℚ → ℝ` 提升 -/

/-- 把 `ℚ` 端的整链经 `ℚ → ℝ` 的环同态打过去，即得 `ℝ` 端同一结论：`X^k − 1` 与 `p11P`
（`p11Q_map` 保证 `p11Q` 落到 `p11P`）。这补上第 367 批「实域只能碰 `±1`」的那半格。 -/
theorem coprime_real_p11P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 10) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p11P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_X_pow_sub_one_range k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p11Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：十档识别 ＋ 十档 `Φ_d` 互素 ＋ 十档 `X^k − 1` 互素（`ℚ`）＋ `ℚ` 全称口径 ＋ `ℝ` 端全称口径，共 32 项合取。 -/
theorem cyclotomicAssemble_verdict :
    (phi1 = cyclotomic 1 ℚ) ∧
    (phi2 = cyclotomic 2 ℚ) ∧
    (phi3 = cyclotomic 3 ℚ) ∧
    (phi4 = cyclotomic 4 ℚ) ∧
    (phi5 = cyclotomic 5 ℚ) ∧
    (phi6 = cyclotomic 6 ℚ) ∧
    (phi7 = cyclotomic 7 ℚ) ∧
    (phi8 = cyclotomic 8 ℚ) ∧
    (phi9 = cyclotomic 9 ℚ) ∧
    (phi10 = cyclotomic 10 ℚ) ∧
    (IsCoprime (cyclotomic 1 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p11Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p11Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p11Q) ∧
    (∀ k, 1 ≤ k → k ≤ 10 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p11Q) ∧
    (∀ k, 1 ≤ k → k ≤ 10 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p11P) :=
  ⟨phi1_eq_cyclotomic,
   phi2_eq_cyclotomic,
   phi3_eq_cyclotomic,
   phi4_eq_cyclotomic,
   phi5_eq_cyclotomic,
   phi6_eq_cyclotomic,
   phi7_eq_cyclotomic,
   phi8_eq_cyclotomic,
   phi9_eq_cyclotomic,
   phi10_eq_cyclotomic,
   coprime_cyclotomic_1,
   coprime_cyclotomic_2,
   coprime_cyclotomic_3,
   coprime_cyclotomic_4,
   coprime_cyclotomic_5,
   coprime_cyclotomic_6,
   coprime_cyclotomic_7,
   coprime_cyclotomic_8,
   coprime_cyclotomic_9,
   coprime_cyclotomic_10,
   coprime_X_pow_sub_one_1,
   coprime_X_pow_sub_one_2,
   coprime_X_pow_sub_one_3,
   coprime_X_pow_sub_one_4,
   coprime_X_pow_sub_one_5,
   coprime_X_pow_sub_one_6,
   coprime_X_pow_sub_one_7,
   coprime_X_pow_sub_one_8,
   coprime_X_pow_sub_one_9,
   coprime_X_pow_sub_one_10,
   coprime_X_pow_sub_one_range,
   coprime_real_p11P_range⟩

end MUFPF.KoenigsCyclotomicAssemble
