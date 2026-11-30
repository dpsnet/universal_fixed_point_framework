import MUFPFormalization.ZeroOrbitQuotient
import Mathlib.Tactic

/-!
# §103 复载体轨道标号：`±bc` 的类，而不是模

§99 只谈了「实载体点 + 复系数 λ」；本模块把点本身放到 `ℂ × ℂ` 上，判定轨道标号是什么。

- `cmove`：复载体的耦合块移动（两支：`b' = z b` 或 `b' = -z b`，且 `c' = c / z`）。
- `cmove_iff`：全空间判据。零类看「哪一侧为零」（三型），非零类只看 `bc` 的**符号类** `{bc, -bc}`。
- 结论一：复载体上 `‖bc‖` 是**严格更粗**的标号——存在模相同、轨道不同的点对（`(1,1)` 与 `(1,I)`）。
- 结论二：零类仍是三轨（原点 / `b` 轴 / `c` 轴），代表可取 `(0,0)`, `(1,0)`, `(0,1)`。

因此复载体全空间轨道商是 `ZeroKind ⊕ (ℂ∖{0})/±`，不是 `ZeroKind ⊕ {t > 0}`；
§101 的模读数不能上提到复载体。
-/

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false
set_option linter.style.longLine false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexOrbitLabelAudit

open MUFPF.ZeroOrbitQuotient (ZeroKind card_kind)

/-- 复载体耦合块的移动关系：`∃ z ≠ 0`，`b' = ± z b` 且 `c' = c / z`。 -/
def cmove (b c b' c' : ℂ) : Prop :=
  ∃ z : ℂ, z ≠ 0 ∧ ((b' = z * b ∧ c' = c / z) ∨ (b' = -(z * b) ∧ c' = c / z))

theorem cmove_refl (b c : ℂ) : cmove b c b c :=
  ⟨1, one_ne_zero, Or.inl ⟨by simp, by simp⟩⟩

theorem cmove_symm {b c b' c' : ℂ} (h : cmove b c b' c') : cmove b' c' b c := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · refine ⟨z⁻¹, inv_ne_zero hz, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb, ← mul_assoc, inv_mul_cancel₀ hz, one_mul]
    · rw [hc, div_inv_eq_mul]
      exact (div_mul_cancel₀ c hz).symm
  · refine ⟨z⁻¹, inv_ne_zero hz, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb, mul_neg, neg_neg, ← mul_assoc, inv_mul_cancel₀ hz, one_mul]
    · rw [hc, div_inv_eq_mul]
      exact (div_mul_cancel₀ c hz).symm

