/-
MUFPF.ZeroConditionSplit

§231 / M8：载体两零条件的独立性。

§228（`AugmentSensitivity.lean`）在 2+2 载体上读到「`e₃`、`det` 冻结而 `tr` 移动」，
其中 `e₃` 的冻结与 `detA = 0` 同时出现，容易被读成「`detA = 0` 导致 `e₃` 冻结」。
本模块把这条读法判死：`e₃` 对末槽 `d` 的冻结性只由 `e₂(A) = 0` 决定，
与 `detA` 既非充分也非必要。

要做的四件事：
1. 一般判定（不依赖载体）：`e₃` 的末槽增量 `= e₂(A) · t`，故冻结 ⟺ `e₂(A)·t = 0`；
2. 载体 P ＝ `diag(0,1,1)`：`detA = 0` 但 `e₂(A) = 1`，`e₃` **不**冻结 —— 「`detA = 0` 充分」被证伪；
3. 载体 Q ＝ `diag(1,1,−1/2)`：`e₂(A) = 0` 但 `detA = −1/2`，`e₃` 冻结 —— 「`detA = 0` 必要」被证伪；
4. 合成：两零条件互不蕴含，`e₃` 冻结的正确判据是 `e₂(A) = 0`。

结论只改读数归属，不动 §228 已入库的任何定理；`carrier_blind` 仍成立，其 `e₃` 支
的原因由本模块指认为 `e₂(carrierA) = 0`（§228 `e2sum_carrierA`），不是 `det(carrierA) = 0`。
-/
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.Tactic
import MUFPFormalization.NewtonTwo
import MUFPFormalization.SlotDomain
import MUFPFormalization.NewtonFour
import MUFPFormalization.AugmentTrace
import MUFPFormalization.AugmentSensitivity

open Matrix

namespace MUFPF.ZeroConditionSplit

open MUFPF.NewtonTwo MUFPF.NewtonFour MUFPF.AugmentTrace

/-! ### 一、一般判定：末槽增量恰为 `e₂(A) · t` -/

/-- `e₃` 在末槽上的增量等于 `e₂(A) · t`（`A` 为 `3 × 3`，`b c` 为长度 3 的列）。 -/
theorem e3_aug_shift (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d t : ℚ) :
    esymm3FinFour (aug A b c (d + t)) - esymm3FinFour (aug A b c d)
      = e2sum A Finset.univ * t := by
  rw [MUFPF.AugmentSensitivity.six_e3_slope_fin_three]
  ring

/-- `e₃` 冻结（末槽 `d` 平移 `t` 不变）⟺ `e₂(A) · t = 0`。 -/
theorem e3_blind_iff_e2_zero (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ) (d t : ℚ) :
    esymm3FinFour (aug A b c (d + t)) = esymm3FinFour (aug A b c d)
      ↔ e2sum A Finset.univ * t = 0 := by
  rw [MUFPF.AugmentSensitivity.six_e3_slope_fin_three]
  constructor <;> intro h <;> linarith

/-- 平移量非零时，冻结 ⟺ `e₂(A) = 0`。 -/
theorem e3_blind_iff_of_t_ne_zero (A : Matrix (Fin 3) (Fin 3) ℚ) (b c : Fin 3 → ℚ)
    (d t : ℚ) (ht : t ≠ 0) :
    esymm3FinFour (aug A b c (d + t)) = esymm3FinFour (aug A b c d)
      ↔ e2sum A Finset.univ = 0 := by
  rw [e3_blind_iff_e2_zero A b c d t]
  constructor
  · intro h
    exact (mul_eq_zero.mp h).resolve_right ht
  · intro h
    rw [h, zero_mul]

/-! ### 二、两条长度 3 的列（沿用 2+1 口径的标量 3 与 1） -/

/-- 列向量：全 3。 -/
def zeroB : Fin 3 → ℚ := fun _ => 3

/-- 行向量：全 1。 -/
def zeroC : Fin 3 → ℚ := fun _ => 1

/-! ### 三、载体 P：`detA = 0` 且 `e₂(A) = 1`（`e₃` 移动） -/

/-- 载体 P ＝ `diag(0,1,1)`。 -/
def carrierP : Matrix (Fin 3) (Fin 3) ℚ := !![0, 0, 0; 0, 1, 0; 0, 0, 1]

/-- `det P = 0`。 -/
theorem det_carrierP : carrierP.det = 0 := by
  rw [carrierP, Matrix.det_fin_three]
  simp

/-- `tr P = 2`。 -/
theorem trace_carrierP : carrierP.trace = 2 := by
  simp [carrierP, Matrix.trace, Fin.sum_univ_three]
  norm_num

