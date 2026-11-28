/-
  CarrierIndependenceAudit.lean — R-ah：三角分块谱并的载体无关性（§57）
  =========================================================

## 问题

§53 判决「谱完整性由三角性决定，不由耦合方向数决定」，但只在 `Fin 2 ⊕ Fin 2` 四槽载体上机检（§53.7-3 登记为未主张的开口：换 `Fin 4` 或别的槽型是否仍成立）。
本批把该判决提到**载体无关**的层面：对任意有限指标型 `m`、`n` 与任意方阵 `A`、任意耦合块 `B`、任意 `D`，

  `det (t•1 − fromBlocks A B 0 D) = det (t•1 − A) · det (t•1 − D)`

即 `t` 是整块的（广义）特征值 ⟺ 是某一层的（广义）特征值。这条恒等式只用到「下左块为零」（三角性），
与槽数、槽型、`A`/`D` 的具体值都无关；`B` 完全不出现在右式 ⟹ **谱对耦合块盲**。

## 结果（10 条定理，零 sorry）

1. `sub_fromBlocks`：两块相减逐块相减（下左块保持 `0`）。
2. `smul_one_fromBlocks`：`t•1` 在 `m ⊕ n` 上就是两块 `t•1` 的三角分块。
3. `shift_fromBlocks`：`t•1 − fromBlocks A B 0 D = fromBlocks (t•1−A) (−B) 0 (t•1−D)`。
4. `det_shift_fromBlocks`：**载体无关的 det 因子化**（`Mathlib.det_fromBlocks_zero₂₁`）。
5. `spectrum_union_fromBlocks`：零集并（`det = 0 ⟺ 两因子任一为 0`）。
6. `det_shift_diag2`：`det (t•1₂ − diag2 a b) = (t−a)(t−b)`。
7. `framework_triangular_char`：框架单向载体（`C = 0`、`B` 任意）的整块特征式
   `= t(t−2)(t−1)(t−(1+h))`——与 `B` 无关，与 §53 的 `spectrum_iff_four` 同结论但走载体无关路线。
8. `framework_triangular_spectrum`：零集 `= {0, 2, 1, 1+h}`。
9. `det_shift_diagonal`：任意指标型上 `det (t•1 − diagonal v) = ∏ i, (t − v i)`。
10. `fin3_fin2_char`：**非 2+2 载体**实例——`Fin 3 ⊕ Fin 2`（5 槽）上 `A = diag(0,1,2)`、`D = diag(3,4)`、
    `B` 全 1，整块特征式 `= t(t−1)(t−2)(t−3)(t−4)`（谱恰为两层的谱之并，`B` 被无视）。

## 机制读法

「谱为层并」不是四槽载体的巧合，而是三角分块行列式的通用后果：`det_fromBlocks_zero₂₁` 只要下左块为零。
所以 §53 的判决应读作：**谱的完整性由「块三角性」这一结构决定**；换多少槽、换什么槽型都不改变它。
反过来说，只要下左块非零（双向耦合），这条因子化就不适用（§46 的双向情形需要 Schur 补，右式含 `bc`）。

## 诚实边界

1. 「载体无关」只覆盖**三角情形**（`C = 0`）。双向情形（`C ≠ 0`）在本库仍只有 `Fin 2 ⊕ Fin 2` 上的结论（§46/§47）。
2. 结论在 `ℝ` 上陈述；`mul_eq_zero` 的零因子性依赖 `ℝ` 是域，换环可能有零因子，零集并不一定等于并。
3. `fin3_fin2_char` 只取对角 `A`、`D`（为了把谱写成显式根），不是任意 `A`、`D`；任意 `A`、`D` 的版本是定理 4、5，不显式求根。
4. 本批不主张「§53 的四根结论在别的载体上也成立」——只主张「三角 ⟹ 谱并」这条机制与载体无关。
-/

import MUFPFormalization.CarrierDetAudit
import MUFPFormalization.LayeredCarrierAudit
import MUFPFormalization.ScalarReadoutAudit
import MUFPFormalization.SchurCarrierAudit
import MUFPFormalization.TwoWayCarrierAudit
import MUFPFormalization.GNBridgeAudit
import Mathlib.Data.Matrix.Block
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic
import Mathlib.Tactic

set_option warn.classDefReducibility false
set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.style.haveILetI false

namespace MUFPF.CarrierIndependenceAudit

