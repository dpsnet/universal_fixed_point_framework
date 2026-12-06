import MUFPFormalization.E4AugSlopeGeneral
import Mathlib.Data.Matrix.Block

open Matrix

namespace MUFPF.E4AugClosedGeneral

open MUFPF.SlotDomain
open MUFPF.E4AugSlopeGeneral

variable {ι : Type*} [Fintype ι] [DecidableEq ι]
variable {R : Type*} [CommRing R]

/-- 分块载体：`[[A, u], [v, d]]`（在 `ι ⊕ Fin 1` 上，`inr 0` 为末位） -/
def augBlock (A : Matrix ι ι R) (u v : ι → R) (d : R) : Matrix (ι ⊕ Fin 1) (ι ⊕ Fin 1) R :=
  Matrix.fromBlocks A (Matrix.of (fun i (_ : Fin 1) => u i))
    (Matrix.of (fun (_ : Fin 1) j => v j)) (Matrix.of (fun (_ : Fin 1) (_ : Fin 1) => d))

omit [Fintype ι] [DecidableEq ι] [CommRing R] in
theorem bordered_eq_augBlock (A : Matrix ι ι R) (u v : ι → R) (d : R) :
    bordered A u v d = (augBlock A u v d).submatrix optionSumEquiv optionSumEquiv := by
  ext i j
  cases i with
  | none => cases j with
    | none => simp [bordered, optionSumEquiv, augBlock, Matrix.fromBlocks_apply₂₂]
    | some j => simp [bordered, optionSumEquiv, augBlock, Matrix.fromBlocks_apply₂₁]
  | some i => cases j with
    | none => simp [bordered, optionSumEquiv, augBlock, Matrix.fromBlocks_apply₁₂]
    | some j => simp [bordered, optionSumEquiv, augBlock, Matrix.fromBlocks_apply₁₁]

omit [Fintype ι] [DecidableEq ι] in
theorem col_mul_row (u v : ι → R) :
    Matrix.of (fun i (_ : Fin 1) => u i) * Matrix.of (fun (_ : Fin 1) j => v j)
      = Matrix.vecMulVec u v := by
  ext i j
  simp [Matrix.mul_apply, Matrix.vecMulVec]

omit [Fintype ι] [DecidableEq ι] in
theorem one_fin_one : Matrix.of (fun (_ : Fin 1) (_ : Fin 1) => (1 : R))
    = (1 : Matrix (Fin 1) (Fin 1) R) := by
  ext i j
  fin_cases i
  fin_cases j
  simp

/-- 单块闭式（`d = 1` 档）：`det [[P,u],[v,1]] = det (P − u vᵀ)` -/
theorem det_bordered_one (A : Matrix ι ι R) (u v : ι → R) :
    (bordered A u v (1 : R)).det = (A - Matrix.vecMulVec u v).det := by
  have hfac : augBlock A u v (1 : R)
      = Matrix.fromBlocks (1 : Matrix ι ι R) (Matrix.of (fun i (_ : Fin 1) => u i))
          (0 : Matrix (Fin 1) ι R) (1 : Matrix (Fin 1) (Fin 1) R)
        * Matrix.fromBlocks (A - Matrix.vecMulVec u v) (0 : Matrix ι (Fin 1) R)
          (Matrix.of (fun (_ : Fin 1) j => v j)) (1 : Matrix (Fin 1) (Fin 1) R) := by
    rw [Matrix.fromBlocks_multiply, col_mul_row]
    simp [augBlock, one_fin_one, sub_add_cancel]
  rw [bordered_eq_augBlock, Matrix.det_submatrix_equiv_self, hfac, Matrix.det_mul,
    Matrix.det_fromBlocks_zero₂₁, Matrix.det_fromBlocks_zero₁₂]
  simp

/-- 单块闭式（`d = 0` 档） -/
theorem det_bordered_zero (A : Matrix ι ι R) (u v : ι → R) :
    (bordered A u v (0 : R)).det = (A - Matrix.vecMulVec u v).det - A.det := by
  have h := MUFPF.E4AugSlopeGeneral.det_bordered_slope A u v (0 : R) (1 : R)
  simp only [zero_add, one_mul] at h
  rw [det_bordered_one] at h
  exact eq_sub_iff_add_eq.mpr h.symm

/-- 单块闭式（任意 `d`）：`det [[P,u],[v,d]] = d·det P + (det (P − u vᵀ) − det P)` -/
theorem det_bordered_closed (A : Matrix ι ι R) (u v : ι → R) (d : R) :
    (bordered A u v d).det = d * A.det + ((A - Matrix.vecMulVec u v).det - A.det) := by
  have h := MUFPF.E4AugSlopeGeneral.det_bordered_slope A u v (0 : R) d
  simp only [zero_add] at h
  rw [h, det_bordered_zero]
  ring

