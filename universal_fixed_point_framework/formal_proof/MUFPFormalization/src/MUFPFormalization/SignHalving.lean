/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §143 `±` 商计数的闭式：`2·#(K*/±) = |K| − 1`（奇特征）

## 内容

1. `negUnit`：`K*` 上的取负，`negUnit_involutive`、`negUnit_injective`、`neClass_negUnit`。
2. ★★★★ `neQuotProdEquiv (h : (−1:K) ≠ 1) : K* ≃ Quotient (neSetoid K) × Bool`
   ——`±` 类恰有两点，故商是可数的一半（符号位用 `Bool`，避免 `Fin 2` 的项归一问题）。
3. ★★★★ `two_mul_neQuot_card`：`2 · #(K*/±) = |K| − 1`。
4. ★★★★ `neQuot_card_odd : #(K*/±) = (|K| − 1)/2`；`sqQuot_card_odd : #(K/±) = (|K| + 1)/2`；
   ★★★★ `fullOrbitCardClosed_odd : #轨道 = 3 + (|K| − 1)/2`。
5. 特征 2 对应式 `neQuot_card_char_two_sub : #(K*/±) = |K| − 1` 与
   `fullOrbitCardClosed_char_two : #轨道 = 3 + (|K| − 1)`。
6. 判决 `sign_halving_verdict`：两种特征下 `#(K*/±)` 分别是 `(|K|−1)/2` 与 `|K|−1`，
   而 `#轨道 = 3 + #(K*/±)` 对二者同一。

## 判决

1. **`±` 商的大小是可数的**：`K* ≃ Quotient (neSetoid K) × Bool` 是显式等价（`Quotient.out` 选代表、
   两支取 `x` 与 `−x`），因此 `#(K*/±)` 不是"估计"而是恰为 `|K*|/2`。
2. **等价必须用 `(−1:K) ≠ 1`**：特征 2 下 `x = −x`，两支重合，等价退化（此时 `#(K*/±) = |K|`，见 §141）。
3. **轨道闭式在两种特征下同形**：`3 + #(K*/±)`——`#(K*/±)` 按特征取 `(|K|−1)/2` 或 `|K|−1`。

## 诚实边界

1. `neQuotProdEquiv` 依赖 `Classical.choice`（`Quotient.out`），非可计算。
2. 奇特征分支要求 `[Fintype K] [DecidableEq K]`；无限域下 `±` 商与 `K*` 同为无限，闭式无意义。
3. `#(K/±) = (|K|+1)/2` 是由 `#(K*/±) + 1` 转写而来（零点单独成类），未独立计数。
4. 商类型一律用 `Nat.card`（`Fintype (Quotient s)` 的实例项跨模块不可靠地语法匹配），
   只在 `K`、`Kˣ` 上用 `Fintype.card`。
-/

import MUFPFormalization.NonzeroParamSpace
import MUFPFormalization.CharTwoCollapse
import MUFPFormalization.ScalarAxisSplit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.SignHalving

universe u

open MUFPF.NonzeroParamSpace MUFPF.FieldOrbitComplete MUFPF.ScalarAxisSplit
open MUFPF.CharTwoCollapse

variable {K : Type u} [Field K]

/-! ## `K*` 上的取负 -/

