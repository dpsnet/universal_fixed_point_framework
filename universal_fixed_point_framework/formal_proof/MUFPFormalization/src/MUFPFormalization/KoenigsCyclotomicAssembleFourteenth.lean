/-
Koenigs 分母链 · 第 376 批：`P₁₄` 的整链装配（`ℚ[X]` 上，`k ≤ 13 ＝ n − 1`）—— 命题 B（14）闭合

第 375 批（`KoenigsCyclotomicFourteenth`）在 `ℚ[X]` 上关掉了 `Φ_d`（`d = 1 … 13`）整除 `p14Q` 的全部
十三档，并把 `Φ_13` 认定为 `cyclotomic 13 ℚ`。本批只做一件事：把十三张非整除证书沿 369／372 的引擎装成
整链，让 `P₁₄` 走到 `IsCoprime (X^k − 1) p14Q`（`k = 1 … 13`）并提升到 `ℝ` 的 `p14P`。

**为什么 `k ≤ 13` 就是全部**：命题 B（`n`）要 `k ≤ n − 1`；`Φ_d` 进入 `X^k − 1` 的分解当且仅当 `d ∣ k`，
故 `k ≤ 13` 的因子集闭包恰为 `{1, …, 13}` —— 与 375 的识别范围重合，`Φ_13` 恰在 `k = 13` 这一档进入，
这也是 373（`P₁₃`，`k ≤ 12`，不必造 `Φ_13`）与本批的唯一结构差别。

结论：命题 B 在 `n = 14` **闭合**（`k ≤ 13`）。装配链至此为 `n = 11`（369，`k ≤ 10`）、`n = 12`（372，
`k ≤ 12`）、`n = 13`（373，`k ≤ 12`）、`n = 14`（本批，`k ≤ 13`）四档齐全。

诚实边界（四条）：
1. 只对 `P₁₄` 装链；`n ≥ 15` 需先造 `P₁₅` 与 `Φ_14`…`Φ_15`，本批不涉。
2. `Φ_d = cyclotomic d ℚ` 的识别按批分布：`Φ_1 … Φ_10`（369）、`Φ_11`／`Φ_12`（372）、`Φ_13`（375）；
   本批只做汇总 `phi_ident_all_14`，不重证任何一条。
3. `IsCoprime` 是存在性（Bézout 系数存在），本批不给显式 `u, v`。
4. `ℝ` 端只由 `ℚ` 端经 `mapRingHom (algebraMap ℚ ℝ)` 打过去，不主张 `X^k − 1` 在 `ℝ` 上不可约。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicAssembleThirteenth
import MUFPFormalization.KoenigsCyclotomicFourteenth

namespace MUFPF.KoenigsCyclotomicAssembleFourteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsCyclotomicAssemble
open MUFPF.KoenigsCyclotomicAssembleTwelfth
open MUFPF.KoenigsCyclotomicAssembleThirteenth
open MUFPF.KoenigsCyclotomicFourteenth

set_option maxRecDepth 10000

/-! ## 一、识别全齐：`Φ_1 … Φ_13` 一次打包（跨四批引用，本模块不重证） -/

/-- 13 档识别汇总：`Φ_1 … Φ_10` 来自 369（`KoenigsCyclotomicAssemble`），`Φ_11`／`Φ_12` 来自 372
（`KoenigsCyclotomicAssembleTwelfth`），`Φ_13` 来自 375（`KoenigsCyclotomicFourteenth`）。
本模块只做汇总，好让 `p14Q` 侧的所有引用都有单一出处。 -/
theorem phi_ident_all_14 :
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
    (phi11 = cyclotomic 11 ℚ) ∧
    (phi12 = cyclotomic 12 ℚ) ∧
    (phi13 = cyclotomic 13 ℚ) :=
  ⟨phi1_eq_cyclotomic, phi2_eq_cyclotomic, phi3_eq_cyclotomic, phi4_eq_cyclotomic, phi5_eq_cyclotomic, phi6_eq_cyclotomic, phi7_eq_cyclotomic, phi8_eq_cyclotomic, phi9_eq_cyclotomic, phi10_eq_cyclotomic, phi11_eq_cyclotomic, phi12_eq_cyclotomic, phi13_eq_cyclotomic⟩

/-! ## 二、`IsCoprime (Φ_d) p14Q`（`d = 1 … 13`） -/

/-- `Φ_1` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_1 ∣ p14Q`。 -/
theorem coprime_phi1_14 : IsCoprime (cyclotomic 1 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1_14)

/-- `Φ_2` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_2 ∣ p14Q`。 -/
theorem coprime_phi2_14 : IsCoprime (cyclotomic 2 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2_14)

