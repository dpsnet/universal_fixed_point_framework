import MUFPFormalization.LabelAxisDuality
import Mathlib.Tactic

/-!
# §116 标签空间的精确性：轨道商与标签空间成双射（实／复）

§114 给了判据 `move ↔ (supp 相同 ∧ 商标号相等)`，§115 给了区域分派式。本模块把这条 `↔`
升格为**类型级陈述**：把 `mixedMove`／`cmove` 立成 `Setoid`，取商类型，再证标签映射
`p ↦ (supp p, 标号 p)` 在商上**单射**且**满射到点标签像**——于是「轨道」与「可实现标签」
一一对应，标签空间对轨道是**精确**的（不多不少）。

- `orbitSetoidR`／`orbitSetoidC`：以 `mixedMove`／`cmove` 为关系的 `Setoid`（用 §90／§103 的三律）；
- `tagR`／`tagC`：点 → `(supp, 标号)`；
- `tagR_respects`／`tagC_respects`：标签在同轨内不变（`supp` 不变 + 标号不变）；
- `tagR_inj`／`tagC_inj`：标签相同 ⇒ 同轨（用区域分派：零区靠 `supp`、非零区靠标号）；
- `tagRClass`／`tagCClass`：商 → 标签空间（`Quotient.lift`）；
- `tagRClass_injective`／`tagCClass_injective`：商上的标签映射单射；
- `tagRClass_range`／`tagCClass_range`：每个商类都落在某个点标签上；
- `tagR_class_unique`／`tagC_class_unique`：**每个点标签恰对应一条轨道**（`∃!`）；
- `tag_exactness_verdict`：十合取。

判决：§114 的 `↔` 在类型层是**双射**，标签空间不是「够用的粗不变量」而是**轨道商的一个模型**；
`supp` 与标号各自的缺陷（§115）在商层面互相补齐，故 `Finset (Fin 2) × ℝ/±`（实）与
`Finset (Fin 2) × ℂ/±`（复）就是轨道空间的**具体表示**。`B = 15` 四道门不变。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.TagExactnessAudit

open MUFPF.SignLabelQuotient (signSetoid signSetoidC signLabel signLabelC signRel signRel_iff_quot
  mixed_iff_label cmove_iff_label)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans)
open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_symm cmove_trans)
open MUFPF.RealSupportOrbitAudit (suppR suppR_move)
open MUFPF.SupportOrbitSeparationAudit (suppR_move_iff_zero_orbit)
open MUFPF.ComplexSupportOrbitSeparation (suppC_move_iff_zero_orbit)
open MUFPF.SupportOrbitInvariantAudit (suppC_move)
open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.LabelAxisDuality (nonzero_label_suffices cnonzero_label_suffices)

/-! ## 轨道 `Setoid` -/

