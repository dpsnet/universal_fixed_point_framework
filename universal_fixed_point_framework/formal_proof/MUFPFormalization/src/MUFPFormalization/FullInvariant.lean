/-
MUFPF / §163：完全不变量的显式形式——`(classOf, 平方积)` 恰把轨道分开。

§159–§162 得到的是「分类 `classOf : K × K → Fin 4` 在退化部分完全、在双非零块粗化」，
以及三+双的计数。剩下的一步是把它收束成一个**单一映射**，其纤维恰是轨道：

`fullInv p := (classOf p, sqInv p)`，其中 `sqInv p := if classOf p = 3 then (p.1 * p.2)^2 else 0`。

平方只在双非零块生效，因为在那里它才是作用不变量（退化块上 `(bc)² ≡ 0`，无信息）。

1. `smul_prod`／`smul_prod_sq`：`(g • p).1 * (g • p).2 = ε · (p.1 * p.2)`，故平方不变（`ε = ±1`）。
2. ★★★★ `sqInv_smul`、★★★★ `fullInv_smul`：完全不变量是作用不变量。
3. ★★★★ `ms_iff_fullInv_eq`：`(ms K).r p q ↔ fullInv p = fullInv q`——**纤维 = 轨道**。
4. ★★★★ `fullInvQuot_injective`：下沉到轨道商后仍单射，即轨道空间嵌入 `Fin 4 × K`。

依赖：§162 `OrbitFiberCard`（间接带 §161／§160）、§130 `moveK_iff_sq_of_ne`、§139 `OrbitAction`。
-/

import MUFPFormalization.OrbitFiberCard
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
open MUFPF.SupportClassFun
open MUFPF.ClassInvariant

namespace MUFPF.FullInvariant

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 作用下的乘积与平方 -/

/-- ★★★ 作用的乘积律：`(g • p).1 * (g • p).2 = ε * (p.1 * p.2)`。 -/
theorem smul_prod (g : Kˣ × ℤˣ) (p : K × K) :
    (g • p).1 * (g • p).2 = (((g.2 : ℤ) : K)) * (p.1 * p.2) := by
  have hz : ((g.1 : K)) ≠ 0 := Units.ne_zero g.1
  show ((((g.2 : ℤ) : K) * ((g.1 : K) * p.1)) * (p.2 / (g.1 : K)))
      = (((g.2 : ℤ) : K)) * (p.1 * p.2)
  field_simp

/-- ★★★ 作用的乘积平方不变（`ε = ±1`）。 -/
theorem smul_prod_sq (g : Kˣ × ℤˣ) (p : K × K) :
    ((g • p).1 * (g • p).2) ^ 2 = (p.1 * p.2) ^ 2 := by
  rw [smul_prod]
  rcases Int.isUnit_eq_one_or (g.2.isUnit) with h | h
  · rw [h]
    push_cast
    ring
  · rw [h]
    push_cast
    ring

/-! ## 平方型完全不变量 -/

/-- 平方型读数：只在双非零块上生效，其余为 `0`。 -/
def sqInv (p : K × K) : K := if classOf p = 3 then (p.1 * p.2) ^ 2 else 0

/-- 完全不变量：`(支撑分类, 平方积)`。 -/
def fullInv (p : K × K) : Fin 4 × K := (classOf p, sqInv p)

/-- 双非零块上的平方型读数就是平方积。 -/
theorem sqInv_of_double {p : K × K} (h : classOf p = 3) :
    sqInv p = (p.1 * p.2) ^ 2 := by
  unfold sqInv
  split_ifs with h'
  · rfl
  · exact absurd h h'

/-- 退化部分上平方型读数恒为 `0`。 -/
theorem sqInv_of_degenerate {p : K × K} (h : classOf p ≠ 3) : sqInv p = 0 := by
  unfold sqInv
  split_ifs with h'
  · exact absurd h' h
  · rfl

/-- ★★★★ `sqInv` 是作用不变量。 -/
theorem sqInv_smul (g : Kˣ × ℤˣ) (p : K × K) : sqInv (g • p) = sqInv p := by
  unfold sqInv
  rw [classOf_smul]
  split_ifs with h
  · rw [smul_prod_sq]
  · rfl

