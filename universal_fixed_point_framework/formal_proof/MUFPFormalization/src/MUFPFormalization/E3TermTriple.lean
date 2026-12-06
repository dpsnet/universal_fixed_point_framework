import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic
import MUFPFormalization.ThreeTriple
import MUFPFormalization.SlotDomain

/-!
# §239 三元子集的两件地基：`e3term_triple` 与 `esymmSum_three_insert`

`§238` 判定的路线是「支撑集归纳」，其归纳步需要两件东西：

1. **子集 → 有序三元组的换算**：`e3term M {a, b, c} = tripleOfAt M ![a, b, c]`。
   `e3term` 的索引类型是子类型 `↥t`（`Finset` 的内部次序），`tripleOfAt` 的索引是 `Fin 3`；
   两者由一个显式置换 `e : ↥{a,b,c} ≃ Fin 3`（`a ↦ 0`、`b ↦ 1`、`c ↦ 2`）桥接，
   桥接后行列式的置换不变性由 Mathlib 的 `Matrix.det_submatrix_equiv_self` 提供。
   这条正是「一个无序三元组有 6 种排列、6 项同值」的机械依据。
2. **支撑集插一个下标的递推**：`esymmSum M 3 (insert x s) = esymmSum M 3 s + ∑ u ∈ s.powersetCard 2, e3term M (insert x u)`。
   由 `Finset.powersetCard_succ_insert`（`k = 2`）、并集不交性与 `insert x` 在 `powersetCard 2 s` 上的单射性装配。

两件都不做除法、任意 `CommRing`、任意有限指标类型。
-/

open Finset

namespace MUFPF.E3TermTriple

variable {n : Type*} [DecidableEq n] {R : Type*} [CommRing R]

/-- 支撑集 `t` 上的主子式 `det (M.submatrix ↑t ↑t)`（与 `esymmSum` 的被求和项逐字同形）。 -/
def e3term (M : Matrix n n R) (t : Finset n) : R :=
  (M.submatrix (fun i : ↥t => (i : n)) (fun i : ↥t => (i : n))).det

omit [DecidableEq n] in
/-- **子集 → 有序三元组的换算**：`e3term` 在 `{a, b, c}` 上等于 `tripleOfAt M ![a, b, c]`。 -/
theorem e3term_triple (M : Matrix n n R) {a b c : n}
    [DecidableEq n]
    (hab : a ≠ b) (hac : a ≠ c) (hbc : b ≠ c) :
    e3term M {a, b, c} = MUFPF.ThreeTriple.tripleOfAt M ![a, b, c] := by
  classical
  have ha : a ∈ ({a, b, c} : Finset n) := by simp
  have hb : b ∈ ({a, b, c} : Finset n) := by simp
  have hc : c ∈ ({a, b, c} : Finset n) := by simp
  have hmem : ∀ x : ↥({a, b, c} : Finset n), (x : n) = a ∨ (x : n) = b ∨ (x : n) = c := by
    intro x
    rcases Finset.mem_insert.mp x.2 with h | h
    · exact Or.inl h
    rcases Finset.mem_insert.mp h with h2 | h2
    · exact Or.inr (Or.inl h2)
    · exact Or.inr (Or.inr (Finset.mem_singleton.mp h2))
  let f : ↥({a, b, c} : Finset n) → Fin 3 :=
    fun x => if (x : n) = a then 0 else if (x : n) = b then 1 else 2
  let g : Fin 3 → ↥({a, b, c} : Finset n) := fun k =>
    if k = 0 then ⟨a, ha⟩ else if k = 1 then ⟨b, hb⟩ else ⟨c, hc⟩
  have hgf : ∀ x : ↥({a, b, c} : Finset n), g (f x) = x := by
    intro x
    rcases hmem x with h | h | h
    · apply Subtype.ext
      simp [f, g, h]
    · apply Subtype.ext
      simp [f, g, h, Ne.symm hab]
    · apply Subtype.ext
      simp [f, g, h, Ne.symm hac, Ne.symm hbc]
  have hfg : ∀ k : Fin 3, f (g k) = k := by
    intro k
    fin_cases k
    · simp [f, g]
    · simp [f, g, Ne.symm hab]
    · simp [f, g, Ne.symm hac, Ne.symm hbc]
  let e : ↥({a, b, c} : Finset n) ≃ Fin 3 :=
    Equiv.ofBijective f ⟨Function.LeftInverse.injective hgf, Function.RightInverse.surjective hfg⟩
  have hval : ∀ x : ↥({a, b, c} : Finset n),
      (![a, b, c] : Fin 3 → n) (e x) = (x : n) := by
    intro x
    change (![a, b, c] : Fin 3 → n) (f x) = (x : n)
    rcases hmem x with h | h | h
    · simp [f, h]
    · simp [f, h, Ne.symm hab]
    · simp [f, h, Ne.symm hac, Ne.symm hbc]
  have hmat : (M.submatrix (fun i : ↥({a, b, c} : Finset n) => (i : n))
        (fun i : ↥({a, b, c} : Finset n) => (i : n)))
      = ((M.submatrix (![a, b, c] : Fin 3 → n) (![a, b, c] : Fin 3 → n)).submatrix e e) := by
    ext i j
    simp only [Matrix.submatrix_apply]
    rw [hval i, hval j]
  calc e3term M {a, b, c}
      = ((M.submatrix (![a, b, c] : Fin 3 → n) (![a, b, c] : Fin 3 → n)).submatrix e e).det := by
        rw [e3term, hmat]
    _ = (M.submatrix (![a, b, c] : Fin 3 → n) (![a, b, c] : Fin 3 → n)).det :=
        Matrix.det_submatrix_equiv_self e _
    _ = MUFPF.ThreeTriple.tripleOfAt M ![a, b, c] :=
        MUFPF.ThreeTriple.det_submatrix_three M ![a, b, c]

