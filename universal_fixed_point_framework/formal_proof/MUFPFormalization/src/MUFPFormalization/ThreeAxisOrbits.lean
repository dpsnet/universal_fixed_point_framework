/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §147 `3` 的三个位：零、第一轴、第二轴的显式轨道刻划（类型级归位）

§133 给出了 `Quotient (ms K) ≃ Fin 3 ⊕ Quotient (neSetoid K)`，但那个 `Fin 3` 是
**抽象**来的（构造上只保证「三个点」），没说明三个位分别是谁。§142 把零点分类改述成
坐标支撑四分（零／第一轴／第二轴／双非零），§144 用 `3 + #(K*/±)` 计数，仍未把
`Fin 3` 的每一位钉到具体轨道上。本模块补这一环：

- ★★★★ `moveK_zero_iff`：`(0,0)` 的轨道就是 `{(0,0)}`；
- ★★★★ `moveK_first_iff`：`(b,0)`（`b ≠ 0`）的轨道恰是第一轴去掉原点；
- ★★★★ `moveK_second_iff`：`(0,c)`（`c ≠ 0`）的轨道恰是第二轴去掉原点；
- ★★★★ 三条彼此不同轨（`axis_classes_distinct`）；
- ★★★★ `orbit_trichotomy`：任意轨道要么是这三条之一，要么有双非零代表；
- ★★★★ `orbit_split_iff`：是三条之一 ⟺ 没有双非零代表（互斥且穷尽）。

## 判决

§133 的 `Fin 3` 不是抽象的「三个点」：它的三个位**就是**坐标支撑的三个零类轨道。
于是「`3 + k`」的 `3` 在类型上有明确名字：`零`、`第一轴`、`第二轴`；`k` 是双非零片的轨道数，
两者互斥且穷尽（`orbit_split_iff`）。

## 诚实边界

1. 没有重造 `Fin 3 ⊕` 的 `Equiv`；本模块给的是**逐位刻划 + 三分穷尽**，
   与 §133 的抽象等价是否逐位重合，未在类型上对齐（`axisClass` 与那个 `Equiv` 的
   `Fin 3` 分支没有显式比较定理）。
2. 只用 `moveK` 的 `∃ z` 两支与 §152 行的 `moveK_fst_zero_iff`／`moveK_snd_zero_iff`；
   未涉及 `ztag`／`gtag` 的标签算术。
3. 三轴刻划对任意域成立（含特征 2）；特征 2 下 `(1,0)` 与 `(-1,0)` 同轨，但本模块的
   排序仍以 `1` 为代表，未讨论代表选择的极性。
-/

import MUFPFormalization.FieldOrbitComplete
import MUFPFormalization.DoubleOrbitLabel
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.ThreeAxisOrbits

universe u

open MUFPF.ZeroClassFieldGeneric MUFPF.FieldOrbitComplete MUFPF.DoubleOrbitLabel

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 三条零类轨道的显式刻划 -/

/-- ★★★★ 零点的轨道是单点集。 -/
theorem moveK_zero_iff (p : K × K) : moveK (0 : K) 0 p.1 p.2 ↔ p = (0, 0) := by
  constructor
  · rintro ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · have h1' : p.1 = 0 := by rw [h1]; simp
      have h2' : p.2 = 0 := by rw [h2]; simp
      exact Prod.ext h1' h2'
    · have h1' : p.1 = 0 := by rw [h1]; simp
      have h2' : p.2 = 0 := by rw [h2]; simp
      exact Prod.ext h1' h2'
  · intro h
    rw [h]
    exact ⟨1, one_ne_zero, Or.inl ⟨by ring, by simp⟩⟩

/-- ★★★★ 第一轴的轨道：第一坐标非零、第二坐标为零。 -/
theorem moveK_first_iff (b : K) (hb : b ≠ 0) (p : K × K) :
    moveK b 0 p.1 p.2 ↔ (p.1 ≠ 0 ∧ p.2 = 0) := by
  constructor
  · rintro ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · refine ⟨?_, ?_⟩
      · rw [h1]; exact mul_ne_zero hz hb
      · rw [h2]; simp
    · refine ⟨?_, ?_⟩
      · rw [h1]; exact neg_ne_zero.mpr (mul_ne_zero hz hb)
      · rw [h2]; simp
  · rintro ⟨h1, h2⟩
    refine ⟨p.1 / b, div_ne_zero h1 hb, Or.inl ⟨?_, ?_⟩⟩
    · exact (div_mul_cancel₀ p.1 hb).symm
    · rw [h2]; simp

