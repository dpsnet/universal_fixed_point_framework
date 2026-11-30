/-
  §99 复系数移动不扩轨道：`mixedMoveC ⟺ mixedMove`（第 150 批）

## 问题

§90.7-2 / §92.7-2 / §95.7-2 / §96.7-3 / §97.7-2 是同一条开口的五个副本：所有零类轨道
结论都在 `ℝ` 上陈述，`mixedMove` 的 `λ` 取实值；「复系数下三轨是否仍同形」一直只被
登记、没有被证明。而 §91 的谱层判决恰恰建立在「读数取实值」上，若复系数能把轨道
合并或分裂，§90/§95/§96/§98 的计数就要重算。

## 做法

把 `λ` 换成复标量，得到 `mixedMoveC`：

    mixedMoveC b c b' c' := ∃ z : ℂ, z ≠ 0 ∧
      ((b' : ℂ) = z * (b : ℂ) ∧ (c' : ℂ) = (c : ℂ) / z) ∨
      ((b' : ℂ) = -(z * (b : ℂ)) ∧ (c' : ℂ) = (c : ℂ) / z)

然后在**实载体点**上证明它与 `mixedMove` 等价。两半：

1. `mixedMove → mixedMoveC`：把实 `λ` 强制到 `ℂ`，乘积关系用 `push_cast` 转写。
2. `mixedMoveC → mixedMove`：
   - 非零类 `bc ≠ 0`：复移动保 `(bc)²`（`mixedMoveC_sound`），再由 §90 的
     `mixedMove_complete` 反推实移动——**这一半不需要 λ 提取**。
   - 零类：用 `zero_trichotomy` 三分。原点、`b` 轴、`c` 轴三支各用一个短引理：
     复移动把 `b'`（或 `c'`）钉到 `0`，并保持非零性，于是落到 §90 的
     `b_axis_single_orbit` / `c_axis_single_orbit`。

关键点是**不发散**：不需要从复数 `z` 里解出实部，只需要「复移动在实载体上的像仍是
实点」这一条被逐支用掉。

## 结果（19 条定理，1 定义，零 sorry）

1. `mixedMoveC`（定义）。
2. `mixedMove_to_C`：实移动 ⟹ 复移动。
3. `mixedMoveC_sound`：复移动保 `(bc)²`（两支：`bc` 与 `−bc`）。
4. `mixedMoveC_zero_left` / `mixedMoveC_zero_right`：`b = 0 ⟹ b' = 0`；`c = 0 ⟹ c' = 0`。
5. `mixedMoveC_c_axis` / `mixedMoveC_b_axis`：轴上的非零性在复移动下保持。
6. `mixedMoveC_of_c_axis` / `mixedMoveC_of_b_axis` / `mixedMoveC_origin`：三条轨道的复可达性。
7. `mixedMoveC_iff_mixedMove`：★★★ 主定理——实载体点上两种移动等价。
8. `mixedMoveC_refl` / `mixedMoveC_symm` / `mixedMoveC_trans` / `mixedMoveC_equivalence`：复移动仍是等价关系。
9. `mixedMoveC_preserves_zero`：复移动保零类。
10. `zero_class_exactly_three_orbits_C`：零类在复移动下仍**恰三轨**。
11. `mixedMoveC_not_one_orbit`：`(1,0)` 与 `(0,1)` 在复移动下仍不可互达。
12. `zero_class_orbit_card_C`：§98 的基数结论（`3 + #P` 代表集、覆盖、互不同轨）整体搬到复移动。
13. `complex_move_verdict`：判决合取。

## 判决

1. **复系数不扩轨道**：`mixedMoveC ⟺ mixedMove` 在实载体点上成立，故 §90 的三轨、
   §95/§96/§97/§98 的 `4/4/4/4/3` 与基数式 `3 + #P` 在复系数下**原样成立**。
2. **五个副本的复系数开口一次关闭**：§90.7-2、§92.7-2、§95.7-2、§96.7-3、§97.7-2
   都以「`bc ≠ 0` 用平方、`bc = 0` 用三分」两段收口，不需要复谱理论。
3. **新边界**：这只对**实载体点**成立。若把载体本身放到 `ℂ²`（`b,c` 取复），
   则 `λ` 的自由度变大，轨道结构必须重算——本批不含这一层。
4. **与 `B = 15` 的关系**：门数不变（仍四道）。复系数既没有放宽 `(bc)² ≤ 0.293556`，
   也没有让 `q = 225` 变得可达。

## 诚实边界

1. 只在 `mixedMove` 这一层；矩阵层的复相似变换未碰（§92.7-3）。
2. 实载体点是硬前提：`b,c,b',c' : ℝ`。复载体只给出一条不成立的边界说明。
3. 未构造商空间/轨道 `Quot`，计数仍走 §98 的代表集路线。
-/

