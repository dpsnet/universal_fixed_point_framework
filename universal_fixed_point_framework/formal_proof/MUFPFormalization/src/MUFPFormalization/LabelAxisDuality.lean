import MUFPFormalization.SignLabelQuotient
import MUFPFormalization.SupportOrbitSeparationAudit
import MUFPFormalization.ComplexSupportOrbitSeparation
import MUFPFormalization.UniformSupportAudit
import Mathlib.Tactic

/-!
# §115 两轴的职责分工：非零区标号完备、零区支撑完备

§114 把判据写成条件式 `mixedMove ↔ (supp 相同 ∧ 商标号相等)`。本模块证明这个条件里的
**两条坐标各有自己的有效区域**，因此不能拿去一条：

- `nonzero_label_suffices`（★★）：**非零区标号单独完备**——`b*c ≠ 0`、`b'*c' ≠ 0` 时
  `mixedMove ↔ 商标号相等`，无需假设 `supp` 相同（两坐标皆非零时支撑恒为 `univ`，不承载信息）；
- `czero…`／`cnonzero_label_suffices`：复载体同款；
- `zero_label_const`：**零区标号全塌**——任意两个零类点共享 `0` 的标号类；
- `zero_axis_label_vs_orbit`（★★）：零区标号不足以判轨——`(0,1)` 与 `(1,0)` 标号同类、
  `mixedMove` 不成立（正是 §106／§107 的「零类三型」）；
- `mixed_iff_regionwise`（★★）：实载体的**区域分派判据**
  `mixedMove ↔ (零 ∧ supp 相等) ∨ (非零 ∧ 商标号相等)`；
- `cmove_iff_regionwise`（★★）：复载体同款；
- `label_axis_duality_verdict`：八合取。

判决：`supp` 是零区的完备不变量、在非零区退化为常数（§110 反例 `(1,1)`／`(1,2)`）；
标号是零区的常数、在非零区是完备不变量。两轴的**完备区互不相交**，故 `(supp, 标号)` 二元组
在「零区—非零区」两侧各自只需一条，但整域上必须两条并列——这就是 §114 判据不可约的真正原因，
也解释了 §110.7-3「`univ` 类里有多少条轨道」为何要靠标号回答。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.LabelAxisDuality

open MUFPF.SignLabelQuotient (signSetoid signSetoidC signRel_iff_quot signRelC_iff_quot
  signLabel signLabelC mixed_iff_label cmove_iff_label)
open MUFPF.RealSupportOrbitAudit (suppR suppR_eq_iff suppR_zero_ne_univ mem_suppR_zero mem_suppR_one)
open MUFPF.SupportOrbitSeparationAudit (suppR_univ_of_ne suppR_move_iff_zero_orbit
  nonzero_same_support_not_orbit)
open MUFPF.ComplexSupportOrbitSeparation (suppC_univ_of_ne suppC_move_iff_zero_orbit)
open MUFPF.MixedZeroOrbitAudit (mixedMove)
open MUFPF.ComplexOrbitLabelAudit (cmove)
open MUFPF.ZeroTypeCountingAudit (suppC)

/-! ## 非零区：标号单独完备 -/

/-- ★★ 实：非零区标号单独完备（支撑恒 `univ`，不需要 `supp` 假设）。 -/
theorem nonzero_label_suffices {b c b' c' : ℝ} (h : b * c ≠ 0) (h' : b' * c' ≠ 0) :
    MUFPF.MixedZeroOrbitAudit.mixedMove b c b' c' ↔
      Quotient.mk signSetoid (b' * c') = Quotient.mk signSetoid (b * c) := by
  have hb : b ≠ 0 := fun hb0 => h (by rw [hb0, zero_mul])
  have hc : c ≠ 0 := fun hc0 => h (by rw [hc0, mul_zero])
  have hb' : b' ≠ 0 := fun hb0 => h' (by rw [hb0, zero_mul])
  have hc' : c' ≠ 0 := fun hc0 => h' (by rw [hc0, mul_zero])
  have hs : suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ) := by
    rw [suppR_univ_of_ne ((b, c) : ℝ × ℝ) hb hc,
      suppR_univ_of_ne ((b', c') : ℝ × ℝ) hb' hc']
  exact mixed_iff_label hs

