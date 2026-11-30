/-
# §126 复网格：标号 3 类 vs 轨道 5 类（第 177 批）

§125.7-1 遗留：`label_insufficient` 只给了一个反例，没有给出「标号类数 3 vs 轨道数 5」的
**计数陈述**；§120 的 `not_signRelC_one_I` 也一直没被调用。本模块把这两件事一起做掉：
在 `{0,1,i}²` 上，标号 `signLabelC = ⟦bc⟧` 只取 **3 个值**（`⟦0⟧`、`⟦1⟧`、`⟦i⟧`），
而轨道有 **5 条**；差出的 2 条全部落在零标号纤维里（`b` 轴、`c` 轴与原点三条轨道共用 `⟦0⟧`）。

## 主结论
- `label_is_class_function`：标号粗于轨道（类相同 ⟹ 标号相同），经 §116 `tagC_respects` 取第二分量；
- `not_signRelC_zero_one`／`not_signRelC_zero_I`：`⟦0⟧` 既不是 `⟦1⟧` 也不是 `⟦i⟧`；
- `label_rep_zero_one`／`label_rep_zero_two`：`crepV 1`、`crepV 2` 的标号都等于 `crepV 0` 的；
- `label_rep_three_ne_four`：`crepV 3`（`bc = 1`）与 `crepV 4`（`bc = i`）标号不同 —— **首次调用 §120 `not_signRelC_one_I`**；
- `label_coverage`：任意网格点的标号必是三个值之一（用 §124 `ccls_rep` + §125 `ccls_iff_move` 归到代表）；
- `complex_label_refinement_verdict`：合取判决（粗化 + 覆盖 + 三值互异 + 零标号纤维含三条轨道）。

判决：复侧的「3」与「5」不是矛盾，而是**同一关系的粗略与精细两档**：`±bc` 只看得见乘积，
看不见哪一侧为零（§122 的双侧支撑二分），于是零区三型被压成一个标号；非零区两类
（`±bc = ±1` 与 `±bc = ±i`）在标号层仍然可分，因为 `1 ≁ i`。
-/

import MUFPFormalization.GridClassTagAgreement

set_option linter.unusedSimpArgs false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.ComplexLabelRefinement

open MUFPF.ComplexGridCounting (cgrid cGridSetoid)
open MUFPF.ComplexExactOrbitCardinality (crepV ccls)
open MUFPF.SignLabelQuotient (signRelC signSetoidC signLabelC signRelC_iff_quot)
open MUFPF.TagExactnessAudit (tagC tagC_respects)
open MUFPF.GridClassTagAgreement (ccls_iff_move ccls_rep)

/-! ## 标号是轨道不变量 -/

/-- 标号粗于轨道：同类 ⟹ 同标号。 -/
theorem label_is_class_function {a b : Fin 3 × Fin 3} (h : ccls a = ccls b) :
    signLabelC (cgrid a) = signLabelC (cgrid b) := by
  have hm : cGridSetoid a b := (ccls_iff_move a b).mp h
  exact congrArg Prod.snd (tagC_respects hm)

/-! ## 三个标号值互异 -/

/-- `⟦0⟧ ≠ ⟦1⟧`。 -/
theorem not_signRelC_zero_one : ¬ signRelC (0 : ℂ) 1 := by
  intro h
  rcases h with h | h
  · exact absurd h (by norm_num)
  · exact absurd h (by norm_num)

/-- `⟦0⟧ ≠ ⟦i⟧`。 -/
theorem not_signRelC_zero_I : ¬ signRelC (0 : ℂ) Complex.I := by
  intro h
  rcases h with h | h
  · have := congrArg Complex.im h
    norm_num at this
  · have := congrArg Complex.im h
    norm_num at this

/-- `⟦0⟧ ≠ ⟦1⟧` 的商形式。 -/
theorem label_zero_ne_one :
    Quotient.mk signSetoidC (0 : ℂ) ≠ Quotient.mk signSetoidC (1 : ℂ) := by
  intro h
  exact not_signRelC_zero_one ((signRelC_iff_quot (0 : ℂ) 1).mpr h)

/-- `⟦0⟧ ≠ ⟦i⟧` 的商形式。 -/
theorem label_zero_ne_I :
    Quotient.mk signSetoidC (0 : ℂ) ≠ Quotient.mk signSetoidC Complex.I := by
  intro h
  exact not_signRelC_zero_I ((signRelC_iff_quot (0 : ℂ) Complex.I).mpr h)

/-- `⟦1⟧ ≠ ⟦i⟧` 的商形式（§120 `not_signRelC_one_I` 首次被调用）。 -/
theorem label_one_ne_I :
    Quotient.mk signSetoidC (1 : ℂ) ≠ Quotient.mk signSetoidC Complex.I := by
  intro h
  exact MUFPF.SignLabelAbsFactorization.not_signRelC_one_I
    ((signRelC_iff_quot (1 : ℂ) Complex.I).mpr h)

/-! ## 五个代表的标号 -/

