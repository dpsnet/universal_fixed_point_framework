import Mathlib.Data.Finset.Powerset
import Mathlib.Data.Finset.Prod
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic
import MUFPFormalization.E3TermTriple

/-!
# §240 无序 2-子集 → 有序对的 2:1 配平（附两条换算）

§239 给出了 `e₃` 在插入一个下标时的精确增量：

`esymmSum M 3 (insert x s) = esymmSum M 3 s + ∑ u ∈ s.powersetCard 2, e3term M (insert x u)`

右端停在「无序 2-子集」侧，而 §235 `triple_insert_split` 的展开是「显式两下标」侧，
两端差一个 2:1 的计重（每个无序对有两个有序代表）。本模块把这件事做成集合口径的恒等式，
从而完全避开「行列式在 `j,k` 互换下不变」的额外证明。

四件（均任意 `n`、不做除法）：

1. `sum_powersetCard_two_nsmul`：`2 • ∑ u ∈ s.powersetCard 2, G u = ∑ p ∈ s.offDiag, G {p.1, p.2}`
   （`G : Finset n → γ` 任意，`γ` 仅需 `AddCommMonoid`）。
   证法是 `Finset` 归纳，归纳步用 `powersetCard_succ_insert`（`k = 1`）拆左端、
   `offDiag_insert` 拆右端，两侧的新项都落成显式 `{x, y}`，靠 `pair_comm` 一步相等。
2. `two_nsmul_powersetCard_two_e3term`：把 `G` 取成 `fun u => e3term M (insert x u)` 的直接特例。
3. `offDiag_e3term_insert_triple`：把 `e3term M (insert x {p.1,p.2})` 逐项换成 `tripleOfAt M ![x, p.1, p.2]`
   （用 §239 `e3term_triple` + `x ∉ s` 推出三下标互异）。
4. `two_nsmul_esymmSum_three_insert`：把上三条与 §239 的 `esymmSum_three_insert` 装配成
   `2 • esymmSum M 3 (insert x s) = 2 • esymmSum M 3 s + ∑ p ∈ s.offDiag, tripleOfAt M ![x, p.1, p.2]`。
   这正是 §235 `triple_insert_split` 能直接消化的形式。
-/

open Finset

namespace MUFPF.PowersetPair

variable {n : Type*} [DecidableEq n] {R : Type*} [CommRing R] {γ : Type*} [AddCommMonoid γ]

