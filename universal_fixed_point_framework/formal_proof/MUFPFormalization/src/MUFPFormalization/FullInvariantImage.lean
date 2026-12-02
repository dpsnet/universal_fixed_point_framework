/-
MUFPF / §165：完全不变量的像与「3 + k」的分支合一。

§163 把不变量下沉成单射 `fullInvQuot_injective`，但只到「单射」；§164 给出双非零块的
逐点等势，但奇特征与特征 2 是两条并列定理。本批三件事：

1. 重复性审计：§164 `double_orbit_ncard_odd` 与 §143 `mathlib_orbit_card_generic` 是
   同一命题的两条证明（显式等势 vs 轨道–稳定子），在此并列取证，同一命题只保留一个口径；
2. 分支合一：`2|Kˣ|`／`|Kˣ|` 改写成纯 `|K|` 形式 `2(|K|−1)`／`|K|−1`，再经
   `CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero` 把两支合成单条 `if (2 : K) = 0`；
3. 像刻画：`fullInv` 的像是 `{(0,0),(1,0),(2,0)} ∪ {(3, z·z) | z ∈ Kˣ}`，并与轨道商等势
   （`Equiv.ofInjective` + `Equiv.setCongr`），闭合 §163.8-1 的像刻画。

依赖：§143 `StabilizerExact`、§148 `DoubleOrbitLabel`、§155 `SupportCardPartition`、
§158 `OrbitBundleClosed`、§162 `OrbitFiberCard`、§163 `FullInvariant`、§164 `FullInvariantFiber`。
-/

import MUFPFormalization.FullInvariantFiber
import MUFPFormalization.OrbitFiberCard
import MUFPFormalization.OrbitBundleClosed
import Mathlib.Tactic

universe u

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
open MUFPF.SupportClassFun
open MUFPF.ClassInvariant
open MUFPF.FullInvariant
open MUFPF.FullInvariantFiber
open MUFPF.OrbitFiberCard

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false

namespace MUFPF.FullInvariantImage

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 1. 重复性审计：同一命题的两条证明 -/

/-- ★★★★ 双非零轨道点数 `= 2|Kˣ|`：轨道–稳定子路线（§143）。

与 §164 `double_orbit_ncard_odd`（显式等势路线）逐字同命题——本批据此认定该命题
只应有一个语句口径，两条证明作为互证保留。 -/
theorem double_orbit_card_two_routes (h2 : (-1 : K) ≠ 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * Nat.card Kˣ :=
  MUFPF.StabilizerExact.mathlib_orbit_card_generic p.1 p.2 hb hc h2

/-! ## 2. 纯 `|K|` 闭式与两支合一 -/

/-- ★★★★ `|Kˣ| = |K| − 1`（`Nat` 口径）。 -/
theorem card_units_nat_eq : Nat.card Kˣ = Fintype.card K - 1 := by
  rw [Nat.card_eq_fintype_card]
  have h := card_units_add_one (K := K)
  omega

/-- ★★★★ 奇特征：双非零轨道点数 `= 2(|K| − 1)`。 -/
theorem double_orbit_ncard_odd_pure (h2 : (-1 : K) ≠ 1) {p : K × K}
    (h3 : classOf p = 3) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * (Fintype.card K - 1) := by
  obtain ⟨hb, hc⟩ := (classOf_eq_three_iff p).mp h3
  rw [double_orbit_ncard_odd h2 hb hc, card_units_nat_eq]

/-- ★★★★ 特征 2：双非零轨道点数 `= |K| − 1`。 -/
theorem double_orbit_ncard_char_two_pure (h2 : (-1 : K) = 1) {p : K × K}
    (h3 : classOf p = 3) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = Fintype.card K - 1 := by
  obtain ⟨hb, hc⟩ := (classOf_eq_three_iff p).mp h3
  rw [double_orbit_ncard_char_two h2 hb hc, card_units_nat_eq]

/-- ★★★★ 两支合一：双非零轨道点数 `= if 2 = 0 then |K| − 1 else 2(|K| − 1)`。 -/
theorem double_orbit_ncard_pure {p : K × K} (h3 : classOf p = 3) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) =
      if (2 : K) = 0 then Fintype.card K - 1 else 2 * (Fintype.card K - 1) := by
  split_ifs with h
  · exact double_orbit_ncard_char_two_pure
      ((MUFPF.CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero (K := K)).mpr h) h3
  · exact double_orbit_ncard_odd_pure
      (fun h1 => h ((MUFPF.CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero (K := K)).mp h1)) h3

