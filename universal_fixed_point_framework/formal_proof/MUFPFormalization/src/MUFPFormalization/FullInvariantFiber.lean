/-
MUFPF / §164：完全不变量纤维的点数——双非零块上与群等势，故 `= 2|Kˣ|`（奇特征）／`|Kˣ|`（特征 2）。

§163 把 `fullInv` 的纤维与轨道等同（集合层面），但没有数过纤维里有几个点；§162.7-3 把这条
列为「需 `|Kˣ|/2` 型稳定子计算」的开口。本批直接给**显式等势**，不做稳定子抽象：

1. `intUnit_cast_eq_one`：特征 2 下 `ℤˣ` 的像在 `K` 里恒为 `1`（`±1` 塌缩）。
2. ★★★★ `smul_eq_self_iff`：双非零点上「固定该点」的唯一群元是 `1`（须 `(−1 : K) ≠ 1`）。
3. ★★★★ `orbit_equiv_group_of_double`：`Kˣ × ℤˣ ≃ orbit p`——由 2 得单射、`mem_orbit_iff` 得满射。
4. ★★★★ `double_orbit_ncard_odd`：`Nat.card ↥(orbit p) = 2 * Nat.card Kˣ`。
5. ★★★★ `orbit_equiv_units_of_double_char_two`（`(−1 : K) = 1`）：`Kˣ ≃ orbit p`，
   `z ↦ (z, 1) • p`；★★★★ `double_orbit_ncard_char_two`：`Nat.card ↥(orbit p) = Nat.card Kˣ`。
6. ★★★★ `fiber_ncard_eq_orbit`／`double_fiber_ncard_*`：把 §163 的纤维 = 轨道接到计数上。

依赖：§163 `FullInvariant`、§139 `OrbitAction`（`moveK_iff_exists_act`）、§160 `ClassInvariant`
（`smul_fst`／`smul_snd`）、§159 `classOf_eq_three_iff`、§145 `card_units_eq`。
-/

import MUFPFormalization.FullInvariant
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
open MUFPF.SupportClassFun
open MUFPF.ClassInvariant
open MUFPF.FullInvariant

namespace MUFPF.FullInvariantFiber

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 特征 2 下 `ℤˣ` 的像 -/

/-- ★★★ 特征 2 下 `ℤˣ` 在 `K` 里的像恒为 `1`（`±1` 塌缩）。 -/
theorem intUnit_cast_eq_one (h2 : (-1 : K) = 1) (e : ℤˣ) : ((e : ℤ) : K) = 1 := by
  rcases Int.isUnit_eq_one_or e.isUnit with he | he
  · rw [he]
    push_cast
    ring
  · rw [he]
    simpa using h2

/-- 特征 2 下 `ℤˣ` 的像不改变任何坐标。 -/
theorem intUnit_cast_mul_eq_self (h2 : (-1 : K) = 1) (e : ℤˣ) (x : K) :
    ((e : ℤ) : K) * x = x := by
  rw [intUnit_cast_eq_one h2 e, one_mul]

/-! ## 双非零点上「固定该点」的唯一群元 -/

/-- 作用在坐标上的显式公式（`smul_fst`／`smul_snd` 的 `Prod` 版）。 -/
theorem smul_prod_eq (g : Kˣ × ℤˣ) (p : K × K) :
    g • p = (((g.2 : ℤ) : K) * ((g.1 : K) * p.1), p.2 / (g.1 : K)) := by
  refine Prod.ext ?_ ?_
  · rw [smul_fst]
  · rw [smul_snd]

