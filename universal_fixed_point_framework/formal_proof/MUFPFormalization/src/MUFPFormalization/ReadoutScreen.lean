/-
§198 读数控据的弱形态：只含符号位，不含尺度（③ 取 A、① 取 A′ 的落地）

本模块不含新数学。它把裁决口径写成机检对象，使「日后不得改用 ‖bc‖ 分档」
从纪律要求变成可核对的否定命题：任何非零缩放不变的谓词在任何两个非零读数上同值，
故尺度阈值在结构上无法由这类判据承载。
-/
import MUFPFormalization.MixedQuarticRangeAudit
import Mathlib.Tactic

namespace MUFPF.ReadoutScreen

open MUFPF.MixedSymmetryAudit (mixedChar)
open MUFPF.MixedQuarticRangeAudit (mixed_char_coupling15_no_root)

/-- ① 弱形态筛选条件：读数非零（含符号位）。把 `bc ≠ 0` 写成 `Prop` 值谓词。 -/
def readoutScreen (x : ℝ) : Prop := x ≠ 0

theorem readoutScreen_iff (x : ℝ) : readoutScreen x ↔ x ≠ 0 := Iff.rfl

/-- ★★ 符号位可用：读数与它的相反数同判。 -/
theorem readoutScreen_neg (x : ℝ) : readoutScreen (-x) ↔ readoutScreen x := by
  simp [readoutScreen]

/-- ★★★ 尺度盲：任意非零缩放不改变判据。 -/
theorem readoutScreen_smul (k x : ℝ) (hk : k ≠ 0) :
    readoutScreen (k * x) ↔ readoutScreen x := by
  unfold readoutScreen
  rw [mul_ne_zero_iff]
  exact ⟨fun h => h.2, fun h => ⟨hk, h⟩⟩

/-- ★★★★ 判据只依赖零类：两个读数若同为零或同为非零，判据取值相同。 -/
theorem readoutScreen_factor_zero_class (x y : ℝ) (h : x = 0 ↔ y = 0) :
    readoutScreen x ↔ readoutScreen y := by
  unfold readoutScreen
  constructor
  · intro hx hy; exact hx (h.mpr hy)
  · intro hy hx; exact hy (h.mp hx)

/-- ★★★ 任意两个非零读数不可分辨：判据的信息量只有一位。 -/
theorem readoutScreen_magnitude_blind (x y : ℝ) (hx : x ≠ 0) (hy : y ≠ 0) :
    readoutScreen x ↔ readoutScreen y := by
  unfold readoutScreen; exact ⟨fun _ => hy, fun _ => hx⟩

/-- ★★★★★ **尺度阈值不可能定理**：任何非零缩放不变的谓词，在每个非零读数上都与
它在 `1` 处的取值相同。故「按 `‖bc‖` 分档」不能由这类判据实现——
分档要么不是缩放不变的（即偷带了尺度），要么在非零区恒为一档。 -/
theorem scale_invariant_constant_on_nonzero (P : ℝ → Prop)
    (hscale : ∀ (k x : ℝ), k ≠ 0 → (P (k * x) ↔ P x)) :
    ∀ x : ℝ, x ≠ 0 → (P x ↔ P 1) := by
  intro x hx
  have h := hscale x 1 hx
  simpa using h

/-- ★★★★★ 四口径全过：`B ∈ {12, 15, 9, 6}` 无一被判据剪掉。 -/
theorem readoutScreen_passes_all_four :
    readoutScreen 12 ∧ readoutScreen 15 ∧ readoutScreen 9 ∧ readoutScreen 6 := by
  unfold readoutScreen; norm_num

/-- ★★★★ 判据对 `B = 15` 放行。 -/
theorem readoutScreen_admits_coupling15 : ∃ b c : ℝ, b * c = 15 ∧ readoutScreen (b * c) :=
  ⟨15, 1, by norm_num, by unfold readoutScreen; norm_num⟩

/-- ★★★★★ 排除是判据无关的：`B = 15` 在完全不提判据的情形下已被门否决。 -/
theorem coupling15_excluded_without_screen : ∀ t : ℝ, mixedChar t 15 1 ≠ 0 :=
  fun t => mixed_char_coupling15_no_root t 15 1 (by norm_num)

/-- ★★★★★ 判据与门的独立性：`B = 15` 同时「被判据放行」且「被门否决」，
故排除力全在门、不在判据——① 保持弱形态不会削弱任何排除结论。 -/
theorem screen_gate_independent :
    (∃ b c : ℝ, b * c = 15 ∧ readoutScreen (b * c)) ∧
      (∀ (t b c : ℝ), b * c = 15 → mixedChar t b c ≠ 0) :=
  ⟨readoutScreen_admits_coupling15, fun t b c hb => mixed_char_coupling15_no_root t b c hb⟩

theorem readout_screen_verdict :
    (∀ x : ℝ, readoutScreen (-x) ↔ readoutScreen x) ∧
      (∀ (k x : ℝ), k ≠ 0 → (readoutScreen (k * x) ↔ readoutScreen x)) ∧
      (∀ x y : ℝ, (x = 0 ↔ y = 0) → (readoutScreen x ↔ readoutScreen y)) ∧
      (readoutScreen 12 ∧ readoutScreen 15 ∧ readoutScreen 9 ∧ readoutScreen 6) ∧
      (∀ t : ℝ, mixedChar t 15 1 ≠ 0) :=
  ⟨readoutScreen_neg, readoutScreen_smul, readoutScreen_factor_zero_class,
    readoutScreen_passes_all_four, coupling15_excluded_without_screen⟩

end MUFPF.ReadoutScreen