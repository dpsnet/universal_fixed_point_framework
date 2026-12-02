/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §151 标签像的精确形状：两退化点 + 一条非零竖线；单分量不可分离

## 内容

1. 三条轴标签的第二分量：`label_zero_snd`／`label_two_snd` 皆为零类。
2. ★★★★ `snd_not_injective`：第二分量单独**不是**单射（零点与第二轴共用同一个第二分量）。
3. `one_zero_ne_one_one`：`⟦(1,0)⟧ ≠ ⟦(1,1)⟧`（同第一分量、不同轨）。
4. ★★★★ `fst_not_injective`：第一分量单独**不是**单射。
5. ★★★★ `mem_range_orbitLabel`：`(i, x)` 落在像里 ⟺ `(i,x) = (0,0类)` 或 `(i,x) = (2,0类)` 或 `i = 1`。
6. `range_orbitLabel_eq`：像 = 两个退化点 ∪ `{1} × 全空间`。
7. ★★★★ `rangeOrbitLabelEquiv`：像与 `Fin 3 ⊕ K*/±` 的显式等价（把 §149／§150 的分解搬到像上）。
8. ★★★★ `rangeOrbitLabel_card`／`orbit_card_eq_range_card`：像的基数 = 轨道数 = `3 + k`。

## 判决

1. **完全不变量的像不是坐标矩形**：第二分量在 `tag = 0` 与 `tag = 2` 上被钉死为零类
   （因为 `bc = b·c` 在两条轴上恒为零），只有 `tag = 1` 那条竖线承载全部 `±` 类。
   故 §150 挂账的「第二分量可分」问题是否定的：**第二分量只在 `tag = 1` 上可分**。
2. **两个分量单独都不分离**，只有合起来才分离（`orbitLabel_injective`）。这正是「不可分解的完全不变量」的
   精确含义：它不是两个更粗不变量的笛卡尔积。
3. **像的基数仍是 `3 + k`**：像分成 `2 + (1 + k)`——两个退化点、一条含零类的竖线，与 §149 的类型级
   直和逐项对齐（`k` 即 `K*/±`）。

## 诚实边界

1. `mem_range_orbitLabel` 的「`i = 1` 支」用 `Quotient.out` 取代表元，属 `Classical.choice`，非可计算。
2. 只在 `Quotient (ms K)`／`Fin 3 × Quotient (sqSetoid K)` 两层说话；`Quotient (sqSetoid K)` 的
   `Fintype` 仍走 §119 的全局 noncomputable 实例。
3. 未证明「像上任意两个不同点可由某个不变量分离」的一般分类（只给了三分量的分离/不分离判据）。
4. 特征 2 与奇特征在本批不产生差别（像形状与特征无关，只有 `±` 类数 `k` 变化）。
-/

import MUFPFormalization.InvariantTriangle
import MUFPFormalization.SubsetOrbitSplit
import MUFPFormalization.DoubleOrbitLabel
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false
set_option linter.style.haveILetI false

namespace MUFPF.InvariantImage

universe u

open MUFPF.ZeroClassFieldGeneric
open MUFPF.FieldOrbitComplete
open MUFPF.NonzeroParamSpace
open MUFPF.OrbitImageDecomposition
open MUFPF.GridTagCount
open MUFPF.ThreeAxisOrbits
open MUFPF.ThreePlusDouble
open MUFPF.InvariantTriangle

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 三条轴标签的分量 -/

/-- 零点轨道的标签第二分量是零类。 -/
theorem label_zero_snd : (orbitLabel K (axisClass K 0)).2 = sq0 K := by
  rw [axisClass_zero, orbitLabel_mk, gtag_zero_zero]
  rfl

/-- 第二轴轨道的标签第二分量是零类。 -/
theorem label_two_snd : (orbitLabel K (axisClass K 2)).2 = sq0 K := by
  rw [axisClass_two, orbitLabel_mk, gtag_zero_one]
  rfl

/-! ## 单分量不分离 -/

