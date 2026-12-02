/-
# `NegOneSufficient`（§171，第 222 批）：`-1` 的平方性——充分方向 `4 ∣ q − 1`

## 定位

§170 只给了必要方向（`-1 ∈ S → 4 ∣ q − 1`）与逆否，并在 §170.7 记下充分方向的路线。
本批按那条路线走完，把判据补成 `↔`。

## 结果

1. `Kˣ` 的生成元（`RingTheory/IntegralDomain.lean:144` 的 `instance [Finite Rˣ] : IsCyclic Rˣ`）
   与 `orderOf_eq_card_of_forall_mem_zpowers`；
2. ★★★★`pow_half_eq_neg_one`：`4 ∣ n` 时 `g ^ (n / 2) = -1`——`(g^(n/2))² = g^n = 1`、
   `sq_eq_one_iff` 摊成 `±1`、`g^(n/2) ≠ 1`（否则 `n ∣ n/2`，与 `n/2 < n` 冲突）；
3. ★★★★`exists_sq_eq_neg_one_of_four_dvd`：取 `z = g ^ (n / 4)`，`z * z = g^(n/2) = -1`；
4. ★★★★`neg_one_mem_sqImageSet_iff_four_dvd`：§170 的必要方向 + 本批的充分方向；
5. ★★★★`four_dvd_iff_exists_orderOf_eq_four`：`4 ∣ |Kˣ| ⟺ 存在 4 阶元`（两侧都由 §170 的
   `orderOf_eq_four_of_val_sq` 与 `orderOf_dvd_natCard` 提供，本批把它们接成一条 `↔`）。

## 诚实边界（§171.6）

- 算术接口只做了 `n = 4m` 的两条（`4m/2 = 2m`、`4m/4 = m`），没有做一般 `Even`/整除的
  `n/2 + n/2 = n`——充分方向只需要 `4 ∣ n` 这一支，一般化的收益不明；
- `-1` 的平方性与「二次剩余计数」（`|S|` 内 `-1` 的位置）仍未合成一张表，属描述层；
- `degenerate_ncard` 的 `Fin n` 参数化仍挂账（跨批）。

依赖：§170 `NegOneSquare`（`orderOf_neg_one`、`orderOf_eq_four_of_val_sq`、逆否）、
§169 `SquareImageShape`、§165 `FullInvariantImage`（`card_units_nat_eq`）。
-/

import MUFPFormalization.NegOneSquare
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.FullInvariantImage
open MUFPF.NegOneSquare
open MUFPF.SquareImageObject

namespace MUFPF.NegOneSufficient

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 生成元与阶 -/

/-- ★★★ `Kˣ` 有生成元（有限域的乘法群循环；实例来源 `RingTheory/IntegralDomain.lean:144`）。 -/
theorem exists_generator_units : ∃ g : Kˣ, ∀ x, x ∈ Subgroup.zpowers g :=
  IsCyclic.exists_generator

/-- ★★★ 生成元的阶等于单位群基数。 -/
theorem orderOf_generator {g : Kˣ} (hg : ∀ x, x ∈ Subgroup.zpowers g) :
    orderOf g = Nat.card Kˣ :=
  orderOf_eq_card_of_forall_mem_zpowers hg

/-! ## 2. `n = 4m` 的两条算术 -/

/-- `4 * m / 2 = 2 * m`。 -/
theorem half_of_four_mul (m : ℕ) : 4 * m / 2 = 2 * m := by
  rw [show (4 : ℕ) * m = 2 * (2 * m) by ring]
  exact Nat.mul_div_right (2 * m) (by norm_num : (0:ℕ) < 2)

/-- `4 * m / 4 = m`。 -/
theorem quarter_of_four_mul (m : ℕ) : 4 * m / 4 = m := by
  exact Nat.mul_div_right m (by norm_num : (0:ℕ) < 4)

/-! ## 3. 半次幂是 `-1` -/

/-- ★★★★ 生成元的 `n/2` 次幂恰是 `-1`（`n = |Kˣ|` 且 `4 ∣ n`）。 -/
theorem pow_half_eq_neg_one (h2 : (-1 : K) ≠ 1) {g : Kˣ}
    (hg : ∀ x, x ∈ Subgroup.zpowers g) (h4 : 4 ∣ Nat.card Kˣ) :
    g ^ (Nat.card Kˣ / 2) = -1 := by
  have hord : orderOf g = Nat.card Kˣ := orderOf_eq_card_of_forall_mem_zpowers hg
  obtain ⟨m, hm⟩ := h4
  have hmpos : 0 < m := by
    rcases Nat.eq_zero_or_pos m with h | h
    · rw [h, mul_zero] at hm
      have hpos : 0 < Nat.card Kˣ := Nat.card_pos
      omega
    · exact h
  have hpow : g ^ Nat.card Kˣ = 1 := by
    rw [← hord]
    exact pow_orderOf_eq_one g
  have h2m : Nat.card Kˣ / 2 = 2 * m := by
    rw [hm]
    exact half_of_four_mul m
  have hsum : Nat.card Kˣ / 2 + Nat.card Kˣ / 2 = Nat.card Kˣ := by
    rw [h2m, hm]
    ring
  have hsq : g ^ (Nat.card Kˣ / 2) * g ^ (Nat.card Kˣ / 2) = 1 := by
    rw [← pow_add, hsum, hpow]
  have hval : ((g ^ (Nat.card Kˣ / 2) : Kˣ) : K) = 1 ∨ ((g ^ (Nat.card Kˣ / 2) : Kˣ) : K) = -1 := by
    have hsqK : (((g ^ (Nat.card Kˣ / 2) : Kˣ) : K)) ^ 2 = 1 := by
      rw [pow_two]
      simpa using congrArg Units.val hsq
    exact sq_eq_one_iff.mp hsqK
  rcases hval with h1 | h1
  · exfalso
    have hpow1 : g ^ (Nat.card Kˣ / 2) = 1 := by
      refine Units.ext ?_
      simpa using h1
    have hdvd : orderOf g ∣ Nat.card Kˣ / 2 := orderOf_dvd_iff_pow_eq_one.mpr hpow1
    rw [hord] at hdvd
    have hpos2 : 0 < Nat.card Kˣ / 2 := by
      rw [h2m]
      omega
    have hlt : Nat.card Kˣ / 2 < Nat.card Kˣ := by
      rw [h2m, hm]
      omega
    exact Nat.not_dvd_of_pos_of_lt hpos2 hlt hdvd
  · refine Units.ext ?_
    simpa using h1

