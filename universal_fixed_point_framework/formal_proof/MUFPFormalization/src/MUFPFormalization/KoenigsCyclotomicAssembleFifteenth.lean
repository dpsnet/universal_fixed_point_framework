/-
Koenigs 分母链 · 第 379 批：`P₁₅` 的整链装配（`ℚ[X]` 上，`k ≤ 14 ＝ n − 1`）—— 命题 B（15）闭合

第 378 批（`KoenigsCyclotomicFifteenth`）在 `ℚ[X]` 上关掉了 `Φ_d`（`d = 1 … 14`）整除 `p15Q` 的
全部十四档，并把 `Φ_14` 认定为 `cyclotomic 14 ℚ`。本批只做一件事：把十四张非整除证书沿 369／372／376 的
引擎装成整链，让 `P₁₅` 走到 `IsCoprime (X^k − 1) p15Q`（`k = 1 … 14`）并提升到 `ℝ` 的 `p15P`。

**为什么 `k ≤ 14` 就是全部**：命题 B（`n`）要 `k ≤ n − 1`；`Φ_d` 进入 `X^k − 1` 的分解当且仅当 `d ∣ k`，
故 `k ≤ 14` 的因子集闭包恰为 `{1, …, 14}` —— 与 378 的识别范围重合，`Φ_14` 恰在 `k = 14` 这一档进入。
这是本批与 376（`P₁₄`，`k ≤ 13`）的唯一结构差别：**多一档 `k = 14`，而 `14` 的真因子是 `{1, 2, 7}`**，
故这一档要一次摘引三张证书（`coprime_phi1_15`、`coprime_phi2_15`、`coprime_phi7_15`）再加 `Φ_14` 自己。

结论：命题 B 在 `n = 15` **闭合**（`k ≤ 14`）。装配链至此为 `n = 11`（369，`k ≤ 10`）、`n = 12`（372，
`k ≤ 12`）、`n = 13`（373，`k ≤ 12`）、`n = 14`（376，`k ≤ 13`）、`n = 15`（本批，`k ≤ 14`）五档齐全。

诚实边界（四条）：
1. 只对 `P₁₅` 装链；`n ≥ 16` 需先造 `P₁₆` 与 `Φ_15`／`Φ_16`，本批不涉。
2. `Φ_d = cyclotomic d ℚ` 的识别按批分布：`Φ_1 … Φ_10`（369）、`Φ_11`／`Φ_12`（372）、`Φ_13`（375）、
   `Φ_14`（378）；本批只做汇总 `phi_ident_all_15`，不重证任何一条。
3. `IsCoprime` 是存在性（Bézout 系数存在），本批不给显式 `u, v`。
4. `ℝ` 端只由 `ℚ` 端经 `mapRingHom (algebraMap ℚ ℝ)` 打过去，不主张 `X^k − 1` 在 `ℝ` 上不可约。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicAssembleFourteenth
import MUFPFormalization.KoenigsCyclotomicFifteenth

namespace MUFPF.KoenigsCyclotomicAssembleFifteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsCyclotomicFourteenth
open MUFPF.KoenigsCyclotomicFifteenth
open MUFPF.KoenigsCyclotomicAssemble
open MUFPF.KoenigsCyclotomicAssembleTwelfth
open MUFPF.KoenigsCyclotomicAssembleThirteenth
open MUFPF.KoenigsCyclotomicAssembleFourteenth

set_option maxRecDepth 10000

/-! ## 一、识别全齐：`Φ_1 … Φ_14` 一次打包（跨四批引用，本模块不重证） -/