/-- `K*` 上的取负。 -/
def negUnit (a : {x : K // x ≠ 0}) : {x : K // x ≠ 0} :=
  ⟨-(a : K), neg_ne_zero.mpr a.2⟩

/-- `negUnit` 的取值。 -/
theorem negUnit_val (a : {x : K // x ≠ 0}) : ((negUnit a : {x : K // x ≠ 0}) : K) = -(a : K) :=
  rfl

/-- 取负是二次恒等。 -/
theorem negUnit_involutive (a : {x : K // x ≠ 0}) : negUnit (negUnit a) = a :=
  Subtype.ext (by rw [negUnit_val, negUnit_val, neg_neg])

/-- 取负在 `K*` 上单射。 -/
theorem negUnit_injective : Function.Injective (negUnit (K := K)) := by
  intro a b h
  have h' : (a : K) = (b : K) := by
    have := congrArg (fun z : {x : K // x ≠ 0} => (z : K)) h
    rw [negUnit_val, negUnit_val] at this
    exact neg_inj.mp this
  exact Subtype.ext h'

/-- `negUnit` 不改变 `±` 类。 -/
theorem neClass_negUnit (a : {x : K // x ≠ 0}) : neClass K (negUnit a) = neClass K a := by
  rw [neClass_eq_iff]
  exact Or.inr (negUnit_val a)

/-- `Quotient.out` 与原点差一个符号。 -/
theorem out_eq_or_eq_neg (x : {x : K // x ≠ 0}) :
    (x : K) = ((Quotient.out (neClass K x) : {x : K // x ≠ 0}) : K) ∨
      (x : K) = -((Quotient.out (neClass K x) : {x : K // x ≠ 0}) : K) := by
  have hcl : neClass K (Quotient.out (neClass K x)) = neClass K x := Quotient.out_eq _
  have hrel := (neClass_eq_iff K _ x).mp hcl
  rcases hrel with h | h
  · exact Or.inl h.symm
  · exact Or.inr (by rw [h, neg_neg])

/-! ## 商 ≃ `K*` 的一半 -/

/-- 把「类 + 符号位」还原成 `K*` 元素。 -/
noncomputable def pairToK (z : Quotient (neSetoid K) × Bool) : {x : K // x ≠ 0} :=
  bif z.2 then negUnit (Quotient.out z.1) else Quotient.out z.1

/-- 非符号位的取值。 -/
theorem pairToK_false (q : Quotient (neSetoid K)) :
    pairToK (K := K) (q, false) = Quotient.out q :=
  rfl

/-- 符号位的取值。 -/
theorem pairToK_true (q : Quotient (neSetoid K)) :
    pairToK (K := K) (q, true) = negUnit (Quotient.out q) :=
  rfl

/-- 奇特征下 `2 ≠ 0`。 -/
theorem two_ne_zero_of (h : (-1 : K) ≠ 1) : (2 : K) ≠ 0 := fun h2 =>
  h ((neg_one_eq_one_iff_two_eq_zero (K := K)).mpr h2)

/-- 两个商的元素相等，若其代表的 `±` 类相等。 -/
theorem class_out_eq_iff {q q' : Quotient (neSetoid K)}
    (hc : neClass K (Quotient.out q) = neClass K (Quotient.out q')) : q = q' := by
  have hc' : Quotient.mk (neSetoid K) (Quotient.out q) = Quotient.mk (neSetoid K) (Quotient.out q') :=
    hc
  rwa [Quotient.out_eq, Quotient.out_eq] at hc'

/-- 「一正一负」两支不可能同时命中：`x = −x` 在奇特征下不可能。 -/
theorem neg_pair_absurd (h : (-1 : K) ≠ 1) (q q' : Quotient (neSetoid K))
    (hK : ((Quotient.out q : {x : K // x ≠ 0}) : K) = -((Quotient.out q' : {x : K // x ≠ 0}) : K)) :
    False := by
  have hq : q = q' := class_out_eq_iff (by rw [neClass_eq_iff]; exact Or.inr hK)
  rw [hq] at hK
  have hxne : ((Quotient.out q' : {x : K // x ≠ 0}) : K) ≠ 0 := (Quotient.out q').2
  have h2x : (2 : K) * ((Quotient.out q' : {x : K // x ≠ 0}) : K) = 0 := by
    rw [two_mul]
    nth_rewrite 1 [hK]
    exact neg_add_cancel _
  rcases mul_eq_zero.mp h2x with h2 | hx
  · exact two_ne_zero_of h h2
  · exact hxne hx

/-- ★★★ `pairToK` 在奇特征下单射。 -/
theorem pairToK_injective (h : (-1 : K) ≠ 1) : Function.Injective (pairToK (K := K)) := by
  rintro ⟨q, b⟩ ⟨q', b'⟩ hEq
  cases b <;> cases b'
  · rw [pairToK_false, pairToK_false] at hEq
    have hq : q = q' :=
      class_out_eq_iff (by rw [neClass_eq_iff]; exact Or.inl (congrArg (fun z : {x : K // x ≠ 0} => (z : K)) hEq))
    rw [hq]
  · rw [pairToK_false, pairToK_true] at hEq
    have hK : ((Quotient.out q : {x : K // x ≠ 0}) : K) =
        -((Quotient.out q' : {x : K // x ≠ 0}) : K) := by
      have h1 := congrArg (fun z : {x : K // x ≠ 0} => (z : K)) hEq
      rwa [negUnit_val] at h1
    exact absurd hEq (fun _ => neg_pair_absurd h q q' hK)
  · rw [pairToK_true, pairToK_false] at hEq
    have hK : ((Quotient.out q' : {x : K // x ≠ 0}) : K) =
        -((Quotient.out q : {x : K // x ≠ 0}) : K) := by
      have h1 := congrArg (fun z : {x : K // x ≠ 0} => (z : K)) hEq
      rw [negUnit_val] at h1
      exact h1.symm
    exact absurd hEq (fun _ => neg_pair_absurd h q' q hK)
  · rw [pairToK_true, pairToK_true] at hEq
    have h' : ((Quotient.out q : {x : K // x ≠ 0}) : K) =
        ((Quotient.out q' : {x : K // x ≠ 0}) : K) := by
      have h1 := congrArg (fun z : {x : K // x ≠ 0} => (z : K)) hEq
      rw [negUnit_val, negUnit_val] at h1
      exact neg_inj.mp h1
    have hq : q = q' := class_out_eq_iff (by rw [neClass_eq_iff]; exact Or.inl h')
    rw [hq]

/-- ★★★ `pairToK` 满射。 -/
theorem pairToK_surjective : Function.Surjective (pairToK (K := K)) := by
  intro x
  rcases out_eq_or_eq_neg x with hx | hx
  · exact ⟨(neClass K x, false), by rw [pairToK_false]; exact Subtype.ext hx.symm⟩
  · exact ⟨(neClass K x, true),
      Subtype.ext (by rw [pairToK_true, negUnit_val]; exact hx.symm)⟩

/-- ★★★★ `±` 商与 `K*` 的一半：`K* ≃ Quotient (neSetoid K) × Bool`（奇特征）。 -/
noncomputable def neQuotProdEquiv (h : (-1 : K) ≠ 1) :
    {x : K // x ≠ 0} ≃ Quotient (neSetoid K) × Bool :=
  (Equiv.ofBijective (pairToK (K := K)) ⟨pairToK_injective h, pairToK_surjective⟩).symm

/-! ## 计数闭式 -/

/-- `|K*| = |K| − 1`。 -/
theorem card_neZero [Fintype K] [DecidableEq K] :
    Fintype.card {x : K // x ≠ 0} = Fintype.card K - 1 := by
  rw [Fintype.card_subtype_compl (fun x : K => x = 0), Fintype.card_subtype_eq]

/-- `|Kˣ| = |K| − 1`。 -/
theorem card_units_eq [Fintype K] [DecidableEq K] :
    Fintype.card Kˣ = Fintype.card K - 1 :=
  (Fintype.card_congr (neZeroEquivUnits (K := K))).symm.trans (card_neZero (K := K))

/-- ★★★★ `2 · #(K*/±) = |K| − 1`（奇特征）。 -/
theorem two_mul_neQuot_card [Fintype K] [DecidableEq K] (h : (-1 : K) ≠ 1) :
    2 * Nat.card (Quotient (neSetoid K)) = Fintype.card K - 1 := by
  have h1 : Nat.card {x : K // x ≠ 0} = Nat.card (Quotient (neSetoid K)) * 2 := by
    rw [Nat.card_congr (neQuotProdEquiv (K := K) h), Nat.card_prod,
      Nat.card_eq_fintype_card (α := Bool), Fintype.card_bool]
  have h2 : Nat.card {x : K // x ≠ 0} = Fintype.card K - 1 := by
    rw [Nat.card_eq_fintype_card (α := {x : K // x ≠ 0}), card_neZero (K := K)]
  omega

/-- ★★★★ 奇特征下 `#(K*/±) = (|K| − 1)/2`。 -/
theorem neQuot_card_odd [Fintype K] [DecidableEq K] (h : (-1 : K) ≠ 1) :
    Nat.card (Quotient (neSetoid K)) = (Fintype.card K - 1) / 2 := by
  have h1 := two_mul_neQuot_card (K := K) h
  omega

/-- `#轨道 = 3 + #(K*/±)`（不依赖特征）。 -/
theorem fullOrbitCardClosed_nat [Fintype K] [DecidableEq K] :
    Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (neSetoid K)) := by
  rw [Nat.card_congr (orbit_space_equiv_three_plus_ne (K := K)), Nat.card_sum, Nat.card_fin]

/-- ★★★★ 奇特征下 `#(K/±) = (|K| + 1)/2`。 -/
theorem sqQuot_card_odd [Fintype K] [DecidableEq K] (h : (-1 : K) ≠ 1) :
    Nat.card (Quotient (sqSetoid K)) = (Fintype.card K + 1) / 2 := by
  have hK : 0 < Fintype.card K := Fintype.card_pos_iff.mpr ⟨0⟩
  have h1 : Nat.card (Quotient (sqSetoid K)) = Nat.card (Quotient (neSetoid K)) + 1 := by
    rw [Nat.card_congr (sqOptionEquiv (K := K)),
      Nat.card_eq_fintype_card (α := Option (Quotient (neSetoid K))), Fintype.card_option,
      Nat.card_eq_fintype_card (α := Quotient (neSetoid K))]
  have h2 : 2 * Nat.card (Quotient (neSetoid K)) = Fintype.card K - 1 :=
    two_mul_neQuot_card (K := K) h
  have h3 : 2 * Nat.card (Quotient (sqSetoid K)) = Fintype.card K + 1 := by omega
  omega

/-- ★★★★ 奇特征全空间轨道闭式：`#轨道 = 3 + (|K| − 1)/2`。 -/
theorem fullOrbitCardClosed_odd [Fintype K] [DecidableEq K] (h : (-1 : K) ≠ 1) :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2 := by
  rw [fullOrbitCardClosed_nat (K := K), neQuot_card_odd (K := K) h]

/-! ## 特征 2 的对应式 -/

/-- ★★★★ 特征 2 下 `#(K*/±) = |K| − 1`。 -/
theorem neQuot_card_char_two_sub [Fintype K] [DecidableEq K] (h : (-1 : K) = 1) :
    Nat.card (Quotient (neSetoid K)) = Fintype.card K - 1 := by
  rw [neQuot_card_nat (K := K) h, Nat.card_eq_fintype_card (α := Kˣ), card_units_eq (K := K)]

/-- ★★★★ 特征 2 全空间轨道闭式：`#轨道 = 3 + (|K| − 1)`。 -/
theorem fullOrbitCardClosed_char_two [Fintype K] [DecidableEq K] (h : (-1 : K) = 1) :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) := by
  rw [fullOrbitCardClosed_nat (K := K), neQuot_card_char_two_sub (K := K) h]

/-- 判决：奇特征 `2·#(K*/±) = |K| − 1`，特征 2 `#(K*/±) = |K| − 1`，
且两种情形下轨道闭式同为 `3 + #(K*/±)`。 -/
theorem sign_halving_verdict :
    (∀ (K : Type u) [Field K] [Fintype K] [DecidableEq K], (-1 : K) ≠ 1 →
      2 * Nat.card (Quotient (neSetoid K)) = Fintype.card K - 1) ∧
      (∀ (K : Type u) [Field K] [Fintype K] [DecidableEq K], (-1 : K) = 1 →
        Nat.card (Quotient (neSetoid K)) = Fintype.card K - 1) ∧
      (∀ (K : Type u) [Field K] [Fintype K] [DecidableEq K], (-1 : K) ≠ 1 →
        Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2) ∧
      (∀ (K : Type u) [Field K] [Fintype K] [DecidableEq K], (-1 : K) = 1 →
        Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1)) ∧
      (∀ (K : Type u) [Field K] [Fintype K] [DecidableEq K], (-1 : K) ≠ 1 →
        Nat.card (Quotient (sqSetoid K)) = (Fintype.card K + 1) / 2) := by
  exact ⟨fun K _ _ _ h => two_mul_neQuot_card h,
    fun K _ _ _ h => neQuot_card_char_two_sub h,
    fun K _ _ _ h => fullOrbitCardClosed_odd h,
    fun K _ _ _ h => fullOrbitCardClosed_char_two h,
    fun K _ _ _ h => sqQuot_card_odd h⟩

end MUFPF.SignHalving
