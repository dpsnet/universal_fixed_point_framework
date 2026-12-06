import MUFPFormalization.E4AugClosedGeneral
import MUFPFormalization.E4AugIncrement
import MUFPFormalization.AugBlock
import Mathlib.Tactic

open Matrix

namespace MUFPF.E4AugThreeBundle

open MUFPF.SlotDomain
open MUFPF.E4AugClosedGeneral
open MUFPF.E4AugSlopeGeneral

variable {R : Type*} [CommRing R]

/-! ### 一、任意指标类型上的三束标量 -/

/-- `cᵀ b`（任意有限指标类型）。 -/
def dotG {κ : Type*} [Fintype κ] (c b : κ → R) : R := ∑ i, c i * b i

/-- `cᵀ A b`。 -/
def quadG {κ : Type*} [Fintype κ] (A : Matrix κ κ R) (c b : κ → R) : R :=
  ∑ i, ∑ j, c i * A i j * b j

/-- `cᵀ A² b`。 -/
def cubeG {κ : Type*} [Fintype κ] (A : Matrix κ κ R) (c b : κ → R) : R :=
  ∑ i, ∑ j, ∑ k, c i * A i j * A j k * b k

/-! ### 二、换标号卫生（`e : n ≃ m`，`A : Matrix m m R`） -/

/-- 迹在换标号下不变。 -/
theorem trace_submatrix_equiv_self {m : Type*} [Fintype m] [DecidableEq m]
    {n : Type*} [Fintype n] [DecidableEq n] (e : n ≃ m) (A : Matrix m m R) :
    (A.submatrix e e).trace = A.trace := by
  simp only [Matrix.trace]
  exact Fintype.sum_equiv e (fun i => A (e i) (e i)) (fun i => A i i) (fun i => rfl)

/-- `vecMulVec` 在换标号下等变。 -/
theorem vecMulVec_submatrix {m : Type*} {n : Type*} (e : n ≃ m) (u v : m → R) :
    (Matrix.vecMulVec u v).submatrix e e = Matrix.vecMulVec (u ∘ e) (v ∘ e) := by
  ext i j
  simp [Matrix.vecMulVec]

/-- `dotG` 在换标号下不变。 -/
theorem dotG_submatrix_equiv {m : Type*} [Fintype m] {n : Type*} [Fintype n]
    (e : n ≃ m) (c b : m → R) : dotG (c ∘ e) (b ∘ e) = dotG c b := by
  simp only [dotG]
  exact Fintype.sum_equiv e (fun i => (c ∘ e) i * (b ∘ e) i) (fun i => c i * b i)
    (fun i => rfl)

/-- `quadG` 在换标号下不变。 -/
theorem quadG_submatrix_equiv {m : Type*} [Fintype m] {n : Type*} [Fintype n]
    (e : n ≃ m) (A : Matrix m m R) (c b : m → R) :
    quadG (A.submatrix e e) (c ∘ e) (b ∘ e) = quadG A c b := by
  simp only [quadG]
  refine Fintype.sum_equiv e (fun i => ∑ j, (c ∘ e) i * (A.submatrix e e) i j * (b ∘ e) j)
    (fun i => ∑ j, c i * A i j * b j) ?_
  intro i
  refine Fintype.sum_equiv e (fun j => (c ∘ e) i * (A.submatrix e e) i j * (b ∘ e) j)
    (fun j => c (e i) * A (e i) j * b j) ?_
  intro j
  simp [Matrix.submatrix_apply]

/-- `cubeG` 在换标号下不变。 -/
theorem cubeG_submatrix_equiv {m : Type*} [Fintype m] {n : Type*} [Fintype n]
    (e : n ≃ m) (A : Matrix m m R) (c b : m → R) :
    cubeG (A.submatrix e e) (c ∘ e) (b ∘ e) = cubeG A c b := by
  simp only [cubeG]
  refine Fintype.sum_equiv e
    (fun i => ∑ j, ∑ k, (c ∘ e) i * (A.submatrix e e) i j * (A.submatrix e e) j k * (b ∘ e) k)
    (fun i => ∑ j, ∑ k, c i * A i j * A j k * b k) ?_
  intro i
  refine Fintype.sum_equiv e
    (fun j => ∑ k, (c ∘ e) i * (A.submatrix e e) i j * (A.submatrix e e) j k * (b ∘ e) k)
    (fun j => ∑ k, c (e i) * A (e i) j * A j k * b k) ?_
  intro j
  refine Fintype.sum_equiv e
    (fun k => (c ∘ e) i * (A.submatrix e e) i j * (A.submatrix e e) j k * (b ∘ e) k)
    (fun k => c (e i) * A (e i) (e j) * A (e j) k * b k) ?_
  intro k
  simp [Matrix.submatrix_apply]

/-! ### 三、`Fin 3` 桥：`e₂` 的两种写法 -/