/-- 14 档识别汇总：`Φ_1 … Φ_10` 来自 369（`KoenigsCyclotomicAssemble`），`Φ_11`／`Φ_12` 来自 372
（`KoenigsCyclotomicAssembleTwelfth`），`Φ_13` 来自 375（`KoenigsCyclotomicFourteenth`），`Φ_14` 来自
378（`KoenigsCyclotomicFifteenth`）。本模块只做汇总，好让 `p15Q` 侧的所有引用都有单一出处。 -/
theorem phi_ident_all_15 :
    (phi1 = cyclotomic 1 ℚ)
    ∧
    (phi2 = cyclotomic 2 ℚ)
    ∧
    (phi3 = cyclotomic 3 ℚ)
    ∧
    (phi4 = cyclotomic 4 ℚ)
    ∧
    (phi5 = cyclotomic 5 ℚ)
    ∧
    (phi6 = cyclotomic 6 ℚ)
    ∧
    (phi7 = cyclotomic 7 ℚ)
    ∧
    (phi8 = cyclotomic 8 ℚ)
    ∧
    (phi9 = cyclotomic 9 ℚ)
    ∧
    (phi10 = cyclotomic 10 ℚ)
    ∧
    (phi11 = cyclotomic 11 ℚ)
    ∧
    (phi12 = cyclotomic 12 ℚ)
    ∧
    (phi13 = cyclotomic 13 ℚ)
    ∧
    (phi14 = cyclotomic 14 ℚ) :=
  ⟨phi1_eq_cyclotomic, phi2_eq_cyclotomic, phi3_eq_cyclotomic, phi4_eq_cyclotomic, phi5_eq_cyclotomic, phi6_eq_cyclotomic, phi7_eq_cyclotomic, phi8_eq_cyclotomic, phi9_eq_cyclotomic, phi10_eq_cyclotomic, phi11_eq_cyclotomic, phi12_eq_cyclotomic, phi13_eq_cyclotomic, phi14_eq_cyclotomic⟩

/-! ## 二、`IsCoprime (Φ_d) p15Q`（`d = 1 … 14`） -/

/-- `Φ_1` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_1 ∣ p15Q`。 -/
theorem coprime_phi1_15 : IsCoprime (cyclotomic 1 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1_15)

/-- `Φ_2` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_2 ∣ p15Q`。 -/
theorem coprime_phi2_15 : IsCoprime (cyclotomic 2 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2_15)

/-- `Φ_3` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_3 ∣ p15Q`。 -/
theorem coprime_phi3_15 : IsCoprime (cyclotomic 3 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3_15)

/-- `Φ_4` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_4 ∣ p15Q`。 -/
theorem coprime_phi4_15 : IsCoprime (cyclotomic 4 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4_15)

/-- `Φ_5` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_5 ∣ p15Q`。 -/
theorem coprime_phi5_15 : IsCoprime (cyclotomic 5 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5_15)

/-- `Φ_6` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_6 ∣ p15Q`。 -/
theorem coprime_phi6_15 : IsCoprime (cyclotomic 6 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6_15)

/-- `Φ_7` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_7 ∣ p15Q`。 -/
theorem coprime_phi7_15 : IsCoprime (cyclotomic 7 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7_15)

/-- `Φ_8` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_8 ∣ p15Q`。 -/
theorem coprime_phi8_15 : IsCoprime (cyclotomic 8 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8_15)

/-- `Φ_9` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_9 ∣ p15Q`。 -/
theorem coprime_phi9_15 : IsCoprime (cyclotomic 9 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9_15)

/-- `Φ_10` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_10 ∣ p15Q`。 -/
theorem coprime_phi10_15 : IsCoprime (cyclotomic 10 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10_15)

/-- `Φ_11` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_11 ∣ p15Q`。 -/
theorem coprime_phi11_15 : IsCoprime (cyclotomic 11 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi11_eq_cyclotomic] using not_dvd_phi11_15)

/-- `Φ_12` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_12 ∣ p15Q`。 -/
theorem coprime_phi12_15 : IsCoprime (cyclotomic 12 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi12_eq_cyclotomic] using not_dvd_phi12_15)

/-- `Φ_13` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_13 ∣ p15Q`。 -/
theorem coprime_phi13_15 : IsCoprime (cyclotomic 13 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi13_eq_cyclotomic] using not_dvd_phi13_15)

/-- `Φ_14` 与 `p15Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 378 批已机检
`¬ Φ_14 ∣ p15Q`。 -/
theorem coprime_phi14_15 : IsCoprime (cyclotomic 14 ℚ) p15Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi14_eq_cyclotomic] using not_dvd_phi14_15)

