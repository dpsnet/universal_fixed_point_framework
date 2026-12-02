/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §156 点集四分做成真正的直和等价：`K × K ≃ ZeroPt ⊕ (FirstPt ⊕ (SecondPt ⊕ DoublePt))`

## 内容

1. 两半：`fstSplit : K × K ≃ ZeroHalf ⊕ NzHalf`（按第一坐标是否为零；`Equiv.sumCompl`）。
2. 四个嵌套子类型展平：`{q : ZeroHalf // q.1.2 = 0} ≃ ZeroPt`、
   `{q : ZeroHalf // q.1.2 ≠ 0} ≃ FirstPt`、`{q : NzHalf // q.1.2 = 0} ≃ SecondPt`、
   `{q : NzHalf // q.1.2 ≠ 0} ≃ DoublePt`。
3. 两个半片内部再二分：`zeroHalfSplit`、`nzHalfSplit`。
4. ★★★★ `supportSplitEquiv : K × K ≃ ZeroPt ⊕ (FirstPt ⊕ (SecondPt ⊕ DoublePt))`。
5. ★★★★ 四条求值律：零／第一轴／第二轴／双非零的代表点各落在唯一一支（显式、可计算，
   不经 `Classical.choice`）。
6. ★★★★ `support_card_via_equiv`：基数合计恒等式**经四条 `Equiv` 与直和走一遍**重推，
   不再借用 §155 的 `|K| = |Kˣ| + 1` 算术。
7. ★★★ `doublePtEquivNz : DoublePt ≃ nzPair`：§155 的 `Kˣ × Kˣ` 与 §144 的 `nzPair` 打通。

## 判决

§153 边界 3 的「显式四路直和等价」闭合：点集四分不只是「互斥穷尽 + 各块基数算术」，
而是真有一个不做选择的 `Equiv`；且该 `Equiv` 的基数合计与 §155 的算术路线给同一表达式，
两条路线互为独立校验。

## 诚实边界

1. 本批的 `Equiv` 走两级 `Equiv.sumCompl`（`if` 判定），可计算，但仍是 `if` 形式；
   未写成「坐标多项式」形式。
2. `support_card_via_equiv` 与 §155 `support_card_sum` 是两条独立路线，本批未把
   「两式逐项相等」写成定理（两者都是 `Nat` 上同一闭式，逐项相等即 `rfl` 级平凡）。
3. `doublePtEquivNz` 靠 `nzPair` 与 `DoublePt` 的定义体相同（`abbrev` vs `def` 的展开），
   不是内容性定理。
-/

import MUFPFormalization.SupportCardPartition
import MUFPFormalization.DoubleOrbitLabel
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.SupportSplitEquiv

universe u

open MUFPF.SupportCardPartition

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 两半：按第一坐标是否为零 -/