import MUFPFormalization.MixedZeroOrbitAudit
import MUFPFormalization.ZeroOrbitCardinalityAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.style.haveILetI false

namespace MUFPF.ComplexMoveEquivalence

open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_complete
  mixedMove_preserves_zero zero_trichotomy b_axis_single_orbit c_axis_single_orbit
  zero_class_exactly_three_orbits zero_class_not_one_orbit)
open MUFPF.ZeroOrbitCardinalityAudit (repSet zero_class_orbit_card)

/-- 复系数移动：把 `mixedMove` 的 `λ : ℝ` 换成 `z : ℂ`。 -/
def mixedMoveC (b c b' c' : ℝ) : Prop :=
  ∃ z : ℂ, z ≠ 0 ∧
    (((b' : ℂ) = z * (b : ℂ) ∧ (c' : ℂ) = (c : ℂ) / z) ∨
      ((b' : ℂ) = -(z * (b : ℂ)) ∧ (c' : ℂ) = (c : ℂ) / z))

/-- ★ 实移动 ⟹ 复移动（把 `λ` 强制到 `ℂ`）。 -/
theorem mixedMove_to_C (b c b' c' : ℝ) (h : mixedMove b c b' c') :
    mixedMoveC b c b' c' := by
  rcases h with ⟨lam, hne, ⟨hb, hc⟩ | ⟨hb, hc⟩⟩
  · refine ⟨(lam : ℂ), Complex.ofReal_ne_zero.mpr hne, Or.inl ⟨?_, ?_⟩⟩
    · rw [hb]; push_cast; ring
    · rw [hc]; push_cast; ring
  · refine ⟨(lam : ℂ), Complex.ofReal_ne_zero.mpr hne, Or.inr ⟨?_, ?_⟩⟩
    · rw [hb]; push_cast; ring
    · rw [hc]; push_cast; ring

/-- ★★ 复移动保 `(bc)²`（无符号支给 `bc`，符号支给 `−bc`）。 -/
theorem mixedMoveC_sound (b c b' c' : ℝ) (h : mixedMoveC b c b' c') :
    (b * c) ^ 2 = (b' * c') ^ 2 := by
  rcases h with ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · have key : (b' : ℂ) * (c' : ℂ) = (b : ℂ) * (c : ℂ) := by
      rw [h1, h2]
      field_simp
    have hprod : b' * c' = b * c := by
      apply Complex.ofReal_inj.mp
      push_cast
      exact key
    rw [hprod]
  · have key : (b' : ℂ) * (c' : ℂ) = -((b : ℂ) * (c : ℂ)) := by
      rw [h1, h2]
      field_simp
    have hprod : b' * c' = -(b * c) := by
      apply Complex.ofReal_inj.mp
      push_cast
      exact key
    rw [hprod]
    ring

/-- ★ `b = 0` 的像必有 `b' = 0`（两支同结论）。 -/
theorem mixedMoveC_zero_left (c b' c' : ℝ) (h : mixedMoveC 0 c b' c') : b' = 0 := by
  rcases h with ⟨z, hz, ⟨h1, _⟩ | ⟨h1, _⟩⟩
  · exact Complex.ofReal_eq_zero.mp (by rw [h1]; simp)
  · exact Complex.ofReal_eq_zero.mp (by rw [h1]; simp)

/-- ★ `c = 0` 的像必有 `c' = 0`（两支同结论）。 -/
theorem mixedMoveC_zero_right (b b' c' : ℝ) (h : mixedMoveC b 0 b' c') : c' = 0 := by
  rcases h with ⟨z, hz, ⟨_, h2⟩ | ⟨_, h2⟩⟩
  · exact Complex.ofReal_eq_zero.mp (by rw [h2]; simp)
  · exact Complex.ofReal_eq_zero.mp (by rw [h2]; simp)