/-- `Φ_3` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_3 ∣ p14Q`。 -/
theorem coprime_phi3_14 : IsCoprime (cyclotomic 3 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3_14)

/-- `Φ_4` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_4 ∣ p14Q`。 -/
theorem coprime_phi4_14 : IsCoprime (cyclotomic 4 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4_14)

/-- `Φ_5` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_5 ∣ p14Q`。 -/
theorem coprime_phi5_14 : IsCoprime (cyclotomic 5 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5_14)

/-- `Φ_6` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_6 ∣ p14Q`。 -/
theorem coprime_phi6_14 : IsCoprime (cyclotomic 6 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6_14)

/-- `Φ_7` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_7 ∣ p14Q`。 -/
theorem coprime_phi7_14 : IsCoprime (cyclotomic 7 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7_14)

/-- `Φ_8` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_8 ∣ p14Q`。 -/
theorem coprime_phi8_14 : IsCoprime (cyclotomic 8 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8_14)

/-- `Φ_9` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_9 ∣ p14Q`。 -/
theorem coprime_phi9_14 : IsCoprime (cyclotomic 9 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9_14)

/-- `Φ_10` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_10 ∣ p14Q`。 -/
theorem coprime_phi10_14 : IsCoprime (cyclotomic 10 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10_14)

/-- `Φ_11` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_11 ∣ p14Q`。 -/
theorem coprime_phi11_14 : IsCoprime (cyclotomic 11 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi11_eq_cyclotomic] using not_dvd_phi11_14)

/-- `Φ_12` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_12 ∣ p14Q`。 -/
theorem coprime_phi12_14 : IsCoprime (cyclotomic 12 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi12_eq_cyclotomic] using not_dvd_phi12_14)

