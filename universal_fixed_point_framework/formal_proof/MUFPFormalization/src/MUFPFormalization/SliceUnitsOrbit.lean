/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §146 截面的 `2` 来自 `ℤˣ` 因子：`sliceSet` = 规范形的 `ℤˣ`-轨道

§145 证了 `c = 1` 截面恰有 2 点（奇特征）/ 1 点（特征 2），但那个 `2` 是**数出来**的：
`sliceSet_eq_pair` 先指出截面 = `{norm, flipFirst∘norm}`，再靠 `ncard_pair` 得 2。
本模块把同一件事从**作用**一侧重推：`ℤˣ` 这一因子作用在规范形上，其轨道恰是截面。

- `act_one_one`：`(1,1)` 固定一切；
- `act_one_neg`：`(1,−1)` 把第一坐标取负、第二坐标不动，即 `flipFirst`；
- ★★★★ `sliceSet_eq_unitsOrbit`：`q ∈ sliceSet p ⟺ ∃ u : ℤˣ, q.1 = (1,u) • (norm p).1`；
- ★★★★ `unitsOrbitSet_ncard_odd = 2`／`unitsOrbitSet_ncard_char_two = 1`：轨道基数；
- ★★★★ `slice_single_char_two`：特征 2 时 `ℤˣ` 在截面上作用平凡，截面塌为单点。

## 判决

截面的 `2` 不是几何巧合，而是作用群 `Kˣ × ℤˣ` 里 `ℤˣ` 因子的轨道长度：
`Kˣ` 部分被规范形 `c = 1` 吃掉（§145 的 `moveNZ_norm`），剩下 `ℤˣ` 的两点作用
就是 `norm` 与 `flipFirst∘norm`。特征 2 时 `(−1:K) = 1`，该作用在截面上下沉为恒等，
轨道长度 1——与 §140 稳定子 `1 → 2`、§141 `stab_generic_card_char_two = 2` 是同一件事的两侧。

## 诚实边界

1. 只做了 `c = 1` 截面；镜像的 `b = 1` 截面归 `Kˣ` 因子（`q = (1, ±bc)`），本模块未写。
2. 截面点数仍由 §145 的 `ncard` 给出；本模块给的是**轨道陈述**，不重算基数。
3. `ℤˣ` 的二分类用 Mathlib `Int.units_eq_one_or`，未自建 `ℤˣ ≃ Fin 2`。
-/

import MUFPFormalization.CanonicalSlice
import MUFPFormalization.OrbitAction
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.SliceUnitsOrbit

universe u

open MUFPF.CanonicalSlice MUFPF.DoubleOrbitLabel MUFPF.OrbitAction
open MUFPF.NonzeroParamSpace MUFPF.FieldOrbitComplete MUFPF.ZeroClassFieldGeneric

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## `ℤˣ` 因子在 `K × K` 上的两点作用 -/

/-- `(1,1)` 固定一切。 -/
theorem act_one_one (p : K × K) : act ((1 : Kˣ), (1 : ℤˣ)) p = p := by
  obtain ⟨a, b⟩ := p
  show act ((1 : Kˣ), (1 : ℤˣ)) (a, b) = (a, b)
  simp [act]

/-- `(1,−1)` 就是第一坐标取负。 -/
theorem act_one_neg (p : K × K) : act ((1 : Kˣ), (-1 : ℤˣ)) p = (-p.1, p.2) := by
  obtain ⟨a, b⟩ := p
  show act ((1 : Kˣ), (-1 : ℤˣ)) (a, b) = (-a, b)
  simp [act]

/-- `ℤˣ` 的一元作用只有两种结果。 -/
theorem act_one_units (u : ℤˣ) (p : K × K) :
    act ((1 : Kˣ), u) p = p ∨ act ((1 : Kˣ), u) p = (-p.1, p.2) := by
  rcases Int.units_eq_one_or u with rfl | rfl
  · exact Or.inl (act_one_one p)
  · exact Or.inr (act_one_neg p)

/-! ## 规范形上的 `ℤˣ`-轨道 -/

