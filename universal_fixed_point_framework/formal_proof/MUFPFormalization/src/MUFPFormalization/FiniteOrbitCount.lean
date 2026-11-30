import MUFPFormalization.CompleteInvariantUniqueness
import MUFPFormalization.TagExactnessAudit
import MUFPFormalization.OrbitTagEquiv
import Mathlib.Tactic

/-!
# §119 有限载体上的计数定理：轨道数 = 标签值域大小

§116.7-2／§117.7-1／§118.7-1 一路登记「一般计数定理未做」。本模块闭合它，`Fintype` 口径：

- `instFintypeQuotient`：`[Fintype α]` ⇒ `Fintype (Quotient s)`（Lean 无内置实例，本模块自建：
  `Fintype.ofSurjective (Quotient.mk s)` + `Quotient.exists_rep` + 经典可判定性）；
- `instFintypeRange`：完全不变量值域子类型的有限性（同一手法）；
- `subToCoe`／`coeToSub`／`rangeCoeEquivFn`／`rangeCoeEquiv`：值域子类型 ↔ 值域的 `Finset`；
- ★★ `quotient_card_eq_image`：**`Fintype.card (Quotient s) = (univ.image f).card`**
  ——有限载体上「轨道数 = 标签值域大小」的等式定理；
- `cell`／`ptR`／`gridSetoid`／`gridTag`：`Fin 3 × Fin 3` 上的真实 `mixedMove` 拉回实例；
- `gridTag_complete`（§117 判据的拉回形式）、★★ `grid_card`（该实例的计数等式）；
- `finite_count_verdict`：六合取。

判决：轨道计数与标签计数在有限载体上是**同一条等式**，不再需要数值影子；
`Nat.card` 的无穷退化问题（§118.5-3）在以 `Fintype` 为前提时消失。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.FiniteOrbitCount

open MUFPF.CompleteInvariantUniqueness (IsComplete complete_iff quotRangeEquiv)
open MUFPF.OrbitTagEquiv (move_iff_tagR)
open MUFPF.TagExactnessAudit (tagR)
open MUFPF.SignLabelQuotient (signSetoid)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans)

/-! ## 有限性（自建实例） -/

/-- `[Fintype α]` ⇒ `Fintype (Quotient s)`。 -/
noncomputable instance instFintypeQuotient {α : Type*} [Fintype α] (s : Setoid α) :
    Fintype (Quotient s) :=
  letI : DecidableEq (Quotient s) := Classical.decEq _
  Fintype.ofSurjective (Quotient.mk s) (fun q => Quotient.exists_rep q)

