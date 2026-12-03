/-
# `MulEquivUniqueness`（§191，第 242 批）：`Kˣ/H ≃* Multiplicative (ZMod 2)` 的唯一性

## 定位

§190 给出 `Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2)) ↔ (2:K) ≠ 0`，
但只到**存在性**（§190.5-2 记为边界：「同构唯一未机检」）。§188 的
`sqQuotientMulEquivZMod2` 只是众多候选中的一个，库内没有一条定理说「它是唯一的」。

本批把存在性加强为唯一性，并把同构的**个数**算出来：
奇特征档恰好 1 个（就是 §188 的二次特征），特征 2 档 0 个。

## 结果

1. ★★★★★`iso_ext`：任意两个 `Kˣ/H ≃* Multiplicative (ZMod 2)` **相等**（**不带 `h2`**）；
2. ★★★★`subsingletonMulEquivZMod2`：该同构类型是 `Subsingleton`（实例，无条件）；
3. ★★★★`isoUnique`：`h2` 下 `Unique`（`@[instance_reducible]`，`noncomputable`）；
4. ★★★★★`isoCardOdd`：`h2 → Nat.card (…) = 1`；
5. ★★★★`isoCardCharTwo`：`(2:K) = 0 → Nat.card (…) = 0`；
6. ★★★★★`isoCardOneIff`：`Nat.card (…) = 1 ↔ (2:K) ≠ 0`（存在性 + 唯一性合成一条充要）；
7. ★★★★`isoEqCanonical`：`h2` 下任意 `e` 都等于 §188 的 `sqQuotientMulEquivZMod2`；
8. ★★★★★`mul_equiv_uniqueness_verdict`：五合取判决。

## 做法（为什么唯一性不需要 `h2`）

两个乘法等价 `e₁ e₂` 逐点相等即可（`MulEquiv.ext`）。取 `x : Kˣ/H`：

- `x = 1`：两边都给 `1`（`map_one`）；
- `x ≠ 1`：`e x ≠ 1`（若 `e x = 1 = e 1`，单射给 `x = 1`，矛盾），
  而目标群只有两个元素（§188 的 `mult_zmod_two_eq_one_or`），故两边都只能是 `ofAdd 1`。

第 2 支完全没用 `h2`：它只用「目标群两点」+「等价单射」。因此**唯一性是结构性的，不是域的**——
特征 2 档虽然一个同构都没有（`Nonempty` 假），`Subsingleton` 仍空真成立，两者在类型上不冲突。

## 诚实边界

- 唯一性是对**给定目标** `Multiplicative (ZMod 2)` 的；「`Kˣ/H` 与任何二阶群同构唯一」未机检
  （需要目标群的同构分类，当前没有）；
- `isoCardCharTwo` 的「0」走 `Nat.card_eq_zero` 的 `IsEmpty` 一支，**不**排除 `Infinite`
  那一支（本类型有限，但有限性未在本条里显式给出）；
- `isoUnique` 是 `noncomputable`（依赖 §188 的 `noncomputable def`），不能 `#eval`；
- `Nat.card` 口径、`Fintype.card` 换算照旧；本批没有把同构数写成 `if (2:K) = 0 then 0 else 1`
  的单一 `dite` 式（§166 的 `dite` 残余未动）。
-/

import MUFPFormalization.DiscriminatorScope
import Mathlib.Tactic

set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquareImageObject
open MUFPF.SqQuotientGroup
open MUFPF.SqQuotientZMod
open MUFPF.DiscriminatorScope

namespace MUFPF.MulEquivUniqueness

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 唯一性（不带 `h2`） -/