/-- `Fin 3` 上 `esymmSum A 2 univ`（三主子式之和）与 §244 的 `e2poly` 逐项同值（任意 `CommRing`）。 -/
theorem esymmSum_two_univ_fin_three (A : Matrix (Fin 3) (Fin 3) R) :
    esymmSum A 2 (Finset.univ : Finset (Fin 3)) = MUFPF.E4AugIncrement.e2poly A := by
  rw [MUFPF.AugBlock.esymmSum_two_eq A (Finset.univ : Finset (Fin 3))]
  rw [show (Finset.univ : Finset (Fin 3)).powersetCard 2 = {{0, 1}, {0, 2}, {1, 2}} from by decide]
  simp (config := { decide := true }) only [Finset.sum_insert, Finset.sum_singleton,
    Finset.mem_singleton, Finset.mem_insert]
  rw [MUFPF.NewtonTwo.e2term_pair A (by decide : (0 : Fin 3) ≠ 1),
    MUFPF.NewtonTwo.e2term_pair A (by decide : (0 : Fin 3) ≠ 2),
    MUFPF.NewtonTwo.e2term_pair A (by decide : (1 : Fin 3) ≠ 2)]
  simp [MUFPF.E4AugIncrement.e2poly]
  ring

/-! ### 四、`Fin 3` 单块：rank-one 残差 = 三束 -/

/-- `Fin 3` 单块：`det(P − u vᵀ) − det P = −vᵀP²u + tr(P)·vᵀPu − e₂(P)·vᵀu`。 -/
theorem res_eq_three_bundle_fin_three (P : Matrix (Fin 3) (Fin 3) R) (u v : Fin 3 → R) :
    (P - Matrix.vecMulVec u v).det - P.det
      = - cubeG P v u + P.trace * quadG P v u
        - esymmSum P 2 (Finset.univ : Finset (Fin 3)) * dotG v u := by
  rw [esymmSum_two_univ_fin_three]
  simp [Matrix.det_fin_three, Matrix.trace, Matrix.diag, Matrix.vecMulVec, Matrix.sub_apply,
    MUFPF.E4AugIncrement.e2poly, Fin.sum_univ_three, cubeG, quadG, dotG]
  ring

/-! ### 五、一般 `card T = 3` 的单块 -/

/-- 三元块上的三束残差恒等式（`T.card = 3`，任意有限指标类型、任意 `CommRing`）。 -/
theorem res_eq_three_bundle {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A : Matrix ι ι R) (b c : ι → R) (T : Finset ι) (hT : T.card = 3) :
    res A b c T
      = - cubeG (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
          (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι))
        + (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).trace
          * quadG (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
            (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι))
        - esymmSum (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))) 2
            (Finset.univ : Finset ↥T)
          * dotG (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι)) := by
  classical
  have hcard : Fintype.card ↥T = 3 := by rw [Fintype.card_coe, hT]
  let e : Fin 3 ≃ ↥T := (Fintype.equivFinOfCardEq hcard).symm
  let P : Matrix ↥T ↥T R := A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))
  let u : ↥T → R := fun t => b (t : ι)
  let v : ↥T → R := fun t => c (t : ι)
  let P₃ : Matrix (Fin 3) (Fin 3) R := P.submatrix e e
  have h3 := res_eq_three_bundle_fin_three P₃ (u ∘ e) (v ∘ e)
  have hdet1 : P₃.det = P.det := Matrix.det_submatrix_equiv_self e P
  have hvec : (Matrix.vecMulVec u v).submatrix e e = Matrix.vecMulVec (u ∘ e) (v ∘ e) :=
    vecMulVec_submatrix e u v
  have hmat : (P - Matrix.vecMulVec u v).submatrix e e
      = P₃ - Matrix.vecMulVec (u ∘ e) (v ∘ e) := by
    ext i j
    simp [Matrix.submatrix_apply, Matrix.sub_apply, Matrix.vecMulVec, P₃, P]
  have hdet2 : (P₃ - Matrix.vecMulVec (u ∘ e) (v ∘ e)).det
      = (P - Matrix.vecMulVec u v).det := by
    rw [← hmat]
    exact Matrix.det_submatrix_equiv_self e (P - Matrix.vecMulVec u v)
  have htr : P₃.trace = P.trace := trace_submatrix_equiv_self e P
  have hdot : dotG (v ∘ e) (u ∘ e) = dotG v u := dotG_submatrix_equiv e v u
  have hquad : quadG P₃ (v ∘ e) (u ∘ e) = quadG P v u := quadG_submatrix_equiv e P v u
  have hcube : cubeG P₃ (v ∘ e) (u ∘ e) = cubeG P v u := cubeG_submatrix_equiv e P v u
  have he2 : esymmSum P₃ 2 (Finset.univ : Finset (Fin 3))
      = esymmSum P 2 (Finset.univ : Finset ↥T) := esymmSum_submatrix_equiv e P 2
  rw [hdet2, hdet1, hcube, htr, hquad, he2, hdot] at h3
  simpa only [res] using h3

