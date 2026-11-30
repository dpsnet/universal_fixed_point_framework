/-
# §127 标号纤维表：像基数（复 3 ／实 2）与零标号纤维（三轨）

§126.7 遗留第 1 项：标号侧的**像基数**一直停在「覆盖 + 三值互异 + 纤维分布」，没有写成一条
基数等式；§126.7 第 4 项：实侧标号与实侧轨道数（§123 的 `4`）也还没并到同一张表里。本模块一次闭合：

- `image_labelC_card`：复网格 `{0,1,i}²` 上 `signLabelC` 的像恰有 **3** 个值（`⟦0⟧`／`⟦1⟧`／`⟦i⟧`）；
- `image_labelR_card`：实网格 `{−1,0,1}²` 上 `signLabel` 的像恰有 **2** 个值（`⟦0⟧`／`⟦1⟧`）；
- `labelC_zero_iff_low`：复侧「标号为零」 ⟺ 类指标 `ccls ≤ 2` —— 零标号纤维**恰是**零区三型；
- `labelC_nonzero_class`／`labelR_nonzero_move`：非零区标号相同 ⟹ 同轨（非零纤维是单轨的）；
- `label_fiber_table_verdict`：七合取，把「3 vs 5」「2 vs 4」并排固定。

判决：两侧的标号都**只差一个零纤维**——`⟦0⟧` 纤维各含三条零型轨道（原点／`b` 轴／`c` 轴），
其余每条轨道独占一个标号；于是 `轨道数 − 标号数 = 2` 在实侧与复侧同时成立（`4 − 2`、`5 − 3`），
差数不是网格规模造成的，而是 §122 双侧支撑二分在标号层的直接投影。
-/

import MUFPFormalization.ComplexLabelRefinement
import MUFPFormalization.ExactOrbitCardinality
import MUFPFormalization.ComplexExactOrbitCardinality

set_option linter.unusedSimpArgs false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.LabelFiberTable

open MUFPF.ComplexGridCounting (cgrid cGridSetoid)
open MUFPF.FiniteOrbitCount (cell ptR gridSetoid)
open MUFPF.ComplexExactOrbitCardinality (crepV ccls)
open MUFPF.SignLabelQuotient (signRel signRelC signSetoid signSetoidC signLabel signLabelC
  signRel_iff_quot)
open MUFPF.LabelAxisDuality (nonzero_label_suffices cnonzero_label_suffices)
open MUFPF.ComplexLabelRefinement (label_is_class_function label_coverage
  label_rep_zero_one label_rep_zero_two label_rep_three label_rep_four
  label_zero_ne_one label_zero_ne_I label_one_ne_I)
open MUFPF.TagExactnessAudit (tagR tagC tagR_inj tagC_inj)
open MUFPF.GridClassTagAgreement (ccls_iff_move ccls_rep)

noncomputable instance instDecEqQuotR : DecidableEq (Quotient signSetoid) := Classical.decEq _

noncomputable instance instDecEqQuotC : DecidableEq (Quotient signSetoidC) := Classical.decEq _

/-! ## 实侧：像只有两个值 -/

