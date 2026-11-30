import MUFPFormalization.TagExactnessAudit
import Mathlib.Tactic

/-!
# §117 判据的最终形式：`move ↔ 标签相同`，并把商立成显式等价

§116 给了 `tagR_respects`（同轨 ⇒ 同标签）与 `tagR_inj`（同标签 ⇒ 同轨）两条单向。本模块：

- `move_iff_tagR`／`move_iff_tagC`（★★）：**无条件充要**——`mixedMove p q ↔ tagR p = tagR q`
  （实／复），不再需要 §114 的 `supp` 假设，也不再需要 §115 的区域分派假设；
- `tagRClass_mk`／`tagCClass_mk`：商上映射在代表上就是点标签（`rfl`）；
- `tagRClass_eq_iff`／`tagCClass_eq_iff`：商相等 ⟺ 标签相同（配合单射）；
- `tagSubR`／`tagSubC` + 单射/满射，`tagEquivR`／`tagEquivC`（★★）：**显式等价**
  `Quot (mixedMove) ≃ {t // ∃ p, tag p = t}`（§116.7-1 登记的遗留项，本批闭合）；
- `tag_equiv_verdict`：六合取。

判决：§114 的条件式判据、§115 的区域分派判据、§116 的 `∃!` 三条，在本批统一为一句
「同轨 ⟺ 标签相同」；商类型与「可实现标签」子类型在有 `Classical.choose` 的前提下是同构，
故标签空间在类型层**就是**轨道空间（不再是「一个刻画」）。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.OrbitTagEquiv

open MUFPF.SignLabelQuotient (signSetoid signSetoidC)
open MUFPF.MixedZeroOrbitAudit (mixedMove)
open MUFPF.ComplexOrbitLabelAudit (cmove)
open MUFPF.TagExactnessAudit (orbitSetoidR orbitSetoidC tagR tagC tagR_respects tagC_respects
  tagR_inj tagC_inj tagRClass tagCClass tagRClass_injective tagCClass_injective
  tagRClass_range tagCClass_range)

/-! ## 无条件充要判据 -/

/-- ★★ 实：同轨 ⟺ 标签相同（无条件）。 -/
theorem move_iff_tagR {p q : ℝ × ℝ} : mixedMove p.1 p.2 q.1 q.2 ↔ tagR p = tagR q :=
  ⟨fun h => tagR_respects h, fun h => tagR_inj h⟩

/-- ★★ 复：同轨 ⟺ 标签相同（无条件）。 -/
theorem move_iff_tagC {p q : ℂ × ℂ} : cmove p.1 p.2 q.1 q.2 ↔ tagC p = tagC q :=
  ⟨fun h => tagC_respects h, fun h => tagC_inj h⟩

/-! ## 商映射的代表值与相等判据 -/

/-- 实：商上映射取代表即点标签。 -/
theorem tagRClass_mk (p : ℝ × ℝ) :
    tagRClass (Quotient.mk orbitSetoidR p) = tagR p := rfl

/-- 复：商上映射取代表即点标签。 -/
theorem tagCClass_mk (p : ℂ × ℂ) :
    tagCClass (Quotient.mk orbitSetoidC p) = tagC p := rfl

/-- 实：商相等 ⟺ 标签相同。 -/
theorem tagRClass_eq_iff (a b : Quotient orbitSetoidR) :
    tagRClass a = tagRClass b ↔ a = b :=
  ⟨fun h => tagRClass_injective h, fun h => by rw [h]⟩

/-- 复：商相等 ⟺ 标签相同。 -/
theorem tagCClass_eq_iff (a b : Quotient orbitSetoidC) :
    tagCClass a = tagCClass b ↔ a = b :=
  ⟨fun h => tagCClass_injective h, fun h => by rw [h]⟩

/-! ## 商 → 可实现标签（显式等价的三条支柱） -/

