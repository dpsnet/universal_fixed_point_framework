/-
  §138 标量轴分解与全空间闭式：`K/± ≃ K*/± ⊔ {0}`、`#轨道 = 3 + #(K*/±)`（第 189 批）

## 问题

§137 把轨道空间读成「命中退化点 ⊔ 命中非零 `±` 类」，§136 又把「两片取满」做成充要式。
剩下两处开口一直挂着：

1. §136.7-2／§137.7-1：全空间闭式 `#(Quotient (ms K)) = 3 + #(K*/±)`——这是「全域口径」的最终数字，
   此前只有 GF(p) 的数值影子（§134 表、§137 数值 A5 列）；
2. 标量轴 `K/±` 自身的形状：`bc` 的 `±` 类集合里，「零类」与「非零 `±` 类」是什么关系？
   §131 的 `tagSet_card_three = 3 + #(bcClassSet \ {sq0})` 与 §134 的 `nonzeroParamEquiv`
   都默认 `sq0` 只是 `Quotient (sqSetoid K)` 里的一个点、其余点与 `K*/±` 一一对应，但这一步从未写成同构。

本批把两处一起收掉：先证**标量轴分解**

    Quotient (sqSetoid K) ≃ Option (Quotient (neSetoid K))

（零类 ↦ `none`，非零类 ↦ `some`），再把它与 §134 的 `orbit_space_equiv_three_plus_ne` 相乘，
得全空间闭式的机检版本。这条 Option 分解是 §128／§131／§134 三条计数式的共同桥
（「`K/±` 的点数 = `K*/±` 的点数 + 1」），只是此前一直被当作显然。

## 做法

1. **`sqToOption`**：`Quotient.liftOn q (fun x => if h : x = 0 then none else some (neClass K ⟨x, h⟩))`，
   良定义性靠 `sqRel` 的二分：`a = b` 时 `rfl`；`a = -b` 时先换成 `b = -a`，
   再按 `a = 0` 分两支（`-a = 0` 与之等价），非零支用 `neClass_eq_iff` + `Or.inr`（`a = -(-a)`）。
2. **`optionToSq`**：`o.elim (sq0 K) (Quotient.map (fun x : {x // x ≠ 0} => (x : K)) _)`——
   `neRel` 与 `sqRel` 的载体陈述**是同一句话**（`↑a = ↑b ∨ ↑a = -↑b`），故良定义性是 `fun _ _ h => h`。
3. **两条互逆**（`Quotient.ind` / `Option` 分情况 + `Quotient.ind`）：
   `optionToSq_sqToOption`、`sqToOption_optionToSq`，合起来 ★★★★ `sqOptionEquiv`。
4. **基数**：`sqQuot_card`（`Fintype.card_congr` + `Fintype.card_option`）；
   ★★★★ `fullOrbitCardClosed`（`Fintype.card_congr (orbit_space_equiv_three_plus_ne K)` + `card_sum` + `card_fin`）；
   ★★★ `fullOrbitCard_ge_four`（`neClassNonempty` + `card_pos_iff` + `omega`）。

## 结果

1. ★★★★ `sqOptionEquiv : Quotient (sqSetoid K) ≃ Option (Quotient (neSetoid K))`。
2. ★★★ `sqQuot_card : #(K/±) = #(K*/±) + 1`。
3. ★★★★ `fullOrbitCardClosed : #轨道 = 3 + #(K*/±)`（`[Fintype K]` 下，`K` 任意域）。
4. ★★★ `fullOrbitCard_ge_four : 4 ≤ #轨道`。
5. `scalar_axis_split_verdict`：三合取判决。

## 判决

1. **全空间闭式从「数值影子」升为定理**：`#轨道 = 3 + #(K*/±)` 对任意有限域成立，
   §134 的 GF(p) 表（`p = 2,3,5,7,11,13,17,19,23` → `4,4,5,6,8,9,11,12,14`）只是它的实例。
   结合 §136 的 `neClassNonempty`，`1 ≠ 0 ⟹ K*/± ≠ ∅ ⟹ #轨道 ≥ 4`，GF(2) 达界。
2. **标量轴分解是「3 + k」里 `k` 的干净定义**：`k = #(K*/±)` 而不是 `#(K/±)`，差的那一个点正是 `sq0`；
   Option 分解把「差一个点」变成结构（`none` 是零类，`some` 是非零类），不再是记账。
