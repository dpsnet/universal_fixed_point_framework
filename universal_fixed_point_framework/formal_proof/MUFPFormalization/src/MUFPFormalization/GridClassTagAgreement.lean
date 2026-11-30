/-
# §125 复网格上索引类函数与结构标签的一致性（第 176 批）

`ComplexExactOrbitCardinality`（§124）的 `ccls : Fin 3 × Fin 3 → Fin 5` 是**纯下标**分类器
（只看 `g.1.val`／`g.2.val`，第三分支甚至用「下标相等」代替 `±bc` 类属）。本模块把这个分类器
接回 §116／§117 的结构标签 `tagC = (suppC, signLabelC)`，证明两者在复网格上给出**同一划分**，
从而把「9 点 5 轨」的计数与「支撑 ⊕ 符号」的判据在复侧并成同一件事。

## 主结论
- `ccls_iff_move`：`ccls a = ccls b ↔ cGridSetoid a b`（分类器就是轨道关系，双向）；
- `ccls_rep`：`ccls (crepV k) = k`（代表表与分类器互逆，由 §124 `rep_class_injective` 取）；
- `ccls_iff_supp_prod`：类相等 ⟺ 支撑相等且 `bc` 至多差号（**去存在量词**的判据）；
- `ccls_iff_tag`／`ccls_iff_tagC`：类相等 ⟺ `cgridTag`／`tagC` 相等（标签完整性）；
- `cgridTag_card`：`(suppC, ±bc)` 的像基数 = 5（由 `cgrid_card` 与 `exact_cgrid_card` 合成，不走内核 `decide`）；
- `label_insufficient`：`(1,0)` 与 `(0,1)` 的 `±bc` 标签相同（都为 `⟦0⟧`）而轨道不同 —— 单靠符号不够，必须配支撑。

判决：§124 的下标分类器在复网格上是**(supp, ±bc) 的可计算代理**，其「下标相等」写法只是本网格的
书写偶然（§124.7-2 已预警 25 点网格必失效）；把判据换成 `ccls_iff_supp_prod` 后即可脱离下标，
25 点网格只需给出 `(supp, ±bc)` 的显式分类表。
-/

import MUFPFormalization.ComplexExactOrbitCardinality

set_option linter.unusedSimpArgs false
set_option linter.unusedSectionVars false
set_option linter.unusedVariables false
set_option linter.unnecessarySimpa false

namespace MUFPF.GridClassTagAgreement

open MUFPF.ComplexGridCounting (cgrid cGridSetoid cgridTag cgridTag_complete cgrid_card)
open MUFPF.ComplexExactOrbitCardinality
  (crepV ccls ccls_spec ccls_eq_of_move rep_class_injective exact_cgrid_card)
open MUFPF.ZeroTypeCountingAudit (suppC)
open MUFPF.SupportOrbitInvariantAudit (suppC_move)
open MUFPF.SignBranchClosure (cmove_iff_prod_supp)
open MUFPF.SignLabelQuotient (signLabelC)
open MUFPF.TagExactnessAudit (tagC)

/-! ## 分类器 = 轨道关系 -/

/-- ★★ 复网格上「类相同」与「同轨」等价：分类器是轨道关系的完整替代。 -/
theorem ccls_iff_move (a b : Fin 3 × Fin 3) : ccls a = ccls b ↔ cGridSetoid a b := by
  constructor
  · intro h
    have h1 : cGridSetoid (crepV (ccls a)) a := ccls_spec a
    have h2 : cGridSetoid (crepV (ccls b)) b := ccls_spec b
    have h3 : crepV (ccls a) = crepV (ccls b) := by rw [h]
    exact cGridSetoid.trans (cGridSetoid.symm h1) (h3 ▸ h2)
  · intro h
    exact ccls_eq_of_move h

