import MUFPFormalization.SignBranchClosure
import Mathlib.Tactic

/-!
# §114 标号升格为商类型：`ℝ/±`、`ℂ/±` 与 `(supp, 标号类)` 判据

§113 把 `(supp, ±bc)` 证成充要判据，但 `±bc` 一直是个**公式**。本模块把 `±` 那一层升格为
**商类型**（`Setoid` + `Quotient`），于是「非零类的完整不变量」=「支撑 × 标号空间中的像」，
标号不再是算术表达式而是类型论对象：

- `signRel`（实）、`signRelC`（复）：`x = y ∨ x = −y`；
- `signSetoid`／`signSetoidC`：等价关系（自反／对称／传递机检）；
- `signRel_iff_quot`／`signRelC_iff_quot`：`x ≈ y ↔ 商相等`（`Quotient.sound`／`Quotient.exact`）；
- `mixed_iff_label`／`cmove_iff_label`（★★）：`mixedMove ↔ (supp 相同 ∧ 商标号相等)`；
- `signLabel`／`signLabelC`：点 → 标号空间的映射（`b*c` 的商像）；
- `sign_label_verdict`：五合取。

判决：`±` 不是「取绝对值」的别名，而是 **`ℂ`／`ℝ` 被 `x ↦ −x` 作用的商**；`B = 15` 四道门不变。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SignLabelQuotient

open MUFPF.SignBranchClosure (mixed_iff_prod_supp cmove_iff_prod_supp)
open MUFPF.RealSupportOrbitAudit (suppR)
open MUFPF.ZeroTypeCountingAudit (suppC)

/-- 实标号关系：`x = y ∨ x = −y`。 -/
def signRel (x y : ℝ) : Prop := x = y ∨ x = -y

theorem signRel_refl (x : ℝ) : signRel x x := Or.inl rfl

theorem signRel_symm {x y : ℝ} (h : signRel x y) : signRel y x := by
  rcases h with h | h
  · exact Or.inl h.symm
  · right
    rw [h]
    ring

theorem signRel_trans {x y z : ℝ} (h1 : signRel x y) (h2 : signRel y z) : signRel x z := by
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact Or.inl (h1.trans h2)
  · exact Or.inr (by rw [h1]; exact h2)
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inl (by rw [h1, h2]; ring)

/-- 实标号空间 `ℝ/±` 的 `Setoid`。 -/
def signSetoid : Setoid ℝ where
  r := signRel
  iseqv := ⟨signRel_refl, fun h => signRel_symm h, fun h1 h2 => signRel_trans h1 h2⟩

/-- `x ≈ y` 与商相等等价。 -/
theorem signRel_iff_quot (x y : ℝ) :
    signRel x y ↔ Quotient.mk signSetoid x = Quotient.mk signSetoid y := by
  constructor
  · intro h
    exact Quotient.sound h
  · intro h
    exact Quotient.exact h

/-- 复标号关系：`x = y ∨ x = −y`。 -/
def signRelC (x y : ℂ) : Prop := x = y ∨ x = -y

theorem signRelC_refl (x : ℂ) : signRelC x x := Or.inl rfl

theorem signRelC_symm {x y : ℂ} (h : signRelC x y) : signRelC y x := by
  rcases h with h | h
  · exact Or.inl h.symm
  · right
    rw [h]
    ring

theorem signRelC_trans {x y z : ℂ} (h1 : signRelC x y) (h2 : signRelC y z) : signRelC x z := by
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact Or.inl (h1.trans h2)
  · exact Or.inr (by rw [h1]; exact h2)
  · exact Or.inr (by rw [h1, h2])
  · exact Or.inl (by rw [h1, h2]; ring)

/-- 复标号空间 `ℂ/±` 的 `Setoid`。 -/
def signSetoidC : Setoid ℂ where
  r := signRelC
  iseqv := ⟨signRelC_refl, fun h => signRelC_symm h, fun h1 h2 => signRelC_trans h1 h2⟩

/-- `x ≈ y` 与复商相等等价。 -/
theorem signRelC_iff_quot (x y : ℂ) :
    signRelC x y ↔ Quotient.mk signSetoidC x = Quotient.mk signSetoidC y := by
  constructor
  · intro h
    exact Quotient.sound h
  · intro h
    exact Quotient.exact h

/-- 点 → 实标号空间。 -/
def signLabel (p : ℝ × ℝ) : Quotient signSetoid := Quotient.mk signSetoid (p.1 * p.2)

/-- 点 → 复标号空间。 -/
def signLabelC (p : ℂ × ℂ) : Quotient signSetoidC := Quotient.mk signSetoidC (p.1 * p.2)

/-- ★★ 实：`mixedMove` ⇔ 支撑相同 ∧ 商标号相等。 -/
theorem mixed_iff_label {b c b' c' : ℝ}
    (hs : suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ)) :
    MUFPF.MixedZeroOrbitAudit.mixedMove b c b' c' ↔
      Quotient.mk signSetoid (b' * c') = Quotient.mk signSetoid (b * c) := by
  rw [mixed_iff_prod_supp hs]
  exact signRel_iff_quot (b' * c') (b * c)

/-- ★★ 复：`cmove` ⇔ 支撑相同 ∧ 复商标号相等。 -/
theorem cmove_iff_label {b c b' c' : ℂ}
    (hs : suppC ((b, c) : ℂ × ℂ) = suppC ((b', c') : ℂ × ℂ)) :
    MUFPF.ComplexOrbitLabelAudit.cmove b c b' c' ↔
      Quotient.mk signSetoidC (b' * c') = Quotient.mk signSetoidC (b * c) := by
  rw [cmove_iff_prod_supp hs]
  exact signRelC_iff_quot (b' * c') (b * c)

/-- 五合取判词。 -/
theorem sign_label_verdict :
    (∀ x y : ℝ, signRel x y ↔ Quotient.mk signSetoid x = Quotient.mk signSetoid y)
    ∧ (∀ x y : ℂ, signRelC x y ↔ Quotient.mk signSetoidC x = Quotient.mk signSetoidC y)
    ∧ (∀ b c b' c' : ℝ, suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ) →
        (MUFPF.MixedZeroOrbitAudit.mixedMove b c b' c' ↔
          Quotient.mk signSetoid (b' * c') = Quotient.mk signSetoid (b * c)))
    ∧ (∀ b c b' c' : ℂ, suppC ((b, c) : ℂ × ℂ) = suppC ((b', c') : ℂ × ℂ) →
        (MUFPF.ComplexOrbitLabelAudit.cmove b c b' c' ↔
          Quotient.mk signSetoidC (b' * c') = Quotient.mk signSetoidC (b * c)))
    ∧ (∀ b c : ℝ, signLabel ((b, c) : ℝ × ℝ) = Quotient.mk signSetoid (b * c)) :=
  ⟨signRel_iff_quot,
    signRelC_iff_quot,
    fun _ _ _ _ hs => mixed_iff_label hs,
    fun _ _ _ _ hs => cmove_iff_label hs,
    fun _ _ => rfl⟩

end MUFPF.SignLabelQuotient
