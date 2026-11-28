/-
  §60 层交换审计：单向性是标号依赖的（第 111 批）

## 问题

§53.7-1 登记「`C = 0` 是否构造性必然」未攻。本批把它化成可判定命题：
同一矩阵在交换层标号（`m ⊕ n ↦ n ⊕ m`）后的分块描述是 `fromBlocks D C B A`。
若谱为层并的条件依赖 `C = 0`，而 `C = 0` 在交换后变成 `B = 0`，则该条件不是标号无关的结构条件。

## 结果（8 条定理，零 sorry）

1. `fromBlocks_swap_submatrix`：`fromBlocks A B C D = (fromBlocks D C B A).submatrix e e`（`e := Equiv.sumComm`）。
2. `det_fromBlocks_swap`：两描述 det 相同。
3. `shift_submatrix_swap`：`t•1 − fromBlocks A B C D` 是交换后 `t•1 − fromBlocks D C B A` 的子矩阵重排。
4. `det_shift_fromBlocks_swap`：★★ 谱（零集）对层交换不变。
5. `det_shift_C_zero` / `det_shift_B_zero`：耦合块其一为零 ⟹ `det = det(t•1−A)·det(t•1−D)`（谱为层并）。
6. `swap_triangular_iff_B_zero`：交换后「下左块为零」⟺ `B = 0` ⟹ 零方向随标号翻转。
7. `layer_swap_verdict`：判决合取。

## 诚实边界

1. 「谱为层并」需要 A 侧可逆（`det_shift_*_zero` 走 §58 的 Schur 公式）。
2. 只断言「交换层标号」这一种重排；不涉及任意基变换。
3. 不主张「哪一支为零」可以在框架内被构造性选出——本批给出的结论恰恰相反的方向（该选择是标号约定）。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.TwoWayCarrierIndependenceAudit
import Mathlib.Tactic
import Mathlib.Data.Matrix.Block
import Mathlib.Algebra.BigOperators.Fin
import Mathlib.LinearAlgebra.Matrix.SchurComplement
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.LayerSwapAudit

open MUFPF.TwoWayCarrierIndependenceAudit (det_shift_fromBlocks_two_way)

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]

/-! ## 块结构在层交换下如何重排 -/

/-- 交换层标号：`fromBlocks A B C D` 等于 `fromBlocks D C B A` 的 `sumComm` 子矩阵重排。 -/
theorem fromBlocks_swap_submatrix (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) :
    Matrix.fromBlocks A B C D =
      (Matrix.fromBlocks D C B A).submatrix (Equiv.sumComm m n) (Equiv.sumComm m n) := by
  ext (i | i) (j | j) <;> simp [Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂,
    Matrix.fromBlocks_apply₂₁, Matrix.fromBlocks_apply₂₂, Matrix.submatrix_apply,
    Equiv.sumComm_apply]

/-- det 对层交换不变。 -/
theorem det_fromBlocks_swap (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) :
    Matrix.det (Matrix.fromBlocks A B C D) = Matrix.det (Matrix.fromBlocks D C B A) := by
  rw [fromBlocks_swap_submatrix, Matrix.det_submatrix_equiv_self]

/-- `t•1 − M` 在层交换下的重排。 -/
theorem shift_submatrix_swap (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) :
    t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D =
      (t • (1 : Matrix (n ⊕ m) (n ⊕ m) ℝ) -
        Matrix.fromBlocks D C B A).submatrix (Equiv.sumComm m n) (Equiv.sumComm m n) := by
  ext (i | i) (j | j) <;>
    simp [Matrix.submatrix_apply, Matrix.sub_apply, Matrix.one_apply, Matrix.smul_apply,
      Equiv.sumComm_apply,
      Matrix.fromBlocks_apply₁₁, Matrix.fromBlocks_apply₁₂, Matrix.fromBlocks_apply₂₁,
      Matrix.fromBlocks_apply₂₂]

/-- ★★ **谱对层交换不变**：`det (t•1 − fromBlocks A B C D) = det (t•1 − fromBlocks D C B A)`。 -/
theorem det_shift_fromBlocks_swap (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix (n ⊕ m) (n ⊕ m) ℝ) - Matrix.fromBlocks D C B A) := by
  rw [shift_submatrix_swap, Matrix.det_submatrix_equiv_self]

/-! ## 单侧耦合为零 ⟹ 谱为层并 -/

/-- `C = 0` ⟹ `det = det(t•1−A) · det(t•1−D)`（走 §58 的 A 侧 Schur 公式）。 -/
theorem det_shift_C_zero (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) -
        Matrix.fromBlocks A B 0 D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [det_shift_fromBlocks_two_way t A B 0 D]
  simp

/-- `B = 0` ⟹ `det = det(t•1−A) · det(t•1−D)`（同样走 A 侧公式，`B` 侧为零时 Schur 项消失）。 -/
theorem det_shift_B_zero (t : ℝ) (A : Matrix m m ℝ) (C : Matrix n m ℝ)
    (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) -
        Matrix.fromBlocks A 0 C D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [det_shift_fromBlocks_two_way t A 0 C D]
  simp

/-! ## 零方向随标号翻转 -/

/-- ★ **交换后 `C = 0` 变成 `B = 0`**：`fromBlocks D 0 B A` 的下左块是 `B`，
    故它「下左块为零」当且仅当 `B = 0`。 -/
theorem swap_triangular_iff_B_zero (A : Matrix m m ℝ) (B : Matrix m n ℝ) (D : Matrix n n ℝ) :
    (Matrix.fromBlocks D 0 B A = Matrix.fromBlocks D 0 0 A) ↔ B = 0 := by
  rw [Matrix.fromBlocks_inj]
  constructor
  · intro h
    exact h.2.2.1
  · intro h
    exact ⟨rfl, rfl, h, rfl⟩

/-! ## 判决 -/

/-- ★★ **层交换判决**：谱不变 ∧ 零方向翻转 ∧ 单侧为零时谱为层并。
    ⟹ 「`C = 0` 必然」不是结构定理：它只在原标号下成为一个条件，交换标号后同一条件是 `B = 0`。 -/
theorem layer_swap_verdict (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix m m ℝ) - A)] :
    (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) - Matrix.fromBlocks A B C D) =
        Matrix.det (t • (1 : Matrix (n ⊕ m) (n ⊕ m) ℝ) - Matrix.fromBlocks D C B A)) ∧
      ((Matrix.fromBlocks D 0 B A = Matrix.fromBlocks D 0 0 A) ↔ B = 0) ∧
      (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ) -
          Matrix.fromBlocks A 0 C D) =
        Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D)) := by
  exact ⟨det_shift_fromBlocks_swap t A B C D, swap_triangular_iff_B_zero A B D,
    det_shift_B_zero t A C D⟩

end MUFPF.LayerSwapAudit
