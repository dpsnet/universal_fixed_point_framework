/-
# §128 宽网格 25 点：实 6 轨 / 复 5 轨（类型层计数收束）

§127.7-1 与 §126.7-2 都登记「25 点网格（实 6／复 5）仍未在 Lean 里做」。9 点网格
（§123 实 4／§124 复 5）只覆盖 `{−1,0,1}²` 与 `{0,1,i}²`，标号只取两条／三条值，非零区
一颗标号只对应一条轨道，因此「标号粗于完全不变量」这一判决在 9 点上退化成「零区退化」。
本模块把它推到一个**真正区分非零标号**的载体上：

- 实网格 `{−2,−1,0,1,2}²`：`bc` 的伪模取 `{1,2,4}`，三条非零标号互异 ⟹ 轨道 **6**；
- 复网格 `{0,1,−1,i,−i}²`：`bc` 的伪模取 `{1,i}`，两条非零标号互异 ⟹ 轨道 **5**。

手法与 §127 一致，但把「像基数」这一层从**标号**搬到**完整标签** `(supp, label)` 上：
先用「支撑四支 × 标号四／三支」把标签像压进一个显式 6／5 元 `Finset`（`tagSetR5`／`tagSetC5`），
再用「六／五点见证 + 基数夹逼」得到**标签像的基数**，最后由 §119 的
`quotient_card_eq_image` 把它翻成**轨道数**。这样既不逐点构造 25 个 `λ`，也不需要
25 支 `Or` 嵌套外的任何新算子。

- `rval5`／`cval5`：两条 5 值坐标；
- ★ `prodR5_cases`／`prodC5_cases`：25 支乘积表（实：`{−4..4}`；复：`{0,±1,±i}`）；
- ★ `labelR5_cases`／`labelC5_cases`：标号只取 `⟦0⟧,⟦1⟧,⟦2⟧,⟦4⟧` 与 `⟦0⟧,⟦1⟧,⟦i⟧`；
- `suppR_cases`／`suppC_cases`：支撑只有 `∅／{1}／{0}／univ` 四支；
- ★★ `tagR5_mem`／`tagC5_mem`：标签像落在 6／5 元显式集内；
- ★★ `image_tagR5_card = 6`／`image_tagC5_card = 5`；
- ★★★ `grid_cardR5_eq_six`／`grid_cardC5_eq_five`：**25 点网格的轨道数 = 6／5**；
- `grid25_verdict`：六合取。
-/

import MUFPFormalization.LabelFiberTable
import MUFPFormalization.ComplexGridCounting
import MUFPFormalization.ComplexExactOrbitCardinality
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.Grid25Count

open MUFPF.FiniteOrbitCount (instFintypeQuotient quotient_card_eq_image instDecEqTagR)
open MUFPF.ComplexGridCounting (instDecEqTagC)
open MUFPF.OrbitTagEquiv (move_iff_tagR move_iff_tagC)
open MUFPF.TagExactnessAudit (tagR tagC)
open MUFPF.SignLabelQuotient (signRel signRelC signSetoid signSetoidC signLabel signLabelC
  signRel_iff_quot signRelC_iff_quot)
open MUFPF.RealSupportOrbitAudit (suppR mem_suppR_zero mem_suppR_one)
open MUFPF.SupportOrbitSeparationAudit (suppR_univ_of_ne)
open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.SupportOrbitInvariantAudit (mem_suppC_zero mem_suppC_one)
open MUFPF.ComplexSupportOrbitSeparation (suppC_univ_of_ne)
open MUFPF.MixedZeroOrbitAudit (mixedMove mixedMove_refl mixedMove_symm mixedMove_trans)
open MUFPF.ComplexOrbitLabelAudit (cmove cmove_refl cmove_symm cmove_trans)
open MUFPF.CompleteInvariantUniqueness (IsComplete complete_iff)
open MUFPF.LabelFiberTable (signLabel_eq_zero_of_prod)

/-! ## 实侧：`{−2,−1,0,1,2}²` -/

/-- `Fin 5 → ℝ`：`{−2,−1,0,1,2}`。 -/
noncomputable def rval5 : Fin 5 → ℝ := ![-2, -1, 0, 1, 2]

/-- 实网格点 → `ℝ × ℝ`。 -/
noncomputable def ptR5 (g : Fin 5 × Fin 5) : ℝ × ℝ := (rval5 g.1, rval5 g.2)

