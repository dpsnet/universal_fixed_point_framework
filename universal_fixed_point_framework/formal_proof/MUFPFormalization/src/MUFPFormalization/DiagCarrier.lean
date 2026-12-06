/-
MUFPF.DiagCarrier -- §243 / 第 295 批

`diagonal` 载体的 `e_k` 求值族，以及一般增量式在框架载体上的 Lean 内读数复算
（账本 S4 的清偿）。三件：

1. 求值族（`diagonal_submatrix_inj` / `det_diagonal_submatrix_inj` / `esymmSum_diagonal`）：
   对 `f` 单射，`(diagonal v).submatrix f f = diagonal (v ∘ f)`，其行列式 `= ∏ i, v (f i)`；
   于是 `esymmSum (diagonal v) k s = ∑ t ∈ s.powersetCard k, ∏ i ∈ t, v i`。
   这一条同时补上了库内缺的 `Matrix.diagonal_submatrix`（`#check` 实测不存在；
   `Matrix.det_diagonal` 存在）。

2. 两个载体的分量读数：`n = 2`（`A = diag(0,2)`、`b ≡ 3`、`c ≡ 1`）给
   `e₂ = 0`、`e₃ = 0`、`tr = 2`、`cut = 6`、`cross = 6`；
   `n = 3`（`A = diag(0,2,1)`、`b = (3,1,0)`、`c = (1,1,1)`）给
   `e₂ = 2`、`e₃ = 0`、`tr = 3`、`cut = 4`、`cross = 2`。
   全部经 `esymmSum_diagonal` 的子集乘积形式取得，不靠黑箱求值。

3. 载荷复算：把 §242 的一般增量式
   `e₃(aug) − e₃(A) = d·e₂(A) − tr(A)·cut + cross` 代入上述两个载体、`d = 1`，
   得 `e₃ = −6`（`n = 2`）与 `e₃ = −8`（`n = 3`）。这两个数与 §228 的
   `carrier_e3_minus_six`、§237 的 `carrier_e3_fin_three_minus_eight` 是同一命题的
   第二条证明路线——一般式在载体上的 Lean 内交叉校验即此。
-/
import MUFPFormalization.AugmentSensitivity
import MUFPFormalization.E3AugGeneral
import MUFPFormalization.E3SlotIdentity
import MUFPFormalization.E3AugFinThree
import Mathlib.Data.Finset.Prod
import Mathlib.Tactic

open Matrix

namespace MUFPF.DiagCarrier

section DiagonalBlock
variable {m n : Type*} [DecidableEq m] [DecidableEq n] {R : Type*} [CommRing R]

/-- 单射下标下 `diagonal` 的子矩阵仍是 `diagonal`（补库内缺失的 `Matrix.diagonal_submatrix`）。 -/
theorem diagonal_submatrix_inj (v : n → R) (f : m → n) (hf : Function.Injective f)
    [Fintype m] :
    (diagonal v).submatrix f f = diagonal (fun i => v (f i)) := by
  ext i j
  simp [Matrix.diagonal, Matrix.submatrix, Matrix.of_apply, Function.Injective.eq_iff hf]

/-- 其行列式即按单射指标取的乘积。 -/
theorem det_diagonal_submatrix_inj (v : n → R) (f : m → n) (hf : Function.Injective f)
    [Fintype m] :
    ((diagonal v).submatrix f f).det = ∏ i, v (f i) := by
  have hsub : (diagonal v).submatrix f f = diagonal (fun i => v (f i)) :=
    diagonal_submatrix_inj v f hf
  rw [hsub, Matrix.det_diagonal]

end DiagonalBlock

section DiagonalEval
variable {n : Type*} [DecidableEq n] {R : Type*} [CommRing R]