/-- 第一坐标为零的一半。 -/
abbrev ZeroHalf (K : Type u) [Field K] : Type u := {p : K × K // p.1 = 0}

/-- 第一坐标非零的一半。 -/
abbrev NzHalf (K : Type u) [Field K] : Type u := {p : K × K // p.1 ≠ 0}

/-- ★★★★ 按第一坐标是否为零二分：`K × K ≃ ZeroHalf ⊕ NzHalf`。 -/
def fstSplit : K × K ≃ ZeroHalf K ⊕ NzHalf K :=
  (Equiv.sumCompl (fun p : K × K => p.1 = 0)).symm

/-! ## 嵌套子类型展平 -/

/-- 展平：`{q : ZeroHalf // q.1.2 = 0} ≃ ZeroPt`。 -/
def subSubZero : {q : ZeroHalf K // q.1.2 = 0} ≃ ZeroPt K where
  toFun q := ⟨(q.1.1.1, q.1.1.2), q.1.2, q.2⟩
  invFun p := ⟨⟨p.1, p.2.1⟩, p.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- 展平：`{q : ZeroHalf // q.1.2 ≠ 0} ≃ FirstPt`。 -/
def subSubFirst : {q : ZeroHalf K // q.1.2 ≠ 0} ≃ FirstPt K where
  toFun q := ⟨(q.1.1.1, q.1.1.2), q.1.2, q.2⟩
  invFun p := ⟨⟨p.1, p.2.1⟩, p.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- 展平：`{q : NzHalf // q.1.2 = 0} ≃ SecondPt`。 -/
def subSubSecond : {q : NzHalf K // q.1.2 = 0} ≃ SecondPt K where
  toFun q := ⟨(q.1.1.1, q.1.1.2), q.1.2, q.2⟩
  invFun p := ⟨⟨p.1, p.2.1⟩, p.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-- 展平：`{q : NzHalf // q.1.2 ≠ 0} ≃ DoublePt`。 -/
def subSubDouble : {q : NzHalf K // q.1.2 ≠ 0} ≃ DoublePt K where
  toFun q := ⟨(q.1.1.1, q.1.1.2), q.1.2, q.2⟩
  invFun p := ⟨⟨p.1, p.2.1⟩, p.2.2⟩
  left_inv _ := rfl
  right_inv _ := rfl

/-! ## 两个半片内部再二分 -/

/-- ★★★★ 第一坐标为零这一半再按第二坐标二分：`ZeroHalf ≃ ZeroPt ⊕ FirstPt`。 -/
def zeroHalfSplit : ZeroHalf K ≃ ZeroPt K ⊕ FirstPt K :=
  ((Equiv.sumCompl (fun q : ZeroHalf K => q.1.2 = 0)).symm).trans
    (Equiv.sumCongr (subSubZero (K := K)) (subSubFirst (K := K)))

/-- ★★★★ 第一坐标非零这一半再按第二坐标二分：`NzHalf ≃ SecondPt ⊕ DoublePt`。 -/
def nzHalfSplit : NzHalf K ≃ SecondPt K ⊕ DoublePt K :=
  ((Equiv.sumCompl (fun q : NzHalf K => q.1.2 = 0)).symm).trans
    (Equiv.sumCongr (subSubSecond (K := K)) (subSubDouble (K := K)))

/-! ## 四路直和 -/

/-- 四分后的点集类型（右结合四路直和）。 -/
abbrev Part (K : Type u) [Field K] : Type u :=
  ZeroPt K ⊕ (FirstPt K ⊕ (SecondPt K ⊕ DoublePt K))

/-- ★★★★ 点集四分直和等价：`K × K ≃ ZeroPt ⊕ (FirstPt ⊕ (SecondPt ⊕ DoublePt))`。 -/
def supportSplitEquiv : K × K ≃ Part K :=
  (fstSplit (K := K)).trans
    ((Equiv.sumCongr (zeroHalfSplit (K := K)) (nzHalfSplit (K := K))).trans
      (Equiv.sumAssoc (ZeroPt K) (FirstPt K) (SecondPt K ⊕ DoublePt K)))

/-! ## 四条求值律（显式、可计算） -/

/-- ★★★★ 零点落在第一支。 -/
@[simp] theorem supportSplitEquiv_zero :
    supportSplitEquiv (K := K) (0, 0) = Sum.inl ⟨(0, 0), rfl, rfl⟩ := by
  simp [supportSplitEquiv, fstSplit, zeroHalfSplit, subSubZero, Equiv.sumCongr, Subtype.ext_iff]

/-- ★★★★ 第一轴非零点（`b = 0`）落在第二支。 -/
@[simp] theorem supportSplitEquiv_first (c : K) (hc : c ≠ 0) :
    supportSplitEquiv (K := K) (0, c) =
      Sum.inr (Sum.inl ⟨(0, c), rfl, hc⟩) := by
  simp [supportSplitEquiv, fstSplit, zeroHalfSplit, subSubZero, subSubFirst,
    Equiv.sumCongr, hc]

/-- ★★★★ 第二轴非零点（`c = 0`）落在第三支。 -/
@[simp] theorem supportSplitEquiv_second (b : K) (hb : b ≠ 0) :
    supportSplitEquiv (K := K) (b, 0) =
      Sum.inr (Sum.inr (Sum.inl ⟨(b, 0), hb, rfl⟩)) := by
  simp [supportSplitEquiv, fstSplit, nzHalfSplit, subSubSecond, Equiv.sumCongr, hb]

/-- ★★★★ 双非零点落在第四支。 -/
@[simp] theorem supportSplitEquiv_double (b c : K) (hb : b ≠ 0) (hc : c ≠ 0) :
    supportSplitEquiv (K := K) (b, c) =
      Sum.inr (Sum.inr (Sum.inr ⟨(b, c), hb, hc⟩)) := by
  simp [supportSplitEquiv, fstSplit, nzHalfSplit, subSubDouble, Equiv.sumCongr, hb, hc]

/-! ## 基数合计经直和重推 -/

/-- ★★★★ 基数合计（经四条 `Equiv` 与直和，不用 `|K| = |Kˣ| + 1` 算术）。 -/
theorem support_card_via_equiv :
    Fintype.card (K × K) =
      1 + Fintype.card Kˣ + Fintype.card Kˣ + Fintype.card Kˣ * Fintype.card Kˣ := by
  have h := Fintype.card_congr (supportSplitEquiv (K := K))
  rw [Fintype.card_sum, Fintype.card_sum, Fintype.card_sum] at h
  rw [card_zero_part, card_first_part, card_second_part, card_double_part] at h
  rw [h]
  ring

/-- ★★★ 四块基数之和等于 `|K × K|`（直和口径）。 -/
theorem sum_parts_eq_card :
    Fintype.card (ZeroPt K) + (Fintype.card (FirstPt K) +
        (Fintype.card (SecondPt K) + Fintype.card (DoublePt K))) =
      Fintype.card (K × K) := by
  rw [Fintype.card_congr (supportSplitEquiv (K := K))]
  rw [Fintype.card_sum, Fintype.card_sum, Fintype.card_sum]

/-! ## 与 §144 `nzPair` 打通 -/

/-- ★★★ 双非零片与 §144 的 `nzPair` 同型（定义体相同）。 -/
def doublePtEquivNz : DoublePt K ≃ MUFPF.DoubleOrbitLabel.nzPair K :=
  Equiv.refl _

/-- ★★★ 双非零片基数与 `nzPair` 基数相等。 -/
theorem card_double_part_nzPair :
    Fintype.card (DoublePt K) = Fintype.card (MUFPF.DoubleOrbitLabel.nzPair K) :=
  Fintype.card_congr (doublePtEquivNz (K := K))

/-! ## 判决 -/

/-- 判决合取：存在四分直和等价 ∧ 基数合计（直和口径）∧ 四块之和 = `|K × K|` ∧
双非零片与 `nzPair` 同基数。 -/
theorem support_split_verdict :
    Nonempty (K × K ≃ Part K) ∧
      (Fintype.card (K × K) =
        1 + Fintype.card Kˣ + Fintype.card Kˣ + Fintype.card Kˣ * Fintype.card Kˣ) ∧
      (Fintype.card (ZeroPt K) + (Fintype.card (FirstPt K) +
          (Fintype.card (SecondPt K) + Fintype.card (DoublePt K))) =
        Fintype.card (K × K)) ∧
      (Fintype.card (DoublePt K) = Fintype.card (MUFPF.DoubleOrbitLabel.nzPair K)) :=
  ⟨⟨supportSplitEquiv⟩, support_card_via_equiv, sum_parts_eq_card, card_double_part_nzPair⟩

end MUFPF.SupportSplitEquiv