/-- `mixedMove` 在 25 点实网格上的拉回等价关系。 -/
noncomputable def gridSetoidR5 : Setoid (Fin 5 × Fin 5) where
  r a b := mixedMove (ptR5 a).1 (ptR5 a).2 (ptR5 b).1 (ptR5 b).2
  iseqv :=
    ⟨fun a => mixedMove_refl (ptR5 a).1 (ptR5 a).2,
      fun {a b} (h : mixedMove (ptR5 a).1 (ptR5 a).2 (ptR5 b).1 (ptR5 b).2) =>
        mixedMove_symm (ptR5 a).1 (ptR5 a).2 (ptR5 b).1 (ptR5 b).2 h,
      fun {a b c} (h1 : mixedMove (ptR5 a).1 (ptR5 a).2 (ptR5 b).1 (ptR5 b).2)
          (h2 : mixedMove (ptR5 b).1 (ptR5 b).2 (ptR5 c).1 (ptR5 c).2) =>
        mixedMove_trans (ptR5 a).1 (ptR5 a).2 (ptR5 b).1 (ptR5 b).2 (ptR5 c).1 (ptR5 c).2 h1 h2⟩

/-- 25 点实网格上的标签（§117 `tagR` 的拉回）。 -/
noncomputable def gridTagR5 (g : Fin 5 × Fin 5) :
    Finset (Fin 2) × Quotient signSetoid :=
  tagR (ptR5 g)

/-- 25 点实网格上 `gridTagR5` 是完全不变量。 -/
theorem gridTagR5_complete : IsComplete gridSetoidR5 gridTagR5 := fun _ _ => move_iff_tagR

/-- ★★ 25 点实网格：轨道数 = 标签像基数。 -/
theorem grid_cardR5 :
    Fintype.card (Quotient gridSetoidR5) = (Finset.univ.image gridTagR5).card := by
  obtain ⟨hres, hinj⟩ := (complete_iff gridSetoidR5 gridTagR5).mp gridTagR5_complete
  exact quotient_card_eq_image gridSetoidR5 gridTagR5 hres hinj

/-- 实网格坐标只取 `{−2,−1,0,1,2}`。 -/
theorem rval5_cases (i : Fin 5) :
    rval5 i = -2 ∨ rval5 i = -1 ∨ rval5 i = 0 ∨ rval5 i = 1 ∨ rval5 i = 2 := by
  fin_cases i <;> simp [rval5]

/-- ★ 25 支实乘积表。 -/
theorem prodR5_cases {x y : ℝ}
    (hx : x = -2 ∨ x = -1 ∨ x = 0 ∨ x = 1 ∨ x = 2)
    (hy : y = -2 ∨ y = -1 ∨ y = 0 ∨ y = 1 ∨ y = 2) :
    x * y = -4 ∨ x * y = -2 ∨ x * y = -1 ∨ x * y = 0 ∨ x * y = 1 ∨ x * y = 2 ∨ x * y = 4 := by
  rcases hx with rfl | rfl | rfl | rfl | rfl <;>
    rcases hy with rfl | rfl | rfl | rfl | rfl <;> norm_num

/-- ★ 25 点实网格上标号只取 `⟦0⟧／⟦1⟧／⟦2⟧／⟦4⟧`（`±` 只认同相反数）。 -/
theorem labelR5_cases (g : Fin 5 × Fin 5) :
    signLabel (ptR5 g) = Quotient.mk signSetoid (0 : ℝ) ∨
      signLabel (ptR5 g) = Quotient.mk signSetoid (1 : ℝ) ∨
        signLabel (ptR5 g) = Quotient.mk signSetoid (2 : ℝ) ∨
          signLabel (ptR5 g) = Quotient.mk signSetoid (4 : ℝ) := by
  have hp := prodR5_cases (rval5_cases g.1) (rval5_cases g.2)
  simp only [ptR5]
  unfold signLabel
  rcases hp with hp | hp | hp | hp | hp | hp | hp
  · rw [hp]
    exact Or.inr (Or.inr (Or.inr (Quotient.sound (Or.inr rfl))))
  · rw [hp]
    exact Or.inr (Or.inr (Or.inl (Quotient.sound (Or.inr rfl))))
  · rw [hp]
    exact Or.inr (Or.inl (Quotient.sound (Or.inr rfl)))
  · rw [hp]
    exact Or.inl (Quotient.sound (Or.inl rfl))
  · rw [hp]
    exact Or.inr (Or.inl (Quotient.sound (Or.inl rfl)))
  · rw [hp]
    exact Or.inr (Or.inr (Or.inl (Quotient.sound (Or.inl rfl))))
  · rw [hp]
    exact Or.inr (Or.inr (Or.inr (Quotient.sound (Or.inl rfl))))

/-- 实：标号为 `⟦0⟧` ⟹ 乘积为零。 -/
theorem labelR_eq_zero_imp_prod {p : ℝ × ℝ}
    (h : signLabel p = Quotient.mk signSetoid (0 : ℝ)) : p.1 * p.2 = 0 := by
  unfold signLabel at h
  have hs : signRel (p.1 * p.2) 0 := (signRel_iff_quot (p.1 * p.2) 0).mpr h
  rcases hs with hs | hs
  · exact hs
  · rw [hs]; ring

/-- 商不等 ⟸ 关系不成立。 -/
theorem quotR_ne {x y : ℝ} (h : ¬ signRel x y) :
    Quotient.mk signSetoid x ≠ Quotient.mk signSetoid y :=
  fun he => h ((signRel_iff_quot x y).mpr he)

