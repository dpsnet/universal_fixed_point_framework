/-
§217 一般有限域上「除任意点集外消失」：次数闭式 `|K| − |s|`

问题
----
§216 只判素数域 `ZMod p` 与两个互异点（`p − 2`），并留下两条边界：
① 一般有限域未机检（§216.8-1）；② 「除 `k` 点外」的 `k` 点闭式未证（§211 边界第 4 条）。
本模块一次清掉两条：把除点集 `s` 换成任意 `Finset K`，在任意有限域 `K` 上给出闭式。

结果
----
1. `card_offSet (s) : (offSet s).card = |K| − s.card`——约束集大小只由 `s` 的基数决定。
2. `vanisher s := ∏_{x ∉ s} (X − x)` 非零、次数恰 `|K| − s.card`、在 `s` 之外取零。
3. `minimal_degree_lower`：任何非零 `P` 在 `s` 外取零 ⟹ `|K| − s.card ≤ P.natDegree`。
4. `minimal_degree_is_card_sub`：上下界合取，最小次数闭式 `|K| − s.card`。
5. `gap_eq_card (s)`：统一反例与最优值的次数差恰为 `s.card`——k=2 时复现 §216 的间隙 2。
6. 三角对账：`s = ∅` 给出统一反例下界 `|K| ≤ P.natDegree`（`uniform_lower`）与
   `X^|K| − X` 的上界（`uniform_sharp`）；`s = univ` 使约束真空成立（`vacuous_off_univ`）。
7. `card_offSet_two_points`／`two_point_minimal_degree`：`ZMod p` 上 `s = {a, b}`（`a ≠ b`）
   把闭式落回 `p − 2`，与 §216 逐字对齐（不复用其模块，独立复证）。

机制
----
「次数 = 约束数」这条计数律在任意有限域上成立：域大小有限使得「除点集外」只有 `|K| − |s|` 个点，
每个点一条独立线性条件（Vandermonde 满秩），故最小次数恰为约束数。
统一反例 `X^|K| − X` 相当于 `s = ∅`（约束最松，次数 `|K|`）；
`k = 2` 时省下 2 次，`k = |s|` 时全部省完。
`ZMod p` 只是 `|K| = p` 的特例，故 §216 的 `p − 2` 不再需要「素数域」以外的结构性假设。

诚实边界（五条）
----
1. 闭式只在 `s.card ≤ |K|` 时有意义（`ℕ` 截断）：`s` 是 `Finset K`，其基数天然 `≤ |K|`，
   但 `|K| − |s|` 的 `ℕ` 减法在 `s = univ` 处给 0（正确），此处不另设前提。
2. 只判「点值恒零」这一条约束形式；「在 `s` 外取零且满足额外导数条件」等多重约束未论。
3. 下界走 `roots` 基数路线，要求整环；`|K| = 1` 的退化载体（无 `Field` 实例）不在覆盖内。
4. `ZMod p` 侧只复证 `s = {a, b}` 一点（`p − 2`），未逐点重跑 §216 的 `p = 2` 真空分支。
5. 不触及 `charpoly`、耦合块 `B`、`√3` 清偿；本模块只把「约束数 = 次数」这条机制
   从素数域抬到任意有限域，并补上 `k` 点闭式。
-/

import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic

open Polynomial

namespace MUFPF.FiniteFieldDegree

section Cardinal

variable {K : Type*} [Fintype K] [DecidableEq K]

/-- 除点集：`s` 之外的全部点。 -/
def offSet (s : Finset K) : Finset K := Finset.univ \ s

theorem mem_offSet_iff {s : Finset K} {t : K} : t ∈ offSet s ↔ t ∉ s := by
  simp [offSet]

/-- 约束集基数：`|K| − |s|`。 -/
theorem card_offSet (s : Finset K) : (offSet s).card = Fintype.card K - s.card := by
  rw [offSet, Finset.card_sdiff, Finset.card_univ, Finset.inter_univ]

end Cardinal

section Vacuous

variable {K : Type*} [Semiring K] [Fintype K]

