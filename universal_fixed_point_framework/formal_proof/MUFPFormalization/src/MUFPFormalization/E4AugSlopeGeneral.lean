import MUFPFormalization.AugmentTrace
import MUFPFormalization.SlotDomain
import Mathlib.Data.Matrix.Block
import Mathlib.Data.Finset.Powerset
import Mathlib.Tactic

open Matrix

namespace MUFPF.E4AugSlopeGeneral

open MUFPF.SlotDomain

variable {ι : Type*} [Fintype ι] [DecidableEq ι]
variable {R : Type*} [CommRing R]

/-- 增广载体（在 `Option ι` 上，`none` = 新末位） -/
def bordered (A : Matrix ι ι R) (b c : ι → R) (d : R) : Matrix (Option ι) (Option ι) R :=
  fun i j =>
    match i, j with
    | some i, some j => A i j
    | some i, none => b i
    | none, some j => c j
    | none, none => d

omit [Fintype ι] [DecidableEq ι] [CommRing R] in
lemma bordered_cc (A : Matrix ι ι R) (b c : ι → R) (d : R) (i j : ι) :
    bordered A b c d (some i) (some j) = A i j := rfl

omit [Fintype ι] [DecidableEq ι] [CommRing R] in
lemma bordered_cl (A : Matrix ι ι R) (b c : ι → R) (d : R) (i : ι) :
    bordered A b c d (some i) none = b i := rfl

omit [Fintype ι] [DecidableEq ι] [CommRing R] in
lemma bordered_lc (A : Matrix ι ι R) (b c : ι → R) (d : R) (j : ι) :
    bordered A b c d none (some j) = c j := rfl

omit [Fintype ι] [DecidableEq ι] [CommRing R] in
lemma bordered_ll (A : Matrix ι ι R) (b c : ι → R) (d : R) :
    bordered A b c d none none = d := rfl

/-- `Option ι ≃ ι ⊕ Fin 1`（末位 ↔ `inr 0`） -/
def optionSumEquiv : Option ι ≃ ι ⊕ Fin 1 where
  toFun
    | none => Sum.inr 0
    | some i => Sum.inl i
  invFun
    | Sum.inl i => some i
    | Sum.inr _ => none
  left_inv := by intro x; cases x <;> rfl
  right_inv := by
    intro x; cases x with
    | inl i => rfl
    | inr u => fin_cases u; rfl

/-- 三角块：`[[A, b], [0, 1]]`（在 `ι ⊕ Fin 1` 上） -/
def triBlock (A : Matrix ι ι R) (b : ι → R) : Matrix (ι ⊕ Fin 1) (ι ⊕ Fin 1) R :=
  Matrix.fromBlocks A (Matrix.of (fun i (_ : Fin 1) => b i)) (0 : Matrix (Fin 1) ι R)
    (1 : Matrix (Fin 1) (Fin 1) R)

theorem det_bordered_triangular (A : Matrix ι ι R) (b : ι → R) :
    (bordered A b (fun _ => (0 : R)) (1 : R)).det = A.det := by
  have hmat : bordered A b (fun _ => (0 : R)) (1 : R)
      = (triBlock A b).submatrix optionSumEquiv optionSumEquiv := by
    ext i j
    cases i with
    | none => cases j with
      | none => simp [bordered, optionSumEquiv, triBlock, Matrix.fromBlocks_apply₂₂]
      | some j => simp [bordered, optionSumEquiv, triBlock, Matrix.fromBlocks_apply₂₁]
    | some i => cases j with
      | none => simp [bordered, optionSumEquiv, triBlock, Matrix.fromBlocks_apply₁₂]
      | some j => simp [bordered, optionSumEquiv, triBlock, Matrix.fromBlocks_apply₁₁]
  rw [hmat, Matrix.det_submatrix_equiv_self, triBlock, Matrix.det_fromBlocks_zero₂₁]
  simp

