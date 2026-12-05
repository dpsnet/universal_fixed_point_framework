/-
§216 除两点外消失：最小次数闭式 `p − 2`

问题
----
§211 边界第 3 条登记：一般有限域只给统一反例 `X^|K| − X`（次数 `= |K|`），
「最小次数反例」无闭式。本模块在素数域 `ZMod p` 上把该开口判到底：
在「除两点 `a ≠ b` 外处处取零」这一约束下，非零多项式的最小次数是多少？

结果
----
1. `card_offSet`：除点集基数 `= p − 2`（`a ≠ b`）；`card_offSet_le`：即便 `a = b` 仍成立为下界。
2. `vanisher`：`Finset.prod (offSet a b) (fun x => X − C x)` 非零、次数恰 `p − 2`、在除点集上取零。
3. `minimal_degree_lower`：任何非零 `P` 在除点集上取零 ⟹ `p − 2 ≤ P.natDegree`。
4. `minimal_degree_is_p_minus_two`：上下界合取，最小次数恰为 `p − 2`（闭式，独立于 `|K|` 型上界）。
5. `uniform_witness_degree`：旧统一反例 `X^p − X` 的次数为 `p`，与闭式的间隙恒为 2。
6. `finite_vs_infinite_degree`：同一约束在 `ZMod p` 上有次数 `p − 2` 的见证，
   在 `ℝ` 上无任何非零见证（`real_no_finite_witness`，接 §215 的一般根引理）。
7. `p = 2` 退化：除点集为空（`offSet_zmod_two_empty`），约束真空成立（`vacuous_vanishing_two`），
   与闭式 `2 − 2 = 0` 自洽。

机制
----
有限域「点数 = 域大小」把「除两点外」压成一个恰 `p − 2` 元的约束集；
每个点给一条独立的线性条件，故最小次数 = 约束集基数。
无限域上约束集无限，唯一满足者只有零多项式。
§211 的统一反例用「全域零化」换到次数 `p`，比最优多出 2 次——这 2 次正是被排除的那两个点。

诚实边界（五条）
----
1. 只做素数域 `ZMod p`（`[Fact p.Prime]`）；一般有限域 `K`（`|K| = p^f`）未机检。
   预期闭式为 `|K| − 2`，但本证明用到「元素即 `Fin p` 剩余类」的可判定性，不能直接搬运。
2. 「除两点外」固定为两个不同点；`k` 点的一般闭式 `|K| − k` 未证（§211 边界第 4 条仍在）。
3. `minimal_degree_lower` 走 `roots` 基数路线，要求 `[IsDomain]`；零环等退化载体不在覆盖内（见 §213）。
4. `p = 2` 只判约束集为空与约束真空成立，未主张此时「最小次数」概念仍有区分力。
5. 不触及 `charpoly`、耦合块 `B` 与 `√3` 清偿；本模块只清 §211 的「最小次数闭式」这一条。
-/

import Mathlib.Data.ZMod.Basic
import Mathlib.Algebra.Polynomial.Roots
import Mathlib.Tactic
import MUFPFormalization.ProdLiftAudit

open Polynomial

namespace MUFPF.ZeroSetDegree

variable {p : ℕ} [hp : Fact p.Prime]

/-- 除 `a`、`b` 外的全部点。 -/
def offSet (a b : ZMod p) : Finset (ZMod p) := (Finset.univ.erase a).erase b

theorem mem_offSet_iff {a b t : ZMod p} : t ∈ offSet a b ↔ t ≠ a ∧ t ≠ b := by
  simp [offSet, Finset.mem_erase, and_comm]

/-- 除点集的基数：两点互异时恰为 `p − 2`。 -/
theorem card_offSet (a b : ZMod p) (hab : a ≠ b) : (offSet a b).card = p - 2 := by
  have hp2 : 2 ≤ p := (Fact.out : p.Prime).two_le
  have h1 : a ∈ (Finset.univ : Finset (ZMod p)) := Finset.mem_univ a
  have h2 : b ∈ (Finset.univ.erase a : Finset (ZMod p)) := by
    rw [Finset.mem_erase]
    exact ⟨hab.symm, Finset.mem_univ b⟩
  rw [offSet, Finset.card_erase_of_mem h2, Finset.card_erase_of_mem h1, Finset.card_univ,
    ZMod.card]
  omega

/-- 退化情形（`a = b`）下仍成立的下界。 -/
theorem card_offSet_le (a b : ZMod p) : p - 2 ≤ (offSet a b).card := by
  have hp2 : 2 ≤ p := (Fact.out : p.Prime).two_le
  by_cases hab : a = b
  · subst hab
    have hEq : offSet a a = Finset.univ.erase a := by simp [offSet]
    rw [hEq, Finset.card_erase_of_mem (Finset.mem_univ a), Finset.card_univ, ZMod.card]
    omega
  · rw [card_offSet a b hab]

/-- 见证多项式 `∏_{x ∉ {a,b}} (X − x)`。 -/
noncomputable def vanisher (a b : ZMod p) : Polynomial (ZMod p) :=
  Finset.prod (offSet a b) (fun x => X - C x)

theorem vanisher_ne_zero (a b : ZMod p) : vanisher a b ≠ 0 := by
  rw [vanisher, Finset.prod_ne_zero_iff]
  intro x _
  exact (monic_X_sub_C x).ne_zero

