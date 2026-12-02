/-
MUFPF / §162：轨道计数闭合——三个退化轨道各与 `Kˣ`（或单点）等势。

§161 把三个退化类写成「类 = 一条轨道」的**集合等式**，但没给等势，也没给基数算术。
本批把这两件事补上，使 §160 的按类轨道数表第一次在 Lean 里成为**定理**：

1. 等势：`zeroOrbitEquiv : PUnit ≃ orbit (0,0)`、`firstOrbitEquiv : Kˣ ≃ orbit (0,1)`
   （`w ↦ (0, w)`，逆用 `Units.mk0`）、`secondOrbitEquiv : Kˣ ≃ orbit (1,0)`（`w ↦ (w, 0)`）。
2. ★★★★ 基数：`zero_orbit_ncard = 1`、`first_orbit_ncard = |K| − 1`、`second_orbit_ncard = |K| − 1`
   （后两条经 §145 `card_units_eq`）。
3. ★★★★ `fiber_*_ncard_eq_orbit`：类纤维的基数 = 对应轨道的基数（经 `Equiv.setCongr` 由 §161 集合等式得到）。
4. `degenerate_orbits_pairwise_disjoint`：三条退化轨道两两不交（类标签不同）。
5. ★★★★ `degenerate_orbits_ncard_sum`：三条轨道基数之和 = `2|K| − 1`；
   ★★★★ `degenerate_orbits_card_eq_parts`：同一和 = §155 的四分块前三块基数之和（轨道计数 = 支撑计数）。
6. ★★★★ `orbit_space_ncard_odd`／`orbit_space_ncard_char_two`：§149 的 `3 + k` 里的 `k` 用 §158 闭式代入，
   得 `#轨道空间 = 3 + (|K|−1)/2`（奇特征）／`3 + (|K|−1)`（特征 2）。

依赖：§161 `SingleOrbitClass`、§160 `ClassInvariant`、§149 `ThreePlusDouble`、§158 `DoubleOrbitLabel`、§145 `SignHalving`。
-/

import MUFPFormalization.SingleOrbitClass
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
open MUFPF.SupportClassFun
open MUFPF.ClassInvariant
open MUFPF.SignHalving
open MUFPF.ThreePlusDouble
open MUFPF.DoubleOrbitLabel

namespace MUFPF.OrbitFiberCard

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 轨道成员的类标签（三条退化轨道的读出口） -/

/-- 零点轨道上的点类标签为 `0`。 -/
theorem classOf_of_mem_zero {x : K × K}
    (hx : x ∈ MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))) : classOf x = 0 :=
  orbit_subset_fiber (classOf_zero (0, 0) rfl rfl) hx

/-- 第一轴轨道上的点类标签为 `1`。 -/
theorem classOf_of_mem_first {x : K × K}
    (hx : x ∈ MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) : classOf x = 1 :=
  orbit_subset_fiber (classOf_first (0, 1) rfl one_ne_zero) hx

/-- 第二轴轨道上的点类标签为 `2`。 -/
theorem classOf_of_mem_second {x : K × K}
    (hx : x ∈ MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) : classOf x = 2 :=
  orbit_subset_fiber (classOf_second (1, 0) one_ne_zero rfl) hx

/-! ## 等势：三个退化轨道的参数化 -/

/-- 零点轨道是单点集。 -/
noncomputable def zeroOrbitEquiv :
    PUnit.{u + 1} ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))) where
  toFun _ := ⟨((0 : K), (0 : K)), ⟨(1 : Kˣ × ℤˣ), MulAction.one_smul _⟩⟩
  invFun _ := PUnit.unit
  left_inv _ := rfl
  right_inv x := by
    have h0 : classOf x.1 = 0 := classOf_of_mem_zero x.2
    obtain ⟨h1, h2⟩ := (classOf_eq_zero_iff x.1).mp h0
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show (0 : K) = x.1.1
      rw [h1]
    · show (0 : K) = x.1.2
      rw [h2]

