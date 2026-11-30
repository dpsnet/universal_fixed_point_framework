import MUFPFormalization.SupportOrbitSeparationAudit
import MUFPFormalization.ComplexSupportOrbitSeparation
import Mathlib.Tactic

/-!
# §122 支撑层的双侧合写：非零区上支撑是常值函数

§110（实）与 §111（复）分别给了「零类上 `supp ⟺ 同轨`、非零类上反向失败」，但两节各写一份，
且非零区的「粗」只以「有反例」表述，没有说清**粗到什么程度**。本模块把两侧并排，并把「粗」
定量化：

- `suppR_const_on_nonzero`／`suppC_const_on_nonzero`（★★）：**非零区上支撑是常值函数**——任取两个
  坐标皆非零的点，`supp` 都等于 `univ`。故支撑在该区**零信息**，不是「略粗」而是「全同」；
- `uniform_witness_both`：两侧可用**同一对坐标** `(1,1)`／`(1,2)` 作反例；
- `support_dichotomy_both`（★★）：双侧四元合取——零区双向判定（`ℝ`／`ℂ`）+ 非零区反例（`ℝ`／`ℂ`）；
- `support_dichotomy_verdict`：五合取收口。

判决：支撑层的双侧结构完全同构，且「非零区用支撑区分轨道」在任何域上都不可能——那里的支撑恒为
`univ`，标号必须由 `±bc` 层提供（§114／§117）。这条把 §110.7／§111.7／§121.7-2 登记的三处并排
缺口一次闭合。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SupportDichotomyBothSides

open MUFPF.RealSupportOrbitAudit (suppR)
open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.SupportOrbitSeparationAudit (suppR_univ_of_ne suppR_move_iff_zero_orbit)
open MUFPF.ComplexSupportOrbitSeparation (suppC_univ_of_ne suppC_move_iff_zero_orbit)
open MUFPF.ComplexOrbitLabelAudit (cmove)
open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-! ## 非零区：支撑是常值函数 -/

/-- ★★ 实载体非零区上支撑恒为 `univ`：任两点同支撑。 -/
theorem suppR_const_on_nonzero (p q : ℝ × ℝ)
    (hp1 : p.1 ≠ 0) (hp2 : p.2 ≠ 0) (hq1 : q.1 ≠ 0) (hq2 : q.2 ≠ 0) :
    suppR p = suppR q := by
  rw [suppR_univ_of_ne p hp1 hp2, suppR_univ_of_ne q hq1 hq2]

/-- ★★ 复载体非零区上支撑恒为 `univ`：任两点同支撑。 -/
theorem suppC_const_on_nonzero (p q : ℂ × ℂ)
    (hp1 : p.1 ≠ 0) (hp2 : p.2 ≠ 0) (hq1 : q.1 ≠ 0) (hq2 : q.2 ≠ 0) :
    suppC p = suppC q := by
  rw [suppC_univ_of_ne p hp1 hp2, suppC_univ_of_ne q hq1 hq2]

/-! ## 两侧同一对反例坐标 -/

/-- 实侧：`(1,1)` 与 `(1,2)` 同支撑、不同轨。 -/
theorem real_witness_pair :
    suppR ((1, 1) : ℝ × ℝ) = suppR ((1, 2) : ℝ × ℝ)
      ∧ ¬ mixedMove (1 : ℝ) 1 1 2 := by
  refine ⟨suppR_const_on_nonzero _ _ one_ne_zero one_ne_zero one_ne_zero two_ne_zero, ?_⟩
  intro h
  obtain ⟨lam, hl, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
  · have hl1 : lam = 1 := by linarith
    rw [hl1] at hc
    norm_num at hc
  · have hl1 : lam = -1 := by linarith
    rw [hl1] at hc
    norm_num at hc

