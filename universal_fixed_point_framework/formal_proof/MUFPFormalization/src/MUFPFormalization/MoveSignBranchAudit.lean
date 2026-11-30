import MUFPFormalization.MixedZeroOrbitAudit
import MUFPFormalization.SupportOrbitSeparationAudit
import Mathlib.Tactic

/-!
# §112 移动关系的 sign 支审计：标号是 `bc` 还是 `±bc`

§90 的 `mixedMove` 有两支：`b' = λ b` 与 `b' = -λ b`（共用 `c' = c/λ`）。§104.7-④／§105.7
多次登记「移动变体未查」：去掉负支会怎样？本模块给出判决：

- `umove`：去掉 sign 支的无符号移动（`b' = λ b ∧ c' = c/λ`，`λ ≠ 0`）；
- `umove_prod`：`umove` 保持 `bc`（精确积，不是模）；
- `umove_supp`：`umove` 保支撑（零性图样）；
- `umove_of_prod_supp`（★★）：零性图样相同 + 积相同 ⇒ `umove`（逆命题，故 `umove` 的轨道标号是 `bc`）；
- `mixed_prod_or_neg`：`mixedMove` 只保证 `b'c' = bc` 或 `b'c' = -bc`（标号是 `±bc`）；
- `sign_witness`（★★）：`(1,1)` 与 `(-1,1)` —— `mixedMove` 成立、`umove` 不成立，`bc` 从 `1` 翻到 `-1`；
- `sign_branch_verdict`：四合取。

结论：**sign 支的作用就是「把 `bc` 标号压成 `±bc` 标号」**。去掉它，轨道变细（`bc` 精确），
与 §103／§104 的「正确标号是 `±bc` 的类、模只是二次压平」互为印证。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.MoveSignBranchAudit

open MUFPF.RealSupportOrbitAudit (suppR suppR_eq_iff)
open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-- 无符号移动：只保留 `b' = λ b ∧ c' = c/λ`。 -/
def umove (b c b' c' : ℝ) : Prop :=
  ∃ lam : ℝ, lam ≠ 0 ∧ b' = lam * b ∧ c' = c / lam

/-- `umove` 保持精确积 `bc`。 -/
theorem umove_prod {b c b' c' : ℝ} (h : umove b c b' c') : b' * c' = b * c := by
  obtain ⟨lam, hl, hb, hc⟩ := h
  rw [hb, hc]
  field_simp

/-- `umove` 保支撑（零性图样）。 -/
theorem umove_supp {b c b' c' : ℝ} (h : umove b c b' c') :
    suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ) := by
  obtain ⟨lam, hl, hb, hc⟩ := h
  refine (suppR_eq_iff _ _).mpr ⟨?_, ?_⟩
  · constructor
    · intro hr
      rw [hb]
      exact mul_ne_zero hl hr
    · intro hq hb0
      have hb0' : b = 0 := hb0
      rw [hb0', mul_zero] at hb
      exact hq hb
  · constructor
    · intro hr
      rw [hc]
      exact div_ne_zero hr hl
    · intro hq hc0
      have hc0' : c = 0 := hc0
      rw [hc0'] at hc
      simp at hc
      exact hq hc

/-- ★★ 逆命题：零性图样相同 + 积相同 ⇒ 无符号移动。 -/
theorem umove_of_prod_supp {b c b' c' : ℝ}
    (hs : suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ))
    (hp : b' * c' = b * c) : umove b c b' c' := by
  obtain ⟨e1, e2⟩ := (suppR_eq_iff _ _).mp hs
  by_cases hb : b = 0
  · -- `b = 0`：`b'` 亦为零
    have hb' : b' = 0 := by
      by_contra hne
      exact (e1.mpr hne) hb
    by_cases hc : c = 0
    · have hc' : c' = 0 := by
        by_contra hne
        exact (e2.mpr hne) hc
      exact ⟨1, one_ne_zero, by rw [hb', hb]; ring, by rw [hc', hc]; simp⟩
    · have hc' : c' ≠ 0 := e2.mp hc
      refine ⟨c / c', div_ne_zero hc hc', by rw [hb', hb]; ring, ?_⟩
      field_simp
  · have hb' : b' ≠ 0 := e1.mp hb
    refine ⟨b' / b, div_ne_zero hb' hb, ?_, ?_⟩
    · field_simp
    · field_simp
      simpa [mul_comm] using hp

/-- `mixedMove` 只保证 `bc` 或 `-bc`。 -/
theorem mixed_prod_or_neg {b c b' c' : ℝ} (h : mixedMove b c b' c') :
    b' * c' = b * c ∨ b' * c' = -(b * c) := by
  obtain ⟨lam, hl, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
  · left
    rw [hb, hc]
    field_simp
  · right
    rw [hb, hc]
    field_simp

/-- ★★ sign 支的判别见证：`(1,1)` 与 `(-1,1)` 同 `mixedMove` 轨、不同 `umove` 轨。 -/
theorem sign_witness :
    (¬ umove 1 1 (-1) 1) ∧ mixedMove 1 1 (-1) 1 ∧ ((-1) * 1 : ℝ) = -((1 : ℝ) * 1) := by
  refine ⟨?_, ?_, by norm_num⟩
  · rintro ⟨lam, hl, hb, hc⟩
    have hlam : lam = -1 := by
      rw [mul_one] at hb
      linarith
    rw [hlam] at hc
    norm_num at hc
  · exact ⟨1, one_ne_zero, Or.inr ⟨by norm_num, by norm_num⟩⟩

/-- 四合取判词：`umove ⇒ bc 不变`、`umove ⇔（零性图样 ∧ bc）`、`mixedMove ⇒ ±bc`、sign 支见证。 -/
theorem sign_branch_verdict :
    (∀ b c b' c' : ℝ, umove b c b' c' → b' * c' = b * c)
    ∧ (∀ b c b' c' : ℝ, suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ) →
        b' * c' = b * c → umove b c b' c')
    ∧ (∀ b c b' c' : ℝ, mixedMove b c b' c' → b' * c' = b * c ∨ b' * c' = -(b * c))
    ∧ (¬ umove 1 1 (-1) 1 ∧ mixedMove 1 1 (-1) 1) :=
  ⟨fun _ _ _ _ h => umove_prod h,
    fun _ _ _ _ hs hp => umove_of_prod_supp hs hp,
    fun _ _ _ _ h => mixed_prod_or_neg h,
    ⟨sign_witness.1, sign_witness.2.1⟩⟩

end MUFPF.MoveSignBranchAudit