/-- 见证多项式的次数恰为 `p − 2`。 -/
theorem vanisher_natDegree (a b : ZMod p) (hab : a ≠ b) :
    (vanisher a b).natDegree = p - 2 := by
  have hne : ∀ i ∈ offSet a b, (X - C i : Polynomial (ZMod p)) ≠ 0 :=
    fun i _ => (monic_X_sub_C i).ne_zero
  rw [vanisher, Polynomial.natDegree_prod _ _ hne]
  have h1 : ∀ i ∈ offSet a b, (X - C i : Polynomial (ZMod p)).natDegree = 1 :=
    fun i _ => Polynomial.natDegree_X_sub_C i
  rw [Finset.sum_congr rfl h1, Finset.sum_const, card_offSet a b hab]
  simp

/-- 见证多项式在除点集上取零。 -/
theorem vanisher_eval_off (a b t : ZMod p) (ha : t ≠ a) (hb : t ≠ b) :
    (vanisher a b).eval t = 0 := by
  have ht : t ∈ offSet a b := mem_offSet_iff.2 ⟨ha, hb⟩
  rw [vanisher, Polynomial.eval_prod]
  exact Finset.prod_eq_zero ht (by simp)

/-- 下界：任何非零多项式若在除点集上取零，其次数不低于 `p − 2`。 -/
theorem minimal_degree_lower (a b : ZMod p) (P : Polynomial (ZMod p)) (hP : P ≠ 0)
    (h : ∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0) : p - 2 ≤ P.natDegree := by
  have hsub : (offSet a b).val ⊆ P.roots := by
    intro x hx
    obtain ⟨hxa, hxb⟩ := mem_offSet_iff.1 hx
    exact (Polynomial.mem_roots hP).2 (h x hxa hxb)
  exact le_trans (card_offSet_le a b) (Polynomial.card_le_degree_of_subset_roots hsub)

/-- 上界（存在性）：次数恰为 `p − 2` 的见证存在。 -/
theorem sharp_degree (a b : ZMod p) (hab : a ≠ b) :
    ∃ P : Polynomial (ZMod p), P ≠ 0 ∧ P.natDegree = p - 2 ∧
      ∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0 :=
  ⟨vanisher a b, vanisher_ne_zero a b, vanisher_natDegree a b hab,
    vanisher_eval_off a b⟩

/-- ★★★★ 最小次数恰为 `p − 2`：上下界合取。 -/
theorem minimal_degree_is_p_minus_two (a b : ZMod p) (hab : a ≠ b) :
    (∃ P : Polynomial (ZMod p), P ≠ 0 ∧ P.natDegree = p - 2 ∧
        ∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0)
      ∧ (∀ P : Polynomial (ZMod p), P ≠ 0 →
        (∀ t : ZMod p, t ≠ a → t ≠ b → P.eval t = 0) → p - 2 ≤ P.natDegree) :=
  ⟨sharp_degree a b hab, fun P hP h => minimal_degree_lower a b P hP h⟩

/-- ★★★★ 同一约束在 `ℝ` 上无非零见证（接 §215 一般根引理）。 -/
theorem real_no_finite_witness (P : Polynomial ℝ) (hP : P ≠ 0) :
    ¬ (∀ t : ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0) := by
  intro h
  exact hP (MUFPF.ProdLiftAudit.poly_eq_zero_of_vanishes_off_gen 0 1 P h)

/-- ★★★★★ 有限域有 `p − 2` 次见证，无限域无任何非零见证：同约束两重天。 -/
theorem finite_vs_infinite_degree :
    (∃ P : Polynomial (ZMod p), P ≠ 0 ∧ P.natDegree = p - 2 ∧
        ∀ t : ZMod p, t ≠ 0 → t ≠ 1 → P.eval t = 0)
      ∧ (∀ P : Polynomial ℝ, P ≠ 0 →
        ¬ (∀ t : ℝ, t ≠ 0 → t ≠ 1 → P.eval t = 0)) :=
  ⟨sharp_degree 0 1 zero_ne_one, fun P hP => real_no_finite_witness P hP⟩

/-- §211 统一反例 `X^p − X` 的次数为 `p`，与闭式 `p − 2` 的间隙恒为 2。 -/
theorem uniform_witness_degree (hp2 : 2 ≤ p) :
    (X ^ p - X : Polynomial (ZMod p)).natDegree = p := by
  rw [Polynomial.natDegree_sub_eq_left_of_natDegree_lt]
  · rw [Polynomial.natDegree_X_pow]
  · rw [Polynomial.natDegree_X_pow, Polynomial.natDegree_X]
    omega

/-- `ZMod 2` 只有两个元素。 -/
theorem zmod_two_exhaust (t : ZMod 2) : t = 0 ∨ t = 1 := by
  have hc : ({0, 1} : Finset (ZMod 2)).card = 2 := by
    rw [Finset.card_insert_of_notMem, Finset.card_singleton]
    simp
  have heq : ({0, 1} : Finset (ZMod 2)) = Finset.univ :=
    Finset.eq_univ_of_card _ (by rw [hc, ZMod.card])
  have hmem : t ∈ ({0, 1} : Finset (ZMod 2)) := by
    rw [heq]
    exact Finset.mem_univ t
  simpa using hmem

/-- `p = 2`：除两点集为空，与闭式 `2 − 2 = 0` 自洽。 -/
theorem offSet_zmod_two_empty (a b : ZMod 2) (hab : a ≠ b) : offSet a b = ∅ := by
  have h := card_offSet (p := 2) a b hab
  simp at h
  exact h

/-- `p = 2`：除两点约束真空成立（任何多项式都满足）。 -/
theorem vacuous_vanishing_two (P : Polynomial (ZMod 2)) (t : ZMod 2) (h0 : t ≠ 0) (h1 : t ≠ 1) :
    P.eval t = 0 := by
  rcases zmod_two_exhaust t with h | h
  · exact absurd h h0
  · exact absurd h h1

end MUFPF.ZeroSetDegree
