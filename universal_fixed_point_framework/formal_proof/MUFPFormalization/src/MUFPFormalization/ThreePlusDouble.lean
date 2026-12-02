/-
Copyright (c) 2026 dpsnet. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# §149 类型级「3 + k」：三个位是零／第一轴／第二轴

§133/§134 已经给出 `Quotient (ms K) ≃ Fin 3 ⊕ K*/±`，但那个 `Fin 3` 是 `ztag`
（0 = 两零、1 = `b ≠ 0`、2 = `b = 0 ∧ c ≠ 0`），**不是**轨道名：`ztag = 1` 同时覆盖
第一轴与双非零片，要靠第二个分量（`bc` 的平方类是否为零类）才能分开。
§147.2 边界 ① 因此一直开着：`axisClass : Fin 3 → Quotient (ms K)` 与 §133 的 `Fin 3`
没有类型级对齐。§144 又把 `K*/±` 换成双非零轨道商，于是 §144 的
`#轨道 = 3 + #双非零轨道` 仍只是基数等式。

本模块做两件事：

1. `orbitSpaceSplit : Quotient (ms K) ≃ Fin 3 ⊕ Quotient (nzSetoid K)`——
   把 §134 的等价与 §144 的标签双射复合，使 `3 + k` 在**类型级**成立，且 `k` 就是
   双非零轨道数（不是 `K*/±`，虽然两者同构）。
2. ★★★★ 逐位对齐：`orbitSpaceSplit (axisClass i) = Sum.inl i`（`i = 0,1,2`），
   以及逆命题「落在 `inl i` 的轨道就是 `axisClass i`」。于是 `Fin 3` 的三个位有了名字。
3. `inr` 侧不留空：`splitInr` 给出截面，且每条 `k` 轨道都有双非零代表；
   `orbitSpaceSplit_inr_inj` 说明 `inr` 不额外合并轨道（`k` 就是双非零轨道数）。

## 判决

- `3` 不是抽象的余项：`inl 0/1/2` 分别是零轨道、第一轴轨道 `(1,0)`、第二轴轨道 `(0,1)`。
- `k` 不是 `K*/±` 的别名：它是 `Quotient (nzSetoid K)`，与本模块的 `inr` 一一对应；
  非轴轨道必落 `inr`（由 §147 `nz_not_axis` 与 `orbit_trichotomy`）。

## 诚实边界

1. `orbitSpaceSplit` 经 `Quotient.out`／`Classical.choice`，`noncomputable`。
2. `inr` 侧的截面 `splitInr` 经 `Equiv.symm`，**非坐标显式**：`splitInr x` 只保证与某个
   双非零点同轨（`splitInr_exists_double`），没有给出「取 `out x` 的乘积标签再取 `1`」那种
   可计算写法。坐标级公式仍由 §144 的 `doubleOrbitLabel`／`pointOf` 承担。
3. 仍未做 `Fintype (Quotient (nzSetoid K))` 的实例化；基数论断走 `Nat.card`。
-/

import MUFPFormalization.NonzeroParamSpace
import MUFPFormalization.DoubleOrbitLabel
import MUFPFormalization.ThreeAxisOrbits
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.ThreePlusDouble

universe u

open MUFPF.ZeroClassFieldGeneric MUFPF.FieldOrbitComplete MUFPF.GridTagCount
open MUFPF.OrbitImageDecomposition MUFPF.NonzeroParamSpace MUFPF.DoubleOrbitLabel
open MUFPF.ThreeAxisOrbits

variable {K : Type u} [Field K] [DecidableEq K]

/-! ## 类型级分解：`Fin 3 ⊕ 双非零轨道` -/

/-- ★★★★ 轨道空间 ≃ `Fin 3 ⊔ 双非零轨道商`（类型级「3 + k」，`k` 是双非零轨道数）。 -/
noncomputable def orbitSpaceSplit (K : Type u) [Field K] [DecidableEq K] :
    Quotient (ms K) ≃ Fin 3 ⊕ Quotient (nzSetoid K) :=
  (orbit_space_equiv_three_plus_ne K).trans
    (Equiv.sumCongr (Equiv.refl (Fin 3)) (doubleOrbitLabel K).symm)

/-! ## 三个位逐一对齐 -/

