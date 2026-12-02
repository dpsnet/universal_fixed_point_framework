/-
# `NegOneSquare`（§170，第 221 批）：`-1` 的平方性——必要条件 `4 ∣ q − 1`

## 定位

§167.11-1、§168.7-1、§169.7-1 三次挂账的同一条边界：`sqImageSet` 的定义里没有 `q`，
所以「`-1` 是否落在平方值集里」这件事在现有载体中**不可判定**。本批把它变成一个
关于 `Fintype.card K` 的命题，并机检其中的**必要方向**。

## 结果

1. `-1` 在单位群里的阶：`orderOf_neg_one : orderOf (-1 : Kˣ) = 2`（奇特征，`-1 ≠ 1`）；
2. 判别式：`z * z = -1` ⟹ `orderOf z = 4`（阶只取 1/2/4 之一，1 与 2 被 `-1 ≠ 1` 排除）；
3. Lagrange：`4 ∣ Nat.card Kˣ`，再经 §165 `card_units_nat_eq` 得 `4 ∣ Fintype.card K − 1`；
4. 落到值集：`(-1 : K) ∈ sqImageSet K → 4 ∣ Fintype.card K − 1`，逆否即
   `¬ 4 ∣ q − 1 → -1 ∉ sqImageSet K`（「`q ≡ 3 mod 4` 的域上标号 3 的纤维缺 `-1`」的机检版）；
5. 特征 2：`-1 = 1 = 1 * 1`，`-1 ∈ sqImageSet K` 无条件——故第 4 条的 `h2 : -1 ≠ 1`
   不可去（这是本批顺手给出的**必要性见证**）；
6. §169.6 边界：`card_eq_pow_prime_of_charP` 把 `FiniteField.card` 的 `Nat.Prime p` 合取补回。

## 诚实边界（§170.7）

**充分方向未证**：`4 ∣ q − 1 → -1 ∈ sqImageSet K` 需要 `Kˣ` 的循环性 + 生成元算术
（`g ^ (n / 4)` 的平方是 `g ^ (n / 2)`，后者是唯一的 2 阶元），本批不做，记账给下一批。
故本模块给的是**单向判别 + 逆否**，不是 `↔`。

依赖：§169 `SquareImageShape`（`sqImageSet` 接口）、§168 `SquareImageObject`、
§165 `FullInvariantImage`（`card_units_nat_eq`）、§142 `CharTwoCollapse`
（`neg_one_eq_one_iff_two_eq_zero`）。
-/

import MUFPFormalization.SquareImageShape
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.FullInvariantImage
open MUFPF.SquareImageObject

namespace MUFPF.NegOneSquare

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 单位层：`-1` 的阶是 2 -/

/-- 奇特征下 `-1 ≠ 1` 在单位群里也成立。 -/
theorem neg_one_units_ne_one (h2 : (-1 : K) ≠ 1) : (-1 : Kˣ) ≠ 1 := by
  intro h
  exact h2 (by simpa using congrArg Units.val h)

/-- `(-1) * (-1) = 1`（单位群里的平方）。 -/
theorem neg_one_units_mul_self : (-1 : Kˣ) * (-1) = 1 := by
  apply Units.ext
  simp

/-- ★★★ `-1` 的阶恰为 2：`orderOf (-1) ∣ 2` 且不等于 1。 -/
theorem orderOf_neg_one (h2 : (-1 : K) ≠ 1) : orderOf (-1 : Kˣ) = 2 := by
  have hsq : (-1 : Kˣ) ^ 2 = 1 := by
    rw [pow_two]
    exact neg_one_units_mul_self
  have hdvd : orderOf (-1 : Kˣ) ∣ 2 := orderOf_dvd_of_pow_eq_one hsq
  have hne : orderOf (-1 : Kˣ) ≠ 1 := by
    intro h
    exact neg_one_units_ne_one h2 (orderOf_eq_one_iff.mp h)
  rcases (Nat.dvd_prime Nat.prime_two).mp hdvd with h | h
  · exact absurd h hne
  · exact h

/-! ## 2. 判别：`z * z = -1` ⟹ `orderOf z = 4` -/

/-- ★★★★ 平方根 `-1` 的元素的阶是 4：`orderOf z ∣ 4` 且不为 1、2、3。 -/
theorem orderOf_eq_four_of_val_sq (h2 : (-1 : K) ≠ 1) {z : Kˣ}
    (hz : (z : K) * (z : K) = -1) : orderOf z = 4 := by
  have hzu : z * z = -1 := Units.ext (by simpa using hz)
  have hz2 : z ^ 2 = -1 := by
    rw [pow_two]
    exact hzu
  have h4 : z ^ 4 = 1 := by
    rw [show (4 : ℕ) = 2 * 2 by norm_num, pow_mul, hz2, pow_two]
    exact neg_one_units_mul_self (K := K)
  have hdvd : orderOf z ∣ 4 := orderOf_dvd_of_pow_eq_one h4
  have hpos : 0 < orderOf z := orderOf_pos z
  have hle : orderOf z ≤ 4 := Nat.le_of_dvd (by norm_num) hdvd
  have h1 : orderOf z ≠ 1 := by
    intro h
    have hz1 : z = 1 := orderOf_eq_one_iff.mp h
    rw [hz1] at hz
    have hv : (1 : K) = (-1 : K) := by simpa using hz
    exact h2 hv.symm
  have h2ne : orderOf z ≠ 2 := by
    intro h
    have hpow : z ^ 2 = 1 := by
      rw [← h]
      exact pow_orderOf_eq_one z
    rw [hz2] at hpow
    exact h2 (by simpa using congrArg Units.val hpow)
  have h3 : orderOf z ≠ 3 := by
    intro h
    rw [h] at hdvd
    norm_num at hdvd
  omega