/-- **支撑集插一个下标的三元递推（原式）**：`e₃` 的 `powersetCard 3` 求和插入 `x ∉ s` 时的增量，
恰为「含 `x` 的三元子集」上的子式之和。 -/
theorem esymmSum_three_insert_raw (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    (∑ t ∈ (insert x s).powersetCard 3, e3term M t)
      = (∑ t ∈ s.powersetCard 3, e3term M t)
        + ∑ u ∈ s.powersetCard 2, e3term M (insert x u) := by
  classical
  have hstep := Finset.powersetCard_succ_insert (s := s) (x := x) hx 2
  have hdisj : Disjoint (s.powersetCard 3) ((s.powersetCard 2).image (insert x)) := by
    rw [Finset.disjoint_left]
    intro t ht1 ht2
    rw [Finset.mem_image] at ht2
    obtain ⟨u, _, htu⟩ := ht2
    have ht_sub : t ⊆ s := (Finset.mem_powersetCard.mp ht1).1
    have hxmem : x ∈ t := by rw [← htu]; exact Finset.mem_insert_self x u
    exact hx (ht_sub hxmem)
  have hinj : ∀ u ∈ s.powersetCard 2, ∀ v ∈ s.powersetCard 2,
      insert x u = insert x v → u = v := by
    intro u hu v hv huv
    have hxu : x ∉ u := fun h => hx ((Finset.mem_powersetCard.mp hu).1 h)
    have hxv : x ∉ v := fun h => hx ((Finset.mem_powersetCard.mp hv).1 h)
    rw [← Finset.erase_insert hxu, huv, Finset.erase_insert hxv]
  have h1 : ∑ t ∈ (s.powersetCard 2).image (insert x), e3term M t
      = ∑ u ∈ s.powersetCard 2, e3term M (insert x u) := by
    rw [Finset.sum_image hinj]
  rw [hstep, Finset.sum_union hdisj, h1]

/-- **`esymmSum` 口径的三元递推**：`§222` 的 `esymmSum M 3` 与上一条原式逐字同形。 -/
theorem esymmSum_three_insert (M : Matrix n n R) {x : n} {s : Finset n} (hx : x ∉ s) :
    MUFPF.SlotDomain.esymmSum M 3 (insert x s)
      = MUFPF.SlotDomain.esymmSum M 3 s
        + ∑ u ∈ s.powersetCard 2, e3term M (insert x u) := by
  simpa only [MUFPF.SlotDomain.esymmSum, e3term] using esymmSum_three_insert_raw M hx

end MUFPF.E3TermTriple
