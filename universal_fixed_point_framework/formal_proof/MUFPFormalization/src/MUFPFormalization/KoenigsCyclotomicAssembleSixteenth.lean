/-
Koenigs 分母链 · 第 382 批：`P₁₆` 的整链装配（`ℚ[X]` 上，`k ≤ 15 ＝ n − 1`）—— 命题 B（16）闭合

第 381 批（`KoenigsCyclotomicSixteenth`）在 `ℚ[X]` 上关掉了 `Φ_d`（`d = 1 … 15`）整除 `p16Q` 的
全部十五档，并把 `Φ_15` 认定为 `cyclotomic 15 ℚ`。本批只做一件事：把十五张非整除证书沿 369／372／376／379 的
引擎装成整链，让 `P₁₆` 走到 `IsCoprime (X^k − 1) p16Q`（`k = 1 … 15`）并提升到 `ℝ` 的 `p16P`。

**为什么 `k ≤ 15` 就是全部**：命题 B（`n`）要 `k ≤ n − 1`；`Φ_d` 进入 `X^k − 1` 的分解当且仅当 `d ∣ k`，
故 `k ≤ 15` 的因子集闭包恰为 `{1, …, 15}` —— 与 381 的识别范围重合，`Φ_15` 恰在 `k = 15` 这一档进入。
这是本批与 379（`P₁₅`，`k ≤ 14`）的唯一结构差别：**多一档 `k = 15`，而 `15` 的真因子是 `{1, 3, 5}`**，
故这一档要一次摘引三张证书（`coprime_phi1_16`、`coprime_phi3_16`、`coprime_phi5_16`）再加 `Φ_15` 自己。
`15` 是装配链上**第一个非素数幂的非平凡阶**（`12 = 2²·3` 之后第一例带两个不同素因子且都 > 1 的奇数），
其因子集 `{1, 3, 5, 15}` 的四个成员**全部平方自由**，与 381 商余表里「商次高次系数为零」的
`{4, 8, 9, 12}` 无交集 —— 两条现象互不牵连（只记录）。

结论：命题 B 在 `n = 16` **闭合**（`k ≤ 15`）。装配链至此为 `n = 11`（369，`k ≤ 10`）、`n = 12`（372，
`k ≤ 12`）、`n = 13`（373，`k ≤ 12`）、`n = 14`（376，`k ≤ 13`）、`n = 15`（379，`k ≤ 14`）、
`n = 16`（本批，`k ≤ 15`）六档齐全。

诚实边界（四条）：
1. 只对 `P₁₆` 装链；`n ≥ 17` 需先造 `P₁₇` 与 `Φ_16`、`Φ_17`，本批不涉。
2. `Φ_d = cyclotomic d ℚ` 的识别按批分布：`Φ_1 … Φ_10`（369）、`Φ_11`／`Φ_12`（372）、`Φ_13`（375）、
   `Φ_14`（378）、`Φ_15`（381）；本批只做汇总 `phi_ident_all_16`，不重证任何一条。
3. `IsCoprime` 是存在性（Bézout 系数存在），本批不给显式 `u, v`。
4. `ℝ` 端只由 `ℚ` 端经 `mapRingHom (algebraMap ℚ ℝ)` 打过去，不主张 `X^k − 1` 在 `ℝ` 上不可约。
-/

import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicAssembleFifteenth
import MUFPFormalization.KoenigsCyclotomicSixteenth

namespace MUFPF.KoenigsCyclotomicAssembleSixteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsCyclotomicFourteenth
open MUFPF.KoenigsCyclotomicFifteenth
open MUFPF.KoenigsCyclotomicSixteenth
open MUFPF.KoenigsCyclotomicAssemble
open MUFPF.KoenigsCyclotomicAssembleTwelfth
open MUFPF.KoenigsCyclotomicAssembleThirteenth
open MUFPF.KoenigsCyclotomicAssembleFourteenth
open MUFPF.KoenigsCyclotomicAssembleFifteenth

set_option maxRecDepth 10000

/-! ## 一、识别全齐：`Φ_1 … Φ_15` 一次打包（跨五批引用，本模块不重证） -/