theorem det_bordered_slope (A : Matrix ι ι R) (b c : ι → R) (d t : R) :
    (bordered A b c (d + t)).det = (bordered A b c d).det + t * A.det := by
  have hrow : bordered A b c (d + t)
      = (bordered A b c d).updateRow none ((bordered A b c d) none + t • (Pi.single none (1 : R))) := by
    ext i j
    cases i with
    | none => cases j with
      | none => simp [bordered, Matrix.updateRow_apply]
      | some j => simp [bordered, Matrix.updateRow_apply]
    | some i => cases j with
      | none => simp [bordered, Matrix.updateRow_apply]
      | some j => simp [bordered, Matrix.updateRow_apply]
  have hsingle : (bordered A b c d).updateRow none (Pi.single none (1 : R))
      = bordered A b (fun _ => (0 : R)) (1 : R) := by
    ext i j
    cases i with
    | none => cases j with
      | none => simp [bordered, Matrix.updateRow_apply]
      | some j => simp [bordered, Matrix.updateRow_apply]
    | some i => cases j with
      | none => simp [bordered, Matrix.updateRow_apply]
      | some j => simp [bordered, Matrix.updateRow_apply]
  rw [hrow, Matrix.det_updateRow_add, Matrix.det_updateRow_smul, Matrix.updateRow_eq_self, hsingle,
    det_bordered_triangular]

/-! ### 子集层：`some` 嵌入、`unSome` 与插入末位的等价 -/

/-- `ι ↪ Option ι` -/
def someEmb : ι ↪ Option ι := Function.Embedding.some

omit [Fintype ι] [DecidableEq ι] in
@[simp] lemma someEmb_apply (a : ι) : someEmb a = some a := rfl

/-- 去掉 `Option` 包装 -/
noncomputable def unSome (s : Finset (Option ι)) : Finset ι :=
  s.preimage (fun a => some a) (fun _a _ _b _ h => Option.some.inj h)

omit [Fintype ι] [DecidableEq ι] in
theorem mem_unSome {s : Finset (Option ι)} {a : ι} : a ∈ unSome s ↔ some a ∈ s := by
  simp only [unSome]
  exact Finset.mem_preimage

omit [Fintype ι] in
theorem insert_none_map_unSome (s : Finset (Option ι)) (h : none ∈ s) :
    insert none ((unSome s).map someEmb) = s := by
  ext x
  constructor
  · intro hx
    rcases Finset.mem_insert.mp hx with rfl | hx'
    · exact h
    · obtain ⟨a, ha, rfl⟩ := Finset.mem_map.mp hx'
      exact mem_unSome.mp ha
  · intro hx
    cases x with
    | none => exact Finset.mem_insert_self _ _
    | some a => exact Finset.mem_insert_of_mem (Finset.mem_map_of_mem someEmb (mem_unSome.mpr hx))

omit [Fintype ι] in
theorem insertNone_bijective (T : Finset ι) :
    Function.Bijective fun o : Option ↥T =>
      (match o with
       | none => (⟨none, Finset.mem_insert_self _ _⟩ : ↥(insert none (T.map someEmb)))
       | some t =>
         (⟨some t.1, Finset.mem_insert_of_mem (Finset.mem_map_of_mem someEmb t.2)⟩ :
           ↥(insert none (T.map someEmb)))) := by
  constructor
  · rintro (_ | a) (_ | b) h
    · rfl
    · simp only [Subtype.ext_iff, reduceCtorEq] at h
    · simp only [Subtype.ext_iff, reduceCtorEq] at h
    · simp only [Subtype.ext_iff, Option.some.injEq, Subtype.ext_iff] at h
      exact congrArg some (Subtype.ext h)
  · rintro ⟨y, hy⟩
    rcases Finset.mem_insert.mp hy with rfl | hy'
    · exact ⟨none, Subtype.ext rfl⟩
    · obtain ⟨a, ha, rfl⟩ := Finset.mem_map.mp hy'
      exact ⟨some ⟨a, ha⟩, Subtype.ext rfl⟩

/-- `Option ↥T ≃ ↥(insert none (T.map some))` -/
noncomputable def insertNoneEquiv (T : Finset ι) : Option ↥T ≃ ↥(insert none (T.map someEmb)) :=
  Equiv.ofBijective _ (insertNone_bijective T)

omit [Fintype ι] in
@[simp] lemma insertNoneEquiv_none_val (T : Finset ι) :
    ((insertNoneEquiv T none : ↥(insert none (T.map someEmb))) : Option ι) = none := rfl

omit [Fintype ι] in
@[simp] lemma insertNoneEquiv_some_val (T : Finset ι) (t : ↥T) :
    ((insertNoneEquiv T (some t) : ↥(insert none (T.map someEmb))) : Option ι) = some t.1 := rfl