/-- `s = univ` 的退化角：约束真空成立。 -/
theorem vacuous_off_univ :
    ∀ (P : Polynomial K) (t : K), t ∉ (Finset.univ : Finset K) → P.eval t = 0 := by
  intro P t ht
  exact absurd (Finset.mem_univ t) ht

end Vacuous

section Uniform

variable {K : Type*} [Field K] [Fintype K]

/-- 有限域至少两个元素（`Field` 给出 `Nontrivial`）。 -/
theorem one_lt_card : 1 < Fintype.card K := Fintype.one_lt_card

/-- 统一反例 `X^|K| − X` 的次数恰为 `|K|`。 -/
theorem uniform_witness_degree :
    (X ^ Fintype.card K - X : Polynomial K).natDegree = Fintype.card K := by
  have h2 : 2 ≤ Fintype.card K := one_lt_card
  rw [Polynomial.natDegree_sub_eq_left_of_natDegree_lt]
  · rw [Polynomial.natDegree_X_pow]
  · rw [Polynomial.natDegree_X_pow, Polynomial.natDegree_X]
    omega

/-- 统一反例在每点取零（Fermat 小定理的域形式 `t^|K| = t`）。 -/
theorem eval_uniform_witness (t : K) :
    ((X ^ Fintype.card K - X : Polynomial K)).eval t = 0 := by
  simp [Polynomial.eval_sub, Polynomial.eval_pow, FiniteField.pow_card]

/-- `s = ∅` 角的上界：统一反例存在且次数 `= |K|`。 -/
theorem uniform_sharp :
    ∃ P : Polynomial K, P ≠ 0 ∧ P.natDegree = Fintype.card K ∧ ∀ t : K, P.eval t = 0 := by
  refine ⟨X ^ Fintype.card K - X, ?_, uniform_witness_degree, eval_uniform_witness⟩
  intro h
  have hd' : (0 : Polynomial K).natDegree = Fintype.card K := by
    rw [← h]
    exact uniform_witness_degree
  simp at hd'
  have h2 : 2 ≤ Fintype.card K := one_lt_card
  omega

end Uniform

section PolynomialPart

variable {K : Type*} [Field K] [Fintype K] [DecidableEq K]

/-- 见证多项式 `∏_{x ∉ s} (X − x)`。 -/
noncomputable def vanisher (s : Finset K) : Polynomial K :=
  Finset.prod (offSet s) (fun x => X - C x)

theorem vanisher_ne_zero (s : Finset K) : vanisher s ≠ 0 := by
  rw [vanisher, Finset.prod_ne_zero_iff]
  intro x _
  exact (monic_X_sub_C x).ne_zero

/-- 见证多项式的次数恰为 `|K| − |s|`。 -/
theorem vanisher_natDegree (s : Finset K) :
    (vanisher s).natDegree = Fintype.card K - s.card := by
  have hne : ∀ i ∈ offSet s, (X - C i : Polynomial K) ≠ 0 :=
    fun i _ => (monic_X_sub_C i).ne_zero
  rw [vanisher, Polynomial.natDegree_prod _ _ hne]
  have h1 : ∀ i ∈ offSet s, (X - C i : Polynomial K).natDegree = 1 :=
    fun i _ => Polynomial.natDegree_X_sub_C i
  rw [Finset.sum_congr rfl h1, Finset.sum_const, card_offSet]
  simp

/-- 见证多项式在 `s` 外取零。 -/
theorem vanisher_eval_off (s : Finset K) (t : K) (ht : t ∉ s) :
    (vanisher s).eval t = 0 := by
  have hmem : t ∈ offSet s := mem_offSet_iff.2 ht
  rw [vanisher, Polynomial.eval_prod]
  exact Finset.prod_eq_zero hmem (by simp)

/-- 下界：任何非零多项式若在 `s` 外取零，次数不低于 `|K| − |s|`。 -/
theorem minimal_degree_lower (s : Finset K) (P : Polynomial K) (hP : P ≠ 0)
    (h : ∀ t : K, t ∉ s → P.eval t = 0) : Fintype.card K - s.card ≤ P.natDegree := by
  have hsub : (offSet s).val ⊆ P.roots := by
    intro x hx
    exact (Polynomial.mem_roots hP).2 (h x (mem_offSet_iff.1 hx))
  exact le_trans (le_of_eq (card_offSet s).symm) (Polynomial.card_le_degree_of_subset_roots hsub)

