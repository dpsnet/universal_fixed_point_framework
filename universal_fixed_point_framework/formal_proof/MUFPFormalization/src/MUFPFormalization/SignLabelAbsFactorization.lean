import MUFPFormalization.SignLabelQuotient
import MUFPFormalization.CompleteInvariantUniqueness
import Mathlib.Tactic

/-!
# §120 标号商 `ℝ/±` 的绝对值分解：实侧公式闭合、复侧被证伪

§114.7-1 登记「标号类数公式未给」。本模块给出实侧公式并把复侧的同类尝试**证伪**：

- ★★ `signRel_iff_abs`：实 `x ≈ y ⇔ |x| = |y|`（`abs_eq_abs` 的直接推论）；
- `signAbs_complete`：`IsComplete signSetoid (fun x => |x|)`——实标号商由**绝对值**完全决定；
- `signQuotEquivAbs`：`Quotient signSetoid ≃ {y // ∃ x, |x| = y}`（§118 `quotRangeEquiv` 实例）；
- ★★ `signLabel_eq_iff_abs`：标号类相等 ⇔ 绝对值相等（§114 `signRel_iff_quot` 与上式合成）；
- `normSq_one_I`／`not_signRelC_one_I`／★★ `normSq_not_complete`：复侧 `normSq` **不是**完全不变量
  （`1` 与 `I` 同 `normSq` 但不同标号类），从此复侧不存在「模长型标号类数公式」；
- `abs_factorization_verdict`：五合取。

判决：实侧标号类数 = 绝对值像的基数（§119 计数定理可接上）；复侧「模长退化」不是口径问题而是**定理级不可能**。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SignLabelAbsFactorization

open MUFPF.SignLabelQuotient (signRel signSetoid signRelC signSetoidC signRel_iff_quot signRelC_iff_quot)
open MUFPF.CompleteInvariantUniqueness (IsComplete complete_iff quotRangeEquiv)

/-! ## 实侧：标号 = 绝对值 -/

/-- ★★ 实标号关系 ⇔ 绝对值相等。 -/
theorem signRel_iff_abs (x y : ℝ) : signRel x y ↔ |x| = |y| :=
  abs_eq_abs.symm

/-- 实标号商由绝对值完全决定。 -/
theorem signAbs_complete : IsComplete signSetoid (fun x : ℝ => |x|) :=
  fun x y => signRel_iff_abs x y

/-- 实标号商 ≃ 绝对值像的值域。 -/
theorem signQuotEquivAbs :
    Nonempty (Quotient signSetoid ≃ {y : ℝ // ∃ x : ℝ, |x| = y}) := by
  obtain ⟨hres, hinj⟩ := (complete_iff signSetoid (fun x : ℝ => |x|)).mp signAbs_complete
  exact ⟨quotRangeEquiv signSetoid (fun x : ℝ => |x|) hres hinj⟩

/-- ★★ 标号类相等 ⇔ 绝对值相等。 -/
theorem signLabel_eq_iff_abs (x y : ℝ) :
    Quotient.mk signSetoid x = Quotient.mk signSetoid y ↔ |x| = |y| :=
  (signRel_iff_quot x y).symm.trans (signRel_iff_abs x y)

/-! ## 复侧：模长分解被证伪 -/

/-- `1` 与 `I` 的 `normSq` 相同。 -/
theorem normSq_one_I : Complex.normSq (1 : ℂ) = Complex.normSq Complex.I := by
  simp [Complex.normSq]

/-- `1` 与 `I` 不同标号类。 -/
theorem not_signRelC_one_I : ¬ signRelC (1 : ℂ) Complex.I := by
  intro h
  rcases h with h | h
  · have hr : (1 : ℂ).re = Complex.I.re := congrArg Complex.re h
    rw [show (1 : ℂ).re = 1 from rfl, show Complex.I.re = 0 from rfl] at hr
    norm_num at hr
  · have hr : (1 : ℂ).re = (-Complex.I).re := congrArg Complex.re h
    simp at hr

/-- ★★ 复侧 `normSq` 不是完全不变量。 -/
theorem normSq_not_complete : ¬ IsComplete signSetoidC (fun z : ℂ => Complex.normSq z) := by
  intro h
  exact not_signRelC_one_I ((h 1 Complex.I).mpr normSq_one_I)

/-- 五合取判词。 -/
theorem abs_factorization_verdict :
    (∀ x y : ℝ, signRel x y ↔ |x| = |y|)
    ∧ (∀ x y : ℝ, Quotient.mk signSetoid x = Quotient.mk signSetoid y ↔ |x| = |y|)
    ∧ IsComplete signSetoid (fun x : ℝ => |x|)
    ∧ Nonempty (Quotient signSetoid ≃ {y : ℝ // ∃ x : ℝ, |x| = y})
    ∧ ¬ IsComplete signSetoidC (fun z : ℂ => Complex.normSq z) :=
  ⟨signRel_iff_abs, signLabel_eq_iff_abs, signAbs_complete, signQuotEquivAbs,
    normSq_not_complete⟩

end MUFPF.SignLabelAbsFactorization