omit [Fintype ι] in
/-- 子集层：`insert none (T.map some)` 上的子矩阵 = `T` 上的 bordered 块 -/
theorem submatrix_bordered_equiv (A : Matrix ι ι R) (b c : ι → R) (d : R) (T : Finset ι) :
    ((bordered A b c d).submatrix (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))).det
      = (bordered (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
          (fun t : ↥T => b t.1) (fun t : ↥T => c t.1) d).det := by
  classical
  have hmat : (bordered A b c d).submatrix
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
      = (bordered (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
            (fun t : ↥T => b t.1) (fun t : ↥T => c t.1) d).submatrix
          ((insertNoneEquiv T).symm) ((insertNoneEquiv T).symm) := by
    ext x y
    have hxeq : insertNoneEquiv T ((insertNoneEquiv T).symm x) = x := Equiv.apply_symm_apply _ x
    have hyeq : insertNoneEquiv T ((insertNoneEquiv T).symm y) = y := Equiv.apply_symm_apply _ y
    cases hxx : (insertNoneEquiv T).symm x with
    | none =>
      have hX : (x : Option ι) = none := by
        have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hxeq
        rw [hxx] at h2
        simpa using h2.symm
      cases hyy : (insertNoneEquiv T).symm y with
      | none =>
        have hY : (y : Option ι) = none := by
          have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hyeq
          rw [hyy] at h2
          simpa using h2.symm
        simp [Matrix.submatrix_apply, bordered, hX, hY, hxx, hyy]
      | some v =>
        have hY : (y : Option ι) = some v.1 := by
          have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hyeq
          rw [hyy] at h2
          simpa using h2.symm
        simp [Matrix.submatrix_apply, bordered, hX, hY, hxx, hyy]
    | some u =>
      have hX : (x : Option ι) = some u.1 := by
        have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hxeq
        rw [hxx] at h2
        simpa using h2.symm
      cases hyy : (insertNoneEquiv T).symm y with
      | none =>
        have hY : (y : Option ι) = none := by
          have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hyeq
          rw [hyy] at h2
          simpa using h2.symm
        simp [Matrix.submatrix_apply, bordered, hX, hY, hxx, hyy]
      | some v =>
        have hY : (y : Option ι) = some v.1 := by
          have h2 := congrArg (fun z : ↥(insert none (T.map someEmb)) => (z : Option ι)) hyeq
          rw [hyy] at h2
          simpa using h2.symm
        simp [Matrix.submatrix_apply, bordered, hX, hY, hxx, hyy]
  rw [hmat, Matrix.det_submatrix_equiv_self]

/-! ### 残差项：`res A b c T` -/

/-- 三束残差：`det(P − b_T c_Tᵀ) − det P`，`P = A_TT` -/
noncomputable def res (A : Matrix ι ι R) (b c : ι → R) (T : Finset ι) : R :=
  ((A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
      - Matrix.vecMulVec (fun t : ↥T => b t.1) (fun t : ↥T => c t.1)).det
    - (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).det

omit [Fintype ι] in
theorem det_bordered_on_insert (A : Matrix ι ι R) (b c : ι → R) (d : R) (T : Finset ι) :
    ((bordered A b c d).submatrix (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))).det
      = d * (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).det + res A b c T := by
  rw [submatrix_bordered_equiv, det_bordered_closed]
  rfl

/-! ### `none ∉ s` 支：`T ↦ T.map someEmb` -/

omit [Fintype ι] [DecidableEq ι] in
theorem someEmb_ne_none (a : ι) : someEmb a ≠ none := by
  simp [someEmb]

/-- `↥T ≃ ↥(T.map someEmb)`（正指标集与它在 `Option` 中的像） -/
noncomputable def embEquiv (T : Finset ι) : ↥T ≃ ↥(T.map someEmb) :=
  Equiv.ofBijective
    (fun y : ↥T => (⟨some (y : ι), Finset.mem_map.mpr ⟨(y : ι), y.2, rfl⟩⟩ : ↥(T.map someEmb)))
    (by
      constructor
      · intro y z h
        have h1 : some (y : ι) = some (z : ι) := by
          have h2 := congrArg (fun w : ↥(T.map someEmb) => (w : Option ι)) h
          simpa using h2
        exact Subtype.ext (Option.some.inj h1)
      · intro x
        obtain ⟨a, ha, hax⟩ := Finset.mem_map.mp x.2
        exact ⟨⟨a, ha⟩, Subtype.ext hax⟩)

omit [Fintype ι] [DecidableEq ι] in
theorem embEquiv_apply_val (T : Finset ι) (y : ↥T) :
    ((embEquiv T y : ↥(T.map someEmb)) : Option ι) = some (y : ι) := rfl

attribute [simp] embEquiv_apply_val

omit [Fintype ι] [DecidableEq ι] in
theorem map_someEmb_unSome {s : Finset (Option ι)} (hn : none ∉ s) :
    (unSome s).map someEmb = s := by
  ext x
  cases x with
  | none =>
    constructor
    · intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact (someEmb_ne_none a ha).elim
    · intro h
      exact absurd h hn
  | some a =>
    simp only [Finset.mem_map]
    constructor
    · rintro ⟨b, hb, hba⟩
      have hba' : b = a := Option.some.inj (by simpa [someEmb] using hba)
      rw [← hba']
      exact mem_unSome.mp hb
    · intro ha
      exact ⟨a, mem_unSome.mpr ha, rfl⟩

omit [Fintype ι] in
/-- `T.map someEmb` 上的子矩阵 = `T` 上的 `A` 子矩阵（`none` 不在其中，块不出现） -/
theorem det_bordered_off (A : Matrix ι ι R) (b c : ι → R) (d : R) (T : Finset ι) :
    ((bordered A b c d).submatrix (fun x : ↥(T.map someEmb) => (x : Option ι))
        (fun x : ↥(T.map someEmb) => (x : Option ι))).det
      = (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).det := by
  classical
  have hval : ∀ (x : ↥(T.map someEmb)),
      some (((embEquiv T).symm x : ↥T) : ι) = (x : Option ι) := by
    intro x
    have h2 := congrArg (fun w : ↥(T.map someEmb) => (w : Option ι))
      (Equiv.apply_symm_apply (embEquiv T) x)
    rw [embEquiv_apply_val] at h2
    exact h2
  have hmat : (bordered A b c d).submatrix
        (fun x : ↥(T.map someEmb) => (x : Option ι))
        (fun x : ↥(T.map someEmb) => (x : Option ι))
      = (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).submatrix
          (fun x : ↥(T.map someEmb) => ((embEquiv T).symm x)) (fun x => ((embEquiv T).symm x)) := by
    ext x y
    have hx := hval x
    have hy := hval y
    cases hxv : (x : Option ι) with
    | none =>
      rw [hxv] at hx
      exact absurd hx (by simp)
    | some i =>
      cases hyv : (y : Option ι) with
      | none =>
        rw [hyv] at hy
        exact absurd hy (by simp)
      | some j =>
        have hxi : (((embEquiv T).symm x : ↥T) : ι) = i := by
          rw [hxv] at hx
          exact Option.some.inj hx
        have hyi : (((embEquiv T).symm y : ↥T) : ι) = j := by
          rw [hyv] at hy
          exact Option.some.inj hy
        simp [Matrix.submatrix_apply, bordered, hxv, hyv, hxi, hyi]
  rw [hmat, Matrix.det_submatrix_equiv_self]

/-! ### 两个分支的求和 -/

theorem sum_none_free (A : Matrix ι ι R) (b c : ι → R) :
    (∑ s ∈ ((Finset.univ : Finset (Option ι)).powersetCard 4).filter (fun s => none ∉ s),
        ((bordered A b c 0).submatrix (fun x : ↥s => (x : Option ι))
          (fun x : ↥s => (x : Option ι))).det)
      = ∑ T ∈ (Finset.univ : Finset ι).powersetCard 4,
          (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).det := by
  classical
  refine (Finset.sum_bij (fun T _ => T.map someEmb) ?hmem ?hinj ?hsurj ?hstep).symm
  · intro T hT
    rw [Finset.mem_filter, Finset.mem_powersetCard]
    refine ⟨⟨Finset.subset_univ _, ?_⟩, ?_⟩
    · rw [Finset.card_map]
      exact (Finset.mem_powersetCard.mp hT).2
    · intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact someEmb_ne_none a ha
  · intro T₁ hT₁ T₂ hT₂ heq
    exact Finset.map_inj.mp heq
  · intro s hs
    rw [Finset.mem_filter] at hs
    refine ⟨unSome s, ?_, map_someEmb_unSome hs.2⟩
    rw [Finset.mem_powersetCard]
    refine ⟨Finset.subset_univ _, ?_⟩
    have hc : ((unSome s).map someEmb).card = 4 := by
      rw [map_someEmb_unSome hs.2]
      exact (Finset.mem_powersetCard.mp hs.1).2
    rwa [Finset.card_map] at hc
  · intro T hT
    exact (det_bordered_off A b c 0 T).symm

theorem sum_none_mem (A : Matrix ι ι R) (b c : ι → R) :
    (∑ s ∈ ((Finset.univ : Finset (Option ι)).powersetCard 4).filter (fun s => none ∈ s),
        ((bordered A b c 0).submatrix (fun x : ↥s => (x : Option ι))
          (fun x : ↥s => (x : Option ι))).det)
      = ∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, res A b c T := by
  classical
  refine (Finset.sum_bij (fun T _ => insert none (T.map someEmb)) ?hmem ?hinj ?hsurj ?hstep).symm
  · intro T hT
    rw [Finset.mem_filter]
    refine ⟨?_, Finset.mem_insert_self _ _⟩
    rw [Finset.mem_powersetCard]
    refine ⟨Finset.subset_univ _, ?_⟩
    rw [Finset.card_insert_of_notMem ?_, Finset.card_map]
    · have := (Finset.mem_powersetCard.mp hT).2
      omega
    · intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact someEmb_ne_none a ha
  · intro T₁ hT₁ T₂ hT₂ heq
    have h1 : none ∉ T₁.map someEmb := by
      intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact someEmb_ne_none a ha
    have h2 : none ∉ T₂.map someEmb := by
      intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact someEmb_ne_none a ha
    have h3 := congrArg (fun s => s.erase none) heq
    rw [Finset.erase_insert h1, Finset.erase_insert h2] at h3
    exact Finset.map_inj.mp h3
  · intro s hs
    rw [Finset.mem_filter] at hs
    refine ⟨unSome s, ?_, insert_none_map_unSome s hs.2⟩
    rw [Finset.mem_powersetCard]
    refine ⟨Finset.subset_univ _, ?_⟩
    have hins := insert_none_map_unSome s hs.2
    have hc : (insert none ((unSome s).map someEmb)).card = 4 := by
      rw [hins]
      exact (Finset.mem_powersetCard.mp hs.1).2
    rw [Finset.card_insert_of_notMem ?_, Finset.card_map] at hc
    · omega
    · intro h
      obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
      exact someEmb_ne_none a ha
  · intro T hT
    rw [det_bordered_on_insert, zero_mul, zero_add]

/-! ### 主定理 -/

/-- `d = 0` 档：`e₄(bordered A b c 0) = e₄(A) + Σ_{|T|=3} res` -/
theorem esymmSum_bordered_zero (A : Matrix ι ι R) (b c : ι → R) :
    esymmSum (bordered A b c 0) 4 (Finset.univ : Finset (Option ι))
      = esymmSum A 4 (Finset.univ : Finset ι)
        + ∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, res A b c T := by
  classical
  rw [esymmSum, ← Finset.sum_filter_add_sum_filter_not
    (s := (Finset.univ : Finset (Option ι)).powersetCard 4) (p := fun s => none ∈ s)]
  rw [sum_none_mem, sum_none_free, esymmSum]
  ring

/-- 一般 `d`：`e₄(bordered A b c d) = e₄(A) + d·e₃(A) + Σ_{|T|=3} res` -/
theorem esymmSum_bordered_closed (A : Matrix ι ι R) (b c : ι → R) (d : R) :
    esymmSum (bordered A b c d) 4 (Finset.univ : Finset (Option ι))
      = esymmSum A 4 (Finset.univ : Finset ι)
        + d * esymmSum A 3 (Finset.univ : Finset ι)
        + ∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, res A b c T := by
  have h := MUFPF.E4AugSlopeGeneral.esymmSum_bordered_increment A b c (0 : R) d
  rw [zero_add] at h
  rw [h, esymmSum_bordered_zero]
  ring

/-- 桥回 `aug`：任意 `n` 的 `k = 4` 闭式 -/
theorem esymmSum_aug_closed {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 (Finset.univ : Finset (Fin (n + 1)))
      = esymmSum A 4 (Finset.univ : Finset (Fin n))
        + d * esymmSum A 3 (Finset.univ : Finset (Fin n))
        + ∑ T ∈ (Finset.univ : Finset (Fin n)).powersetCard 3, res A b c T := by
  have h1 : esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 (Finset.univ : Finset (Fin (n + 1)))
      = esymmSum (bordered A b c d) 4 (Finset.univ : Finset (Option (Fin n))) := by
    rw [← esymmSum_submatrix_equiv (optionFinEquiv n) (MUFPF.AugmentTrace.aug A b c d) 4,
      ← bordered_eq_aug_submatrix (A := A) (b := b) (c := c) (d := d)]
  rw [h1, esymmSum_bordered_closed]

end MUFPF.E4AugClosedGeneral
