/-
# §168 平方像的对象化：`Kˣ` 的平方子群 ≃ `K` 中的平方值集

§167 把 `(Kˣ)²` 落成子群 `sqSubgroup K ⊆ Kˣ` 并算清了阶，但 §165 `mem_range_fullInv_iff` 的
第三分支用的是 `K` 里的值形态 `{y | ∃ z : Kˣ, y = z·z}`；两条描述之间只差一次单射强制，
§167.11-1 把这件等势挂成了诚实边界。本批把它写成显式 `Equiv`，并把三条相邻边界一并闭合：

1. `sqImageSet`（`K` 侧平方值集）与 ★★★★`sqSubgroupSetEquiv`：`↥(sqSubgroup K) ≃ ↥(sqImageSet K)`。
   走的通道是 `Units.val` 的单射强制，**不是**平方映射本身——`not_injective_sqUnits_of_odd` 给出
   奇特征下 `z ↦ z²` 在 `Kˣ` 上不单射（`1` 与 `-1` 撞车），故任何建在平方映射上的 `Equiv` 都不存在；
2. `sqImageSet_ncard_eq`：平方值集的基数 = 平方子群的阶；
3. `even_card_units_of_odd`：奇特征下 `|Kˣ|` 为偶数，`Even` 形式（§167.11-4）；
4. `sqKer_subsingleton_of_char_two`／`sqKerEquivPunitOfCharTwo`：特征 2 下核是单点型、与 `PUnit`
   等势（§167.11-5）；
5. ★★★★`fullInvRange_ncard_eq_three_add_sqSubgroup`／★★★★`orbit_space_ncard_eq_three_add_sqSubgroup`：
   **无条件**的 `3 + k` 闭式，`k = |↥(sqSubgroup K)|`，不再经 `if` 或 `CharP` 分支（§167.11-6）；
   再经第 1 条换成 `K` 侧形态 `3 + |↥(sqImageSet K)|`；
6. 判决 `square_image_object_verdict`。

诚实边界（§168.7）：本批仍未机检「特征 2 ⟹ `|K| = 2^d`」（缺 `FiniteField` 接口，需另立一批）；
`-1` 是否为平方（`q ≡ 1 mod 4`）仍不涉及，也不在无 `q` 的结构里断言；`Set.range fullInv` 整体
拆成 `Fin 4 × K` 的子集并未做，只把它经 §166 的等势转接到轨道空间；`sqImageSet` 与
`{y : K | ∃ z : Kˣ, y = z*z}` 在 §165 里的书写形态只做了 `Iff.rfl` 级别的对齐。

依赖：§166 `CharTwoTypeLevel`（`fullInvImage_ncard_eq_orbit_space`）、§167 `SquareImageCount`。
-/

import MUFPFormalization.SquareImageCount
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.FieldOrbitComplete
open MUFPF.FullInvariant
open MUFPF.FullInvariantImage
open MUFPF.CharTwoTypeLevel
open MUFPF.SquareImageCount

namespace MUFPF.SquareImageObject

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `K` 侧平方值集与 `Kˣ` 侧平方子群的等势 -/

/-- 平方值集：`K` 中能写成某个单位平方的元素（§165 第三分支所用的值形态）。 -/
def sqImageSet (K : Type u) [Field K] : Set K := {y | ∃ z : Kˣ, y = (z : K) * (z : K)}

/-- 成员刻画（`Iff.rfl`，只为对齐 §165 的书写形态）。 -/
theorem mem_sqImageSet_iff (y : K) : y ∈ sqImageSet K ↔ ∃ z : Kˣ, y = (z : K) * (z : K) :=
  Iff.rfl

/-- ★★★★ 平方子群（`Kˣ` 侧）与平方值集（`K` 侧）等势：走 `Units.val` 的单射强制。 -/
noncomputable def sqSubgroupSetEquiv (K : Type u) [Field K] [Fintype K] [DecidableEq K] :
    ↥(sqSubgroup K : Set Kˣ) ≃ ↥(sqImageSet K) :=
  Equiv.ofBijective
    (fun z => ⟨((z : Kˣ) : K), by
      obtain ⟨w, hw⟩ := (mem_sqSubgroup_iff (K := K) (z : Kˣ)).1 z.2
      exact ⟨w, by rw [← hw]; simp [sqUnits]⟩⟩)
    (by
      constructor
      · intro a b hab
        exact Subtype.ext (Units.ext (congrArg Subtype.val hab))
      · intro y
        obtain ⟨z, hz⟩ := y.2
        refine ⟨⟨sqUnits K z, (mem_sqSubgroup_iff (K := K) (sqUnits K z)).2 ⟨z, rfl⟩⟩, ?_⟩
        apply Subtype.ext
        show ((sqUnits K z : Kˣ) : K) = (y : K)
        rw [hz]
        simp [sqUnits])

/-- ★★★★ 平方值集的基数 = 平方子群的阶。 -/
theorem sqImageSet_ncard_eq :
    Nat.card ↥(sqImageSet K) = Nat.card ↥(sqSubgroup K) :=
  (Nat.card_congr (sqSubgroupSetEquiv (K := K))).symm

/-! ## 2. 奇特征：平方映射不单射（故必须走强制通道），单位群阶为偶数 -/

