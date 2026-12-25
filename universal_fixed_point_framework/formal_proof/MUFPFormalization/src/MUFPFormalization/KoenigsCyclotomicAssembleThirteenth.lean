/-
Koenigs 分母链 · 第 373 批：`P₁₃` 的整链装配（`ℚ[X]` 上，`k ≤ 12 ＝ n − 1`）

第 371 批（`KoenigsCyclotomicThirteenth`）在 `ℚ[X]` 上排除了 `Φ_d`（`d = 1 … 12`）整除 `p13Q`；
第 372 批（`KoenigsCyclotomicAssembleTwelfth`）把 `Φ_11`、`Φ_12` 认定为 `cyclotomic d ℚ`，
并把 `P₁₂` 装配到 `k ≤ 12`。本批只做一件事：把 371 的 12 张非整除证书沿 369／372 的引擎装成整链，
让 `P₁₃` 也走到 `IsCoprime (X^k − 1) p13Q`（`k = 1 … 12`）并提升到 `ℝ` 的 `p13P`。

**为什么不必先造 `Φ_13`**：命题 B（`n`）只需 `k ≤ n − 1`；`Φ_d` 进入 `X^k − 1` 的分解当且仅当
`d ∣ k`，故 `k ≤ 12` 的因子集闭包恰为 `{1, …, 12}` —— 与 371 的识别范围重合。`Φ_13` 只在
`k = 13`（`P₁₄` 的命题 B）才用到。这一条正是第 372 批 §320.4 从 `k` 档规则推出的计划收益。

结论：命题 B 在 `n = 13` **闭合**（`k ≤ 12`），与 369（`P₁₁`，`k ≤ 10`）、372（`P₁₂`，`k ≤ 12`）
合成 `n = 11, 12, 13` 三档装配齐全。
-/
import Mathlib.Tactic
import MUFPFormalization.KoenigsCyclotomicAssembleTwelfth

namespace MUFPF.KoenigsCyclotomicAssembleThirteenth

open Polynomial
open MUFPF.KoenigsCyclotomic
open MUFPF.KoenigsPolyCoeffs
open MUFPF.KoenigsCyclotomicTwelfth
open MUFPF.KoenigsCyclotomicThirteenth
open MUFPF.KoenigsCyclotomicAssemble
open MUFPF.KoenigsCyclotomicAssembleTwelfth

set_option maxRecDepth 10000

/-! ## 一、识别全齐：`Φ_1 … Φ_12` 一次打包（跨三批引用，本模块不重证） -/

/-- 12 档识别汇总：`Φ_1 … Φ_10` 来自 369（`KoenigsCyclotomicAssemble`），`Φ_11`、`Φ_12` 来自
372（`KoenigsCyclotomicAssembleTwelfth`）。本模块只做汇总，好让 `p13Q` 侧的所有引用都有单一出处。 -/
theorem phi_ident_all_13 :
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
    (phi12 = cyclotomic 12 ℚ) :=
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
   phi11_eq_cyclotomic,
   phi12_eq_cyclotomic⟩

/-! ## 二、`IsCoprime (Φ_d) p13Q`（`d = 1 … 12`） -/

/-- `Φ_1` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_1 ∣ p13Q`。 -/
theorem coprime_phi1_13 : IsCoprime (cyclotomic 1 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi1_eq_cyclotomic] using not_dvd_phi1_13)

/-- `Φ_2` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_2 ∣ p13Q`。 -/
theorem coprime_phi2_13 : IsCoprime (cyclotomic 2 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi2_eq_cyclotomic] using not_dvd_phi2_13)

/-- `Φ_3` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_3 ∣ p13Q`。 -/
theorem coprime_phi3_13 : IsCoprime (cyclotomic 3 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi3_eq_cyclotomic] using not_dvd_phi3_13)

/-- `Φ_4` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_4 ∣ p13Q`。 -/
theorem coprime_phi4_13 : IsCoprime (cyclotomic 4 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi4_eq_cyclotomic] using not_dvd_phi4_13)

