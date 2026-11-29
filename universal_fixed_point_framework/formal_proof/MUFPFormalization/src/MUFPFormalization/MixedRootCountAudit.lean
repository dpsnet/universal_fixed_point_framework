/-
  §68 根数上界：四次多项式的计数引理把「存在」收紧为「穷尽」（第 119 批）

## 问题

§67 用介值定理机检了「弱耦合 ⟹ 四个互不相同的实根」，但明确登记（§67.7-1）：
「四区间各一根 ⟹ 恰一根」只由次数上界**口头挤压**，Lean 里没有登记。
§66 与 §67 又都只在「根数」这一层做文章（`q` 的三/五段分期），从未证明
「四次之根就是这四根，没有第五根」。

本批把四次的**多项式身份**引入本库：`mixedChar` 是 `t` 的度 4 多项式，
故零点集合的基数 ≤ 4；再与 §67 的四点集合比对，得到「穷尽」。

## 结果

1. `mixedPoly`：`X^4 − C(4+h)·X^3 + C(5+3h)·X^2 − C(2+2h)·X + C((bc)²)`，
   `mixedPoly_eval`：`eval t = mixedChar t b c`（`ring` 一次收口）。
2. `mixedPoly_natDegree`：`natDegree = 4`（`compute_degree!` 直接成功）。
3. `mixedPoly_ne_zero`、`roots_card_le_four`：`roots.card ≤ 4`（`Polynomial.card_roots'`）。
4. `roots_toFinset_card_le_four`：去重后 `≤ 4`（`Multiset.toFinset_card_le`）。
5. `mem_roots_toFinset_iff`：`t ∈ roots.toFinset ⟺ mixedChar t b c = 0`。
6. `four_card`：四点互不相同时 `card {x1,x2,x3,x4} = 4`。
7. `mixed_roots_exhaustive`：若 `x1..x4` 是四个互异零点，则**任何**零点必等于其中之一。
8. `mixed_four_roots_exactly`：`0 < q < 3/16 − 3h/8` ⟹ 存在四个零点 `x1 < x2 < x3 < x4`
   且一切零点都在其中（存在性取 §67，穷尽性取本批）。
9. `mixed_root_count_verdict`：判决合取。

## 判决

次数上界把 §67 的「至少有四根」补成「恰好四根」：四区间各一根、无第五根、
全谱实且单重（四点互异）。这条不是新的代数事实，而是**把多项式的计数资源
接进载体谱的论证链**——此前库内所有「四根」结论都是逐点代入读数，
没有一次用到「度 4 ⟹ 至多 4 根」。

## 诚实边界

1. 只证「至多 4 个零点」，不证「重数求和 = 4」；重数结构（是否有重根）未机检。
2. `q₂ < q < q₁` 的二根档仍未机检（需极小点定位，§66.7-1 / §67.7-2 的共同剩余）。
3. `mixedPoly` 的系数取自 §61 的展开式，与 `mixedChar` 的等式是本批唯一的桥；
   若 §61 展开式改动，此桥须同步。
-/

import MUFPFormalization.MixedRootExistenceAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.MixedRootCountAudit

open Polynomial
open MUFPF.MixedSymmetryAudit (mixedBase mixedChar)
open MUFPF.GNBridgeAudit (dlmin dlmin_pos)
open MUFPF.MixedRootExistenceAudit (fourRootsPattern mixed_four_distinct_real)

/-- 混型四次的**多项式身份**：`t^4 − (4+h)t^3 + (5+3h)t^2 − (2+2h)t + (bc)^2`。 -/
noncomputable def mixedPoly (b c : ℝ) : Polynomial ℝ :=
  X ^ 4 - C (4 + dlmin) * X ^ 3 + C (5 + 3 * dlmin) * X ^ 2
    - C (2 + 2 * dlmin) * X + C ((b * c) ^ 2)

/-- ★ 多项式与特征式在每一点相等（本批唯一的桥）。 -/
theorem mixedPoly_eval (t b c : ℝ) : (mixedPoly b c).eval t = mixedChar t b c := by
  simp [mixedPoly, mixedChar, mixedBase]
  ring

/-- ★ 次数为 4。 -/
theorem mixedPoly_natDegree (b c : ℝ) : (mixedPoly b c).natDegree = 4 := by
  unfold mixedPoly
  compute_degree!

/-- 多项式非零（首项系数为 1）。 -/
theorem mixedPoly_ne_zero (b c : ℝ) : (mixedPoly b c) ≠ 0 := by
  intro h
  have hd := mixedPoly_natDegree b c
  rw [h] at hd
  simp at hd

/-- ★ **计数引理**：带重数的根数 `≤ 4`。 -/
theorem roots_card_le_four (b c : ℝ) : (mixedPoly b c).roots.card ≤ 4 := by
  have hdeg := mixedPoly_natDegree b c
  calc (mixedPoly b c).roots.card ≤ (mixedPoly b c).natDegree := Polynomial.card_roots' _
    _ = 4 := hdeg

/-- ★ **去重后根数 `≤ 4`**：零点集合的基数上界。 -/
theorem roots_toFinset_card_le_four (b c : ℝ) :
    (mixedPoly b c).roots.toFinset.card ≤ 4 := by
  calc (mixedPoly b c).roots.toFinset.card ≤ (mixedPoly b c).roots.card :=
        Multiset.toFinset_card_le _
    _ ≤ 4 := roots_card_le_four b c

