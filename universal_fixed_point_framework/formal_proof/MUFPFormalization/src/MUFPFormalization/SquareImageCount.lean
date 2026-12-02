/-
# §167 二次剩余子群：把 `(Kˣ)²` 从记号变成带基数的子群

§165 判决「完全不变量的像 = 3 个退化点 ∪ `(Kˣ)²`」，§166 又把该基数在 `CharP K 2` 两侧
写成闭式；但 `(Kˣ)²` 一直只是**记号**——既没有作为子群的对象，也没有自己的基数，
更没有「奇特征下 `|K| − 1` 为偶数」的独立理由（§165.8-5）。

本批把 `(Kˣ)²` 落成对象并算清它的阶：
1. `sqUnits`／`sqHom`（`= powMonoidHom 2`，`Kˣ` 交换，平方是同态）／`sqSubgroup`（`= sqHom.range`）
   ／`sqKer`；
2. 单位平方的两条判据：`unit_sq_eq_one_iff`（`t² = 1 ⟺ t = ±1`）、`sqUnits_eq_iff`（`z² = w² ⟺ z = ±w`）；
3. 特征 2：`neg_eq_self_of_char_two`、`sqUnits_injective_of_char_two`、`ker = ⊥`、`|ker| = 1`；
4. 奇特征：`|ker| = 2`（核作为集合恰是 `{1, -1}`，经 `Nat.card_coe_set_eq` 与 `Set.ncard_pair`）；
5. **第一同构定理的计数形式**：`|ker| · |im| = |Kˣ|`（`card_mul_index` + `index_ker`），
   两支给出 `|im| = |Kˣ|`（特征 2）与 `2|im| = |Kˣ|`（奇特征）；
6. 与 `|K|` 接头：`|im| = |K| − 1`（特征 2）／`|im| = (|K| − 1)/2`（奇特征），
   并由后者单独取出 `2 ∣ |Kˣ|`（§165.8-5 的独立形式，不再依赖 15 域数值）；
7. 与像接头：`|range fullInv| = 3 + |sqSubgroup|` 两支（把 §166 的 `(|K|−1)/2` 换成 `|im|`）；
8. 判决 `square_image_verdict`。

诚实边界（§167.8）：平方像作为 `K` 的子集（`{y | ∃ z : Kˣ, y = z*z}`，§165 `mem_range_fullInv_iff`
的第三分支所用形态）与 `sqSubgroup ⊆ Kˣ` 只差一次单射强制，本批没有把这条等势写成 `Equiv`；
「特征 2 ⟹ `|K|` 是 2 的幂」仍未机检；`-1` 是否为平方（`q ≡ 1 mod 4`）未涉及，
也不应该在无 `q` 的结构里断言。

依赖：§165 `FullInvariantImage`（`card_units_nat_eq`）、§166 `CharTwoTypeLevel`（两条判据桥）。
-/

import MUFPFormalization.CharTwoTypeLevel
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.FieldOrbitComplete
open MUFPF.FullInvariant
open MUFPF.FullInvariantImage
open MUFPF.CharTwoTypeLevel

namespace MUFPF.SquareImageCount

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 平方映射与二次剩余子群 -/

/-- 单位群上的平方映射（只看像集，不依赖群结构）。 -/
def sqUnits (K : Type u) [Field K] (z : Kˣ) : Kˣ := z * z

/-- 平方映射作为群同态：`Kˣ` 交换，`z ↦ z²` 保乘。 -/
def sqHom (K : Type u) [Field K] : Kˣ →* Kˣ := powMonoidHom 2

/-- 平方同态的核（`= {t | t² = 1}`）。 -/
def sqKer (K : Type u) [Field K] : Subgroup Kˣ := (sqHom K).ker

/-- 二次剩余子群：单位群中的平方像。 -/
def sqSubgroup (K : Type u) [Field K] : Subgroup Kˣ := (sqHom K).range

/-- 同态值与平方映射一致。 -/
theorem sqHom_apply (z : Kˣ) : sqHom K z = sqUnits K z := by
  simp [sqHom, sqUnits, pow_two]

/-- 子群成员刻画：`z ∈ sqSubgroup K ⟺ z` 是某个单位的平方。 -/
theorem mem_sqSubgroup_iff (z : Kˣ) : z ∈ sqSubgroup K ↔ ∃ w : Kˣ, sqUnits K w = z := by
  simp [sqSubgroup, MonoidHom.mem_range, sqHom_apply]

/-! ## 2. 单位平方的两条判据 -/

/-- ★★★★ 单位平方等于 1 ⟺ 该单位是 `1` 或 `-1`（整环无零因子的直接后果）。 -/
theorem unit_sq_eq_one_iff (t : Kˣ) : t * t = 1 ↔ t = 1 ∨ t = -1 := by
  have h : t ^ 2 = (1 : Kˣ) ^ 2 ↔ t = 1 ∨ t = -1 := Units.sq_eq_sq_iff_eq_or_eq_neg
  simpa [pow_two] using h