/-! ## 3. 必要条件：`4 ∣ |Kˣ|` 与 `4 ∣ |K| − 1` -/

/-- ★★★★ Lagrange：存在平方根 `-1` 的单位 ⟹ `4 ∣ Nat.card Kˣ`。 -/
theorem four_dvd_card_units_of_val_sq (h2 : (-1 : K) ≠ 1) {z : Kˣ}
    (hz : (z : K) * (z : K) = -1) : 4 ∣ Nat.card Kˣ := by
  have h := orderOf_dvd_natCard z
  rwa [orderOf_eq_four_of_val_sq h2 hz] at h

/-- ★★★★ 换成域侧基数：`4 ∣ Fintype.card K − 1`（经 §165 `card_units_nat_eq`）。 -/
theorem four_dvd_card_sub_one_of_val_sq (h2 : (-1 : K) ≠ 1) {z : Kˣ}
    (hz : (z : K) * (z : K) = -1) : 4 ∣ Fintype.card K - 1 := by
  have h := four_dvd_card_units_of_val_sq h2 hz
  rwa [card_units_nat_eq] at h

/-! ## 4. 落到平方值集 -/

/-- ★★★★ `-1` 在平方值集里 ⟹ `4 ∣ q − 1`（本批的正面结论）。 -/
theorem four_dvd_card_sub_one_of_neg_one_mem (h2 : (-1 : K) ≠ 1)
    (h : (-1 : K) ∈ sqImageSet K) : 4 ∣ Fintype.card K - 1 := by
  obtain ⟨z, hz⟩ := (mem_sqImageSet_iff (-1 : K)).mp h
  exact four_dvd_card_sub_one_of_val_sq h2 hz.symm

/-- ★★★★ 逆否：`4 ∤ q − 1` ⟹ `-1` 不在平方值集里（`q ≡ 3 mod 4` 的机检形态）。 -/
theorem neg_one_not_mem_sqImageSet_of_not_four_dvd (h2 : (-1 : K) ≠ 1)
    (h : ¬ 4 ∣ Fintype.card K - 1) : (-1 : K) ∉ sqImageSet K :=
  fun hmem => h (four_dvd_card_sub_one_of_neg_one_mem h2 hmem)

/-- ★★★ 特征 2：`-1 = 1 = 1 * 1`，故 `-1` 必在平方值集中。
这条同时是第 4 节 `h2` 前提的**必要性见证**（特征 2 下 `-1 ∈ S` 而 `4 ∤ q − 1`）。 -/
theorem neg_one_mem_sqImageSet_of_char_two (h2 : (2 : K) = 0) :
    (-1 : K) ∈ sqImageSet K := by
  refine (mem_sqImageSet_iff (-1 : K)).mpr ⟨1, ?_⟩
  have h1 : (-1 : K) = 1 := neg_one_eq_one_iff_two_eq_zero.mpr h2
  rw [h1]
  simp

/-! ## 5. §169.6 边界：补回 `Nat.Prime p` -/

/-- ★★★★ 幂形（带素性）：`∃ n : ℕ+, Nat.Prime p ∧ |K| = p ^ n`（§169.6 的边界闭合）。 -/
theorem card_eq_pow_prime_of_charP (p : ℕ) (hc : CharP K p) :
    ∃ n : ℕ+, Nat.Prime p ∧ Fintype.card K = p ^ (n : ℕ) :=
  @FiniteField.card K _ _ p hc

/-- 特征 2 的幂形（带素性）。 -/
theorem card_eq_two_pow_prime_of_charP_two (hc : CharP K 2) :
    ∃ n : ℕ+, Nat.Prime 2 ∧ Fintype.card K = 2 ^ (n : ℕ) :=
  card_eq_pow_prime_of_charP 2 hc

/-! ## 6. 判决 -/

/-- ★★★★ §170 判决（四合取）：`-1` 的阶、平方根的阶、正面判别、逆否判别。 -/
theorem neg_one_square_verdict (h2 : (-1 : K) ≠ 1) :
    (orderOf (-1 : Kˣ) = 2) ∧
    (∀ z : Kˣ, (z : K) * (z : K) = -1 → orderOf z = 4) ∧
    (((-1 : K) ∈ sqImageSet K) → 4 ∣ Fintype.card K - 1) ∧
    (¬ 4 ∣ Fintype.card K - 1 → (-1 : K) ∉ sqImageSet K) :=
  ⟨orderOf_neg_one h2,
   fun _z hz => orderOf_eq_four_of_val_sq h2 hz,
   fun h => four_dvd_card_sub_one_of_neg_one_mem h2 h,
   fun h => neg_one_not_mem_sqImageSet_of_not_four_dvd h2 h⟩

end MUFPF.NegOneSquare