/-- ★★★★★ 任意两个 `Kˣ/H ≃* Multiplicative (ZMod 2)` 相等。 -/
theorem iso_ext (e₁ e₂ : sqQuotient K ≃* Multiplicative (ZMod 2)) : e₁ = e₂ := by
  classical
  refine MulEquiv.ext (fun x => ?_)
  by_cases hx : x = 1
  · rw [hx, map_one, map_one]
  · have h₁ : e₁ x ≠ 1 := fun h => hx (e₁.injective (by rw [h, map_one]))
    have h₂ : e₂ x ≠ 1 := fun h => hx (e₂.injective (by rw [h, map_one]))
    rcases mult_zmod_two_eq_one_or (e₁ x) with h | h
    · exact absurd h h₁
    · rcases mult_zmod_two_eq_one_or (e₂ x) with h' | h'
      · exact absurd h' h₂
      · rw [h, h']

/-- ★★★★ 同构类型是 `Subsingleton`（无条件，空真也成立）。 -/
instance subsingletonMulEquivZMod2 :
    Subsingleton (sqQuotient K ≃* Multiplicative (ZMod 2)) :=
  ⟨fun a b => iso_ext a b⟩

/-! ## 2. 计数 -/

/-- ★★★★ 奇特征：同构唯一（`Unique`）。 -/
@[instance_reducible]
noncomputable def isoUnique (h2 : (2 : K) ≠ 0) :
    Unique (sqQuotient K ≃* Multiplicative (ZMod 2)) :=
  uniqueOfSubsingleton (sqQuotientMulEquivZMod2 (K := K) h2)

/-- ★★★★★ 奇特征：同构数 = 1。 -/
theorem isoCardOdd (h2 : (2 : K) ≠ 0) :
    Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 1 :=
  Nat.card_eq_one_iff_unique.mpr
    ⟨inferInstance, ⟨sqQuotientMulEquivZMod2 (K := K) h2⟩⟩

/-- ★★★★ 特征 2：同构数 = 0（§190 的真否定的计数形式）。 -/
theorem isoCardCharTwo (h2z : (2 : K) = 0) :
    Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 0 :=
  Nat.card_eq_zero.mpr
    (Or.inl (not_nonempty_iff.mp (no_mulEquiv_zmod_two_of_char_two (K := K) h2z)))

/-- ★★★★★ 同构数 = 1 ⟺ 特征为奇——存在性与唯一性合成一条充要。 -/
theorem isoCardOneIff :
    Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 1 ↔ (2 : K) ≠ 0 := by
  constructor
  · intro h
    by_contra hz
    rw [isoCardCharTwo (K := K) hz] at h
    exact absurd h (by norm_num)
  · intro h2
    exact isoCardOdd (K := K) h2

/-! ## 3. 唯一的那一个就是二次特征 -/

/-- ★★★★ §188 的 `sqQuotientMulEquivZMod2` 是唯一的同构。 -/
theorem isoEqCanonical (h2 : (2 : K) ≠ 0) (e : sqQuotient K ≃* Multiplicative (ZMod 2)) :
    e = sqQuotientMulEquivZMod2 (K := K) h2 :=
  iso_ext e _

/-! ## 4. 判决 -/

/-- ★★★★★ 五合取：唯一性 / Subsingleton / 计数 1 / 计数 0 / 计数 1 ⟺ 奇特征。 -/
theorem mul_equiv_uniqueness_verdict :
    (∀ e₁ e₂ : sqQuotient K ≃* Multiplicative (ZMod 2), e₁ = e₂) ∧
    Nonempty (Subsingleton (sqQuotient K ≃* Multiplicative (ZMod 2))) ∧
    ((2 : K) ≠ 0 → Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 1) ∧
    ((2 : K) = 0 → Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 0) ∧
    (Nat.card (sqQuotient K ≃* Multiplicative (ZMod 2)) = 1 ↔ (2 : K) ≠ 0) :=
  ⟨fun e₁ e₂ => iso_ext e₁ e₂,
   ⟨inferInstance⟩,
   fun h => isoCardOdd (K := K) h,
   fun h => isoCardCharTwo (K := K) h,
   isoCardOneIff (K := K)⟩

end MUFPF.MulEquivUniqueness