/-- `e₂(P) = 1 ≠ 0`。 -/
theorem e2sum_carrierP : e2sum carrierP Finset.univ = 1 := by
  have h := newton_two carrierP
  have ht : carrierP.trace = 2 := trace_carrierP
  have ht2 : (carrierP * carrierP).trace = 2 := by
    simp [carrierP, Matrix.trace, Fin.sum_univ_three]
    norm_num
  rw [ht, ht2] at h
  simp only [e2sum]
  norm_num at h
  linarith

/-- P 上 `e₂` 非零。 -/
theorem e2sum_carrierP_ne_zero : e2sum carrierP Finset.univ ≠ 0 := by
  rw [e2sum_carrierP]
  norm_num

/-- P 上 `e₃` 随末槽移动：`detA = 0` 不足以冻结 `e₃`。 -/
theorem e3_moves_carrierP :
    esymm3FinFour (aug carrierP zeroB zeroC 1) ≠ esymm3FinFour (aug carrierP zeroB zeroC 0) := by
  intro h
  have h' : esymm3FinFour (aug carrierP zeroB zeroC (0 + 1))
      = esymm3FinFour (aug carrierP zeroB zeroC 0) := by simpa using h
  have hz := (e3_blind_iff_of_t_ne_zero carrierP zeroB zeroC 0 1 one_ne_zero).mp h'
  exact e2sum_carrierP_ne_zero hz

/-! ### 四、载体 Q：`e₂(A) = 0` 且 `detA = −1/2`（`e₃` 冻结） -/

/-- 载体 Q ＝ `diag(1,1,−1/2)`。 -/
def carrierQ : Matrix (Fin 3) (Fin 3) ℚ := !![1, 0, 0; 0, 1, 0; 0, 0, -1 / 2]

/-- `tr Q = 3/2`。 -/
theorem trace_carrierQ : carrierQ.trace = 3 / 2 := by
  simp [carrierQ, Matrix.trace, Fin.sum_univ_three]
  norm_num

/-- `e₂(Q) = 0`。 -/
theorem e2sum_carrierQ : e2sum carrierQ Finset.univ = 0 := by
  have h := newton_two carrierQ
  have ht : carrierQ.trace = 3 / 2 := trace_carrierQ
  have ht2 : (carrierQ * carrierQ).trace = 9 / 4 := by
    simp [carrierQ, Matrix.trace, Fin.sum_univ_three]
    norm_num
  rw [ht, ht2] at h
  simp only [e2sum]
  norm_num at h
  linarith

/-- `det Q = −1/2 ≠ 0`。 -/
theorem det_carrierQ : carrierQ.det = -1 / 2 := by
  rw [carrierQ, Matrix.det_fin_three]
  simp

/-- Q 上 `det` 非零。 -/
theorem det_carrierQ_ne_zero : carrierQ.det ≠ 0 := by
  rw [det_carrierQ]
  norm_num

/-- Q 上 `e₃` 对末槽完全冻结：`detA ≠ 0` 不妨碍冻结。 -/
theorem e3_blind_carrierQ (d : ℚ) :
    esymm3FinFour (aug carrierQ zeroB zeroC d)
      = esymm3FinFour (aug carrierQ zeroB zeroC 0) := by
  have h := MUFPF.AugmentSensitivity.six_e3_slope_fin_three carrierQ zeroB zeroC 0 d
  rw [e2sum_carrierQ] at h
  simpa using h

/-! ### 五、合成：两零条件互不蕴含 -/

/-- 两零条件互不蕴含，且 `e₃` 的冻结性跟随 `e₂(A)` 而不跟随 `detA`。 -/
theorem zero_conditions_independent :
    (carrierP.det = 0 ∧ e2sum carrierP Finset.univ ≠ 0
        ∧ esymm3FinFour (aug carrierP zeroB zeroC 1)
            ≠ esymm3FinFour (aug carrierP zeroB zeroC 0))
      ∧ (e2sum carrierQ Finset.univ = 0 ∧ carrierQ.det ≠ 0
        ∧ ∀ d : ℚ, esymm3FinFour (aug carrierQ zeroB zeroC d)
            = esymm3FinFour (aug carrierQ zeroB zeroC 0)) := by
  exact ⟨⟨det_carrierP, e2sum_carrierP_ne_zero, e3_moves_carrierP⟩,
    ⟨e2sum_carrierQ, det_carrierQ_ne_zero, e3_blind_carrierQ⟩⟩

end MUFPF.ZeroConditionSplit