/-- ★★ 第一段等价（§134）在三个位上的取值：`axisClass i ↦ inl i`。 -/
theorem orbitSpaceEquivNe_axis (K : Type u) [Field K] [DecidableEq K] (i : Fin 3) :
    orbit_space_equiv_three_plus_ne K (axisClass K i) = Sum.inl i := by
  fin_cases i
  · change orbit_space_equiv_three_plus_ne K (axisClass K (0 : Fin 3)) = Sum.inl (0 : Fin 3)
    rw [axisClass_zero]
    show Equiv.sumCongr (Equiv.refl (Fin 3)) (nonzeroParamEquiv K)
        (quotToSum K (Quotient.mk (ms K) ((0 : K), (0 : K)))) =
      Sum.inl (0 : Fin 3)
    rw [quotToSum_mk, gtag_zero_zero, quotToSum_tag0]
    rfl
  · change orbit_space_equiv_three_plus_ne K (axisClass K (1 : Fin 3)) = Sum.inl (1 : Fin 3)
    rw [axisClass_one]
    show Equiv.sumCongr (Equiv.refl (Fin 3)) (nonzeroParamEquiv K)
        (quotToSum K (Quotient.mk (ms K) ((1 : K), (0 : K)))) =
      Sum.inl (1 : Fin 3)
    rw [quotToSum_mk, gtag_one_zero, quotToSum_tag1]
    rfl
  · change orbit_space_equiv_three_plus_ne K (axisClass K (2 : Fin 3)) = Sum.inl (2 : Fin 3)
    rw [axisClass_two]
    show Equiv.sumCongr (Equiv.refl (Fin 3)) (nonzeroParamEquiv K)
        (quotToSum K (Quotient.mk (ms K) ((0 : K), (1 : K)))) =
      Sum.inl (2 : Fin 3)
    rw [quotToSum_mk, gtag_zero_one, quotToSum_tag2]
    rfl

/-- ★★★★ 三个位逐一对齐：`axisClass i ↦ inl i`。 -/
theorem orbitSpaceSplit_axis (K : Type u) [Field K] [DecidableEq K] (i : Fin 3) :
    orbitSpaceSplit K (axisClass K i) = Sum.inl i := by
  show Equiv.sumCongr (Equiv.refl (Fin 3)) (doubleOrbitLabel K).symm
      (orbit_space_equiv_three_plus_ne K (axisClass K i)) = Sum.inl i
  rw [orbitSpaceEquivNe_axis K i]
  rfl

/-- ★★★★ 落在 `inl i` 的轨道只能是 `axisClass i`（三个位没有第四个来源）。 -/
theorem eq_axisClass_of_orbitSpaceSplit_eq_inl (K : Type u) [Field K] [DecidableEq K]
    {q : Quotient (ms K)} {i : Fin 3} (h : orbitSpaceSplit K q = Sum.inl i) :
    q = axisClass K i := by
  rw [← orbitSpaceSplit_axis K i] at h
  exact (orbitSpaceSplit K).injective h

/-- ★★★★ `inl` 侧就是三条轴轨道：双向等价。 -/
theorem orbitSpaceSplit_inl_iff (K : Type u) [Field K] [DecidableEq K]
    (q : Quotient (ms K)) (i : Fin 3) :
    orbitSpaceSplit K q = Sum.inl i ↔ q = axisClass K i :=
  ⟨eq_axisClass_of_orbitSpaceSplit_eq_inl K, fun h => by rw [h, orbitSpaceSplit_axis]⟩

/-- ★★★★ `inr` 侧就是非轴轨道：双向等价。 -/
theorem orbitSpaceSplit_inr_iff_not_axis (K : Type u) [Field K] [DecidableEq K]
    (q : Quotient (ms K)) :
    (∃ x, orbitSpaceSplit K q = Sum.inr x) ↔ (∀ i : Fin 3, q ≠ axisClass K i) := by
  constructor
  · rintro ⟨x, hx⟩ i hi
    rw [hi, orbitSpaceSplit_axis] at hx
    exact Sum.inl_ne_inr hx
  · intro h
    rcases hs : orbitSpaceSplit K q with i | x
    · exact absurd ((orbitSpaceSplit_inl_iff K q i).mp hs) (h i)
    · exact ⟨x, rfl⟩

