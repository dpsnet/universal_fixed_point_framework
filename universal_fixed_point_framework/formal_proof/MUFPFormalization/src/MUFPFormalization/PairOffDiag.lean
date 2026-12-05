/-
# §232 M4 / M5：非对角对求和重排

本模块清偿 `notes/open_items_ledger_2026-12-06.md` 的主干开口 M4、M5。

* `pair_offdiag`（M4）把 `Finset.offDiag` 上的二重和拉直为
  `∑ i ∈ s, ((∑ j ∈ s, F (i, j)) - F (i, i))`，
  即「非对角和 = 全对和 − 对角和」，全程只用 `AddCommGroup`，不做除法。
* `pair_prod`（M5）是它的乘积特化：把 `f i * g j` 的交叉项从全乘积里剥出来，
  正是 `AugmentTrace` 中 `cut`、`cross` 两条通路所需要的形态。
* `diag_offdiag_split` 给出反向装配式（对角 + 非对角 = 全对），
  供 M6 把 `X - Y` 整块消去时使用。

`Finset.offDiag` 及其 `mem_offDiag` 由 `Mathlib.Data.Finset.Prod` 提供；
本模块不引入库内任何前序模块，属纯组合层。
-/
import Mathlib.Data.Finset.Prod
import Mathlib.Algebra.BigOperators.Group.Finset.Basic
import Mathlib.Tactic

open Finset

namespace MUFPF.PairOffDiag

section AddGroup

variable {α R : Type*} [DecidableEq α] [AddCommGroup R]

/-- 非对角集与「全对去掉对角」两条定义等价。 -/
theorem offDiag_eq_product_filter (s : Finset α) :
    s.offDiag = (s ×ˢ s).filter (fun p : α × α => p.1 ≠ p.2) := by
  ext p
  simp [Finset.mem_offDiag, Finset.mem_product, and_assoc]

/-- **M4**：非对角对上的和 = 逐行全和减去对角项。 -/
theorem pair_offdiag (s : Finset α) (F : α × α → R) :
    ∑ p ∈ s.offDiag, F p = ∑ i ∈ s, ((∑ j ∈ s, F (i, j)) - F (i, i)) := by
  rw [offDiag_eq_product_filter, Finset.sum_filter, Finset.sum_product]
  refine Finset.sum_congr rfl (fun i hi => ?_)
  have h2 : (∑ y ∈ s, if (i, y).1 ≠ (i, y).2 then F (i, y) else (0 : R))
      = ∑ y ∈ s, if i ≠ y then F (i, y) else (0 : R) := by
    refine Finset.sum_congr rfl (fun y _ => ?_)
    by_cases h : i = y
    · simp [h]
    · simp [h]
  rw [h2, ← Finset.sum_erase_eq_sub (f := fun j => F (i, j)) hi]
  have h3 : (∑ x ∈ s.erase i, (if i ≠ x then F (i, x) else (0 : R)))
      = ∑ x ∈ s.erase i, F (i, x) := by
    refine Finset.sum_congr rfl (fun x hx => ?_)
    have hx2 : x ≠ i := (Finset.mem_erase.mp hx).1
    simp [Ne.symm hx2]
  rw [← h3]
  exact (Finset.sum_subset (f := fun j => if i ≠ j then F (i, j) else (0 : R))
    (Finset.erase_subset i s) (fun x hx hxnot => by
      have hxi : x = i := by
        by_contra h
        exact hxnot (Finset.mem_erase.mpr ⟨h, hx⟩)
      simp [hxi])).symm

/-- M4 的擦除形态：每行只在 `s.erase i` 上求和。 -/
theorem pair_offdiag_erase (s : Finset α) (F : α × α → R) :
    ∑ p ∈ s.offDiag, F p = ∑ i ∈ s, ∑ j ∈ s.erase i, F (i, j) := by
  rw [pair_offdiag]
  refine Finset.sum_congr rfl (fun i hi => ?_)
  rw [Finset.sum_erase_eq_sub (f := fun j => F (i, j)) hi]

/-- 反向装配：全对和 = 非对角和 + 对角和。 -/
theorem diag_offdiag_split (s : Finset α) (F : α × α → R) :
    ∑ i ∈ s, ∑ j ∈ s, F (i, j) = ∑ p ∈ s.offDiag, F p + ∑ i ∈ s, F (i, i) := by
  rw [pair_offdiag, ← Finset.sum_add_distrib]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  abel

end AddGroup

section Ring

variable {α R : Type*} [DecidableEq α] [CommRing R]

/-- **M5**：乘积型非对角和 = 全乘积 − 混合对角项。 -/
theorem pair_prod (s : Finset α) (f g : α → R) :
    ∑ p ∈ s.offDiag, f p.1 * g p.2
      = (∑ i ∈ s, f i) * (∑ j ∈ s, g j) - ∑ i ∈ s, f i * g i := by
  rw [pair_offdiag s (fun p : α × α => f p.1 * g p.2), Finset.sum_sub_distrib]
  congr 1
  rw [Finset.sum_mul]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.mul_sum]

/-- M5 的擦除形态：外层因子可提到内层和之外。 -/
theorem pair_prod_erase (s : Finset α) (f g : α → R) :
    ∑ p ∈ s.offDiag, f p.1 * g p.2 = ∑ i ∈ s, f i * ∑ j ∈ s.erase i, g j := by
  rw [pair_offdiag_erase]
  refine Finset.sum_congr rfl (fun i _ => ?_)
  rw [Finset.mul_sum]

end Ring

end MUFPF.PairOffDiag