/-- `⟦0⟧ ≠ ⟦1⟧`（实标号空间，商形式）。 -/
theorem quot_zero_ne_one :
    (Quotient.mk signSetoid (0 : ℝ)) ≠ Quotient.mk signSetoid (1 : ℝ) := by
  intro h
  exact absurd ((signRel_iff_quot (0 : ℝ) 1).mpr h) (by
    rintro (h' | h') <;> norm_num at h')

/-- 实点（乘积为 `0`）的标号是 `⟦0⟧`。 -/
theorem signLabel_eq_zero_of_prod {p : ℝ × ℝ} (h : p.1 * p.2 = 0) :
    signLabel p = Quotient.mk signSetoid (0 : ℝ) := by
  unfold signLabel
  rw [h]

/-- 实点（乘积为 `1`）的标号是 `⟦1⟧`。 -/
theorem signLabel_eq_one_of_prod {p : ℝ × ℝ} (h : p.1 * p.2 = 1) :
    signLabel p = Quotient.mk signSetoid (1 : ℝ) := by
  unfold signLabel
  rw [h]

/-- 实点（乘积为 `−1`）的标号也是 `⟦1⟧`（`±` 把 `−1` 与 `1` 认同）。 -/
theorem signLabel_eq_one_of_prod_neg {p : ℝ × ℝ} (h : p.1 * p.2 = -1) :
    signLabel p = Quotient.mk signSetoid (1 : ℝ) := by
  unfold signLabel
  rw [h]
  exact Quotient.sound (Or.inr (by norm_num))

/-- 实网格坐标只取 `−1`／`0`／`1`。 -/
theorem cell_mem (i : Fin 3) : cell i = -1 ∨ cell i = 0 ∨ cell i = 1 := by
  fin_cases i
  · exact Or.inl (by norm_num [cell])
  · exact Or.inr (Or.inl (by norm_num [cell]))
  · exact Or.inr (Or.inr (by norm_num [cell]))

/-- 实网格上任意点的标号只能是 `⟦0⟧` 或 `⟦1⟧`（`bc ∈ {−1,0,1}`，`±` 把 `−1` 认成 `1`）。 -/
theorem labelR_grid_cases (g : Fin 3 × Fin 3) :
    signLabel (ptR g) = Quotient.mk signSetoid (0 : ℝ) ∨
      signLabel (ptR g) = Quotient.mk signSetoid (1 : ℝ) := by
  obtain ⟨a, b⟩ := g
  have ha := cell_mem a
  have hb := cell_mem b
  rcases ha with ha | ha | ha <;> rcases hb with hb | hb | hb
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 1 := by
      show cell a * cell b = 1
      rw [ha, hb]
      norm_num
    exact Or.inr (signLabel_eq_one_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 0 := by
      show cell a * cell b = 0
      rw [ha, hb]
      norm_num
    exact Or.inl (signLabel_eq_zero_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = -1 := by
      show cell a * cell b = -1
      rw [ha, hb]
      norm_num
    exact Or.inr (signLabel_eq_one_of_prod_neg hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 0 := by
      show cell a * cell b = 0
      rw [ha, hb]
      norm_num
    exact Or.inl (signLabel_eq_zero_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 0 := by
      show cell a * cell b = 0
      rw [ha, hb]
      norm_num
    exact Or.inl (signLabel_eq_zero_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 0 := by
      show cell a * cell b = 0
      rw [ha, hb]
      norm_num
    exact Or.inl (signLabel_eq_zero_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = -1 := by
      show cell a * cell b = -1
      rw [ha, hb]
      norm_num
    exact Or.inr (signLabel_eq_one_of_prod_neg hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 0 := by
      show cell a * cell b = 0
      rw [ha, hb]
      norm_num
    exact Or.inl (signLabel_eq_zero_of_prod hp)
  · have hp : (ptR (a, b) : ℝ × ℝ).1 * (ptR (a, b) : ℝ × ℝ).2 = 1 := by
      show cell a * cell b = 1
      rw [ha, hb]
      norm_num
    exact Or.inr (signLabel_eq_one_of_prod hp)

/-- ★ 实网格上标号的像 = `{⟦0⟧, ⟦1⟧}`。 -/
theorem image_labelR_eq :
    (Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabel (ptR g))) =
      ({Quotient.mk signSetoid (0 : ℝ),
        Quotient.mk signSetoid (1 : ℝ)} : Finset (Quotient signSetoid)) := by
  ext x
  simp only [Finset.mem_image, Finset.mem_univ, true_and, Finset.mem_insert,
    Finset.mem_singleton]
  constructor
  · rintro ⟨g, hg⟩
    rw [← hg]
    exact labelR_grid_cases g
  · rintro (rfl | rfl)
    · exact ⟨((1, 1) : Fin 3 × Fin 3), by norm_num [ptR, cell, signLabel]⟩
    · exact ⟨((2, 2) : Fin 3 × Fin 3), by norm_num [ptR, cell, signLabel]⟩

/-- ★★ 实网格上标号的像基数 = 2。 -/
theorem image_labelR_card :
    (Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabel (ptR g))).card = 2 := by
  rw [image_labelR_eq]
  exact Finset.card_pair quot_zero_ne_one

/-! ## 复侧：像只有三个值 -/

/-- `crepV 0` 的标号就是 `⟦0⟧`。 -/
theorem label_rep_zero :
    signLabelC (cgrid (crepV 0)) = Quotient.mk signSetoidC (0 : ℂ) := by
  simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]

/-- ★ 复网格上标号的像 = `{⟦0⟧, ⟦1⟧, ⟦i⟧}`。 -/
theorem image_labelC_eq :
    (Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabelC (cgrid g))) =
      ({Quotient.mk signSetoidC (0 : ℂ), Quotient.mk signSetoidC (1 : ℂ),
        Quotient.mk signSetoidC Complex.I} : Finset (Quotient signSetoidC)) := by
  ext x
  simp only [Finset.mem_image, Finset.mem_univ, true_and, Finset.mem_insert,
    Finset.mem_singleton]
  constructor
  · rintro ⟨g, hg⟩
    rw [← hg]
    rcases label_coverage g with h | h | h
    · exact Or.inl (h.trans label_rep_zero)
    · exact Or.inr (Or.inl (h.trans label_rep_three))
    · exact Or.inr (Or.inr (h.trans label_rep_four))
  · rintro (rfl | rfl | rfl)
    · exact ⟨crepV 0, label_rep_zero⟩
    · exact ⟨crepV 3, label_rep_three⟩
    · exact ⟨crepV 4, label_rep_four⟩

/-- ★★ 复网格上标号的像基数 = 3（§126.7-1 关闭）。 -/
theorem image_labelC_card :
    (Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabelC (cgrid g))).card = 3 := by
  rw [image_labelC_eq]
  rw [Finset.card_insert_of_notMem (by simp [label_zero_ne_one, label_zero_ne_I]),
    Finset.card_insert_of_notMem (by simp [label_one_ne_I]), Finset.card_singleton]

/-! ## 零标号纤维恰是零区三型 -/

/-- 代表点的标号为零 ⟺ 指标落在 `{0,1,2}`。 -/
theorem label_rep_zero_iff_low (k : Fin 5) :
    signLabelC (cgrid (crepV k)) = Quotient.mk signSetoidC (0 : ℂ) ↔
      (k = 0 ∨ k = 1 ∨ k = 2) := by
  constructor
  · intro h
    fin_cases k <;> dsimp only at h ⊢
    · exact Or.inl rfl
    · exact Or.inr (Or.inl rfl)
    · exact Or.inr (Or.inr rfl)
    · change signLabelC (cgrid (crepV 3)) = Quotient.mk signSetoidC (0 : ℂ) at h
      rw [label_rep_three] at h
      exact absurd h (by
        intro hh
        exact label_zero_ne_one hh.symm)
    · change signLabelC (cgrid (crepV 4)) = Quotient.mk signSetoidC (0 : ℂ) at h
      rw [label_rep_four] at h
      exact absurd h (by
        intro hh
        exact label_zero_ne_I hh.symm)
  · rintro (rfl | rfl | rfl)
    · exact label_rep_zero
    · exact label_rep_zero_one.trans label_rep_zero
    · exact label_rep_zero_two.trans label_rep_zero

/-- ★★ 复侧：标号为零 ⟺ 类指标落在 `{0,1,2}`（零区三型）。 -/
theorem labelC_zero_iff_low (g : Fin 3 × Fin 3) :
    signLabelC (cgrid g) = Quotient.mk signSetoidC (0 : ℂ) ↔
      (ccls g = 0 ∨ ccls g = 1 ∨ ccls g = 2) := by
  have hlab : signLabelC (cgrid g) = signLabelC (cgrid (crepV (ccls g))) :=
    label_is_class_function (by rw [ccls_rep])
  rw [hlab]
  exact label_rep_zero_iff_low (ccls g)

/-! ## 非零纤维是单轨的 -/

/-- ★★ 复侧：非零点的标号相同 ⟹ 同类（非零纤维单轨）。 -/
theorem labelC_nonzero_class {a b : Fin 3 × Fin 3}
    (ha : (cgrid a).1 * (cgrid a).2 ≠ 0) (hb : (cgrid b).1 * (cgrid b).2 ≠ 0)
    (hl : signLabelC (cgrid a) = signLabelC (cgrid b)) : ccls a = ccls b := by
  have ha1 : (cgrid a).1 ≠ 0 := fun h => ha (by rw [h, zero_mul])
  have ha2 : (cgrid a).2 ≠ 0 := fun h => ha (by rw [h, mul_zero])
  have hb1 : (cgrid b).1 ≠ 0 := fun h => hb (by rw [h, zero_mul])
  have hb2 : (cgrid b).2 ≠ 0 := fun h => hb (by rw [h, mul_zero])
  have hs : MUFPF.ZeroTypeCountingAudit.suppC (cgrid a) =
      MUFPF.ZeroTypeCountingAudit.suppC (cgrid b) := by
    rw [MUFPF.ComplexSupportOrbitSeparation.suppC_univ_of_ne _ ha1 ha2,
      MUFPF.ComplexSupportOrbitSeparation.suppC_univ_of_ne _ hb1 hb2]
  exact (ccls_iff_move a b).mpr (tagC_inj (Prod.ext hs hl))

/-- ★★ 实侧：非零点的标号相同 ⟹ 同轨（非零纤维单轨）。 -/
theorem labelR_nonzero_move {a b : Fin 3 × Fin 3}
    (ha : (ptR a).1 * (ptR a).2 ≠ 0) (hb : (ptR b).1 * (ptR b).2 ≠ 0)
    (hl : signLabel (ptR a) = signLabel (ptR b)) : gridSetoid a b := by
  have ha1 : (ptR a).1 ≠ 0 := fun h => ha (by rw [h, zero_mul])
  have ha2 : (ptR a).2 ≠ 0 := fun h => ha (by rw [h, mul_zero])
  have hb1 : (ptR b).1 ≠ 0 := fun h => hb (by rw [h, zero_mul])
  have hb2 : (ptR b).2 ≠ 0 := fun h => hb (by rw [h, mul_zero])
  have hs : MUFPF.RealSupportOrbitAudit.suppR (ptR a) =
      MUFPF.RealSupportOrbitAudit.suppR (ptR b) := by
    rw [MUFPF.SupportOrbitSeparationAudit.suppR_univ_of_ne _ ha1 ha2,
      MUFPF.SupportOrbitSeparationAudit.suppR_univ_of_ne _ hb1 hb2]
  exact tagR_inj (Prod.ext hs hl)

/-! ## 判决 -/

/-- 七合取判词：3 vs 5、2 vs 4、零纤维三型、非零纤维单轨（双侧）。 -/
theorem label_fiber_table_verdict :
    ((Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabelC (cgrid g))).card = 3)
    ∧ ((Finset.univ.image (fun g : Fin 3 × Fin 3 => signLabel (ptR g))).card = 2)
    ∧ (Fintype.card (Quotient cGridSetoid) = 5)
    ∧ (Fintype.card (Quotient gridSetoid) = 4)
    ∧ (∀ g : Fin 3 × Fin 3, signLabelC (cgrid g) = Quotient.mk signSetoidC (0 : ℂ) ↔
        (ccls g = 0 ∨ ccls g = 1 ∨ ccls g = 2))
    ∧ (∀ a b : Fin 3 × Fin 3, (cgrid a).1 * (cgrid a).2 ≠ 0 →
        (cgrid b).1 * (cgrid b).2 ≠ 0 → signLabelC (cgrid a) = signLabelC (cgrid b) →
        ccls a = ccls b)
    ∧ (∀ a b : Fin 3 × Fin 3, (ptR a).1 * (ptR a).2 ≠ 0 →
        (ptR b).1 * (ptR b).2 ≠ 0 → signLabel (ptR a) = signLabel (ptR b) →
        gridSetoid a b) :=
  ⟨image_labelC_card, image_labelR_card,
    MUFPF.ComplexExactOrbitCardinality.exact_cgrid_card,
    MUFPF.ExactOrbitCardinality.exact_grid_card,
    labelC_zero_iff_low,
    fun _ _ => labelC_nonzero_class,
    fun _ _ => labelR_nonzero_move⟩

end MUFPF.LabelFiberTable
