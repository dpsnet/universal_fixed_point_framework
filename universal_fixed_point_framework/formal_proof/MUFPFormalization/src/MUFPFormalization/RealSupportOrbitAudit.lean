import MUFPFormalization.MixedZeroOrbitAudit
import Mathlib.Tactic

/-!
# §108 实载体的支撑集：`suppR` 与 `mixedMove` 不变性

§107 只证了复载体 `cmove` 保支撑（§107.7-2 登记了实载体 `mixedMove` 侧待办）。本模块补实载体：

- `suppR (p : ℝ × ℝ) : Finset (Fin 2)`：四支定义（两支皆零→`∅`、`b=0`→`{1}`、`c=0`→`{0}`、否则 `univ`）；
- `mem_suppR_zero` / `mem_suppR_one`：成员资格 = 该坐标非零（逐位编码）；
- `suppR_eq_iff`：支撑相等 ⟺ 零性图样相同（全空间，含非零点）；
- `suppR_move`：`mixedMove`（`b' = ±λ·b ∧ c' = c/λ`，`λ ≠ 0`）保支撑——实载体的轨道不变量；
- `suppR_zero_ne_univ` / `suppR_zero_cases`：零类非满与三分；
- `real_support_verdict`：六合取。

与 §107 的关系：两侧的支撑**同一套组合结构**（`Finset (Fin 2)` 的四个值，零类取其中三个非满值），
差别只在标量域（`ℂ` vs `ℝ`）与关系名（`cmove` vs `mixedMove`）。所以「支撑只记零性、不记数值与符号」
这一判决在实载体上重复成立：`mixedMove` 同样把非零侧压成一个支撑 `univ`。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.RealSupportOrbitAudit

open MUFPF.MixedZeroOrbitAudit (mixedMove)

/-- 实载体支撑集：非零坐标的编号集合。 -/
noncomputable def suppR (p : ℝ × ℝ) : Finset (Fin 2) :=
  if p.1 = 0 then (if p.2 = 0 then ∅ else {(1 : Fin 2)})
  else (if p.2 = 0 then {(0 : Fin 2)} else Finset.univ)

/-- 支撑含 `0` ⟺ `b ≠ 0`。 -/
@[simp] theorem mem_suppR_zero (p : ℝ × ℝ) : ((0 : Fin 2) ∈ suppR p) ↔ p.1 ≠ 0 := by
  unfold suppR
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- 支撑含 `1` ⟺ `c ≠ 0`。 -/
@[simp] theorem mem_suppR_one (p : ℝ × ℝ) : ((1 : Fin 2) ∈ suppR p) ↔ p.2 ≠ 0 := by
  unfold suppR
  by_cases hb : p.1 = 0 <;> by_cases hc : p.2 = 0 <;> simp [hb, hc]

/-- ★★ 实载体支撑相等 ⟺ 零性图样相同。 -/
theorem suppR_eq_iff (p q : ℝ × ℝ) :
    suppR p = suppR q ↔ (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0) := by
  constructor
  · intro h
    have hz := Finset.ext_iff.mp h (0 : Fin 2)
    have ho := Finset.ext_iff.mp h (1 : Fin 2)
    exact ⟨by simpa using hz, by simpa using ho⟩
  · rintro ⟨h1, h2⟩
    refine Finset.ext fun x => ?_
    fin_cases x
    · simpa using h1
    · simpa using h2

/-- 零类点的支撑永不满。 -/
theorem suppR_zero_ne_univ (p : ℝ × ℝ) (h0 : p.1 * p.2 = 0) : suppR p ≠ Finset.univ := by
  intro h
  have hb : p.1 ≠ 0 := (mem_suppR_zero p).mp (by rw [h]; exact Finset.mem_univ 0)
  have hc : p.2 ≠ 0 := (mem_suppR_one p).mp (by rw [h]; exact Finset.mem_univ 1)
  exact (mul_ne_zero hb hc) h0

/-- ★★★ 实载体：`mixedMove` 保支撑。 -/
theorem suppR_move {p q : ℝ × ℝ} (h : mixedMove p.1 p.2 q.1 q.2) : suppR p = suppR q := by
  refine (suppR_eq_iff p q).mpr ⟨?_, ?_⟩
  · obtain ⟨lam, hlam, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
    · constructor
      · intro hr hq
        exact (mul_ne_zero hlam hr) (hb.symm.trans hq)
      · intro hq hp
        exact hq (hb.trans (by rw [hp, mul_zero]))
    · constructor
      · intro hr hq
        exact hr ((mul_eq_zero.mp (hb.symm.trans hq)).resolve_left (neg_ne_zero.mpr hlam))
      · intro hq hp
        exact hq (hb.trans (by rw [hp, mul_zero]))
  · obtain ⟨lam, hlam, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ := h
    · constructor
      · intro hr hq
        exact (div_ne_zero hr hlam) (hc.symm.trans hq)
      · intro hq hp
        exact hq (hc.trans (by rw [hp, zero_div]))
    · constructor
      · intro hr hq
        exact (div_ne_zero hr hlam) (hc.symm.trans hq)
      · intro hq hp
        exact hq (hc.trans (by rw [hp, zero_div]))

/-- 实载体零类点三分。 -/
theorem suppR_zero_cases (p : ℝ × ℝ) (h0 : p.1 * p.2 = 0) :
    suppR p = ∅ ∨ suppR p = {(0 : Fin 2)} ∨ suppR p = {(1 : Fin 2)} := by
  by_cases hb : p.1 = 0
  · by_cases hc : p.2 = 0
    · exact Or.inl (by unfold suppR; rw [ite_eq_left (show p.1 = 0 from hb),
        ite_eq_left (show p.2 = 0 from hc)])
    · exact Or.inr (Or.inr (by unfold suppR; rw [ite_eq_left (show p.1 = 0 from hb),
        ite_eq_right (show ¬ p.2 = 0 from fun h => hc h)]))
  · have hc : p.2 = 0 := (mul_eq_zero.mp h0).resolve_left hb
    exact Or.inr (Or.inl (by unfold suppR; rw [ite_eq_right (show ¬ p.1 = 0 from fun h => hb h),
      ite_eq_left (show p.2 = 0 from hc)]))

/-- 判决：实载体的支撑是 `mixedMove` 的不变量。 -/
theorem real_support_verdict :
    (∀ p : ℝ × ℝ, ((0 : Fin 2) ∈ suppR p) ↔ p.1 ≠ 0)
    ∧ (∀ p : ℝ × ℝ, ((1 : Fin 2) ∈ suppR p) ↔ p.2 ≠ 0)
    ∧ (∀ p q : ℝ × ℝ, suppR p = suppR q ↔
        (p.1 ≠ 0 ↔ q.1 ≠ 0) ∧ (p.2 ≠ 0 ↔ q.2 ≠ 0))
    ∧ (∀ p q : ℝ × ℝ, mixedMove p.1 p.2 q.1 q.2 → suppR p = suppR q)
    ∧ (∀ p : ℝ × ℝ, p.1 * p.2 = 0 → suppR p ≠ Finset.univ)
    ∧ (∀ p : ℝ × ℝ, p.1 * p.2 = 0 →
        suppR p = ∅ ∨ suppR p = {(0 : Fin 2)} ∨ suppR p = {(1 : Fin 2)}) :=
  ⟨mem_suppR_zero, mem_suppR_one, suppR_eq_iff, fun _ _ h => suppR_move h,
    suppR_zero_ne_univ, suppR_zero_cases⟩

end MUFPF.RealSupportOrbitAudit
