/-
# §248 `det(aug)` 的末槽灵敏度：冻结 ⟺ `det A = 0`（任意 `n`）

§231.5 登记了两条副作用读数，当时只作登记、并明确留了一条**分离实验**：

1. 载体 Q 上 `det(aug) = −d/2`、`det A ≠ 0`，故「`det(aug)` 何时冻结」
   与「`det A = 0`」看起来不是同一件事；
2. 载体 P 上 `det(aug) = −3`、`det A = 0`，故表面上像「`det A` 控制 det 支」，
   但 Q 一例同时改变了 `det A` 与 `e₂(A)`，是混淆设计；要分离需第三个载体
   `det A ≠ 0 ∧ e₂(A) ≠ 0`。

本模块把这条登记结掉。关键事实是：§245 的 `det_bordered_slope` 已经给出
**任意 `n`** 的斜率式，因此 `det(aug)` 对末槽的依赖不是「判据尚未取得」，
而是**线性且斜率恰为 `det A`**；于是冻结问题有闭式答案，且与 `e₂(A)` 无关。
载体 Q 的 `−d/2` 与载体 P 的 `−3` 都正是这条斜率的实例（Q 的 `det A = 1/2` 型
非零 ⟹ 必移动；P 的 `det A = 0` ⟹ 冻结），二者不构成反例。

## 内容

- `add_eq_self_right_eq_zero`：`x + y = x ⟹ y = 0`（环内消去，本模块唯一的手工小步）。
- `det_bordered_eq_det_aug`：`bordered` 与 `aug` 的行列式同值（换标号 + `det` 不变）。
- `det_aug_slope`：**主定理**，任意 `n`／任意 `CommRing`：
  `det(aug (d+t)) = det(aug d) + t · det A`。
- `det_aug_frozen_iff`：`(∀ t, det(aug (d+t)) = det(aug d)) ↔ det A = 0`。
- `det_aug_moves_of_det_ne_zero`：`det A ≠ 0 ⟹ ∃ t` 使末槽移动。
- 载体（`ℚ`／`n = 3`）：`carrierSep = diag(1,2,3)`（`det = 6`、`tr = 6`、`e₂ = 11`）
  即 §231.5 缺的那只第三载体：`det A ≠ 0 ∧ e₂ ≠ 0`，实测末槽每移 1 走 `+6`；
  `carrierA = diag(0,2,1)`（`det = 0`、`e₂ = 2`）末槽冻结在 `−6`。
  两者合起来把「冻结性由 `det A` 控制、与 `e₂` 无关」在载体层分离干净。
-/

import MUFPFormalization.E4AugSlopeGeneral
import MUFPFormalization.E4AugIncrement
import Mathlib.Tactic

namespace MUFPF.DetAugSlopeAudit

open MUFPF.E4AugSlopeGeneral
open MUFPF.SlotDomain
open Matrix

variable {n : ℕ} {R : Type*} [CommRing R]

/-- 环内消去：`x + y = x ⟹ y = 0`。 -/
theorem add_eq_self_right_eq_zero {x y : R} (h : x + y = x) : y = 0 := by
  have key : x + y = x + 0 := by rw [h, add_zero]
  exact add_left_cancel key