/-! ## 三、`IsCoprime (X^k − 1) p15Q`（`k = 1 … 14`）：整链装配 -/

/-- 装配引擎（`q` 留作变量）：`X^k − 1 = ∏_{d ∣ k} Φ_d`，逐个因子与 `q` 互素则整积与 `q` 互素。

**为什么把 `q` 提成变量**：`p15Q` 有 79 项，比 376 批的 `p14Q`（68 项）更重。若直接在 `p15Q` 上
做 `Finset.prod_induction`，谓词 `fun x => IsCoprime x p15Q` 每步的 defeq 检查都要展开这一坨 ——
373 首轮实测在 `maxHeartbeats 200000` 下 `k = 9 … 12` 全部 `timeout at whnf / isDefEq`，抬到
`1000000` 也只救回 `k = 9`，说明这病吃项宽、不吃心跳。对变量 `q` 一次装配后，逐档只做「因子集枚举 ＋
摘引 `coprime_phi{d}_15`」，每步主项是原子变量，心跳回到常态。
（同样的坑在 372 的 `p12Q` 47 项上还没显形，是 373 才撞出来的；376 沿用本写法一次过。） -/
theorem coprime_prod_divisors_15 (q : Polynomial ℚ) (k : ℕ) (hk : 0 < k)
    (H : ∀ d ∈ Nat.divisors k, IsCoprime (cyclotomic d ℚ) q) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) q := by
  rw [← prod_cyclotomic_eq_X_pow_sub_one hk ℚ]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  exact H x hx

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 1` 档。 -/
theorem coprime_pow1_15 : IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 1 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 1 = {1} from by decide] at hd
    simp only [Finset.mem_singleton] at hd
    rcases hd with rfl
    exacts [coprime_phi1_15])

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 2` 档。 -/
theorem coprime_pow2_15 : IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 2 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 2 = {1, 2} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15])

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 3` 档。 -/
theorem coprime_pow3_15 : IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 3 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 3 = {1, 3} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi3_15])

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 4` 档。 -/
theorem coprime_pow4_15 : IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 4 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 4 = {1, 2, 4} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi4_15])

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 5` 档。 -/
theorem coprime_pow5_15 : IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 5 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 5 = {1, 5} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi5_15])

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 6` 档。 -/
theorem coprime_pow6_15 : IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 6 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 6 = {1, 2, 3, 6} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi3_15, coprime_phi6_15])

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 7` 档。 -/
theorem coprime_pow7_15 : IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 7 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 7 = {1, 7} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi7_15])

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 8` 档。 -/
theorem coprime_pow8_15 : IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 8 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 8 = {1, 2, 4, 8} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi4_15, coprime_phi8_15])

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 9` 档。 -/
theorem coprime_pow9_15 : IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 9 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 9 = {1, 3, 9} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi3_15, coprime_phi9_15])

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 10` 档。 -/
theorem coprime_pow10_15 : IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 10 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 10 = {1, 2, 5, 10} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi5_15, coprime_phi10_15])

/-- `X^11 − 1 = ∏ d ∣ 11 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 11` 档。 -/
theorem coprime_pow11_15 : IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 11 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 11 = {1, 11} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi11_15])

/-- `X^12 − 1 = ∏ d ∣ 12 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 12` 档。 -/
theorem coprime_pow12_15 : IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 12 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 12 = {1, 2, 3, 4, 6, 12} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi3_15, coprime_phi4_15, coprime_phi6_15, coprime_phi12_15])

/-- `X^13 − 1 = ∏ d ∣ 13 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 13` 档。 -/
theorem coprime_pow13_15 : IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 13 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 13 = {1, 13} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_15, coprime_phi13_15])