/-- 代表表是分类器的右逆：`ccls (crepV k) = k`。 -/
theorem ccls_rep (k : Fin 5) : ccls (crepV k) = k := by
  have h : cGridSetoid (crepV (ccls (crepV k))) (crepV k) := ccls_spec (crepV k)
  exact rep_class_injective (Quotient.sound h)

/-! ## 去存在量词的判据 -/

/-- ★★ 复网格上的结构判据：类相等 ⟺ 支撑相等且 `b'c' = bc` 或 `b'c' = -(bc)`。 -/
theorem ccls_iff_supp_prod (a b : Fin 3 × Fin 3) :
    ccls a = ccls b ↔
      (suppC (cgrid a) = suppC (cgrid b) ∧
        ((cgrid b).1 * (cgrid b).2 = (cgrid a).1 * (cgrid a).2 ∨
          (cgrid b).1 * (cgrid b).2 = -((cgrid a).1 * (cgrid a).2))) := by
  rw [ccls_iff_move]
  constructor
  · intro h
    exact ⟨suppC_move h, (cmove_iff_prod_supp (suppC_move h)).mp h⟩
  · intro ⟨hs, hp⟩
    exact (cmove_iff_prod_supp hs).mpr hp

/-! ## 标签完整性 -/

/-- ★★ 类相等 ⟺ `cgridTag` 相等（§121 的标签是完全不变量）。 -/
theorem ccls_iff_tag (a b : Fin 3 × Fin 3) : ccls a = ccls b ↔ cgridTag a = cgridTag b := by
  rw [ccls_iff_move]
  exact cgridTag_complete a b

/-- ★★ 类相等 ⟺ `tagC` 拉回相等（标签写回 `ℂ × ℂ` 层）。 -/
theorem ccls_iff_tagC (a b : Fin 3 × Fin 3) :
    ccls a = ccls b ↔ tagC (cgrid a) = tagC (cgrid b) := by
  rw [ccls_iff_tag]
  rfl

/-- ★★ `(suppC, ±bc)` 标签在复网格上的像基数 = 5（两条已证定理合成，不走内核 `decide`）。 -/
theorem cgridTag_card : (Finset.univ.image cgridTag).card = 5 := by
  rw [← cgrid_card]
  exact exact_cgrid_card

/-! ## 单靠符号不足 -/

/-- ★ 反例：`(1,0)` 与 `(0,1)` 的 `±bc` 标签相同（都为 `⟦0⟧`），轨道却不同 —— 支撑不可省。 -/
theorem label_insufficient :
    signLabelC (cgrid ((1, 0) : Fin 3 × Fin 3)) = signLabelC (cgrid ((0, 1) : Fin 3 × Fin 3)) ∧
      ccls ((1, 0) : Fin 3 × Fin 3) ≠ ccls ((0, 1) : Fin 3 × Fin 3) := by
  constructor
  · simp [cgrid, MUFPF.ComplexGridCounting.cval, signLabelC]
  · decide

/-! ## 判决 -/

/-- 五合取判决：分类器↔轨道、分类器↔标签、标签像基数、代表互逆、符号不足反例。 -/
theorem grid_class_tag_verdict :
    (∀ a b : Fin 3 × Fin 3, ccls a = ccls b ↔ cGridSetoid a b) ∧
      (∀ a b : Fin 3 × Fin 3, ccls a = ccls b ↔ cgridTag a = cgridTag b) ∧
        (Finset.univ.image cgridTag).card = 5 ∧
          (∀ k : Fin 5, ccls (crepV k) = k) ∧
            (signLabelC (cgrid ((1, 0) : Fin 3 × Fin 3)) =
                signLabelC (cgrid ((0, 1) : Fin 3 × Fin 3)) ∧
              ccls ((1, 0) : Fin 3 × Fin 3) ≠ ccls ((0, 1) : Fin 3 × Fin 3)) :=
  ⟨ccls_iff_move, ccls_iff_tag, cgridTag_card, ccls_rep, label_insufficient⟩

end MUFPF.GridClassTagAgreement