/-- 第一轴轨道 ≃ `Kˣ`：`w ↦ (0, w)`。 -/
noncomputable def firstOrbitEquiv :
    Kˣ ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) where
  toFun w := ⟨((0 : K), (w : K)), by
    rw [MulAction.mem_orbit_iff]
    refine ⟨((w⁻¹ : Kˣ), (1 : ℤˣ)), ?_⟩
    have hfst : (((1 : ℤˣ) : ℤ) : K) * (((w⁻¹ : Kˣ) : K) * (0 : K)) = (0 : K) := by simp
    have hsnd : (1 : K) / ((w⁻¹ : Kˣ) : K) = (w : K) := by
      rw [one_div, Units.val_inv_eq_inv_val, inv_inv]
    show MUFPF.OrbitAction.act ((w⁻¹ : Kˣ), (1 : ℤˣ)) ((0 : K), (1 : K)) = ((0 : K), (w : K))
    simp only [MUFPF.OrbitAction.act, hfst, hsnd]⟩
  invFun x := Units.mk0 x.1.2 (by
    have h1 : classOf x.1 = 1 := classOf_of_mem_first x.2
    exact ((classOf_eq_one_iff x.1).mp h1).2)
  left_inv w := by
    refine Units.ext ?_
    show ((Units.mk0 ((w : Kˣ) : K) _ : Kˣ) : K) = ((w : Kˣ) : K)
    rfl
  right_inv x := by
    have h1 : classOf x.1 = 1 := classOf_of_mem_first x.2
    obtain ⟨h1', h2'⟩ := (classOf_eq_one_iff x.1).mp h1
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show (0 : K) = x.1.1
      rw [h1']
    · show ((Units.mk0 x.1.2 h2' : Kˣ) : K) = x.1.2
      exact Units.val_mk0 _

/-- 第二轴轨道 ≃ `Kˣ`：`w ↦ (w, 0)`。 -/
noncomputable def secondOrbitEquiv :
    Kˣ ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) where
  toFun w := ⟨((w : K), (0 : K)), by
    rw [MulAction.mem_orbit_iff]
    refine ⟨((w : Kˣ), (1 : ℤˣ)), ?_⟩
    have hfst : (((1 : ℤˣ) : ℤ) : K) * ((w : K) * (1 : K)) = (w : K) := by simp
    have hsnd : (0 : K) / (w : K) = (0 : K) := by simp
    show MUFPF.OrbitAction.act ((w : Kˣ), (1 : ℤˣ)) ((1 : K), (0 : K)) = ((w : K), (0 : K))
    simp only [MUFPF.OrbitAction.act, hfst, hsnd]⟩
  invFun x := Units.mk0 x.1.1 (by
    have h2 : classOf x.1 = 2 := classOf_of_mem_second x.2
    exact ((classOf_eq_two_iff x.1).mp h2).1)
  left_inv w := by
    refine Units.ext ?_
    show ((Units.mk0 ((w : Kˣ) : K) _ : Kˣ) : K) = ((w : Kˣ) : K)
    rfl
  right_inv x := by
    have h2 : classOf x.1 = 2 := classOf_of_mem_second x.2
    obtain ⟨h1', h2'⟩ := (classOf_eq_two_iff x.1).mp h2
    refine Subtype.ext (Prod.ext ?_ ?_)
    · show ((Units.mk0 x.1.1 h1' : Kˣ) : K) = x.1.1
      exact Units.val_mk0 _
    · show (0 : K) = x.1.2
      rw [h2']

/-! ## 基数：三条退化轨道 -/

/-- ★★★★ 零点轨道基数 = 1。 -/
theorem zero_orbit_ncard :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))) = 1 := by
  rw [← Nat.card_congr zeroOrbitEquiv, Nat.card_eq_fintype_card]
  simp

/-- ★★★★ 第一轴轨道基数 = `|K| − 1`。 -/
theorem first_orbit_ncard :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) = Fintype.card K - 1 := by
  rw [← Nat.card_congr firstOrbitEquiv, Nat.card_eq_fintype_card, card_units_eq]

/-- ★★★★ 第二轴轨道基数 = `|K| − 1`。 -/
theorem second_orbit_ncard :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) = Fintype.card K - 1 := by
  rw [← Nat.card_congr secondOrbitEquiv, Nat.card_eq_fintype_card, card_units_eq]

/-! ## 类纤维基数 = 轨道基数（§161 集合等式升级为基数桥） -/

/-- ★★★★ 零点类基数 = 零点轨道基数。 -/
theorem fiber_zero_ncard_eq_orbit :
    Nat.card ↥{p : K × K | classOf p = 0}
      = Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))) := by
  refine Nat.card_congr (Equiv.subtypeEquivRight ?_)
  intro p
  rw [MUFPF.SingleOrbitClass.orbit_zero_eq_fiber]

/-- ★★★★ 第一轴类基数 = 第一轴轨道基数。 -/
theorem fiber_first_ncard_eq_orbit :
    Nat.card ↥{p : K × K | classOf p = 1}
      = Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) := by
  refine Nat.card_congr (Equiv.subtypeEquivRight ?_)
  intro p
  rw [MUFPF.SingleOrbitClass.orbit_first_eq_fiber]