/-! ### 每个 4×4 子矩阵的斜率 -/

omit [Fintype ι] [DecidableEq ι] in
theorem submatrix_slope_off (A : Matrix ι ι R) (b c : ι → R) (d t : R)
    {s : Finset (Option ι)} (hn : none ∉ s) :
    (bordered A b c (d + t)).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))
      = (bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι)) := by
  ext x y
  have hx : (x : Option ι) ≠ none := fun h => hn (h ▸ x.2)
  cases hX : (x : Option ι) with
  | none => exact absurd hX hx
  | some i =>
    cases hY : (y : Option ι) with
    | none => simp [Matrix.submatrix_apply, bordered, hX, hY]
    | some j => simp [Matrix.submatrix_apply, bordered, hX, hY]

omit [Fintype ι] in
theorem submatrix_slope_on (A : Matrix ι ι R) (b c : ι → R) (d t : R)
    {s : Finset (Option ι)} (hn : none ∈ s) :
    ((bordered A b c (d + t)).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det
      = ((bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det
        + t * (((bordered A b (fun _ => (0 : R)) (1 : R)).submatrix
            (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det) := by
  classical
  set x₀ : ↥s := ⟨none, hn⟩ with hx₀
  have hM : (bordered A b c (d + t)).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))
      = ((bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).updateRow x₀
          (((bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))) x₀
            + t • (Pi.single x₀ (1 : R))) := by
    ext x y
    by_cases hxx : x = x₀
    · subst hxx
      rw [Matrix.updateRow_self]
      by_cases hyy : y = x₀
      · subst hyy
        simp [Matrix.submatrix_apply, bordered, hx₀]
      · rw [Pi.add_apply, Pi.smul_apply, Pi.single_eq_of_ne hyy, smul_zero, add_zero]
        have hy : (y : Option ι) ≠ none := fun h => hyy (Subtype.ext h)
        cases hY : (y : Option ι) with
        | none => exact absurd hY hy
        | some j => simp [Matrix.submatrix_apply, bordered, hx₀, hY]
    · rw [Matrix.updateRow_apply, ite_eq_right hxx]
      have hx : (x : Option ι) ≠ none := fun h => hxx (Subtype.ext h)
      cases hX : (x : Option ι) with
      | none => exact absurd hX hx
      | some i =>
        cases hY : (y : Option ι) with
        | none => simp [Matrix.submatrix_apply, bordered, hX, hY]
        | some j => simp [Matrix.submatrix_apply, bordered, hX, hY]
  have hP : ((bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).updateRow x₀
        (Pi.single x₀ (1 : R))
      = (bordered A b (fun _ => (0 : R)) (1 : R)).submatrix
          (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι)) := by
    ext x y
    by_cases hxx : x = x₀
    · subst hxx
      rw [Matrix.updateRow_self]
      by_cases hyy : y = x₀
      · subst hyy
        simp [Matrix.submatrix_apply, bordered, hx₀]
      · rw [Pi.single_eq_of_ne hyy]
        have hy : (y : Option ι) ≠ none := fun h => hyy (Subtype.ext h)
        cases hY : (y : Option ι) with
        | none => exact absurd hY hy
        | some j => simp [Matrix.submatrix_apply, bordered, hx₀, hY]
    · rw [Matrix.updateRow_apply, ite_eq_right hxx]
      have hx : (x : Option ι) ≠ none := fun h => hxx (Subtype.ext h)
      cases hX : (x : Option ι) with
      | none => exact absurd hX hx
      | some i =>
        cases hY : (y : Option ι) with
        | none => simp [Matrix.submatrix_apply, bordered, hX, hY]
        | some j => simp [Matrix.submatrix_apply, bordered, hX, hY]
  rw [hM, Matrix.det_updateRow_add, Matrix.det_updateRow_smul, Matrix.updateRow_eq_self, hP]

/-! ### 去掉末位后的 `A` 部分：`D s = det A_TT` -/

omit [Fintype ι] in
theorem submatrix_apart (A : Matrix ι ι R) (b : ι → R) (T : Finset ι) :
    ((bordered A b (fun _ => (0 : R)) (1 : R)).submatrix
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))).det
      = (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).det := by
  classical
  have hmat : (bordered A b (fun _ => (0 : R)) (1 : R)).submatrix
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
        (fun x : ↥(insert none (T.map someEmb)) => (x : Option ι))
      = (bordered (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
            (fun t : ↥T => b t.1) (fun _ => (0 : R)) (1 : R)).submatrix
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
  rw [hmat, Matrix.det_submatrix_equiv_self, det_bordered_triangular]

/-! ### 主定理：一般 `n` 的 `k = 4` 增广增量 -/

theorem esymmSum_bordered_increment (A : Matrix ι ι R) (b c : ι → R) (d t : R) :
    esymmSum (bordered A b c (d + t)) 4 (Finset.univ : Finset (Option ι))
      = esymmSum (bordered A b c d) 4 (Finset.univ : Finset (Option ι))
        + t * esymmSum A 3 (Finset.univ : Finset ι) := by
  classical
  have hpoint : ∀ s ∈ (Finset.univ : Finset (Option ι)).powersetCard 4,
      ((bordered A b c (d + t)).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det
        - ((bordered A b c d).submatrix (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det
      = if none ∈ s then t * (((bordered A b (fun _ => (0 : R)) (1 : R)).submatrix
          (fun x : ↥s => (x : Option ι)) (fun x : ↥s => (x : Option ι))).det) else 0 := by
    intro s hs
    by_cases hn : none ∈ s
    · rw [ite_eq_left hn, submatrix_slope_on A b c d t hn, add_sub_cancel_left]
    · rw [ite_eq_right hn, submatrix_slope_off A b c d t hn, sub_self]
  have hmain : esymmSum (bordered A b c (d + t)) 4 (Finset.univ : Finset (Option ι))
      - esymmSum (bordered A b c d) 4 (Finset.univ : Finset (Option ι))
      = t * esymmSum A 3 (Finset.univ : Finset ι) := by
    rw [esymmSum, esymmSum, ← Finset.sum_sub_distrib, Finset.sum_congr rfl hpoint,
      ← Finset.sum_filter, ← Finset.mul_sum]
    congr 1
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
        simp at ha
    · intro T₁ hT₁ T₂ hT₂ heq
      have h1 : none ∉ T₁.map someEmb := by
        intro h
        obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
        simp at ha
      have h2 : none ∉ T₂.map someEmb := by
        intro h
        obtain ⟨a, _, ha⟩ := Finset.mem_map.mp h
        simp at ha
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
        simp at ha
    · intro T hT
      exact (submatrix_apart A b T).symm
  first
    | exact (sub_eq_iff_eq_add.mp hmain)
    | exact (sub_eq_iff_eq_add'.mp hmain)


/-! ### 桥：与 `Fin (n+1)` 上的 `aug` 一致 -/

/-- `Option (Fin n) ≃ Fin (n+1)`，`none ↦ Fin.last n` -/
def optionFinEquiv (n : ℕ) : Option (Fin n) ≃ Fin (n + 1) where
  toFun
    | none => Fin.last n
    | some i => Fin.castSucc i
  invFun i := if h : (i : ℕ) < n then some ⟨i, h⟩ else none
  left_inv := by
    intro x
    cases x with
    | none => simp [Fin.last]
    | some i => simp [Fin.castSucc]
  right_inv := by
    intro i
    by_cases h : (i : ℕ) < n
    · simp [h, Fin.castSucc]
    · have hlast : i = Fin.last n := Fin.ext (by have := i.2; simp; omega)
      subst hlast
      simp [Fin.last]

omit [CommRing R] in
theorem bordered_eq_aug_submatrix {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    bordered A b c d
      = (MUFPF.AugmentTrace.aug A b c d).submatrix (optionFinEquiv n) (optionFinEquiv n) := by
  ext i j
  cases i with
  | none => cases j with
    | none => simp [bordered, Matrix.submatrix_apply, optionFinEquiv, MUFPF.AugmentTrace.aug]
    | some j => simp [bordered, Matrix.submatrix_apply, optionFinEquiv, MUFPF.AugmentTrace.aug]
  | some i => cases j with
    | none => simp [bordered, Matrix.submatrix_apply, optionFinEquiv, MUFPF.AugmentTrace.aug]
    | some j => simp [bordered, Matrix.submatrix_apply, optionFinEquiv, MUFPF.AugmentTrace.aug]

/-- `esymmSum` 在换标号下不变 -/
theorem esymmSum_submatrix_equiv {m m' : Type*} [Fintype m] [DecidableEq m]
    [Fintype m'] [DecidableEq m'] (e : m ≃ m') (M : Matrix m' m' R) (k : ℕ) :
    esymmSum (M.submatrix e e) k (Finset.univ : Finset m) = esymmSum M k (Finset.univ : Finset m') := by
  classical
  rw [esymmSum, esymmSum]
  refine Finset.sum_bij (fun T _ => T.map e.toEmbedding) ?hmem ?hinj ?hsurj ?hstep
  · intro T hT
    rw [Finset.mem_powersetCard] at hT ⊢
    exact ⟨Finset.subset_univ _, by rw [Finset.card_map]; exact hT.2⟩
  · intro T₁ _ T₂ _ h
    exact Finset.map_injective e.toEmbedding h
  · intro s hs
    have hmap : (s.preimage (fun a => e a) e.injective.injOn).map e.toEmbedding = s := by
      ext x
      constructor
      · intro hx
        obtain ⟨a, ha, rfl⟩ := Finset.mem_map.mp hx
        exact Finset.mem_preimage.mp ha
      · intro hx
        refine Finset.mem_map.mpr ⟨e.symm x, ?_, by simp⟩
        rw [Finset.mem_preimage]
        simpa using hx
    refine ⟨s.preimage (fun a => e a) e.injective.injOn, ?_, hmap⟩
    rw [Finset.mem_powersetCard] at hs ⊢
    refine ⟨Finset.subset_univ _, ?_⟩
    have hcard : (s.preimage (fun a => e a) e.injective.injOn).card = s.card := by
      have := congrArg Finset.card hmap
      rwa [Finset.card_map] at this
    omega
  · intro T _
    let e' : ↥T ≃ ↥(T.map e.toEmbedding) :=
      Equiv.ofBijective (fun x => (⟨e x.1, Finset.mem_map_of_mem e.toEmbedding x.2⟩ : ↥(T.map e.toEmbedding)))
        ⟨by
          rintro x y hxy
          exact Subtype.ext (e.injective (Subtype.ext_iff.mp hxy)),
         by
          rintro ⟨y, hy⟩
          obtain ⟨a, ha, rfl⟩ := Finset.mem_map.mp hy
          exact ⟨⟨a, ha⟩, Subtype.ext rfl⟩⟩
    have hval : ∀ x : ↥T, ((e' x : ↥(T.map e.toEmbedding)) : m') = e (x : m) := fun x => rfl
    have hmat : (M.submatrix e e).submatrix (fun x : ↥T => (x : m)) (fun x : ↥T => (x : m))
        = (M.submatrix (fun x : ↥(T.map e.toEmbedding) => (x : m'))
            (fun x : ↥(T.map e.toEmbedding) => (x : m'))).submatrix e' e' := by
      ext x y
      simp only [Matrix.submatrix_apply, hval]
    rw [hmat, Matrix.det_submatrix_equiv_self]

/-- 一般 `n` 的 `k = 4` 增广增量（`aug` 口径） -/
theorem esymmSum_aug_increment {n : ℕ} (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d t : R) :
    esymmSum (MUFPF.AugmentTrace.aug A b c (d + t)) 4 (Finset.univ : Finset (Fin (n + 1)))
      = esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 (Finset.univ : Finset (Fin (n + 1)))
        + t * esymmSum A 3 (Finset.univ : Finset (Fin n)) := by
  have h1 : esymmSum (bordered A b c (d + t)) 4 (Finset.univ : Finset (Option (Fin n)))
      = esymmSum (MUFPF.AugmentTrace.aug A b c (d + t)) 4 (Finset.univ : Finset (Fin (n + 1))) := by
    rw [bordered_eq_aug_submatrix, esymmSum_submatrix_equiv]
  have h0 : esymmSum (bordered A b c d) 4 (Finset.univ : Finset (Option (Fin n)))
      = esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 (Finset.univ : Finset (Fin (n + 1))) := by
    rw [bordered_eq_aug_submatrix, esymmSum_submatrix_equiv]
  have h := esymmSum_bordered_increment (ι := Fin n) A b c d t
  rw [h1, h0] at h
  exact h


end MUFPF.E4AugSlopeGeneral
