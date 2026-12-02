/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §144 双非零轨道的标签双射：`{双非零轨道} ≃ K*/(±)`

## 内容

1. `nzPair K = {p : K × K // p.1 ≠ 0 ∧ p.2 ≠ 0}`、乘积标签 `bc p = p.1.1 * p.1.2`、限制移动 `moveNZ`。
2. ★★★★ `moveNZ_iff_sq`：双非零片上 `moveNZ p q ⟺ (b'c')² = (bc)²`
   （由 §130 `moveK_iff_sq_of_ne` 直接限制而来；`ztag` 在双非零片上恒为 1，故标签只剩乘积）。
3. ★★★★ `moveNZ_iff_neRel_bc`：`moveNZ p q ⟺ neRel K (bc p) (bc q)`——
   轨道关系 = 乘积的 `±` 关系，`bc` 是**完全不变量**（不只单射）。
4. `nzSetoid K`：双非零片上的轨道集；`pointOf a = (a, 1)`、`bc_pointOf`。
5. ★★★★ `doubleOrbitLabel : Quotient (nzSetoid K) ≃ Quotient (neSetoid K)`（`labelFun`／`labelInv` 互逆）。
6. `doubleOrbitCard`：`#双非零轨道 = #(K*/±)`；`doubleOrbitCard_odd = (|K|−1)/2`、
   `doubleOrbitCard_char_two = |K|−1`（接 §143）。
7. `nzPair_card`：`#双非零片 = (|K| − 1)²`；`fullOrbitCard_via_double`：`#轨道 = 3 + #双非零轨道`。
8. 判决 `double_orbit_label_verdict`。

## 判决

1. 「四型」不是四套计数：零 / 第一轴 / 第二轴各 1 条轨道，第四条（双非零）的轨道数由 `bc` 唯一确定。
   §143 的 `#轨道 = 3 + #(K*/±)` 里的 `3` 与这里的 `#(K*/±)` 因此各有归属，不再是记账。
2. `bc` 是**完全不变量**：`moveNZ p q ↔ neRel (bc p) (bc q)` 是双向等价，不是「只保不变」的单向结论。
3. 特征 2 的退化在这里同样自动：`bc p = bc q` 与 `bc p = −bc q` 合流，故 `#双非零轨道 = |K| − 1`。

## 诚实边界

1. `bc` 只对双非零片有定义；轴点与零点要另立标签（`ztag`，§129），本模块不覆盖。
2. `doubleOrbitLabel` 用 `Quotient.lift`，非可计算。
3. 双非零轨道的**几何**（轨道内如何由 `bc` 复原 `(b,c)`）只以存在性出现，未给规范代表。
-/

import MUFPFormalization.FieldOrbitComplete
import MUFPFormalization.NonzeroParamSpace
import MUFPFormalization.SignHalving
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.DoubleOrbitLabel

universe u

open MUFPF.NonzeroParamSpace MUFPF.FieldOrbitComplete MUFPF.SignHalving
open MUFPF.ZeroClassFieldGeneric

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 双非零片 -/