/-- `bordered` 与 `aug` 的行列式同值。 -/
theorem det_bordered_eq_det_aug (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (bordered A b c d).det = (MUFPF.AugmentTrace.aug A b c d).det := by
  rw [bordered_eq_aug_submatrix, Matrix.det_submatrix_equiv_self]

/-- **主定理**：`det(aug)` 对末槽 `d` 的斜率恰为 `det A`（任意 `n`、任意 `CommRing`）。 -/
theorem det_aug_slope (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d t : R) :
    (MUFPF.AugmentTrace.aug A b c (d + t)).det
      = (MUFPF.AugmentTrace.aug A b c d).det + t * A.det := by
  calc (MUFPF.AugmentTrace.aug A b c (d + t)).det
      = (bordered A b c (d + t)).det := by rw [det_bordered_eq_det_aug]
    _ = (bordered A b c d).det + t * A.det := det_bordered_slope A b c d t
    _ = (MUFPF.AugmentTrace.aug A b c d).det + t * A.det := by rw [det_bordered_eq_det_aug]

/-- **冻结判据**：末槽全区间冻结 ⟺ `det A = 0`（与 `e₂(A)`、与迹都无关）。 -/
theorem det_aug_frozen_iff (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R) :
    (∀ t : R, (MUFPF.AugmentTrace.aug A b c (d + t)).det
        = (MUFPF.AugmentTrace.aug A b c d).det) ↔ A.det = 0 := by
  constructor
  · intro h
    have h1 := h 1
    rw [det_aug_slope A b c d 1] at h1
    have hzero : (1 : R) * A.det = 0 := add_eq_self_right_eq_zero h1
    simpa using hzero
  · intro hA t
    rw [det_aug_slope A b c d t, hA, mul_zero, add_zero]

/-- `det A ≠ 0` 时末槽必移动（给出见证 `t = 1`）。 -/
theorem det_aug_moves_of_det_ne_zero (A : Matrix (Fin n) (Fin n) R) (b c : Fin n → R) (d : R)
    (hA : A.det ≠ 0) :
    ∃ t : R, (MUFPF.AugmentTrace.aug A b c (d + t)).det
      ≠ (MUFPF.AugmentTrace.aug A b c d).det := by
  refine ⟨1, ?_⟩
  rw [det_aug_slope A b c d 1]
  intro hc
  apply hA
  have hzero : (1 : R) * A.det = 0 := add_eq_self_right_eq_zero hc
  simpa using hzero

/-! ### 载体：§231.5 缺的第三载体（`det A ≠ 0 ∧ e₂ ≠ 0`） -/

/-- 第三载体 `diag(1,2,3)`：`det = 6`、`tr = 6`、`e₂ = 11`，三读数全非零。 -/
def carrierSep : Matrix (Fin 3) (Fin 3) ℚ := ![![1, 0, 0], ![0, 2, 0], ![0, 0, 3]]

def sepB : Fin 3 → ℚ := ![0, 0, 0]

def sepC : Fin 3 → ℚ := ![0, 0, 1]

theorem carrierSep_det : carrierSep.det = (6 : ℚ) := by native_decide

theorem carrierSep_trace : carrierSep.trace = (6 : ℚ) := by native_decide

theorem carrierSep_e2 :
    esymmSum carrierSep 2 (Finset.univ : Finset (Fin 3)) = (11 : ℚ) := by native_decide

theorem carrierSep_components :
    carrierSep.det = 6 ∧ carrierSep.trace = 6
      ∧ esymmSum carrierSep 2 (Finset.univ : Finset (Fin 3)) = 11 :=
  ⟨carrierSep_det, carrierSep_trace, carrierSep_e2⟩

/-- 第三载体上末槽每移 1，`det(aug)` 走 `+6`（与 §231.5 的 Q 例同型：`det A ≠ 0` 必移动）。 -/
theorem carrierSep_det_moves :
    (MUFPF.AugmentTrace.aug carrierSep sepB sepC 1).det
      - (MUFPF.AugmentTrace.aug carrierSep sepB sepC 0).det = (6 : ℚ) := by
  have h := det_aug_slope carrierSep sepB sepC (0 : ℚ) (1 : ℚ)
  simp only [zero_add] at h ⊢
  rw [h, carrierSep_det]
  ring

/-- 第三载体不冻结（与 `e₂ = 11 ≠ 0` 无关地与 `det A = 6 ≠ 0` 有关）。 -/
theorem carrierSep_not_frozen :
    ¬ (∀ t : ℚ, (MUFPF.AugmentTrace.aug carrierSep sepB sepC (0 + t)).det
        = (MUFPF.AugmentTrace.aug carrierSep sepB sepC 0).det) := by
  rw [det_aug_frozen_iff]
  rw [carrierSep_det]
  norm_num

/-! ### 载体：`det A = 0 ∧ e₂ ≠ 0` 时冻结（§237 载体） -/

theorem carrierA_det_zero : (MUFPF.E4AugIncrement.carrierA).det = 0 := by native_decide

theorem carrierA_e2 :
    esymmSum (MUFPF.E4AugIncrement.carrierA) 2 (Finset.univ : Finset (Fin 3)) = (2 : ℚ) := by
  native_decide

/-- `det A = 0`、`e₂ = 2 ≠ 0` 的载体上末槽冻结（`det(aug) ≡ −6`）。 -/
theorem carrierA_det_frozen :
    ∀ t : ℚ, (MUFPF.AugmentTrace.aug MUFPF.E4AugIncrement.carrierA
        MUFPF.E4AugIncrement.carrierB MUFPF.E4AugIncrement.carrierC t).det
      = (MUFPF.AugmentTrace.aug MUFPF.E4AugIncrement.carrierA
        MUFPF.E4AugIncrement.carrierB MUFPF.E4AugIncrement.carrierC 0).det := by
  intro t
  have h := det_aug_slope MUFPF.E4AugIncrement.carrierA MUFPF.E4AugIncrement.carrierB
    MUFPF.E4AugIncrement.carrierC (0 : ℚ) t
  simp only [zero_add] at h
  rw [h, carrierA_det_zero, mul_zero, add_zero]

/-- 冻结读数复算：`det(aug) = −6`（与 §244 的 `carrier_det_fin_three` 同位，`d = 1` 处）。 -/
theorem carrierA_det_value :
    (MUFPF.AugmentTrace.aug MUFPF.E4AugIncrement.carrierA
      MUFPF.E4AugIncrement.carrierB MUFPF.E4AugIncrement.carrierC 1).det = (-6 : ℚ) :=
  MUFPF.E4AugIncrement.carrier_det_fin_three

/-- 双载体分离：一条 `det A ≠ 0` 必移动、一条 `det A = 0` 冻结，且两条的 `e₂` 都非零。 -/
theorem det_aug_frozen_separated :
    (carrierSep.det ≠ 0 ∧ esymmSum carrierSep 2 (Finset.univ : Finset (Fin 3)) ≠ 0
        ∧ (MUFPF.AugmentTrace.aug carrierSep sepB sepC 1).det
          ≠ (MUFPF.AugmentTrace.aug carrierSep sepB sepC 0).det)
      ∧ ((MUFPF.E4AugIncrement.carrierA).det = 0
        ∧ esymmSum (MUFPF.E4AugIncrement.carrierA) 2 (Finset.univ : Finset (Fin 3)) ≠ 0
        ∧ (MUFPF.AugmentTrace.aug MUFPF.E4AugIncrement.carrierA
            MUFPF.E4AugIncrement.carrierB MUFPF.E4AugIncrement.carrierC 1).det
          = (MUFPF.AugmentTrace.aug MUFPF.E4AugIncrement.carrierA
            MUFPF.E4AugIncrement.carrierB MUFPF.E4AugIncrement.carrierC 0).det) := by
  refine ⟨⟨?_, ?_, ?_⟩, ⟨carrierA_det_zero, ?_, ?_⟩⟩
  · rw [carrierSep_det]; norm_num
  · rw [carrierSep_e2]; norm_num
  · have h := carrierSep_det_moves
    intro hc
    rw [hc] at h
    norm_num at h
  · rw [carrierA_e2]; norm_num
  · exact carrierA_det_frozen 1

end MUFPF.DetAugSlopeAudit