/-- ★★★★ 双非零块上，固定该点的群元只有 `1`（奇特征；特征 2 时 `(1,−1)` 也固定）。 -/
theorem smul_eq_self_iff (h2 : (-1 : K) ≠ 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) (g : Kˣ × ℤˣ) : g • p = p ↔ g = 1 := by
  constructor
  · intro h
    have hsnd : p.2 / (g.1 : K) = p.2 := by
      have hh := congrArg Prod.snd h
      rw [smul_snd] at hh
      exact hh
    have hfst : ((g.2 : ℤ) : K) * ((g.1 : K) * p.1) = p.1 := by
      have hh := congrArg Prod.fst h
      rw [smul_fst] at hh
      exact hh
    have hz : (g.1 : K) = 1 := by
      have hh : p.2 = p.2 * (g.1 : K) := (div_eq_iff (Units.ne_zero g.1)).mp hsnd
      have hc' : p.2 * 1 = p.2 * (g.1 : K) := by rw [mul_one]; exact hh
      exact (mul_left_cancel₀ hc hc').symm
    have hfst' : ((g.2 : ℤ) : K) * p.1 = p.1 := by
      have hh := hfst
      rw [hz, one_mul] at hh
      exact hh
    have hK : ((g.2 : ℤ) : K) = 1 :=
      mul_right_cancel₀ hb (by rw [hfst', one_mul])
    rcases Int.isUnit_eq_one_or g.2.isUnit with he | he
    · exact Prod.ext (Units.ext hz) (Units.ext he)
    · have hneg : ((g.2 : ℤ) : K) = (-1 : K) := by
        rw [he]
        norm_num
      have hcontra : (-1 : K) = 1 := by
        rw [← hneg, hK]
      exact absurd hcontra h2
  · intro h
    subst h
    exact one_smul (Kˣ × ℤˣ) p

/-! ## 奇特征：与整个作用群等势 -/

/-- ★★★★ `Kˣ × ℤˣ ≃ orbit p`（双非零点，奇特征）。 -/
noncomputable def orbit_equiv_group_of_double (h2 : (-1 : K) ≠ 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    (Kˣ × ℤˣ) ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) p) := by
  refine Equiv.ofBijective
    (fun g => ⟨g • p, MulAction.mem_orbit_iff.mpr ⟨g, rfl⟩⟩) ⟨?_, ?_⟩
  · intro g g' hgg
    have hval : g • p = g' • p := congrArg Subtype.val hgg
    have hstep : (g'⁻¹ * g) • p = p := by
      have h1 : (g'⁻¹ * g) • p = (g'⁻¹ * g') • p := by
        rw [mul_smul, mul_smul]
        exact congrArg (fun q => (g'⁻¹ : Kˣ × ℤˣ) • q) hval
      simpa using h1
    have hone : g'⁻¹ * g = 1 := (smul_eq_self_iff h2 hb hc (g'⁻¹ * g)).mp hstep
    calc g = g' * (g'⁻¹ * g) := by group
      _ = g' := by rw [hone, mul_one]
  · rintro ⟨q, hq⟩
    obtain ⟨g, hg⟩ := MulAction.mem_orbit_iff.mp hq
    exact ⟨g, Subtype.ext hg⟩

/-- ★★★★ 双非零轨道点数 `= 2|Kˣ|`（奇特征）。 -/
theorem double_orbit_ncard_odd (h2 : (-1 : K) ≠ 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * Nat.card Kˣ := by
  rw [← Nat.card_congr (orbit_equiv_group_of_double h2 hb hc), Nat.card_prod]
  have hZ : Nat.card ℤˣ = 2 := by
    rw [Nat.card_eq_fintype_card]
    decide
  rw [hZ, Nat.mul_comm]

/-- 双非零块上的固定子群是平凡的（奇特征）：其成员只可能是 `1`。 -/
theorem double_stab_subsingleton (h2 : (-1 : K) ≠ 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) {g : Kˣ × ℤˣ}
    (hg : g ∈ MulAction.stabilizer (Kˣ × ℤˣ) p) : g = 1 :=
  (smul_eq_self_iff h2 hb hc g).mp hg

/-! ## 特征 2：与 `Kˣ` 等势 -/

/-- ★★★★ `Kˣ ≃ orbit p`（双非零点，特征 2），`z ↦ (z, 1) • p`。 -/
noncomputable def orbit_equiv_units_of_double_char_two (h2 : (-1 : K) = 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    Kˣ ≃ ↥(MulAction.orbit (Kˣ × ℤˣ) p) := by
  refine Equiv.ofBijective
    (fun z => ⟨(z, (1 : ℤˣ)) • p, MulAction.mem_orbit_iff.mpr ⟨(z, 1), rfl⟩⟩) ⟨?_, ?_⟩
  · intro z z' hzz
    have hval : (z, (1 : ℤˣ)) • p = (z', (1 : ℤˣ)) • p := congrArg Subtype.val hzz
    have hfst : (z : K) * p.1 = (z' : K) * p.1 := by
      have hh := congrArg Prod.fst hval
      rw [smul_fst, smul_fst] at hh
      simpa using hh
    exact Units.ext (mul_right_cancel₀ hb hfst)
  · rintro ⟨q, hq⟩
    obtain ⟨g, hg⟩ := MulAction.mem_orbit_iff.mp hq
    refine ⟨g.1, Subtype.ext ?_⟩
    have h1 : ((g.1, (1 : ℤˣ)) • p) = g • p := by
      have hL : ((g.1, (1 : ℤˣ)) • p) = ((g.1 : K) * p.1, p.2 / (g.1 : K)) := by
        rw [smul_prod_eq, intUnit_cast_eq_one h2 (1 : ℤˣ), one_mul]
      have hR : g • p = ((g.1 : K) * p.1, p.2 / (g.1 : K)) := by
        rw [smul_prod_eq, intUnit_cast_eq_one h2 g.2, one_mul]
      rw [hL, hR]
    show ((g.1, (1 : ℤˣ)) • p) = q
    rw [h1, hg]

/-- ★★★★ 双非零轨道点数 `= |Kˣ|`（特征 2）。 -/
theorem double_orbit_ncard_char_two (h2 : (-1 : K) = 1) {p : K × K}
    (hb : p.1 ≠ 0) (hc : p.2 ≠ 0) :
    Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = Nat.card Kˣ :=
  Nat.card_congr (orbit_equiv_units_of_double_char_two h2 hb hc).symm

/-! ## 纤维 = 轨道（接 §163），再数点数 -/

/-- ★★★★ `fullInv` 的纤维就是轨道。 -/
theorem fiber_eq_orbit (p : K × K) :
    {q : K × K | fullInv q = fullInv p} = MulAction.orbit (Kˣ × ℤˣ) p := by
  ext q
  constructor
  · intro hq
    have hms : (ms K).r p q := (ms_iff_fullInv_eq p q).mpr hq.symm
    obtain ⟨g, hg⟩ := (MUFPF.OrbitAction.moveK_iff_exists_act p.1 p.2 q.1 q.2).mp hms
    exact MulAction.mem_orbit_iff.mpr ⟨g, hg⟩
  · intro hq
    obtain ⟨g, hg⟩ := MulAction.mem_orbit_iff.mp hq
    have hms : (ms K).r p q :=
      (MUFPF.OrbitAction.moveK_iff_exists_act p.1 p.2 q.1 q.2).mpr ⟨g, hg⟩
    exact ((ms_iff_fullInv_eq p q).mp hms).symm

/-- ★★★★ 纤维点数 = 轨道点数。 -/
theorem fiber_ncard_eq_orbit (p : K × K) :
    Nat.card ↥{q : K × K | fullInv q = fullInv p}
      = Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) := by
  rw [fiber_eq_orbit]

/-- ★★★★ 双非零块的纤维点数 `= 2|Kˣ|`（奇特征）。 -/
theorem double_fiber_ncard_odd (h2 : (-1 : K) ≠ 1) {p : K × K}
    (h3 : classOf p = 3) :
    Nat.card ↥{q : K × K | fullInv q = fullInv p} = 2 * Nat.card Kˣ := by
  rw [fiber_ncard_eq_orbit]
  exact double_orbit_ncard_odd h2 ((classOf_eq_three_iff p).mp h3).1
    ((classOf_eq_three_iff p).mp h3).2

/-- ★★★★ 双非零块的纤维点数 `= |Kˣ|`（特征 2）。 -/
theorem double_fiber_ncard_char_two (h2 : (-1 : K) = 1) {p : K × K}
    (h3 : classOf p = 3) :
    Nat.card ↥{q : K × K | fullInv q = fullInv p} = Nat.card Kˣ := by
  rw [fiber_ncard_eq_orbit]
  exact double_orbit_ncard_char_two h2 ((classOf_eq_three_iff p).mp h3).1
    ((classOf_eq_three_iff p).mp h3).2

/-! ## 判决 -/

/-- 判决合取：两类等势 ∧ 两条点数公式 ∧ 纤维 = 轨道。 -/
theorem fiber_card_verdict :
    (∀ (_h2 : (-1 : K) ≠ 1) {p : K × K}, p.1 ≠ 0 → p.2 ≠ 0 →
      Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = 2 * Nat.card Kˣ) ∧
      (∀ (_h2 : (-1 : K) = 1) {p : K × K}, p.1 ≠ 0 → p.2 ≠ 0 →
        Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p) = Nat.card Kˣ) ∧
      (∀ p : K × K, {q : K × K | fullInv q = fullInv p}
        = MulAction.orbit (Kˣ × ℤˣ) p) ∧
      (∀ p : K × K, Nat.card ↥{q : K × K | fullInv q = fullInv p}
        = Nat.card ↥(MulAction.orbit (Kˣ × ℤˣ) p)) :=
  ⟨fun h2 _ => double_orbit_ncard_odd h2, fun h2 _ => double_orbit_ncard_char_two h2,
    fiber_eq_orbit, fiber_ncard_eq_orbit⟩

end MUFPF.FullInvariantFiber