/-- ★★★★ 第二分量单独不是单射：零点与第二轴的标签共用一个第二分量。 -/
theorem snd_not_injective :
    ¬ Function.Injective (fun q : Quotient (ms K) => (orbitLabel K q).2) := by
  intro h
  have hq : axisClass K 0 = axisClass K 2 :=
    h (by
      show (orbitLabel K (axisClass K 0)).2 = (orbitLabel K (axisClass K 2)).2
      rw [label_zero_snd, label_two_snd])
  exact axisClass_zero_ne_two (K := K) hq

/-- `⟦(1,0)⟧` 与 `⟦(1,1)⟧` 不同轨：两者的 `gtag` 第二分量一个是零类、一个非零。 -/
theorem one_zero_ne_one_one :
    (⟦((1 : K), (0 : K))⟧ : Quotient (ms K)) ≠ ⟦((1 : K), (1 : K))⟧ := by
  intro h
  have hm : moveK (1 : K) 0 1 1 := Quotient.exact h
  have hg : gtag K ((1 : K), (0 : K)) = gtag K ((1 : K), (1 : K)) :=
    (moveK_iff_gtag K 1 0 1 1).mp hm
  rw [gtag_of_ne_fst K (one_ne_zero), gtag_of_ne_fst K (one_ne_zero)] at hg
  have h2 : sqClass K ((1 : K) * 0) = sqClass K ((1 : K) * (1 : K)) := congrArg Prod.snd hg
  rw [mul_zero, mul_one] at h2
  have h3 : (1 : K) = 0 ∨ (1 : K) = -(0 : K) := (sqClass_eq_iff K 1 0).mp h2.symm
  rcases h3 with h3 | h3
  · exact one_ne_zero h3
  · rw [neg_zero] at h3
    exact one_ne_zero h3

/-- ★★★★ 第一分量单独不是单射：`⟦(1,0)⟧` 与 `⟦(1,1)⟧` 的第一分量相同。 -/
theorem fst_not_injective :
    ¬ Function.Injective (fun q : Quotient (ms K) => (orbitLabel K q).1) := by
  intro h
  have hq : (⟦((1 : K), (0 : K))⟧ : Quotient (ms K)) = ⟦((1 : K), (1 : K))⟧ :=
    h (by
      show (orbitLabel K ⟦((1 : K), (0 : K))⟧).1 = (orbitLabel K ⟦((1 : K), (1 : K))⟧).1
      rw [orbitLabel_mk, orbitLabel_mk, gtag_of_ne_fst K one_ne_zero,
        gtag_of_ne_fst K one_ne_zero])
  exact one_zero_ne_one_one hq

/-! ## 像的精确形状 -/

/-- ★★★★ 标签空间的点落在像里 ⟺ 它是两个退化点之一，或第一分量恰为 `1`。 -/
theorem mem_range_orbitLabel (x : Fin 3 × Quotient (sqSetoid K)) :
    x ∈ Set.range (orbitLabel K) ↔
      (x.1 = (0 : Fin 3) ∧ x.2 = sq0 K) ∨
        (x.1 = (2 : Fin 3) ∧ x.2 = sq0 K) ∨ x.1 = (1 : Fin 3) := by
  constructor
  · rintro ⟨q, rfl⟩
    induction q using Quotient.inductionOn with
    | h p =>
      obtain ⟨b, c⟩ := p
      rw [orbitLabel_mk]
      by_cases hb : b = 0
      · subst hb
        by_cases hc : c = 0
        · subst hc
          rw [gtag_zero_zero]
          exact Or.inl ⟨rfl, rfl⟩
        · rw [gtag_zero_of_ne K hc]
          exact Or.inr (Or.inl ⟨rfl, rfl⟩)
      · rw [gtag_of_ne_fst K hb]
        exact Or.inr (Or.inr rfl)
  · rintro (⟨h1, h2⟩ | ⟨h1, h2⟩ | h1)
    · refine ⟨axisClass K 0, ?_⟩
      rw [axisClass_zero, orbitLabel_mk, gtag_zero_zero]
      exact Prod.ext h1.symm h2.symm
    · refine ⟨axisClass K 2, ?_⟩
      rw [axisClass_two, orbitLabel_mk, gtag_zero_one]
      exact Prod.ext h1.symm h2.symm
    · by_cases hx : x.2 = sq0 K
      · refine ⟨axisClass K 1, ?_⟩
        rw [axisClass_one, orbitLabel_mk, gtag_one_zero]
        exact Prod.ext h1.symm hx.symm
      · have hane : Quotient.out x.2 ≠ 0 := by
          intro h0
          have hz : sqClass K (Quotient.out x.2) = sq0 K := by
            rw [h0]
            rfl
          exact hx ((hz.symm.trans (sqClass_out K x.2)).symm)
        refine ⟨Quotient.mk (ms K) ((Quotient.out x.2), (1 : K)), ?_⟩
        rw [orbitLabel_mk, gtag_of_ne_fst K hane, mul_one, sqClass_out]
        exact Prod.ext h1.symm rfl

