/-
# `SquareSectionEquiv`（§180，第 231 批）：平方集 ≃ `±` 商——判别就是「在商上挑代表」

## 定位

§178 证了「`−1 ∉ S` 时 `±` 对里恰好一元是平方」，但那还是**逐点命题**。
本批把它升成**类型级等价**：把 `Kˣ` 按 `z ~ w ⟺ z = w ∨ ↑z = −↑w` 作商，则

  `↥(sqSubgroup K)  ≃  Kˣ / ±`     （`(2:K) ≠ 0`、`−1 ∉ S`）

即**平方子群本身就是 `±` 商的一组代表**：判别不再是「算一个函数」，而是「这个等价把商拉直」。
于是 `|Kˣ/±| = |S| = (|K|−1)/2`——`±` 商的基数与被 §177 独立算出的 `|S|` 相遇，两条路线互证。

`−1 ∈ S`（特征 2 或 `4 ∣ q−1`）时商退化：`z ~ w ⟺ z = w`（`±` 不再识别任何东西），
与 §178「整对同侧」同源。

## 诚实边界（§180.6）

- 等价只在 `−1 ∉ S` 时是双射；`−1 ∈ S` 时平方子群不是截面（一对要么全在要么全不在）；
- 等价本身用 `Equiv.ofBijective` 造，**没有**写出显式的 `invFun` 公式（那需要判定「哪个代表在 `S` 里」，
  仍是 §178.6-2 的空白）；本批给出的是「存在且唯一」的等价，不是可计算的反函数；
- `±` 商的群结构（`Kˣ/± ≅ ℤ/2` 之类）未做：本批只到**集合**层等价与基数，不做商群；
- 特征 2 档只给「关系退化为相等」，未给 `Kˣ ≃ Kˣ/±` 的显式等价。
-/

import MUFPFormalization.SquarePairDichotomy
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SquarePairDichotomy
open MUFPF.CharTwoCollapse

namespace MUFPF.SquareSectionEquiv

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. `Kˣ` 上的 `±` 等价 -/

/-- `Kˣ` 的 `±` 等价：`z ~ w ⟺ z = w ∨ ↑z = −↑w`。 -/
def unitSqSetoid (K : Type u) [Field K] : Setoid Kˣ where
  r z w := z = w ∨ (z : K) = -(w : K)
  iseqv := by
    refine ⟨fun z => Or.inl rfl, ?_, ?_⟩
    · rintro z w (h | h)
      · exact Or.inl h.symm
      · exact Or.inr (by rw [h]; simp)
    · rintro z w u (h1 | h1) (h2 | h2)
      · exact Or.inl (h1.trans h2)
      · exact Or.inr (by rw [h1]; exact h2)
      · exact Or.inr (by rw [h1, h2])
      · exact Or.inl (by apply Units.ext; rw [h1, h2]; simp)

/-- ★★★ 关系展开（`simp` 用）。 -/
@[simp]
theorem unitSqSetoid_r {z w : Kˣ} :
    (unitSqSetoid K).r z w ↔ z = w ∨ (z : K) = -(w : K) :=
  Iff.rfl

/-- ★★★★ 特征 2 下 `±` 商退化：`z ~ w ⟺ z = w`。 -/
theorem unitSqSetoid_r_iff_eq_of_char_two (h2 : (2 : K) = 0) {z w : Kˣ} :
    (unitSqSetoid K).r z w ↔ z = w := by
  rw [unitSqSetoid_r]
  constructor
  · rintro (h | h)
    · exact h
    · apply Units.ext
      have hneg : (-1 : K) = 1 := neg_one_eq_one_iff_two_eq_zero.mpr h2
      have hw : -(w : K) = (w : K) := by
        rw [← neg_one_mul (w : K), hneg, one_mul]
      rw [hw] at h
      exact h
  · intro h
    exact Or.inl h

/-! ## 2. 平方子群到 `±` 商的截面映射 -/

/-- 平方子群元素 ↦ 其 `±` 类。 -/
def sqSectionMap (K : Type u) [Field K] : ↥(sqSubgroup K) → Quotient (unitSqSetoid K) :=
  fun z => Quotient.mk (unitSqSetoid K) (z : Kˣ)