/-- `Φ_5` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_5 ∣ p13Q`。 -/
theorem coprime_phi5_13 : IsCoprime (cyclotomic 5 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi5_eq_cyclotomic] using not_dvd_phi5_13)

/-- `Φ_6` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_6 ∣ p13Q`。 -/
theorem coprime_phi6_13 : IsCoprime (cyclotomic 6 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi6_eq_cyclotomic] using not_dvd_phi6_13)

/-- `Φ_7` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_7 ∣ p13Q`。 -/
theorem coprime_phi7_13 : IsCoprime (cyclotomic 7 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi7_eq_cyclotomic] using not_dvd_phi7_13)

/-- `Φ_8` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_8 ∣ p13Q`。 -/
theorem coprime_phi8_13 : IsCoprime (cyclotomic 8 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi8_eq_cyclotomic] using not_dvd_phi8_13)

/-- `Φ_9` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_9 ∣ p13Q`。 -/
theorem coprime_phi9_13 : IsCoprime (cyclotomic 9 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi9_eq_cyclotomic] using not_dvd_phi9_13)

/-- `Φ_10` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_10 ∣ p13Q`。 -/
theorem coprime_phi10_13 : IsCoprime (cyclotomic 10 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi10_eq_cyclotomic] using not_dvd_phi10_13)

