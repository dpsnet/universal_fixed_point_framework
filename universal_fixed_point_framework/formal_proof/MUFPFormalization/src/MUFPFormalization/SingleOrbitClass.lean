/-
MUFPF / §161：三个退化类是单条轨道——分类在退化部分上**完全**。

§160 证明 `classOf` 是作用不变量（同类 ⇐ 同轨道），并给出「同类 ⇏ 同轨道」的条件式反例（双非零块）。
自然的下一个问题是：**在哪一部分上它反过来成立**？本批给出答案并把它写成集合等式：

1. ★★★★ `orbit_zero_eq_fiber`：`orbit (0,0) = {p | classOf p = 0}`；
   ★★★★ `orbit_first_eq_fiber`：`orbit (0,1) = {p | classOf p = 1}`；
   ★★★★ `orbit_second_eq_fiber`：`orbit (1,0) = {p | classOf p = 2}`——三个退化类各是**一条**轨道。
2. 逐点版：`class_zero_single`／`class_first_single`／`class_second_single`：
   同类（`0/1/2`）⟹ 同轨道。构造性证明：第一轴取 `z = c / d`，第二轴取 `z = b' / b`。
3. ★★★★ `degenerate_class_iff`：`classOf p ≠ 3 → (classOf p = classOf q ↔ (ms K).r p q)`。
   即**分类恰在退化部分上是完全不变量**，在双非零块上严格粗化（§160 `classOf_coarser_than_orbit`）。
4. `classOf_mem_degenerate`：`classOf p ≠ 3 ↔ classOf p ∈ {0,1,2}`。

依赖：§160 `ClassInvariant`（不变性、`orbit_subset_fiber`）、§139 `OrbitAction`（`moveK_iff_exists_act`）。
-/

import MUFPFormalization.ClassInvariant
import Mathlib.Tactic

set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

open MUFPF.SupportCardPartition
open MUFPF.FieldOrbitComplete
-- §159 的 `classOf` 在此命名空间；不 open `ZeroClassFieldGeneric`（§129 有同名 `classOf`）。
open MUFPF.SupportClassFun
open MUFPF.ClassInvariant

namespace MUFPF.SingleOrbitClass

universe u

variable {K : Type u} [Field K] [Fintype K] [DecidableEq K]

/-! ## 两条轴上的显式移动 -/

/-- 第一轴上任意两点可移动：取 `z = c / d`。 -/
theorem first_axis_move {c d : K} (hc : c ≠ 0) (hd : d ≠ 0) :
    MUFPF.ZeroClassFieldGeneric.moveK 0 c 0 d := by
  refine ⟨c / d, div_ne_zero hc hd, Or.inl ⟨?_, ?_⟩⟩
  · simp
  · show d = c / (c / d)
    field_simp

/-- 第二轴上任意两点可移动：取 `z = b' / b`。 -/
theorem second_axis_move {b b' : K} (hb : b ≠ 0) (hb' : b' ≠ 0) :
    MUFPF.ZeroClassFieldGeneric.moveK b 0 b' 0 := by
  refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
  · show b' = b' / b * b
    field_simp
  · simp

/-! ## 逐点：退化类内同类 ⟹ 同轨道 -/

/-- ★★★★ 零点类只有一点，故同类即同轨道。 -/
theorem class_zero_single {p q : K × K} (hp : classOf p = 0) (hq : classOf q = 0) :
    (ms K).r p q := by
  rw [classOf_eq_zero_iff_eq_zero] at hp hq
  rw [hp, hq]

/-- ★★★★ 第一轴类内同类 ⟹ 同轨道。 -/
theorem class_first_single {p q : K × K} (hp : classOf p = 1) (hq : classOf q = 1) :
    (ms K).r p q := by
  obtain ⟨hp1, hp2⟩ := (classOf_eq_one_iff p).mp hp
  obtain ⟨hq1, hq2⟩ := (classOf_eq_one_iff q).mp hq
  have hm := first_axis_move hp2 hq2
  change MUFPF.ZeroClassFieldGeneric.moveK p.1 p.2 q.1 q.2
  rw [hp1, hq1]
  exact hm

/-- ★★★★ 第二轴类内同类 ⟹ 同轨道。 -/
theorem class_second_single {p q : K × K} (hp : classOf p = 2) (hq : classOf q = 2) :
    (ms K).r p q := by
  obtain ⟨hp1, hp2⟩ := (classOf_eq_two_iff p).mp hp
  obtain ⟨hq1, hq2⟩ := (classOf_eq_two_iff q).mp hq
  have hm := second_axis_move hp1 hq1
  change MUFPF.ZeroClassFieldGeneric.moveK p.1 p.2 q.1 q.2
  rw [hp2, hq2]
  exact hm

/-! ## 集合等式：三个退化类 = 三条轨道 -/

/-- `classOf p ≠ 3` 的三分。 -/
theorem classOf_mem_degenerate {p : K × K} (h3 : classOf p ≠ 3) :
    classOf p = 0 ∨ classOf p = 1 ∨ classOf p = 2 := by
  generalize hi : classOf p = i
  fin_cases i <;> simp_all

/-- ★★★★ 零点类恰是原点的一条轨道。 -/
theorem orbit_zero_eq_fiber :
    MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)) = {p : K × K | classOf p = 0} := by
  refine Set.eq_of_subset_of_subset ?_ ?_
  · intro q hq
    exact orbit_subset_fiber (classOf_zero (0, 0) rfl rfl) hq
  · intro q hq
    have hq0 : classOf q = 0 := hq
    rw [classOf_eq_zero_iff_eq_zero] at hq0
    rw [MulAction.mem_orbit_iff]
    refine ⟨((1 : Kˣ), (1 : ℤˣ)), ?_⟩
    show MUFPF.OrbitAction.act ((1 : Kˣ), (1 : ℤˣ)) (0, 0) = q
    rw [hq0]
    exact MUFPF.OrbitAction.act_zero _