/-- **`diagonal` 载体的 `e_k`**：`e_k(diagonal v) = ∑_{|t| = k} ∏_{i ∈ t} v i`。 -/
theorem esymmSum_diagonal (v : n → R) (k : Nat) (s : Finset n) :
    MUFPF.SlotDomain.esymmSum (diagonal v) k s
      = ∑ t ∈ s.powersetCard k, t.prod v := by
  simp only [MUFPF.SlotDomain.esymmSum]
  refine Finset.sum_congr rfl ?_
  intro t ht
  rw [det_diagonal_submatrix_inj v (fun i : ↥t => (i : n)) Subtype.val_injective]
  exact Finset.prod_coe_sort t v

end DiagonalEval

section CarrierTwo

/-- `n = 2` 载体的 `e₂ = 0`（`det diag(0,2) = 0`）。 -/
theorem carrierA_e2 :
    MUFPF.SlotDomain.esymmSum (diagonal ![(0 : ℚ), 2]) 2
        (Finset.univ : Finset (Fin 2)) = 0 := by
  rw [esymmSum_diagonal]
  have hpc : (Finset.univ : Finset (Fin 2)).powersetCard 2 = {Finset.univ} := by decide
  rw [hpc]
  simp [Fin.prod_univ_two]

/-- `n = 2` 载体的 `e₃ = 0`（`Fin 2` 上没有 3-子集）。 -/
theorem carrierA_e3 :
    MUFPF.SlotDomain.esymmSum (diagonal ![(0 : ℚ), 2]) 3
        (Finset.univ : Finset (Fin 2)) = 0 := by
  rw [esymmSum_diagonal]
  have hpc : (Finset.univ : Finset (Fin 2)).powersetCard 3 = ∅ := by decide
  rw [hpc]
  simp

/-- `n = 2` 载体的分量：`tr = 2`、`cut = 6`、`cross = 6`。 -/
theorem carrierA_components :
    (MUFPF.AugmentSensitivity.carrierA).trace = 2
      ∧ MUFPF.AugmentTrace.cut MUFPF.AugmentSensitivity.carrierB
          MUFPF.AugmentSensitivity.carrierC = 6
      ∧ MUFPF.AugmentTrace.cross MUFPF.AugmentSensitivity.carrierA
          MUFPF.AugmentSensitivity.carrierB MUFPF.AugmentSensitivity.carrierC = 6 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [MUFPF.AugmentSensitivity.carrierA, Matrix.trace, Matrix.diag, Fin.sum_univ_two]
  · simp [MUFPF.AugmentSensitivity.carrierB, MUFPF.AugmentSensitivity.carrierC,
      MUFPF.AugmentTrace.cut]; norm_num
  · simp [MUFPF.AugmentSensitivity.carrierA, MUFPF.AugmentSensitivity.carrierB,
      MUFPF.AugmentSensitivity.carrierC, MUFPF.AugmentTrace.cross, Matrix.diagonal_apply,
      Fin.sum_univ_two]; norm_num

end CarrierTwo

section CarrierThree

/-- `n = 3` 载体的 `e₂ = 2`（三个 2-子集的乘积和 `0·2 + 0·1 + 2·1`）。 -/
theorem carrierA3_e2 :
    MUFPF.SlotDomain.esymmSum (diagonal ![(0 : ℚ), 2, 1]) 2
        (Finset.univ : Finset (Fin 3)) = 2 := by
  rw [esymmSum_diagonal]
  have hpc : (Finset.univ : Finset (Fin 3)).powersetCard 2
      = ({{0, 1}, {0, 2}, {1, 2}} : Finset (Finset (Fin 3))) := by decide
  rw [hpc]
  simp [Finset.prod_singleton]

/-- `n = 3` 载体的 `e₃ = 0`（`det diag(0,2,1) = 0`）。 -/
theorem carrierA3_e3 :
    MUFPF.SlotDomain.esymmSum (diagonal ![(0 : ℚ), 2, 1]) 3
        (Finset.univ : Finset (Fin 3)) = 0 := by
  rw [esymmSum_diagonal]
  have hpc : (Finset.univ : Finset (Fin 3)).powersetCard 3 = {Finset.univ} := by decide
  rw [hpc]
  simp [Fin.prod_univ_three]