/-- `Φ_11` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_11 ∣ p13Q`。 -/
theorem coprime_phi11_13 : IsCoprime (cyclotomic 11 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi11_eq_cyclotomic] using not_dvd_phi11_13)

/-- `Φ_12` 与 `p13Q` 互素：`Φ_d` 在 `ℚ[X]` 上不可约（`cyclotomic.irreducible_rat`），而 371 批已机检
`¬ Φ_12 ∣ p13Q`。 -/
theorem coprime_phi12_13 : IsCoprime (cyclotomic 12 ℚ) p13Q :=
  coprime_of_not_dvd (by norm_num) (by simpa only [phi12_eq_cyclotomic] using not_dvd_phi12_13)

/-! ## 三、`IsCoprime (X^k − 1) p13Q`（`k = 1 … 12`）：整链装配 -/

/-- 装配引擎（`q` 留作变量）：`X^k − 1 = ∏_{d ∣ k} Φ_d`，逐个因子与 `q` 互素则整积与 `q` 互素。

**为什么把 `q` 提成变量**：`p13Q` 有 56 项，比 372 批的 `p12Q`（47 项）更重。若直接在 `p13Q` 上
做 `Finset.prod_induction`，谓词 `fun x => IsCoprime x p13Q` 每步的 defeq 检查都要展开这一坨，
373 首轮实测默认 `maxHeartbeats 200000` 时 `k = 9 … 12` 全部 `timeout at whnf / isDefEq`，
把上限抬到 1000000 也只是让 `k = 9` 勉强通过（`k = 10 … 12` 仍超时）—— 这不是加心跳能解的问题。
改成对变量 `q` 一次装配、逐档只做「因子集枚举 ＋ 摘引 `coprime_phi{d}_13`」后，每步的主项都是原子变量，
心跳回到常态。 -/
theorem coprime_prod_divisors_13 (q : Polynomial ℚ) (k : ℕ) (hk : 0 < k)
    (H : ∀ d ∈ Nat.divisors k, IsCoprime (cyclotomic d ℚ) q) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) q := by
  rw [← prod_cyclotomic_eq_X_pow_sub_one hk ℚ]
  refine Finset.prod_induction (fun i => cyclotomic i ℚ) (fun x => IsCoprime x q)
    (fun a b ha hb => IsCoprime.mul_left ha hb) isCoprime_one_left ?_
  intro x hx
  exact H x hx

/-- `X^1 − 1 = ∏ d ∣ 1 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 1` 档。 -/
theorem coprime_pow1_13 : IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 1 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 1 = {1} from by decide] at hd
    simp only [Finset.mem_singleton] at hd
    rcases hd with rfl
    exacts [coprime_phi1_13])

/-- `X^2 − 1 = ∏ d ∣ 2 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 2` 档。 -/
theorem coprime_pow2_13 : IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 2 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 2 = {1, 2} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13])

/-- `X^3 − 1 = ∏ d ∣ 3 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 3` 档。 -/
theorem coprime_pow3_13 : IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 3 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 3 = {1, 3} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_13, coprime_phi3_13])

/-- `X^4 − 1 = ∏ d ∣ 4 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 4` 档。 -/
theorem coprime_pow4_13 : IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 4 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 4 = {1, 2, 4} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13, coprime_phi4_13])

/-- `X^5 − 1 = ∏ d ∣ 5 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 5` 档。 -/
theorem coprime_pow5_13 : IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 5 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 5 = {1, 5} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_13, coprime_phi5_13])

/-- `X^6 − 1 = ∏ d ∣ 6 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 6` 档。 -/
theorem coprime_pow6_13 : IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 6 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 6 = {1, 2, 3, 6} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13, coprime_phi3_13, coprime_phi6_13])

/-- `X^7 − 1 = ∏ d ∣ 7 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 7` 档。 -/
theorem coprime_pow7_13 : IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 7 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 7 = {1, 7} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_13, coprime_phi7_13])

/-- `X^8 − 1 = ∏ d ∣ 8 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 8` 档。 -/
theorem coprime_pow8_13 : IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 8 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 8 = {1, 2, 4, 8} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13, coprime_phi4_13, coprime_phi8_13])

/-- `X^9 − 1 = ∏ d ∣ 9 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 9` 档。 -/
theorem coprime_pow9_13 : IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 9 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 9 = {1, 3, 9} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi3_13, coprime_phi9_13])

/-- `X^10 − 1 = ∏ d ∣ 10 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 10` 档。 -/
theorem coprime_pow10_13 : IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 10 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 10 = {1, 2, 5, 10} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13, coprime_phi5_13, coprime_phi10_13])

/-- `X^11 − 1 = ∏ d ∣ 11 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 11` 档。 -/
theorem coprime_pow11_13 : IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 11 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 11 = {1, 11} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl
    exacts [coprime_phi1_13, coprime_phi11_13])

/-- `X^12 − 1 = ∏ d ∣ 12 Φ_d`，每个因子都与 `p13Q` 互素 —— 命题 B 的 `k = 12` 档。 -/
theorem coprime_pow12_13 : IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p13Q :=
  coprime_prod_divisors_13 p13Q 12 (by norm_num) (by
    intro d hd
    rw [show Nat.divisors 12 = {1, 2, 3, 4, 6, 12} from by decide] at hd
    simp only [Finset.mem_insert, Finset.mem_singleton] at hd
    rcases hd with rfl | rfl | rfl | rfl | rfl | rfl
    exacts [coprime_phi1_13, coprime_phi2_13, coprime_phi3_13, coprime_phi4_13, coprime_phi6_13, coprime_phi12_13])

/-- 整链的全称口径：凡 `1 ≤ k ≤ 12`，`X^k − 1` 与 `p13Q` 在 `ℚ[X]` 上互素。
`k ≤ 12 ＝ n − 1` 正是命题 B（`n = 13`）所要求的全部档位。 -/
theorem coprime_pow_range_13 (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 12) :
    IsCoprime ((X : Polynomial ℚ) ^ k - 1) p13Q := by
  interval_cases k
  exacts [coprime_pow1_13, coprime_pow2_13, coprime_pow3_13, coprime_pow4_13,
    coprime_pow5_13, coprime_pow6_13, coprime_pow7_13, coprime_pow8_13,
    coprime_pow9_13, coprime_pow10_13, coprime_pow11_13, coprime_pow12_13]

/-! ## 四、`ℝ` 端对钉：沿 `ℚ → ℝ` 提升到 `p13P` -/

/-- `X^k − 1` 与 `p13P` 互素（`k ≤ 12`）：由 `ℚ` 端整链经 `mapRingHom` 打过去，`p13Q_map` 保证落点是 `p13P`。 -/
theorem coprime_real_p13P_range (k : ℕ) (hk1 : 1 ≤ k) (hk : k ≤ 12) :
    IsCoprime ((X : Polynomial ℝ) ^ k - 1) p13P := by
  have h := IsCoprime.map (R := Polynomial ℚ) (S := Polynomial ℝ)
    (coprime_pow_range_13 k hk1 hk) (Polynomial.mapRingHom (algebraMap ℚ ℝ))
  simp only [Polynomial.coe_mapRingHom] at h
  simpa only [Polynomial.map_sub, Polynomial.map_pow, Polynomial.map_one, Polynomial.map_X,
    p13Q_map, Polynomial.mapRingHom, Polynomial.map_C, map_one] using h

/-- 本批判词：12 档识别汇总 ＋ 12 档 `Φ_d` 互素 ＋ 12 档 `X^k − 1` 互素（`ℚ`）＋ `ℚ` 全称口径 ＋
`ℝ` 端全称口径，共 27 项合取。 -/
theorem cyclotomicAssembleThirteenth_verdict :
    ((phi1 = cyclotomic 1 ℚ) ∧ (phi2 = cyclotomic 2 ℚ) ∧ (phi3 = cyclotomic 3 ℚ) ∧
     (phi4 = cyclotomic 4 ℚ) ∧ (phi5 = cyclotomic 5 ℚ) ∧ (phi6 = cyclotomic 6 ℚ) ∧
     (phi7 = cyclotomic 7 ℚ) ∧ (phi8 = cyclotomic 8 ℚ) ∧ (phi9 = cyclotomic 9 ℚ) ∧
     (phi10 = cyclotomic 10 ℚ) ∧ (phi11 = cyclotomic 11 ℚ) ∧ (phi12 = cyclotomic 12 ℚ)) ∧
    (IsCoprime (cyclotomic 1 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 2 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 3 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 4 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 5 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 6 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 7 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 8 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 9 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 10 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 11 ℚ) p13Q) ∧
    (IsCoprime (cyclotomic 12 ℚ) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 1 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 2 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 3 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 4 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 5 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 6 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 7 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 8 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 9 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 10 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 11 - 1) p13Q) ∧
    (IsCoprime ((X : Polynomial ℚ) ^ 12 - 1) p13Q) ∧
    (∀ k, 1 ≤ k → k ≤ 12 → IsCoprime ((X : Polynomial ℚ) ^ k - 1) p13Q) ∧
    (∀ k, 1 ≤ k → k ≤ 12 → IsCoprime ((X : Polynomial ℝ) ^ k - 1) p13P) :=
  ⟨phi_ident_all_13,
   coprime_phi1_13,
   coprime_phi2_13,
   coprime_phi3_13,
   coprime_phi4_13,
   coprime_phi5_13,
   coprime_phi6_13,
   coprime_phi7_13,
   coprime_phi8_13,
   coprime_phi9_13,
   coprime_phi10_13,
   coprime_phi11_13,
   coprime_phi12_13,
   coprime_pow1_13,
   coprime_pow2_13,
   coprime_pow3_13,
   coprime_pow4_13,
   coprime_pow5_13,
   coprime_pow6_13,
   coprime_pow7_13,
   coprime_pow8_13,
   coprime_pow9_13,
   coprime_pow10_13,
   coprime_pow11_13,
   coprime_pow12_13,
   coprime_pow_range_13,
   coprime_real_p13P_range⟩

end MUFPF.KoenigsCyclotomicAssembleThirteenth