/-! ### 六、三束的块级定义与求和 -/

/-- 块级 `W`：`c_Tᵀ A_TT² b_T`。 -/
def WF {ι : Type*} [Fintype ι] [DecidableEq ι] (A : Matrix ι ι R) (b c : ι → R)
    (T : Finset ι) : R :=
  cubeG (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
    (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι))

/-- 块级 `V`：`tr(A_TT)·c_Tᵀ A_TT b_T`。 -/
def VF {ι : Type*} [Fintype ι] [DecidableEq ι] (A : Matrix ι ι R) (b c : ι → R)
    (T : Finset ι) : R :=
  (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))).trace
    * quadG (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι)))
      (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι))

/-- 块级 `U`：`e₂(A_TT)·c_Tᵀ b_T`。 -/
def UF {ι : Type*} [Fintype ι] [DecidableEq ι] (A : Matrix ι ι R) (b c : ι → R)
    (T : Finset ι) : R :=
  esymmSum (A.submatrix (fun t : ↥T => (t : ι)) (fun t : ↥T => (t : ι))) 2
      (Finset.univ : Finset ↥T)
    * dotG (fun t : ↥T => c (t : ι)) (fun t : ↥T => b (t : ι))

/-- 三束求和：`Σ_{|T|=3} res = −ΣW + ΣV − ΣU`。 -/
theorem sum_res_eq_three_bundle {ι : Type*} [Fintype ι] [DecidableEq ι]
    (A : Matrix ι ι R) (b c : ι → R) :
    (∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, res A b c T)
      = - (∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, WF A b c T)
        + (∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, VF A b c T)
        - (∑ T ∈ (Finset.univ : Finset ι).powersetCard 3, UF A b c T) := by
  classical
  have h : ∀ T ∈ (Finset.univ : Finset ι).powersetCard 3,
      res A b c T = - WF A b c T + VF A b c T - UF A b c T := by
    intro T hT
    exact res_eq_three_bundle A b c T (Finset.mem_powersetCard.mp hT).2
  rw [Finset.sum_congr rfl h, Finset.sum_sub_distrib, Finset.sum_add_distrib,
    Finset.sum_neg_distrib]

/-! ### 七、与 §246 闭式合流：任意 `n` 的三束绝对值分解 -/

/-- 任意 `n` 的 `k = 4` 闭式（三束版）：`e₄(aug) = e₄(A) + d·e₃(A) − W + V − U`。 -/
theorem esymmSum_aug_closed_three_bundle {n : ℕ} (A : Matrix (Fin n) (Fin n) R)
    (b c : Fin n → R) (d : R) :
    esymmSum (MUFPF.AugmentTrace.aug A b c d) 4 (Finset.univ : Finset (Fin (n + 1)))
      = esymmSum A 4 (Finset.univ : Finset (Fin n))
        + d * esymmSum A 3 (Finset.univ : Finset (Fin n))
        - (∑ T ∈ (Finset.univ : Finset (Fin n)).powersetCard 3, WF A b c T)
        + (∑ T ∈ (Finset.univ : Finset (Fin n)).powersetCard 3, VF A b c T)
        - (∑ T ∈ (Finset.univ : Finset (Fin n)).powersetCard 3, UF A b c T) := by
  rw [esymmSum_aug_closed, sum_res_eq_three_bundle]
  ring

/-! ### 八、载体复算（与 §244 `carrier_components_fin_three` 交叉校验） -/

/-- 载体 `A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`：三束读数 `W = 4`、`V = 6`、`U = 8`。 -/
theorem carrier_W_general :
    WF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
      MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3)) = (4 : ℚ) := by
  native_decide

/-- 载体 `V` 读数 `tr·cᵀAb = 3·2 = 6`。 -/
theorem carrier_V_general :
    VF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
      MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3)) = (6 : ℚ) := by
  native_decide

/-- 载体 `U` 读数 `e₂·cᵀb = 2·4 = 8`。 -/
theorem carrier_U_general :
    UF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
      MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3)) = (8 : ℚ) := by
  native_decide

/-- 三束组装回到 §244 的 `e₄ = −6`：`−W + V − U = −4 + 6 − 8 = −6`。 -/
theorem carrier_bundle_recombination :
    - WF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
        MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3))
      + VF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
        MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3))
      - UF MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
        MUFPF.E4AugIncrement.carrierC (Finset.univ : Finset (Fin 3)) = (-6 : ℚ) := by
  rw [carrier_W_general, carrier_V_general, carrier_U_general]
  norm_num

end MUFPF.E4AugThreeBundle