/-- `n = 3` 载体的分量：`tr = 3`、`cut = 4`、`cross = 2`。 -/
theorem carrierA3_components :
    (diagonal ![(0 : ℚ), 2, 1] : Matrix (Fin 3) (Fin 3) ℚ).trace = 3
      ∧ MUFPF.AugmentTrace.cut (![(3 : ℚ), 1, 0]) (![(1 : ℚ), 1, 1]) = 4
      ∧ MUFPF.AugmentTrace.cross (diagonal ![(0 : ℚ), 2, 1])
          (![(3 : ℚ), 1, 0]) (![(1 : ℚ), 1, 1]) = 2 := by
  refine ⟨?_, ?_, ?_⟩
  · simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three]; norm_num
  · simp [MUFPF.AugmentTrace.cut, Fin.sum_univ_three]; norm_num
  · simp [MUFPF.AugmentTrace.cross, Matrix.diagonal_apply, Fin.sum_univ_three]

end CarrierThree

section Readout

/-- **载荷复算（`n = 2`）**：一般增量式在载体上给 `e₃(aug) = −6`（§228 直算之外的第二条路线）。 -/
theorem carrier_e3_minus_six_via_general :
    MUFPF.SlotDomain.esymmSum
        (MUFPF.AugmentTrace.aug MUFPF.AugmentSensitivity.carrierA
          MUFPF.AugmentSensitivity.carrierB MUFPF.AugmentSensitivity.carrierC (1 : ℚ)) 3
        (Finset.univ : Finset (Fin (2 + 1))) = -6 := by
  have h := MUFPF.E3AugGeneral.esymmSum_three_aug_increment_rat
    MUFPF.AugmentSensitivity.carrierA MUFPF.AugmentSensitivity.carrierB
    MUFPF.AugmentSensitivity.carrierC (1 : ℚ)
  have h2 := carrierA_e2
  have h3 := carrierA_e3
  obtain ⟨htr, hcut, hcross⟩ := carrierA_components
  simp only [MUFPF.AugmentSensitivity.carrierA] at h h2 h3 htr hcut hcross
  rw [h3, h2, htr, hcut, hcross] at h
  norm_num at h
  exact h

/-- **载荷复算（`n = 3`，`esymmSum` 形）**：一般增量式在载体上给 `e₃(aug) = −8`。 -/
theorem carrier_e3_minus_eight_via_general :
    MUFPF.SlotDomain.esymmSum
        (MUFPF.AugmentTrace.aug (diagonal ![(0 : ℚ), 2, 1])
          (![(3 : ℚ), 1, 0]) (![(1 : ℚ), 1, 1]) (1 : ℚ)) 3
        (Finset.univ : Finset (Fin (3 + 1))) = -8 := by
  have h := MUFPF.E3AugGeneral.esymmSum_three_aug_increment_rat
    (diagonal ![(0 : ℚ), 2, 1]) (![(3 : ℚ), 1, 0]) (![(1 : ℚ), 1, 1]) (1 : ℚ)
  obtain ⟨htr, hcut, hcross⟩ := carrierA3_components
  rw [carrierA3_e3, carrierA3_e2, htr, hcut, hcross] at h
  norm_num at h
  exact h

/-- **载荷复算（`n = 3`，§237 的字面形）**：`esymm3FinFour (aug …) = −8`，经 §230 的 M7 桥。 -/
theorem carrier_e3_fin_three_minus_eight_via_general :
    MUFPF.NewtonFour.esymm3FinFour
        (MUFPF.AugmentTrace.aug (diagonal ![(0 : ℚ), 2, 1])
          (![(3 : ℚ), 1, 0]) (![(1 : ℚ), 1, 1]) (1 : ℚ)) = -8 := by
  rw [MUFPF.E3SlotIdentity.esymm3FinFour_eq_esymmSum]
  exact carrier_e3_minus_eight_via_general

end Readout

end MUFPF.DiagCarrier
