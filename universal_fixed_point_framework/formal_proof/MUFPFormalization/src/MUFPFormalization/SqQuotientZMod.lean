/-
# `SqQuotientZMod`（§188，第 239 批）：`Kˣ/H ≃* Multiplicative (ZMod 2)`

## 定位

§187 把 `Kˣ/H` 升成**群对象**（`Normal` 实例 + 阶 2 + 每元自乘得 1 + 核 = H + 非单位元唯一），
但同构那一句仍只是注释：`Kˣ/H ≅ ℤ/2`。本批把 `≃*` 本身机检出来。

要点：`ZMod 2` 在**乘法**下不是群（`0` 是吸收元），所以目标必须是
`Multiplicative (ZMod 2)`（把加法群 `ℤ/2` 搬到乘法侧）。二次特征取
`x ↦ 1`（平方）或 `x ↦ ofAdd 1`（非平方），这正是 `if x = 1 then 1 else ofAdd 1`。

## 结果

1. `zmod_two_eq_zero_or_one`：`ZMod 2` 只有两点（`decide`）；
2. `mult_zmod_two_eq_one_or`：`Multiplicative (ZMod 2)` 只有 `1` 与 `ofAdd 1`（`decide`）；
3. `ofAdd_one_ne_one`：`ofAdd 1 ≠ 1`（`decide`）；
4. ★★★★★`toZMod2`：`sqQuotient K →* Multiplicative (ZMod 2)`（二次特征）；
5. ★★★★★`toZMod2_eq_one_iff`：核平凡（`x ↦ 1 ⟺ x = 1`，二次特征分离两类）；
   6. ★★★★`toZMod2_ker`：`ker = ⊥`；
6. ★★★★★`toZMod2_injective`；7. ★★★★★`toZMod2_surjective`；
7. ★★★★★`sqQuotientMulEquivZMod2`：`sqQuotient K ≃* Multiplicative (ZMod 2)`（`MulEquiv.ofBijective`）；
8. ★★★★`mult_zmod_two_card`：目标群阶 = 2；
9. ★★★★★`sq_quotient_zmod_verdict`：四/五合取判决。

## 诚实边界（§188.6）

- 同构的是 `Multiplicative (ZMod 2)`，不是 `ZMod 2` 的乘法结构（后者不是群，`0` 吸收）；
- `toZMod2` 依赖 `Classical`（商上 `DecidableEq`），**非可计算**，不能 `#eval`；
- `h2` 仍是前提；特征 2 商平凡（§187.4），本批不覆盖；
- 二次特征的乘性没有用「非平方 × 非平方 = 平方」单独证，而是走 `eq_of_ne_one`（非单位元唯一）：
  两个非单位元的积 = 其中一个自乘 = 1，逻辑上是同一件事的阶 2 版本；
- 两点枚举用 `decide`（`ZMod 2` 与 `Multiplicative (ZMod 2)` 都是有限可判定型），
  不引入 `Fin 2` 同构或 `ZMod.val` 算术。
-/

import MUFPFormalization.SqQuotientGroup
import Mathlib.Tactic

set_option linter.style.haveILetI false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

universe u

open MUFPF.SquareImageCount
open MUFPF.SquarePairDichotomy
open MUFPF.SqQuotientGroup

namespace MUFPF.SqQuotientZMod

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 目标群的二点结构 -/

/-- ★★★★ `ZMod 2` 只有 `0` 与 `1`。 -/
theorem zmod_two_eq_zero_or_one : ∀ a : ZMod 2, a = 0 ∨ a = 1 := by decide

/-- ★★★★ `Multiplicative (ZMod 2)` 只有 `1` 与 `ofAdd 1`。 -/
theorem mult_zmod_two_eq_one_or : ∀ z : Multiplicative (ZMod 2),
    z = 1 ∨ z = Multiplicative.ofAdd 1 := by decide

/-- ★★★★ `ofAdd 1` 不是单位。 -/
theorem ofAdd_one_ne_one : Multiplicative.ofAdd (1 : ZMod 2) ≠ 1 := by decide

/-- ★★★★ 目标群阶为 2。 -/
theorem mult_zmod_two_card : Nat.card (Multiplicative (ZMod 2)) = 2 := by
  rw [Nat.card_congr Multiplicative.toAdd, Nat.card_zmod]

/-! ## 2. 二次特征：`Kˣ/H →* Multiplicative (ZMod 2)` -/