/-- 实载体的轨道等价关系。 -/
def orbitSetoidR : Setoid (ℝ × ℝ) where
  r p q := mixedMove p.1 p.2 q.1 q.2
  iseqv := ⟨fun p => mixedMove_refl p.1 p.2,
    fun {p q} (h : mixedMove p.1 p.2 q.1 q.2) => mixedMove_symm p.1 p.2 q.1 q.2 h,
    fun {p q r'} (h1 : mixedMove p.1 p.2 q.1 q.2) (h2 : mixedMove q.1 q.2 r'.1 r'.2) =>
      mixedMove_trans p.1 p.2 q.1 q.2 r'.1 r'.2 h1 h2⟩

/-- 复载体的轨道等价关系。 -/
def orbitSetoidC : Setoid (ℂ × ℂ) where
  r p q := cmove p.1 p.2 q.1 q.2
  iseqv := ⟨fun p => cmove_refl p.1 p.2,
    fun {p q} (h : cmove p.1 p.2 q.1 q.2) => cmove_symm h,
    fun {p q r'} (h1 : cmove p.1 p.2 q.1 q.2) (h2 : cmove q.1 q.2 r'.1 r'.2) =>
      cmove_trans h1 h2⟩

/-! ## 标签映射 -/

/-- 实点 → `(支撑, 标号)`。 -/
noncomputable def tagR (p : ℝ × ℝ) : Finset (Fin 2) × Quotient signSetoid := (suppR p, signLabel p)

/-- 复点 → `(支撑, 标号)`。 -/
noncomputable def tagC (p : ℂ × ℂ) : Finset (Fin 2) × Quotient signSetoidC := (suppC p, signLabelC p)

/-- 实：标签在同轨内不变。 -/
theorem tagR_respects {p q : ℝ × ℝ} (h : mixedMove p.1 p.2 q.1 q.2) : tagR p = tagR q := by
  have hs : suppR p = suppR q := MUFPF.RealSupportOrbitAudit.suppR_move h
  have hl : signLabel p = signLabel q := by
    unfold signLabel
    exact ((mixed_iff_label hs).mp h).symm
  exact Prod.ext hs hl

/-- 复：标签在同轨内不变。 -/
theorem tagC_respects {p q : ℂ × ℂ} (h : cmove p.1 p.2 q.1 q.2) : tagC p = tagC q := by
  have hs : suppC p = suppC q := MUFPF.SupportOrbitInvariantAudit.suppC_move h
  have hl : signLabelC p = signLabelC q := by
    unfold signLabelC
    exact ((cmove_iff_label hs).mp h).symm
  exact Prod.ext hs hl

/-! ## 标签 → 轨道（区域分派） -/

/-- 实：标签相同 ⇒ 同轨。 -/
theorem tagR_inj {p q : ℝ × ℝ} (h : tagR p = tagR q) : mixedMove p.1 p.2 q.1 q.2 := by
  have hs : suppR p = suppR q := congrArg Prod.fst h
  have hl : signLabel p = signLabel q := congrArg Prod.snd h
  by_cases hp : p.1 * p.2 = 0
  · have hq : q.1 * q.2 = 0 := by
      by_contra hne
      have hq1 : q.1 ≠ 0 := fun h' => hne (by rw [h', zero_mul])
      have hq2 : q.2 ≠ 0 := fun h' => hne (by rw [h', mul_zero])
      have hun : suppR q = Finset.univ :=
        MUFPF.SupportOrbitSeparationAudit.suppR_univ_of_ne q hq1 hq2
      exact (MUFPF.RealSupportOrbitAudit.suppR_zero_ne_univ p hp) (hs.trans hun)
    exact (suppR_move_iff_zero_orbit hp hq).mp hs
  · have hlq : Quotient.mk signSetoid (q.1 * q.2) = Quotient.mk signSetoid (p.1 * p.2) := by
      have h' := hl
      unfold signLabel at h'
      exact h'.symm
    have hq : q.1 * q.2 ≠ 0 := by
      intro hq0
      rw [hq0] at hlq
      have hrel : signRel (p.1 * p.2) 0 := (signRel_iff_quot (p.1 * p.2) 0).mpr hlq.symm
      rcases hrel with hh | hh
      · exact hp hh
      · have hz : p.1 * p.2 = 0 := by simpa using hh
        exact hp hz
    exact (nonzero_label_suffices hp hq).mpr hlq

/-- 复：标签相同 ⇒ 同轨。 -/
theorem tagC_inj {p q : ℂ × ℂ} (h : tagC p = tagC q) : cmove p.1 p.2 q.1 q.2 := by
  have hs : suppC p = suppC q := congrArg Prod.fst h
  have hl : signLabelC p = signLabelC q := congrArg Prod.snd h
  by_cases hp : p.1 * p.2 = 0
  · have hq : q.1 * q.2 = 0 := by
      by_contra hne
      have hq1 : q.1 ≠ 0 := fun h' => hne (by rw [h', zero_mul])
      have hq2 : q.2 ≠ 0 := fun h' => hne (by rw [h', mul_zero])
      have hun : suppC q = Finset.univ :=
        MUFPF.ComplexSupportOrbitSeparation.suppC_univ_of_ne q hq1 hq2
      exact (MUFPF.ZeroTypeCountingAudit.suppC_zero_ne_univ p hp) (hs.trans hun)
    exact (suppC_move_iff_zero_orbit hp hq).mp hs
  · have hlq : Quotient.mk signSetoidC (q.1 * q.2) = Quotient.mk signSetoidC (p.1 * p.2) := by
      have h' := hl
      unfold signLabelC at h'
      exact h'.symm
    have hq : q.1 * q.2 ≠ 0 := by
      intro hq0
      rw [hq0] at hlq
      have hrel : MUFPF.SignLabelQuotient.signRelC (p.1 * p.2) 0 :=
        (MUFPF.SignLabelQuotient.signRelC_iff_quot (p.1 * p.2) 0).mpr hlq.symm
      rcases hrel with hh | hh
      · exact hp hh
      · have hz : p.1 * p.2 = 0 := by simpa using hh
        exact hp hz
    exact (cnonzero_label_suffices hp hq).mpr hlq