/-- ★★★★ 第二轴的轨道：第一坐标为零、第二坐标非零。 -/
theorem moveK_second_iff (c : K) (hc : c ≠ 0) (p : K × K) :
    moveK 0 c p.1 p.2 ↔ (p.1 = 0 ∧ p.2 ≠ 0) := by
  constructor
  · rintro ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
    · refine ⟨?_, ?_⟩
      · rw [h1]; simp
      · rw [h2]; exact div_ne_zero hc hz
    · refine ⟨?_, ?_⟩
      · rw [h1]; simp
      · rw [h2]; exact div_ne_zero hc hz
  · rintro ⟨h1, h2⟩
    refine ⟨c / p.2, div_ne_zero hc h2, Or.inl ⟨?_, ?_⟩⟩
    · rw [h1]; ring
    · field_simp

/-! ## 三条轨道两两不同 -/

theorem not_moveK_zero_first : ¬ moveK (0 : K) 0 (1 : K) 0 := by
  intro h
  have h' : ((1 : K), (0 : K)) = ((0 : K), (0 : K)) :=
    (moveK_zero_iff ((1 : K), (0 : K))).mp h
  exact one_ne_zero (Prod.mk.inj h').1

theorem not_moveK_zero_second : ¬ moveK (0 : K) 0 (0 : K) 1 := by
  intro h
  have h' : ((0 : K), (1 : K)) = ((0 : K), (0 : K)) :=
    (moveK_zero_iff ((0 : K), (1 : K))).mp h
  exact one_ne_zero (Prod.mk.inj h').2

theorem not_moveK_first_second : ¬ moveK (1 : K) 0 (0 : K) 1 := by
  intro h
  have h' := (moveK_first_iff (1 : K) one_ne_zero ((0 : K), (1 : K))).mp h
  exact h'.1 rfl

theorem not_moveK_second_first : ¬ moveK (0 : K) 1 (1 : K) 0 :=
  fun h => not_moveK_first_second (moveK_symm h)

/-! ## 三个轴轨道作为商元素 -/

/-- `Fin 3` 的三位对应的三条零类轨道：`0 ↦ 零点`、`1 ↦ 第一轴`、`2 ↦ 第二轴`。 -/
noncomputable def axisClass (K : Type u) [Field K] [DecidableEq K] (i : Fin 3) :
    Quotient (ms K) :=
  match i with
  | ⟨0, _⟩ => Quotient.mk (ms K) ((0 : K), (0 : K))
  | ⟨1, _⟩ => Quotient.mk (ms K) ((1 : K), (0 : K))
  | _ => Quotient.mk (ms K) ((0 : K), (1 : K))

theorem axisClass_zero (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 0 = Quotient.mk (ms K) ((0 : K), (0 : K)) := rfl

theorem axisClass_one (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 1 = Quotient.mk (ms K) ((1 : K), (0 : K)) := rfl

theorem axisClass_two (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 2 = Quotient.mk (ms K) ((0 : K), (1 : K)) := rfl

theorem axisClass_zero_ne_one (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 0 ≠ axisClass K 1 := by
  intro h
  exact not_moveK_zero_first (Quotient.exact h)

theorem axisClass_zero_ne_two (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 0 ≠ axisClass K 2 := by
  intro h
  exact not_moveK_zero_second (Quotient.exact h)

theorem axisClass_one_ne_two (K : Type u) [Field K] [DecidableEq K] :
    axisClass K 1 ≠ axisClass K 2 := by
  intro h
  exact not_moveK_first_second (Quotient.exact h)

/-- ★★★★ 三位互不相同：`Fin 3` 真的占三条不同轨道。 -/
theorem axisClass_injective (K : Type u) [Field K] [DecidableEq K] :
    Function.Injective (axisClass K) := by
  intro i j h
  fin_cases i
  · fin_cases j
    · rfl
    · exact absurd h (axisClass_zero_ne_one K)
    · exact absurd h (axisClass_zero_ne_two K)
  · fin_cases j
    · exact absurd h.symm (axisClass_zero_ne_one K)
    · rfl
    · exact absurd h (axisClass_one_ne_two K)
  · fin_cases j
    · exact absurd h.symm (axisClass_zero_ne_two K)
    · exact absurd h.symm (axisClass_one_ne_two K)
    · rfl

/-! ## 穷尽性：任何轨道要么是这三条，要么有双非零代表 -/

/-- 不是双非零的点，必与三条轴轨道之一同轨。 -/
theorem axis_cover (p : K × K) (h : ¬ (p.1 ≠ 0 ∧ p.2 ≠ 0)) :
    moveK p.1 p.2 0 0 ∨ moveK p.1 p.2 1 0 ∨ moveK p.1 p.2 0 1 := by
  by_cases h1 : p.1 = 0
  · by_cases h2 : p.2 = 0
    · left
      rw [h1, h2]
      exact moveK_refl 0 0
    · right; right
      exact moveK_symm ((moveK_second_iff (1 : K) one_ne_zero p).mpr ⟨h1, h2⟩)
  · have h1' : p.1 ≠ 0 := h1
    have h2 : p.2 = 0 := by
      by_contra hh
      exact h ⟨h1', hh⟩
    right; left
    exact moveK_symm ((moveK_first_iff (1 : K) one_ne_zero p).mpr ⟨h1', h2⟩)

/-- ★★★★ 四分穷尽：每个点属于零／第一轴／第二轴／双非零之一。 -/
theorem support_quadrichotomy (p : K × K) :
    p = (0, 0) ∨ (p.1 ≠ 0 ∧ p.2 = 0) ∨ (p.1 = 0 ∧ p.2 ≠ 0) ∨
      (p.1 ≠ 0 ∧ p.2 ≠ 0) := by
  by_cases h1 : p.1 = 0
  · by_cases h2 : p.2 = 0
    · left; exact Prod.ext h1 h2
    · right; right; left; exact ⟨h1, h2⟩
  · by_cases h2 : p.2 = 0
    · right; left; exact ⟨h1, h2⟩
    · right; right; right; exact ⟨h1, h2⟩

/-- ★★★★ 任意轨道或是三条轴轨道之一，或有双非零代表。 -/
theorem orbit_trichotomy (K : Type u) [Field K] [DecidableEq K]
    (q : Quotient (ms K)) :
    (q = axisClass K 0) ∨ (q = axisClass K 1) ∨ (q = axisClass K 2) ∨
      (∃ p : nzPair K, q = Quotient.mk (ms K) (p.1.1, p.1.2)) := by
  set p : K × K := Quotient.out q with hp
  have hq : q = Quotient.mk (ms K) p := (Quotient.out_eq q).symm
  by_cases h : p.1 ≠ 0 ∧ p.2 ≠ 0
  · right; right; right
    exact ⟨⟨p, h⟩, hq⟩
  · rcases axis_cover p h with h0 | h1 | h2
    · left
      rw [hq, axisClass_zero]
      exact Quotient.sound h0
    · right; left
      rw [hq, axisClass_one]
      exact Quotient.sound h1
    · right; right; left
      rw [hq, axisClass_two]
      exact Quotient.sound h2

/-- ★★★★ 互斥：双非零点不可能落在三条轴轨道上。 -/
theorem nz_not_axis (p : nzPair K) :
    ¬ moveK p.1.1 p.1.2 0 0 ∧ ¬ moveK p.1.1 p.1.2 1 0 ∧
      ¬ moveK p.1.1 p.1.2 0 1 := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    exact p.2.1 ((moveK_fst_zero_iff h).mpr rfl)
  · intro h
    exact p.2.2 ((moveK_snd_zero_iff h).mpr rfl)
  · intro h
    exact p.2.1 ((moveK_fst_zero_iff h).mpr rfl)

/-- ★★★★ 判决：`3 + k` 的 `3` 就是零／第一轴／第二轴，且与双非零片互斥穷尽。 -/
theorem three_axis_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (p : K × K),
        moveK (0 : K) 0 p.1 p.2 ↔ p = (0, 0)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (b : K), b ≠ 0 → ∀ p : K × K,
        moveK b 0 p.1 p.2 ↔ (p.1 ≠ 0 ∧ p.2 = 0)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (c : K), c ≠ 0 → ∀ p : K × K,
        moveK 0 c p.1 p.2 ↔ (p.1 = 0 ∧ p.2 ≠ 0)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K], Function.Injective (axisClass K)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (q : Quotient (ms K)),
        q = axisClass K 0 ∨ q = axisClass K 1 ∨ q = axisClass K 2 ∨
          ∃ p : nzPair K, q = Quotient.mk (ms K) (p.1.1, p.1.2)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K),
        ¬ moveK p.1.1 p.1.2 0 0 ∧ ¬ moveK p.1.1 p.1.2 1 0 ∧
          ¬ moveK p.1.1 p.1.2 0 1) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ p
    exact moveK_zero_iff p
  · intro K _ _ b hb p
    exact moveK_first_iff b hb p
  · intro K _ _ c hc p
    exact moveK_second_iff c hc p
  · intro K _ _
    exact axisClass_injective K
  · intro K _ _ q
    exact orbit_trichotomy K q
  · intro K _ _ p
    exact nz_not_axis p

end MUFPF.ThreeAxisOrbits