theorem sum_powersetCard_two_nsmul (G : Finset n → γ) :
    ∀ s : Finset n, 2 • (∑ u ∈ s.powersetCard 2, G u) = ∑ p ∈ s.offDiag, G {p.1, p.2} := by
  intro s
  induction s using Finset.induction_on with
  | empty =>
      have h0 : (∅ : Finset n).powersetCard 2 = ∅ :=
        Finset.powersetCard_eq_empty.mpr (by simp)
      have h1 : (∅ : Finset n).offDiag = ∅ := Finset.offDiag_empty
      rw [h0, h1]
      simp
  | insert x s hx ih =>
      classical
      have hdisj : Disjoint (s.powersetCard 2) ((s.powersetCard 1).image (insert x)) := by
        rw [Finset.disjoint_left]
        intro t ht1 ht2
        rw [Finset.mem_image] at ht2
        obtain ⟨u, _, htu⟩ := ht2
        have ht_sub : t ⊆ s := (Finset.mem_powersetCard.mp ht1).1
        have hxmem : x ∈ t := by rw [← htu]; exact Finset.mem_insert_self x u
        exact hx (ht_sub hxmem)
      have hinj : Set.InjOn (insert x) (↑(s.powersetCard 1) : Set (Finset n)) := by
        intro u hu v hv huv
        rw [Finset.mem_coe] at hu hv
        have hxu : x ∉ u := fun h => hx ((Finset.mem_powersetCard.mp hu).1 h)
        have hxv : x ∉ v := fun h => hx ((Finset.mem_powersetCard.mp hv).1 h)
        rw [← Finset.erase_insert hxu, huv, Finset.erase_insert hxv]
      have hB : ∑ u ∈ (s.powersetCard 1).image (insert x), G u = ∑ y ∈ s, G {x, y} := by
        rw [Finset.sum_image hinj, Finset.powersetCard_one, Finset.sum_map]
        rfl
      have hL : ∑ u ∈ (insert x s).powersetCard 2, G u
          = (∑ u ∈ s.powersetCard 2, G u) + ∑ y ∈ s, G {x, y} := by
        rw [Finset.powersetCard_succ_insert hx 1, Finset.sum_union hdisj, hB]
      have hdisjA : Disjoint s.offDiag ({x} ×ˢ s) := by
        rw [Finset.disjoint_left]
        intro p hp1 hp2
        have h1 : p.1 ∈ s := (Finset.mem_offDiag.mp hp1).1
        have h2 : p.1 ∈ ({x} : Finset n) := (Finset.mem_product.mp hp2).1
        rw [Finset.mem_singleton] at h2
        exact hx (h2 ▸ h1)
      have hdisjB : Disjoint (s.offDiag ∪ {x} ×ˢ s) (s ×ˢ {x}) := by
        rw [Finset.disjoint_left]
        intro p hp1 hp2
        rw [Finset.mem_union] at hp1
        have h2 : p.2 ∈ ({x} : Finset n) := (Finset.mem_product.mp hp2).2
        rw [Finset.mem_singleton] at h2
        rcases hp1 with hp | hp
        · have h1 : p.2 ∈ s := (Finset.mem_offDiag.mp hp).2.1
          exact hx (h2 ▸ h1)
        · have h1 : p.2 ∈ s := (Finset.mem_product.mp hp).2
          exact hx (h2 ▸ h1)
      have hC : ∑ p ∈ ({x} ×ˢ s), G {p.1, p.2} = ∑ y ∈ s, G {x, y} := by
        rw [Finset.sum_product]
        simp
      have hD : ∑ p ∈ (s ×ˢ {x}), G {p.1, p.2} = ∑ y ∈ s, G {x, y} := by
        rw [Finset.sum_product]
        simp [Finset.pair_comm]
      have hR : ∑ p ∈ (insert x s).offDiag, G {p.1, p.2}
          = (∑ p ∈ s.offDiag, G {p.1, p.2}) + ∑ y ∈ s, G {x, y} + ∑ y ∈ s, G {x, y} := by
        rw [Finset.offDiag_insert hx, Finset.sum_union hdisjB, Finset.sum_union hdisjA, hC, hD]
      calc 2 • (∑ u ∈ (insert x s).powersetCard 2, G u)
          = 2 • ((∑ u ∈ s.powersetCard 2, G u) + ∑ y ∈ s, G {x, y}) := by rw [hL]
        _ = 2 • (∑ u ∈ s.powersetCard 2, G u) + 2 • (∑ y ∈ s, G {x, y}) := by rw [nsmul_add]
        _ = (∑ p ∈ s.offDiag, G {p.1, p.2}) + 2 • (∑ y ∈ s, G {x, y}) := by rw [ih]
        _ = (∑ p ∈ s.offDiag, G {p.1, p.2}) + ((∑ y ∈ s, G {x, y}) + ∑ y ∈ s, G {x, y}) := by
            rw [two_nsmul]
        _ = ∑ p ∈ (insert x s).offDiag, G {p.1, p.2} := by
            rw [hR]
            exact (add_assoc _ _ _).symm

theorem two_nsmul_powersetCard_two_e3term (M : Matrix n n R) {x : n} (s : Finset n) :
    2 • (∑ u ∈ s.powersetCard 2, MUFPF.E3TermTriple.e3term M (insert x u))
      = ∑ p ∈ s.offDiag, MUFPF.E3TermTriple.e3term M (insert x {p.1, p.2}) :=
  sum_powersetCard_two_nsmul (fun u => MUFPF.E3TermTriple.e3term M (insert x u)) s

theorem offDiag_e3term_insert_triple (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    ∑ p ∈ s.offDiag, MUFPF.E3TermTriple.e3term M (insert x {p.1, p.2})
      = ∑ p ∈ s.offDiag, MUFPF.ThreeTriple.tripleOfAt M ![x, p.1, p.2] := by
  refine Finset.sum_congr rfl (fun p hp => ?_)
  have h1 : p.1 ∈ s := (Finset.mem_offDiag.mp hp).1
  have h2 : p.2 ∈ s := (Finset.mem_offDiag.mp hp).2.1
  have hne : p.1 ≠ p.2 := (Finset.mem_offDiag.mp hp).2.2
  have hx1 : x ≠ p.1 := fun h => hx (h ▸ h1)
  have hx2 : x ≠ p.2 := fun h => hx (h ▸ h2)
  exact MUFPF.E3TermTriple.e3term_triple M (a := x) (b := p.1) (c := p.2) hx1 hx2 hne

theorem two_nsmul_esymmSum_three_insert (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    2 • MUFPF.SlotDomain.esymmSum M 3 (insert x s)
      = 2 • MUFPF.SlotDomain.esymmSum M 3 s
        + ∑ p ∈ s.offDiag, MUFPF.ThreeTriple.tripleOfAt M ![x, p.1, p.2] := by
  rw [MUFPF.E3TermTriple.esymmSum_three_insert M hx, nsmul_add,
    two_nsmul_powersetCard_two_e3term M s, offDiag_e3term_insert_triple M hx]

end MUFPF.PowersetPair
