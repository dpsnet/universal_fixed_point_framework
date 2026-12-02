/-
MUFPF / §160：支撑分类在轨道作用下的不变性——`classOf` 是轨道不变量并下沉到轨道商。

§159 给出 `classOf : K × K → Fin 4`（纯 `def`，可计算）与其四条纤维。§139 给出作用
`(z, ε) • (b, c) = (ε * (z * b), c / z)`，§157 证明轨道就是 `moveK` 的等价类。两批之间缺口：
`classOf` 是否**在作用下不变**？若不不变，它只是坐标上的划分，不是轨道不变量。

本批补上四件事：

1. 坐标律 `smul_fst`／`smul_snd`，以及两条**零点判据的传递**：
   `(g • p).1 = 0 ↔ p.1 = 0`、`(g • p).2 = 0 ↔ p.2 = 0`（关键：单位与 `±1` 都非零）。
2. ★★★★ `tagOf_smul`／`classOf_smul`：`classOf (g • p) = classOf p`——分类是**作用不变量**。
3. ★★★★ `classOf_eq_of_moveK`／`classOf_eq_of_ms`：同轨道 ⟹ 同类；
   `orbit_subset_fiber`：每条轨道整条落在同一个类纤维里（纤维 = 整轨道的并）。
4. 下沉到轨道商：`classOfQuot : Quotient (ms K) → Fin 4`（`Quotient.lift`）+
   `classOfQuot_mk` + ★★★★ `classOfQuot_surjective`（四类都有代表点 `(0,0)`／`(0,1)`／`(1,0)`／`(1,1)`）。
   另给 `classOf_coarser_than_orbit`：双非零块里「同类但不同轨道」的条件式反例——分类**严格粗于**轨道标签，
   不能反过来当完全不变量用（正面结论见 §150–§151 的 `orbitLabel`）。

前提只需 `[Field K] [DecidableEq K]`（**不需要** `[Fintype K]`：本批全是逐点命题，不计数）。

依赖：§139 `OrbitAction`、§159 `SupportClassFun`（含 §155 `SupportCardPartition`）。
-/

import MUFPFormalization.OrbitAction
import MUFPFormalization.SupportClassFun
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
-- `classOf`／`tagOf` 由本节（§159）提供，放在最后 open 以免被 §129 的同名符号遮住。
open MUFPF.SupportClassFun

namespace MUFPF.ClassInvariant

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 坐标律与非零性 -/

/-- 作用的第一坐标：`(g • p).1 = ε * (z * p.1)`。 -/
theorem smul_fst (g : Kˣ × ℤˣ) (p : K × K) :
    (g • p).1 = (((g.2 : ℤ) : K)) * ((g.1 : K) * p.1) := rfl

/-- 作用的第二坐标：`(g • p).2 = p.2 / z`。 -/
theorem smul_snd (g : Kˣ × ℤˣ) (p : K × K) : (g • p).2 = p.2 / (g.1 : K) := rfl

/-- 单位在域中的像非零。 -/
theorem unit_coe_ne_zero (z : Kˣ) : (z : K) ≠ 0 := by
  intro h0
  have h1 : (z : K) * (((z⁻¹ : Kˣ)) : K) = 1 := by
    simp
  rw [h0, zero_mul] at h1
  exact one_ne_zero h1.symm

/-- `ℤˣ` 在域中的像非零（`ℤˣ = {±1}`，平方为 `1`）。 -/
theorem intUnit_coe_ne_zero (e : ℤˣ) : (((e : ℤ) : K)) ≠ 0 := by
  intro h0
  have hs : (e : ℤ) * (e : ℤ) = 1 := by
    simpa using congrArg (fun u : ℤˣ => (u : ℤ)) (Int.units_mul_self e)
  have hc : (((e : ℤ) : K)) * (((e : ℤ) : K)) = 1 := by
    rw [← Int.cast_mul, hs]
    norm_num
  rw [h0, zero_mul] at hc
  exact zero_ne_one hc

