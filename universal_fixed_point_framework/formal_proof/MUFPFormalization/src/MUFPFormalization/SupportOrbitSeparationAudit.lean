import MUFPFormalization.UniformSupportAudit
import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

/-!
# §110 支撑与轨道的分离判词：零类是标号、非零类不是

§107／§108／§109 已证「支撑是轨道不变量」，但只给了单向：同轨 ⇒ 同支撑。反向是否成立，
前几批只在数值上观察过（§107.7-4／§108.7-4／§109.7-6）。本模块把两个方向各自立成定理：

- `suppR_move_iff_zero_orbit`（★★）：**零类上双向成立**——`p, q` 皆零类时
  `suppR p = suppR q ↔ mixedMove p.1 p.2 q.1 q.2`，即零类上支撑就是轨道标号；
- `suppR_univ_of_ne`：两坐标皆非零 ⇒ 支撑为 `univ`；
- `nonzero_same_support_not_orbit`（★★）：**非零类上反向失败**——显式反例 `(1,1)` 与 `(1,2)`：
  支撑同为 `univ`，`mixedMove` 不成立；
- `support_orbit_separation_verdict`：三合取。

结论：支撑是「零类上的完备不变量 + 非零类上的粗不变量」。这给 §106／§108 的「零类三型作标号、
非零类交给 `{t // 0 < t}`」提供了定理级依据。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SupportOrbitSeparationAudit

open MUFPF.RealSupportOrbitAudit (suppR mem_suppR_zero mem_suppR_one suppR_eq_iff
  suppR_zero_ne_univ suppR_move)
open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-- 两坐标皆非零 ⇒ 支撑为全集。 -/
theorem suppR_univ_of_ne (p : ℝ × ℝ) (h1 : p.1 ≠ 0) (h2 : p.2 ≠ 0) :
    suppR p = Finset.univ := by
  unfold suppR
  rw [ite_eq_right h1, ite_eq_right h2]

/-- ★★ 零类上支撑相等 ⟺ 同轨（双向）。 -/
theorem suppR_move_iff_zero_orbit {p q : ℝ × ℝ} (hp : p.1 * p.2 = 0) (hq : q.1 * q.2 = 0) :
    suppR p = suppR q ↔ mixedMove p.1 p.2 q.1 q.2 := by
  constructor
  · intro h
    obtain ⟨e1, e2⟩ := (suppR_eq_iff p q).mp h
    by_cases hp1 : p.1 = 0
    · -- `b` 为零：`q.1` 也为零，分 `c` 是否为零
      have hq1 : q.1 = 0 := by
        by_contra hne
        exact (e1.mpr hne) hp1
      by_cases hp2 : p.2 = 0
      · -- 双方都是原点
        have hq2 : q.2 = 0 := by
          by_contra hne
          exact (e2.mpr hne) hp2
        exact ⟨1, one_ne_zero, Or.inl ⟨by rw [hq1, hp1]; ring,
          by rw [hq2, hp2]; simp⟩⟩
      · -- `p = (0,c)`，`c ≠ 0`：取 `λ = c / q.2`
        have hq2 : q.2 ≠ 0 := e2.mp hp2
        refine ⟨p.2 / q.2, div_ne_zero hp2 hq2, Or.inl ⟨?_, ?_⟩⟩
        · rw [hq1, hp1]; ring
        · field_simp
    · -- `b ≠ 0`：`hp` 逼 `p.2 = 0`，`e` 给 `q` 两侧
      have hp2 : p.2 = 0 := (mul_eq_zero.mp hp).resolve_left hp1
      have hq1 : q.1 ≠ 0 := e1.mp hp1
      have hq2 : q.2 = 0 := by
        by_contra hne
        exact (e2.mpr hne) hp2
      refine ⟨q.1 / p.1, div_ne_zero hq1 hp1, Or.inl ⟨?_, ?_⟩⟩
      · field_simp
      · rw [hq2, hp2]; simp
  · intro h
    exact suppR_move h

/-- ★★ 非零类上反向失败：`(1,1)` 与 `(1,2)` 支撑同为 `univ`，但不同轨。 -/
theorem nonzero_same_support_not_orbit :
    ∃ p q : ℝ × ℝ, suppR p = suppR q ∧ ¬ mixedMove p.1 p.2 q.1 q.2 := by
  refine ⟨((1, 1) : ℝ × ℝ), ((1, 2) : ℝ × ℝ), ?_, ?_⟩
  · rw [suppR_univ_of_ne _ one_ne_zero one_ne_zero,
      suppR_univ_of_ne _ one_ne_zero two_ne_zero]
  · intro h
    obtain ⟨lam, hl, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
    · have hl1 : lam = 1 := by linarith
      rw [hl1] at hc
      norm_num at hc
    · have hl1 : lam = -1 := by linarith
      rw [hl1] at hc
      norm_num at hc

/-- 三合取判词。 -/
theorem support_orbit_separation_verdict :
    (∀ p q : ℝ × ℝ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppR p = suppR q ↔ mixedMove p.1 p.2 q.1 q.2))
    ∧ (∃ p q : ℝ × ℝ, suppR p = suppR q ∧ ¬ mixedMove p.1 p.2 q.1 q.2)
    ∧ (∀ p : ℝ × ℝ, p.1 * p.2 = 0 → suppR p ≠ Finset.univ) :=
  ⟨fun p q hp hq => suppR_move_iff_zero_orbit hp hq,
    nonzero_same_support_not_orbit, suppR_zero_ne_univ⟩

end MUFPF.SupportOrbitSeparationAudit