/-! ## 商上的标签映射 -/

/-- 实：商 → 标签空间。 -/
noncomputable def tagRClass (q : Quotient orbitSetoidR) : Finset (Fin 2) × Quotient signSetoid :=
  Quotient.lift tagR (fun p q h => tagR_respects h) q

/-- 复：商 → 标签空间。 -/
noncomputable def tagCClass (q : Quotient orbitSetoidC) : Finset (Fin 2) × Quotient signSetoidC :=
  Quotient.lift tagC (fun p q h => tagC_respects h) q

/-- 实：商上标签映射单射。 -/
theorem tagRClass_injective : Function.Injective tagRClass := by
  intro a b h
  induction a using Quot.ind with
  | mk p =>
    induction b using Quot.ind with
    | mk q =>
      exact Quot.sound (tagR_inj h)

/-- 复：商上标签映射单射。 -/
theorem tagCClass_injective : Function.Injective tagCClass := by
  intro a b h
  induction a using Quot.ind with
  | mk p =>
    induction b using Quot.ind with
    | mk q =>
      exact Quot.sound (tagC_inj h)

/-- 实：商上标签映射满射到点标签像。 -/
theorem tagRClass_range (q : Quotient orbitSetoidR) :
    ∃ p : ℝ × ℝ, tagRClass q = tagR p := by
  induction q using Quot.ind with
  | mk p => exact ⟨p, rfl⟩

/-- 复：商上标签映射满射到点标签像。 -/
theorem tagCClass_range (q : Quotient orbitSetoidC) :
    ∃ p : ℂ × ℂ, tagCClass q = tagC p := by
  induction q using Quot.ind with
  | mk p => exact ⟨p, rfl⟩

/-! ## 精确性：每个点标签恰一条轨道 -/

/-- ★★ 实：每个点标签恰对应唯一一条轨道。 -/
theorem tagR_class_unique (p : ℝ × ℝ) :
    ∃! q : Quotient orbitSetoidR, tagRClass q = tagR p := by
  refine ⟨Quotient.mk orbitSetoidR p, rfl, ?_⟩
  intro q hq
  exact tagRClass_injective hq

/-- ★★ 复：每个点标签恰对应唯一一条轨道。 -/
theorem tagC_class_unique (p : ℂ × ℂ) :
    ∃! q : Quotient orbitSetoidC, tagCClass q = tagC p := by
  refine ⟨Quotient.mk orbitSetoidC p, rfl, ?_⟩
  intro q hq
  exact tagCClass_injective hq

/-- 十合取判词。 -/
theorem tag_exactness_verdict :
    (∀ p q : ℝ × ℝ, mixedMove p.1 p.2 q.1 q.2 → tagR p = tagR q)
    ∧ (∀ p q : ℝ × ℝ, tagR p = tagR q → mixedMove p.1 p.2 q.1 q.2)
    ∧ Function.Injective tagRClass
    ∧ (∀ q : Quotient orbitSetoidR, ∃ p : ℝ × ℝ, tagRClass q = tagR p)
    ∧ (∀ p : ℝ × ℝ, ∃! q : Quotient orbitSetoidR, tagRClass q = tagR p)
    ∧ (∀ p q : ℂ × ℂ, cmove p.1 p.2 q.1 q.2 → tagC p = tagC q)
    ∧ (∀ p q : ℂ × ℂ, tagC p = tagC q → cmove p.1 p.2 q.1 q.2)
    ∧ Function.Injective tagCClass
    ∧ (∀ q : Quotient orbitSetoidC, ∃ p : ℂ × ℂ, tagCClass q = tagC p)
    ∧ (∀ p : ℂ × ℂ, ∃! q : Quotient orbitSetoidC, tagCClass q = tagC p) :=
  ⟨fun _ _ h => tagR_respects h,
    fun _ _ h => tagR_inj h,
    tagRClass_injective,
    tagRClass_range,
    tagR_class_unique,
    fun _ _ h => tagC_respects h,
    fun _ _ h => tagC_inj h,
    tagCClass_injective,
    tagCClass_range,
    tagC_class_unique⟩

end MUFPF.TagExactnessAudit