/-- 规范形的第一坐标。 -/
theorem norm_val (p : nzPair K) :
    (norm K p).1 = (((bc K p : {x : K // x ≠ 0}) : K), (1 : K)) := rfl

/-- `ℤˣ` 作用在规范形上只可能给出 `norm` 或 `flipFirst∘norm`。 -/
theorem act_one_units_norm (u : ℤˣ) (p : nzPair K) :
    act ((1 : Kˣ), u) (norm K p).1 = (norm K p).1 ∨
      act ((1 : Kˣ), u) (norm K p).1 = (flipFirst K (norm K p)).1 := by
  rcases act_one_units u (norm K p).1 with h | h
  · exact Or.inl h
  · right
    rw [h]
    rfl

/-- ★★★★ 截面就是规范形在 `ℤˣ` 下的轨道。 -/
theorem sliceSet_eq_unitsOrbit (p : nzPair K) (q : nzPair K) :
    q ∈ sliceSet K p ↔ ∃ u : ℤˣ, q.1 = act ((1 : Kˣ), u) (norm K p).1 := by
  constructor
  · intro hq
    obtain ⟨h1, h2⟩ := hq
    rcases second_one_form p q h1 h2 with hf | hf
    · refine ⟨1, ?_⟩
      rw [act_one_one]
      show (q.1 : K × K) = ((norm K p).1 : K × K)
      refine Prod.ext ?_ ?_
      · show q.1.1 = ((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
      · show q.1.2 = (1 : K)
        exact h2
    · refine ⟨-1, ?_⟩
      rw [act_one_neg]
      show (q.1 : K × K) = ((-((bc K p : {x : K // x ≠ 0}) : K), (1 : K)) : K × K)
      refine Prod.ext ?_ ?_
      · show q.1.1 = -((bc K p : {x : K // x ≠ 0}) : K)
        exact hf
      · show q.1.2 = (1 : K)
        exact h2
  · rintro ⟨u, hq⟩
    rcases act_one_units_norm u p with h | h
    · rw [h] at hq
      have hq' : q = norm K p := Subtype.ext hq
      rw [hq']
      exact ⟨moveNZ_norm p, norm_snd p⟩
    · rw [h] at hq
      have hq' : q = flipFirst K (norm K p) := Subtype.ext hq
      rw [hq']
      exact ⟨moveNZ_flipFirst_norm p, flipFirst_snd (norm K p)⟩

/-- 特征 2：`ℤˣ` 在规范形上作用平凡。 -/
theorem act_one_units_norm_char_two (h : (-1 : K) = 1) (u : ℤˣ) (p : nzPair K) :
    act ((1 : Kˣ), u) (norm K p).1 = (norm K p).1 := by
  rcases act_one_units u (norm K p).1 with hh | hh
  · exact hh
  · rw [hh]
    refine Prod.ext ?_ ?_
    · show -((bc K p : {x : K // x ≠ 0}) : K) = ((bc K p : {x : K // x ≠ 0}) : K)
      exact (eq_neg_self_char_two h ((bc K p : {x : K // x ≠ 0}) : K)).symm
    · show (1 : K) = 1
      rfl

/-- ★★★★ 特征 2：截面只剩一个点（轨道塌缩）。 -/
theorem slice_single_char_two (h : (-1 : K) = 1) (p q : nzPair K) (hq : q ∈ sliceSet K p) :
    q = norm K p := by
  rw [sliceSet_eq_unitsOrbit] at hq
  obtain ⟨u, hu⟩ := hq
  rw [act_one_units_norm_char_two h u p] at hu
  exact Subtype.ext hu

/-- 规范形在 `ℤˣ` 因子下的轨道（作为 `nzPair K` 的子集）。 -/
def unitsOrbitSet (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) : Set (nzPair K) :=
  {q | ∃ u : ℤˣ, q.1 = act ((1 : Kˣ), u) (norm K p).1}

theorem mem_unitsOrbitSet (p q : nzPair K) :
    q ∈ unitsOrbitSet K p ↔ ∃ u : ℤˣ, q.1 = act ((1 : Kˣ), u) (norm K p).1 :=
  Iff.rfl

/-- 该轨道集与 §145 的截面是同一个集合。 -/
theorem unitsOrbitSet_eq_sliceSet (p : nzPair K) :
    unitsOrbitSet K p = sliceSet K p := by
  ext q
  exact (sliceSet_eq_unitsOrbit p q).symm

/-- ★★★★ 奇特征：`ℤˣ`-轨道恰 2 点——这就是截面那个 `2` 的作用侧来由。 -/
theorem unitsOrbitSet_ncard_odd (p : nzPair K) (h : (-1 : K) ≠ 1) :
    (unitsOrbitSet K p).ncard = 2 := by
  rw [unitsOrbitSet_eq_sliceSet, sliceSet_ncard_odd p h]

/-- ★★★★ 特征 2：`ℤˣ`-轨道塌为 1 点。 -/
theorem unitsOrbitSet_ncard_char_two (p : nzPair K) (h : (-1 : K) = 1) :
    (unitsOrbitSet K p).ncard = 1 := by
  rw [unitsOrbitSet_eq_sliceSet, sliceSet_ncard_char_two p h]

/-- ★★★★ 奇特征：`−1` 在规范形上作用不平凡——截面上的 `±` 是自由作用。 -/
theorem act_one_neg_norm_ne (h : (-1 : K) ≠ 1) (p : nzPair K) :
    act ((1 : Kˣ), (-1 : ℤˣ)) (norm K p).1 ≠ (norm K p).1 := by
  intro hh
  rw [act_one_neg, norm_val p] at hh
  simp only [Prod.mk.injEq] at hh
  exact neg_ne_self h (bc K p).2 hh.1

/-- 判决：截面的 `2` 是 `ℤˣ` 因子的轨道长度。 -/
theorem slice_units_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p : K × K),
        act ((1 : Kˣ), (1 : ℤˣ)) p = p) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : K × K),
        act ((1 : Kˣ), (-1 : ℤˣ)) p = (-p.1, p.2)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K),
        q ∈ sliceSet K p ↔ ∃ u : ℤˣ, q.1 = act ((1 : Kˣ), u) (norm K p).1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) ≠ 1 →
        (unitsOrbitSet K p).ncard = 2) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) ≠ 1 →
        act ((1 : Kˣ), (-1 : ℤˣ)) (norm K p).1 ≠ (norm K p).1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K), (-1 : K) = 1 →
        (unitsOrbitSet K p).ncard = 1) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K), (-1 : K) = 1 →
        q ∈ sliceSet K p → q = norm K p) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p
    exact act_one_one p
  · intro K _ _ p
    exact act_one_neg p
  · intro K _ _ p q
    exact sliceSet_eq_unitsOrbit p q
  · intro K _ _ p h
    exact unitsOrbitSet_ncard_odd p h
  · intro K _ _ p h
    exact act_one_neg_norm_ne h p
  · intro K _ _ p h
    exact unitsOrbitSet_ncard_char_two p h
  · intro K _ _ p q h hq
    exact slice_single_char_two h p q hq

end MUFPF.SliceUnitsOrbit
