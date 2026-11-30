import MUFPFormalization.ComplexOrbitLabelAudit
import MUFPFormalization.UniformSupportAudit
import Mathlib.Tactic

/-!
# §111 复载体的分离判词：`cmove` 侧同款定理

§110 在实载体 `ℝ × ℝ` 上证了「零类上 `supp ⟺ 同轨`、非零类上反向失败（显式反例）」，
把复载体侧登记为 §110.7-1。本模块补 `ℂ × ℂ`：

- `suppC_univ_of_ne`：两坐标皆非零 ⇒ 支撑 `univ`；
- `suppC_move_iff_zero_orbit`（★★）：零类上 `suppC p = suppC q ↔ cmove p.1 p.2 q.1 q.2`；
- `cnonzero_same_support_not_orbit`（★★）：非零类显式反例 `(1,1)` 与 `(1,2)`；
- `complex_support_separation_verdict`：三合取。

与 §110 对照：两侧证明结构逐支对应，唯一分岔是 `ℂ` 上的除法归一（`field_simp`）与
「`2 = 1` 型矛盾的读出」（须 `congrArg Complex.re` 后再 `norm_num`，`ℂ` 上无 `linarith`）。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexSupportOrbitSeparation

open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.SupportOrbitInvariantAudit (mem_suppC_zero mem_suppC_one suppC_eq_iff suppC_move)
open MUFPF.ComplexOrbitLabelAudit (cmove)

/-- 两坐标皆非零 ⇒ 支撑为全集（复载体）。 -/
theorem suppC_univ_of_ne (p : ℂ × ℂ) (h1 : p.1 ≠ 0) (h2 : p.2 ≠ 0) :
    suppC p = Finset.univ := by
  unfold suppC
  rw [ite_eq_right h1, ite_eq_right h2]

/-- ★★ 复载体零类上支撑相等 ⟺ 同轨（双向）。 -/
theorem suppC_move_iff_zero_orbit {p q : ℂ × ℂ} (hp : p.1 * p.2 = 0) (hq : q.1 * q.2 = 0) :
    suppC p = suppC q ↔ cmove p.1 p.2 q.1 q.2 := by
  constructor
  · intro h
    obtain ⟨e1, e2⟩ := (suppC_eq_iff p q).mp h
    by_cases hp1 : p.1 = 0
    · have hq1 : q.1 = 0 := by
        by_contra hne
        exact (e1.mpr hne) hp1
      by_cases hp2 : p.2 = 0
      · have hq2 : q.2 = 0 := by
          by_contra hne
          exact (e2.mpr hne) hp2
        exact ⟨1, one_ne_zero, Or.inl ⟨by rw [hq1, hp1]; simp,
          by rw [hq2, hp2]; simp⟩⟩
      · have hq2 : q.2 ≠ 0 := e2.mp hp2
        refine ⟨p.2 / q.2, div_ne_zero hp2 hq2, Or.inl ⟨?_, ?_⟩⟩
        · rw [hq1, hp1]; simp
        · field_simp
    · have hp2 : p.2 = 0 := (mul_eq_zero.mp hp).resolve_left hp1
      have hq1 : q.1 ≠ 0 := e1.mp hp1
      have hq2 : q.2 = 0 := by
        by_contra hne
        exact (e2.mpr hne) hp2
      refine ⟨q.1 / p.1, div_ne_zero hq1 hp1, Or.inl ⟨?_, ?_⟩⟩
      · field_simp
      · rw [hq2, hp2]; simp
  · intro h
    exact suppC_move h

/-- ★★ 复载体非零类上反向失败：`(1,1)` 与 `(1,2)` 支撑同为 `univ`，但不同轨。 -/
theorem cnonzero_same_support_not_orbit :
    ∃ p q : ℂ × ℂ, suppC p = suppC q ∧ ¬ cmove p.1 p.2 q.1 q.2 := by
  refine ⟨((1, 1) : ℂ × ℂ), ((1, 2) : ℂ × ℂ), ?_, ?_⟩
  · rw [suppC_univ_of_ne _ one_ne_zero one_ne_zero,
      suppC_univ_of_ne _ one_ne_zero two_ne_zero]
  · intro h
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

/-- 三合取判词（复载体）。 -/
theorem complex_support_separation_verdict :
    (∀ p q : ℂ × ℂ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppC p = suppC q ↔ cmove p.1 p.2 q.1 q.2))
    ∧ (∃ p q : ℂ × ℂ, suppC p = suppC q ∧ ¬ cmove p.1 p.2 q.1 q.2)
    ∧ (∀ p : ℂ × ℂ, p.1 * p.2 = 0 → suppC p ≠ Finset.univ) :=
  ⟨fun p q hp hq => suppC_move_iff_zero_orbit hp hq,
    cnonzero_same_support_not_orbit, MUFPF.ZeroTypeCountingAudit.suppC_zero_ne_univ⟩

end MUFPF.ComplexSupportOrbitSeparation
