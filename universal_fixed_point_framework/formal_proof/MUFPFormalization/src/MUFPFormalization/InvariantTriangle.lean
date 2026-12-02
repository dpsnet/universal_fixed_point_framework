/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §150 三条完全不变量同源：`gtag` / `orbitLabel` / `orbitSpaceSplit`

§130 给出全域完全不变量 `gtag : K × K → Fin 3 × Quotient (sqSetoid K)`（`moveK_iff_gtag`），
并把它降到轨道商上得 `orbitLabel`（单射）。§149 又给出 `orbitSpaceSplit : Quotient (ms K) ≃
Fin 3 ⊕ Quotient (nzSetoid K)`。于是同一个商上有三个「完全不变量」：两个 `Fin 3 × …` 形态，
一个 `Fin 3 ⊕ …` 形态。它们此前只是各自完备，没有一条定理说它们**划分相同**。

本模块做四件事：

1. 把 `orbitSpaceSplit` 的完备性写成 `K × K` 层的双向等价（`split_mk_iff`），
   再与 `moveK_iff_gtag` 拼成 `gtag_eq_iff_split_eq`：两个标签相等 ⟺ 两个分解值相等。
2. 把 `orbitLabel` 在代表点上的取值算出来（`orbitLabel_mk`，`rfl`），
   得商层的 `orbitLabel_eq_iff_split_eq`：两条不变量给出**同一个划分**。
3. 把「第一个分量分不开第一轴与双非零片」写成定理（`orbitLabel_axis_one_fst`、
   `orbitLabel_double_fst`、`label_fst_collision`），并指出真正分开它们的是
   `orbitSpaceSplit` 的 `inl/inr` 分支（`split_separates_axis_from_double`）。
4. 补上 `Fintype` 口径（`fintypeCard_split`、`fintypeCard_nz_eq_ne`），
   §149 与 §144 的基数等式从此有 `Fintype.card` 版本。

## 判决

- 三条不变量的信息量相同（`orbitLabel_eq_iff_split_eq`），差别只在**码**：
  `Fin 3 × Quotient sqSetoid` 把「零区三型 × ± 类」摊成矩形，`Fin 3 ⊕ Quotient nzSetoid`
  把它拆成「三个退化位 + 双非零片」。二者是同一个划分的两种写法。
- `Fin 3` 的第一分量对双非零片与第一轴**恒取 1**（`label_fst_collision`），
  这正是 §147.2 边界 ② 说的事，本批把它从文字变成定理。

## 诚实边界

1. 未构造 `Fin 3 × Quotient (sqSetoid K)` 与 `Fin 3 ⊕ Quotient (neSetoid K)` 之间的显式 `Equiv`
   （`tagToSum` 只在像上可逆，轴上与双非零片的第二分量类型不同）。
2. `label_fst_collision` 只说明第一分量不可分，未给「用第二分量可分」的定量刻画
   （那是 §133 `tagToSum` 的 `sq0` 判定，已由 `quotToSum_tag0/1/2` 覆盖）。
3. `Fintype` 实例化依赖 §119 的全局 `noncomputable instance`，故仍是 `noncomputable`，
   不能用于 `#eval` 计数。
-/

import MUFPFormalization.ThreePlusDouble
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.InvariantTriangle

universe u

open MUFPF.ZeroClassFieldGeneric MUFPF.FieldOrbitComplete MUFPF.GridTagCount
open MUFPF.OrbitImageDecomposition MUFPF.NonzeroParamSpace MUFPF.DoubleOrbitLabel
open MUFPF.ThreeAxisOrbits MUFPF.ThreePlusDouble

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 一、`orbitSpaceSplit` 的完备性 -/

/-- ★★★★ 分解值相等 ⟺ 代表点可移动。 -/
theorem split_mk_iff (K : Type u) [Field K] [DecidableEq K] (p q : K × K) :
    orbitSpaceSplit K (Quotient.mk (ms K) p) = orbitSpaceSplit K (Quotient.mk (ms K) q) ↔
      moveK p.1 p.2 q.1 q.2 := by
  constructor
  · intro h
    exact Quotient.exact ((orbitSpaceSplit K).injective h)
  · intro h
    exact congrArg (orbitSpaceSplit K) (Quotient.sound h)

/-- ★★★★ §130 的 `gtag` 与 §149 的分解给出同一个划分。 -/
theorem gtag_eq_iff_split_eq (K : Type u) [Field K] [DecidableEq K] (p q : K × K) :
    gtag K p = gtag K q ↔
      orbitSpaceSplit K (Quotient.mk (ms K) p) = orbitSpaceSplit K (Quotient.mk (ms K) q) := by
  rw [← moveK_iff_gtag K p.1 p.2 q.1 q.2, ← split_mk_iff K p q]

/-! ## 二、`orbitLabel` 在代表点上的取值 -/

/-- ★★★ `orbitLabel` 在 `⟦p⟧` 上就是 `gtag p`。 -/
theorem orbitLabel_mk (K : Type u) [Field K] [DecidableEq K] (p : K × K) :
    orbitLabel K (Quotient.mk (ms K) p) = gtag K p := rfl

