/-
# `NegOneRootCount`（§172，第 223 批）：`x² = -1` 的**解数**——`4 ∣ q−1` 时恰 2 个，否则 0 个

## 定位

§171 只证了「存在」：`4 ∣ q − 1` ⟹ 存在 `z` 使 `z * z = -1`；`notes §171.6-1` 把「恰 2 个」列为
新开边界。本批闭合它：解集**就是** `{z, -z}`，故势恒为 2；`¬ 4 ∣ q − 1` 时解集为空，势为 0。

## 结果

1. ★★★★`units_mul_self_eq_one_iff`：单位群里 `a * a = 1 ↔ a = ±1`（群侧 `sq_eq_one` 不带 `-1`
   一支，本批把域侧 `sq_eq_one_iff` 的结论经 `Units.ext` 抬成单位版，供后续复用）；
2. ★★★`two_ne_zero_of_neg_one_ne_one`：`(-1:K) ≠ 1 → (2:K) ≠ 0`（§143 `CharTwoCollapse`）；
3. ★★★★`sq_roots_eq_or_neg`：两个平方根只差符号（`mul_self_eq_mul_self_iff`）；
4. ★★★`neg_ne_self_of_sq_eq_neg_one`：根与其相反数不同（`z = -z ⟹ 2z = 0`，`2 ≠ 0` 且 `z ≠ 0`）；
5. ★★★★`sq_eq_neg_one_set_eq_pair`：`{y | y*y = -1} = {z, -z}`；
6. ★★★★`ncard_sq_eq_neg_one_of_root`：给定一个根，解集势 = 2；
7. ★★★★`ncard_sq_eq_neg_one_of_four_dvd`：`4 ∣ q − 1` ⟹ 势 = 2；
8. ★★★★`eq_empty_of_not_four_dvd`／`ncard_sq_eq_neg_one_of_not_four_dvd`：`¬ 4 ∣ q − 1` ⟹ 空集／势 = 0；
9. ★★★★`neg_one_root_count_verdict`：`(势 = 2 ↔ 4 ∣ q−1) ∧ 解集 = {z,−z} ∧ (¬4∣q−1 → 解集 = ∅)`。

## 诚实边界（§172.6）

- 计数是**集合势**（`Set.ncard`），不是「在标号 3 纤维里的占比」——后者要 `sqImageSet` 的整体势，
  仍缺（一般成员判定需二次特征，纯内生口径不可用）；
- `2 ≠ 0` 是必需前提：特征 2 下 `-1 = 1` 而 `1` 是自身相反数，解集 `{1}` 势为 1，本批的 `≠` 结论
  在 `h2` 失效时不成立（数值 `C3count2` 与 `C6charTwoS` 已把这个反例记在 §171.3）；
- 解集是 `K` 的子集，未抬成 `sqImageSet` 的纤维（那是 `Set K` 而非 `Set Kˣ`，两者只在 `-1` 处对齐）。

依赖：§171 `NegOneSufficient`（存在性、`card_units_nat_eq` 跳板）、§170 `NegOneSquare`（必要性）、
§143 `CharTwoCollapse`（`-1 = 1 ⟺ 2 = 0`）。
-/

import MUFPFormalization.NegOneSufficient
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.CharTwoCollapse
open MUFPF.FullInvariantImage
open MUFPF.NegOneSquare
open MUFPF.NegOneSufficient
open MUFPF.SquareImageObject

namespace MUFPF.NegOneRootCount

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 单位群的 `±1` 二分 -/

/-- ★★★★ 单位群里 `a * a = 1` 只能是 `±1`（域侧 `sq_eq_one_iff` 抬到 `Kˣ`）。 -/
theorem units_mul_self_eq_one_iff (a : Kˣ) : a * a = 1 ↔ a = 1 ∨ a = -1 := by
  constructor
  · intro h
    have hK : ((a : K)) ^ 2 = 1 := by
      rw [pow_two]
      simpa using congrArg Units.val h
    rcases sq_eq_one_iff.mp hK with h1 | h1
    · exact Or.inl (Units.ext (by simpa using h1))
    · exact Or.inr (Units.ext (by simpa using h1))
  · rintro (rfl | rfl)
    · simp
    · rw [neg_mul_neg, one_mul]

/-- ★★★ `(-1:K) ≠ 1 ⟹ (2:K) ≠ 0`。 -/
theorem two_ne_zero_of_neg_one_ne_one (h2 : (-1 : K) ≠ 1) : (2 : K) ≠ 0 :=
  fun h => h2 (neg_one_eq_one_iff_two_eq_zero.mpr h)

/-! ## 2. 两个根只差符号 -/

/-- ★★★★ 两个平方根之差是 `±1`（都等于 `-1` 的平方根 ⟹ 互为相反数）。 -/
theorem sq_roots_eq_or_neg (h2 : (-1 : K) ≠ 1) {x z : Kˣ}
    (hx : (x : K) * (x : K) = -1) (hz : (z : K) * (z : K) = -1) :
    x = z ∨ x = -z := by
  have hkey : (x : K) * (x : K) = (z : K) * (z : K) := by rw [hx, hz]
  rcases mul_self_eq_mul_self_iff.mp hkey with h | h
  · exact Or.inl (Units.ext h)
  · exact Or.inr (Units.ext (by simpa using h))

/-- ★★★ 平方为 `-1` 的元素非零。 -/
theorem ne_zero_of_sq_eq_neg_one {z : K} (hz : z * z = -1) : z ≠ 0 := by
  rintro rfl
  have h0 : (0 : K) = -1 := by simpa using hz
  exact (neg_ne_zero.mpr one_ne_zero) h0.symm

