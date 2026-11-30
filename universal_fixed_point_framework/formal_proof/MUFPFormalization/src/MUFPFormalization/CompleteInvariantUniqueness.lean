import MUFPFormalization.OrbitTagEquiv
import Mathlib.Tactic

/-!
# §118 完全不变量的一般判据与唯一性

§114–§117 把「(支撑, 标号)」证成轨道商的模型，但全程只针对这一对具体映射。本模块把结构抽出来：

- `IsComplete s f`：`f` 是 `s`-类的**完全不变量**——`s a b ↔ f a = f b`（一句判据，双向）；
- `complete_iff`：完全不变量 ⟺「在类上恒定」∧「把类分开」；
- `quotToRange`／`quotToRange_injective`／`quotToRange_surjective`／`quotRangeEquiv`：
  任一完全不变量都给出 `Quotient s ≃ {y // ∃ a, f a = y}`（§117 的构造在一般类型上复现）；
- `quot_range_card`：`Nat.card (Quotient s) = Nat.card {y // ∃ a, f a = y}`；
- ★★ `complete_invariant_unique`：**两个完全不变量的值域互相等势**——完全不变量在同构意义下唯一，
  故 §117 的 `(supp, 标号)` 不是「一种选择」，而是「这一类」的唯一形状；
- `tagR_complete`／`tagC_complete`：§117 的 `tagR`／`tagC` 就是完全不变量（实例化）；
- `complete_invariant_verdict`：七合取。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.CompleteInvariantUniqueness

open MUFPF.SignLabelQuotient (signSetoid signSetoidC)
open MUFPF.MixedZeroOrbitAudit (mixedMove)
open MUFPF.ComplexOrbitLabelAudit (cmove)
open MUFPF.TagExactnessAudit (orbitSetoidR orbitSetoidC tagR tagC)
open MUFPF.OrbitTagEquiv (move_iff_tagR move_iff_tagC)

/-! ## 完全不变量的判据 -/

/-- `f` 是 `s`-类的完全不变量。 -/
def IsComplete {α : Type*} (s : Setoid α) (f : α → β) : Prop := ∀ a b : α, s a b ↔ f a = f b

/-- 完全不变量 ⟺ 「在类上恒定」∧「把类分开」。 -/
theorem complete_iff {α : Type*} {β : Type*} (s : Setoid α) (f : α → β) :
    IsComplete s f ↔
      (∀ a b : α, s a b → f a = f b) ∧ (∀ a b : α, f a = f b → s a b) :=
  ⟨fun h => ⟨fun a b hab => (h a b).mp hab, fun a b hab => (h a b).mpr hab⟩,
    fun ⟨h1, h2⟩ a b => ⟨h1 a b, h2 a b⟩⟩

/-! ## 由完全不变量造商 → 值域 -/