/-- 复侧：同一对坐标 `(1,1)` 与 `(1,2)` 同支撑、不同轨。 -/
theorem complex_witness_pair :
    suppC ((1, 1) : ℂ × ℂ) = suppC ((1, 2) : ℂ × ℂ)
      ∧ ¬ cmove (1 : ℂ) 1 1 2 := by
  refine ⟨suppC_const_on_nonzero _ _ one_ne_zero one_ne_zero one_ne_zero two_ne_zero, ?_⟩
  intro h
  obtain ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
  · have hz1 : z = 1 := by simpa using hb.symm
    rw [hz1] at hc
    have h2 : (2 : ℂ) = 1 := by simpa using hc
    have hre := congrArg Complex.re h2
    simp at hre
  · have hz1 : z = -1 := by
      have hneg : -(z * 1) = (1 : ℂ) := hb.symm
      have hnn : -(-(z * 1)) = -(1 : ℂ) := congrArg Neg.neg hneg
      simpa using hnn
    rw [hz1] at hc
    have h2 : (2 : ℂ) = -1 := by simpa using hc
    have hre := congrArg Complex.re h2
    simp at hre
    norm_num at hre

/-- 两侧统一反例：同一对坐标在 `ℝ`／`ℂ` 上都成立。 -/
theorem uniform_witness_both :
    (suppR ((1, 1) : ℝ × ℝ) = suppR ((1, 2) : ℝ × ℝ) ∧ ¬ mixedMove (1 : ℝ) 1 1 2)
      ∧ (suppC ((1, 1) : ℂ × ℂ) = suppC ((1, 2) : ℂ × ℂ) ∧ ¬ cmove (1 : ℂ) 1 1 2) :=
  ⟨real_witness_pair, complex_witness_pair⟩

/-! ## 双侧四元判词 -/

/-- ★★ 支撑层的双侧二分：零区双向判定，非零区反向失败。 -/
theorem support_dichotomy_both :
    (∀ p q : ℝ × ℝ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppR p = suppR q ↔ mixedMove p.1 p.2 q.1 q.2))
    ∧ (∀ p q : ℂ × ℂ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppC p = suppC q ↔ cmove p.1 p.2 q.1 q.2))
    ∧ (∃ p q : ℝ × ℝ, suppR p = suppR q ∧ ¬ mixedMove p.1 p.2 q.1 q.2)
    ∧ (∃ p q : ℂ × ℂ, suppC p = suppC q ∧ ¬ cmove p.1 p.2 q.1 q.2) :=
  ⟨fun p q hp hq => suppR_move_iff_zero_orbit hp hq,
    fun p q hp hq => suppC_move_iff_zero_orbit hp hq,
    ⟨((1, 1) : ℝ × ℝ), ((1, 2) : ℝ × ℝ), real_witness_pair.1, real_witness_pair.2⟩,
    ⟨((1, 1) : ℂ × ℂ), ((1, 2) : ℂ × ℂ), complex_witness_pair.1, complex_witness_pair.2⟩⟩

/-- 五合取判词。 -/
theorem support_dichotomy_verdict :
    (∀ p q : ℝ × ℝ, p.1 ≠ 0 → p.2 ≠ 0 → q.1 ≠ 0 → q.2 ≠ 0 → suppR p = suppR q)
    ∧ (∀ p q : ℂ × ℂ, p.1 ≠ 0 → p.2 ≠ 0 → q.1 ≠ 0 → q.2 ≠ 0 → suppC p = suppC q)
    ∧ (suppR ((1, 1) : ℝ × ℝ) = suppR ((1, 2) : ℝ × ℝ) ∧ ¬ mixedMove (1 : ℝ) 1 1 2)
    ∧ (∀ p q : ℝ × ℝ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppR p = suppR q ↔ mixedMove p.1 p.2 q.1 q.2))
    ∧ (∀ p q : ℂ × ℂ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppC p = suppC q ↔ cmove p.1 p.2 q.1 q.2)) :=
  ⟨suppR_const_on_nonzero, suppC_const_on_nonzero, real_witness_pair,
    fun p q hp hq => suppR_move_iff_zero_orbit hp hq,
    fun p q hp hq => suppC_move_iff_zero_orbit hp hq⟩

end MUFPF.SupportDichotomyBothSides