/-- ★★★★ 单射：`−1 ∉ S` 时同类的两个平方元素必相等。 -/
theorem sqSectionMap_injective (hneg : (-1 : K) ∉ sqImageSet K) :
    Function.Injective (sqSectionMap K) := by
  rintro ⟨z, hz⟩ ⟨w, hw⟩ h
  simp only [sqSectionMap] at h
  rcases (Quotient.exact h) with h | h
  · exact Subtype.ext h
  · exfalso
    have hmem : z * w⁻¹ ∈ sqSubgroup K :=
      (sqSubgroup K).mul_mem hz ((sqSubgroup K).inv_mem hw)
    have hval : ((z * w⁻¹ : Kˣ) : K) = -1 := by
      rw [Units.val_mul, Units.val_inv_eq_inv_val, h]
      simp
    have hunit : (z * w⁻¹ : Kˣ) = -1 := Units.ext hval
    have hneg' : (-1 : Kˣ) ∈ sqSubgroup K := hunit ▸ hmem
    have hco : ((-1 : Kˣ) : K) = (-1 : K) := by simp
    refine hneg ?_
    rw [← hco, mem_sqImageSet_iff_mem_sqSubgroup]
    exact hneg'

/-- ★★★★ 满射：每个 `±` 类都有平方代表（`z` 或 `−z` 之一必在 `S`）。 -/
theorem sqSectionMap_surjective (h2 : (2 : K) ≠ 0) (hneg : (-1 : K) ∉ sqImageSet K) :
    Function.Surjective (sqSectionMap K) := by
  intro q
  refine Quotient.inductionOn q ?_
  intro z
  by_cases hz : z ∈ sqSubgroup K
  · exact ⟨⟨z, hz⟩, rfl⟩
  · have hS : (-(z : K)) ∈ sqImageSet K := by
      rw [neg_mem_sqImageSet_iff_not h2 hneg z]
      exact fun h => hz ((mem_sqImageSet_iff_mem_sqSubgroup z).mp h)
    have hco : ((-z : Kˣ) : K) = -(z : K) := by simp
    have hmem : (-z : Kˣ) ∈ sqSubgroup K := by
      rw [← mem_sqImageSet_iff_mem_sqSubgroup (-z), hco]
      exact hS
    refine ⟨⟨-z, hmem⟩, ?_⟩
    apply Quotient.sound
    exact Or.inr (by simp)

/-! ## 3. 类型级等价与基数 -/

/-- ★★★★★ 平方子群 ≃ `±` 商（`−1 ∉ S` 时）：平方集就是商的一组代表。 -/
noncomputable def sqSubgroupEquivSignQuotient (h2 : (2 : K) ≠ 0)
    (hneg : (-1 : K) ∉ sqImageSet K) :
    ↥(sqSubgroup K) ≃ Quotient (unitSqSetoid K) :=
  Equiv.ofBijective (sqSectionMap K)
    ⟨sqSectionMap_injective hneg, sqSectionMap_surjective h2 hneg⟩

/-- ★★★★★ `±` 商的基数 `= (|K|−1)/2`（与 §177 的 `|S|` 互证）。 -/
theorem signQuotient_ncard_eq_half (h2 : (2 : K) ≠ 0)
    (hneg : (-1 : K) ∉ sqImageSet K) :
    Nat.card (Quotient (unitSqSetoid K)) = (Fintype.card K - 1) / 2 := by
  have h := Nat.card_congr (sqSubgroupEquivSignQuotient (K := K) h2 hneg)
  rw [← h, card_sqSubgroup_odd_eq_half (K := K) h2]

/-- ★★★★ `−1 ∈ S` 时平方子群不是截面：一对要么全在、要么全不在。 -/
theorem not_section_of_neg_one_mem (h : (-1 : K) ∈ sqImageSet K) {x : K}
    (hx : x ∈ sqImageSet K) : (-x) ∈ sqImageSet K :=
  (neg_mem_sqImageSet_iff_of_neg_one_mem h x).mpr hx

/-! ## 4. 判决 -/

/-- ★★★★ 四合取判决：等价存在 / 商基数 / 特征 2 退化 / `−1 ∈ S` 时非截面。 -/
theorem square_section_verdict :
    (∀ (_h2 : (2 : K) ≠ 0) (_hneg : (-1 : K) ∉ sqImageSet K),
      Nonempty (↥(sqSubgroup K) ≃ Quotient (unitSqSetoid K))) ∧
    (∀ (_h2 : (2 : K) ≠ 0) (_hneg : (-1 : K) ∉ sqImageSet K),
      Nat.card (Quotient (unitSqSetoid K)) = (Fintype.card K - 1) / 2) ∧
    (∀ (_h2 : (2 : K) = 0) {z w : Kˣ}, (unitSqSetoid K).r z w ↔ z = w) ∧
    (∀ (_h : (-1 : K) ∈ sqImageSet K) {x : K}, x ∈ sqImageSet K → (-x) ∈ sqImageSet K) :=
  ⟨fun h2 hneg => ⟨sqSubgroupEquivSignQuotient h2 hneg⟩,
   fun h2 hneg => signQuotient_ncard_eq_half h2 hneg,
   fun h2 => unitSqSetoid_r_iff_eq_of_char_two h2,
   fun h {_x} hx => not_section_of_neg_one_mem h hx⟩

end MUFPF.SquareSectionEquiv