/-- ★★★★ 商层：两条完全不变量给出同一个划分。 -/
theorem orbitLabel_eq_iff_split_eq (K : Type u) [Field K] [DecidableEq K]
    (a b : Quotient (ms K)) :
    orbitLabel K a = orbitLabel K b ↔ orbitSpaceSplit K a = orbitSpaceSplit K b :=
  ⟨fun h => congrArg (orbitSpaceSplit K) (orbitLabel_injective K h),
    fun h => congrArg (orbitLabel K) ((orbitSpaceSplit K).injective h)⟩

/-! ## 三、第一分量分不开「第一轴」与「双非零片」 -/

/-- ★★★ 三个轴位的标签第一分量就是位号。 -/
theorem orbitLabel_axisClass_fst (K : Type u) [Field K] [DecidableEq K] (i : Fin 3) :
    (orbitLabel K (axisClass K i)).1 = i := by
  fin_cases i
  · change (orbitLabel K (axisClass K (0 : Fin 3))).1 = (0 : Fin 3)
    rw [axisClass_zero, orbitLabel_mk, gtag_zero_zero]
    rfl
  · change (orbitLabel K (axisClass K (1 : Fin 3))).1 = (1 : Fin 3)
    rw [axisClass_one, orbitLabel_mk, gtag_one_zero]
    rfl
  · change (orbitLabel K (axisClass K (2 : Fin 3))).1 = (2 : Fin 3)
    rw [axisClass_two, orbitLabel_mk, gtag_zero_one]
    rfl

/-- ★★★ 双非零片的标签第一分量恒为 `1`（`ztag = 1` 覆盖第一轴与整片双非零）。 -/
theorem orbitLabel_double_fst (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    (orbitLabel K (Quotient.mk (ms K) (p.1.1, p.1.2))).1 = 1 := by
  rw [orbitLabel_mk, gtag_of_ne_fst K p.2.1]

/-- ★★★★ 第一分量的碰撞：第一轴与任一非线性轨道在 `Fin 3` 分量上不可分。 -/
theorem label_fst_collision (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    (orbitLabel K (axisClass K 1)).1 =
      (orbitLabel K (Quotient.mk (ms K) (p.1.1, p.1.2))).1 := by
  rw [orbitLabel_axisClass_fst, orbitLabel_double_fst]

/-- ★★★★ 真正分开它们的是分解的 `inl/inr` 分支，不是第一分量。 -/
theorem split_separates_axis_from_double (K : Type u) [Field K] [DecidableEq K]
    (p : nzPair K) :
    (∃ i : Fin 3, orbitSpaceSplit K (axisClass K 1) = Sum.inl i) ∧
      (∃ x, orbitSpaceSplit K (Quotient.mk (ms K) (p.1.1, p.1.2)) = Sum.inr x) ∧
      (∀ x, orbitSpaceSplit K (axisClass K 1) ≠ Sum.inr x) := by
  refine ⟨⟨1, orbitSpaceSplit_axis K 1⟩, orbitSpaceSplit_inr_of_double K p, ?_⟩
  intro x h
  rw [orbitSpaceSplit_axis K 1] at h
  exact Sum.inl_ne_inr h

/-! ## 四、`Fintype` 口径 -/

/-- ★★★★ 分解的 `Fintype.card` 版本。 -/
theorem fintypeCard_split (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    Fintype.card (Quotient (ms K)) = 3 + Fintype.card (Quotient (nzSetoid K)) := by
  rw [← Nat.card_eq_fintype_card, ← Nat.card_eq_fintype_card]
  exact orbit_card_via_split K

/-- ★★★★ `k` 的两个口径（双非零轨道商 / 乘积标签的 `±` 商）有相同的基数。 -/
theorem fintypeCard_nz_eq_ne (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    Fintype.card (Quotient (nzSetoid K)) = Fintype.card (Quotient (neSetoid K)) :=
  Fintype.card_congr (doubleOrbitLabel K)

/-- 判决：三条不变量同源，且第一分量的盲区由分解的分支补上。 -/
theorem invariant_triangle_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p q : K × K),
        orbitSpaceSplit K (Quotient.mk (ms K) p) = orbitSpaceSplit K (Quotient.mk (ms K) q) ↔
          moveK p.1 p.2 q.1 q.2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : K × K),
        gtag K p = gtag K q ↔
          orbitSpaceSplit K (Quotient.mk (ms K) p) = orbitSpaceSplit K (Quotient.mk (ms K) q)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (a b : Quotient (ms K)),
        orbitLabel K a = orbitLabel K b ↔ orbitSpaceSplit K a = orbitSpaceSplit K b) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (i : Fin 3),
        (orbitLabel K (axisClass K i)).1 = i) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K),
        (orbitLabel K (Quotient.mk (ms K) (p.1.1, p.1.2))).1 = 1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Fintype.card (Quotient (ms K)) = 3 + Fintype.card (Quotient (nzSetoid K))) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Fintype.card (Quotient (nzSetoid K)) = Fintype.card (Quotient (neSetoid K))) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p q
    exact split_mk_iff K p q
  · intro K _ _ p q
    exact gtag_eq_iff_split_eq K p q
  · intro K _ _ a b
    exact orbitLabel_eq_iff_split_eq K a b
  · intro K _ _ i
    exact orbitLabel_axisClass_fst K i
  · intro K _ _ p
    exact orbitLabel_double_fst K p
  · intro K _ _ _
    exact fintypeCard_split K
  · intro K _ _ _
    exact fintypeCard_nz_eq_ne K

end MUFPF.InvariantTriangle