/-- 15 档识别汇总：`Φ_1 … Φ_10` 来自 369（`KoenigsCyclotomicAssemble`），`Φ_11`／`Φ_12` 来自 372
（`KoenigsCyclotomicAssembleTwelfth`），`Φ_13` 来自 375（`KoenigsCyclotomicFourteenth`），`Φ_14` 来自
378（`KoenigsCyclotomicFifteenth`），`Φ_15` 来自 381（`KoenigsCyclotomicSixteenth`）。本模块只做汇总，
好让 `p16Q` 侧的所有引用都有单一出处。 -/
theorem phi_ident_all_16 :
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
    (phi14 = cyclotomic 14 ℚ)
    ∧
    (phi15 = cyclotomic 15 ℚ) :=
  ⟨phi1_eq_cyclotomic, phi2_eq_cyclotomic, phi3_eq_cyclotomic, phi4_eq_cyclotomic, phi5_eq_cyclotomic, phi6_eq_cyclotomic, phi7_eq_cyclotomic, phi8_eq_cyclotomic, phi9_eq_cyclotomic, phi10_eq_cyclotomic, phi11_eq_cyclotomic, phi12_eq_cyclotomic, phi13_eq_cyclotomic, phi14_eq_cyclotomic, phi15_eq_cyclotomic⟩

/-! ## 二、`IsCoprime (Φ_d) p16Q`（`d = 1 … 15`） -/

/-- `Φ_1` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_1 ∣ p16Q`。 -/
theorem coprime_phi1_16 : IsCoprime (cyclotomic 1 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1_16)

/-- `Φ_2` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_2 ∣ p16Q`。 -/
theorem coprime_phi2_16 : IsCoprime (cyclotomic 2 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2_16)

/-- `Φ_3` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_3 ∣ p16Q`。 -/
theorem coprime_phi3_16 : IsCoprime (cyclotomic 3 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3_16)

/-- `Φ_4` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_4 ∣ p16Q`。 -/
theorem coprime_phi4_16 : IsCoprime (cyclotomic 4 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4_16)

/-- `Φ_5` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_5 ∣ p16Q`。 -/
theorem coprime_phi5_16 : IsCoprime (cyclotomic 5 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5_16)

/-- `Φ_6` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_6 ∣ p16Q`。 -/
theorem coprime_phi6_16 : IsCoprime (cyclotomic 6 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6_16)

/-- `Φ_7` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_7 ∣ p16Q`。 -/
theorem coprime_phi7_16 : IsCoprime (cyclotomic 7 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7_16)

/-- `Φ_8` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_8 ∣ p16Q`。 -/
theorem coprime_phi8_16 : IsCoprime (cyclotomic 8 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8_16)

/-- `Φ_9` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_9 ∣ p16Q`。 -/
theorem coprime_phi9_16 : IsCoprime (cyclotomic 9 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9_16)

/-- `Φ_10` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_10 ∣ p16Q`。 -/
theorem coprime_phi10_16 : IsCoprime (cyclotomic 10 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10_16)

/-- `Φ_11` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_11 ∣ p16Q`。 -/
theorem coprime_phi11_16 : IsCoprime (cyclotomic 11 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi11_eq_cyclotomic] using not_dvd_phi11_16)

/-- `Φ_12` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_12 ∣ p16Q`。 -/
theorem coprime_phi12_16 : IsCoprime (cyclotomic 12 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi12_eq_cyclotomic] using not_dvd_phi12_16)

/-- `Φ_13` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_13 ∣ p16Q`。 -/
theorem coprime_phi13_16 : IsCoprime (cyclotomic 13 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi13_eq_cyclotomic] using not_dvd_phi13_16)

/-- `Φ_14` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_14 ∣ p16Q`。 -/
theorem coprime_phi14_16 : IsCoprime (cyclotomic 14 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi14_eq_cyclotomic] using not_dvd_phi14_16)