/-- `⟦0⟧ ≠ ⟦1⟧`（实）。 -/
theorem labR_01 :
    Quotient.mk signSetoid (0 : ℝ) ≠ Quotient.mk signSetoid (1 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦0⟧ ≠ ⟦2⟧`（实）。 -/
theorem labR_02 :
    Quotient.mk signSetoid (0 : ℝ) ≠ Quotient.mk signSetoid (2 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦0⟧ ≠ ⟦4⟧`（实）。 -/
theorem labR_04 :
    Quotient.mk signSetoid (0 : ℝ) ≠ Quotient.mk signSetoid (4 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦1⟧ ≠ ⟦2⟧`（实）。 -/
theorem labR_12 :
    Quotient.mk signSetoid (1 : ℝ) ≠ Quotient.mk signSetoid (2 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦1⟧ ≠ ⟦4⟧`（实）。 -/
theorem labR_14 :
    Quotient.mk signSetoid (1 : ℝ) ≠ Quotient.mk signSetoid (4 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦2⟧ ≠ ⟦4⟧`（实）。 -/
theorem labR_24 :
    Quotient.mk signSetoid (2 : ℝ) ≠ Quotient.mk signSetoid (4 : ℝ) :=
  quotR_ne (by rintro (h | h) <;> norm_num at h)

/-- 支撑只有四支。 -/
theorem suppR_cases (p : ℝ × ℝ) :
    suppR p = ∅ ∨ suppR p = {(1 : Fin 2)} ∨ suppR p = {(0 : Fin 2)} ∨
      suppR p = Finset.univ := by
  unfold suppR
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- 标签不相等（支撑侧不同即可）。 -/
theorem tagR_ne_of_supp {s₁ s₂ : Finset (Fin 2)} {l₁ l₂ : Quotient signSetoid}
    (h : s₁ ≠ s₂) :
    ((s₁, l₁) : Finset (Fin 2) × Quotient signSetoid) ≠ (s₂, l₂) :=
  fun he => h (congrArg Prod.fst he)

/-- 标签不相等（标号侧不同即可）。 -/
theorem tagR_ne_of_label {s₁ s₂ : Finset (Fin 2)} {l₁ l₂ : Quotient signSetoid}
    (h : l₁ ≠ l₂) :
    ((s₁, l₁) : Finset (Fin 2) × Quotient signSetoid) ≠ (s₂, l₂) :=
  fun he => h (congrArg Prod.snd he)

/-- ★ 实侧候选标签集（6 元）：三种零型 + `univ` 配 `⟦1⟧／⟦2⟧／⟦4⟧`。 -/
noncomputable def tagSetR5 : Finset (Finset (Fin 2) × Quotient signSetoid) :=
  {(∅, Quotient.mk signSetoid (0 : ℝ)),
    ({(1 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)),
    ({(0 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)),
    (Finset.univ, Quotient.mk signSetoid (1 : ℝ)),
    (Finset.univ, Quotient.mk signSetoid (2 : ℝ)),
    (Finset.univ, Quotient.mk signSetoid (4 : ℝ))}

/-- ★★ 25 点实网格的标签落在 6 元候选集内。 -/
theorem tagR5_mem (g : Fin 5 × Fin 5) : tagR (ptR5 g) ∈ tagSetR5 := by
  by_cases hz : (ptR5 g).1 * (ptR5 g).2 = 0
  · have hl : signLabel (ptR5 g) = Quotient.mk signSetoid (0 : ℝ) := signLabel_eq_zero_of_prod hz
    rcases suppR_cases (ptR5 g) with hs | hs | hs | hs
    · have htag : tagR (ptR5 g) = (∅, Quotient.mk signSetoid (0 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]
    · have htag : tagR (ptR5 g) = ({(1 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]
    · have htag : tagR (ptR5 g) = ({(0 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]
    · exfalso
      have h1 : (ptR5 g).1 ≠ 0 := by
        have hmem : ((0 : Fin 2) ∈ suppR (ptR5 g)) := by rw [hs]; simp
        exact (mem_suppR_zero (ptR5 g)).mp hmem
      have h2 : (ptR5 g).2 ≠ 0 := by
        have hmem : ((1 : Fin 2) ∈ suppR (ptR5 g)) := by rw [hs]; simp
        exact (mem_suppR_one (ptR5 g)).mp hmem
      exact (mul_ne_zero h1 h2) hz
  · have hl0 : signLabel (ptR5 g) ≠ Quotient.mk signSetoid (0 : ℝ) :=
      fun he => hz (labelR_eq_zero_imp_prod he)
    have h1 : (ptR5 g).1 ≠ 0 := fun h => hz (by rw [h, zero_mul])
    have h2 : (ptR5 g).2 ≠ 0 := fun h => hz (by rw [h, mul_zero])
    have hs : suppR (ptR5 g) = Finset.univ := suppR_univ_of_ne (ptR5 g) h1 h2
    rcases labelR5_cases g with hl | hl | hl | hl
    · exact absurd hl hl0
    · have htag : tagR (ptR5 g) = (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]
    · have htag : tagR (ptR5 g) = (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]
    · have htag : tagR (ptR5 g) = (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := by
        show (suppR (ptR5 g), signLabel (ptR5 g)) = _ 
        rw [hs, hl]
      rw [htag]; simp [tagSetR5]

/-- 六元候选集的基数。 -/
theorem tagSetR5_card : tagSetR5.card = 6 := by
  have hAB : ((∅ : Finset (Fin 2)), Quotient.mk signSetoid (0 : ℝ)) ≠
      (({(1 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) := tagR_ne_of_supp (by decide)
  have hAC : ((∅ : Finset (Fin 2)), Quotient.mk signSetoid (0 : ℝ)) ≠
      (({(0 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) := tagR_ne_of_supp (by decide)
  have hAD : ((∅ : Finset (Fin 2)), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) := tagR_ne_of_supp (by decide)
  have hAE : ((∅ : Finset (Fin 2)), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := tagR_ne_of_supp (by decide)
  have hAF : ((∅ : Finset (Fin 2)), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := tagR_ne_of_supp (by decide)
  have hBC : (({(1 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (({(0 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) := tagR_ne_of_supp (by decide)
  have hBD : (({(1 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) := tagR_ne_of_supp (by decide)
  have hBE : (({(1 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := tagR_ne_of_supp (by decide)
  have hBF : (({(1 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := tagR_ne_of_supp (by decide)
  have hCD : (({(0 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) := tagR_ne_of_supp (by decide)
  have hCE : (({(0 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := tagR_ne_of_supp (by decide)
  have hCF : (({(0 : Fin 2)}), Quotient.mk signSetoid (0 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := tagR_ne_of_supp (by decide)
  have hDE : (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := tagR_ne_of_label labR_12
  have hDF : (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := tagR_ne_of_label labR_14
  have hEF : (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) ≠
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := tagR_ne_of_label labR_24
  simp only [tagSetR5]
  rw [Finset.card_insert_of_notMem (by simp [hAB, hAC, hAD, hAE, hAF]),
    Finset.card_insert_of_notMem (by simp [hBC, hBD, hBE, hBF]),
    Finset.card_insert_of_notMem (by simp [hCD, hCE, hCF]),
    Finset.card_insert_of_notMem (by simp [hDE, hDF]),
    Finset.card_insert_of_notMem (by simp [hEF]),
    Finset.card_singleton]

/-! ### 实侧：六点见证 -/

/-- `(0,0)` 的标签：`(∅, ⟦0⟧)`。 -/
theorem tagR5_origin :
    gridTagR5 (((2, 2) : Fin 5 × Fin 5)) = (∅, Quotient.mk signSetoid (0 : ℝ)) := by
  simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]

/-- `(0,1)` 的标签：`({1}, ⟦0⟧)`。 -/
theorem tagR5_caxis :
    gridTagR5 (((2, 3) : Fin 5 × Fin 5)) = ({(1 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)) := by
  simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]

/-- `(1,0)` 的标签：`({0}, ⟦0⟧)`。 -/
theorem tagR5_baxis :
    gridTagR5 (((3, 2) : Fin 5 × Fin 5)) = ({(0 : Fin 2)}, Quotient.mk signSetoid (0 : ℝ)) := by
  simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]

/-- `(1,1)` 的标签：`(univ, ⟦1⟧)`。 -/
theorem tagR5_unit :
    gridTagR5 (((3, 3) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoid (1 : ℝ)) := by
  simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]

/-- `(−2,1)` 的标签：`(univ, ⟦2⟧)`（`bc = −2`，`±` 认同 `2`）。 -/
theorem tagR5_two :
    gridTagR5 (((0, 3) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoid (2 : ℝ)) := by
  have h : gridTagR5 (((0, 3) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoid (rval5 0 * rval5 3)) := by
    simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]
  rw [h]
  have h0 : rval5 0 = (-2 : ℝ) := by simp [rval5]
  have h3 : rval5 3 = (1 : ℝ) := by simp [rval5]
  have hp : rval5 0 * rval5 3 = -(2 : ℝ) := by rw [h0, h3]; norm_num
  rw [hp]
  exact Prod.ext rfl (Quotient.sound (Or.inr rfl))

/-- `(2,2)` 的标签：`(univ, ⟦4⟧)`。 -/
theorem tagR5_four :
    gridTagR5 (((4, 4) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoid (4 : ℝ)) := by
  have h : gridTagR5 (((4, 4) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoid (rval5 4 * rval5 4)) := by
    simp [gridTagR5, tagR, ptR5, rval5, suppR, signLabel]
  rw [h]
  have h4 : rval5 4 = (2 : ℝ) := by simp [rval5]
  have hp : rval5 4 * rval5 4 = (4 : ℝ) := by rw [h4]; norm_num
  rw [hp]

/-- 候选集的每一点都不落空。 -/
theorem tagSetR5_subset_image : tagSetR5 ⊆ Finset.univ.image gridTagR5 := by
  intro x hx
  simp only [tagSetR5, Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl | rfl
  · exact Finset.mem_image.mpr ⟨((2, 2) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_origin⟩
  · exact Finset.mem_image.mpr ⟨((2, 3) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_caxis⟩
  · exact Finset.mem_image.mpr ⟨((3, 2) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_baxis⟩
  · exact Finset.mem_image.mpr ⟨((3, 3) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_unit⟩
  · exact Finset.mem_image.mpr ⟨((0, 3) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_two⟩
  · exact Finset.mem_image.mpr ⟨((4, 4) : Fin 5 × Fin 5), Finset.mem_univ _, tagR5_four⟩

/-- 标签像落在候选集内。 -/
theorem image_tagR5_subset : (Finset.univ.image gridTagR5) ⊆ tagSetR5 := by
  intro x hx
  obtain ⟨g, -, hg⟩ := Finset.mem_image.mp hx
  rw [← hg]
  exact tagR5_mem g

/-- ★★ 25 点实网格：标签像基数 = 6（两侧夹逼）。 -/
theorem image_tagR5_card : (Finset.univ.image gridTagR5).card = 6 := by
  refine le_antisymm ?_ ?_
  · have h := Finset.card_le_card image_tagR5_subset
    rwa [tagSetR5_card] at h
  · have h := Finset.card_le_card tagSetR5_subset_image
    rwa [tagSetR5_card] at h

/-- ★★★ 25 点实网格的轨道数 = 6。 -/
theorem grid_cardR5_eq_six : Fintype.card (Quotient gridSetoidR5) = 6 := by
  rw [grid_cardR5, image_tagR5_card]

/-! ## 复侧：`{0,1,−1,i,−i}²` -/

/-- `Fin 5 → ℂ`：`{0,1,−1,i,−i}`。 -/
noncomputable def cval5 : Fin 5 → ℂ := ![0, 1, -1, Complex.I, -Complex.I]

/-- 复网格点 → `ℂ × ℂ`。 -/
noncomputable def ptC5 (g : Fin 5 × Fin 5) : ℂ × ℂ := (cval5 g.1, cval5 g.2)

/-- `cmove` 在 25 点复网格上的拉回等价关系。 -/
noncomputable def gridSetoidC5 : Setoid (Fin 5 × Fin 5) where
  r a b := cmove (ptC5 a).1 (ptC5 a).2 (ptC5 b).1 (ptC5 b).2
  iseqv :=
    ⟨fun a => cmove_refl (ptC5 a).1 (ptC5 a).2,
      fun {a b} (h : cmove (ptC5 a).1 (ptC5 a).2 (ptC5 b).1 (ptC5 b).2) =>
        cmove_symm h,
      fun {a b c} (h1 : cmove (ptC5 a).1 (ptC5 a).2 (ptC5 b).1 (ptC5 b).2)
          (h2 : cmove (ptC5 b).1 (ptC5 b).2 (ptC5 c).1 (ptC5 c).2) =>
        cmove_trans h1 h2⟩

/-- 25 点复网格上的标签。 -/
noncomputable def gridTagC5 (g : Fin 5 × Fin 5) :
    Finset (Fin 2) × Quotient signSetoidC :=
  tagC (ptC5 g)

/-- 25 点复网格上 `gridTagC5` 是完全不变量。 -/
theorem gridTagC5_complete : IsComplete gridSetoidC5 gridTagC5 := fun _ _ => move_iff_tagC

/-- ★★ 25 点复网格：轨道数 = 标签像基数。 -/
theorem grid_cardC5 :
    Fintype.card (Quotient gridSetoidC5) = (Finset.univ.image gridTagC5).card := by
  obtain ⟨hres, hinj⟩ := (complete_iff gridSetoidC5 gridTagC5).mp gridTagC5_complete
  exact quotient_card_eq_image gridSetoidC5 gridTagC5 hres hinj

/-- 复网格坐标只取 `{0,1,−1,i,−i}`。 -/
theorem cval5_cases (i : Fin 5) :
    cval5 i = 0 ∨ cval5 i = 1 ∨ cval5 i = -1 ∨ cval5 i = Complex.I ∨
      cval5 i = -Complex.I := by
  fin_cases i <;> simp [cval5]

/-- ★ 25 支复乘积表。 -/
theorem prodC5_cases {x y : ℂ}
    (hx : x = 0 ∨ x = 1 ∨ x = -1 ∨ x = Complex.I ∨ x = -Complex.I)
    (hy : y = 0 ∨ y = 1 ∨ y = -1 ∨ y = Complex.I ∨ y = -Complex.I) :
    x * y = 0 ∨ x * y = 1 ∨ x * y = -1 ∨ x * y = Complex.I ∨ x * y = -Complex.I := by
  rcases hx with rfl | rfl | rfl | rfl | rfl <;>
    rcases hy with rfl | rfl | rfl | rfl | rfl <;>
      norm_num [Complex.ext_iff]

/-- ★ 25 点复网格上标号只取 `⟦0⟧／⟦1⟧／⟦i⟧`。 -/
theorem labelC5_cases (g : Fin 5 × Fin 5) :
    signLabelC (ptC5 g) = Quotient.mk signSetoidC (0 : ℂ) ∨
      signLabelC (ptC5 g) = Quotient.mk signSetoidC (1 : ℂ) ∨
        signLabelC (ptC5 g) = Quotient.mk signSetoidC Complex.I := by
  have hp := prodC5_cases (cval5_cases g.1) (cval5_cases g.2)
  simp only [ptC5]
  unfold signLabelC
  rcases hp with hp | hp | hp | hp | hp
  · rw [hp]
    exact Or.inl (Quotient.sound (Or.inl rfl))
  · rw [hp]
    exact Or.inr (Or.inl (Quotient.sound (Or.inl rfl)))
  · rw [hp]
    exact Or.inr (Or.inl (Quotient.sound (Or.inr rfl)))
  · rw [hp]
    exact Or.inr (Or.inr (Quotient.sound (Or.inl rfl)))
  · rw [hp]
    exact Or.inr (Or.inr (Quotient.sound (Or.inr rfl)))

/-- 复：标号为 `⟦0⟧` ⟹ 乘积为零。 -/
theorem labelC_eq_zero_imp_prod {p : ℂ × ℂ}
    (h : signLabelC p = Quotient.mk signSetoidC (0 : ℂ)) : p.1 * p.2 = 0 := by
  unfold signLabelC at h
  have hs : signRelC (p.1 * p.2) 0 := (signRelC_iff_quot (p.1 * p.2) 0).mpr h
  rcases hs with hs | hs
  · exact hs
  · rw [hs]; ring

/-- 商不等 ⟸ 关系不成立（复）。 -/
theorem quotC_ne {x y : ℂ} (h : ¬ signRelC x y) :
    Quotient.mk signSetoidC x ≠ Quotient.mk signSetoidC y :=
  fun he => h ((signRelC_iff_quot x y).mpr he)

/-- `⟦0⟧ ≠ ⟦1⟧`（复）。 -/
theorem labC_01 :
    Quotient.mk signSetoidC (0 : ℂ) ≠ Quotient.mk signSetoidC (1 : ℂ) :=
  quotC_ne (by rintro (h | h) <;> norm_num at h)

/-- `⟦1⟧ ≠ ⟦i⟧`（复；§120 的 `not_signRelC_one_I` 的另一条路径）。 -/
theorem labC_1I :
    Quotient.mk signSetoidC (1 : ℂ) ≠ Quotient.mk signSetoidC Complex.I := by
  intro h
  have hs : signRelC (1 : ℂ) Complex.I := (signRelC_iff_quot 1 Complex.I).mpr h
  rcases hs with hs | hs
  · have him := congrArg Complex.im hs
    simp at him
  · have him := congrArg Complex.im hs
    simp at him

/-- `⟦0⟧ ≠ ⟦i⟧`（复）。 -/
theorem labC_0I :
    Quotient.mk signSetoidC (0 : ℂ) ≠ Quotient.mk signSetoidC Complex.I := by
  intro h
  have hs : signRelC (0 : ℂ) Complex.I := (signRelC_iff_quot 0 Complex.I).mpr h
  rcases hs with hs | hs
  · have him := congrArg Complex.im hs
    simp at him
  · have him := congrArg Complex.im hs
    simp at him

/-- 支撑只有四支（复）。 -/
theorem suppC_cases (p : ℂ × ℂ) :
    suppC p = ∅ ∨ suppC p = {(1 : Fin 2)} ∨ suppC p = {(0 : Fin 2)} ∨
      suppC p = Finset.univ := by
  unfold suppC
  by_cases h1 : p.1 = 0 <;> by_cases h2 : p.2 = 0 <;> simp [h1, h2]

/-- 标签不相等（复，支撑侧）。 -/
theorem tagC_ne_of_supp {s₁ s₂ : Finset (Fin 2)} {l₁ l₂ : Quotient signSetoidC}
    (h : s₁ ≠ s₂) :
    ((s₁, l₁) : Finset (Fin 2) × Quotient signSetoidC) ≠ (s₂, l₂) :=
  fun he => h (congrArg Prod.fst he)

/-- 标签不相等（复，标号侧）。 -/
theorem tagC_ne_of_label {s₁ s₂ : Finset (Fin 2)} {l₁ l₂ : Quotient signSetoidC}
    (h : l₁ ≠ l₂) :
    ((s₁, l₁) : Finset (Fin 2) × Quotient signSetoidC) ≠ (s₂, l₂) :=
  fun he => h (congrArg Prod.snd he)

/-- ★ 复侧候选标签集（5 元）：三种零型 + `univ` 配 `⟦1⟧／⟦i⟧`。 -/
noncomputable def tagSetC5 : Finset (Finset (Fin 2) × Quotient signSetoidC) :=
  {(∅, Quotient.mk signSetoidC (0 : ℂ)),
    ({(1 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)),
    ({(0 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)),
    (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)),
    (Finset.univ, Quotient.mk signSetoidC Complex.I)}

/-- ★★ 25 点复网格的标签落在 5 元候选集内。 -/
theorem tagC5_mem (g : Fin 5 × Fin 5) : tagC (ptC5 g) ∈ tagSetC5 := by
  by_cases hz : (ptC5 g).1 * (ptC5 g).2 = 0
  · have hl : signLabelC (ptC5 g) = Quotient.mk signSetoidC (0 : ℂ) := by
      unfold signLabelC
      rw [hz]
    rcases suppC_cases (ptC5 g) with hs | hs | hs | hs
    · have htag : tagC (ptC5 g) = (∅, Quotient.mk signSetoidC (0 : ℂ)) := by
        show (suppC (ptC5 g), signLabelC (ptC5 g)) = _
        rw [hs, hl]
      rw [htag]; simp [tagSetC5]
    · have htag : tagC (ptC5 g) = ({(1 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)) := by
        show (suppC (ptC5 g), signLabelC (ptC5 g)) = _
        rw [hs, hl]
      rw [htag]; simp [tagSetC5]
    · have htag : tagC (ptC5 g) = ({(0 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)) := by
        show (suppC (ptC5 g), signLabelC (ptC5 g)) = _
        rw [hs, hl]
      rw [htag]; simp [tagSetC5]
    · exfalso
      have h1 : (ptC5 g).1 ≠ 0 := by
        have hmem : ((0 : Fin 2) ∈ suppC (ptC5 g)) := by rw [hs]; simp
        exact (mem_suppC_zero (ptC5 g)).mp hmem
      have h2 : (ptC5 g).2 ≠ 0 := by
        have hmem : ((1 : Fin 2) ∈ suppC (ptC5 g)) := by rw [hs]; simp
        exact (mem_suppC_one (ptC5 g)).mp hmem
      exact (mul_ne_zero h1 h2) hz
  · have hl0 : signLabelC (ptC5 g) ≠ Quotient.mk signSetoidC (0 : ℂ) :=
      fun he => hz (labelC_eq_zero_imp_prod he)
    have h1 : (ptC5 g).1 ≠ 0 := fun h => hz (by rw [h, zero_mul])
    have h2 : (ptC5 g).2 ≠ 0 := fun h => hz (by rw [h, mul_zero])
    have hs : suppC (ptC5 g) = Finset.univ := suppC_univ_of_ne (ptC5 g) h1 h2
    rcases labelC5_cases g with hl | hl | hl
    · exact absurd hl hl0
    · have htag : tagC (ptC5 g) = (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) := by
        show (suppC (ptC5 g), signLabelC (ptC5 g)) = _
        rw [hs, hl]
      rw [htag]; simp [tagSetC5]
    · have htag : tagC (ptC5 g) = (Finset.univ, Quotient.mk signSetoidC Complex.I) := by
        show (suppC (ptC5 g), signLabelC (ptC5 g)) = _
        rw [hs, hl]
      rw [htag]; simp [tagSetC5]

/-- 五元候选集的基数。 -/
theorem tagSetC5_card : tagSetC5.card = 5 := by
  have hAB : ((∅ : Finset (Fin 2)), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (({(1 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) := tagC_ne_of_supp (by decide)
  have hAC : ((∅ : Finset (Fin 2)), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (({(0 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) := tagC_ne_of_supp (by decide)
  have hAD : ((∅ : Finset (Fin 2)), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) := tagC_ne_of_supp (by decide)
  have hAE : ((∅ : Finset (Fin 2)), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC Complex.I) := tagC_ne_of_supp (by decide)
  have hBC : (({(1 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (({(0 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) := tagC_ne_of_supp (by decide)
  have hBD : (({(1 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) := tagC_ne_of_supp (by decide)
  have hBE : (({(1 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC Complex.I) := tagC_ne_of_supp (by decide)
  have hCD : (({(0 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) := tagC_ne_of_supp (by decide)
  have hCE : (({(0 : Fin 2)}), Quotient.mk signSetoidC (0 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC Complex.I) := tagC_ne_of_supp (by decide)
  have hDE : (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) ≠
      (Finset.univ, Quotient.mk signSetoidC Complex.I) := tagC_ne_of_label labC_1I
  simp only [tagSetC5]
  rw [Finset.card_insert_of_notMem (by simp [hAB, hAC, hAD, hAE]),
    Finset.card_insert_of_notMem (by simp [hBC, hBD, hBE]),
    Finset.card_insert_of_notMem (by simp [hCD, hCE]),
    Finset.card_insert_of_notMem (by simp [hDE]),
    Finset.card_singleton]

/-! ### 复侧：五点见证 -/

/-- `(0,0)` 的标签：`(∅, ⟦0⟧)`。 -/
theorem tagC5_origin :
    gridTagC5 (((0, 0) : Fin 5 × Fin 5)) = (∅, Quotient.mk signSetoidC (0 : ℂ)) := by
  simp [gridTagC5, tagC, ptC5, cval5, suppC, signLabelC]

/-- `(0,1)` 的标签：`({1}, ⟦0⟧)`。 -/
theorem tagC5_caxis :
    gridTagC5 (((0, 1) : Fin 5 × Fin 5)) = ({(1 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)) := by
  simp [gridTagC5, tagC, ptC5, cval5, suppC, signLabelC]

/-- `(1,0)` 的标签：`({0}, ⟦0⟧)`。 -/
theorem tagC5_baxis :
    gridTagC5 (((1, 0) : Fin 5 × Fin 5)) = ({(0 : Fin 2)}, Quotient.mk signSetoidC (0 : ℂ)) := by
  simp [gridTagC5, tagC, ptC5, cval5, suppC, signLabelC]

/-- `(1,1)` 的标签：`(univ, ⟦1⟧)`。 -/
theorem tagC5_unit :
    gridTagC5 (((1, 1) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoidC (1 : ℂ)) := by
  simp [gridTagC5, tagC, ptC5, cval5, suppC, signLabelC]

/-- `(1,i)` 的标签：`(univ, ⟦i⟧)`。 -/
theorem tagC5_I :
    gridTagC5 (((1, 3) : Fin 5 × Fin 5)) =
      (Finset.univ, Quotient.mk signSetoidC Complex.I) := by
  simp [gridTagC5, tagC, ptC5, cval5, suppC, signLabelC]

/-- 候选集的每一点都不落空（复）。 -/
theorem tagSetC5_subset_image : tagSetC5 ⊆ Finset.univ.image gridTagC5 := by
  intro x hx
  simp only [tagSetC5, Finset.mem_insert, Finset.mem_singleton] at hx
  rcases hx with rfl | rfl | rfl | rfl | rfl
  · exact Finset.mem_image.mpr ⟨((0, 0) : Fin 5 × Fin 5), Finset.mem_univ _, tagC5_origin⟩
  · exact Finset.mem_image.mpr ⟨((0, 1) : Fin 5 × Fin 5), Finset.mem_univ _, tagC5_caxis⟩
  · exact Finset.mem_image.mpr ⟨((1, 0) : Fin 5 × Fin 5), Finset.mem_univ _, tagC5_baxis⟩
  · exact Finset.mem_image.mpr ⟨((1, 1) : Fin 5 × Fin 5), Finset.mem_univ _, tagC5_unit⟩
  · exact Finset.mem_image.mpr ⟨((1, 3) : Fin 5 × Fin 5), Finset.mem_univ _, tagC5_I⟩

/-- 标签像落在候选集内（复）。 -/
theorem image_tagC5_subset : (Finset.univ.image gridTagC5) ⊆ tagSetC5 := by
  intro x hx
  obtain ⟨g, -, hg⟩ := Finset.mem_image.mp hx
  rw [← hg]
  exact tagC5_mem g

/-- ★★ 25 点复网格：标签像基数 = 5。 -/
theorem image_tagC5_card : (Finset.univ.image gridTagC5).card = 5 := by
  refine le_antisymm ?_ ?_
  · have h := Finset.card_le_card image_tagC5_subset
    rwa [tagSetC5_card] at h
  · have h := Finset.card_le_card tagSetC5_subset_image
    rwa [tagSetC5_card] at h

/-- ★★★ 25 点复网格的轨道数 = 5。 -/
theorem grid_cardC5_eq_five : Fintype.card (Quotient gridSetoidC5) = 5 := by
  rw [grid_cardC5, image_tagC5_card]

/-! ## 判词 -/

/-- 六合取：25 点两侧的轨道数、标签像基数、候选集基数。 -/
theorem grid25_verdict :
    (Fintype.card (Quotient gridSetoidR5) = 6)
      ∧ ((Finset.univ.image gridTagR5).card = 6)
      ∧ (tagSetR5.card = 6)
      ∧ (Fintype.card (Quotient gridSetoidC5) = 5)
      ∧ ((Finset.univ.image gridTagC5).card = 5)
      ∧ (tagSetC5.card = 5) :=
  ⟨grid_cardR5_eq_six, image_tagR5_card, tagSetR5_card,
    grid_cardC5_eq_five, image_tagC5_card, tagSetC5_card⟩

end MUFPF.Grid25Count