/-- ★★★★ 像 = 两个退化点 ∪ 整条 `{1} × 全空间` 竖线。 -/
theorem range_orbitLabel_eq :
    Set.range (orbitLabel K) =
      {x : Fin 3 × Quotient (sqSetoid K) | x.1 = (0 : Fin 3) ∧ x.2 = sq0 K} ∪
        ({x : Fin 3 × Quotient (sqSetoid K) | x.1 = (2 : Fin 3) ∧ x.2 = sq0 K} ∪
          {x : Fin 3 × Quotient (sqSetoid K) | x.1 = (1 : Fin 3)}) := by
  ext x
  rw [Set.mem_range, Set.mem_union, Set.mem_union, Set.mem_ofPred_eq, Set.mem_ofPred_eq,
    Set.mem_ofPred_eq]
  exact mem_range_orbitLabel x

/-! ## 像上的显式等价与基数 -/

/-- ★★★★ 标签像与 `Fin 3 ⊕ K*/±` 的显式等价：先由单射把像搬回轨道商，再用 §149 的分解。 -/
noncomputable def rangeOrbitLabelEquiv (K : Type u) [Field K] [DecidableEq K] :
    Set.range (orbitLabel K) ≃ Fin 3 ⊕ Quotient (neSetoid K) :=
  ((Equiv.ofInjective (orbitLabel K) (orbitLabel_injective K)).symm.trans
    (orbitSpaceSplit K)).trans
    (Equiv.sumCongr (Equiv.refl (Fin 3)) (MUFPF.DoubleOrbitLabel.doubleOrbitLabel K))

/-- ★★★★ 像的基数 = `3 + k`。 -/
theorem rangeOrbitLabel_card [Fintype K] :
    Nat.card (Set.range (orbitLabel K)) = 3 + Nat.card (Quotient (neSetoid K)) := by
  rw [Nat.card_congr (rangeOrbitLabelEquiv K), Nat.card_sum, Nat.card_fin]

/-- ★★★★ 像的基数 = 轨道数（单射搬运）。 -/
theorem orbit_card_eq_range_card [Fintype K] :
    Nat.card (Quotient (ms K)) = Nat.card (Set.range (orbitLabel K)) :=
  Nat.card_congr (Equiv.ofInjective (orbitLabel K) (orbitLabel_injective K))

/-- 判决合取：像形状 ∧ 联合单射 ∧ 两分量各自不单射 ∧ 两轴共用第二分量 ∧ `3 + k`。 -/
theorem invariant_image_verdict [Fintype K] :
    (Set.range (orbitLabel K) =
        {x : Fin 3 × Quotient (sqSetoid K) | x.1 = (0 : Fin 3) ∧ x.2 = sq0 K} ∪
          ({x : Fin 3 × Quotient (sqSetoid K) | x.1 = (2 : Fin 3) ∧ x.2 = sq0 K} ∪
            {x : Fin 3 × Quotient (sqSetoid K) | x.1 = (1 : Fin 3)})) ∧
      Function.Injective (orbitLabel K) ∧
      ¬ Function.Injective (fun q : Quotient (ms K) => (orbitLabel K q).1) ∧
      ¬ Function.Injective (fun q : Quotient (ms K) => (orbitLabel K q).2) ∧
      ((orbitLabel K (axisClass K 0)).2 = (orbitLabel K (axisClass K 2)).2) ∧
      Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (neSetoid K)) :=
  ⟨range_orbitLabel_eq, orbitLabel_injective K, fst_not_injective, snd_not_injective,
    by rw [label_zero_snd, label_two_snd],
    (orbit_card_eq_range_card).trans (rangeOrbitLabel_card)⟩

end MUFPF.InvariantImage