/-- ★★★★ 第一轴类恰是 `(0,1)` 的一条轨道。 -/
theorem orbit_first_eq_fiber :
    MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)) = {p : K × K | classOf p = 1} := by
  refine Set.eq_of_subset_of_subset ?_ ?_
  · intro q hq
    exact orbit_subset_fiber (classOf_first (0, 1) rfl one_ne_zero) hq
  · intro q hq
    have hq1 : classOf q = 1 := hq
    have hm : (ms K).r ((0 : K), (1 : K)) q :=
      class_first_single (classOf_first (0, 1) rfl one_ne_zero) hq1
    rw [MulAction.mem_orbit_iff]
    obtain ⟨g, hg⟩ :=
      (MUFPF.OrbitAction.moveK_iff_exists_act 0 1 q.1 q.2).mp hm
    exact ⟨g, hg⟩

/-- ★★★★ 第二轴类恰是 `(1,0)` 的一条轨道。 -/
theorem orbit_second_eq_fiber :
    MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K)) = {p : K × K | classOf p = 2} := by
  refine Set.eq_of_subset_of_subset ?_ ?_
  · intro q hq
    exact orbit_subset_fiber (classOf_second (1, 0) one_ne_zero rfl) hq
  · intro q hq
    have hq2 : classOf q = 2 := hq
    have hm : (ms K).r ((1 : K), (0 : K)) q :=
      class_second_single (classOf_second (1, 0) one_ne_zero rfl) hq2
    rw [MulAction.mem_orbit_iff]
    obtain ⟨g, hg⟩ :=
      (MUFPF.OrbitAction.moveK_iff_exists_act 1 0 q.1 q.2).mp hm
    exact ⟨g, hg⟩

/-! ## 退化部分上分类是完全不变量 -/

/-- ★★★★ 退化部分上「同类 ⟺ 同轨道」：分类在 `classOf ≠ 3` 处**完全**。 -/
theorem degenerate_class_iff {p q : K × K} (h3 : classOf p ≠ 3) :
    classOf p = classOf q ↔ (ms K).r p q := by
  constructor
  · intro h
    rcases classOf_mem_degenerate h3 with h0 | h1 | h2
    · exact class_zero_single h0 (h ▸ h0)
    · exact class_first_single h1 (h ▸ h1)
    · exact class_second_single h2 (h ▸ h2)
  · intro h
    exact classOf_eq_of_ms h

/-- 推论：退化类内同类 ⟹ 同轨道（逐点版，由 `degenerate_class_iff` 直接取）。 -/
theorem ms_of_class_eq_of_ne_three {p q : K × K} (h3 : classOf p ≠ 3)
    (h : classOf p = classOf q) : (ms K).r p q :=
  (degenerate_class_iff h3).mp h

/-- 退化部分的类标签恰好取 `0/1/2`（不取 `3`）。 -/
theorem degenerate_labels_exact {p : K × K} :
    classOf p ≠ 3 ↔ classOf p = 0 ∨ classOf p = 1 ∨ classOf p = 2 := by
  constructor
  · exact classOf_mem_degenerate
  · rintro (h | h | h) <;> rw [h] <;> decide

/-! ## 判决 -/

/-- 判决合取：三条轨道等式 ∧ 退化类逐点单轨 ∧ 退化部分完全。 -/
theorem single_orbit_verdict :
    (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (0 : K)) = {p : K × K | classOf p = 0}) ∧
      (MulAction.orbit (Kˣ × ℤˣ) ((0 : K), (1 : K)) = {p : K × K | classOf p = 1}) ∧
      (MulAction.orbit (Kˣ × ℤˣ) ((1 : K), (0 : K)) = {p : K × K | classOf p = 2}) ∧
      (∀ p q : K × K, classOf p = 1 → classOf q = 1 → (ms K).r p q) ∧
      (∀ p q : K × K, classOf p = 2 → classOf q = 2 → (ms K).r p q) ∧
      (∀ p q : K × K, classOf p ≠ 3 →
        (classOf p = classOf q → (ms K).r p q)) := by
  refine ⟨orbit_zero_eq_fiber, orbit_first_eq_fiber, orbit_second_eq_fiber,
    fun p q hp hq => class_first_single hp hq,
    fun p q hp hq => class_second_single hp hq, ?_⟩
  intro p q h3 h
  exact ms_of_class_eq_of_ne_three h3 h

end MUFPF.SingleOrbitClass