/-- ★★ 双非零轨道不落零轨道。 -/
theorem not_axisClass_zero_of_double (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    Quotient.mk (ms K) (p.1.1, p.1.2) ≠ axisClass K 0 := by
  intro hi
  exact (nz_not_axis p).1 (Quotient.exact (hi.trans (axisClass_zero K)))

/-- ★★ 双非零轨道不落第一轴轨道。 -/
theorem not_axisClass_one_of_double (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    Quotient.mk (ms K) (p.1.1, p.1.2) ≠ axisClass K 1 := by
  intro hi
  exact (nz_not_axis p).2.1 (Quotient.exact (hi.trans (axisClass_one K)))

/-- ★★ 双非零轨道不落第二轴轨道。 -/
theorem not_axisClass_two_of_double (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    Quotient.mk (ms K) (p.1.1, p.1.2) ≠ axisClass K 2 := by
  intro hi
  exact (nz_not_axis p).2.2 (Quotient.exact (hi.trans (axisClass_two K)))

/-- ★★★★ 双非零轨道一律落在 `inr`（不落三轴）。 -/
theorem orbitSpaceSplit_inr_of_double (K : Type u) [Field K] [DecidableEq K] (p : nzPair K) :
    ∃ x, orbitSpaceSplit K (Quotient.mk (ms K) (p.1.1, p.1.2)) = Sum.inr x := by
  refine (orbitSpaceSplit_inr_iff_not_axis K _).mpr ?_
  intro i
  fin_cases i
  · exact not_axisClass_zero_of_double K p
  · exact not_axisClass_one_of_double K p
  · exact not_axisClass_two_of_double K p

/-- ★★★★ 类型级 `3 + k` 与基数等式一致。 -/
theorem orbit_card_via_split (K : Type u) [Field K] [DecidableEq K] [Fintype K] :
    Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (nzSetoid K)) := by
  rw [Nat.card_congr (orbitSpaceSplit K), Nat.card_sum, Nat.card_fin]

/-! ## `inr` 侧的截面：`k` 的每一条轨道都有双非零代表 -/

/-- ★★★ `inr` 侧的逆像（经 `Equiv.symm`，故 `noncomputable`）。 -/
noncomputable def splitInr (K : Type u) [Field K] [DecidableEq K]
    (x : Quotient (nzSetoid K)) : Quotient (ms K) :=
  (orbitSpaceSplit K).symm (Sum.inr x)

/-- ★★★★ 截面确实落在 `inr x` 上。 -/
theorem orbitSpaceSplit_splitInr (K : Type u) [Field K] [DecidableEq K]
    (x : Quotient (nzSetoid K)) : orbitSpaceSplit K (splitInr K x) = Sum.inr x := by
  show orbitSpaceSplit K ((orbitSpaceSplit K).symm (Sum.inr x)) = Sum.inr x
  rw [Equiv.apply_symm_apply]

/-- ★★★★ `k` 的每一条轨道都有**双非零**代表：`inr` 侧不是空壳。 -/
theorem splitInr_exists_double (K : Type u) [Field K] [DecidableEq K]
    (x : Quotient (nzSetoid K)) :
    ∃ p : nzPair K, splitInr K x = Quotient.mk (ms K) (p.1.1, p.1.2) := by
  rcases orbit_trichotomy K (splitInr K x) with h0 | h1 | h2 | h
  · exfalso
    have := orbitSpaceSplit_splitInr K x
    rw [h0, orbitSpaceSplit_axis] at this
    exact Sum.inl_ne_inr this
  · exfalso
    have := orbitSpaceSplit_splitInr K x
    rw [h1, orbitSpaceSplit_axis] at this
    exact Sum.inl_ne_inr this
  · exfalso
    have := orbitSpaceSplit_splitInr K x
    rw [h2, orbitSpaceSplit_axis] at this
    exact Sum.inl_ne_inr this
  · exact h

/-- ★★★★ `inr` 侧忠实：`inl` 合并三轴，`inr` 不额外合并任何双非零轨道。 -/
theorem orbitSpaceSplit_inr_inj (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K) :
    orbitSpaceSplit K (Quotient.mk (ms K) p.1) = orbitSpaceSplit K (Quotient.mk (ms K) q.1) ↔
      moveNZ K p q := by
  constructor
  · intro h
    exact Quotient.exact ((orbitSpaceSplit K).injective h)
  · intro h
    exact congrArg (orbitSpaceSplit K) (Quotient.sound h)

/-- 判决：`3` 的三个位有名（零／第一轴／第二轴），`k` 的双非零轨道落在 `inr`。 -/
theorem three_plus_double_verdict :
    (∀ (K : Type u) [Field K] [DecidableEq K] (i : Fin 3),
        orbitSpaceSplit K (axisClass K i) = Sum.inl i) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (q : Quotient (ms K)) (i : Fin 3),
        orbitSpaceSplit K q = Sum.inl i ↔ q = axisClass K i) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (q : Quotient (ms K)),
        (∃ x, orbitSpaceSplit K q = Sum.inr x) ↔ (∀ i : Fin 3, q ≠ axisClass K i)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p : nzPair K),
        ∃ x, orbitSpaceSplit K (Quotient.mk (ms K) (p.1.1, p.1.2)) = Sum.inr x) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] [Fintype K],
        Nat.card (Quotient (ms K)) = 3 + Nat.card (Quotient (nzSetoid K))) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (x : Quotient (nzSetoid K)),
        orbitSpaceSplit K (splitInr K x) = Sum.inr x) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (x : Quotient (nzSetoid K)),
        ∃ p : nzPair K, splitInr K x = Quotient.mk (ms K) (p.1.1, p.1.2)) ∧
      (∀ (K : Type u) [Field K] [DecidableEq K] (p q : nzPair K),
        orbitSpaceSplit K (Quotient.mk (ms K) p.1) = orbitSpaceSplit K (Quotient.mk (ms K) q.1) ↔
          moveNZ K p q) := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro K _ _ i
    exact orbitSpaceSplit_axis K i
  · intro K _ _ q i
    exact orbitSpaceSplit_inl_iff K q i
  · intro K _ _ q
    exact orbitSpaceSplit_inr_iff_not_axis K q
  · intro K _ _ p
    exact orbitSpaceSplit_inr_of_double K p
  · intro K _ _ _
    exact orbit_card_via_split K
  · intro K _ _ x
    exact orbitSpaceSplit_splitInr K x
  · intro K _ _ x
    exact splitInr_exists_double K x
  · intro K _ _ p q
    exact orbitSpaceSplit_inr_inj K p q

end MUFPF.ThreePlusDouble