/-- ★★ 复：非零区标号单独完备。 -/
theorem cnonzero_label_suffices {b c b' c' : ℂ} (h : b * c ≠ 0) (h' : b' * c' ≠ 0) :
    MUFPF.ComplexOrbitLabelAudit.cmove b c b' c' ↔
      Quotient.mk signSetoidC (b' * c') = Quotient.mk signSetoidC (b * c) := by
  have hb : b ≠ 0 := fun hb0 => h (by rw [hb0, zero_mul])
  have hc : c ≠ 0 := fun hc0 => h (by rw [hc0, mul_zero])
  have hb' : b' ≠ 0 := fun hb0 => h' (by rw [hb0, zero_mul])
  have hc' : c' ≠ 0 := fun hc0 => h' (by rw [hc0, mul_zero])
  have hs : suppC ((b, c) : ℂ × ℂ) = suppC ((b', c') : ℂ × ℂ) := by
    rw [suppC_univ_of_ne ((b, c) : ℂ × ℂ) hb hc,
      suppC_univ_of_ne ((b', c') : ℂ × ℂ) hb' hc']
  exact cmove_iff_label hs

/-! ## 零区：标号全塌、支撑完备 -/

/-- ★★ 实：零区标号全塌——任意两个零类点共享 `0` 的标号类。 -/
theorem zero_label_const {p q : ℝ × ℝ} (hp : p.1 * p.2 = 0) (hq : q.1 * q.2 = 0) :
    signLabel p = signLabel q := by
  unfold signLabel
  rw [hp, hq]

/-- ★★ 复：零区标号全塌。 -/
theorem czero_label_const {p q : ℂ × ℂ} (hp : p.1 * p.2 = 0) (hq : q.1 * q.2 = 0) :
    signLabelC p = signLabelC q := by
  unfold signLabelC
  rw [hp, hq]

/-- ★★ 实：零区标号不足以判轨——`(0,1)` 与 `(1,0)` 标号同类却不同轨。 -/
theorem zero_axis_label_vs_orbit :
    signLabel ((0, 1) : ℝ × ℝ) = signLabel ((1, 0) : ℝ × ℝ)
    ∧ ¬ MUFPF.MixedZeroOrbitAudit.mixedMove 0 1 1 0 := by
  refine ⟨zero_label_const (by norm_num) (by norm_num), ?_⟩
  intro h
  obtain ⟨lam, _hl, ⟨hb, _hc⟩ | ⟨hb, _hc⟩⟩ := h
  · have h1 : (1 : ℝ) = 0 := by simpa using hb
    exact absurd h1 (by norm_num)
  · have h1 : (1 : ℝ) = 0 := by simpa using hb
    exact absurd h1 (by norm_num)

/-- ★★ 复：零区标号不足以判轨。 -/
theorem czero_axis_label_vs_orbit :
    signLabelC ((0, 1) : ℂ × ℂ) = signLabelC ((1, 0) : ℂ × ℂ)
    ∧ ¬ MUFPF.ComplexOrbitLabelAudit.cmove 0 1 1 0 := by
  refine ⟨czero_label_const (by norm_num) (by norm_num), ?_⟩
  intro h
  obtain ⟨z, _hz, ⟨hb, _hc⟩ | ⟨hb, _hc⟩⟩ := h
  · have h1 : (1 : ℂ) = 0 := by simpa using hb
    have hre := congrArg Complex.re h1
    norm_num at hre
  · have h1 : (1 : ℂ) = 0 := by simpa using hb
    have hre := congrArg Complex.re h1
    norm_num at hre

/-! ## 区域分派判据 -/

/-- ★★ 实：`mixedMove` 的区域分派判据。 -/
theorem mixed_iff_regionwise {p q : ℝ × ℝ} :
    MUFPF.MixedZeroOrbitAudit.mixedMove p.1 p.2 q.1 q.2 ↔
      ((p.1 * p.2 = 0 ∧ suppR p = suppR q)
        ∨ (p.1 * p.2 ≠ 0 ∧
            Quotient.mk signSetoid (q.1 * q.2) = Quotient.mk signSetoid (p.1 * p.2))) := by
  constructor
  · intro h
    by_cases hp : p.1 * p.2 = 0
    · exact Or.inl ⟨hp, MUFPF.RealSupportOrbitAudit.suppR_move h⟩
    · have hs : suppR p = suppR q := MUFPF.RealSupportOrbitAudit.suppR_move h
      exact Or.inr ⟨hp, (mixed_iff_label hs).mp h⟩
  · rintro (⟨hp, hs⟩ | ⟨hp, hlab⟩)
    · -- 零区：`supp` 相等逼 `q` 也落零区，再用零区双向判据
      have hq : q.1 * q.2 = 0 := by
        by_contra hne
        have hq1 : q.1 ≠ 0 := fun h => hne (by rw [h, zero_mul])
        have hq2 : q.2 ≠ 0 := fun h => hne (by rw [h, mul_zero])
        have hun : suppR q = Finset.univ := suppR_univ_of_ne q hq1 hq2
        exact (suppR_zero_ne_univ p hp) (hs.trans hun)
      exact (suppR_move_iff_zero_orbit hp hq).mp hs
    · -- 非零区：先证 `q` 也非零（否则标号相等会逼 `p` 归零）
      have hq : q.1 * q.2 ≠ 0 := by
        intro hq0
        rw [hq0] at hlab
        have hrel : MUFPF.SignLabelQuotient.signRel (p.1 * p.2) 0 :=
          (signRel_iff_quot (p.1 * p.2) 0).mpr hlab.symm
        rcases hrel with h | h
        · exact hp h
        · have hz : p.1 * p.2 = 0 := by simpa using h
          exact hp hz
      have hp1 : p.1 ≠ 0 := fun h => hp (by rw [h, zero_mul])
      have hp2 : p.2 ≠ 0 := fun h => hp (by rw [h, mul_zero])
      have hq1 : q.1 ≠ 0 := fun h => hq (by rw [h, zero_mul])
      have hq2 : q.2 ≠ 0 := fun h => hq (by rw [h, mul_zero])
      have hs : suppR p = suppR q := by
        rw [suppR_univ_of_ne p hp1 hp2, suppR_univ_of_ne q hq1 hq2]
      exact (mixed_iff_label hs).mpr hlab

/-- ★★ 复：`cmove` 的区域分派判据。 -/
theorem cmove_iff_regionwise {p q : ℂ × ℂ} :
    MUFPF.ComplexOrbitLabelAudit.cmove p.1 p.2 q.1 q.2 ↔
      ((p.1 * p.2 = 0 ∧ suppC p = suppC q)
        ∨ (p.1 * p.2 ≠ 0 ∧
            Quotient.mk signSetoidC (q.1 * q.2) = Quotient.mk signSetoidC (p.1 * p.2))) := by
  constructor
  · intro h
    by_cases hp : p.1 * p.2 = 0
    · exact Or.inl ⟨hp, MUFPF.SupportOrbitInvariantAudit.suppC_move h⟩
    · have hs : suppC p = suppC q := MUFPF.SupportOrbitInvariantAudit.suppC_move h
      exact Or.inr ⟨hp, (cmove_iff_label hs).mp h⟩
  · rintro (⟨hp, hs⟩ | ⟨hp, hlab⟩)
    · have hq : q.1 * q.2 = 0 := by
        by_contra hne
        have hq1 : q.1 ≠ 0 := fun h => hne (by rw [h, zero_mul])
        have hq2 : q.2 ≠ 0 := fun h => hne (by rw [h, mul_zero])
        have hun : suppC q = Finset.univ := suppC_univ_of_ne q hq1 hq2
        exact (MUFPF.ZeroTypeCountingAudit.suppC_zero_ne_univ p hp) (hs.trans hun)
      exact (suppC_move_iff_zero_orbit hp hq).mp hs
    · have hq : q.1 * q.2 ≠ 0 := by
        intro hq0
        rw [hq0] at hlab
        have hrel : MUFPF.SignLabelQuotient.signRelC (p.1 * p.2) 0 :=
          (signRelC_iff_quot (p.1 * p.2) 0).mpr hlab.symm
        rcases hrel with h | h
        · exact hp h
        · have hz : p.1 * p.2 = 0 := by simpa using h
          exact hp hz
      have hp1 : p.1 ≠ 0 := fun h => hp (by rw [h, zero_mul])
      have hp2 : p.2 ≠ 0 := fun h => hp (by rw [h, mul_zero])
      have hq1 : q.1 ≠ 0 := fun h => hq (by rw [h, zero_mul])
      have hq2 : q.2 ≠ 0 := fun h => hq (by rw [h, mul_zero])
      have hs : suppC p = suppC q := by
        rw [suppC_univ_of_ne p hp1 hp2, suppC_univ_of_ne q hq1 hq2]
      exact (cmove_iff_label hs).mpr hlab

/-- 八合取判词。 -/
theorem label_axis_duality_verdict :
    (∀ b c b' c' : ℝ, b * c ≠ 0 → b' * c' ≠ 0 →
        (MUFPF.MixedZeroOrbitAudit.mixedMove b c b' c' ↔
          Quotient.mk signSetoid (b' * c') = Quotient.mk signSetoid (b * c)))
    ∧ (∀ b c b' c' : ℂ, b * c ≠ 0 → b' * c' ≠ 0 →
        (MUFPF.ComplexOrbitLabelAudit.cmove b c b' c' ↔
          Quotient.mk signSetoidC (b' * c') = Quotient.mk signSetoidC (b * c)))
    ∧ (∀ p q : ℝ × ℝ, p.1 * p.2 = 0 → q.1 * q.2 = 0 → signLabel p = signLabel q)
    ∧ (∀ p q : ℂ × ℂ, p.1 * p.2 = 0 → q.1 * q.2 = 0 → signLabelC p = signLabelC q)
    ∧ (signLabel ((0, 1) : ℝ × ℝ) = signLabel ((1, 0) : ℝ × ℝ)
        ∧ ¬ MUFPF.MixedZeroOrbitAudit.mixedMove 0 1 1 0)
    ∧ (signLabelC ((0, 1) : ℂ × ℂ) = signLabelC ((1, 0) : ℂ × ℂ)
        ∧ ¬ MUFPF.ComplexOrbitLabelAudit.cmove 0 1 1 0)
    ∧ (∀ p q : ℝ × ℝ, p.1 * p.2 = 0 → q.1 * q.2 = 0 →
        (suppR p = suppR q ↔ MUFPF.MixedZeroOrbitAudit.mixedMove p.1 p.2 q.1 q.2))
    ∧ (∃ p q : ℝ × ℝ, suppR p = suppR q ∧ ¬ MUFPF.MixedZeroOrbitAudit.mixedMove p.1 p.2 q.1 q.2) :=
  ⟨fun _ _ _ _ h h' => nonzero_label_suffices h h',
    fun _ _ _ _ h h' => cnonzero_label_suffices h h',
    fun p q hp hq => zero_label_const hp hq,
    fun p q hp hq => czero_label_const hp hq,
    zero_axis_label_vs_orbit,
    czero_axis_label_vs_orbit,
    fun p q hp hq => suppR_move_iff_zero_orbit hp hq,
    nonzero_same_support_not_orbit⟩

end MUFPF.LabelAxisDuality