/-- ★★★ 根与其相反数不同（`z = -z ⟹ 2z = 0`，与 `2 ≠ 0`、`z ≠ 0` 冲突）。 -/
theorem neg_ne_self_of_sq_eq_neg_one (h2 : (-1 : K) ≠ 1) {z : K} (hz : z * z = -1) :
    z ≠ -z := by
  intro h
  have hz0 : z ≠ 0 := ne_zero_of_sq_eq_neg_one hz
  have htwo : (2 : K) * z = 0 := by
    have hsum : z + z = 0 := by
      have hstep : z + z = z + -z := congrArg (fun t => z + t) h
      simpa using hstep
    rw [two_mul]
    exact hsum
  rcases mul_eq_zero.mp htwo with h2' | hz'
  · exact two_ne_zero_of_neg_one_ne_one h2 h2'
  · exact hz0 hz'

/-! ## 3. 解集恰是 `{z, -z}` -/

/-- ★★★★ 给定一个根，解集就是 `{z, -z}`。 -/
theorem sq_eq_neg_one_set_eq_pair (h2 : (-1 : K) ≠ 1) {z : K} (hz : z * z = -1) :
    {y : K | y * y = -1} = {z, -z} := by
  ext y
  constructor
  · intro hy
    have hkey : y * y = z * z := by rw [hy, hz]
    rcases mul_self_eq_mul_self_iff.mp hkey with h | h
    · simp [h]
    · simp [h]
  · intro hy
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hy
    rcases hy with rfl | rfl
    · exact hz
    · show (-z) * (-z) = -1
      rw [neg_mul_neg, hz]

/-- ★★★★ 给定一个根，解集势 = 2。 -/
theorem ncard_sq_eq_neg_one_of_root (h2 : (-1 : K) ≠ 1) {z : K} (hz : z * z = -1) :
    {y : K | y * y = -1}.ncard = 2 := by
  rw [sq_eq_neg_one_set_eq_pair h2 hz, Set.ncard_pair (neg_ne_self_of_sq_eq_neg_one h2 hz)]

/-! ## 4. 存在性与计数 -/

/-- ★★★ `4 ∣ q − 1` ⟹ 域侧存在平方为 `-1` 的元素。 -/
theorem exists_sq_eq_neg_one_of_four_dvd_card_sub_one (h2 : (-1 : K) ≠ 1)
    (h4 : 4 ∣ Fintype.card K - 1) : ∃ z : K, z * z = -1 := by
  have h4' : 4 ∣ Nat.card Kˣ := by
    rw [card_units_nat_eq]
    exact h4
  obtain ⟨z, hz⟩ := exists_sq_eq_neg_one_of_four_dvd h2 h4'
  exact ⟨(z : K), hz⟩

/-- ★★★★ `4 ∣ q − 1` ⟹ 解集势 = 2。 -/
theorem ncard_sq_eq_neg_one_of_four_dvd (h2 : (-1 : K) ≠ 1)
    (h4 : 4 ∣ Fintype.card K - 1) : {y : K | y * y = -1}.ncard = 2 := by
  obtain ⟨z, hz⟩ := exists_sq_eq_neg_one_of_four_dvd_card_sub_one h2 h4
  exact ncard_sq_eq_neg_one_of_root h2 hz

/-- ★★★★ `¬ 4 ∣ q − 1` ⟹ 解集为空（§170 必要性的集合版）。 -/
theorem eq_empty_of_not_four_dvd (h2 : (-1 : K) ≠ 1) (h4 : ¬ 4 ∣ Fintype.card K - 1) :
    {y : K | y * y = -1} = ∅ := by
  ext y
  constructor
  · intro hy
    exfalso
    have hy0 : y ≠ 0 := ne_zero_of_sq_eq_neg_one hy
    have hmem : (-1 : K) ∈ sqImageSet K :=
      (mem_sqImageSet_iff (-1 : K)).mpr ⟨Units.mk0 y hy0, by simpa using hy.symm⟩
    exact h4 (four_dvd_card_sub_one_of_neg_one_mem h2 hmem)
  · intro hy
    simp at hy

/-- ★★★★ `¬ 4 ∣ q − 1` ⟹ 解集势 = 0。 -/
theorem ncard_sq_eq_neg_one_of_not_four_dvd (h2 : (-1 : K) ≠ 1)
    (h4 : ¬ 4 ∣ Fintype.card K - 1) : {y : K | y * y = -1}.ncard = 0 := by
  rw [eq_empty_of_not_four_dvd h2 h4, Set.ncard_empty]

/-! ## 5. 判决 -/

/-- ★★★★ §172 判决：解集势 = 2 ⟺ `4 ∣ q−1`；任一解给出 `{z, −z}`；无解时为空。 -/
theorem neg_one_root_count_verdict (h2 : (-1 : K) ≠ 1) :
    ({y : K | y * y = -1}.ncard = 2 ↔ 4 ∣ Fintype.card K - 1) ∧
    (∀ z : K, z * z = -1 → {y : K | y * y = -1} = {z, -z}) ∧
    (¬ 4 ∣ Fintype.card K - 1 → {y : K | y * y = -1} = ∅) := by
  refine ⟨?_, fun z hz => sq_eq_neg_one_set_eq_pair h2 hz, fun h4 => eq_empty_of_not_four_dvd h2 h4⟩
  constructor
  · intro hc
    by_contra h4
    rw [eq_empty_of_not_four_dvd h2 h4, Set.ncard_empty] at hc
    omega
  · intro h4
    exact ncard_sq_eq_neg_one_of_four_dvd h2 h4

end MUFPF.NegOneRootCount