/-- ★★★★ 平方相等 ⟺ 相等或互为相反。 -/
theorem sqUnits_eq_iff (z w : Kˣ) : sqUnits K z = sqUnits K w ↔ z = w ∨ z = -w := by
  have h : z ^ 2 = w ^ 2 ↔ z = w ∨ z = -w := Units.sq_eq_sq_iff_eq_or_eq_neg
  simpa [sqUnits, pow_two] using h

/-! ## 3. 特征 2：平方映射单射，核平凡 -/

/-- 特征 2：单位群的取负是恒等。 -/
theorem neg_eq_self_of_char_two (h2 : (2 : K) = 0) (w : Kˣ) : -w = w := by
  apply Units.ext
  show -(w : K) = (w : K)
  have h : (w : K) + w = 0 := by
    have htwo : (2 : K) * (w : K) = 0 := by rw [h2, zero_mul]
    simpa [two_mul] using htwo
  have hw : (w : K) = -(w : K) := by
    calc (w : K) = (w : K) + 0 := by rw [add_zero]
      _ = (w : K) + (w + -(w)) := by rw [add_neg_cancel]
      _ = ((w : K) + w) + -(w) := by rw [add_assoc]
      _ = 0 + -(w) := by rw [h]
      _ = -(w) := by rw [zero_add]
  exact hw.symm

/-- ★★★★ 特征 2：平方映射在单位群上单射（故像与定义域等势）。 -/
theorem sqUnits_injective_of_char_two (h2 : (2 : K) = 0) :
    Function.Injective (sqUnits K) := by
  intro z w hzw
  rcases (sqUnits_eq_iff z w).1 hzw with h | h
  · exact h
  · rw [h, neg_eq_self_of_char_two h2 w]

/-- 核的成员刻画：`t ∈ sqKer K ⟺ t * t = 1`。 -/
theorem mem_ker_iff (t : Kˣ) : t ∈ sqKer K ↔ t * t = 1 := by
  simp [sqKer, sqHom, MonoidHom.mem_ker, pow_two]

/-- ★★★★ 特征 2：平方同态的核平凡。 -/
theorem ker_eq_bot_of_char_two (h2 : (2 : K) = 0) : sqKer K = ⊥ := by
  refine le_antisymm ?_ bot_le
  intro t ht
  rw [Subgroup.mem_bot]
  have h : t * t = 1 := (mem_ker_iff t).1 ht
  rcases (unit_sq_eq_one_iff t).1 h with h1 | h1
  · exact h1
  · rw [h1, neg_eq_self_of_char_two h2]

/-- ★★★★ 特征 2：`|ker| = 1`。 -/
theorem ker_card_of_char_two (h2 : (2 : K) = 0) : Nat.card ↥(sqKer K) = 1 := by
  rw [ker_eq_bot_of_char_two h2]
  exact Subgroup.card_bot

/-! ## 4. 奇特征：核恰是 `{1, -1}`，阶为 2 -/

/-- 奇特征下 `-1 ≠ 1`。 -/
theorem neg_one_ne_one_of_odd (h2 : (2 : K) ≠ 0) : (-1 : Kˣ) ≠ 1 := by
  intro h
  apply h2
  have hval : (-1 : K) = 1 := by
    have := congrArg (fun u : Kˣ => (u : K)) h
    simpa using this
  exact two_eq_zero_of_neg_one_eq_one hval

/-- ★★★★ 奇特征：核作为集合就是 `{1, -1}`。 -/
theorem ker_eq_pair_of_odd (h2 : (2 : K) ≠ 0) : (sqKer K : Set Kˣ) = {1, -1} := by
  ext t
  change t ∈ sqKer K ↔ t = 1 ∨ t = -1
  rw [mem_ker_iff (K := K), unit_sq_eq_one_iff]

/-- ★★★★ 奇特征：`|ker| = 2`（核是二元集，无重复）。 -/
theorem ker_card_of_odd (h2 : (2 : K) ≠ 0) : Nat.card ↥(sqKer K) = 2 := by
  have hcard : (sqKer K : Set Kˣ).ncard = 2 := by
    rw [ker_eq_pair_of_odd h2]
    exact Set.ncard_pair (Ne.symm (neg_one_ne_one_of_odd h2))
  rw [← Nat.card_coe_set_eq] at hcard
  exact hcard

/-! ## 5. 第一同构定理的计数形式 -/

/-- ★★★★ `|ker| · |im| = |Kˣ|`（`card_mul_index` 与 `index_ker` 的合成，无条件）。 -/
theorem ker_card_mul_range_card :
    Nat.card ↥(sqKer K) * Nat.card ↥(sqSubgroup K) = Nat.card Kˣ := by
  have h := (sqKer K).card_mul_index
  rw [show (sqKer K).index = Nat.card ↥(sqSubgroup K) from Subgroup.index_ker (sqHom K)] at h
  exact h