3. **两条 `±` 商的关系至此清楚**：`sqSetoid` 是「含零」的 `±` 商，`neSetoid` 是「去零」的 `±` 商；
   前者的点 = 后者的点 + 1 点（`sqQuot_card`）。§131 的 `tagSet_card_three`（`3 + #(bcClassSet \ {sq0})`）
   与 §133 的直和（`Fin 3 ⊕ {q // q ≠ sq0}`）都只是这条分解的两种写法。
4. **诚实边界**：`#(K*/±)` 本身没有闭式（域依赖；GF(p) 时 `(p−1)/2`，`p = 2` 时 `1`），
   本批只把它作为自由参数保留；`MulAction`／轨道-稳定子仍未形式化；Fintype 实例是 `local`（不污染全库）；
   `[DecidableEq K]` 仍是多数陈述的前提（来自 `ms`／`sqClass` 的定义面）。
-/

import MUFPFormalization.ReadableOrbitSplit
import Mathlib.Tactic
import Mathlib.Data.Fintype.Option

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.ScalarAxisSplit

open MUFPF.FieldOrbitComplete
open MUFPF.GridTagCount
open MUFPF.NonzeroParamSpace
open MUFPF.OrbitImageDecomposition
open MUFPF.SubsetOrbitFull

universe u

/-! ## Fintype：`Quotient` 侧（`local`，不污染全库） -/

/-- `K/±` 在 `[Fintype K]` 下有限。 -/
noncomputable local instance instFintypeSqQuot (K : Type u) [Field K] [Fintype K] :
    Fintype (Quotient (sqSetoid K)) :=
  @Quotient.fintype K inferInstance (sqSetoid K) (Classical.decRel _)