theorem cmove_trans {b c b' c' b'' c'' : ℂ}
    (h₁ : cmove b c b' c') (h₂ : cmove b' c' b'' c'') : cmove b c b'' c'' := by
  rcases h₁ with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩ <;>
    rcases h₂ with ⟨w, hw, ⟨hb', hc'⟩ | ⟨hb', hc'⟩⟩
  · refine ⟨w * z, mul_ne_zero hw hz, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb', hb]; ring
    · rw [hc', hc]
      rw [div_div]
      rw [mul_comm z w]
  · refine ⟨w * z, mul_ne_zero hw hz, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb', hb]; ring
    · rw [hc', hc]
      rw [div_div]
      rw [mul_comm z w]
  · refine ⟨w * z, mul_ne_zero hw hz, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb', hb]; ring
    · rw [hc', hc]
      rw [div_div]
      rw [mul_comm z w]
  · refine ⟨w * z, mul_ne_zero hw hz, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb', hb]; ring
    · rw [hc', hc]
      rw [div_div]
      rw [mul_comm z w]

theorem cmove_equivalence :
    Equivalence (fun p q : ℂ × ℂ => cmove p.1 p.2 q.1 q.2) :=
  ⟨fun p => cmove_refl p.1 p.2, fun h => cmove_symm h, fun h₁ h₂ => cmove_trans h₁ h₂⟩

/-- 全空间 Setoid：载体 `ℂ × ℂ`。 -/
def cSetoid : Setoid (ℂ × ℂ) where
  r p q := cmove p.1 p.2 q.1 q.2
  iseqv := cmove_equivalence

/-- 零类标号类型 `ZeroKind` 仍是三元素（与 §100 机检一致）。 -/
theorem zero_side_card : Fintype.card ZeroKind = 3 := card_kind

theorem cmove_prod_sign {b c b' c' : ℂ} (h : cmove b c b' c') :
    b' * c' = b * c ∨ b' * c' = -(b * c) := by
  rcases h with ⟨z, hz, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · left
    rw [hb, hc]
    field_simp
    try ring
  · right
    rw [hb, hc]
    field_simp
    try ring

theorem cmove_norm {b c b' c' : ℂ} (h : cmove b c b' c') : ‖b' * c'‖ = ‖b * c‖ := by
  rcases cmove_prod_sign h with hh | hh
  · rw [hh]
  · rw [hh, norm_neg]

theorem cmove_prod_zero_iff {b c b' c' : ℂ} (h : cmove b c b' c') :
    b' * c' = 0 ↔ b * c = 0 := by
  rcases cmove_prod_sign h with hh | hh
  · rw [hh]
  · rw [hh, neg_eq_zero]

theorem cmove_zero_left {b c b' c' : ℂ} (h : cmove b c b' c') (h0 : b = 0) : b' = 0 := by
  rcases h with ⟨z, hz, ⟨hb, _⟩ | ⟨hb, _⟩⟩
  · rw [hb, h0, mul_zero]
  · rw [hb, h0, mul_zero, neg_zero]

theorem cmove_zero_left_iff {b c b' c' : ℂ} (h : cmove b c b' c') : b = 0 ↔ b' = 0 := by
  constructor
  · exact cmove_zero_left h
  · intro hb'
    rcases h with ⟨z, hz, ⟨hb, _⟩ | ⟨hb, _⟩⟩
    · rw [hb] at hb'
      exact (mul_eq_zero.mp hb').resolve_left hz
    · rw [hb] at hb'
      exact (mul_eq_zero.mp (neg_eq_zero.mp hb')).resolve_left hz

theorem cmove_zero_right_iff {b c b' c' : ℂ} (h : cmove b c b' c') : c = 0 ↔ c' = 0 := by
  rcases h with ⟨z, hz, ⟨_, hc⟩ | ⟨_, hc⟩⟩ <;> rw [hc] <;>
    exact ⟨fun h0 => by rw [h0, zero_div],
      fun h' => (div_eq_zero_iff.mp h').resolve_right hz⟩

/-- `x / (x / z) = z`（需 `x ≠ 0`、`z ≠ 0`）。 -/
theorem div_div_self {x z : ℂ} (hx : x ≠ 0) (hz : z ≠ 0) : x / (x / z) = z := by
  have h : x / z ≠ 0 := div_ne_zero hx hz
  rw [div_eq_iff h]
  field_simp
  try ring

/-- `x / (u / y) = x * y / u`。 -/
theorem div_div_eq_mul_div {x y u : ℂ} (hy : y ≠ 0) (hu : u ≠ 0) :
    x / (u / y) = x * y / u := by
  field_simp
  try ring

/-- 全空间判据：零类看「哪一侧为零」，非零类看 `{bc, -bc}`。 -/
theorem cmove_iff {b c b' c' : ℂ} :
    cmove b c b' c' ↔
      ((b * c = 0 ∧ b' * c' = 0 ∧ (b = 0 ↔ b' = 0) ∧ (c = 0 ↔ c' = 0))
        ∨ (b * c ≠ 0 ∧ (b' * c' = b * c ∨ b' * c' = -(b * c)))) := by
  constructor
  · intro h
    by_cases h0 : b * c = 0
    · refine Or.inl ⟨h0, (cmove_prod_zero_iff h).mpr h0, cmove_zero_left_iff h,
        cmove_zero_right_iff h⟩
    · exact Or.inr ⟨h0, cmove_prod_sign h⟩
  · intro h
    rcases h with ⟨h0, h0', hb, hc⟩ | ⟨hn, hs⟩
    · by_cases hb0 : b = 0
      · have hb'0 : b' = 0 := hb.mp hb0
        by_cases hc0 : c = 0
        · have hc'0 : c' = 0 := hc.mp hc0
          exact ⟨1, one_ne_zero, Or.inl ⟨by rw [hb'0, hb0, mul_zero],
            by rw [hc'0, hc0, zero_div]⟩⟩
        · have hc'0 : c' ≠ 0 := fun h => hc0 (hc.mpr h)
          refine ⟨c / c', div_ne_zero hc0 hc'0, Or.inl ⟨?_, ?_⟩⟩
          · rw [hb'0, hb0, mul_zero]
          · exact (div_div_self hc0 hc'0).symm
      · have hc0 : c = 0 := (mul_eq_zero.mp h0).resolve_left hb0
        have hb'0 : b' ≠ 0 := fun h => hb0 (hb.mpr h)
        have hc'0 : c' = 0 := hc.mp hc0
        refine ⟨b' / b, div_ne_zero hb'0 hb0, Or.inl ⟨?_, ?_⟩⟩
        · exact (div_mul_cancel₀ b' hb0).symm
        · rw [hc'0, hc0, zero_div]
    · have hb0 : b ≠ 0 := fun h => hn (by rw [h, zero_mul])
      have hc0 : c ≠ 0 := fun h => hn (by rw [h, mul_zero])
      have hbc : b' * c' ≠ 0 := by
        rcases hs with hs | hs
        · rw [hs]; exact hn
        · rw [hs]; exact neg_ne_zero.mpr hn
      have hb'0 : b' ≠ 0 := fun h => hbc (by rw [h, zero_mul])
      have hc'0 : c' ≠ 0 := fun h => hbc (by rw [h, mul_zero])
      rcases hs with hs | hs
      · refine ⟨b' / b, div_ne_zero hb'0 hb0, Or.inl ⟨?_, ?_⟩⟩
        · exact (div_mul_cancel₀ b' hb0).symm
        · exact (calc c / (b' / b) = c * b / b' := div_div_eq_mul_div hb0 hb'0
              _ = c' := by
                  rw [div_eq_iff hb'0]
                  calc c * b = b * c := by ring
                    _ = b' * c' := hs.symm
                    _ = c' * b' := by ring).symm
      · refine ⟨-(b' / b), neg_ne_zero.mpr (div_ne_zero hb'0 hb0), Or.inr ⟨?_, ?_⟩⟩
        · rw [neg_mul, div_mul_cancel₀ b' hb0, neg_neg]
        · have hcc : c * b / b' = -c' := by
            rw [div_eq_iff hb'0]
            calc c * b = b * c := by ring
              _ = -(b' * c') := by rw [hs]; ring
              _ = -c' * b' := by ring
          rw [div_neg, div_div_eq_mul_div hb0 hb'0, hcc, neg_neg]

theorem cmove_iff_nonzero {b c b' c' : ℂ} (hn : b * c ≠ 0) (hn' : b' * c' ≠ 0) :
    cmove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c)) := by
  rw [cmove_iff]
  constructor
  · intro h
    rcases h with ⟨h0, _, _⟩ | ⟨_, hs⟩
    · exact absurd h0 hn
    · exact hs
  · intro hs
    exact Or.inr ⟨hn, hs⟩

/-- 零类三代表：每个零类点都能移到 `(0,0)`、`(1,0)`、`(0,1)` 中之一个。 -/
theorem zero_class_three_reps (b c : ℂ) (h0 : b * c = 0) :
    cmove b c 0 0 ∨ cmove b c 1 0 ∨ cmove b c 0 1 := by
  by_cases hb : b = 0
  · by_cases hc : c = 0
    · exact Or.inl ⟨1, one_ne_zero, Or.inl ⟨by rw [hb, one_mul], by rw [hc, zero_div]⟩⟩
    · exact Or.inr (Or.inr ⟨c, hc, Or.inl ⟨by rw [hb, mul_zero], (div_self hc).symm⟩⟩)
  · have hc : c = 0 := (mul_eq_zero.mp h0).resolve_left hb
    exact Or.inr (Or.inl ⟨1 / b, one_div_ne_zero hb,
      Or.inl ⟨(div_mul_cancel₀ (1 : ℂ) hb).symm, by rw [hc, zero_div]⟩⟩)

theorem origin_not_baxis : ¬ cmove 0 0 1 0 := by
  intro h
  rcases cmove_iff.mp h with ⟨_, _, hb, _⟩ | ⟨hn, _⟩
  · exact one_ne_zero (hb.mp rfl)
  · exact hn (by simp)

theorem origin_not_caxis : ¬ cmove 0 0 0 1 := by
  intro h
  rcases cmove_iff.mp h with ⟨_, _, _, hc⟩ | ⟨hn, _⟩
  · exact one_ne_zero (hc.mp rfl)
  · exact hn (by simp)

theorem baxis_not_caxis : ¬ cmove 1 0 0 1 := by
  intro h
  rcases cmove_iff.mp h with ⟨_, _, hb, _⟩ | ⟨hn, _⟩
  · exact one_ne_zero (hb.mpr rfl)
  · exact hn (by simp)

theorem Complex.I_ne_one_c : (Complex.I : ℂ) ≠ 1 := by
  intro h
  have him : Complex.I.im = (1 : ℂ).im := congrArg Complex.im h
  simp at him

theorem Complex.I_ne_neg_one_c : (Complex.I : ℂ) ≠ -1 := by
  intro h
  have him : Complex.I.im = (-1 : ℂ).im := congrArg Complex.im h
  simp at him

/-- 模相同、轨道不同：`(1,1)` 与 `(1,I)`。 -/
theorem norm_same_not_orbit :
    ‖((1 : ℂ) * (1 : ℂ))‖ = ‖((1 : ℂ) * Complex.I)‖ ∧ ¬ cmove 1 1 1 Complex.I := by
  constructor
  · have h1 : ‖((1 : ℂ) * (1 : ℂ))‖ = 1 := by
      rw [norm_mul, norm_one]
      norm_num
    have h2 : ‖((1 : ℂ) * Complex.I)‖ = 1 := by
      rw [norm_mul, Complex.norm_I, norm_one]
      norm_num
    rw [h1, h2]
  · intro h
    rcases cmove_iff.mp h with ⟨h0, _, _, _⟩ | ⟨_, hs⟩
    · have h1 : (1 : ℂ) = 0 := by simpa using h0
      exact one_ne_zero h1
    · rcases hs with hs | hs
      · have : Complex.I = 1 := by simpa using hs
        exact Complex.I_ne_one_c this
      · have : Complex.I = -1 := by simpa using hs
        exact Complex.I_ne_neg_one_c this

/-- 复载体轨道标号判决。 -/
theorem complex_orbit_label_verdict :
    (∀ b c : ℂ, b * c = 0 → (cmove b c 0 0 ∨ cmove b c 1 0 ∨ cmove b c 0 1))
    ∧ (¬ cmove 0 0 1 0 ∧ ¬ cmove 0 0 0 1 ∧ ¬ cmove 1 0 0 1)
    ∧ (∀ b c b' c' : ℂ, b * c ≠ 0 → b' * c' ≠ 0 →
        (cmove b c b' c' ↔ (b' * c' = b * c ∨ b' * c' = -(b * c))))
    ∧ (∀ b c b' c' : ℂ, cmove b c b' c' → ‖b' * c'‖ = ‖b * c‖)
    ∧ (‖((1 : ℂ) * (1 : ℂ))‖ = ‖((1 : ℂ) * Complex.I)‖ ∧ ¬ cmove 1 1 1 Complex.I) :=
  ⟨zero_class_three_reps,
    ⟨origin_not_baxis, origin_not_caxis, baxis_not_caxis⟩,
    fun _ _ _ _ hn hn' => cmove_iff_nonzero hn hn',
    fun _ _ _ _ h => cmove_norm h,
    norm_same_not_orbit⟩

end MUFPF.ComplexOrbitLabelAudit