/-- ★★★★ 特征 2：像与定义域等势，`|im| = |Kˣ|`。 -/
theorem card_sqSubgroup_of_char_two (h2 : (2 : K) = 0) :
    Nat.card ↥(sqSubgroup K) = Nat.card Kˣ := by
  have h := ker_card_mul_range_card (K := K)
  rw [ker_card_of_char_two h2, one_mul] at h
  exact h

/-- ★★★★ 奇特征：像占定义域的一半，`2 |im| = |Kˣ|`。 -/
theorem two_mul_card_sqSubgroup_of_odd (h2 : (2 : K) ≠ 0) :
    2 * Nat.card ↥(sqSubgroup K) = Nat.card Kˣ := by
  have h := ker_card_mul_range_card (K := K)
  rw [ker_card_of_odd h2] at h
  exact h

/-! ## 6. 与 `|K|` 接头 -/

/-- ★★★★ 特征 2：二次剩余子群的阶 `= |K| − 1`。 -/
theorem card_sqSubgroup_char_two_eq (h2 : (2 : K) = 0) :
    Nat.card ↥(sqSubgroup K) = Fintype.card K - 1 := by
  rw [card_sqSubgroup_of_char_two h2, card_units_nat_eq]

/-- ★★★★ 奇特征：二次剩余子群的阶 `= (|K| − 1)/2`。 -/
theorem card_sqSubgroup_odd_eq_half (h2 : (2 : K) ≠ 0) :
    Nat.card ↥(sqSubgroup K) = (Fintype.card K - 1) / 2 := by
  have h := two_mul_card_sqSubgroup_of_odd (K := K) h2
  rw [card_units_nat_eq] at h
  omega

/-- ★★★★ 奇特征下单位群阶为偶数（§165.8-5 的独立形式）。 -/
theorem two_dvd_card_units_of_odd (h2 : (2 : K) ≠ 0) : 2 ∣ Nat.card Kˣ :=
  ⟨Nat.card ↥(sqSubgroup K), (two_mul_card_sqSubgroup_of_odd h2).symm⟩

/-! ## 7. 与完全不变量的像接头 -/

/-- ★★★★ 特征 2：像 = 三个退化点 + 二次剩余子群。 -/
theorem fullInvImage_ncard_eq_three_add_sqSubgroup_char_two (h2 : (2 : K) = 0) :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqSubgroup K) := by
  rw [@fullInvImage_ncard_of_charP_two K _ _ _ (charP_two_of_two_eq_zero h2),
    card_sqSubgroup_char_two_eq h2]

/-- ★★★★ 奇特征：像 = 三个退化点 + 二次剩余子群。 -/
theorem fullInvImage_ncard_eq_three_add_sqSubgroup_odd (h2 : (2 : K) ≠ 0) :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqSubgroup K) := by
  have hc : ¬ CharP K 2 := fun h => h2 (charP_two_iff_two_eq_zero.1 h)
  rw [fullInvImage_ncard_of_not_charP_two hc, card_sqSubgroup_odd_eq_half h2]

/-! ## 8. 判决 -/

/-- ★★★★ 判决：平方像的完整画像（判据、核阶、像阶、偶数性、像分解）。 -/
theorem square_image_verdict :
    (∀ t : Kˣ, t * t = 1 → t = 1 ∨ t = -1) ∧
      (∀ z w : Kˣ, sqUnits K z = sqUnits K w ↔ z = w ∨ z = -w) ∧
      ((2 : K) = 0 → Nat.card ↥(sqKer K) = 1 ∧ Nat.card ↥(sqSubgroup K) = Nat.card Kˣ) ∧
      ((2 : K) ≠ 0 → Nat.card ↥(sqKer K) = 2 ∧ 2 * Nat.card ↥(sqSubgroup K) = Nat.card Kˣ) ∧
      ((2 : K) ≠ 0 → 2 ∣ Nat.card Kˣ) ∧
      ((2 : K) = 0 →
        Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqSubgroup K)) ∧
      ((2 : K) ≠ 0 →
        Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqSubgroup K)) := by
  refine ⟨fun t h => (unit_sq_eq_one_iff t).1 h, fun z w => sqUnits_eq_iff z w,
    fun h2 => ⟨ker_card_of_char_two h2, card_sqSubgroup_of_char_two h2⟩,
    fun h2 => ⟨ker_card_of_odd h2, two_mul_card_sqSubgroup_of_odd h2⟩,
    fun h2 => two_dvd_card_units_of_odd h2,
    fun h2 => fullInvImage_ncard_eq_three_add_sqSubgroup_char_two h2,
    fun h2 => fullInvImage_ncard_eq_three_add_sqSubgroup_odd h2⟩

end MUFPF.SquareImageCount