/-! ## 4. 充分方向：存在平方根 `-1` -/

/-- ★★★★ `4 ∣ |Kˣ|` ⟹ 存在单位 `z` 使 `z * z = -1`（取 `z = g ^ (n/4)`）。 -/
theorem exists_sq_eq_neg_one_of_four_dvd (h2 : (-1 : K) ≠ 1) (h4 : 4 ∣ Nat.card Kˣ) :
    ∃ z : Kˣ, (z : K) * (z : K) = -1 := by
  obtain ⟨g, hg⟩ := IsCyclic.exists_generator (α := Kˣ)
  have hhalf : g ^ (Nat.card Kˣ / 2) = -1 := pow_half_eq_neg_one h2 hg h4
  obtain ⟨m, hm⟩ := h4
  have h2m : Nat.card Kˣ / 2 = 2 * m := by
    rw [hm]
    exact half_of_four_mul m
  have hquarter : Nat.card Kˣ / 4 = m := by
    rw [hm]
    exact quarter_of_four_mul m
  refine ⟨g ^ (Nat.card Kˣ / 4), ?_⟩
  have hzu : (g ^ (Nat.card Kˣ / 4) : Kˣ) * (g ^ (Nat.card Kˣ / 4)) = -1 := by
    rw [← pow_two, ← pow_mul, hquarter, show m * 2 = 2 * m by ring, ← h2m]
    exact hhalf
  simpa using congrArg Units.val hzu

/-- ★★★ `-1` 在平方值集里 ⟺ 存在单位的平方是 `-1`（写在 `K` 侧的等号方向）。 -/
theorem neg_one_mem_sqImageSet_iff_exists :
    (-1 : K) ∈ sqImageSet K ↔ ∃ z : Kˣ, (z : K) * (z : K) = -1 := by
  rw [mem_sqImageSet_iff]
  constructor
  · rintro ⟨z, hz⟩
    exact ⟨z, hz.symm⟩
  · rintro ⟨z, hz⟩
    exact ⟨z, hz.symm⟩

/-! ## 5. 判据补成 `↔` -/

/-- ★★★★ `4 ∣ |Kˣ| ⟺ 存在 4 阶元`。 -/
theorem four_dvd_iff_exists_orderOf_eq_four (h2 : (-1 : K) ≠ 1) :
    4 ∣ Nat.card Kˣ ↔ ∃ z : Kˣ, orderOf z = 4 := by
  constructor
  · intro h4
    obtain ⟨z, hz⟩ := exists_sq_eq_neg_one_of_four_dvd h2 h4
    exact ⟨z, orderOf_eq_four_of_val_sq h2 hz⟩
  · rintro ⟨z, hz⟩
    have h := orderOf_dvd_natCard z
    rwa [hz] at h

/-- ★★★★ `-1` 的平方性判据：奇特征下 `-1 ∈ sqImageSet K ⟺ 4 ∣ q − 1`。 -/
theorem neg_one_mem_sqImageSet_iff_four_dvd (h2 : (-1 : K) ≠ 1) :
    (-1 : K) ∈ sqImageSet K ↔ 4 ∣ Fintype.card K - 1 := by
  constructor
  · intro h
    exact four_dvd_card_sub_one_of_neg_one_mem h2 h
  · intro h
    have h4 : 4 ∣ Nat.card Kˣ := by
      rw [card_units_nat_eq]
      exact h
    obtain ⟨z, hz⟩ := exists_sq_eq_neg_one_of_four_dvd h2 h4
    exact (mem_sqImageSet_iff (-1 : K)).mpr ⟨z, hz.symm⟩

/-! ## 6. 判决 -/

/-- ★★★★ §171 判决（四合取）：充分方向、`4` 阶元判据、`K` 侧判据、§170 的必要方向。 -/
theorem neg_one_sufficient_verdict (h2 : (-1 : K) ≠ 1) :
    (4 ∣ Nat.card Kˣ → ∃ z : Kˣ, (z : K) * (z : K) = -1) ∧
    (4 ∣ Nat.card Kˣ ↔ ∃ z : Kˣ, orderOf z = 4) ∧
    (((-1 : K) ∈ sqImageSet K) ↔ 4 ∣ Fintype.card K - 1) ∧
    (((-1 : K) ∈ sqImageSet K) → 4 ∣ Fintype.card K - 1) :=
  ⟨fun h => exists_sq_eq_neg_one_of_four_dvd h2 h,
   four_dvd_iff_exists_orderOf_eq_four h2,
   neg_one_mem_sqImageSet_iff_four_dvd h2,
   fun h => four_dvd_card_sub_one_of_neg_one_mem h2 h⟩

end MUFPF.NegOneSufficient