/-- ★★★★ 纤维同式：`|fullInv` 纤维`| = if 2 = 0 then |K| − 1 else 2(|K| − 1)`。 -/
theorem double_fiber_ncard_pure {p : K × K} (h3 : classOf p = 3) :
    Nat.card ↥{q : K × K | fullInv q = fullInv p} =
      if (2 : K) = 0 then Fintype.card K - 1 else 2 * (Fintype.card K - 1) := by
  rw [fiber_ncard_eq_orbit]
  exact double_orbit_ncard_pure h3

/-- ★★★★ 轨道空间合一：`#轨道 = 3 + if 2 = 0 then (|K| − 1) else (|K| − 1)/2`。 -/
theorem orbit_space_ncard_branch :
    Nat.card (Quotient (ms K)) =
      3 + (if (2 : K) = 0 then Fintype.card K - 1 else (Fintype.card K - 1) / 2) := by
  split_ifs with h
  · exact orbit_space_ncard_char_two
      ((MUFPF.CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero (K := K)).mpr h)
  · exact orbit_space_ncard_odd
      (fun h1 => h ((MUFPF.CharTwoCollapse.neg_one_eq_one_iff_two_eq_zero (K := K)).mp h1))

/-! ## 3. `fullInv` 的像 -/

/-- 双非零块上 `sqInv` 就是乘积的平方。 -/
theorem sqInv_eq_sq_of_double {p : K × K} (h3 : classOf p = 3) :
    sqInv p = (p.1 * p.2) ^ 2 := by
  simp [sqInv, h3]

/-- 双非零块的乘积落在 `Kˣ` 里。 -/
theorem prod_mem_units_of_double {p : K × K} (h3 : classOf p = 3) :
    ∃ z : Kˣ, (z : K) = p.1 * p.2 := by
  obtain ⟨hb, hc⟩ := (classOf_eq_three_iff p).mp h3
  exact ⟨Units.mk0 _ (mul_ne_zero hb hc), rfl⟩

/-- 任一单位都能实现为双非零块的乘积。 -/
theorem exists_class_three_prod (z : Kˣ) :
    ∃ p : K × K, classOf p = 3 ∧ p.1 * p.2 = (z : K) :=
  ⟨((z : K), 1), classOf_double _ (unit_coe_ne_zero z) one_ne_zero, by rw [mul_one]⟩

/-- ★★★★ `fullInv` 的像：退化三支落在 `(i, 0)`（`i ≠ 3`），双非零支落在 `(3, z²)`。 -/
theorem mem_range_fullInv_iff (v : Fin 4 × K) :
    v ∈ Set.range (fullInv (K := K)) ↔
      (v.1 ≠ 3 ∧ v.2 = 0) ∨ (v.1 = 3 ∧ ∃ z : Kˣ, v.2 = (z : K) * (z : K)) := by
  constructor
  · rintro ⟨p, rfl⟩
    by_cases h3 : classOf p = 3
    · right
      refine ⟨h3, ?_⟩
      obtain ⟨z, hz⟩ := prod_mem_units_of_double h3
      refine ⟨z, ?_⟩
      show sqInv p = (z : K) * (z : K)
      rw [sqInv_eq_sq_of_double h3, ← hz, pow_two]
    · left
      refine ⟨?_, ?_⟩
      · show classOf p ≠ 3
        exact h3
      · rw [fullInv_of_degenerate h3]
  · rintro (⟨hne, h0⟩ | ⟨h3v, z, hz⟩)
    · obtain ⟨i, s⟩ := v
      simp only at h0
      subst h0
      fin_cases i
      · refine ⟨((0 : K), (0 : K)), ?_⟩
        have hc0 : classOf ((0 : K), (0 : K)) = (0 : Fin 4) :=
          classOf_zero ((0 : K), (0 : K)) rfl rfl
        rw [fullInv_of_degenerate (by rw [hc0]; decide), hc0]
        simp
      · refine ⟨((0 : K), (1 : K)), ?_⟩
        have hc1 : classOf ((0 : K), (1 : K)) = (1 : Fin 4) :=
          classOf_first ((0 : K), (1 : K)) rfl one_ne_zero
        rw [fullInv_of_degenerate (by rw [hc1]; decide), hc1]
        simp
      · refine ⟨((1 : K), (0 : K)), ?_⟩
        have hc2 : classOf ((1 : K), (0 : K)) = (2 : Fin 4) :=
          classOf_second ((1 : K), (0 : K)) one_ne_zero rfl
        rw [fullInv_of_degenerate (by rw [hc2]; decide), hc2]
        simp
      · exact absurd rfl hne
    · obtain ⟨i, s⟩ := v
      subst h3v
      subst hz
      refine ⟨((z : K), 1), ?_⟩
      have hcl : classOf ((z : K), (1 : K)) = 3 :=
        classOf_double _ (unit_coe_ne_zero z) one_ne_zero
      rw [fullInv, hcl]
      simp [sqInv, hcl, pow_two]