/-- ★★★★★ 二次特征：单位类 ↦ `1`（平方类）或 `ofAdd 1`（非平方类）。 -/
noncomputable def toZMod2 (h2 : (2 : K) ≠ 0) : sqQuotient K →* Multiplicative (ZMod 2) := by
  classical
  exact MonoidHom.mk' (fun x => if x = 1 then 1 else Multiplicative.ofAdd 1) (by
    intro x y
    by_cases hx : x = 1
    · subst hx; simp
    · by_cases hy : y = 1
      · subst hy; simp
      · have hxy : x * y = 1 := by
          rw [eq_of_ne_one (K := K) h2 hx hy]
          exact sqQuotient_mul_self (K := K) h2 y
        simp [hx, hy, hxy]
        decide)

/-! ## 3. 双射 -/

/-- ★★★★★ 二次特征是单射。 -/
theorem toZMod2_injective (h2 : (2 : K) ≠ 0) : Function.Injective (toZMod2 (K := K) h2) := by
  intro x y hxy
  by_cases hx : x = 1
  · by_cases hy : y = 1
    · rw [hx, hy]
    · exfalso
      have h1 : (1 : Multiplicative (ZMod 2)) = Multiplicative.ofAdd 1 := by
        have h := hxy
        simp [toZMod2, hx, hy] at h
        exact h
      exact ofAdd_one_ne_one h1.symm
  · by_cases hy : y = 1
    · exfalso
      have h := hxy
      simp [toZMod2, hx, hy] at h
    · exact eq_of_ne_one (K := K) h2 hx hy

/-- ★★★★★ 二次特征的核平凡：单位类以外一律非平凡。 -/
theorem toZMod2_eq_one_iff (h2 : (2 : K) ≠ 0) (x : sqQuotient K) :
    toZMod2 (K := K) h2 x = 1 ↔ x = 1 := by
  constructor
  · intro h
    exact toZMod2_injective (K := K) h2 (h.trans (map_one (toZMod2 (K := K) h2)).symm)
  · intro h
    rw [h]
    exact map_one (toZMod2 (K := K) h2)

/-- ★★★★ 二次特征的核平凡。 -/
theorem toZMod2_ker (h2 : (2 : K) ≠ 0) : (toZMod2 (K := K) h2).ker = ⊥ := by
  classical
  ext x
  simp [MonoidHom.mem_ker, toZMod2_eq_one_iff (K := K) h2 x]

/-- ★★★★★ 二次特征是满射。 -/
theorem toZMod2_surjective (h2 : (2 : K) ≠ 0) : Function.Surjective (toZMod2 (K := K) h2) := by
  intro z
  rcases mult_zmod_two_eq_one_or z with hz | hz
  · exact ⟨1, by simp [toZMod2, hz]⟩
  · obtain ⟨a, b, hab, huniv⟩ := Nat.card_eq_two_iff.mp (sqQuotient_card (K := K) h2)
    have hone : (1 : sqQuotient K) = a ∨ (1 : sqQuotient K) = b := by
      have hmem : (1 : sqQuotient K) ∈ ({a, b} : Set (sqQuotient K)) := by
        rw [huniv]; trivial
      simpa using hmem
    rcases hone with h | h
    · refine ⟨b, ?_⟩
      have hb : b ≠ 1 := by intro hb; exact hab (by rw [h.symm, hb])
      simp [toZMod2, hb, hz]
    · refine ⟨a, ?_⟩
      have ha : a ≠ 1 := by intro ha; exact hab (by rw [ha, h.symm])
      simp [toZMod2, ha, hz]

/-- ★★★★★ `Kˣ/H ≃* Multiplicative (ZMod 2)`：本批主定理。 -/
noncomputable def sqQuotientMulEquivZMod2 (h2 : (2 : K) ≠ 0) :
    sqQuotient K ≃* Multiplicative (ZMod 2) :=
  MulEquiv.ofBijective (toZMod2 (K := K) h2)
    ⟨toZMod2_injective (K := K) h2, toZMod2_surjective (K := K) h2⟩

/-! ## 4. 判决 -/

/-- ★★★★★ 五合取：同构存在、单射、满射、两侧阶均为 2。 -/
theorem sq_quotient_zmod_verdict (h2 : (2 : K) ≠ 0) :
    Nonempty (sqQuotient K ≃* Multiplicative (ZMod 2)) ∧
    Function.Injective (toZMod2 (K := K) h2) ∧
    Function.Surjective (toZMod2 (K := K) h2) ∧
    Nat.card (sqQuotient K) = 2 ∧
    Nat.card (Multiplicative (ZMod 2)) = 2 :=
  ⟨⟨sqQuotientMulEquivZMod2 (K := K) h2⟩,
   toZMod2_injective (K := K) h2,
   toZMod2_surjective (K := K) h2,
   sqQuotient_card (K := K) h2,
   mult_zmod_two_card⟩

end MUFPF.SqQuotientZMod