/-- `X^14 − 1 = ∏ d ∣ 14 Φ_d`，每个因子都与 `p15Q` 互素 —— 命题 B（15）的 `k = 14` 档。 -/
theorem coprime_pow14_15 : IsCoprime ((X : Polynomial ℚ) ^ 14 - 1) p15Q :=
  coprime_prod_divisors_15 p15Q 14 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 14 = {1, 2, 7, 14} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_15, coprime_phi2_15, coprime_phi7_15, coprime_phi14_15])

/-- 整链的全称口径：凡 `1 ≤ k ≤ 14`，`X^k − 1` 与 `p15Q` 在 `ℚ[X]` 上互素。
`k ≤ 14 ＝ n − 1` 正是命题 B（`n = 15`）所要求的全部档位。 -/
theorem coprime_pow_range_15 (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 14) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p15Q := by
  interval_cases k
  exacts [coprime_pow1_15, coprime_pow2_15, coprime_pow3_15, coprime_pow4_15, coprime_pow5_15, coprime_pow6_15, coprime_pow7_15, coprime_pow8_15, coprime_pow9_15, coprime_pow10_15, coprime_pow11_15, coprime_pow12_15, coprime_pow13_15, coprime_pow14_15]

/-! ## 四、`ℝ` 端对钉：沿 `ℚ → ℝ` 提升到 `p15P` -/

/-- `X^k − 1` 与 `p15P` 互素（`k ≤ 14`）：由 `ℚ` 端整链经 `mapRingHom` 打过去，`p15Q_map` 保证落点是 `p15P`。 -/
theorem coprime_real_p15P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 14) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p15P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_pow_range_15 k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p15Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：14 档识别汇总 ＋ 14 档 `Φ_d` 互素 ＋ 14 档 `X^k − 1` 互素（`ℚ`）＋ `ℚ` 全称口径 ＋
`ℝ` 端全称口径，共 31 项合取。命题 B（15）由此闭合。 -/
theorem cyclotomicAssembleFifteenth_verdict :
    ((phi1 = cyclotomic 1 ℚ) ∧ (phi2 = cyclotomic 2 ℚ) ∧ (phi3 = cyclotomic 3 ℚ) ∧
     (phi4 = cyclotomic 4 ℚ) ∧ (phi5 = cyclotomic 5 ℚ) ∧ (phi6 = cyclotomic 6 ℚ) ∧
     (phi7 = cyclotomic 7 ℚ) ∧ (phi8 = cyclotomic 8 ℚ) ∧ (phi9 = cyclotomic 9 ℚ) ∧
     (phi10 = cyclotomic 10 ℚ) ∧ (phi11 = cyclotomic 11 ℚ) ∧ (phi12 = cyclotomic 12 ℚ) ∧
     (phi13 = cyclotomic 13 ℚ) ∧ (phi14 = cyclotomic 14 ℚ)) ∧
    (IsCoprime (cyclotomic 1 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 11 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 12 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 13 ℚ) p15Q) ∧
    (IsCoprime (cyclotomic 14 ℚ) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p15Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 14 - 1) p15Q) ∧
    (∀ k, 1 ≤ k → k ≤ 14 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p15Q) ∧
    (∀ k, 1 ≤ k → k ≤ 14 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p15P) :=
  ⟨phi_ident_all_15,
   coprime_phi1_15,
   coprime_phi2_15,
   coprime_phi3_15,
   coprime_phi4_15,
   coprime_phi5_15,
   coprime_phi6_15,
   coprime_phi7_15,
   coprime_phi8_15,
   coprime_phi9_15,
   coprime_phi10_15,
   coprime_phi11_15,
   coprime_phi12_15,
   coprime_phi13_15,
   coprime_phi14_15,
   coprime_pow1_15,
   coprime_pow2_15,
   coprime_pow3_15,
   coprime_pow4_15,
   coprime_pow5_15,
   coprime_pow6_15,
   coprime_pow7_15,
   coprime_pow8_15,
   coprime_pow9_15,
   coprime_pow10_15,
   coprime_pow11_15,
   coprime_pow12_15,
   coprime_pow13_15,
   coprime_pow14_15,
   coprime_pow_range_15,
   coprime_real_p15P_range⟩

end MUFPF.KoenigsCyclotomicAssembleFifteenth