/-- ★ 零点集合的成员判定：`t ∈ roots.toFinset ⟺ mixedChar t b c = 0`。 -/
theorem mem_roots_toFinset_iff (x b c : ℝ) :
    x ∈ (mixedPoly b c).roots.toFinset ↔ mixedChar x b c = 0 := by
  rw [Multiset.mem_toFinset]
  rw [Polynomial.mem_roots (mixedPoly_ne_zero b c)]
  simp only [Polynomial.IsRoot]
  rw [mixedPoly_eval]

/-- 四点两两不同时基数为 4。 -/
theorem four_card (x1 x2 x3 x4 : ℝ) (h12 : x1 ≠ x2) (h13 : x1 ≠ x3) (h14 : x1 ≠ x4)
    (h23 : x2 ≠ x3) (h24 : x2 ≠ x4) (h34 : x3 ≠ x4) :
    ({x1, x2, x3, x4} : Finset ℝ).card = 4 := by
  rw [Finset.card_insert_of_notMem (by simp [h12, h13, h14]),
      Finset.card_insert_of_notMem (by simp [h23, h24]),
      Finset.card_insert_of_notMem (by simp [h34]),
      Finset.card_singleton]

/-- ★★ **穷尽性**：四个互异零点之外的任何零点都不存在。 -/
theorem mixed_roots_exhaustive (b c x1 x2 x3 x4 : ℝ) (h12 : x1 ≠ x2) (h13 : x1 ≠ x3)
    (h14 : x1 ≠ x4) (h23 : x2 ≠ x3) (h24 : x2 ≠ x4) (h34 : x3 ≠ x4)
    (hz1 : mixedChar x1 b c = 0) (hz2 : mixedChar x2 b c = 0)
    (hz3 : mixedChar x3 b c = 0) (hz4 : mixedChar x4 b c = 0) :
    ∀ t, mixedChar t b c = 0 → t = x1 ∨ t = x2 ∨ t = x3 ∨ t = x4 := by
  have hsub : ({x1, x2, x3, x4} : Finset ℝ) ⊆ (mixedPoly b c).roots.toFinset := by
    intro x hx
    simp only [Finset.mem_insert, Finset.mem_singleton] at hx
    rw [mem_roots_toFinset_iff]
    rcases hx with h | h | h | h
    · rw [h]; exact hz1
    · rw [h]; exact hz2
    · rw [h]; exact hz3
    · rw [h]; exact hz4
  have hcard4 := four_card x1 x2 x3 x4 h12 h13 h14 h23 h24 h34
  have heq : ({x1, x2, x3, x4} : Finset ℝ) = (mixedPoly b c).roots.toFinset :=
    Finset.eq_of_subset_of_card_le hsub (by rw [hcard4]; exact roots_toFinset_card_le_four b c)
  intro t ht
  rw [← mem_roots_toFinset_iff] at ht
  rw [← heq] at ht
  simp only [Finset.mem_insert, Finset.mem_singleton] at ht
  exact ht

/-- ★★ **§68 主定理**：弱耦合 ⟹ 四根存在且穷尽（存在取 §67，穷尽取本批）。 -/
theorem mixed_four_roots_exactly (b c : ℝ) (hq : 0 < (b * c) ^ 2)
    (hs : (b * c) ^ 2 < 3 / 16 - 3 * dlmin / 8) :
    ∃ x1 x2 x3 x4 : ℝ, x1 < x2 ∧ x2 < x3 ∧ x3 < x4 ∧
      mixedChar x1 b c = 0 ∧ mixedChar x2 b c = 0 ∧
      mixedChar x3 b c = 0 ∧ mixedChar x4 b c = 0 ∧
      ∀ t, mixedChar t b c = 0 → t = x1 ∨ t = x2 ∨ t = x3 ∨ t = x4 := by
  obtain ⟨x1, x2, x3, x4, -, -, -, -, hlt1, hlt2, hlt3, hf1, hf2, hf3, hf4⟩ :=
    mixed_four_distinct_real b c hq hs
  have h12 : x1 ≠ x2 := by linarith
  have h13 : x1 ≠ x3 := by linarith
  have h14 : x1 ≠ x4 := by linarith
  have h23 : x2 ≠ x3 := by linarith
  have h24 : x2 ≠ x4 := by linarith
  have h34 : x3 ≠ x4 := by linarith
  refine ⟨x1, x2, x3, x4, hlt1, hlt2, hlt3, hf1, hf2, hf3, hf4, ?_⟩
  exact mixed_roots_exhaustive b c x1 x2 x3 x4 h12 h13 h14 h23 h24 h34 hf1 hf2 hf3 hf4

/-- ★★ **§68 判决**：度上界（`natDegree = 4`、`roots.card ≤ 4`）＋穷尽性。 -/
theorem mixed_root_count_verdict (b c : ℝ) :
    (mixedPoly b c).natDegree = 4 ∧ (mixedPoly b c).roots.toFinset.card ≤ 4 ∧
      (∀ t, (mixedPoly b c).eval t = mixedChar t b c) ∧
      (∀ t, t ∈ (mixedPoly b c).roots.toFinset ↔ mixedChar t b c = 0) :=
  ⟨mixedPoly_natDegree b c, roots_toFinset_card_le_four b c,
    fun t => mixedPoly_eval t b c, fun t => mem_roots_toFinset_iff t b c⟩

end MUFPF.MixedRootCountAudit