/-- 实：商 → 可实现标签。 -/
noncomputable def tagSubR (q : Quotient orbitSetoidR) :
    {t : Finset (Fin 2) × Quotient signSetoid // ∃ p : ℝ × ℝ, tagR p = t} :=
  ⟨tagRClass q, by
    obtain ⟨p, hp⟩ := tagRClass_range q
    exact ⟨p, hp.symm⟩⟩

/-- 复：商 → 可实现标签。 -/
noncomputable def tagSubC (q : Quotient orbitSetoidC) :
    {t : Finset (Fin 2) × Quotient signSetoidC // ∃ p : ℂ × ℂ, tagC p = t} :=
  ⟨tagCClass q, by
    obtain ⟨p, hp⟩ := tagCClass_range q
    exact ⟨p, hp.symm⟩⟩

/-- 实：该映射单射。 -/
theorem tagSubR_injective : Function.Injective tagSubR := by
  intro a b h
  have hv : tagRClass a = tagRClass b := congrArg Subtype.val h
  exact tagRClass_injective hv

/-- 复：该映射单射。 -/
theorem tagSubC_injective : Function.Injective tagSubC := by
  intro a b h
  have hv : tagCClass a = tagCClass b := congrArg Subtype.val h
  exact tagCClass_injective hv

/-- 实：该映射满射到可实现标签。 -/
theorem tagSubR_surjective : Function.Surjective tagSubR := by
  rintro ⟨t, p, hp⟩
  refine ⟨Quotient.mk orbitSetoidR p, ?_⟩
  refine Subtype.ext ?_
  show tagRClass (Quotient.mk orbitSetoidR p) = t
  rw [tagRClass_mk]
  exact hp

/-- 复：该映射满射到可实现标签。 -/
theorem tagSubC_surjective : Function.Surjective tagSubC := by
  rintro ⟨t, p, hp⟩
  refine ⟨Quotient.mk orbitSetoidC p, ?_⟩
  refine Subtype.ext ?_
  show tagCClass (Quotient.mk orbitSetoidC p) = t
  rw [tagCClass_mk]
  exact hp

/-- ★★ 实：轨道商 ≃ 可实现标签（`Equiv.ofBijective`，§116.7-1 闭合）。 -/
noncomputable def tagEquivR :
    Quotient orbitSetoidR ≃
      {t : Finset (Fin 2) × Quotient signSetoid // ∃ p : ℝ × ℝ, tagR p = t} :=
  Equiv.ofBijective tagSubR ⟨tagSubR_injective, tagSubR_surjective⟩

/-- ★★ 复：轨道商 ≃ 可实现标签（§116.7-1 闭合）。 -/
noncomputable def tagEquivC :
    Quotient orbitSetoidC ≃
      {t : Finset (Fin 2) × Quotient signSetoidC // ∃ p : ℂ × ℂ, tagC p = t} :=
  Equiv.ofBijective tagSubC ⟨tagSubC_injective, tagSubC_surjective⟩

/-- ★★ 实：等价在代表上就是标签映射。 -/
theorem tagEquivR_apply (p : ℝ × ℝ) :
    tagEquivR (Quotient.mk orbitSetoidR p) = ⟨tagR p, ⟨p, rfl⟩⟩ := rfl

/-- ★★ 复：等价在代表上就是标签映射。 -/
theorem tagEquivC_apply (p : ℂ × ℂ) :
    tagEquivC (Quotient.mk orbitSetoidC p) = ⟨tagC p, ⟨p, rfl⟩⟩ := rfl

/-- 六合取判词。 -/
theorem tag_equiv_verdict :
    (∀ p q : ℝ × ℝ, (mixedMove p.1 p.2 q.1 q.2 ↔ tagR p = tagR q))
    ∧ (∀ p q : ℂ × ℂ, (cmove p.1 p.2 q.1 q.2 ↔ tagC p = tagC q))
    ∧ (∀ a b : Quotient orbitSetoidR, tagRClass a = tagRClass b ↔ a = b)
    ∧ (∀ a b : Quotient orbitSetoidC, tagCClass a = tagCClass b ↔ a = b)
    ∧ Nonempty (Quotient orbitSetoidR ≃
        {t : Finset (Fin 2) × Quotient signSetoid // ∃ p : ℝ × ℝ, tagR p = t})
    ∧ Nonempty (Quotient orbitSetoidC ≃
        {t : Finset (Fin 2) × Quotient signSetoidC // ∃ p : ℂ × ℂ, tagC p = t}) :=
  ⟨fun _ _ => move_iff_tagR,
    fun _ _ => move_iff_tagC,
    tagRClass_eq_iff,
    tagCClass_eq_iff,
    ⟨tagEquivR⟩,
    ⟨tagEquivC⟩⟩

end MUFPF.OrbitTagEquiv