/-- ★★ 复移动保持 `c` 轴上的非零性。 -/
theorem mixedMoveC_c_axis (c c' : ℝ) (hc : c ≠ 0) (h : mixedMoveC 0 c 0 c') :
    c' ≠ 0 := by
  rcases h with ⟨z, hz, ⟨_, h2⟩ | ⟨_, h2⟩⟩
  · have : (c' : ℂ) ≠ 0 := by
      rw [h2]
      exact div_ne_zero (Complex.ofReal_ne_zero.mpr hc) hz
    exact Complex.ofReal_ne_zero.mp this
  · have : (c' : ℂ) ≠ 0 := by
      rw [h2]
      exact div_ne_zero (Complex.ofReal_ne_zero.mpr hc) hz
    exact Complex.ofReal_ne_zero.mp this

/-- ★★ 复移动保持 `b` 轴上的非零性。 -/
theorem mixedMoveC_b_axis (b b' : ℝ) (hb : b ≠ 0) (h : mixedMoveC b 0 b' 0) :
    b' ≠ 0 := by
  rcases h with ⟨z, hz, ⟨h1, _⟩ | ⟨h1, _⟩⟩
  · have : (b' : ℂ) ≠ 0 := by
      rw [h1]
      exact mul_ne_zero hz (Complex.ofReal_ne_zero.mpr hb)
    exact Complex.ofReal_ne_zero.mp this
  · have : (b' : ℂ) ≠ 0 := by
      rw [h1]
      exact neg_ne_zero.mpr (mul_ne_zero hz (Complex.ofReal_ne_zero.mpr hb))
    exact Complex.ofReal_ne_zero.mp this

/-- ★★ `c` 轴上两非零点的复可达性（`z = c/c'`，实值）。 -/
theorem mixedMoveC_of_c_axis (c c' : ℝ) (hc : c ≠ 0) (hc' : c' ≠ 0) :
    mixedMoveC 0 c 0 c' := by
  refine ⟨((c / c' : ℝ) : ℂ), Complex.ofReal_ne_zero.mpr (div_ne_zero hc hc'),
    Or.inl ⟨?_, ?_⟩⟩
  · simp
  · have hcC : (c : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hc
    have hc'C : (c' : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hc'
    push_cast
    field_simp

/-- ★★ `b` 轴上两非零点的复可达性（`z = b'/b`，实值）。 -/
theorem mixedMoveC_of_b_axis (b b' : ℝ) (hb : b ≠ 0) (hb' : b' ≠ 0) :
    mixedMoveC b 0 b' 0 := by
  refine ⟨((b' / b : ℝ) : ℂ), Complex.ofReal_ne_zero.mpr (div_ne_zero hb' hb),
    Or.inl ⟨?_, ?_⟩⟩
  · have hbC : (b : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hb
    have hb'C : (b' : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr hb'
    push_cast
    field_simp
  · simp

/-- ★★ 原点的复自反。 -/
theorem mixedMoveC_origin : mixedMoveC 0 0 0 0 := by
  refine ⟨1, one_ne_zero, Or.inl ⟨?_, ?_⟩⟩
  · simp
  · simp

/-- ★★★★ **主定理**：实载体点上复移动 ⟺ 实移动（复系数不扩轨道）。 -/
theorem mixedMoveC_iff_mixedMove (b c b' c' : ℝ) :
    mixedMoveC b c b' c' ↔ mixedMove b c b' c' := by
  constructor
  · intro h
    by_cases hbc : b * c = 0
    · rcases zero_trichotomy b c hbc with ⟨hb, hc⟩ | ⟨hb, hc⟩ | ⟨hb, hc⟩
      · rw [hb, hc] at h ⊢
        have hb' := mixedMoveC_zero_left 0 b' c' h
        have hc' := mixedMoveC_zero_right 0 b' c' h
        rw [hb', hc']
        exact mixedMove_refl 0 0
      · rw [hc] at h ⊢
        have hc' := mixedMoveC_zero_right b b' c' h
        rw [hc'] at h ⊢
        have hb' := mixedMoveC_b_axis b b' hb h
        exact b_axis_single_orbit b 0 b' 0 hb rfl hb' rfl
      · rw [hb] at h ⊢
        have hb' := mixedMoveC_zero_left c b' c' h
        rw [hb'] at h ⊢
        have hc' := mixedMoveC_c_axis c c' hc h
        exact c_axis_single_orbit 0 c 0 c' rfl hc rfl hc'
    · exact (mixedMove_complete b c b' c' hbc).mpr (mixedMoveC_sound b c b' c' h)
  · intro h
    exact mixedMove_to_C b c b' c' h

/-- 复移动自反。 -/
theorem mixedMoveC_refl (b c : ℝ) : mixedMoveC b c b c :=
  (mixedMoveC_iff_mixedMove b c b c).mpr (mixedMove_refl b c)

/-- 复移动对称。 -/
theorem mixedMoveC_symm (b c b' c' : ℝ) (h : mixedMoveC b c b' c') :
    mixedMoveC b' c' b c := by
  rcases h with ⟨z, hz, ⟨h1, h2⟩ | ⟨h1, h2⟩⟩
  · refine ⟨1 / z, div_ne_zero one_ne_zero hz, Or.inl ⟨?_, ?_⟩⟩
    · rw [h1]; field_simp
    · rw [h2]; field_simp
  · refine ⟨1 / z, div_ne_zero one_ne_zero hz, Or.inr ⟨?_, ?_⟩⟩
    · rw [h1]; field_simp
    · rw [h2]; field_simp

/-- 复移动传递。 -/
theorem mixedMoveC_trans (b c b' c' b'' c'' : ℝ)
    (h1 : mixedMoveC b c b' c') (h2 : mixedMoveC b' c' b'' c'') :
    mixedMoveC b c b'' c'' := by
  rcases h1 with ⟨z1, h1z, ⟨h1b, h1c⟩ | ⟨h1b, h1c⟩⟩ <;>
    rcases h2 with ⟨z2, h2z, ⟨h2b, h2c⟩ | ⟨h2b, h2c⟩⟩
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inr ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp
  · refine ⟨z1 * z2, mul_ne_zero h1z h2z, Or.inl ⟨?_, ?_⟩⟩
    · rw [h2b, h1b]; ring
    · rw [h2c, h1c]; field_simp

/-- 复移动是等价关系。 -/
theorem mixedMoveC_equivalence (b c : ℝ) :
    mixedMoveC b c b c ∧
      (∀ b' c', mixedMoveC b c b' c' → mixedMoveC b' c' b c) ∧
      (∀ b' c' b'' c'', mixedMoveC b c b' c' → mixedMoveC b' c' b'' c'' →
        mixedMoveC b c b'' c'') :=
  ⟨mixedMoveC_refl b c, fun b' c' h => mixedMoveC_symm b c b' c' h,
    fun b' c' b'' c'' h1 h2 => mixedMoveC_trans b c b' c' b'' c'' h1 h2⟩

/-- 复移动保零类。 -/
theorem mixedMoveC_preserves_zero (b c b' c' : ℝ) (h : mixedMoveC b c b' c')
    (hz : b * c = 0) : b' * c' = 0 :=
  mixedMove_preserves_zero b c b' c' ((mixedMoveC_iff_mixedMove b c b' c').mp h) hz

/-- ★★★ 零类在复移动下仍**恰三轨**（§90 主定理的复系数版）。 -/
theorem zero_class_exactly_three_orbits_C (b c b' c' : ℝ)
    (h : b * c = 0) (h' : b' * c' = 0) :
    mixedMoveC b c b' c' ↔
      ((b = 0 ∧ c = 0 ∧ b' = 0 ∧ c' = 0) ∨
        (b ≠ 0 ∧ c = 0 ∧ b' ≠ 0 ∧ c' = 0) ∨
        (b = 0 ∧ c ≠ 0 ∧ b' = 0 ∧ c' ≠ 0)) := by
  rw [mixedMoveC_iff_mixedMove]
  exact zero_class_exactly_three_orbits b c b' c' h h'

/-- ★★ 三轨在复移动下仍是实的：`(1,0)` 与 `(0,1)` 不可互达。 -/
theorem mixedMoveC_not_one_orbit : ¬ mixedMoveC (1 : ℝ) 0 0 1 := by
  intro h
  exact zero_class_not_one_orbit ((mixedMoveC_iff_mixedMove 1 0 0 1).mp h)

/-- ★★★ §98 的基数结论整体搬到复移动：代表数 `3 + #P`、覆盖、互不同轨。 -/
theorem zero_class_orbit_card_C (P : Finset ℝ) (h0 : (0 : ℝ) ∉ P)
    (hPsq : ∀ r ∈ P, ∀ s ∈ P, r ^ 2 = s ^ 2 → r = s) :
    (repSet P).card = P.card + 3 ∧
      (∀ x y : ℝ, x * y = 0 ∨ x * y ∈ P →
        ∃ p ∈ repSet P, mixedMoveC x y p.1 p.2) ∧
      (∀ p ∈ repSet P, ∀ q ∈ repSet P, mixedMoveC p.1 p.2 q.1 q.2 → p = q) := by
  obtain ⟨hcard, hcov, hdis⟩ := zero_class_orbit_card P h0 hPsq
  refine ⟨hcard, ?_, ?_⟩
  · intro x y hxy
    obtain ⟨p, hp, hm⟩ := hcov x y hxy
    exact ⟨p, hp, mixedMove_to_C x y p.1 p.2 hm⟩
  · intro p hp q hq hm
    exact hdis p hp q hq ((mixedMoveC_iff_mixedMove p.1 p.2 q.1 q.2).mp hm)

/-- ★★★ **复系数移动判决**：等价、恰三轨、三轨为实、基数为 `3 + #P`。 -/
theorem complex_move_verdict :
    (∀ b c b' c' : ℝ, mixedMoveC b c b' c' ↔ mixedMove b c b' c') ∧
      (mixedMoveC 0 0 0 0) ∧
      (¬ mixedMoveC (1 : ℝ) 0 0 1) ∧
      (∀ b c b' c' : ℝ, b * c = 0 → b' * c' = 0 → mixedMoveC b c b' c' →
        mixedMove b c b' c') :=
  ⟨fun b c b' c' => mixedMoveC_iff_mixedMove b c b' c', mixedMoveC_origin,
    mixedMoveC_not_one_orbit,
    fun b c b' c' _ _ h => (mixedMoveC_iff_mixedMove b c b' c').mp h⟩

end MUFPF.ComplexMoveEquivalence