/-- ★★★★ 商的像 = 空间的像（`fullInvQuot_mk` 是 `rfl`）。 -/
theorem fullInvQuot_range_eq :
    Set.range (fullInvQuot (K := K)) = Set.range (fullInv (K := K)) := by
  ext v
  constructor
  · rintro ⟨x, rfl⟩
    induction x using Quotient.inductionOn with
    | h p => exact ⟨p, (fullInvQuot_mk p).symm⟩
  · rintro ⟨p, rfl⟩
    exact ⟨Quotient.mk (ms K) p, by rw [fullInvQuot_mk]⟩

/-- ★★★★ 轨道商 ≃ `fullInv` 的像（闭合 §163.8-1：单射 → 等势）。 -/
noncomputable def fullInvImageEquiv :
    Quotient (ms K) ≃ Set.range (fullInv (K := K)) :=
  Equiv.ofBijective
    (fun x : Quotient (ms K) =>
      ⟨fullInvQuot (K := K) x, by
        rw [← fullInvQuot_range_eq]
        exact Set.mem_range_self x⟩)
    ⟨fun a b hab => fullInvQuot_injective (K := K) (Subtype.ext_iff.mp hab), by
      rintro ⟨v, hv⟩
      rw [← fullInvQuot_range_eq] at hv
      obtain ⟨x, hx⟩ := hv
      exact ⟨x, Subtype.ext hx⟩⟩

/-! ## 判决 -/

/-- 判决合取：轨道点数分支式 ∧ 纤维点数分支式 ∧ 轨道空间分支式 ∧ 像刻画 ∧ 商 ≃ 像。 -/
theorem full_invariant_image_verdict :
    (Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (1 : K))) =
        if (2 : K) = 0 then Fintype.card K - 1 else 2 * (Fintype.card K - 1)) ∧
      (Nat.card ↥{q : K × K | fullInv q = fullInv ((1 : K), (1 : K))} =
        if (2 : K) = 0 then Fintype.card K - 1 else 2 * (Fintype.card K - 1)) ∧
      (Nat.card (Quotient (ms K)) =
        3 + (if (2 : K) = 0 then Fintype.card K - 1 else (Fintype.card K - 1) / 2)) ∧
      (∀ v : Fin 4 × K, v ∈ Set.range (fullInv (K := K)) ↔
        (v.1 ≠ 3 ∧ v.2 = 0) ∨ (v.1 = 3 ∧ ∃ z : Kˣ, v.2 = (z : K) * (z : K))) ∧
      Nonempty (Quotient (ms K) ≃ Set.range (fullInv (K := K))) := by
  have h3 : classOf ((1 : K), (1 : K)) = 3 :=
    classOf_double _ one_ne_zero one_ne_zero
  exact ⟨double_orbit_ncard_pure h3, double_fiber_ncard_pure h3, orbit_space_ncard_branch,
    mem_range_fullInv_iff, ⟨fullInvImageEquiv⟩⟩

end MUFPF.FullInvariantImage