/-- 双非零点：两坐标都非零。 -/
def nzPair (K : Type u) [Field K] : Type u := {p : K × K // p.1 ≠ 0 ∧ p.2 ≠ 0}

/-- 乘积标签。 -/
def bc (K : Type u) [Field K] (p : nzPair K) : {x : K // x ≠ 0} :=
  ⟨p.1.1 * p.1.2, mul_ne_zero p.2.1 p.2.2⟩

/-- 乘积标签的取值。 -/
theorem bc_val (p : nzPair K) : ((bc K p : {x : K // x ≠ 0}) : K) = p.1.1 * p.1.2 :=
  rfl

/-- 限制在双非零片上的移动。 -/
def moveNZ (K : Type u) [Field K] (p q : nzPair K) : Prop :=
  moveK p.1.1 p.1.2 q.1.1 q.1.2

/-- ★★★★ 双非零片上：可移动 ⟺ 乘积的平方相等。 -/
theorem moveNZ_iff_sq (p q : nzPair K) :
    moveNZ K p q ↔ ((q.1.1 * q.1.2) ^ 2 = (p.1.1 * p.1.2) ^ 2) := by
  rw [moveNZ, moveK_iff_sq_of_ne (mul_ne_zero p.2.1 p.2.2) (mul_ne_zero q.2.1 q.2.2)]

/-- ★★★★ 双非零片上：轨道关系 = 乘积的 `±` 关系。 -/
theorem moveNZ_iff_neRel_bc (p q : nzPair K) :
    moveNZ K p q ↔ neRel K (bc K p) (bc K q) := by
  rw [moveNZ_iff_sq, neRel_iff_sq]
  constructor
  · intro h
    rw [bc_val, bc_val]
    exact h.symm
  · intro h
    rw [bc_val, bc_val] at h
    exact h.symm

/-- 双非零片上的轨道集。 -/
instance nzSetoid (K : Type u) [Field K] [DecidableEq K] : Setoid (nzPair K) where
  r := moveNZ K
  iseqv :=
    ⟨fun p => (moveNZ_iff_neRel_bc p p).mpr (neRel_refl K _),
      fun {p q} h => (moveNZ_iff_neRel_bc q p).mpr (neRel_symm K ((moveNZ_iff_neRel_bc p q).mp h)),
      fun {p q r} h1 h2 =>
        (moveNZ_iff_neRel_bc p r).mpr
          (neRel_trans K ((moveNZ_iff_neRel_bc p q).mp h1) ((moveNZ_iff_neRel_bc q r).mp h2))⟩

/-- 把非零元素放到第一坐标、第二坐标取 `1`。 -/
def pointOf (a : {x : K // x ≠ 0}) : nzPair K :=
  ⟨(a, 1), a.2, one_ne_zero⟩

/-- `pointOf` 的乘积标签就是该元素。 -/
theorem bc_pointOf (a : {x : K // x ≠ 0}) : bc K (pointOf (K := K) a) = a :=
  Subtype.ext (by rw [bc_val]; exact mul_one _)

/-! ## 标签双射 -/

/-- 轨道 ↦ `bc` 的 `±` 类。 -/
noncomputable def labelFun (K : Type u) [Field K] [DecidableEq K] :
    Quotient (nzSetoid K) → Quotient (neSetoid K) :=
  Quotient.lift (s := nzSetoid K) (fun p : nzPair K => neClass K (bc K p))
    (by
      intro p q h
      rw [neClass_eq_iff]
      exact (moveNZ_iff_neRel_bc p q).mp h)

/-- `±` 类 ↦ 以代表元素构造的轨道。 -/
noncomputable def labelInv (K : Type u) [Field K] [DecidableEq K] :
    Quotient (neSetoid K) → Quotient (nzSetoid K) :=
  Quotient.lift (s := neSetoid K) (fun a : {x : K // x ≠ 0} => Quotient.mk (nzSetoid K) (pointOf a))
    (by
      intro a b h
      refine Quotient.sound (s := nzSetoid K) ?_
      change moveNZ K (pointOf (K := K) a) (pointOf (K := K) b)
      rw [moveNZ_iff_neRel_bc, bc_pointOf, bc_pointOf]
      exact h)

/-- 右逆。 -/
theorem labelFun_labelInv (x : Quotient (neSetoid K)) : labelFun K (labelInv K x) = x := by
  refine Quotient.inductionOn x ?_
  intro a
  show neClass K (bc K (pointOf (K := K) a)) = neClass K a
  rw [bc_pointOf]

/-- 左逆。 -/
theorem labelInv_labelFun (y : Quotient (nzSetoid K)) : labelInv K (labelFun K y) = y := by
  refine Quotient.inductionOn y ?_
  intro p
  show Quotient.mk (nzSetoid K) (pointOf (K := K) (bc K p)) = Quotient.mk (nzSetoid K) p
  refine Quotient.sound (s := nzSetoid K) ?_
  change moveNZ K (pointOf (K := K) (bc K p)) p
  rw [moveNZ_iff_neRel_bc, bc_pointOf]
  exact neRel_refl K _

/-- ★★★★ 双非零轨道 ≃ 非零 `±` 类。 -/
noncomputable def doubleOrbitLabel (K : Type u) [Field K] [DecidableEq K] :
    Quotient (nzSetoid K) ≃ Quotient (neSetoid K) where
  toFun := labelFun K
  invFun := labelInv K
  left_inv := labelInv_labelFun
  right_inv := labelFun_labelInv

/-! ## 计数 -/

/-- ★★★★ `#双非零轨道 = #(K*/±)`。 -/
theorem doubleOrbitCard (K : Type u) [Field K] [DecidableEq K] :
    Nat.card (Quotient (nzSetoid K)) = Nat.card (Quotient (neSetoid K)) :=
  Nat.card_congr (doubleOrbitLabel K)

/-- ★★★★ 奇特征：`#双非零轨道 = (|K| − 1)/2`。 -/
theorem doubleOrbitCard_odd (K : Type u) [Field K] [DecidableEq K] [Fintype K]
    (h : (-1 : K) ≠ 1) :
    Nat.card (Quotient (nzSetoid K)) = (Fintype.card K - 1) / 2 := by
  rw [doubleOrbitCard K, neQuot_card_odd (K := K) h]

/-- ★★★★ 特征 2：`#双非零轨道 = |K| − 1`。 -/
theorem doubleOrbitCard_char_two (K : Type u) [Field K] [DecidableEq K] [Fintype K]
    (h : (-1 : K) = 1) :
    Nat.card (Quotient (nzSetoid K)) = Fintype.card K - 1 := by
  rw [doubleOrbitCard K, neQuot_card_char_two_sub (K := K) h]

/-- 双非零片与非零元素对同构。 -/
def nzPairEquivProd : nzPair K ≃ {x : K // x ≠ 0} × {x : K // x ≠ 0} where
  toFun p := (⟨p.1.1, p.2.1⟩, ⟨p.1.2, p.2.2⟩)
  invFun q := ⟨(q.1.1, q.2.1), q.1.2, q.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- 双非零片有限。 -/
instance nzPairFintype [Fintype K] : Fintype (nzPair K) :=
  Fintype.ofEquiv _ (nzPairEquivProd (K := K)).symm

/-- ★★★ `#双非零片 = (|K| − 1)²`。 -/
theorem nzPair_card [Fintype K] :
    Fintype.card (nzPair K) = (Fintype.card K - 1) ^ 2 := by
  rw [Fintype.card_congr (nzPairEquivProd (K := K)), Fintype.card_prod,
    card_neZero (K := K), sq]

/-- ★★★★ 轨道总数 = 3 + 双非零轨道数（四型记账，`3` 有归属）。 -/
theorem fullOrbitCard_via_double [Fintype K] :
    Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (nzSetoid K)) := by
  rw [fullOrbitCardClosed_nat (K := K), doubleOrbitCard K]

/-- 判决：`bc` 是双非零片的完全不变量，轨道商与 `±` 商同构，两特征下的计数并列。 -/
theorem double_orbit_label_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K),
      moveNZ K p q ↔ neRel K (bc K p) (bc K q)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K],
        Nat.card (Quotient (nzSetoid K)) = Nat.card (Quotient (neSetoid K))) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K], (-1 : K) ≠ 1 →
        Nat.card (Quotient (nzSetoid K)) = (Fintype.card K - 1) / 2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K], (-1 : K) = 1 →
        Nat.card (Quotient (nzSetoid K)) = Fintype.card K - 1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Fintype.card (nzPair K) = (Fintype.card K - 1) ^ 2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (nzSetoid K))) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p q
    exact moveNZ_iff_neRel_bc p q
  · intro K _ _
    exact doubleOrbitCard K
  · intro K _ _ _ h
    exact doubleOrbitCard_odd K h
  · intro K _ _ _ h
    exact doubleOrbitCard_char_two K h
  · intro K _ _ _
    exact nzPair_card (K := K)
  · intro K _ _ _
    exact fullOrbitCard_via_double (K := K)

end MUFPF.DoubleOrbitLabel