/-- `[Fintype α]` ⇒ 完全不变量值域子类型的有限性。 -/
noncomputable instance instFintypeRange {α : Type*} {β : Type*} [Fintype α] (f : α → β) :
    Fintype {y : β // ∃ a : α, f a = y} :=
  letI : DecidableEq {y : β // ∃ a : α, f a = y} := Classical.decEq _
  Fintype.ofSurjective (fun a => (⟨f a, ⟨a, rfl⟩⟩ : {y : β // ∃ a : α, f a = y}))
    (fun y => ⟨y.2.choose, Subtype.ext y.2.choose_spec⟩)

/-! ## 值域子类型 ↔ 值域 Finset -/

/-- 值域子类型 → 值域的 `Finset`。 -/
def subToCoe {α : Type*} {β : Type*} [Fintype α] [DecidableEq β] (f : α → β)
    (y : {y : β // ∃ a : α, f a = y}) : ↥(Finset.univ.image f) :=
  ⟨y.val, by
    obtain ⟨a, ha⟩ := y.2
    exact Finset.mem_image.mpr ⟨a, Finset.mem_univ a, ha⟩⟩

/-- 值域的 `Finset` → 值域子类型。 -/
def coeToSub {α : Type*} {β : Type*} [Fintype α] [DecidableEq β] (f : α → β)
    (y : ↥(Finset.univ.image f)) : {y : β // ∃ a : α, f a = y} :=
  ⟨y.val, by
    obtain ⟨a, -, ha⟩ := Finset.mem_image.mp y.2
    exact ⟨a, ha⟩⟩

/-- 值域子类型 ≃ 值域的 `Finset`（证明项由证明无关性抹平）。 -/
def rangeCoeEquivFn {α : Type*} {β : Type*} [Fintype α] [DecidableEq β] (f : α → β) :
    {y : β // ∃ a : α, f a = y} ≃ ↥(Finset.univ.image f) where
  toFun := subToCoe f
  invFun := coeToSub f
  left_inv := fun _ => Subtype.ext rfl
  right_inv := fun _ => Subtype.ext rfl

/-- 上式以 `Nonempty` 形式给出。 -/
theorem rangeCoeEquiv {α : Type*} {β : Type*} [Fintype α] [DecidableEq β] (f : α → β) :
    Nonempty ({y : β // ∃ a : α, f a = y} ≃ ↥(Finset.univ.image f)) :=
  ⟨rangeCoeEquivFn f⟩

/-! ## 计数定理 -/

/-- ★★ 有限载体上：轨道数 = 标签值域大小。 -/
theorem quotient_card_eq_image {α : Type*} {β : Type*} [Fintype α] [DecidableEq β]
    (s : Setoid α) (f : α → β)
    (hres : ∀ a b : α, s a b → f a = f b)
    (hinj : ∀ a b : α, f a = f b → s a b) :
    Fintype.card (Quotient s) = (Finset.univ.image f).card := by
  have h1 : Fintype.card (Quotient s) = Fintype.card {y : β // ∃ a : α, f a = y} :=
    Fintype.card_congr (quotRangeEquiv s f hres hinj)
  have h2 : Fintype.card {y : β // ∃ a : α, f a = y} = (Finset.univ.image f).card :=
    (Fintype.card_congr (rangeCoeEquivFn f)).trans
      (Fintype.card_coe (Finset.univ.image f))
  exact h1.trans h2

/-! ## `Fin 3 × Fin 3` 上的实例 -/

/-- `Fin 3 → ℝ`：`0 ↦ −1`、`1 ↦ 0`、`2 ↦ 1`。 -/
def cell (i : Fin 3) : ℝ := ((i : ℕ) : ℝ) - 1

/-- 网格点 → `ℝ × ℝ`。 -/
def ptR (g : Fin 3 × Fin 3) : ℝ × ℝ := (cell g.1, cell g.2)

/-- 标签空间的可判定相等（经典，供 `Finset.image` 用）。 -/
noncomputable instance instDecEqTagR :
    DecidableEq (Finset (Fin 2) × Quotient signSetoid) := Classical.decEq _

/-- `mixedMove` 在网格上的拉回等价关系。 -/
def gridSetoid : Setoid (Fin 3 × Fin 3) where
  r a b := mixedMove (ptR a).1 (ptR a).2 (ptR b).1 (ptR b).2
  iseqv :=
    ⟨fun a => mixedMove_refl (ptR a).1 (ptR a).2,
      fun {a b} (h : mixedMove (ptR a).1 (ptR a).2 (ptR b).1 (ptR b).2) =>
        mixedMove_symm (ptR a).1 (ptR a).2 (ptR b).1 (ptR b).2 h,
      fun {a b c} (h1 : mixedMove (ptR a).1 (ptR a).2 (ptR b).1 (ptR b).2)
          (h2 : mixedMove (ptR b).1 (ptR b).2 (ptR c).1 (ptR c).2) =>
        mixedMove_trans (ptR a).1 (ptR a).2 (ptR b).1 (ptR b).2 (ptR c).1 (ptR c).2 h1 h2⟩

/-- 网格上的标签（§117 的 `tagR` 拉回）。 -/
noncomputable def gridTag (g : Fin 3 × Fin 3) :
    Finset (Fin 2) × Quotient signSetoid :=
  tagR (ptR g)

/-- 网格上 `gridTag` 是完全不变量（§117 判据的拉回形式）。 -/
theorem gridTag_complete : IsComplete gridSetoid gridTag := fun _ _ => move_iff_tagR

/-- ★★ 网格实例的计数等式。 -/
theorem grid_card :
    Fintype.card (Quotient gridSetoid) = (Finset.univ.image gridTag).card := by
  obtain ⟨hres, hinj⟩ := (complete_iff gridSetoid gridTag).mp gridTag_complete
  exact quotient_card_eq_image gridSetoid gridTag hres hinj

/-- 六合取判词。 -/
theorem finite_count_verdict :
    (∀ {α β : Type*} [Fintype α] (s : Setoid α) (f : α → β),
        (∀ a b : α, s a b → f a = f b) → (∀ a b : α, f a = f b → s a b) →
        Nonempty (Quotient s ≃ {y : β // ∃ a : α, f a = y}))
    ∧ (∀ {α β : Type*} [Fintype α] [DecidableEq β] (s : Setoid α) (f : α → β),
        (∀ a b : α, s a b → f a = f b) → (∀ a b : α, f a = f b → s a b) →
        Fintype.card (Quotient s) = (Finset.univ.image f).card)
    ∧ IsComplete gridSetoid gridTag
    ∧ (Fintype.card (Quotient gridSetoid) = (Finset.univ.image gridTag).card)
    ∧ Nonempty ({y : Finset (Fin 2) × Quotient signSetoid //
        ∃ a : Fin 3 × Fin 3, gridTag a = y} ≃ ↥(Finset.univ.image gridTag))
    ∧ (∀ a b : Fin 3 × Fin 3, gridSetoid a b ↔ gridTag a = gridTag b) :=
  ⟨fun s f hres hinj => ⟨quotRangeEquiv s f hres hinj⟩,
    fun s f hres hinj => quotient_card_eq_image s f hres hinj,
    gridTag_complete,
    grid_card,
    ⟨rangeCoeEquivFn gridTag⟩,
    fun _ _ => move_iff_tagR⟩

end MUFPF.FiniteOrbitCount
