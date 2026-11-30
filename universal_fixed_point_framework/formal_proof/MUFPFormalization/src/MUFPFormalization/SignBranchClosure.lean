import MUFPFormalization.MoveSignBranchAudit
import MUFPFormalization.ComplexSupportOrbitSeparation
import MUFPFormalization.SupportOrbitInvariantAudit
import MUFPFormalization.ZeroTypeCountingAudit
import Mathlib.Tactic

/-!
# §113 sign 支闭合：`±bc` 判据双侧双向 + 复载体「负支 = c 反号」

§112 只机检了 `mixedMove ⇒ b'c' = bc ∨ −bc`（前向），逆命题登记为唯一逻辑缺口（§112.7-1）。
本模块把它闭合，并把复载体的 sign 支写成第三种等价形式：

- `mixed_iff_prod_supp`（★★ 实）：`suppR 相同` 下，`mixedMove ↔ (b'c' = bc ∨ b'c' = −bc)`；
- `cmove_iff_prod_supp`（★★ 复）：`suppC 相同` 下，`cmove ↔ (b'c' = bc ∨ b'c' = −bc)`；
- `cmove_neg_as_c_sign`（★★）：负支 `b' = -(z b) ∧ c' = c/z` 与「`b' = z b ∧ c' = −(c/z)`」
  逐点等价（`z ↦ −z`）——即 **复载体上 sign 支就是「b 支不动、c 反号」**；
- `sign_closure_verdict`：三合取。

判决：`mixedMove`／`cmove` 的完整不变量恰是 `(supp, ±bc)`（零类 `±bc = 0` 退化，仍为支撑本身）；
§112.7-1 闭合；`B = 15` 四道门不变。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.SignBranchClosure

open MUFPF.RealSupportOrbitAudit (suppR suppR_eq_iff)
open MUFPF.SupportOrbitInvariantAudit (suppC_eq_iff)
open MUFPF.MixedZeroOrbitAudit (mixedMove)
open MUFPF.ComplexOrbitLabelAudit (cmove)
open MUFPF.MoveSignBranchAudit (mixed_prod_or_neg)

/-- ★★ 实载体：支撑 + `±bc` 就是完整判据（闭合 §112.7-1）。 -/
theorem mixed_iff_prod_supp {b c b' c' : ℝ}
    (hs : suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ)) :
    mixedMove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c)) := by
  constructor
  · intro h
    exact mixed_prod_or_neg h
  · intro h
    obtain ⟨e1, e2⟩ := (suppR_eq_iff _ _).mp hs
    by_cases hb : b = 0
    · have hb' : b' = 0 := by
        by_contra hne
        exact (e1.mpr hne) hb
      by_cases hc : c = 0
      · have hc' : c' = 0 := by
          by_contra hne
          exact (e2.mpr hne) hc
        exact ⟨1, one_ne_zero,
          Or.inl ⟨by rw [hb', hb]; ring, by rw [hc', hc]; simp⟩⟩
      · have hc' : c' ≠ 0 := e2.mp hc
        refine ⟨c / c', div_ne_zero hc hc', Or.inl ⟨by rw [hb', hb]; ring, ?_⟩⟩
        field_simp
    · have hb' : b' ≠ 0 := e1.mp hb
      rcases h with hp | hn
      · refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
        · field_simp
        · field_simp
          simpa [mul_comm] using hp
      · refine ⟨(-b') / b, div_ne_zero (neg_ne_zero.mpr hb') hb, Or.inr ⟨?_, ?_⟩⟩
        · field_simp
        · field_simp
          simpa [mul_comm] using hn

/-- ★★ 复载体：支撑 + `±bc` 就是完整判据。 -/
theorem cmove_iff_prod_supp {b c b' c' : ℂ}
    (hs : MUFPF.ZeroTypeCountingAudit.suppC ((b, c) : ℂ × ℂ) =
      MUFPF.ZeroTypeCountingAudit.suppC ((b', c') : ℂ × ℂ)) :
    cmove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c)) := by
  constructor
  · rintro ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
    · left
      rw [hb, hc]
      field_simp
    · right
      rw [hb, hc]
      field_simp
  · intro h
    obtain ⟨e1, e2⟩ := (suppC_eq_iff ((b, c) : ℂ × ℂ) ((b', c') : ℂ × ℂ)).mp hs
    by_cases hb : b = 0
    · have hb' : b' = 0 := by
        by_contra hne
        exact (e1.mpr hne) hb
      by_cases hc : c = 0
      · have hc' : c' = 0 := by
          by_contra hne
          exact (e2.mpr hne) hc
        exact ⟨1, one_ne_zero,
          Or.inl ⟨by rw [hb', hb]; ring, by rw [hc', hc]; simp⟩⟩
      · have hc' : c' ≠ 0 := e2.mp hc
        refine ⟨c / c', div_ne_zero hc hc', Or.inl ⟨by rw [hb', hb]; ring, ?_⟩⟩
        field_simp
    · have hb' : b' ≠ 0 := e1.mp hb
      rcases h with hp | hn
      · refine ⟨b' / b, div_ne_zero hb' hb, Or.inl ⟨?_, ?_⟩⟩
        · field_simp
        · field_simp
          simpa [mul_comm] using hp
      · refine ⟨(-b') / b, div_ne_zero (neg_ne_zero.mpr hb') hb, Or.inr ⟨?_, ?_⟩⟩
        · field_simp
        · field_simp
          simpa [mul_comm] using hn

/-- ★★ 复载体上负支 = 「`b` 支不动、`c` 反号」：`z ↦ −z`。 -/
theorem cmove_neg_as_c_sign (b c b' c' : ℂ) :
    (∃ z : ℂ, z ≠ 0 ∧ b' = -(z * b) ∧ c' = c / z)
      ↔ (∃ z : ℂ, z ≠ 0 ∧ b' = z * b ∧ c' = -(c / z)) := by
  constructor
  · rintro ⟨z, hz, hb, hc⟩
    refine ⟨-z, neg_ne_zero.mpr hz, ?_, ?_⟩
    · rw [hb]
      ring
    · rw [hc, div_neg]
      ring
  · rintro ⟨z, hz, hb, hc⟩
    refine ⟨-z, neg_ne_zero.mpr hz, ?_, ?_⟩
    · rw [hb]
      ring
    · rw [hc, div_neg]

/-- 三合取判词。 -/
theorem sign_closure_verdict :
    (∀ b c b' c' : ℝ, suppR ((b, c) : ℝ × ℝ) = suppR ((b', c') : ℝ × ℝ) →
        (mixedMove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c))))
    ∧ (∀ b c b' c' : ℂ, MUFPF.ZeroTypeCountingAudit.suppC ((b, c) : ℂ × ℂ) =
        MUFPF.ZeroTypeCountingAudit.suppC ((b', c') : ℂ × ℂ) →
        (cmove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c))))
    ∧ (∀ b c b' c' : ℂ,
        ((∃ z : ℂ, z ≠ 0 ∧ b' = -(z * b) ∧ c' = c / z)
          ↔ (∃ z : ℂ, z ≠ 0 ∧ b' = z * b ∧ c' = -(c / z)))) :=
  ⟨fun _ _ _ _ hs => mixed_iff_prod_supp hs,
    fun _ _ _ _ hs => cmove_iff_prod_supp hs,
    fun _ _ _ _ => cmove_neg_as_c_sign _ _ _ _⟩

end MUFPF.SignBranchClosure