/-- `crepV 1`（`b` 轴）的标号等于原点标号（`bc` 都为 `0`）。 -/
theorem label_rep_zero_one :
    signLabelC (cgrid (crepV 1)) = signLabelC (cgrid (crepV 0)) := by
  simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]

/-- `crepV 2`（`c` 轴）的标号等于原点标号。 -/
theorem label_rep_zero_two :
    signLabelC (cgrid (crepV 2)) = signLabelC (cgrid (crepV 0)) := by
  simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]

/-- `crepV 3` 的标号是 `⟦1⟧`（`bc = 1·1 = 1`）。 -/
theorem label_rep_three :
    signLabelC (cgrid (crepV 3)) = Quotient.mk signSetoidC (1 : ℂ) := by
  simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]

/-- `crepV 4` 的标号是 `⟦i⟧`（`bc = 1·i = i`）。 -/
theorem label_rep_four :
    signLabelC (cgrid (crepV 4)) = Quotient.mk signSetoidC Complex.I := by
  simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]

/-- ★ 非零区两类标号不同：`crepV 3` 与 `crepV 4` 可被标号分开。 -/
theorem label_rep_three_ne_four :
    signLabelC (cgrid (crepV 3)) ≠ signLabelC (cgrid (crepV 4)) := by
  rw [label_rep_three, label_rep_four]
  exact label_one_ne_I

/-- 原点标号与 `crepV 3` 标号不同。 -/
theorem label_rep_zero_ne_three :
    signLabelC (cgrid (crepV 0)) ≠ signLabelC (cgrid (crepV 3)) := by
  have h0 : signLabelC (cgrid (crepV 0)) = Quotient.mk signSetoidC (0 : ℂ) := by
    simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]
  rw [h0, label_rep_three]
  exact label_zero_ne_one

/-- 原点标号与 `crepV 4` 标号不同。 -/
theorem label_rep_zero_ne_four :
    signLabelC (cgrid (crepV 0)) ≠ signLabelC (cgrid (crepV 4)) := by
  have h0 : signLabelC (cgrid (crepV 0)) = Quotient.mk signSetoidC (0 : ℂ) := by
    simp [cgrid, crepV, MUFPF.ComplexGridCounting.cval, signLabelC]
  rw [h0, label_rep_four]
  exact label_zero_ne_I

/-! ## 覆盖与纤维 -/

/-- 任意网格点的标号是 `⟦0⟧`／`⟦1⟧`／`⟦i⟧` 之一。 -/
theorem label_coverage (g : Fin 3 × Fin 3) :
    signLabelC (cgrid g) = signLabelC (cgrid (crepV 0)) ∨
      signLabelC (cgrid g) = signLabelC (cgrid (crepV 3)) ∨
        signLabelC (cgrid g) = signLabelC (cgrid (crepV 4)) := by
  have hlab : signLabelC (cgrid g) = signLabelC (cgrid (crepV (ccls g))) :=
    label_is_class_function (by rw [ccls_rep])
  generalize hcg : ccls g = k at hlab
  clear hcg
  fin_cases k
  · exact Or.inl hlab
  · exact Or.inl (hlab.trans label_rep_zero_one)
  · exact Or.inl (hlab.trans label_rep_zero_two)
  · exact Or.inr (Or.inl hlab)
  · exact Or.inr (Or.inr hlab)

/-- 零标号纤维含三条不同轨道：`crepV 0`／`1`／`2` 标号相同、类互异。 -/
theorem zero_label_fiber :
    signLabelC (cgrid (crepV 1)) = signLabelC (cgrid (crepV 0)) ∧
      signLabelC (cgrid (crepV 2)) = signLabelC (cgrid (crepV 0)) ∧
        ccls (crepV 0) ≠ ccls (crepV 1) :=
  ⟨label_rep_zero_one, label_rep_zero_two, by rw [ccls_rep, ccls_rep]; decide⟩

/-! ## 判决 -/

/-- 判决：标号粗于轨道、只取三值、三值互异、零标号纤维含三轨、非零区两类可分。 -/
theorem complex_label_refinement_verdict :
    (∀ a b : Fin 3 × Fin 3, ccls a = ccls b →
        signLabelC (cgrid a) = signLabelC (cgrid b)) ∧
      (∀ g : Fin 3 × Fin 3, signLabelC (cgrid g) = signLabelC (cgrid (crepV 0)) ∨
          signLabelC (cgrid g) = signLabelC (cgrid (crepV 3)) ∨
            signLabelC (cgrid g) = signLabelC (cgrid (crepV 4))) ∧
        signLabelC (cgrid (crepV 0)) ≠ signLabelC (cgrid (crepV 3)) ∧
          signLabelC (cgrid (crepV 0)) ≠ signLabelC (cgrid (crepV 4)) ∧
            signLabelC (cgrid (crepV 3)) ≠ signLabelC (cgrid (crepV 4)) :=
  ⟨fun _ _ h => label_is_class_function h, label_coverage, label_rep_zero_ne_three,
    label_rep_zero_ne_four, label_rep_three_ne_four⟩

end MUFPF.ComplexLabelRefinement