/-- ★★★★ 同轨道 ⟹ `sqInv` 相等。 -/
theorem sqInv_eq_of_ms {p q : K × K} (h : (ms K).r p q) : sqInv p = sqInv q := by
  obtain ⟨g, hg⟩ := (MUFPF.OrbitAction.moveK_iff_exists_act p.1 p.2 q.1 q.2).mp h
  have h2 : g • p = q := hg
  rw [← h2, sqInv_smul]

/-- ★★★★ 完全不变量是作用不变量。 -/
theorem fullInv_smul (g : Kˣ × ℤˣ) (p : K × K) : fullInv (g • p) = fullInv p := by
  unfold fullInv
  rw [classOf_smul, sqInv_smul]

/-! ## 纤维 = 轨道 -/

/-- ★★★★ 可移动 ⟺ 完全不变量相等。 -/
theorem ms_iff_fullInv_eq (p q : K × K) : (ms K).r p q ↔ fullInv p = fullInv q := by
  constructor
  · intro h
    unfold fullInv
    rw [classOf_eq_of_ms h, sqInv_eq_of_ms h]
  · intro h
    have hcls : classOf p = classOf q := congrArg Prod.fst h
    have hsq : sqInv p = sqInv q := congrArg Prod.snd h
    by_cases h3 : classOf p = 3
    · have h3' : classOf q = 3 := by rw [← hcls]; exact h3
      have hp : p.1 * p.2 ≠ 0 :=
        mul_ne_zero ((classOf_eq_three_iff p).mp h3).1 ((classOf_eq_three_iff p).mp h3).2
      have hq : q.1 * q.2 ≠ 0 :=
        mul_ne_zero ((classOf_eq_three_iff q).mp h3').1 ((classOf_eq_three_iff q).mp h3').2
      have hsq' : (q.1 * q.2) ^ 2 = (p.1 * p.2) ^ 2 := by
        rw [← sqInv_of_double h3', ← sqInv_of_double h3]
        exact hsq.symm
      exact (MUFPF.FieldOrbitComplete.moveK_iff_sq_of_ne hp hq).mpr hsq'
    · exact (MUFPF.SingleOrbitClass.degenerate_class_iff h3).mp hcls

/-- 纤维 = 轨道（等价陈述）。 -/
theorem fullInv_eq_iff_ms (p q : K × K) : fullInv p = fullInv q ↔ (ms K).r p q :=
  (ms_iff_fullInv_eq p q).symm

/-- 退化部分的完全不变量形如 `(类标签, 0)`。 -/
theorem fullInv_of_degenerate {p : K × K} (h : classOf p ≠ 3) :
    fullInv p = (classOf p, 0) := by
  unfold fullInv
  rw [sqInv_of_degenerate h]

/-! ## 下沉到轨道商 -/

/-- ★★★★ 完全不变量下沉到轨道商。 -/
noncomputable def fullInvQuot (K : Type u) [Field K] [Fintype K] [DecidableEq K] :
    Quotient (ms K) → Fin 4 × K :=
  Quotient.lift fullInv (fun p q h => (ms_iff_fullInv_eq p q).mp h)

/-- 下沉后的读数与代表点一致。 -/
theorem fullInvQuot_mk (p : K × K) : fullInvQuot K (Quotient.mk (ms K) p) = fullInv p := rfl

/-- ★★★★ 下沉后仍单射：轨道空间嵌入 `Fin 4 × K`。 -/
theorem fullInvQuot_injective : Function.Injective (fullInvQuot (K := K)) := by
  intro a b hab
  induction a using Quotient.inductionOn with
  | h p =>
    induction b using Quotient.inductionOn with
    | h q =>
      exact Quotient.sound ((ms_iff_fullInv_eq p q).mpr hab)

/-! ## 判决 -/

/-- 判决合取：不变量性 ∧ 纤维 = 轨道 ∧ 退化形 ∧ 商上单射。 -/
theorem full_invariant_verdict :
    (∀ (g : Kˣ × ℤˣ) (p : K × K), fullInv (g • p) = fullInv p) ∧
      (∀ p q : K × K, (ms K).r p q ↔ fullInv p = fullInv q) ∧
      (∀ p : K × K, classOf p ≠ 3 → fullInv p = (classOf p, 0)) ∧
      Function.Injective (fullInvQuot (K := K)) :=
  ⟨fullInv_smul, ms_iff_fullInv_eq, fun _ h => fullInv_of_degenerate h, fullInvQuot_injective⟩

end MUFPF.FullInvariant