open MUFPF.IntertwinerExistenceAudit (diag2)
open MUFPF.LayeredCarrierAudit (blk)
open MUFPF.GNBridgeAudit (dlmin)
open MUFPF.CarrierDetAudit (det_diag2)
open MUFPF.ScalarReadoutAudit (shift_diag2 det_shift_diag2)
open MUFPF.SchurCarrierAudit (blk_eq_fromBlocks_gen)

abbrev M2 : Type := Matrix (Fin 2) (Fin 2) ℝ
abbrev M4 : Type := Matrix (Fin 2 ⊕ Fin 2) (Fin 2 ⊕ Fin 2) ℝ


/-! ## 三块结构：相减、`t•1`、位移 -/

/-- 两块相减逐块相减（下左块保持 `0`）。 -/
theorem sub_fromBlocks {m n : Type*} (A A' : Matrix m m ℝ) (B B' : Matrix m n ℝ)
    (D D' : Matrix n n ℝ) :
    Matrix.fromBlocks A B 0 D - Matrix.fromBlocks A' B' 0 D' =
      Matrix.fromBlocks (A - A') (B - B') 0 (D - D') := by
  ext i j
  rcases i with i | i <;> rcases j with j | j <;> 
    simp [Matrix.sub_apply, Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂,
      Matrix.fromBlocks_apply₂₁, Matrix.fromBlocks_apply₂₂]

/-- `t•1` 在 `m ⊕ n` 上就是两块 `t•1` 的三角分块。 -/
theorem smul_one_fromBlocks {m n : Type*} [DecidableEq m] [DecidableEq n] (t : ℝ) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) =
      Matrix.fromBlocks (t • (1 : Matrix m m ℝ)) 0 0 (t • (1 : Matrix n n ℝ)) := by
  ext i j
  rcases i with i | i <;> rcases j with j | j <;> 
    simp [Matrix.smul_apply, Matrix.one_apply, Matrix.fromBlocks_apply₁₁,
      Matrix.fromBlocks_apply₁₂, Matrix.fromBlocks_apply₂₁, Matrix.fromBlocks_apply₂₂]

/-- `t•1 − fromBlocks A B 0 D` 仍是三块结构（耦合块变号）。 -/
theorem shift_fromBlocks {m n : Type*} [DecidableEq m] [DecidableEq n] (t : ℝ)
    (A : Matrix m m ℝ) (B : Matrix m n ℝ) (D : Matrix n n ℝ) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B 0 D =
      Matrix.fromBlocks (t • (1 : Matrix m m ℝ) - A) (-B) 0
        (t • (1 : Matrix n n ℝ) - D) := by
  rw [smul_one_fromBlocks, sub_fromBlocks]
  simp

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]

/-! ## 载体无关的 det 因子化与零集并 -/

/-- ★★ **载体无关的 det 因子化**：三角分块的 `det` 等于两块 `det` 之积，与 `B` 无关。 -/
theorem det_shift_fromBlocks (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (D : Matrix n n ℝ) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B 0 D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [shift_fromBlocks, Matrix.det_fromBlocks_zero₂₁]

/-- ★★ **谱为层并（载体无关）**：整块奇异 ⟺ 某一层奇异。 -/
theorem spectrum_union_fromBlocks (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (D : Matrix n n ℝ) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B 0 D) = 0 ↔
      Matrix.det (t • (1 : Matrix m m ℝ) - A) = 0 ∨
        Matrix.det (t • (1 : Matrix n n ℝ) - D) = 0 := by
  rw [det_shift_fromBlocks]
  exact mul_eq_zero

/-! ## 框架单向载体：走载体无关路线复得 §53 的结论 -/

/-- ★★ **框架单向载体的整块特征式**（`C = 0`、`B` 任意）：
    `det (t•1₄ − blk (diag2 0 2) B 0 (diag2 1 (1+h))) = t(t−2)(t−1)(t−(1+h))`。 -/
theorem framework_triangular_char (t b : ℝ) :
    Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (0 : M2)
          (diag2 (1 : ℝ) (1 + dlmin))) =
      t * (t - 2) * (t - 1) * (t - (1 + dlmin)) := by
  rw [blk_eq_fromBlocks_gen, det_shift_fromBlocks, det_shift_diag2, det_shift_diag2]
  ring