/-- ★★★★ 第二轴类基数 = 第二轴轨道基数。 -/
theorem fiber_second_ncard_eq_orbit :
    Nat.card ↥{p : K × K | classOf p = 2}
      = Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) := by
  refine Nat.card_congr (Equiv.subtypeEquivRight ?_)
  intro p
  rw [MUFPF.SingleOrbitClass.orbit_second_eq_fiber]

/-! ## 三条退化轨道互不相交 -/

/-- ★★★★ 三条退化轨道两两不交（类标签两两不同）。 -/
theorem degenerate_orbits_pairwise_disjoint :
    Disjoint (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
        (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) ∧
      Disjoint (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
        (MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) ∧
      Disjoint (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)))
        (MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) := by
  refine ⟨Set.disjoint_left.mpr ?_, Set.disjoint_left.mpr ?_, Set.disjoint_left.mpr ?_⟩
  · intro x hx hx'
    have h0 : classOf x = 0 := classOf_of_mem_zero hx
    have h1 : classOf x = 1 := classOf_of_mem_first hx'
    rw [h0] at h1
    exact absurd h1 (by decide)
  · intro x hx hx'
    have h0 : classOf x = 0 := classOf_of_mem_zero hx
    have h2 : classOf x = 2 := classOf_of_mem_second hx'
    rw [h0] at h2
    exact absurd h2 (by decide)
  · intro x hx hx'
    have h1 : classOf x = 1 := classOf_of_mem_first hx
    have h2 : classOf x = 2 := classOf_of_mem_second hx'
    rw [h1] at h2
    exact absurd h2 (by decide)

/-! ## 计数和：轨道侧与支撑侧对上 -/

/-- ★★★★ 三条退化轨道的基数之和 = `2|K| − 1`。 -/
theorem degenerate_orbits_ncard_sum :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
        + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)))
        + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K)))
      = 2 * Fintype.card K - 1 := by
  rw [zero_orbit_ncard, first_orbit_ncard, second_orbit_ncard]
  have hpos : 1 ≤ Fintype.card K := Fintype.card_pos_iff.mpr ⟨(0 : K)⟩
  omega

/-- ★★★★ 同一和 = §155 四分块前三块的基数之和（轨道计数 = 支撑计数）。 -/
theorem degenerate_orbits_card_eq_parts :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
        + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)))
        + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K)))
      = Fintype.card (ZeroPt K) + Fintype.card (FirstPt K) + Fintype.card (SecondPt K) := by
  rw [zero_orbit_ncard, first_orbit_ncard, second_orbit_ncard,
    card_zero_part, card_first_part, card_second_part, card_units_eq]

/-! ## `3 + k` 的闭式：把 §158 的 `k` 代入 §149 的分裂 -/

/-- ★★★★ 奇特征：`#轨道空间 = 3 + (|K| − 1)/2`。 -/
theorem orbit_space_ncard_odd (h2 : (-1 : K) ≠ 1) :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2 := by
  rw [orbit_card_via_split K, doubleOrbitCard_odd K h2]

/-- ★★★★ 特征 2：`#轨道空间 = 3 + (|K| − 1)`。 -/
theorem orbit_space_ncard_char_two (h2 : (-1 : K) = 1) :
    Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) := by
  rw [orbit_card_via_split K, doubleOrbitCard_char_two K h2]

/-! ## 判决 -/

/-- 判决合取：三条等势 ∧ 三条基数 ∧ 两两不交 ∧ 和 = `2|K| − 1` ∧ 轨道计数 = 支撑计数。 -/
theorem orbit_fiber_card_verdict (h2 : (-1 : K) ≠ 1) :
    (Nonempty (PUnit.{u + 1} ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))))) ∧
      (Nonempty (Kˣ ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))))) ∧
      (Nonempty (Kˣ ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))))) ∧
      (Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K))) = 1) ∧
      (Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K))) = Fintype.card K - 1) ∧
      (Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K))) = Fintype.card K - 1) ∧
      (Disjoint (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
        (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)))) ∧
      (Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)))
          + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)))
          + Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K)))
        = 2 * Fintype.card K - 1) ∧
      (Nat.card (Quotient (ms K)) = 3 + (Fintype.card K - 1) / 2) := by
  exact ⟨⟨zeroOrbitEquiv⟩, ⟨firstOrbitEquiv⟩, ⟨secondOrbitEquiv⟩,
    zero_orbit_ncard, first_orbit_ncard, second_orbit_ncard,
    degenerate_orbits_pairwise_disjoint.1,
    degenerate_orbits_ncard_sum, orbit_space_ncard_odd h2⟩

end MUFPF.OrbitFiberCard