/-- ★★★★ 奇特征：平方映射在 `Kˣ` 上不单射（`1` 与 `-1` 平方相同而本身不同）。 -/
theorem not_injective_sqUnits_of_odd (h2 : (2 : K) ≠ 0) : ¬ Function.Injective (sqUnits K) := by
  intro hinj
  have hsq : sqUnits K (1 : Kˣ) = sqUnits K (-1) := by
    simp [sqUnits]
  have hone : (1 : Kˣ) = -1 := hinj hsq
  exact neg_one_ne_one_of_odd (K := K) h2 hone.symm

/-- ★★★★ 奇特征：`|Kˣ|` 为偶数（`Even` 形式，§167.11-4）。 -/
theorem even_card_units_of_odd (h2 : (2 : K) ≠ 0) : Even (Fintype.card Kˣ) := by
  have h : 2 ∣ Nat.card Kˣ := two_dvd_card_units_of_odd (K := K) h2
  rw [Nat.card_eq_fintype_card] at h
  exact even_iff_two_dvd.2 h

/-! ## 3. 特征 2：核是单点型，与 `PUnit` 等势 -/

/-- 特征 2：核中每个元素的底层单位都是 `1`。 -/
theorem sqKer_coe_eq_one_of_char_two (h2 : (2 : K) = 0) (x : ↥(sqKer K)) :
    (x : Kˣ) = 1 := by
  have h : (x : Kˣ) * (x : Kˣ) = 1 := (mem_ker_iff (K := K) (x : Kˣ)).1 x.2
  rcases (unit_sq_eq_one_iff (K := K) (x : Kˣ)).1 h with h1 | h1
  · exact h1
  · rw [h1, neg_eq_self_of_char_two (K := K) h2]

/-- ★★★★ 特征 2：平方同态的核是单点型。 -/
theorem sqKer_subsingleton_of_char_two (h2 : (2 : K) = 0) : Subsingleton ↥(sqKer K) :=
  ⟨fun a b => Subtype.ext ((sqKer_coe_eq_one_of_char_two h2 a).trans
    (sqKer_coe_eq_one_of_char_two h2 b).symm)⟩

/-- ★★★★ 特征 2：核与 `PUnit` 等势（`|ker| = 1` 的对象层形式，§167.11-5）。 -/
noncomputable def sqKerEquivPunitOfCharTwo (h2 : (2 : K) = 0) :
    ↥(sqKer K) ≃ PUnit.{u + 1} :=
  { toFun := fun _ => PUnit.unit
    invFun := fun _ => ⟨1, by rw [mem_ker_iff]; simp⟩
    left_inv := fun x => Subtype.ext (sqKer_coe_eq_one_of_char_two h2 x).symm
    right_inv := by
      intro x
      cases x
      rfl }

/-! ## 4. 无条件的 `3 + k` 闭式 -/

/-- ★★★★ 像的基数 = 三个退化点 + 平方子群（**无条件**，两支合并）。 -/
theorem fullInvRange_ncard_eq_three_add_sqSubgroup :
    Nat.card ↥(Set.range (fullInv (K := K))) = 3 + Nat.card ↥(sqSubgroup K) := by
  by_cases h2 : (2 : K) = 0
  · exact fullInvImage_ncard_eq_three_add_sqSubgroup_char_two h2
  · exact fullInvImage_ncard_eq_three_add_sqSubgroup_odd h2

/-- ★★★★ 轨道空间 = `3 + |(Kˣ)²|`（**无条件**，不经 `if`／`CharP` 分支；§167.11-6 闭合）。 -/
theorem orbit_space_ncard_eq_three_add_sqSubgroup :
    Nat.card (Quotient (ms K)) = 3 + Nat.card ↥(sqSubgroup K) := by
  rw [← fullInvImage_ncard_eq_orbit_space (K := K)]
  exact fullInvRange_ncard_eq_three_add_sqSubgroup

/-- ★★★★ 轨道空间 = `3 + |K 侧平方值集|`（换到 `K` 侧的同一计数）。 -/
theorem orbit_space_ncard_eq_three_add_sqImageSet :
    Nat.card (Quotient (ms K)) = 3 + Nat.card ↥(sqImageSet K) := by
  rw [orbit_space_ncard_eq_three_add_sqSubgroup, sqImageSet_ncard_eq]

/-! ## 5. 判决 -/

/-- ★★★★ 判决：平方像的对象化画像（等势／值集基数／不单射／核单点／两版 `3 + k`）。 -/
theorem square_image_object_verdict :
    (Nat.card ↥(sqImageSet K) = Nat.card ↥(sqSubgroup K)) ∧
      ((2 : K) ≠ 0 → ¬ Function.Injective (sqUnits K)) ∧
      ((2 : K) ≠ 0 → Even (Fintype.card Kˣ)) ∧
      ((2 : K) = 0 → Subsingleton ↥(sqKer K)) ∧
      (Nat.card (Quotient (ms K)) = 3 + Nat.card ↥(sqSubgroup K)) ∧
      (Nat.card (Quotient (ms K)) = 3 + Nat.card ↥(sqImageSet K)) :=
  ⟨sqImageSet_ncard_eq, fun h2 => not_injective_sqUnits_of_odd h2,
    fun h2 => even_card_units_of_odd h2, fun h2 => sqKer_subsingleton_of_char_two h2,
    orbit_space_ncard_eq_three_add_sqSubgroup, orbit_space_ncard_eq_three_add_sqImageSet⟩

end MUFPF.SquareImageObject
