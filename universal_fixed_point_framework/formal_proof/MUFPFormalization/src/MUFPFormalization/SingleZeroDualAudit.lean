/-
  §62 单侧为零的 D 侧对偶：两侧公式的乘积收口（第 113 批）

## 问题

§60 的 `det_shift_C_zero` / `det_shift_B_zero` 都走 A 侧 Schur 公式，故需 `[Invertible (t•1 − A)]`。
这留下 §60.7-1 的开口：若层谱点来自 D 侧（`t•1 − A` 不可逆），「单侧为零 ⟹ 层积 det」是否仍成立？
§59 已给出 D 侧公式 `det = det(t•1−D) · det((t•1−A) − B·⅟(t•1−D)·C)`，本批把 §60 的两条定理在 D 侧重做，
并证明两侧给出同一个层积。

## 结果（5 条定理，零 sorry）

1. `det_shift_C_zero_d`（需 `[Invertible (t•1 − D)]`）：`C = 0` ⟹ `det = det(t•1−A)·det(t•1−D)`。
2. `det_shift_B_zero_d`（需 `[Invertible (t•1 − D)]`）：`B = 0` ⟹ 同上。
3. `det_shift_single_zero_d`：`B = 0 ∨ C = 0` ⟹ 同上。
4. `two_side_single_zero_agree`：两侧都可逆且 `C = 0` ⟹ A 侧与 D 侧公式同值。
5. `single_zero_dual_verdict`：3 ∧ 4。

## 诚实边界

1. 只覆盖「一侧为零」；两侧同时奇异（两侧都不可逆）不在覆盖内（§59.7-1 仍未解）。
2. 只做层标号下的 D 侧，不做任意基变换。
3. 结论是「层积」形式，不主张 `B`、`C` 中的非零一侧可被读出（那正是否面结论）。
4. 在 `ℝ` 上陈述。
-/

import MUFPFormalization.TwoWaySchurDualAudit
import MUFPFormalization.LayerSwapAudit
import Mathlib.Tactic

set_option linter.unusedSimpArgs false
set_option linter.unusedTactic false
set_option linter.unreachableTactic false
set_option linter.unusedSectionVars false

namespace MUFPF.SingleZeroDualAudit

open MUFPF.TwoWaySchurDualAudit (det_shift_fromBlocks_two_way_d)

variable {m n : Type*} [Fintype m] [Fintype n] [DecidableEq m] [DecidableEq n]

/-- ★ **D 侧 · `C = 0`**：`det = det(t•1−A)·det(t•1−D)`（只需 `t•1−D` 可逆）。 -/
theorem det_shift_C_zero_d (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B (0 : Matrix n m ℝ) D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [det_shift_fromBlocks_two_way_d t A B (0 : Matrix n m ℝ) D]
  simp only [Matrix.mul_zero, sub_zero]
  rw [mul_comm]

/-- ★ **D 侧 · `B = 0`**：`det = det(t•1−A)·det(t•1−D)`（只需 `t•1−D` 可逆）。 -/
theorem det_shift_B_zero_d (t : ℝ) (A : Matrix m m ℝ) (C : Matrix n m ℝ) (D : Matrix n n ℝ)
    [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A (0 : Matrix m n ℝ) C D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rw [det_shift_fromBlocks_two_way_d t A (0 : Matrix m n ℝ) C D]
  simp only [Matrix.zero_mul, sub_zero]
  rw [mul_comm]

/-- ★★ **D 侧 · 单侧为零合并**：`B = 0 ∨ C = 0` ⟹ `det = det(t•1−A)·det(t•1−D)`。 -/
theorem det_shift_single_zero_d (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix n n ℝ) - D)]
    (h : B = 0 ∨ C = 0) :
    Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D) := by
  rcases h with hB | hC
  · subst hB
    exact det_shift_B_zero_d t A C D
  · subst hC
    exact det_shift_C_zero_d t A B D

/-- ★★ **两侧同值**：两侧都可逆、`C = 0` 时，A 侧（§60 `det_shift_C_zero`）与 D 侧（本批）
两条公式给出同一个 det，且两种因子次序都成立。 -/
theorem two_side_single_zero_agree (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix m m ℝ) - A)]
    [Invertible (t • (1 : Matrix n n ℝ) - D)] :
    (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B (0 : Matrix n m ℝ) D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D)) ∧
      (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B (0 : Matrix n m ℝ) D) =
      Matrix.det (t • (1 : Matrix n n ℝ) - D) * Matrix.det (t • (1 : Matrix m m ℝ) - A)) := by
  refine ⟨?_, ?_⟩
  · exact MUFPF.LayerSwapAudit.det_shift_C_zero t A B D
  · rw [det_shift_C_zero_d t A B D, mul_comm]

/-- ★★ **单侧为零的 D 侧判决**：两层公式在「单侧为零」上对称收口，产出同一层积。 -/
theorem single_zero_dual_verdict (t : ℝ) (A : Matrix m m ℝ) (B : Matrix m n ℝ)
    (C : Matrix n m ℝ) (D : Matrix n n ℝ) [Invertible (t • (1 : Matrix n n ℝ) - D)]
    (h : B = 0 ∨ C = 0) :
    (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix m m ℝ) - A) * Matrix.det (t • (1 : Matrix n n ℝ) - D)) ∧
      (Matrix.det (t • (1 : Matrix (m ⊕ n) (m ⊕ n) ℝ)
        - Matrix.fromBlocks A B C D) =
      Matrix.det (t • (1 : Matrix n n ℝ) - D) * Matrix.det (t • (1 : Matrix m m ℝ) - A)) := by
  refine ⟨det_shift_single_zero_d t A B C D h, ?_⟩
  rw [det_shift_single_zero_d t A B C D h, mul_comm]

end MUFPF.SingleZeroDualAudit