/-! ## 零点判据的传递 -/

/-- ★★★★ 第一坐标为 `0` 是作用不变量。 -/
theorem smul_fst_eq_zero_iff (g : Kˣ × ℤˣ) (p : K × K) : (g • p).1 = 0 ↔ p.1 = 0 := by
  rw [smul_fst]
  constructor
  · intro h
    rcases mul_eq_zero.mp h with h1 | h2
    · exact absurd h1 (intUnit_coe_ne_zero g.2)
    · rcases mul_eq_zero.mp h2 with h3 | h4
      · exact absurd h3 (unit_coe_ne_zero g.1)
      · exact h4
  · intro h
    rw [h, mul_zero, mul_zero]

/-- ★★★★ 第二坐标为 `0` 是作用不变量。 -/
theorem smul_snd_eq_zero_iff (g : Kˣ × ℤˣ) (p : K × K) : (g • p).2 = 0 ↔ p.2 = 0 := by
  rw [smul_snd, div_eq_zero_iff]
  constructor
  · rintro (h | h)
    · exact h
    · exact absurd h (unit_coe_ne_zero g.1)
  · intro h
    exact Or.inl h

/-! ## 分类是不变量 -/

/-- ★★★★ `tagOf` 在作用下不变。 -/
theorem tagOf_smul (g : Kˣ × ℤˣ) (p : K × K) : tagOf (g • p) = tagOf p := by
  simp only [tagOf, smul_fst_eq_zero_iff, smul_snd_eq_zero_iff]

/-- ★★★★ `classOf` 在作用下不变：支撑分类是**作用不变量**。 -/
theorem classOf_smul (g : Kˣ × ℤˣ) (p : K × K) : classOf (g • p) = classOf p := by
  refine Fin.ext ?_
  rw [classOf_val, classOf_val, tagOf_smul]

/-- ★★★★ 同轨道 ⟹ 同类（`moveK` 版）。 -/
theorem classOf_eq_of_moveK {p q : K × K} (h : MUFPF.ZeroClassFieldGeneric.moveK p.1 p.2 q.1 q.2) :
    classOf p = classOf q := by
  obtain ⟨g, hg⟩ := (MUFPF.OrbitAction.moveK_iff_exists_act p.1 p.2 q.1 q.2).mp h
  have h2 : classOf p = classOf (g • p) := (classOf_smul g p).symm
  rw [h2, hg]

/-- ★★★★ 同轨道 ⟹ 同类（`ms` 版）。 -/
theorem classOf_eq_of_ms {p q : K × K} (h : (ms K).r p q) : classOf p = classOf q :=
  classOf_eq_of_moveK h

/-- ★★★★ 轨道整条落在同一个类纤维里（纤维 = 整轨道的并）。 -/
theorem orbit_subset_fiber {i : Fin 4} {p : K × K} (h : classOf p = i) :
    MulAction.orbit (Kˣ × ℤˣ) p ⊆ {q : K × K | classOf q = i} := by
  intro q hq
  have hq' : q ∈ MulAction.orbit (Kˣ × ℤˣ) p := hq
  rw [MulAction.mem_orbit_iff] at hq'
  obtain ⟨g, hg⟩ := hq'
  show classOf q = i
  rw [← hg, classOf_smul]
  exact h

/-- 零点类只含零点：`classOf p = 0 ↔ p = 0`。 -/
theorem classOf_eq_zero_iff_eq_zero (p : K × K) :
    classOf p = 0 ↔ p = ((0 : K), (0 : K)) := by
  rw [classOf_eq_zero_iff]
  constructor
  · rintro ⟨h1, h2⟩
    exact Prod.ext h1 h2
  · intro h
    rw [h]
    exact ⟨rfl, rfl⟩

/-! ## 下沉到轨道商 -/