/-- 商 → `f` 的值域（子类型）。 -/
noncomputable def quotToRange {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b) (q : Quotient s) :
    {y : β // ∃ a : α, f a = y} :=
  ⟨Quotient.lift f hres q, by
    induction q using Quot.ind with
    | mk a => exact ⟨a, rfl⟩⟩

/-- 该映射单射（需「分开类」）。 -/
theorem quotToRange_injective {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b)
    (hinj : ∀ a b : α, f a = f b → s a b) :
    Function.Injective (quotToRange s f hres) := by
  intro x y h
  have hv : Quotient.lift f hres x = Quotient.lift f hres y := congrArg Subtype.val h
  induction x using Quot.ind with
  | mk a =>
    induction y using Quot.ind with
    | mk b =>
      exact Quot.sound (hinj a b hv)

/-- 该映射满射到值域。 -/
theorem quotToRange_surjective {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b) :
    Function.Surjective (quotToRange s f hres) := by
  rintro ⟨y, a, ha⟩
  refine ⟨Quotient.mk s a, ?_⟩
  refine Subtype.ext ?_
  exact ha

/-- 完全不变量给出 `Quotient s ≃ 值域`。 -/
noncomputable def quotRangeEquiv {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b)
    (hinj : ∀ a b : α, f a = f b → s a b) :
    Quotient s ≃ {y : β // ∃ a : α, f a = y} :=
  Equiv.ofBijective (quotToRange s f hres)
    ⟨quotToRange_injective s f hres hinj, quotToRange_surjective s f hres⟩

/-- 基数等式（`Nat.card` 口径）。 -/
theorem quot_range_card {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b)
    (hinj : ∀ a b : α, f a = f b → s a b) :
    Nat.card (Quotient s) = Nat.card {y : β // ∃ a : α, f a = y} :=
  Nat.card_congr (quotRangeEquiv s f hres hinj)

/-! ## 唯一性：两个完全不变量的值域互相等势 -/

/-- ★★ 任意两个完全不变量的值域等势（完全不变量在同构意义下唯一）。 -/
theorem complete_invariant_unique {α : Type*} {β : Type*} {γ : Type*}
    {s : Setoid α} {f : α → β} {g : α → γ}
    (hf : IsComplete s f) (hg : IsComplete s g) :
    Nonempty ({y : β // ∃ a : α, f a = y} ≃ {z : γ // ∃ a : α, g a = z}) := by
  obtain ⟨hrf, hif⟩ := (complete_iff s f).mp hf
  obtain ⟨hrg, hig⟩ := (complete_iff s g).mp hg
  exact ⟨(quotRangeEquiv s f hrf hif).symm.trans (quotRangeEquiv s g hrg hig)⟩

/-- 无穷载体的说明性引理：`Nat.card` 在无穷类型上取 `0`，故上式在连续载体上退化为 `0 = 0`；
有限载体上它就是真正的计数等式。 -/
theorem quot_range_card_finite_note {α : Type*} {β : Type*} (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b)
    (hinj : ∀ a b : α, f a = f b → s a b) :
    Nat.card (Quotient s) = Nat.card {y : β // ∃ a : α, f a = y} ∧
      (Nat.card (Quotient s) = 0 ↔ Nat.card {y : β // ∃ a : α, f a = y} = 0) :=
  ⟨quot_range_card s f hres hinj, by rw [quot_range_card s f hres hinj]⟩

/-! ## 实例化：§117 的两个标签是完全不变量 -/

/-- 实：`tagR` 是完全不变量。 -/
theorem tagR_complete : IsComplete orbitSetoidR tagR := fun _ _ => move_iff_tagR

/-- 复：`tagC` 是完全不变量。 -/
theorem tagC_complete : IsComplete orbitSetoidC tagC := fun _ _ => move_iff_tagC

/-- 实：轨道商与标签值域等势。 -/
theorem tagR_quot_range_card :
    Nat.card (Quotient orbitSetoidR) =
      Nat.card {t : Finset (Fin 2) × Quotient signSetoid // ∃ p : ℝ × ℝ, tagR p = t} := by
  obtain ⟨hres, hinj⟩ := (complete_iff orbitSetoidR tagR).mp tagR_complete
  exact quot_range_card orbitSetoidR tagR hres hinj

/-- 复：轨道商与标签值域等势。 -/
theorem tagC_quot_range_card :
    Nat.card (Quotient orbitSetoidC) =
      Nat.card {t : Finset (Fin 2) × Quotient signSetoidC // ∃ p : ℂ × ℂ, tagC p = t} := by
  obtain ⟨hres, hinj⟩ := (complete_iff orbitSetoidC tagC).mp tagC_complete
  exact quot_range_card orbitSetoidC tagC hres hinj

/-- 七合取判词。 -/
theorem complete_invariant_verdict :
    (∀ {α β : Type*} (s : Setoid α) (f : α → β), IsComplete s f ↔
      (∀ a b : α, s a b → f a = f b) ∧ (∀ a b : α, f a = f b → s a b))
    ∧ (∀ {α β : Type*} (s : Setoid α) (f : α → β),
        (∀ a b : α, s a b → f a = f b) → (∀ a b : α, f a = f b → s a b) →
        Nonempty (Quotient s ≃ {y : β // ∃ a : α, f a = y}))
    ∧ (∀ {α β : Type*} (s : Setoid α) (f : α → β),
        (∀ a b : α, s a b → f a = f b) → (∀ a b : α, f a = f b → s a b) →
        Nat.card (Quotient s) = Nat.card {y : β // ∃ a : α, f a = y})
    ∧ (∀ {α β γ : Type*} {s : Setoid α} {f : α → β} {g : α → γ},
        IsComplete s f → IsComplete s g →
        Nonempty ({y : β // ∃ a : α, f a = y} ≃ {z : γ // ∃ a : α, g a = z}))
    ∧ IsComplete orbitSetoidR tagR
    ∧ IsComplete orbitSetoidC tagC
    ∧ (Nat.card (Quotient orbitSetoidR) =
        Nat.card {t : Finset (Fin 2) × Quotient signSetoid // ∃ p : ℝ × ℝ, tagR p = t}) :=
  ⟨fun s f => complete_iff s f,
    fun s f hres hinj => ⟨quotRangeEquiv s f hres hinj⟩,
    fun s f hres hinj => quot_range_card s f hres hinj,
    fun hf hg => complete_invariant_unique hf hg,
    tagR_complete,
    tagC_complete,
    tagR_quot_range_card⟩

end MUFPF.CompleteInvariantUniqueness