/-- `K*/±` 在 `[Fintype K]` 下有限（子类型需 `DecidablePred`，故带 `[DecidableEq K]`）。 -/
noncomputable local instance instFintypeNeQuot (K : Type u) [Field K] [DecidableEq K]
    [Fintype K] : Fintype (Quotient (neSetoid K)) :=
  @Quotient.fintype {x : K // x ≠ 0} inferInstance (neSetoid K) (Classical.decRel _)

/-- 轨道商 `Quotient (ms K)` 在 `[Fintype K]` 下有限。 -/
noncomputable local instance instFintypeMsQuot (K : Type u) [Field K] [DecidableEq K]
    [Fintype K] : Fintype (Quotient (ms K)) :=
  @Quotient.fintype (K × K) inferInstance (ms K) (Classical.decRel _)

/-! ## 标量轴：`K/± → Option (K*/±)` -/

/-- 零类 ↦ `none`，非零类 ↦ `some`（`±` 类）。 -/
noncomputable def sqToOption (K : Type u) [Field K] [DecidableEq K]
    (q : Quotient (sqSetoid K)) : Option (Quotient (neSetoid K)) :=
  Quotient.liftOn q (fun x => if h : x = 0 then none else some (neClass K ⟨x, h⟩)) (by
    intro a b hab
    rcases hab with h | h
    · rw [h]
    · have hb : b = -a := by rw [h, neg_neg]
      rw [hb]
      by_cases ha : a = 0
      · have hna : -a = 0 := by rw [ha, neg_zero]
        rw [dite_eq_left ha, dite_eq_left hna]
      · have hna : -a ≠ 0 := by rwa [neg_ne_zero]
        rw [dite_eq_right ha, dite_eq_right hna]
        congr 1
        exact (neClass_eq_iff K ⟨a, ha⟩ ⟨-a, hna⟩).mpr (Or.inr (by simp)))

/-- `Option (K*/±) → K/±`：`none` ↦ 零类，`some` ↦ 非零类。 -/
noncomputable def optionToSq (K : Type u) [Field K] (o : Option (Quotient (neSetoid K))) :
    Quotient (sqSetoid K) :=
  o.elim (sq0 K)
    (fun v => Quotient.map (fun x : {x : K // x ≠ 0} => (x : K)) (fun _ _ h => h) v)

/-- 零类送到 `none`。 -/
theorem sqToOption_zero (K : Type u) [Field K] [DecidableEq K] :
    sqToOption K (Quotient.mk (sqSetoid K) (0 : K)) = none := by
  simp [sqToOption]

/-- 非零类送到对应的 `some`。 -/
theorem sqToOption_nonzero (K : Type u) [Field K] [DecidableEq K] (x : K) (hx : x ≠ 0) :
    sqToOption K (Quotient.mk (sqSetoid K) x) = some (neClass K ⟨x, hx⟩) := by
  simp [sqToOption, hx]

/-- `none` 送回零类。 -/
theorem optionToSq_none (K : Type u) [Field K] :
    optionToSq K none = Quotient.mk (sqSetoid K) (0 : K) := rfl

/-- `some` 送到对应的非零 `±` 类（`Quotient.mk` 写法；`rw` 需与目标里的语法形状一致）。 -/
theorem optionToSq_mk (K : Type u) [Field K] (a : {x : K // x ≠ 0}) :
    optionToSq K (some (Quotient.mk (neSetoid K) a)) = Quotient.mk (sqSetoid K) (a : K) :=
  rfl

/-- `some` 送到对应的非零 `±` 类（`neClass` 写法）。 -/
theorem optionToSq_class (K : Type u) [Field K] (a : {x : K // x ≠ 0}) :
    optionToSq K (some (neClass K a)) = Quotient.mk (sqSetoid K) (a : K) :=
  rfl

/-- 左逆：`optionToSq ∘ sqToOption = id`。 -/
theorem optionToSq_sqToOption (K : Type u) [Field K] [DecidableEq K]
    (q : Quotient (sqSetoid K)) : optionToSq K (sqToOption K q) = q := by
  induction q using Quotient.ind with
  | _ x =>
    by_cases hx : x = 0
    · subst hx
      rw [sqToOption_zero, optionToSq_none]
    · rw [sqToOption_nonzero K x hx, optionToSq_class K ⟨x, hx⟩]

/-- 右逆：`sqToOption ∘ optionToSq = id`。 -/
theorem sqToOption_optionToSq (K : Type u) [Field K] [DecidableEq K]
    (o : Option (Quotient (neSetoid K))) : sqToOption K (optionToSq K o) = o := by
  cases o with
  | none => rw [optionToSq_none, sqToOption_zero]
  | some v =>
    induction v using Quotient.ind with
    | _ a =>
      rw [optionToSq_mk K a, sqToOption_nonzero K (a : K) a.2]
      rfl

/-- ★★★★ 标量轴分解：`K/± ≃ K*/± ⊔ {0}`。 -/
noncomputable def sqOptionEquiv (K : Type u) [Field K] [DecidableEq K] :
    Quotient (sqSetoid K) ≃ Option (Quotient (neSetoid K)) where
  toFun := sqToOption K
  invFun := optionToSq K
  left_inv := optionToSq_sqToOption K
  right_inv := sqToOption_optionToSq K

/-! ## 基数：标量轴与全空间 -/

/-- ★★★ `#(K/±) = #(K*/±) + 1`。 -/
theorem sqQuot_card (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    Fintype.card (Quotient (sqSetoid K)) = Fintype.card (Quotient (neSetoid K)) + 1 := by
  classical
  rw [Fintype.card_congr (sqOptionEquiv K), Fintype.card_option]

/-- ★★★★ 全空间闭式：`#轨道 = 3 + #(K*/±)`。 -/
theorem fullOrbitCardClosed (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    Fintype.card (Quotient (ms K)) = 3 + Fintype.card (Quotient (neSetoid K)) := by
  classical
  rw [Fintype.card_congr (orbit_space_equiv_three_plus_ne K), Fintype.card_sum,
    Fintype.card_fin]

/-- ★★★ 全空间轨道数至少 4（`1 ≠ 0` ⟹ `K*/± ≠ ∅`；GF(2) 达界）。 -/
theorem fullOrbitCard_ge_four (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    4 ≤ Fintype.card (Quotient (ms K)) := by
  classical
  rw [fullOrbitCardClosed K]
  have h : 0 < Fintype.card (Quotient (neSetoid K)) :=
    Fintype.card_pos_iff.mpr (neClassNonempty K)
  omega

/-- 判决合取。 -/
theorem scalar_axis_split_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K],
        Nonempty (Quotient (sqSetoid K) ≃ Option (Quotient (neSetoid K))))
    ∧ (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Fintype.card (Quotient (sqSetoid K)) = Fintype.card (Quotient (neSetoid K)) + 1)
    ∧ (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        4 ≤ Fintype.card (Quotient (ms K))) :=
  ⟨fun K => ⟨sqOptionEquiv K⟩, fun K => sqQuot_card K, fun K => fullOrbitCard_ge_four K⟩

end MUFPF.ScalarAxisSplit