/-- ★★★★ 分类下沉到轨道商：`classOfQuot : Quotient (ms K) → Fin 4`。 -/
def classOfQuot : Quotient (ms K) → Fin 4 :=
  Quotient.lift (fun p : K × K => classOf p) (fun _ _ h => classOf_eq_of_ms h)

/-- 商上的分类在代表点上求值（`rfl`）。 -/
@[simp]
theorem classOfQuot_mk (p : K × K) : classOfQuot (Quotient.mk (ms K) p) = classOf p := rfl

/-- ★★★★ 商上的分类满射到 `Fin 4`：四类各有代表点。 -/
theorem classOfQuot_surjective : Function.Surjective (classOfQuot (K := K)) := by
  intro i
  fin_cases i
  · refine ⟨Quotient.mk (ms K) ((0 : K), (0 : K)), ?_⟩
    rw [classOfQuot_mk]
    exact classOf_zero (0, 0) rfl rfl
  · refine ⟨Quotient.mk (ms K) ((0 : K), (1 : K)), ?_⟩
    rw [classOfQuot_mk]
    exact classOf_first (0, 1) rfl one_ne_zero
  · refine ⟨Quotient.mk (ms K) ((1 : K), (0 : K)), ?_⟩
    rw [classOfQuot_mk]
    exact classOf_second (1, 0) one_ne_zero rfl
  · refine ⟨Quotient.mk (ms K) ((1 : K), (1 : K)), ?_⟩
    rw [classOfQuot_mk]
    exact classOf_double (1, 1) one_ne_zero one_ne_zero

/-! ## 分类严格粗于轨道标签 -/

/-- ★★★★ 双非零块里「同类但不同轨道」：分类是轨道标签的**严格粗化**，
故 `classOf` 不能反过来当完全不变量。 -/
theorem classOf_coarser_than_orbit {p q : K × K}
    (hp1 : p.1 ≠ 0) (hp2 : p.2 ≠ 0) (hq1 : q.1 ≠ 0) (hq2 : q.2 ≠ 0)
    (h : (q.1 * q.2) ^ 2 ≠ (p.1 * p.2) ^ 2) :
    classOf p = classOf q ∧ ¬ (ms K).r p q := by
  have hpc : classOf p = 3 := classOf_double p hp1 hp2
  have hqc : classOf q = 3 := classOf_double q hq1 hq2
  refine ⟨hpc.trans hqc.symm, ?_⟩
  intro hms
  have hsq : (q.1 * q.2) ^ 2 = (p.1 * p.2) ^ 2 :=
    (MUFPF.FieldOrbitComplete.moveK_iff_sq_of_ne (mul_ne_zero hp1 hp2)
      (mul_ne_zero hq1 hq2)).mp hms
  exact h hsq

/-- 双非零块同类：`classOf p = classOf q = 3` 的显式呈现。 -/
theorem classOf_double_eq {p : K × K} (h1 : p.1 ≠ 0) (h2 : p.2 ≠ 0) : classOf p = 3 :=
  classOf_double p h1 h2

/-! ## 判决 -/

/-- 判决合取：作用不变 ∧ 轨道内常值 ∧ 零点类唯一 ∧ 下沉满射。 -/
theorem class_invariant_verdict :
    (∀ (g : Kˣ × ℤˣ) (p : K × K), classOf (g • p) = classOf p) ∧
      (∀ p q : K × K, MUFPF.ZeroClassFieldGeneric.moveK p.1 p.2 q.1 q.2 → classOf p = classOf q) ∧
      (∀ p : K × K, classOf p = 0 ↔ p = ((0 : K), (0 : K))) ∧
      Function.Surjective (classOfQuot (K := K)) :=
  ⟨classOf_smul, fun _ _ h => classOf_eq_of_moveK h, classOf_eq_zero_iff_eq_zero,
    classOfQuot_surjective⟩

end MUFPF.ClassInvariant