/-- ★★ **框架单向载体的零集**：`{0, 2, 1, 1+h}`（与 §53 的 `spectrum_iff_four` 同结论）。 -/
theorem framework_triangular_spectrum (t b : ℝ) :
    Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (0 : M2)
          (diag2 (1 : ℝ) (1 + dlmin))) = 0 ↔
      (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin) := by
  rw [framework_triangular_char]
  simp only [mul_eq_zero, sub_eq_zero]
  tauto

/-! ## 任意指标型上的对角层 -/

/-- ★ **任意指标型上** `det (t•1 − diagonal v) = ∏ i, (t − v i)`。 -/
theorem det_shift_diagonal {ι : Type*} [Fintype ι] [DecidableEq ι] (t : ℝ) (v : ι → ℝ) :
    Matrix.det (t • (1 : Matrix ι ι ℝ) - Matrix.diagonal v) = ∏ i, (t - v i) := by
  rw [Matrix.smul_one_eq_diagonal t]
  rw [show Matrix.diagonal (fun _ : ι => t) - Matrix.diagonal v =
      Matrix.diagonal (fun i => t - v i) from by
    ext i j
    by_cases h : i = j <;> simp [Matrix.diagonal, Matrix.sub_apply, h]]
  rw [Matrix.det_diagonal]

/-- ★★ **非 2+2 载体实例**：`Fin 3 ⊕ Fin 2`（5 槽）、`A = diag(0,1,2)`、`D = diag(3,4)`、
    `B` 全 1 ⟹ 整块特征式 `= t(t−1)(t−2)(t−3)(t−4)`（谱是两层的谱之并，`B` 被无视）。 -/
theorem fin3_fin2_char (t : ℝ) :
    Matrix.det (t • (1 : Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℝ) -
        Matrix.fromBlocks (Matrix.diagonal (fun i : Fin 3 => (i : ℝ)))
          (Matrix.of (fun (_ : Fin 3) (_ : Fin 2) => (1 : ℝ))) 0
          (Matrix.diagonal (fun i : Fin 2 => (i : ℝ) + 3))) =
      t * (t - 1) * (t - 2) * (t - 3) * (t - 4) := by
  rw [det_shift_fromBlocks (m := Fin 3) (n := Fin 2), det_shift_diagonal,
    det_shift_diagonal]
  rw [show (∏ i : Fin 3, (t - ((i : ℝ)))) = t * (t - 1) * (t - 2) from by
        rw [Fin.prod_univ_three]
        norm_num]
  rw [show (∏ i : Fin 2, (t - ((i : ℝ) + 3))) = (t - 3) * (t - 4) from by
        rw [Fin.prod_univ_two]
        norm_num]
  ring

/-! ## 判决 -/

/-- ★★ **载体无关性判决**：三角分块的 `det` 因子化与零集并对任意有限指标型成立；
    框架单向载体的四根与 §53 同结论但走这条通用路线；非 2+2 载体（`Fin 3 ⊕ Fin 2`）上同一机制给出 5 根。
    ⟹ §53.7-3 闭合（限于三角情形）。 -/
theorem carrier_independence_verdict :
    (∀ (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ) (D : Matrix n n ℝ),
      Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B 0 D) =
        Matrix.det (t • (1 : Matrix m m ℝ) - A) *
          Matrix.det (t • (1 : Matrix n n ℝ) - D)) ∧
    (∀ b t : ℝ, Matrix.det (t • (1 : M4) -
        blk (diag2 (0 : ℝ) 2) (!![(0 : ℝ), b; -b, 0]) (0 : M2)
          (diag2 (1 : ℝ) (1 + dlmin))) = 0 ↔
      (t = 0 ∨ t = 2 ∨ t = 1 ∨ t = 1 + dlmin)) ∧
    (∀ t : ℝ, Matrix.det (t • (1 : Matrix (Fin 3 ⊕ Fin 2) (Fin 3 ⊕ Fin 2) ℝ) -
        Matrix.fromBlocks (Matrix.diagonal (fun i : Fin 3 => (i : ℝ)))
          (Matrix.of (fun (_ : Fin 3) (_ : Fin 2) => (1 : ℝ))) 0
          (Matrix.diagonal (fun i : Fin 2 => (i : ℝ) + 3))) =
      t * (t - 1) * (t - 2) * (t - 3) * (t - 4)) := by
  refine ⟨det_shift_fromBlocks, ?_, fin3_fin2_char⟩
  intro b t
  exact framework_triangular_spectrum t b

end MUFPF.CarrierIndependenceAudit