/-- `Φ_13` 与 `p14Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 375 批已机检
`¬ Φ_13 ∣ p14Q`。 -/
theorem coprime_phi13_14 : IsCoprime (cyclotomic 13 ℚ) p14Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi13_eq_cyclotomic] using not_dvd_phi13_14)

/-! ## 三、`IsCoprime (X^k − 1) p14Q`（`k = 1 … 13`）：整链装配 -/

/-- 装配引擎（`q` 留作变量）：`X^k − 1 = ∏_{d ∣ k} Φ_d`，逐个因子与 `q` 互素则整积与 `q` 互素。

**为什么把 `q` 提成变量**：`p14Q` 有 68 项，比 373 批的 `p13Q`（56 项）更重。若直接在 `p14Q` 上
做 `Finset.prod_induction`，谓词 `fun x => IsCoprime x p14Q` 每步的 defeq 检查都要展开这一坨 ——
373 首轮实测在 `maxHeartbeats 200000` 下 `k = 9 … 12` 全部 `timeout at whnf / isDefEq`，抬到
`1000000` 也只救回 `k = 9`，说明这病吃项宽、不吃心跳。对变量 `q` 一次装配后，逐档只做「因子集枚举 ＋
摘引 `coprime_phi{d}_14`」，每步主项是原子变量，心跳回到常态。
（同样的问题在 372 的 `p12Q` 47 项上还没显形，是 373 才撞出来的。） -/
theorem coprime_prod_divisors_14 (q : Polynomial ℚ) (k : ℕ) (hk : 0 < k)
    (H : ∀ d ∈ Nat.divisors k, IsCoprime (cyclotomic d ℚ) q) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) q := by
  rw [← prod_cyclotomic_eq_X_pow_sub_one hk ℚ]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  exact H x hx

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 1` 档。 -/
theorem coprime_pow1_14 : IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 1 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 1 = {1} from by decide] at hd
    simp only [Finset.mem_singleton] at hd
    rcases hd with rfl
    exacts [coprime_phi1_14])

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 2` 档。 -/
theorem coprime_pow2_14 : IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 2 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 2 = {1, 2} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14])

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 3` 档。 -/
theorem coprime_pow3_14 : IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 3 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 3 = {1, 3} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi3_14])

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 4` 档。 -/
theorem coprime_pow4_14 : IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 4 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 4 = {1, 2, 4} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14, coprime_phi4_14])

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 5` 档。 -/
theorem coprime_pow5_14 : IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 5 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 5 = {1, 5} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi5_14])

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 6` 档。 -/
theorem coprime_pow6_14 : IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 6 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 6 = {1, 2, 3, 6} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14, coprime_phi3_14, coprime_phi6_14])

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 7` 档。 -/
theorem coprime_pow7_14 : IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 7 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 7 = {1, 7} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi7_14])

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 8` 档。 -/
theorem coprime_pow8_14 : IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 8 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 8 = {1, 2, 4, 8} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14, coprime_phi4_14, coprime_phi8_14])

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 9` 档。 -/
theorem coprime_pow9_14 : IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 9 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 9 = {1, 3, 9} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi3_14, coprime_phi9_14])

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 10` 档。 -/
theorem coprime_pow10_14 : IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 10 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 10 = {1, 2, 5, 10} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14, coprime_phi5_14, coprime_phi10_14])

/-- `X^11 − 1 = ∏ d ∣ 11 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 11` 档。 -/
theorem coprime_pow11_14 : IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 11 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 11 = {1, 11} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi11_14])

/-- `X^12 − 1 = ∏ d ∣ 12 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 12` 档。 -/
theorem coprime_pow12_14 : IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 12 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 12 = {1, 2, 3, 4, 6, 12} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    exacts [coprime_phi1_14, coprime_phi2_14, coprime_phi3_14, coprime_phi4_14, coprime_phi6_14, coprime_phi12_14])

/-- `X^13 − 1 = ∏ d ∣ 13 Φ_d`，每个因子都与 `p14Q` 互素 —— 命题 B（14）的 `k = 13` 档。 -/
theorem coprime_pow13_14 : IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p14Q :=
  coprime_prod_divisors_14 p14Q 13 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 13 = {1, 13} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_14, coprime_phi13_14])

/-- 整链的全称口径：凡 `1 ≤ k ≤ 13`，`X^k − 1` 与 `p14Q` 在 `ℚ[X]` 上互素。
`k ≤ 13 ＝ n − 1` 正是命题 B（`n = 14`）所要求的全部档位。 -/
theorem coprime_pow_range_14 (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 13) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p14Q := by
  interval_cases k
  exacts [coprime_pow1_14, coprime_pow2_14, coprime_pow3_14, coprime_pow4_14, coprime_pow5_14, coprime_pow6_14, coprime_pow7_14, coprime_pow8_14, coprime_pow9_14, coprime_pow10_14, coprime_pow11_14, coprime_pow12_14, coprime_pow13_14]

/-! ## 四、`ℝ` 端对钉：沿 `ℚ → ℝ` 提升到 `p14P` -/

/-- `X^k − 1` 与 `p14P` 互素（`k ≤ 13`）：由 `ℚ` 端整链经 `mapRingHom` 打过去，`p14Q_map` 保证落点是 `p14P`。 -/
theorem coprime_real_p14P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 13) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p14P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_pow_range_14 k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p14Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：13 档识别汇总 ＋ 13 档 `Φ_d` 互素 ＋ 13 档 `X^k − 1` 互素（`ℚ`）＋ `ℚ` 全称口径 ＋
`ℝ` 端全称口径，共 29 项合取。命题 B（14）由此闭合。 -/
theorem cyclotomicAssembleFourteenth_verdict :
    ((phi1 = cyclotomic 1 ℚ) ∧ (phi2 = cyclotomic 2 ℚ) ∧ (phi3 = cyclotomic 3 ℚ) ∧
     (phi4 = cyclotomic 4 ℚ) ∧ (phi5 = cyclotomic 5 ℚ) ∧ (phi6 = cyclotomic 6 ℚ) ∧
     (phi7 = cyclotomic 7 ℚ) ∧ (phi8 = cyclotomic 8 ℚ) ∧ (phi9 = cyclotomic 9 ℚ) ∧
     (phi10 = cyclotomic 10 ℚ) ∧ (phi11 = cyclotomic 11 ℚ) ∧ (phi12 = cyclotomic 12 ℚ) ∧
     (phi13 = cyclotomic 13 ℚ)) ∧
    (IsCoprime (cyclotomic 1 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 11 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 12 ℚ) p14Q) ∧
    (IsCoprime (cyclotomic 13 ℚ) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p14Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p14Q) ∧
    (∀ k, 1 ≤ k → k ≤ 13 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p14Q) ∧
    (∀ k, 1 ≤ k → k ≤ 13 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p14P) :=
  ⟨phi_ident_all_14,
   coprime_phi1_14,
   coprime_phi2_14,
   coprime_phi3_14,
   coprime_phi4_14,
   coprime_phi5_14,
   coprime_phi6_14,
   coprime_phi7_14,
   coprime_phi8_14,
   coprime_phi9_14,
   coprime_phi10_14,
   coprime_phi11_14,
   coprime_phi12_14,
   coprime_phi13_14,
   coprime_pow1_14,
   coprime_pow2_14,
   coprime_pow3_14,
   coprime_pow4_14,
   coprime_pow5_14,
   coprime_pow6_14,
   coprime_pow7_14,
   coprime_pow8_14,
   coprime_pow9_14,
   coprime_pow10_14,
   coprime_pow11_14,
   coprime_pow12_14,
   coprime_pow13_14,
   coprime_pow_range_14,
   coprime_real_p14P_range⟩

end MUFPF.KoenigsCyclotomicAssembleFourteenth
