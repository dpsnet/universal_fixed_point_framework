import MUFPFormalization.ComplexOrbitLabelAudit
import Mathlib.Tactic

/-!
# §104 复载体非零商的对象：`Quot nzSetoid ≃ Quot signSetoid`

§103 只给了复载体轨道的**标号判据**，没有给出商对象本体（`(ℂ∖{0})/±` 此前只是一个「没有对象的写法」）。
本模块把它做成两个 `Setoid` 之间的等价，双向 round trip 都机检：

- `nzSet := {p : ℂ × ℂ // p.1 * p.2 ≠ 0}`，`nzSetoid` 由 §103 的 `cmove` 给出；
- `signSet := {w : ℂ // w ≠ 0}`，`signSetoid` 的关系是 `a = b ∨ a = -b`（即 `±`）；
- 正向 `fwd`：非零点对送到 `bc` 的 `±` 类；反向 `bwd`：`±` 类送到 `(w, 1)`。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexNonzeroQuotient

open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_symm cmove_trans cmove_iff_nonzero)

/-- 非零耦合点对。 -/
def nzSet : Type := { p : ℂ × ℂ // p.1 * p.2 ≠ 0 }

/-- 非零类的移动关系（继承 §103 的 `cmove`）。 -/
def nzRel (p q : nzSet) : Prop := cmove p.1.1 p.1.2 q.1.1 q.1.2

theorem nzRel_equivalence : Equivalence nzRel :=
  ⟨fun p => cmove_refl p.1.1 p.1.2, fun h => cmove_symm h, fun h₁ h₂ => cmove_trans h₁ h₂⟩

/-- 非零类 Setoid。 -/
def nzSetoid : Setoid nzSet where
  r := nzRel
  iseqv := nzRel_equivalence

/-- 非零复数的「±」载体。 -/
def signSet : Type := { w : ℂ // w ≠ 0 }

/-- `±` 关系：`a = b ∨ a = -b`。 -/
def signRel (a b : signSet) : Prop := a.1 = b.1 ∨ a.1 = -b.1

theorem signRel_equivalence : Equivalence signRel := by
  refine ⟨fun a => Or.inl rfl, ?_, ?_⟩
  · intro a b h
    rcases h with h | h
    · exact Or.inl h.symm
    · exact Or.inr (by rw [h, neg_neg])
  · intro a b c h₁ h₂
    rcases h₁ with h₁ | h₁ <;> rcases h₂ with h₂ | h₂
    · exact Or.inl (h₁.trans h₂)
    · exact Or.inr (h₁.trans h₂)
    · rw [h₂] at h₁
      exact Or.inr h₁
    · rw [h₂, neg_neg] at h₁
      exact Or.inl h₁

/-- `±` Setoid。 -/
def signSetoid : Setoid signSet where
  r := signRel
  iseqv := signRel_equivalence

/-- 正向代表函数：非零点对 ↦ `bc` 的 `±` 类。 -/
def fwdFun (p : nzSet) : Quot signSetoid :=
  Quot.mk signSetoid ⟨p.1.1 * p.1.2, p.2⟩

theorem fwdFun_respects : ∀ a b : nzSet, nzRel a b → fwdFun a = fwdFun b := by
  intro a b h
  have hiff := (cmove_iff_nonzero a.2 b.2).mp h
  refine Quot.sound ?_
  rcases hiff with hh | hh
  · exact Or.inl hh.symm
  · exact Or.inr (by
      show a.1.1 * a.1.2 = -(b.1.1 * b.1.2)
      rw [hh]
      ring)

/-- 正向映射（到商）。 -/
def fwd : Quot nzSetoid → Quot signSetoid :=
  Quot.lift fwdFun fwdFun_respects

theorem fwd_mk (p : nzSet) :
    fwd (Quot.mk nzSetoid p) = Quot.mk signSetoid ⟨p.1.1 * p.1.2, p.2⟩ :=
  Quot.lift_mk fwdFun fwdFun_respects p

/-- 反向代表函数：`w` 的 `±` 类 ↦ `(w, 1)`。 -/
def bwdFun (w : signSet) : Quot nzSetoid :=
  Quot.mk nzSetoid ⟨(w.1, 1), mul_ne_zero w.2 one_ne_zero⟩

theorem bwdFun_respects : ∀ a b : signSet, signRel a b → bwdFun a = bwdFun b := by
  intro a b h
  rcases h with h | h
  · refine Quot.sound ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
    · show b.1 = 1 * a.1
      rw [one_mul]
      exact h.symm
    · simp
  · refine Quot.sound ⟨1, one_ne_zero, Or.inr ⟨?_, ?_⟩⟩
    · show b.1 = -(1 * a.1)
      rw [one_mul, h]
      ring
    · simp

/-- 反向映射（回商）。 -/
def bwd : Quot signSetoid → Quot nzSetoid :=
  Quot.lift bwdFun bwdFun_respects

theorem bwd_mk (w : signSet) :
    bwd (Quot.mk signSetoid w) = Quot.mk nzSetoid ⟨(w.1, 1), mul_ne_zero w.2 one_ne_zero⟩ :=
  Quot.lift_mk bwdFun bwdFun_respects w

theorem bwd_fwd (q : Quot nzSetoid) : bwd (fwd q) = q :=
  Quot.ind (β := fun x => bwd (fwd x) = x) (fun p => by
    have hbc : p.1.1 * p.1.2 ≠ 0 := p.2
    have hc : p.1.2 ≠ 0 := fun h => hbc (by rw [h, mul_zero])
    calc bwd (fwd (Quot.mk nzSetoid p))
        = bwd (Quot.mk signSetoid ⟨p.1.1 * p.1.2, p.2⟩) := congrArg bwd (fwd_mk p)
      _ = Quot.mk nzSetoid ⟨(p.1.1 * p.1.2, 1), mul_ne_zero p.2 one_ne_zero⟩ :=
            bwd_mk ⟨p.1.1 * p.1.2, p.2⟩
      _ = Quot.mk nzSetoid p := (Quot.sound ⟨p.1.2, hc, Or.inl ⟨by ring, (div_self hc).symm⟩⟩).symm) q

theorem fwd_bwd (r : Quot signSetoid) : fwd (bwd r) = r :=
  Quot.ind (β := fun x => fwd (bwd x) = x) (fun w => by
    calc fwd (bwd (Quot.mk signSetoid w))
        = fwd (Quot.mk nzSetoid ⟨(w.1, 1), mul_ne_zero w.2 one_ne_zero⟩) :=
            congrArg fwd (bwd_mk w)
      _ = Quot.mk signSetoid ⟨w.1 * 1, mul_ne_zero w.2 one_ne_zero⟩ :=
            fwd_mk ⟨(w.1, 1), mul_ne_zero w.2 one_ne_zero⟩
      _ = Quot.mk signSetoid w := Quot.sound (Or.inl (by
        show w.1 * 1 = w.1
        rw [mul_one]))) r

/-- 复载体非零商对象。 -/
def nzEquiv : Quot nzSetoid ≃ Quot signSetoid where
  toFun := fwd
  invFun := bwd
  left_inv := bwd_fwd
  right_inv := fwd_bwd

/-- 判决：商对象存在；正向标号是 `bc` 的 `±` 类。 -/
theorem complex_nonzero_quotient_verdict :
    Nonempty (Quot nzSetoid ≃ Quot signSetoid)
    ∧ (∀ p : nzSet, fwd (Quot.mk nzSetoid p) = Quot.mk signSetoid ⟨p.1.1 * p.1.2, p.2⟩)
    ∧ (∀ w : signSet, bwd (Quot.mk signSetoid w)
        = Quot.mk nzSetoid ⟨(w.1, 1), mul_ne_zero w.2 one_ne_zero⟩)
    ∧ (∀ q : Quot nzSetoid, bwd (fwd q) = q)
    ∧ (∀ r : Quot signSetoid, fwd (bwd r) = r) :=
  ⟨⟨nzEquiv⟩, fwd_mk, bwd_mk, bwd_fwd, fwd_bwd⟩

end MUFPF.ComplexNonzeroQuotient