/-- `Φ_15` 与 `p16Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 381 批已机检
`¬ Φ_15 ∣ p16Q`。 -/
theorem coprime_phi15_16 : IsCoprime (cyclotomic 15 ℚ) p16Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi15_eq_cyclotomic] using not_dvd_phi15_16)

/-! ## 三、`IsCoprime (X^k − 1) p16Q`（`k = 1 … 15`）：整链装配 -/

/-- 装配引擎（`q` 留作变量）：`X^k − 1 = ∏_{d ∣ k} Φ_d`，逐个因子与 `q` 互素则整积与 `q` 互素。

**为什么把 `q` 提成变量**：`p16Q` 有 93 项，比 379 批的 `p15Q`（79 项）与 376 批的 `p14Q`（68 项）都重。
373 首轮在 `p12Q`（47 项）上直接对多项式做 `Finset.prod_induction`，`k = 9 … 12` 全部
`timeout at whnf / isDefEq`，抬心跳到 `1000000` 也只救回 `k = 9` —— 这病吃项宽、不吃心跳。
381 的墙钟读数（单模块 1585 s，是 378 的 4.06 倍，而项数只涨 18%）进一步说明：本阶若在 `p16Q` 上直接装链，
代价是超线性的。对变量 `q` 一次装配后，逐档只做「因子集枚举 ＋ 摘引 `coprime_phi{d}_16`」，
每步主项是原子变量 —— 这是本阶的**必需**写法，不是优化。 -/
theorem coprime_prod_divisors_16 (q : Polynomial ℚ) (k : ℕ) (hk : 0 < k)
    (H : ∀ d ∈ Nat.divisors k, IsCoprime (cyclotomic d ℚ) q) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) q := by
  rw [← prod_cyclotomic_eq_X_pow_sub_one hk ℚ]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  exact H x hx

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 1` 档。 -/
theorem coprime_pow1_16 : IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 1 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 1 = {1} from by decide] at hd
    simp only [Finset.mem_singleton] at hd
    rcases hd with rfl
    exacts [coprime_phi1_16])

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 2` 档。 -/
theorem coprime_pow2_16 : IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 2 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 2 = {1, 2} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16])

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 3` 档。 -/
theorem coprime_pow3_16 : IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 3 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 3 = {1, 3} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi3_16])

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 4` 档。 -/
theorem coprime_pow4_16 : IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 4 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 4 = {1, 2, 4} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi4_16])

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 5` 档。 -/
theorem coprime_pow5_16 : IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 5 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 5 = {1, 5} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi5_16])

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 6` 档。 -/
theorem coprime_pow6_16 : IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 6 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 6 = {1, 2, 3, 6} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi3_16, coprime_phi6_16])

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 7` 档。 -/
theorem coprime_pow7_16 : IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 7 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 7 = {1, 7} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi7_16])

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 8` 档。 -/
theorem coprime_pow8_16 : IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 8 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 8 = {1, 2, 4, 8} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi4_16, coprime_phi8_16])

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 9` 档。 -/
theorem coprime_pow9_16 : IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 9 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 9 = {1, 3, 9} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi3_16, coprime_phi9_16])

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 10` 档。 -/
theorem coprime_pow10_16 : IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 10 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 10 = {1, 2, 5, 10} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi5_16, coprime_phi10_16])

/-- `X^11 − 1 = ∏ d ∣ 11 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 11` 档。 -/
theorem coprime_pow11_16 : IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 11 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 11 = {1, 11} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi11_16])

/-- `X^12 − 1 = ∏ d ∣ 12 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 12` 档。 -/
theorem coprime_pow12_16 : IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 12 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 12 = {1, 2, 3, 4, 6, 12} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi3_16, coprime_phi4_16, coprime_phi6_16, coprime_phi12_16])

/-- `X^13 − 1 = ∏ d ∣ 13 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 13` 档。 -/
theorem coprime_pow13_16 : IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 13 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 13 = {1, 13} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_16, coprime_phi13_16])

/-- `X^14 − 1 = ∏ d ∣ 14 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 14` 档。 -/
theorem coprime_pow14_16 : IsCoprime ((X : Polynomial ℚ) ^ 14 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 14 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 14 = {1, 2, 7, 14} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi2_16, coprime_phi7_16, coprime_phi14_16])

/-- `X^15 − 1 = ∏ d ∣ 15 Φ_d`，每个因子都与 `p16Q` 互素 —— 命题 B（16）的 `k = 15` 档。 -/
theorem coprime_pow15_16 : IsCoprime ((X : Polynomial ℚ) ^ 15 - 1) p16Q :=
  coprime_prod_divisors_16 p16Q 15 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 15 = {1, 3, 5, 15} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_16, coprime_phi3_16, coprime_phi5_16, coprime_phi15_16])

/-! ## 四、`ℝ` 端对钉：沿 `ℚ → ℝ` 提升到 `p16P` -/

/-- 整链的全称口径：凡 `1 ≤ k ≤ 15`，`X^k − 1` 与 `p16Q` 在 `ℚ[X]` 上互素。
`k ≤ 15 ＝ n − 1` 正是命题 B（`n = 16`）所要求的全部档位。 -/
theorem coprime_pow_range_16 (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 15) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p16Q := by
  interval_cases k
  exacts [coprime_pow1_16, coprime_pow2_16, coprime_pow3_16, coprime_pow4_16, coprime_pow5_16, coprime_pow6_16, coprime_pow7_16, coprime_pow8_16, coprime_pow9_16, coprime_pow10_16, coprime_pow11_16, coprime_pow12_16, coprime_pow13_16, coprime_pow14_16, coprime_pow15_16]

/-- `X^k − 1` 与 `p16P` 互素（`k ≤ 15`）：由 `ℚ` 端整链经 `mapRingHom` 打过去，`p16Q_map` 保证落点是 `p16P`。 -/
theorem coprime_real_p16P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 15) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p16P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_pow_range_16 k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p16Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：15 档识别汇总 ＋ 15 档 `Φ_d` 互素 ＋ 15 档 `X^k − 1` 互素（`ℚ`）＋ `ℚ` 全称口径 ＋
`ℝ` 端全称口径，共 33 项合取。命题 B（16）由此闭合。 -/
theorem cyclotomicAssembleSixteenth_verdict :
    ((phi1 = cyclotomic 1 ℚ) ∧ (phi2 = cyclotomic 2 ℚ) ∧ (phi3 = cyclotomic 3 ℚ) ∧
     (phi4 = cyclotomic 4 ℚ) ∧ (phi5 = cyclotomic 5 ℚ) ∧ (phi6 = cyclotomic 6 ℚ) ∧
     (phi7 = cyclotomic 7 ℚ) ∧ (phi8 = cyclotomic 8 ℚ) ∧ (phi9 = cyclotomic 9 ℚ) ∧
     (phi10 = cyclotomic 10 ℚ) ∧ (phi11 = cyclotomic 11 ℚ) ∧ (phi12 = cyclotomic 12 ℚ) ∧
     (phi13 = cyclotomic 13 ℚ) ∧ (phi14 = cyclotomic 14 ℚ) ∧ (phi15 = cyclotomic 15 ℚ)) ∧
    (IsCoprime (cyclotomic 1 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 11 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 12 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 13 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 14 ℚ) p16Q) ∧
    (IsCoprime (cyclotomic 15 ℚ) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 13 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 14 - 1) p16Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 15 - 1) p16Q) ∧
    (∀ k, 1 ≤ k → k ≤ 15 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p16Q) ∧
    (∀ k, 1 ≤ k → k ≤ 15 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p16P) :=
  ⟨phi_ident_all_16,
   coprime_phi1_16,
   coprime_phi2_16,
   coprime_phi3_16,
   coprime_phi4_16,
   coprime_phi5_16,
   coprime_phi6_16,
   coprime_phi7_16,
   coprime_phi8_16,
   coprime_phi9_16,
   coprime_phi10_16,
   coprime_phi11_16,
   coprime_phi12_16,
   coprime_phi13_16,
   coprime_phi14_16,
   coprime_phi15_16,
   coprime_pow1_16,
   coprime_pow2_16,
   coprime_pow3_16,
   coprime_pow4_16,
   coprime_pow5_16,
   coprime_pow6_16,
   coprime_pow7_16,
   coprime_pow8_16,
   coprime_pow9_16,
   coprime_pow10_16,
   coprime_pow11_16,
   coprime_pow12_16,
   coprime_pow13_16,
   coprime_pow14_16,
   coprime_pow15_16,
   coprime_pow_range_16,
   coprime_real_p16P_range⟩

end MUFPF.KoenigsCyclotomicAssembleSixteenth