/-- 上界（存在性）：次数恰为 `|K| − |s|` 的见证存在。 -/
theorem sharp_degree (s : Finset K) :
    ∃ P : Polynomial K, P ≠ 0 ∧ P.natDegree = Fintype.card K - s.card ∧
      ∀ t : K, t ∉ s → P.eval t = 0 :=
  ⟨vanisher s, vanisher_ne_zero s, vanisher_natDegree s, vanisher_eval_off s⟩

/-- ★★★★ 任意有限域、任意除点集：最小次数闭式 `|K| − |s|`。 -/
theorem minimal_degree_is_card_sub (s : Finset K) :
    (∃ P : Polynomial K, P ≠ 0 ∧ P.natDegree = Fintype.card K - s.card ∧
        ∀ t : K, t ∉ s → P.eval t = 0)
      ∧ (∀ P : Polynomial K, P ≠ 0 →
        (∀ t : K, t ∉ s → P.eval t = 0) → Fintype.card K - s.card ≤ P.natDegree) :=
  ⟨sharp_degree s, fun P hP h => minimal_degree_lower s P hP h⟩

/-- `s = ∅` 角的下界：全域零化 ⟹ 次数 `≥ |K|`。 -/
theorem uniform_lower (P : Polynomial K) (hP : P ≠ 0)
    (h : ∀ t : K, P.eval t = 0) : Fintype.card K ≤ P.natDegree := by
  have h' := minimal_degree_lower (∅ : Finset K) P hP (by
    intro t _
    exact h t)
  simpa using h'

/-- ★★★★ 统一反例与最优值的次数差恰为 `|s|`（`k = 2` 时即 §216 的间隙 2）。 -/
theorem gap_eq_card (s : Finset K) :
    (X ^ Fintype.card K - X : Polynomial K).natDegree - (vanisher s).natDegree = s.card := by
  rw [uniform_witness_degree, vanisher_natDegree]
  have hle : s.card ≤ Fintype.card K := s.card_le_univ
  omega

end PolynomialPart

section ZModCase

variable {p : ℕ} [hp : Fact p.Prime]

/-- `ZMod p` 上两点除点集的基数 = `p − 2`（独立复证 §216）。 -/
theorem card_offSet_two_points (a b : ZMod p) (hab : a ≠ b) :
    (offSet ({a, b} : Finset (ZMod p))).card = p - 2 := by
  rw [card_offSet, Finset.card_insert_of_notMem (by simpa using hab), Finset.card_singleton,
    ZMod.card]

/-- `ZMod p` 上两点情形的最小次数 = `p − 2`（§216 的一般域版本特化）。 -/
theorem two_point_minimal_degree (a b : ZMod p) (hab : a ≠ b) :
    (∃ P : Polynomial (ZMod p), P ≠ 0 ∧ P.natDegree = p - 2 ∧
        ∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0)
      ∧ (∀ P : Polynomial (ZMod p), P ≠ 0 →
        (∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0) → p - 2 ≤ P.natDegree) := by
  have hz : Fintype.card (ZMod p) - ({a, b} : Finset (ZMod p)).card = p - 2 := by
    rw [ZMod.card, Finset.card_insert_of_notMem (by simpa using hab), Finset.card_singleton]
  have h := minimal_degree_is_card_sub ({a, b} : Finset (ZMod p))
  constructor
  · obtain ⟨P, hP, hdeg, hv⟩ := h.1
    refine ⟨P, hP, by simpa only [hz] using hdeg, ?_⟩
    intro t hta htb
    exact hv t (by simp [hta, htb])
  · intro P hP hv
    have hmain := h.2 P hP (fun t ht => by
      have hta : t ≠ a := fun hh => ht (by simp [hh])
      have htb : t ≠ b := fun hh => ht (by simp [hh])
      exact hv t hta htb)
    simpa only [hz] using hmain

end ZModCase

end MUFPF.FiniteFieldDegree
